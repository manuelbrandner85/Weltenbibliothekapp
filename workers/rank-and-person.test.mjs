// Run: node --test workers/rank-and-person.test.mjs
// Who may act on whom, and whose data a request may touch.
import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import { _hmacSha256Hex } from './src/lib/auth.js';
import { endLive } from './src/lib/live-admin.js';
import worker from './api-worker.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

const ENV = {
  ADMIN_AUTH_SECRET: 's', SUPABASE_SERVICE_ROLE_KEY: 'k', SUPABASE_JWT_SECRET: 'jwt-secret',
  SUPABASE_URL: 'https://db.invalid', LIVEKIT_API_KEY: 'key', LIVEKIT_API_SECRET: 'secret', LIVEKIT_URL: 'wss://lk.invalid',
};
const ID = (n) => `00000000-0000-4000-8000-00000000000${n}`;
const PEOPLE = [
  { id: ID(1), username: 'Root', role: 'root_admin' },
  { id: ID(2), username: 'Ada', role: 'admin' },
  { id: ID(3), username: 'Mo', role: 'moderator' },
  { id: ID(4), username: 'Uli', role: 'user', auth_uid: ID(9) },
];
const b64 = (s) => Buffer.from(s).toString('base64url');
async function token(sub) {
  const head = `${b64('{"alg":"HS256","typ":"JWT"}')}.${b64(JSON.stringify({ sub, exp: Date.now() / 1000 + 600 }))}`;
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode('jwt-secret'), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  return `${head}.${Buffer.from(await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(head))).toString('base64url')}`;
}

// Answers people by id, sign-in or name; `rows` adds other tables.
function server(rows = {}) {
  const calls = [];
  globalThis.fetch = async (input, init = {}) => {
    const url = decodeURIComponent(String(input.url || input));
    const method = init.method || 'GET';
    calls.push({ method, url, body: typeof init.body === 'string' && init.body.startsWith('{') ? JSON.parse(init.body) : init.body });
    if (method === 'GET' && url.includes('/profiles?')) {
      return Response.json(PEOPLE.filter((p) => url.includes(`username=eq.${p.username}&`) || url.includes(`eq.${p.id}`)
        || (p.auth_uid && url.includes(`auth_uid.eq.${p.auth_uid}`))));
    }
    const t = Object.keys(rows).find((k) => url.includes(`/${k}?`));
    return Response.json(method === 'GET' && t ? rows[t] : []);
  };
  calls.writes = () => calls.filter((x) => x.method !== 'GET');
  return calls;
}
const ctx = { waitUntil() {} };
async function staff(name, path, body, method = 'POST') {
  return worker.fetch(new Request(`https://w${path}`, {
    method,
    headers: {
      'Content-Type': 'application/json', 'X-Admin-Username': name,
      'X-Admin-Token': await _hmacSha256Hex('s', name.toLowerCase()),
    },
    body: JSON.stringify(body),
  }), ENV, ctx);
}
async function member(uid, path, body) {
  return worker.fetch(new Request(`https://w${path}`, {
    method: body ? 'POST' : 'GET',
    headers: { 'Content-Type': 'application/json', ...(uid ? { 'X-Supabase-Token': await token(uid) } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  }), ENV, ctx);
}

test('nobody lifts a block or a mute of a higher rank', async () => {
  const calls = server();
  assert.equal((await staff('Mo', `/api/admin/users/${ID(2)}/unrestrict`, { scopes: ['all'] })).status, 403);
  assert.equal(calls.writes().some((x) => x.url.includes('user_restrictions')), false);
});

test('a request that was answered already stays answered', async () => {
  const calls = server({ account_requests: [{ id: ID(8), type: 'appeal', status: 'approved', user_id: ID(4), username: 'Uli' }] });
  const r = await staff('Ada', `/api/admin/account-requests/${ID(8)}/resolve`, { action: 'approve' });
  assert.equal(r.status, 409);
  assert.equal(calls.writes().length, 0);
});

test('a moderator does not delete an account through a request', async () => {
  const calls = server({ account_requests: [{ id: ID(8), type: 'self_deletion', status: 'pending', user_id: ID(4), username: 'Uli' }] });
  const r = await staff('Mo', `/api/admin/account-requests/${ID(8)}/resolve`, { action: 'approve' });
  assert.equal(r.status, 403);
  assert.equal(calls.some((x) => x.method === 'DELETE'), false);
});

test('a moderator does not end the live of an admin', async () => {
  const run = async (leader) => {
    const calls = [];
    const people = server();
    const db = globalThis.fetch;
    globalThis.fetch = async (input, init = {}) => {
      const url = String(input.url || input);
      if (!url.includes('twirp')) return db(input, init);
      calls.push(url);
      return Response.json(url.endsWith('ListParticipants')
        ? { participants: [{ identity: leader, name: 'x', joined_at: '1' }] } : {});
    };
    const r = await endLive(ENV, { userId: ID(3), username: 'Mo', role: 'moderator' }, 'materie-live');
    return { r, ended: calls.some((u) => u.endsWith('DeleteRoom')), people };
  };
  const admin = await run(ID(2));
  assert.equal(admin.r.status, 403);
  assert.equal(admin.ended, false);
  assert.equal((await run(ID(4))).ended, true);
});

test('devices of somebody else are not shown', async () => {
  server();
  assert.equal((await member(ID(4), `/api/push/debug?user_id=${ID(2)}`)).status >= 400, true);
  assert.equal((await member(null, `/api/push/debug?user_id=${ID(4)}`)).status >= 400, true);
  assert.equal((await member(ID(4), `/api/push/debug?user_id=${ID(4)}`)).status, 200);
});

test('practice entries belong to the signed-in person', async () => {
  const calls = server();
  const body = { userId: ID(2), focusLevel: 'F10' };
  assert.equal((await member(null, '/api/ursprung/gateway-session', body)).status, 401);
  assert.equal(calls.writes().length, 0);
  await member(ID(9), '/api/ursprung/gateway-session', body);
  const w = calls.writes().find((x) => x.url.includes('ursprung_gateway_sessions'));
  assert.equal(w.body.user_id, ID(9));
  assert.equal((await member(null, '/api/ursprung/patterns?userId=x')).status, 401);
});

test('an objection lifts one known area and nothing wider', async () => {
  const appeal = (scope) => server({ account_requests: [{ id: ID(8), type: 'appeal', status: 'pending', user_id: ID(4), username: 'Uli', restriction_scope: scope }] });
  const path = `/api/admin/account-requests/${ID(8)}/resolve`;
  let calls = appeal('chat,livestream');
  assert.notEqual((await staff('Ada', path, { action: 'approve' })).status, 200);
  assert.equal(calls.some((x) => x.method === 'DELETE'), false);
  calls = appeal('chat');
  await staff('Ada', path, { action: 'approve' });
  assert.ok(calls.some((x) => x.method === 'DELETE' && x.url.includes('scope=in.("chat")')));
});
