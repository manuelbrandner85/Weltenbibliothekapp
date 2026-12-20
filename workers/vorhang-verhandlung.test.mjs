// Run: node --test workers/vorhang-verhandlung.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import worker from './api-worker.js';
import { cleanAnswer, cleanRequest, MOVES } from './src/routes/vorhang_verhandlung.js';

const BODY = {
  szenario: {
    titel: 'Gebrauchtwagen kaufen', rolle: 'Du kaufst ein Auto.', gegenueber: 'Herr Krause',
    taktik: 'Anker', einheit: '€', du_willst_mehr: false, angebot: 9800, grenze_gegenueber: 8300,
  },
  verlauf: [{ von: 'gegenueber', text: '9800 € ist ein Schnäppchen.' }],
  text: 'Vergleichbare Autos kosten online etwa 8500 €.',
};

const limiter = (ok = true) => ({ calls: 0, async limit() { this.calls++; return { success: ok }; } });
const fakeAi = (answer) => ({ async run() { return { response: answer }; } });

const post = async (body, env) => {
  const r = await worker.fetch(new Request('https://api.example/api/vorhang/verhandlung', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'CF-Connecting-IP': '203.0.113.9' },
    body: typeof body === 'string' ? body : JSON.stringify(body),
  }), env, { waitUntil() {} });
  return { status: r.status, body: await r.json() };
};

test('without limiter or AI the route stays closed', async () => {
  assert.equal((await post(BODY, {})).status, 503);
  assert.equal((await post(BODY, { AI: fakeAi('{}') })).status, 503);
});

test('the limiter can refuse', async () => {
  const r = await post(BODY, { DETECTOR_LIMITER: limiter(false), AI: fakeAi('{}') });
  assert.equal(r.status, 429);
});

test('broken, empty and oversized requests are refused', async () => {
  const env = { DETECTOR_LIMITER: limiter(), AI: fakeAi('{}') };
  assert.equal((await post('kein json', env)).status, 400);
  assert.equal((await post({ ...BODY, text: '   ' }, env)).status, 400);
  assert.equal((await post({ text: 'hallo' }, env)).status, 400);
  assert.equal((await post({ ...BODY, text: 'x'.repeat(20000) }, env)).status, 413);
});

test('the AI answers the very first sentence without a played round', async () => {
  const env = { DETECTOR_LIMITER: limiter(), AI: fakeAi('{"antwort":"Hm, das ist wenig.","angebot":9500}') };
  for (const verlauf of [[], undefined]) {
    const r = await post({ ...BODY, verlauf }, env);
    assert.equal(r.status, 200);
    assert.match(JSON.stringify(r.body), /das ist wenig/);
  }
});

test('request is trimmed and the history capped', () => {
  const r = cleanRequest({
    ...BODY,
    text: 'y'.repeat(1000),
    verlauf: Array.from({ length: 30 }, (_, i) => ({ von: i % 2 ? 'du' : 'x', text: `z${i}` })),
  });
  assert.equal(r.text.length, 400);
  assert.equal(r.verlauf.length, 12);
  assert.equal(r.verlauf[0].text, 'z18');
  assert.deepEqual(r.verlauf.slice(0, 2).map((z) => z.von), ['gegenueber', 'du']);
});

test('answer offer stays between last offer and hidden limit', () => {
  const req = cleanRequest(BODY);
  assert.equal(cleanAnswer({ antwort: 'Na gut.', angebot: 7000 }, req).angebot, 8300);
  assert.equal(cleanAnswer({ antwort: 'Nein.', angebot: 12000 }, req).angebot, 9800);
  assert.equal(cleanAnswer({ antwort: 'Hm.', angebot: 'viel' }, req).angebot, null);
  assert.equal(cleanAnswer({ antwort: 'Hm.', taktik_erkannt: 'erfunden' }, req).taktik_erkannt, null);
  assert.equal(cleanAnswer({ antwort: 'Hm.', taktik_erkannt: 'toString' }, req).taktik_erkannt, null);
  assert.equal(cleanAnswer({ antwort: '' }, req), null);
  assert.ok('kriterium' in MOVES);
});

test('valid answer goes out cleaned', async () => {
  const env = {
    DETECTOR_LIMITER: limiter(),
    AI: fakeAi(JSON.stringify({ antwort: 'Gut, 9200 € kann ich machen.', angebot: 9200, taktik_erkannt: 'kriterium' })),
  };
  const r = await post(BODY, env);
  assert.equal(r.status, 200);
  assert.deepEqual(r.body, { antwort: 'Gut, 9200 € kann ich machen.', angebot: 9200, taktik_erkannt: 'kriterium' });
});

test('unusable AI answer is a 503', async () => {
  const env = { DETECTOR_LIMITER: limiter(), AI: fakeAi('kein json') };
  assert.equal((await post(BODY, env)).status, 503);
});
