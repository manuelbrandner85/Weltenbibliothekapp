// Run: node --test workers/update-status.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { newestUpdate, stampOf, summarizePeople, updateState } from './src/lib/update-people.js';
import { UPDATE_STATE_PATH, cleanState, handleUpdateStatusRoutes } from './src/routes/update_status.js';
import { handleAdminUpdates } from './src/routes/admin/updates.js';

const UID = '11111111-2222-4333-8444-555555555555';
const iso = (s) => new Date(s * 1000).toISOString();
const T = 1800000000;
const history = [
  { type: 'patch', version: '5.81.0', build_stamp: T, published_at: iso(T + 1000) },
  { type: 'patch', version: '5.81.0', build_stamp: null, published_at: iso(T - 9000) },
];

function post(body, { user = { sub: UID, role: 'authenticated', is_anonymous: true }, fetchFn, method = 'POST' } = {}) {
  const req = new Request(`https://x${UPDATE_STATE_PATH}`, { method, body: method === 'POST' ? JSON.stringify(body) : undefined });
  return handleUpdateStatusRoutes(req, { SUPABASE_SERVICE_ROLE_KEY: 'k' }, {}, new URL(req.url), UPDATE_STATE_PATH, method, {
    verify: async () => user, fetch: fetchFn || (async () => new Response(null, { status: 204 })),
  });
}

test('only sensible values are accepted', () => {
  assert.deepEqual(cleanState({ version: '5.81.0', stamp: 5, patch: 3 }), { version: '5.81.0', stamp: 5, patch: 3, pending: null });
  for (const b of [null, {}, { version: 'x' }, { version: '5.81.0', stamp: -1 }, { version: '5.81.0', stamp: 1e12 },
    { version: '5.81.0', patch: '3' }, { version: '5.81.0', pending: 1.5 }]) assert.equal(cleanState(b), null);
});

test('the account comes from the token, device sign-ins count', async () => {
  let sent;
  const r = await post({ version: '5.81.0', stamp: 7, patch: 2, pending: 3, p_user: 'other' }, {
    fetchFn: async (u, o) => { sent = { u, b: JSON.parse(o.body) }; return new Response(null, { status: 204 }); },
  });
  assert.equal(r.status, 200);
  assert.match(sent.u, /rpc\/save_update_status$/);
  assert.deepEqual(sent.b, { p_user: UID, p_version: '5.81.0', p_stamp: 7, p_patch: 2, p_pending: 3 });
});

test('no token, wrong body, database down', async () => {
  assert.equal((await post({ version: '5.81.0' }, { user: null })).status, 401);
  assert.equal((await post({ version: 'x' })).status, 400);
  assert.equal((await post({ version: '5.81.0' }, { fetchFn: async () => new Response('', { status: 500 }) })).status, 502);
  assert.equal((await post(null, { method: 'GET' })).status, 405);
});

test('the newest update and the state of a device', () => {
  const n = newestUpdate(history);
  assert.equal(stampOf(n), T);
  assert.equal(newestUpdate([]), null);
  assert.equal(stampOf(history[1]), T - 9000);
  assert.equal(updateState({ build_stamp: T }, T), 'updated');
  assert.equal(updateState({ build_stamp: T - 1, pending_patch: 9, pending_at: iso(T + 60) }, T), 'received');
  assert.equal(updateState({ build_stamp: T - 1, pending_patch: 8, pending_at: iso(T - 60) }, T), 'older', 'an older patch waits');
  assert.equal(updateState({ build_stamp: 0 }, T), 'older');
});

test('one line per person, nameless ones are only counted', () => {
  const auto = 'user_0123456789abcdef0123456789abcdef';
  const profiles = [
    { id: 'p1', auth_uid: 'u1', username: 'Anna', last_seen_at: iso(T) },
    { id: 'u1', auth_uid: null, username: auto, last_seen_at: iso(T) },
    { id: 'u2', auth_uid: null, username: 'Ben', last_seen_at: iso(T) },
    { id: 'u3', auth_uid: null, username: auto, last_seen_at: iso(T) },
    { id: 'p4', auth_uid: null, username: 'Clara', last_seen_at: iso(T) },
    { id: 'p5', auth_uid: null, username: 'Lange weg', last_seen_at: null },
  ];
  const row = (user_id, build_stamp, more = {}) => ({ user_id, build_stamp, app_version: '5.81.0', patch: 1, active_since: iso(T), seen_at: iso(T + 5), ...more });
  const s = summarizePeople([
    row('u1', T),
    row('p1', T - 50, { seen_at: iso(T + 1) }),
    row('u2', T - 50, { pending_patch: 2, pending_at: iso(T + 10) }),
    row('u3', T),
  ], profiles, newestUpdate(history));
  assert.deepEqual(s.counts, { updated: 1, received: 1, older: 0, silent: 1 });
  assert.deepEqual(s.unnamed, { updated: 1, received: 0, older: 0 });
  assert.deepEqual(s.people.map((p) => [p.name, p.state]), [['Ben', 'received'], ['Clara', 'silent'], ['Anna', 'updated']]);
  assert.equal(s.people[0].since, iso(T + 10));
  assert.ok(!JSON.stringify(s).includes('user_'));
});

test('the admin list is for the owner only', async () => {
  const path = '/api/admin/updates/people';
  const call = (caller) => handleAdminUpdates(new Request(`https://x${path}`), {}, {}, new URL(`https://x${path}`), path, 'GET', caller, 'k', {});
  assert.equal((await call({ isRootAdmin: false, isHighPrivilege: true })).status, 403);
  const real = globalThis.fetch;
  try {
    globalThis.fetch = async (u) => {
      if (String(u).includes('update_history')) return Response.json(history);
      if (String(u).includes('update_status')) return Response.json([{ user_id: UID, build_stamp: T, app_version: '5.81.0', active_since: iso(T), seen_at: iso(T) }]);
      return Response.json([{ id: UID, auth_uid: null, username: 'Anna', last_seen_at: iso(T) }]);
    };
    const d = await (await call({ isRootAdmin: true })).json();
    assert.equal(d.newest.version, '5.81.0');
    assert.equal(d.counts.updated, 1);
    globalThis.fetch = async () => new Response('', { status: 500 });
    assert.equal((await call({ isRootAdmin: true })).status, 502);
  } finally { globalThis.fetch = real; }
});
