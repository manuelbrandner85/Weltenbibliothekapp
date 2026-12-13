import assert from 'node:assert/strict';
import { beforeEach, test } from 'node:test';
import { erneuereModelle, frageKis, kandidaten, vergiss } from './src/lib/ki-kette.js';
import { antwortText, waehleModelle } from './src/lib/ki-modelle.js';
import { aiJson } from './src/lib/ai.js';

beforeEach(vergiss);
const frei = { prompt: '0', completion: '0' };
const schlaf = (ms) => new Promise((r) => setTimeout(r, ms));
const ki = (modell, f) => ({ name: 'x', modell, frage: f });

async function mitFetch(f, tu) {
  const alt = globalThis.fetch;
  globalThis.fetch = async (u, o = {}) => f(String(u), o);
  try { return await tu(); } finally { globalThis.fetch = alt; }
}
const antwort = (t) => Response.json({ choices: [{ message: { content: t } }] });

test('only models that are free for good are chosen, the best ones first', () => {
  const ids = waehleModelle('openrouter', [
    { id: 'google/gemma-4-31b-it:free', pricing: frei },
    { id: 'nvidia/nemotron-3-ultra-550b-a55b:free', pricing: frei },
    { id: 'neu/riese-400b:free', pricing: frei },
    { id: 'a/laeuft-ab-500b:free', pricing: frei, expiration_date: '2027-01-01' },
    { id: 'a/kostet-500b:free', pricing: { prompt: '0.1', completion: '0' } },
    { id: 'stealth/geheim-300b', pricing: frei },
    { id: 'liquid/lfm-3-1.7b:free', pricing: frei },
    { id: 'scaledown/toolcall:free', pricing: frei },
  ], 9);
  assert.deepEqual(ids, ['nvidia/nemotron-3-ultra-550b-a55b:free', 'google/gemma-4-31b-it:free', 'neu/riese-400b:free']);
  assert.deepEqual(waehleModelle('groq', [{ id: 'whisper-large-v3' }, { id: 'qwen/qwen4.1-35b' }, { id: 'openai/gpt-oss-120b' }, { id: 'meta-llama/llama-prompt-guard-2-86m' }, { id: 'alt-70b', active: false }]),
    ['openai/gpt-oss-120b', 'qwen/qwen4.1-35b']);
  assert.deepEqual(waehleModelle('gemini', [{ id: 'models/gemini-pro-latest' }, { id: 'models/gemini-flash-latest' }]), ['gemini-flash-latest']);
  assert.deepEqual(waehleModelle('kilo', null), []);
});

test('new models are found by themselves, a silent provider keeps its old ones', async () => {
  let datei = null;
  const env = { GROQ_API_KEY: 'a', R2_BUCKET: { get: async () => datei && { json: async () => JSON.parse(datei) }, put: async (_k, v) => { datei = v; } } };
  await mitFetch((u) => (u.includes('groq') ? Response.json({ data: [{ id: 'qwen/qwen5.2-90b' }] }) : new Response('', { status: 500 })), () => erneuereModelle(env));
  const liste = await kandidaten(env, { offen: true });
  assert.equal(liste[0].modell, 'qwen/qwen5.2-90b');
  assert.ok(liste.some((k) => k.name === 'kilo'));
});

test('private texts stay with providers that do not train on them', async () => {
  const env = { GROQ_API_KEY: 'a', GEMINI_API_KEY: 'b', OPENROUTER_API_KEY: 'c', CEREBRAS_API_KEY: 'd', AI: {} };
  const namen = async (o) => [...new Set((await kandidaten(env, o)).map((k) => k.name))].sort();
  assert.deepEqual(await namen({ privat: true }), ['cerebras', 'groq', 'workers-ai']);
  assert.ok(!(await namen({})).includes('kilo'));
  assert.ok((await kandidaten(env)).filter((k) => k.name === 'openrouter').every((k) => k.modell.startsWith('google/')));
  assert.ok((await namen({ offen: true })).includes('kilo'));
});

test('a slow AI does not block, the next one answers', async () => {
  const r = await frageKis({}, [], { staffel: 20, kis: [ki('lahm', async () => { await schlaf(400); return 'spät'; }), ki('flink', async () => 'da')] });
  assert.equal(r.wert, 'da');
  assert.equal(r.modell, 'x: flink');
});

test('unusable answers count as failure, all reasons are named, time is limited', async () => {
  const r = await frageKis({}, [], { pruefe: () => null, kis: [ki('a', async () => 'Quatsch'), ki('b', async () => { throw Object.assign(new Error(), { grund: 'Gratis-Limit erreicht' }); })] });
  assert.deepEqual(r.gruende, ['x: Antwort unbrauchbar', 'x: Gratis-Limit erreicht']);
  const t = Date.now();
  const s = await frageKis({}, [], { gesamt: 60, kis: [ki('ewig', () => schlaf(1000))] });
  assert.deepEqual(s.gruende, ['zu langsam']);
  assert.ok(Date.now() - t < 500);
  assert.deepEqual(await frageKis({}, [], { kis: [] }), { gruende: [] });
});

test('a model that is gone or used up is left alone for a while', async () => {
  const gefragt = [];
  const env = { GROQ_API_KEY: 'a' };
  await mitFetch((_u, o) => {
    const m = JSON.parse(o.body).model; gefragt.push(m);
    return m.includes('120b') ? new Response('', { status: 404 }) : antwort('<think>hm</think>{"ok":1}');
  }, async () => {
    assert.deepEqual(await aiJson(env, 's', 'u'), { ok: 1 });
    assert.deepEqual(await aiJson(env, 's', 'u'), { ok: 1 });
  });
  assert.equal(gefragt.filter((m) => m.includes('120b')).length, 1);
});

test('reads plain, split and thinking answers', () => {
  assert.equal(antwortText({ choices: [{ message: { content: [{ text: 'a' }, { text: 'b' }] } }] }), 'ab');
  assert.equal(antwortText({}), '');
});
