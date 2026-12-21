// Run: node --test workers/tresor.test.mjs
import { test } from 'node:test';
import assert from 'node:assert/strict';

import { NO_MATCH } from './src/lib/dispatch.js';
import { MAX_TEXTE, MAX_ZEICHEN, glaubhaft, handleTresorRoutes, leseAntwort, pruefeTexte, suchworte, uebersetze } from './src/routes/tresor.js';

const json = (v, status = 200) => new Response(JSON.stringify(v), { status });
function eimer() {
  const m = new Map();
  return { m, get: async (k) => (m.has(k) ? { text: async () => m.get(k) } : null), put: async (k, v) => { m.set(k, v); } };
}
const kiGut = (zaehler) => async (_, msgs) => {
  zaehler.n++;
  const o = JSON.parse(msgs[1].content);
  return { wert: Object.values(o).map((t) => `DE ${t}`) };
};

async function call(path, body, { offen = true, person = true, frageKis, entries = [], find = [], stuecke = [], env = {} } = {}) {
  const real = globalThis.fetch;
  const calls = [];
  globalThis.fetch = async (u, init = {}) => {
    calls.push({ url: String(u), auth: init.headers?.Authorization, body: init.body });
    if (/tresor_status/.test(u)) return json({ allowed: offen });
    if (/tresor_find/.test(u)) return json(find);
    if (/tresor_exhibits/.test(u)) return json(stuecke);
    return json(entries);
  };
  try {
    const url = new URL(`https://w.example${path}`);
    const request = new Request(url, { method: 'POST', body: JSON.stringify(body), headers: { 'X-Supabase-Token': 'a.b.c' } });
    const res = await handleTresorRoutes(request, { SUPABASE_ANON_KEY: 'anon', ...env }, null, url, path, 'POST', {
      frageKis,
      requireActor: async () => (person ? { actor: { uid: 'u1' } } : { response: json({}, 401) }),
    });
    return { status: res.status, out: await res.json(), calls };
  } finally { globalThis.fetch = real; }
}

test('other paths are left alone', async () => {
  assert.equal(await handleTresorRoutes(null, {}, null, null, '/api/tresor', 'POST'), NO_MATCH);
});

test('only people who may open the Tresor, asked with their own token', async () => {
  const z = { n: 0 };
  assert.equal((await call('/api/tresor/uebersetzen', { texte: ['Hello'] }, { person: false, frageKis: kiGut(z) })).status, 401);
  const zu = await call('/api/tresor/uebersetzen', { texte: ['Hello'] }, { offen: false, frageKis: kiGut(z) });
  assert.equal(zu.status, 403);
  assert.equal(zu.calls[0].auth, 'Bearer a.b.c');
  assert.equal(z.n, 0);
});

test('every passage is translated only once', async () => {
  const z = { n: 0 };
  const env = { R2_BUCKET: eimer() };
  const d = { frageKis: kiGut(z) };
  assert.deepEqual(await uebersetze('u1', ['One', 'Two', 'One'], env, null, d), ['DE One', 'DE Two', 'DE One']);
  assert.equal(env.R2_BUCKET.m.size, 2);
  assert.deepEqual(await uebersetze('u1', ['Two', 'One'], env, null, d), ['DE Two', 'DE One']);
  assert.equal(z.n, 1);
  await uebersetze('u1', ['One', 'Three'], env, null, d);
  assert.equal(z.n, 2);
});

test('without a language model the plain model helps, failures stay open and are not kept', async () => {
  const env = { R2_BUCKET: eimer(), AI: { run: async (_, i) => { if (i.text === 'Bad') throw new Error(); return { translated_text: `M ${i.text}` }; } } };
  assert.deepEqual(await uebersetze('u1', ['Good', 'Bad'], env, null, { frageKis: async () => ({ gruende: [] }) }), ['M Good', null]);
  assert.equal(env.R2_BUCKET.m.size, 1);
});

test('lists out of bounds are refused', () => {
  assert.equal(pruefeTexte([]), null);
  assert.equal(pruefeTexte(['  ']), null);
  assert.equal(pruefeTexte([5]), null);
  assert.equal(pruefeTexte(Array(MAX_TEXTE + 1).fill('a')), null);
  assert.equal(pruefeTexte(['a'.repeat(MAX_ZEICHEN + 1)]), null);
  assert.equal(pruefeTexte(Array(5).fill('a'.repeat(1500))), null);
  assert.deepEqual(pruefeTexte([' Hi ']), ['Hi']);
});

test('an incomplete answer does not count', () => {
  assert.deepEqual(leseAntwort('Hier: {"1":"a","2":"b"}', 2), ['a', 'b']);
  assert.equal(leseAntwort('{"1":"a"}', 2), null);
  assert.equal(leseAntwort('nichts', 1), null);
});

test('a question becomes search words', () => {
  assert.equal(suchworte('Was wurde über MKUltra und die CIA vernichtet?'), 'mkultra or cia or vernichtet');
  assert.equal(suchworte('Wer ist das?'), '');
});

test('the answer comes from the files and names them', async () => {
  const find = [{ id: 'a1' }, { id: 'b2' }];
  const entries = [{ id: 'b2', title: 'Zwei', summary: 's', analysis: '', counter: '', evidence: 'belegt' },
    { id: 'a1', title: 'Eins', summary: 's', analysis: '', counter: 'Zweifel', evidence: 'umstritten' }];
  let gesehen = '';
  const ki = (antwort) => async (_, msgs, o) => { gesehen = msgs[1].content; return { wert: o.pruefe(antwort) }; };
  const gut = await call('/api/tresor/frage', { frage: 'Was war mit MKUltra?' }, { find, entries, frageKis: ki('Es war so [2].') });
  assert.deepEqual(gut.out, { antwort: 'Es war so [2].', quellen: [{ nr: 2, id: 'b2', titel: 'Zwei' }] });
  assert.match(gesehen, /\[1\] Eins[\s\S]*Die andere Seite: Zweifel[\s\S]*\[2\] Zwei/);
  for (const schlecht of ['Ohne Quelle.', 'Falsch [7].']) {
    assert.equal((await call('/api/tresor/frage', { frage: 'Was war mit MKUltra?' }, { find, entries, frageKis: ki(schlecht) })).status, 503);
  }
  const stuecke = [{ entry_id: 'b2', part: 'kapitel', title: 'Lang', body: 'Tiefe' }, { entry_id: 'b2', part: 'andere', title: 'Zeuge', body: 'sagt' }];
  await call('/api/tresor/frage', { frage: 'Was war mit MKUltra?' }, { find, entries, stuecke, frageKis: ki('Ja [2].') });
  assert.match(gesehen, /\[2\] Zwei[\s\S]*Die andere Version: Zeuge\. sagt\nLang\. Tiefe/);
  const leer = await call('/api/tresor/frage', { frage: 'Was war mit Xyz?' }, { frageKis: ki('x [1]') });
  assert.match(leer.out.antwort, /nichts im Tresor/);
  assert.equal((await call('/api/tresor/frage', { frage: 'ab' }, {})).status, 400);
});

test('nobody gets a wording that came from the request of another person', async () => {
  const z = { n: 0 };
  const env = { R2_BUCKET: eimer() };
  await uebersetze('u1', ['One'], env, null, { frageKis: kiGut(z) });
  assert.deepEqual(await uebersetze('u2', ['One'], env, null, { frageKis: async () => ({ wert: ['Eins'] }) }), ['Eins']);
  assert.deepEqual(await uebersetze('u1', ['One'], env, null, { frageKis: kiGut(z) }), ['DE One']);
});

test('a doubtful translation is not kept', async () => {
  assert.equal(glaubhaft('He paid 4500 dollars', 'Er zahlte 4500 Dollar'), true);
  assert.equal(glaubhaft('He paid 4500 dollars', 'Er zahlte 9999 Dollar'), false);
  assert.equal(glaubhaft('a'.repeat(200), 'kurz'), false);
  const env = { R2_BUCKET: eimer() };
  await uebersetze('u1', ['Paid 4500'], env, null, { frageKis: async () => ({ wert: ['Nichts bezahlt'] }) });
  assert.equal(env.R2_BUCKET.m.size, 0);
});
