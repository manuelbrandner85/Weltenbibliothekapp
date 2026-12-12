// Run: node --test workers/botschaften.test.mjs
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { afterEach, test } from 'node:test';
import worker from './api-worker.js';
import { ANTWORTEN, FAELLE, cleanResult, voteHash } from './src/routes/botschaften.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

const GUEST = 'abcdefgh12345678';
const b64 = (s) => Buffer.from(s).toString('base64url');

async function token(sub, secret = 'jwt-secret') {
  const head = `${b64(JSON.stringify({ alg: 'HS256', typ: 'JWT' }))}.${b64(JSON.stringify({ sub, exp: Date.now() / 1000 + 600 }))}`;
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  return `${head}.${Buffer.from(await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(head))).toString('base64url')}`;
}

function makeEnv(extra = {}) {
  const keys = [];
  return {
    keys,
    ADMIN_AUTH_SECRET: 'server-secret',
    SUPABASE_SERVICE_ROLE_KEY: 'service-key',
    SUPABASE_JWT_SECRET: 'jwt-secret',
    SUPABASE_URL: 'https://db.test',
    LIVE_GUEST_LIMITER: { limit: async ({ key }) => { keys.push(key); return { success: true }; } },
    ...extra,
  };
}

/// Plays the two database functions of migration v156.
function fakeDb() {
  const rows = new Map();
  globalThis.fetch = async (url, init) => {
    assert.ok(String(url).startsWith('https://db.test/rest/v1/rpc/botschaft_'), String(url));
    const a = JSON.parse(init.body);
    if (String(url).endsWith('botschaft_abstimmen')) rows.set(`${a.p_fall}|${a.p_person}`, a.p_antwort);
    const eigene = rows.get(`${a.p_fall}|${a.p_person}`);
    if (!eigene) return Response.json(null);
    const summen = {};
    for (const [k, v] of rows) if (k.startsWith(`${a.p_fall}|`)) summen[v] = (summen[v] || 0) + 1;
    return Response.json({ eigene, summen });
  };
  return rows;
}

async function call(env, { fall = FAELLE[0], antwort, headers = { 'X-Device-ID': GUEST }, body } = {}) {
  const post = antwort !== undefined || body !== undefined;
  const r = await worker.fetch(new Request(
    `https://worker.test/api/botschaften/stimmen${post ? '' : `?fall=${fall}`}`,
    {
      method: post ? 'POST' : 'GET',
      headers: { 'CF-Connecting-IP': '203.0.113.7', 'Content-Type': 'application/json', ...headers },
      body: post ? (body ?? JSON.stringify({ fall, antwort })) : undefined,
    },
  ), env, { waitUntil() {} });
  return { status: r.status, body: await r.json() };
}

test('no numbers before the own vote', async () => {
  fakeDb();
  const env = makeEnv();
  await call(env, { antwort: 'zufall', headers: { 'X-Device-ID': 'another-guest-0001' } });
  const r = await call(env);
  assert.equal(r.status, 200);
  assert.deepEqual(r.body, { fall: FAELLE[0], eigene: null });
});

test('one changeable vote per person and case', async () => {
  const rows = fakeDb();
  const env = makeEnv();
  await call(env, { antwort: 'absicht' });
  const r = await call(env, { antwort: 'zufall' });
  assert.equal(rows.size, 1);
  assert.deepEqual(r.body, {
    fall: FAELLE[0], eigene: 'zufall', summen: { absicht: 0, zufall: 1, nichts: 0, unklar: 0 }, gesamt: 1,
  });
  await call(env, { antwort: 'zufall', headers: { 'X-Device-ID': 'another-guest-0001' } });
  assert.equal((await call(env)).body.gesamt, 2);
});

test('a verified account counts, whatever device id is sent along', async () => {
  const rows = fakeDb();
  const env = makeEnv();
  const t = await token('user-1');
  await call(env, { antwort: 'nichts', headers: { 'X-Supabase-Token': t, 'X-Device-ID': GUEST } });
  await call(env, { antwort: 'unklar', headers: { 'X-Supabase-Token': t, 'X-Device-ID': 'another-guest-0001' } });
  assert.equal(rows.size, 1);
});

test('a forged token does not vote for the account', async () => {
  const rows = fakeDb();
  const env = makeEnv();
  const forged = await token('user-1', 'wrong-secret');
  assert.equal((await call(env, { antwort: 'nichts', headers: { 'X-Supabase-Token': forged } })).status, 400);
  assert.equal(rows.size, 0);
});

test('ids never reach the database or the answer, and differ per case', async () => {
  const rows = fakeDb();
  const r1 = await call(makeEnv(), { antwort: 'zufall' });
  await call(makeEnv(), { fall: FAELLE[1], antwort: 'zufall' });
  const people = [...rows.keys()].map((k) => k.split('|')[1]);
  assert.equal(new Set(people).size, 2);
  for (const p of people) assert.match(p, /^[0-9a-f]{64}$/);
  assert.ok(![...rows.keys()].join().includes(GUEST));
  const text = JSON.stringify(r1.body);
  assert.ok(!text.includes(GUEST) && !people.some((p) => text.includes(p)));
  assert.notEqual(await voteHash('a', 'guest:x', 'f'), await voteHash('b', 'guest:x', 'f'));
});

test('unknown cases, answers, ids and bodies are refused', async () => {
  const rows = fakeDb();
  const env = makeEnv();
  assert.equal((await call(env, { fall: 'gibt_es_nicht' })).status, 400);
  assert.equal((await call(env, { fall: '__proto__', antwort: 'zufall' })).status, 400);
  assert.equal((await call(env, { antwort: 'belegt' })).status, 400);
  assert.equal((await call(env, { antwort: ['zufall'] })).status, 400);
  assert.equal((await call(env, { antwort: 'zufall', headers: {} })).status, 400);
  assert.equal((await call(env, { antwort: 'zufall', headers: { 'X-Device-ID': 'kurz' } })).status, 400);
  assert.equal((await call(env, { body: 'kein json' })).status, 400);
  assert.equal((await call(env, { body: 'null' })).status, 400);
  assert.equal((await call(env, { body: JSON.stringify({ fall: FAELLE[0], antwort: 'zufall', x: 'a'.repeat(600) }) })).status, 400);
  assert.equal(rows.size, 0);
});

test('the limit fails closed and has its own key', async () => {
  const rows = fakeDb();
  const full = makeEnv({ LIVE_GUEST_LIMITER: { limit: async () => ({ success: false }) } });
  assert.equal((await call(full, { antwort: 'zufall' })).status, 429);
  assert.equal((await call(makeEnv({ LIVE_GUEST_LIMITER: undefined }), { antwort: 'zufall' })).status, 503);
  assert.equal((await call(makeEnv({ ADMIN_AUTH_SECRET: undefined }), { antwort: 'zufall' })).status, 503);
  assert.equal(rows.size, 0);
  const env = makeEnv();
  await call(env, { antwort: 'zufall' });
  assert.deepEqual(env.keys, ['botschaft-POST:203.0.113.7']);
});

test('a database error is a plain message', async () => {
  globalThis.fetch = async () => new Response('secret detail', { status: 500 });
  const r = await call(makeEnv(), { antwort: 'zufall' });
  assert.equal(r.status, 503);
  assert.ok(!JSON.stringify(r.body).includes('secret detail'));
});

test('only known answers leave the server', () => {
  const r = cleanResult('x', { eigene: 'zufall', summen: { zufall: '3', person: 9, absicht: -1 }, person: 'abc' });
  assert.deepEqual(r, { fall: 'x', eigene: 'zufall', summen: { absicht: 0, zufall: 3, nichts: 0, unklar: 0 }, gesamt: 3 });
});

test('app, worker and database know the same cases and answers', () => {
  const read = (p) => readFileSync(new URL(p, import.meta.url), 'utf8');
  const dart = ['faelle', 'faelle_zeichen'].map((f) => read(`../lib/data/versteckte_botschaften/${f}.dart`)).join('\n');
  const ids = dart.split('  BotschaftFall(').slice(1)
    .filter((b) => !b.includes('abstimmung: false'))
    .map((b) => b.match(/^ {4}id: '([a-z0-9_]+)'/m)[1]);
  assert.deepEqual(ids, FAELLE);
  const sql = read('../supabase/migrations/20261213_v156_botschaften_stimmen.sql');
  assert.ok(sql.includes(`IN (${ANTWORTEN.map((a) => `'${a}'`).join(', ')})`));
  assert.match(sql, /ENABLE ROW LEVEL SECURITY/);
  assert.ok(read('../.github/workflows/apply_migrations.yml').includes('20261213_v156_botschaften_stimmen.sql'));
});
