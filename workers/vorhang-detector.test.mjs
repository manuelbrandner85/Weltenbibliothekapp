// Run: node --test workers/vorhang-detector.test.mjs
import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import worker from './api-worker.js';
import { allowed, cleanFindings, TECHNIQUES } from './src/routes/vorhang_detector.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

const TEXT = 'Nur noch heute! Experten bestätigen: Wer jetzt nicht kauft, verliert alles.';

test('keeps only known techniques with quotes from the text', () => {
  const out = cleanFindings(TEXT, {
    findings: [
      { id: 'zeitdruck', quote: 'nur noch HEUTE', reason: 'Eile' },
      { id: 'autoritaet', quote: 'Experten   bestätigen', reason: 'ohne Namen' },
      { id: 'erfunden', quote: 'Nur noch heute', reason: 'x' },
      { id: 'angst', quote: 'steht gar nicht im Text', reason: 'x' },
      { id: 'angst', quote: 'ab', reason: 'zu kurz' },
      { id: 'zeitdruck', quote: 'Nur noch heute', reason: 'doppelt' },
      'kein Objekt',
    ],
  });
  assert.deepEqual(out.map((f) => f.id), ['zeitdruck', 'autoritaet']);
  assert.equal(out[0].reason, 'Eile');
});

test('accepts a bare list and caps reasons', () => {
  const out = cleanFindings(TEXT, [{ id: 'angst', quote: 'verliert alles', reason: 'r'.repeat(500) }]);
  assert.equal(out.length, 1);
  assert.equal(out[0].reason.length, 240);
});

test('garbage from the AI gives no findings', () => {
  assert.deepEqual(cleanFindings(TEXT, null), []);
  assert.deepEqual(cleanFindings(TEXT, 'Hallo'), []);
});

test('rate limit per address and minute', () => {
  const t = 1_000_000;
  for (let i = 0; i < 12; i++) assert.equal(allowed('k', t + i), true);
  assert.equal(allowed('k', t + 20), false);
  assert.equal(allowed('k', t + 61_000), true);
});

test('eighteen techniques', () => {
  assert.equal(Object.keys(TECHNIQUES).length, 18);
});

const post = async (path, body, ip = '10.0.0.1') => {
  const r = await worker.fetch(new Request(`https://api.example${path}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'CF-Connecting-IP': ip },
    body: JSON.stringify(body),
  }), {}, { waitUntil() {} });
  return { status: r.status, body: await r.json() };
};

test('short text is refused before any AI call', async () => {
  globalThis.fetch = async () => { throw new Error('no network in this test'); };
  const r = await post('/api/vorhang/manipulation', { text: 'kurz' }, '10.0.0.2');
  assert.equal(r.status, 400);
});

test('without any AI the route says it is busy', async () => {
  globalThis.fetch = async () => { throw new Error('no network in this test'); };
  const r = await post('/api/vorhang/manipulation', { text: TEXT }, '10.0.0.3');
  assert.equal(r.status, 503);
  const s = await post('/api/vorhang/screenshot-text', { imageBase64: 'AAAA' }, '10.0.0.3');
  assert.equal(s.status, 503);
});
