import test, { afterEach } from 'node:test';
import assert from 'node:assert/strict';

import worker from './api-worker.js';
import { antwortText, befehl, gleich, sauber, themaVon } from './src/routes/telegram.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });
const call = (path, init = {}, env = {}) =>
  worker.fetch(new Request(`https://worker.test${path}`, init), env, { waitUntil() {} });
const ROW = { kanal: 'weltenbibliothekpdf', msg_id: 42, titel: 'Atlantis <Platon>', themen: ['Hochkulturen'], art: 'pdf', datum: null };

test('search words are cleaned and need two letters', () => {
  assert.equal(sauber(' Atlantis* (Platon) '), 'Atlantis Platon');
  assert.equal(sauber('a'), null);
  assert.equal(sauber('%_'), null);
  assert.equal(sauber('x'.repeat(200)).length, 80);
});

test('topics are known with or without #', () => {
  assert.equal(themaVon('#hochkulturen'), 'Hochkulturen');
  assert.equal(themaVon('FREIEENERGIE'), 'FreieEnergie');
  assert.equal(themaVon('#Unsinn'), null);
});

test('bot commands are understood, also with the bot name', () => {
  assert.deepEqual(befehl('/suche Atlantis'), { art: 'suche', q: 'Atlantis', thema: null });
  assert.deepEqual(befehl('/suche@WeltenbibliothekSucheBot #Religion Templer'), { art: 'suche', q: 'Templer', thema: 'Religion' });
  assert.deepEqual(befehl('/themen'), { art: 'themen' });
  assert.deepEqual(befehl('/start'), { art: 'stoebern', ziel: { art: 's' } });
  assert.deepEqual(befehl('/start k4'), { art: 'stoebern', ziel: { art: 'k', ki: 4 } });
  assert.deepEqual(befehl('/stoebern'), { art: 'stoebern', ziel: { art: 's' } });
  assert.deepEqual(befehl('/hilfe'), { art: 'hilfe' });
  assert.equal(befehl('Hallo zusammen'), null);
});

test('the answer links every hit and escapes titles', () => {
  const t = antwortText([ROW], 'Atlantis', null);
  assert.match(t, /href="https:\/\/t\.me\/weltenbibliothekpdf\/42"/);
  assert.match(t, /Atlantis &lt;Platon&gt;/);
  assert.match(t, /PDF-Bücher/);
  assert.match(antwortText([], 'xyz', null), /nichts gefunden/);
});

test('secrets compare only when equal and not empty', () => {
  assert.equal(gleich('abc', 'abc'), true);
  assert.equal(gleich('abc', 'abd'), false);
  assert.equal(gleich('', ''), false);
  assert.equal(gleich(null, 'x'), false);
});

test('app search returns hits with link and channel name', async () => {
  let body;
  globalThis.fetch = async (url, init) => {
    assert.match(String(url), /rpc\/telegram_suche$/);
    body = JSON.parse(init.body);
    return new Response(JSON.stringify([ROW]), { status: 200 });
  };
  const res = await call('/api/telegram/suche?q=Atlantis&thema=%23hochkulturen&kanal=boese');
  const data = await res.json();
  assert.equal(body.q, 'Atlantis');
  assert.equal(body.thema, 'Hochkulturen');
  assert.equal(body.kanal_filter, null);
  assert.equal(data.treffer[0].link, 'https://t.me/weltenbibliothekpdf/42');
  assert.equal(data.treffer[0].kanal_name, 'PDF-Bücher');
});

test('app search without words asks for a word', async () => {
  const data = await (await call('/api/telegram/suche?q=a')).json();
  assert.match(data.error, /Suchwort/);
  assert.deepEqual(data.treffer, []);
});

test('bot webhook refuses a wrong secret', async () => {
  const res = await call('/api/telegram/bot', { method: 'POST', body: '{}', headers: { 'X-Telegram-Bot-Api-Secret-Token': 'falsch' } },
    { TELEGRAM_BOT_TOKEN: 't', TG_WEBHOOK_SECRET: 'richtig' });
  assert.equal(res.status, 403);
});

test('bot answers a search in the chat', async () => {
  const sent = [];
  globalThis.fetch = async (url, init) => {
    if (String(url).includes('telegram_suche')) return new Response(JSON.stringify([ROW]), { status: 200 });
    sent.push(JSON.parse(init.body));
    return new Response('{}', { status: 200 });
  };
  const update = { message: { message_id: 7, chat: { id: -100 }, from: { id: 5 }, text: '/suche Atlantis' } };
  const res = await call('/api/telegram/bot', {
    method: 'POST', body: JSON.stringify(update), headers: { 'X-Telegram-Bot-Api-Secret-Token': 'richtig' },
  }, { TELEGRAM_BOT_TOKEN: 't', TG_WEBHOOK_SECRET: 'richtig' });
  assert.equal(res.status, 200);
  assert.equal(sent.length, 1);
  assert.equal(sent[0].chat_id, -100);
  assert.match(sent[0].text, /t\.me\/weltenbibliothekpdf\/42/);
});

test('index update needs the secret and checks every row', async () => {
  const env = { TG_INDEX_SECRET: 's3cret', SUPABASE_SERVICE_ROLE_KEY: 'k' };
  const denied = await call('/api/telegram/index', { method: 'POST', body: '[]' }, env);
  assert.equal(denied.status, 403);
  const bad = await call('/api/telegram/index', {
    method: 'POST', body: JSON.stringify([{ kanal: 'fremd', msg_id: 1, titel: 'x' }]), headers: { Authorization: 'Bearer s3cret' },
  }, env);
  assert.equal(bad.status, 400);
  let saved;
  globalThis.fetch = async (url, init) => { saved = JSON.parse(init.body); return new Response(null, { status: 201 }); };
  const ok = await call('/api/telegram/index', {
    method: 'POST', body: JSON.stringify([{ ...ROW, themen: ['hochkulturen', 'quatsch'] }]), headers: { Authorization: 'Bearer s3cret' },
  }, env);
  assert.equal(ok.status, 200);
  assert.deepEqual(saved[0].themen, ['Hochkulturen']);
});
