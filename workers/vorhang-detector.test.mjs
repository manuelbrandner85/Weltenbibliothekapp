// Run: node --test workers/vorhang-detector.test.mjs
import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import worker from './api-worker.js';
import { cleanFindings, readBounded, TECHNIQUES } from './src/routes/vorhang_detector.js';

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

test('reading stops at the limit, whatever the length header says', async () => {
  const req = (body, len) => new Request('https://x/', {
    method: 'POST', body, headers: len ? { 'Content-Length': String(len) } : {},
  });
  assert.equal(await readBounded(req('hallo'), 10), 'hallo');
  await assert.rejects(readBounded(req('x'.repeat(50)), 10));
  await assert.rejects(readBounded(req('x', 999999), 10));
});

test('eighteen techniques', () => {
  assert.equal(Object.keys(TECHNIQUES).length, 18);
});

const limiter = (ok = true) => ({ calls: 0, async limit() { this.calls++; return { success: ok }; } });
const fakeAi = (answer) => ({ async run() { return { response: answer }; } });

const post = async (path, body, env) => {
  const r = await worker.fetch(new Request(`https://api.example${path}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'CF-Connecting-IP': '2001:db8:1:2:3:4:5:6' },
    body: typeof body === 'string' ? body : JSON.stringify(body),
  }), env, { waitUntil() {} });
  return { status: r.status, body: await r.json() };
};

test('without limiter or AI the route stays closed', async () => {
  assert.equal((await post('/api/vorhang/manipulation', { text: TEXT }, {})).status, 503);
  assert.equal((await post('/api/vorhang/manipulation', { text: TEXT },
    { AI: fakeAi('{}') })).status, 503);
});

test('the limiter can refuse', async () => {
  const r = await post('/api/vorhang/manipulation', { text: TEXT },
    { DETECTOR_LIMITER: limiter(false), AI: fakeAi('{}') });
  assert.equal(r.status, 429);
});

test('short and oversized texts are refused', async () => {
  const env = { DETECTOR_LIMITER: limiter(), AI: fakeAi('{}') };
  assert.equal((await post('/api/vorhang/manipulation', { text: 'kurz' }, env)).status, 400);
  assert.equal((await post('/api/vorhang/manipulation', { text: 'x'.repeat(70000) }, env)).status, 413);
  assert.equal((await post('/api/vorhang/manipulation', 'kein json', env)).status, 400);
});

test('AI answer is cleaned before it goes out', async () => {
  const env = {
    DETECTOR_LIMITER: limiter(),
    AI: fakeAi(JSON.stringify({ findings: [
      { id: 'zeitdruck', quote: 'Nur noch heute', reason: 'Eile' },
      { id: 'angst', quote: 'erfunden', reason: 'x' },
    ] })),
  };
  const r = await post('/api/vorhang/manipulation', { text: TEXT }, env);
  assert.equal(r.status, 200);
  assert.deepEqual(r.body.findings.map((f) => f.id), ['zeitdruck']);
});

test('screenshot text comes back trimmed', async () => {
  const env = { DETECTOR_LIMITER: limiter(), AI: fakeAi('  Nur noch heute!  ') };
  const r = await post('/api/vorhang/screenshot-text', { imageBase64: 'AAAA' }, env);
  assert.equal(r.status, 200);
  assert.equal(r.body.text, 'Nur noch heute!');
});
