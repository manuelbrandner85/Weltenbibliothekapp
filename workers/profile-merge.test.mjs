// Merging two accounts (migration v378): root admin only, preview unless
// commit is asked for, refusals in words, audited once.
import { test } from 'node:test';
import assert from 'node:assert/strict';

import { handleAdminRoutes } from './src/routes/admin/index.js';
import { _hmacSha256Hex } from './src/lib/auth.js';
import { groupMoved } from './src/lib/profile-merge.js';

const OLD = '33333333-3333-4333-8333-333333333333';
const NEW = '44444444-4444-4444-8444-444444444444';
const ENV = {
  ADMIN_AUTH_SECRET: 's', SUPABASE_SERVICE_ROLE_KEY: 'service-key', SUPABASE_ANON_KEY: 'anon-key',
  SUPABASE_URL: 'https://db.example', SUPABASE_JWT_SECRET: 'jwt-secret',
};
const ANSWER = {
  old: { id: OLD, username: 'alt', points: 500 }, new: { id: NEW, username: 'neu', points: 80 },
  points_total: 540, doubles: 2, moved: { chat_messages: 3, dm_messages: 1, something_new: 4 },
};

function stub({ role = 'root_admin', answer, rpcStatus = 200 } = {}) {
  const real = globalThis.fetch;
  const calls = [];
  globalThis.fetch = async (u, init = {}) => {
    const url = decodeURIComponent(String(u.url || u));
    const body = init.body ? JSON.parse(String(init.body)) : null;
    calls.push({ url, method: init.method || 'GET', body });
    if (url.includes('/rpc/merge_profiles')) {
      const done = { result: body.p_commit ? 'merged' : 'preview', ...ANSWER };
      return Response.json(answer ?? done, { status: rpcStatus });
    }
    if (url.includes('/profiles?username=')) {
      return Response.json([{ id: 'aaaaaaaa-0000-4000-8000-000000000009', role, username: 'chef' }]);
    }
    for (const id of [OLD, NEW]) {
      if (url.includes('/profiles?') && url.includes(id)) return Response.json([{ id, role: 'user', username: 'x' }]);
    }
    return Response.json([]);
  };
  const of = (part) => calls.filter((c) => c.url.includes(part));
  return { rpc: () => of('/rpc/merge_profiles'), audit: () => calls.filter((c) => c.method === 'POST' && c.body?.action === 'user_merge'),
    restore: () => { globalThis.fetch = real; } };
}

async function merge(body, { signed = true, from = OLD } = {}) {
  const headers = { 'Content-Type': 'application/json' };
  if (signed) {
    headers['X-Admin-Username'] = 'chef';
    headers['X-Admin-Token'] = await _hmacSha256Hex('s', 'chef');
  }
  const path = `/api/admin/users/${from}/merge`;
  const req = new Request(`https://w.example${path}`, { method: 'POST', headers, body: JSON.stringify(body) });
  return handleAdminRoutes(req, ENV, { waitUntil() {} }, new URL(req.url), path, 'POST');
}

async function run(options, body, how) {
  const f = stub(options);
  try {
    const res = await merge(body, how);
    return { status: res.status, body: await res.json(), rpc: f.rpc(), audit: f.audit() };
  } finally { f.restore(); }
}

test('merge needs a verified root admin', async () => {
  for (const r of [await run({}, { into: NEW }, { signed: false }), await run({ role: 'admin' }, { into: NEW }),
    await run({ role: 'moderator' }, { into: NEW })]) {
    assert.equal(r.status, 403);
    assert.equal(r.rpc.length, 0);
  }
});

test('without commit it is only a preview and not audited', async () => {
  for (const commit of [undefined, false, 'true', 1]) {
    const r = await run({}, { into: NEW, commit });
    assert.equal(r.status, 200);
    assert.equal(r.rpc[0].body.p_commit, false);
    assert.equal(r.body.result, 'preview');
    assert.equal(r.body.entries, 8);
    assert.equal(r.audit.length, 0);
  }
});

test('commit merges old into new and is audited', async () => {
  const r = await run({}, { into: NEW, commit: true, reason: ' doppelt ' });
  assert.equal(r.status, 200);
  assert.equal(r.body.result, 'merged');
  assert.deepEqual(r.rpc[0].body, { p_old: OLD, p_new: NEW, p_by: 'chef', p_reason: 'doppelt', p_commit: true });
  assert.equal(r.audit.length, 1);
});

test('refusals and faults say what is wrong and are not audited', async () => {
  for (const [result, status] of [['same', 400], ['not_found', 404], ['team_account', 403], ['blocked', 409], ['no_sign_in', 409]]) {
    const r = await run({ answer: { result } }, { into: NEW, commit: true });
    assert.equal(r.status, status, result);
    assert.ok(r.body.error.length > 10);
    assert.equal(r.audit.length, 0);
  }
  const broken = await run({ answer: { code: '23505', message: 'secret detail' }, rpcStatus: 409 }, { into: NEW, commit: true });
  assert.equal(broken.status, 502);
  assert.match(broken.body.error, /nichts verändert/);
  assert.doesNotMatch(JSON.stringify(broken.body), /secret detail/);
  assert.equal(broken.audit.length, 0);
});

test('a missing or odd id never reaches the database function', async () => {
  for (const r of [await run({}, {}), await run({}, { into: 'x,id.neq.1' }), await run({}, { into: NEW }, { from: 'abc' })]) {
    assert.ok(r.status >= 400);
    assert.equal(r.rpc.length, 0);
  }
});

test('groups add up, unknown tables count as further entries', () => {
  assert.deepEqual(groupMoved({ chat_messages: 3, tresor_chat: 1, something_new: 4, likes: 0 }),
    [{ label: 'Chat-Nachrichten', count: 4 }, { label: 'Weitere Einträge', count: 4 }]);
  assert.deepEqual(groupMoved(null), []);
});
