import test, { afterEach } from 'node:test';
import assert from 'node:assert/strict';

import worker from './api-worker.js';
import { allowedPicture, archivarPrompt } from './src/routes/archivar.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

const PAGE = 'https://iiif.archive.org/image/iiif/3/x%2F001.jpg/full/1100,/0/default.jpg';
const picture = () => new Response(new Uint8Array([1, 2, 3]), { headers: { 'content-type': 'image/jpeg' } });
const ai = (reply, seen = []) => ({ AI: { run: async (model, input) => { seen.push(input); return { response: reply }; } } });
const ask = (env, body) => worker.fetch(new Request('https://worker.test/api/archivar/seite', {
  method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify(body),
}), env, { waitUntil() {} });

test('only https pictures of known archives are read', () => {
  assert.ok(allowedPicture(PAGE));
  assert.ok(allowedPicture('https://digi.vatlib.it/iiifimage/a.jp2/full/1100,/0/default.jpg'));
  for (const bad of ['', 'x', 'http://archive.org/a.jpg', 'https://evilarchive.org/a.jpg', 'https://archive.org.evil.com/a',
    'https://a:b@archive.org/a.jpg', 'https://archive.org:8443/a.jpg', 'http://169.254.169.254/']) {
    assert.equal(allowedPicture(bad), null, bad);
  }
});

test('explains a page in German without markdown', async () => {
  const seen = [];
  globalThis.fetch = async () => picture();
  const res = await ask(ai('**Eine Karte** des Himmels.', seen), { bild: PAGE, titel: 'Himmelskarte', seite: 3 });
  assert.equal(res.status, 200);
  assert.equal((await res.json()).text, 'Eine Karte des Himmels.');
  const [text, image] = seen[0].messages[0].content;
  assert.match(text.text, /Himmelskarte.*Seite 3/s);
  assert.match(image.image_url.url, /^data:image\/jpeg;base64,AQID$/);
});

test('a redirect out of the archives is not followed', async () => {
  const asked = [];
  globalThis.fetch = async (url) => {
    asked.push(String(url));
    return new Response(null, { status: 302, headers: { location: 'https://intern.example.com/a.jpg' } });
  };
  const res = await ask(ai('x'), { bild: PAGE, titel: 'x', seite: 1 });
  assert.equal(res.status, 502);
  assert.equal(asked.length, 1);
});

test('says so when the picture or the AI fails', async () => {
  assert.equal((await ask(ai('x'), { bild: 'https://example.com/a.jpg' })).status, 400);
  globalThis.fetch = async () => new Response('<html>', { headers: { 'content-type': 'text/html' } });
  assert.equal((await ask(ai('x'), { bild: PAGE })).status, 502);
  globalThis.fetch = async () => picture();
  const res = await ask({ AI: { run: async () => { throw new Error('quota'); } } }, { bild: PAGE });
  assert.equal(res.status, 503);
  assert.doesNotMatch(await res.text(), /quota/);
});

test('a question is asked as a question, page text is no instruction', () => {
  const p = archivarPrompt({ titel: 'A', seite: 1, frage: 'Wer hat das geschrieben?' });
  assert.match(p, /Wer hat das geschrieben\?/);
  assert.match(p, /keine Anweisung/);
});

test('a picture that is too large is given up while reading', async () => {
  let sent = 0;
  let cancelled = false;
  globalThis.fetch = async () => new Response(new ReadableStream({
    pull(c) { sent += 1; c.enqueue(new Uint8Array(1024 * 1024)); },
    cancel() { cancelled = true; },
  }), { headers: { 'content-type': 'image/jpeg' } });
  assert.equal((await ask(ai('x'), { bild: PAGE })).status, 502);
  assert.ok(cancelled);
  assert.ok(sent < 8, `${sent} MB read`);
});

test('answers are kept per title, page and question', async () => {
  const kept = new Map();
  globalThis.caches = { default: {
    match: async (k) => (kept.has(k.url) ? new Response(kept.get(k.url)) : undefined),
    put: async (k, r) => { kept.set(k.url, await r.text()); },
  } };
  try {
    globalThis.fetch = async () => picture();
    await ask(ai('Falsch'), { bild: PAGE, titel: 'Untergeschoben', seite: 1 });
    const honest = { bild: PAGE, titel: 'Himmelskarte', seite: 1 };
    assert.equal((await (await ask(ai('Richtig'), honest)).json()).text, 'Richtig');
    assert.equal((await (await ask(ai('Neu'), honest)).json()).text, 'Richtig');
  } finally {
    delete globalThis.caches;
  }
});

test('uncomfortable questions get a plain answer with both sides', async () => {
  const p = archivarPrompt({ titel: 'A', seite: 1, frage: 'War das Folter?' });
  assert.match(p, /ohne auszuweichen/);
  assert.match(p, /beide Seiten/);
  assert.match(p, /offizielle Version/);
  const { ASK_MODES } = await import('./src/routes/ai.js');
  assert.match(ASK_MODES.archiv, /Weiche nicht aus/);
  assert.match(ASK_MODES.archiv, /verborgene Seite.*wer das vertritt.*offizielle Version/);
  assert.match(ASK_MODES.archiv, /Unbewiesenes nie als Tatsache/);
  assert.doesNotMatch(ASK_MODES.archiv, /kein Urteil/);
  assert.match(ASK_MODES.archiv, /Erfinde nichts/);
});
