// Run: node --test workers/ursprung-ziele.test.mjs
// Deleting a six-step goal: only signed in, only the own one.
import { test } from 'node:test';
import assert from 'node:assert/strict';

import worker from './api-worker.js';

const ME = '11111111-1111-4111-8111-111111111111';
const OTHER = '22222222-2222-4222-8222-222222222222';
const GOAL = '33333333-3333-4333-8333-333333333333';
const ENV = { SUPABASE_SERVICE_ROLE_KEY: 'service-key', SUPABASE_ANON_KEY: 'anon-key', SUPABASE_JWT_SECRET: 'jwt-secret' };

const b64 = (s) => Buffer.from(s).toString('base64url');
async function token(sub) {
  const head = `${b64(JSON.stringify({ alg: 'HS256', typ: 'JWT' }))}.${b64(JSON.stringify({ sub, role: 'authenticated', exp: Date.now() / 1000 + 600 }))}`;
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode('jwt-secret'), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  return `${head}.${Buffer.from(await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(head))).toString('base64url')}`;
}

// One goal in the table, owned by ME.
async function remove({ sub = ME, signed = true, id = GOAL, env = ENV, dbStatus = 200 } = {}) {
  const real = globalThis.fetch;
  const deletes = [];
  globalThis.fetch = async (u, init = {}) => {
    const url = new URL(String(u));
    if (!url.pathname.endsWith('/ursprung_patterns')) return new Response('[]', { status: 200 });
    deletes.push({ url, init });
    const hit = url.searchParams.get('id') === `eq.${GOAL}` && url.searchParams.get('user_id') === `eq.${ME}`;
    return new Response(JSON.stringify(dbStatus === 200 ? (hit ? [{ id: GOAL }] : []) : { message: 'secret detail' }), { status: dbStatus });
  };
  try {
    const headers = { 'CF-Connecting-IP': '203.0.113.9' };
    if (signed) headers['X-Supabase-Token'] = await token(sub);
    const res = await worker.fetch(new Request(`https://api.example/api/ursprung/ziele/${id}`, { method: 'DELETE', headers }), env, { waitUntil() {} });
    return { status: res.status, text: await res.text(), deletes };
  } finally { globalThis.fetch = real; }
}

test('the own goal is deleted', async () => {
  const r = await remove();
  assert.equal(r.status, 200);
  assert.equal(r.deletes.length, 1);
  assert.equal(r.deletes[0].init.method, 'DELETE');
  assert.equal(r.deletes[0].url.searchParams.get('user_id'), `eq.${ME}`);
});

test('without a sign-in nothing is deleted', async () => {
  const r = await remove({ signed: false });
  assert.equal(r.status, 401);
  assert.equal(r.deletes.length, 0);
});

test('a goal of someone else stays', async () => {
  const r = await remove({ sub: OTHER });
  assert.equal(r.status, 404);
  assert.equal(r.deletes[0].url.searchParams.get('user_id'), `eq.${OTHER}`);
});

test('a broken id never reaches the table', async () => {
  const r = await remove({ id: 'alle' });
  assert.equal(r.status, 400);
  assert.equal(r.deletes.length, 0);
});

test('missing key and a table error give a friendly answer', async () => {
  assert.equal((await remove({ env: {} })).status, 503);
  const r = await remove({ dbStatus: 500 });
  assert.equal(r.status, 502);
  assert.ok(!r.text.includes('secret detail'));
});
