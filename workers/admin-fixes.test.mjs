// Run: node --test workers/admin-fixes.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { callerLevel, canonicalUserId, checkOutranks, roleLevel } from './src/lib/admin-helpers.js';
import { handlePushRoutes, isAdminPushPath } from './src/routes/push.js';
import { _hmacSha256Hex } from './src/lib/auth.js';
import { ARTICLE_FEATURE, ARTICLE_ITEM, ARTICLE_LIST, ARTICLE_VERIFY } from './src/routes/admin/content.js';
import { buildAuditLogQuery, moduleProgressRow, parseMuteMinutes } from './src/routes/admin/misc.js';
import { ANNOUNCEMENTS_SINCE, dueAnnouncementsFilter, queueScheduledAnnouncements } from './src/cron/announcements.js';

test('article routes no longer swallow other admin routes', () => {
  assert.ok(ARTICLE_LIST.test('/api/admin/content/materie'));
  assert.ok(!ARTICLE_LIST.test('/api/admin/content/tables'));
  assert.ok(!ARTICLE_LIST.test('/api/admin/content/rows'));
  assert.ok(!ARTICLE_ITEM.test('/api/admin/content/row'));
  assert.ok(ARTICLE_ITEM.test('/api/admin/content/materie/abc'));
  assert.ok(ARTICLE_FEATURE.test('/api/admin/content/materie/abc/feature'));
  assert.ok(!ARTICLE_FEATURE.test('/api/admin/feature-flags/maintenance'));
  assert.ok(ARTICLE_VERIFY.test('/api/admin/content/energie/1/verify'));
});

test('unmute with 0 minutes lifts the mute instead of muting an hour', () => {
  assert.equal(parseMuteMinutes(0), 0);
  assert.equal(parseMuteMinutes('0'), 0);
  assert.equal(parseMuteMinutes(undefined), 60);
  assert.equal(parseMuteMinutes(99999), 10080);
});

test('role ranks', () => {
  assert.equal(roleLevel('root_admin'), 3);
  assert.equal(roleLevel('content_editor'), 1);
  assert.equal(roleLevel('user'), 0);
  assert.equal(callerLevel({ isRootAdmin: true, role: 'user' }), 3);
});

test('target IDs are canonicalized once and strictly', () => {
  const uuid = '11111111-2222-3333-4444-555555555555';
  assert.equal(canonicalUserId(uuid), uuid);
  assert.equal(canonicalUserId('user_123_ab-c'), 'user_123_ab-c');
  assert.equal(canonicalUserId('user_1%26role%3Deq.admin'), null);
  assert.equal(canonicalUserId('abc'), null);
  assert.equal(canonicalUserId('%E0%A4%A'), null);
  assert.equal(canonicalUserId(''), null);
});

test('checkOutranks resolves the profile and checks the rank', async () => {
  const realFetch = globalThis.fetch;
  try {
    const uuid = '11111111-2222-3333-4444-555555555555';
    let rows = [{ id: uuid, role: 'admin' }];
    let lastUrl = '';
    globalThis.fetch = async (u) => { lastUrl = String(u); return new Response(JSON.stringify(rows)); };
    const mod = { userId: 'aaaaaaaa-0000-0000-0000-000000000001', role: 'moderator' };
    const admin = { userId: 'aaaaaaaa-0000-0000-0000-000000000002', role: 'admin' };
    assert.equal((await checkOutranks(mod, uuid, {})).error.status, 403);
    assert.match(lastUrl, /profiles\?id=eq\./);
    rows = [{ id: uuid, role: 'user' }];
    const ok = await checkOutranks(admin, 'user_123', {});
    assert.equal(ok.error, undefined);
    assert.equal(ok.profileId, uuid);
    assert.match(lastUrl, /legacy_user_id=eq\.user_123/);
    // Self, unknown profile and malformed IDs are rejected.
    rows = [{ id: admin.userId, role: 'user' }];
    assert.equal((await checkOutranks(admin, admin.userId, {})).error.status, 403);
    rows = [];
    assert.equal((await checkOutranks(admin, 'user_999', {})).error.status, 404);
    assert.equal((await checkOutranks(admin, 'x&role=eq.admin', {})).error.status, 400);
  } finally {
    globalThis.fetch = realFetch;
  }
});

test('push test routes need admin auth', async () => {
  assert.ok(isAdminPushPath('/api/push/test'));
  assert.ok(isAdminPushPath('/api/v2/push/test-suite'));
  assert.ok(!isAdminPushPath('/api/push/subscribe'));
  const realFetch = globalThis.fetch;
  let fetched = 0;
  try {
    globalThis.fetch = async () => { fetched++; return new Response('[]'); };
    const req = new Request('https://w.example/api/push/test', {
      method: 'POST', body: JSON.stringify({ user_id: 'user_1' }),
      headers: { 'Content-Type': 'application/json' },
    });
    const res = await handlePushRoutes(req, {}, {}, new URL(req.url), '/api/push/test', 'POST');
    assert.equal(res.status, 403);
    assert.equal(fetched, 0);
  } finally {
    globalThis.fetch = realFetch;
  }
});

test('topic push: admins only, no fallback to everyone, audited', async () => {
  const realFetch = globalThis.fetch;
  const calls = [];
  let role = 'moderator';
  let subscribers = [];
  try {
    globalThis.fetch = async (u, init = {}) => {
      const url = String(u);
      calls.push({ url, method: init.method || 'GET', body: init.body });
      if (url.includes('/profiles?username=')) {
        return new Response(JSON.stringify([{ id: 'aaaaaaaa-0000-0000-0000-000000000009', role, username: 'chef' }]));
      }
      if (url.includes('/push_subscriptions?')) return new Response(JSON.stringify(subscribers));
      return new Response('[]', { status: 201 });
    };
    const env = {
      ADMIN_AUTH_SECRET: 's', SUPABASE_SERVICE_ROLE_KEY: 'k', SUPABASE_URL: 'https://db.example',
    };
    const token = await _hmacSha256Hex('s', 'chef');
    const send = async (topic) => {
      const req = new Request('https://w.example/api/push/send-to-topic', {
        method: 'POST',
        body: JSON.stringify({ topic, title: 'T', body: 'B' }),
        headers: { 'Content-Type': 'application/json', 'X-Admin-Username': 'chef', 'X-Admin-Token': token },
      });
      return handlePushRoutes(req, env, {}, new URL(req.url), '/api/push/send-to-topic', 'POST');
    };
    assert.equal((await send('news')).status, 403);
    role = 'admin';
    calls.length = 0;
    const none = await (await send('news')).json();
    assert.equal(none.sent, 0);
    const subQueries = calls.filter((c) => c.url.includes('/push_subscriptions?'));
    assert.equal(subQueries.length, 1);
    assert.match(subQueries[0].url, /device_info->topics=cs\./);
    assert.equal((await send('a"]&x=1')).status, 400);
    subscribers = [{ user_id: 'u1' }];
    calls.length = 0;
    const sent = await (await send('news')).json();
    assert.equal(sent.sent, 1);
    const audit = calls.find((c) => c.url.includes('admin_audit_log'));
    assert.ok(audit, 'audit entry written');
    assert.match(audit.body, /push_topic/);
  } finally {
    globalThis.fetch = realFetch;
  }
});

test('old unsent announcements are not sent on the first run', () => {
  const now = Date.parse('2026-12-20T10:00:00Z');
  const f = dueAnnouncementsFilter(now);
  assert.match(f, new RegExp(`created_at=gte\\.${ANNOUNCEMENTS_SINCE.replace(/\./g, '\\.')}`));
  assert.match(f, /run_at=lte\.2026-12-20T10:00:00\.000Z/);
  assert.match(f, /run_at=gte\.2026-12-19T10:00:00\.000Z/);
});

test('audit search query is filtered and encoded', () => {
  const q = buildAuditLogQuery(new URLSearchParams('actor=max&action=ban,x&limit=5&from=2026-01-01T00:00:00Z'));
  assert.match(q, /limit=5/);
  assert.match(q, /admin_username=ilike\.\*max\*/);
  assert.match(q, /action=ilike\.\*ban%20x\*/);
  assert.match(q, /created_at=gte\.2026-01-01T00:00:00\.000Z/);
});

test('module progress rows map to the snapshot shape', () => {
  assert.deepEqual(
    moduleProgressRow({ theory_read: true, case_study_read: true, vorhang_modules: { module_code: 'V1' } }),
    { module_code: 'V1', world: 'vorhang', status: 'in_progress', progress_percent: 50, updated_at: null });
  assert.equal(moduleProgressRow({ test_passed: true, completed_at: '2026-01-01' }).progress_percent, 100);
});

test('due announcements are marked sent and queued once', async () => {
  const realFetch = globalThis.fetch;
  const calls = [];
  try {
    globalThis.fetch = async (u, init = {}) => {
      const url = String(u);
      calls.push({ url, method: init.method || 'GET', body: init.body });
      if (url.includes('scheduled_announcements')) {
        return new Response(JSON.stringify([{ id: 'a1', title: 'T', body: 'B', world: 'energie', push: true }]));
      }
      if (url.includes('/profiles?')) {
        return new Response(JSON.stringify([{ id: 'u1', legacy_user_id: null }, { id: '00000000-0000-0000-0000-000000000000' }]));
      }
      return new Response(null, { status: 201 });
    };
    const n = await queueScheduledAnnouncements({ apikey: 'k' }, Date.parse('2026-12-12T10:00:00Z'));
    assert.equal(n, 1);
    assert.equal(calls[0].method, 'PATCH');
    assert.match(calls[0].url, /sent=eq\.false&created_at=gte\..*&run_at=lte\.2026-12-12T10:00:00\.000Z/);
    assert.match(calls[1].url, /world=eq\.energie/);
    const queued = calls.find((c) => c.url.endsWith('/notification_queue'));
    assert.equal(JSON.parse(queued.body).length, 1);
  } finally {
    globalThis.fetch = realFetch;
  }
});
