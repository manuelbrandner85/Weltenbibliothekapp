// Linking an older profile row to a sign-in: team only, every refusal
// passed on, audited, and the save answer files a request (migration v208).
import { test } from 'node:test';
import assert from 'node:assert/strict';

import { handleAdminRoutes } from './src/routes/admin/index.js';
import { handleProfileRoutes } from './src/routes/profile.js';
import { _hmacSha256Hex } from './src/lib/auth.js';
import { LINK_RESULTS, linkProfile } from './src/lib/profile-link.js';

const ROW = '33333333-3333-4333-8333-333333333333';
const UID = '44444444-4444-4444-8444-444444444444';
const REQ = '55555555-5555-4555-8555-555555555555';
const ENV = {
  ADMIN_AUTH_SECRET: 's', SUPABASE_SERVICE_ROLE_KEY: 'service-key', SUPABASE_ANON_KEY: 'anon-key',
  SUPABASE_URL: 'https://db.example', SUPABASE_JWT_SECRET: 'jwt-secret',
};

// role: the caller's role in profiles; result: what the database answers.
function stub({ role = 'admin', result = 'linked', rpcStatus = 200 } = {}) {
  const real = globalThis.fetch;
  const calls = [];
  globalThis.fetch = async (u, init = {}) => {
    const url = String(u);
    calls.push({ url, method: init.method || 'GET', body: init.body ? String(init.body) : '' });
    if (url.includes('/profiles?username=')) {
      return new Response(JSON.stringify([{ id: 'aaaaaaaa-0000-4000-8000-000000000009', role, username: 'chef' }]));
    }
    if (url.includes('/rpc/link_profile_auth_uid')) {
      return new Response(JSON.stringify(result), { status: rpcStatus });
    }
    return new Response('[]', { status: 200 });
  };
  return { calls, restore: () => { globalThis.fetch = real; } };
}

async function link(body, { signed = true, env = ENV, path = `/api/admin/profiles/${ROW}/link` } = {}) {
  const headers = { 'Content-Type': 'application/json' };
  if (signed) {
    headers['X-Admin-Username'] = 'chef';
    headers['X-Admin-Token'] = await _hmacSha256Hex('s', 'chef');
  }
  const req = new Request(`https://w.example${path}`, { method: 'POST', headers, body: JSON.stringify(body) });
  return handleAdminRoutes(req, env, { waitUntil() {} }, new URL(req.url), path, 'POST');
}

test('link needs verified team headers', async () => {
  const f = stub();
  try {
    const res = await link({ auth_uid: UID }, { signed: false });
    assert.equal(res.status, 403);
    assert.equal(f.calls.filter((c) => c.url.includes('link_profile_auth_uid')).length, 0);
  } finally { f.restore(); }
});

test('link is refused for moderators', async () => {
  const f = stub({ role: 'moderator' });
  try {
    const res = await link({ auth_uid: UID });
    assert.equal(res.status, 403);
    assert.equal(f.calls.filter((c) => c.url.includes('link_profile_auth_uid')).length, 0);
  } finally { f.restore(); }
});

test('link refuses ids that are not UUIDs without asking the database', async () => {
  const f = stub();
  try {
    assert.equal((await link({ auth_uid: 'user_123_abc' })).status, 400);
    assert.equal((await link({ auth_uid: UID }, { path: '/api/admin/profiles/not-a-uuid/link' })).status, 400);
    assert.equal(f.calls.filter((c) => c.url.includes('link_profile_auth_uid')).length, 0);
  } finally { f.restore(); }
});

test('link passes every database refusal on and audits it', async () => {
  for (const result of ['already_linked', 'uid_has_profile', 'not_legacy', 'not_found', 'no_user']) {
    const f = stub({ result });
    try {
      const res = await link({ auth_uid: UID });
      assert.equal(res.status, LINK_RESULTS[result].status, result);
      const body = await res.json();
      assert.equal(body.code, result);
      const audit = f.calls.find((c) => c.url.includes('admin_audit_log'));
      assert.ok(audit, `audit for ${result}`);
      assert.match(audit.body, new RegExp(result));
      assert.equal(f.calls.filter((c) => c.url.includes('account_requests') && c.method === 'PATCH').length, 0);
    } finally { f.restore(); }
  }
});

test('link success sends both ids, closes the request and audits', async () => {
  const f = stub();
  try {
    const res = await link({ auth_uid: UID, request_id: REQ });
    assert.equal(res.status, 200);
    const rpc = f.calls.find((c) => c.url.includes('link_profile_auth_uid'));
    assert.deepEqual(JSON.parse(rpc.body), { p_profile_id: ROW, p_auth_uid: UID });
    const close = f.calls.find((c) => c.url.includes('account_requests') && c.method === 'PATCH');
    assert.ok(close);
    assert.match(close.url, new RegExp(`target_profile_id=eq.${ROW}`));
    assert.match(close.url, new RegExp(`user_id=eq.${UID}`));
    assert.match(close.body, /approved/);
    assert.ok(f.calls.find((c) => c.url.includes('admin_audit_log')));
  } finally { f.restore(); }
});

test('link stops when the server key is missing', async () => {
  const f = stub();
  try {
    const res = await link({ auth_uid: UID }, { env: { ...ENV, SUPABASE_SERVICE_ROLE_KEY: undefined } });
    assert.ok(res.status === 403 || res.status === 503, String(res.status));
    assert.equal(f.calls.filter((c) => c.url.includes('link_profile_auth_uid')).length, 0);
  } finally { f.restore(); }
});

test('link honours the limiter', async () => {
  const f = stub();
  try {
    const env = { ...ENV, PROFILE_LINK_LIMITER: { limit: async () => ({ success: false }) } };
    assert.equal((await link({ auth_uid: UID }, { env })).status, 429);
    assert.equal(f.calls.filter((c) => c.url.includes('link_profile_auth_uid')).length, 0);
  } finally { f.restore(); }
});

test('an unknown database answer is an error, not a success', async () => {
  const f = stub({ result: 'something' });
  try {
    assert.equal((await linkProfile({}, ROW, UID)).status, 502);
  } finally { f.restore(); }
  const g = stub({ rpcStatus: 500 });
  try {
    assert.equal((await linkProfile({}, ROW, UID)).status, 502);
  } finally { g.restore(); }
});

// ── The save answer files a request for the team ─────────────────────────

const b64 = (s) => Buffer.from(s).toString('base64url');
async function jwt(sub) {
  const head = `${b64(JSON.stringify({ alg: 'HS256', typ: 'JWT' }))}.${b64(JSON.stringify({ sub, role: 'authenticated', exp: Date.now() / 1000 + 600 }))}`;
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode('jwt-secret'), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  return `${head}.${Buffer.from(await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(head))).toString('base64url')}`;
}

test('saving onto an older profile files one link request and says so', async () => {
  const real = globalThis.fetch;
  const calls = [];
  globalThis.fetch = async (u, init = {}) => {
    const url = String(u);
    calls.push({ url, method: init.method || 'GET', body: init.body ? String(init.body) : '' });
    if (url.includes('/rest/v1/profiles?or=(id.eq.') || url.includes('/rest/v1/profiles?id=eq.')) return new Response('[]');
    if (url.includes('legacy_user_id=eq.')) return new Response(JSON.stringify([{ id: ROW, username: 'Alt' }]));
    return new Response('[]');
  };
  try {
    const path = '/api/profile/materie';
    const req = new Request(`https://w.example${path}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'X-Supabase-Token': await jwt(UID) },
      body: JSON.stringify({ username: 'Alt', legacy_user_id: 'user_1700000000000_123456' }),
    });
    const res = await handleProfileRoutes(req, ENV, { waitUntil() {} }, new URL(req.url), path, 'POST');
    assert.equal(res.status, 409);
    const body = await res.json();
    assert.equal(body.code, 'link_required');
    assert.match(body.error, /einmalig verknüpft/);
    const filed = calls.filter((c) => c.url.endsWith('/rest/v1/account_requests') && c.method === 'POST');
    assert.equal(filed.length, 1);
    const row = JSON.parse(filed[0].body);
    assert.equal(row.type, 'profile_link');
    assert.equal(row.user_id, UID);
    assert.equal(row.target_profile_id, ROW);
    assert.equal(calls.filter((c) => c.url.includes('/rest/v1/profiles') && (c.method === 'PATCH' || c.method === 'POST')).length, 0);
  } finally { globalThis.fetch = real; }
});

// Saving and "that is my account" for a device without a name of its own.
const DEVICE = { id: UID, username: `user_${'0a1b2c3d'.repeat(4)}`, role: 'user' };
const OLD = { id: ROW, username: 'Stern_1', role: 'user', full_name: 'Mia Muster', birth_date: '1990-05-01', birth_place: 'Wien' };

async function profileCall(path, body, { own = DEVICE, rows = [OLD], open = [], patch = () => new Response('[]') } = {}) {
  const real = globalThis.fetch;
  const calls = [];
  globalThis.fetch = async (u, init = {}) => {
    const url = String(u);
    const method = init.method || 'GET';
    calls.push({ url, method, body: init.body ? String(init.body) : '' });
    if (url.includes('/rest/v1/profiles?or=(id.eq.')) return new Response(JSON.stringify(own ? [own] : []));
    if (url.includes('/rest/v1/profiles?username=ilike.')) return new Response(JSON.stringify(rows));
    if (url.includes('/rest/v1/account_requests?')) return new Response(JSON.stringify(open));
    if (url.includes('/rest/v1/profiles') && method === 'PATCH') return patch(JSON.parse(String(init.body)));
    return new Response('[]');
  };
  try {
    const req = new Request(`https://w.example${path}`, {
      method: 'POST', headers: { 'Content-Type': 'application/json', 'X-Supabase-Token': await jwt(UID) },
      body: JSON.stringify(body),
    });
    const res = await handleProfileRoutes(req, ENV, { waitUntil() {} }, new URL(req.url), path, 'POST');
    return { res, data: await res.json(), calls };
  } finally { globalThis.fetch = real; }
}

test('a taken name is refused and never becomes a second display name', async () => {
  const r = await profileCall('/api/profile/materie', { username: 'Mia', name: 'Mia', bio: 'hallo' }, {
    patch: (b) => (b.username ? new Response('{"code":"23505"}', { status: 409 }) : new Response(JSON.stringify([DEVICE]))),
  });
  assert.equal(r.res.status, 409);
  assert.equal(r.data.code, 'name_taken');
  const writes = r.calls.filter((c) => c.method === 'PATCH').map((c) => JSON.parse(c.body));
  const kept = writes.at(-1);
  assert.equal(kept.bio, 'hallo', 'the rest is saved');
  assert.ok(!('display_name' in kept) && !('username' in kept));
});

test('claiming files one request that shows what matches', async () => {
  const body = { username: 'stern_1', full_name: 'mia  muster', birth_date: '1990-05-01', birth_place: 'Graz' };
  const r = await profileCall('/api/profile/claim', body);
  assert.equal(r.res.status, 200);
  assert.equal(r.data.code, 'filed');
  assert.ok(r.calls.some((c) => c.url.includes('ilike.stern%5C_1')), 'underscore is no wildcard');
  const filed = r.calls.filter((c) => c.url.endsWith('/rest/v1/account_requests') && c.method === 'POST');
  assert.equal(filed.length, 1);
  const row = JSON.parse(filed[0].body);
  assert.equal(row.user_id, UID);
  assert.equal(row.target_profile_id, ROW);
  assert.match(row.message, /Nachname: stimmt, Geburtsdatum: stimmt, Geburtsort: stimmt NICHT/);
  assert.ok(!JSON.stringify(r.data).includes('stimmt'), 'the asker learns nothing about the account');
  assert.ok(!r.calls.some((c) => c.url.includes('/rest/v1/profiles') && c.method === 'PATCH'), 'nothing handed over');
});

test('claiming is refused for team accounts, similar names and named accounts', async () => {
  const team = await profileCall('/api/profile/claim', { username: 'Stern_1' }, { rows: [{ ...OLD, role: 'admin' }] });
  assert.equal(team.res.status, 403);
  const similar = await profileCall('/api/profile/claim', { username: 'Stern_1' }, { rows: [{ ...OLD, username: 'SternX1' }] });
  assert.equal(similar.res.status, 404);
  const named = await profileCall('/api/profile/claim', { username: 'Stern_1' }, { own: { ...DEVICE, username: 'Neu' } });
  assert.equal(named.res.status, 409);
  const twice = await profileCall('/api/profile/claim', { username: 'Stern_1' }, { open: [{ id: REQ, target_profile_id: ROW }] });
  assert.equal(twice.data.code, 'pending');
  for (const r of [team, similar, named, twice]) {
    assert.ok(!r.calls.some((c) => c.url.endsWith('/rest/v1/account_requests') && c.method === 'POST'));
  }
});

test('claiming needs a sign-in', async () => {
  const req = new Request('https://w.example/api/profile/claim', { method: 'POST', body: '{"username":"Alt"}' });
  const res = await handleProfileRoutes(req, ENV, { waitUntil() {} }, new URL(req.url), '/api/profile/claim', 'POST');
  assert.equal(res.status, 401);
});
