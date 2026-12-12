// Run: node --test workers/admin-fixes.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { callerLevel, checkOutranks, roleLevel } from './src/lib/admin-helpers.js';
import { ARTICLE_FEATURE, ARTICLE_ITEM, ARTICLE_LIST, ARTICLE_VERIFY } from './src/routes/admin/content.js';
import { buildAuditLogQuery, moduleProgressRow, parseMuteMinutes } from './src/routes/admin/misc.js';
import { queueScheduledAnnouncements } from './src/cron/announcements.js';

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

test('moderators cannot act on admins, admins can act on users', async () => {
  const realFetch = globalThis.fetch;
  try {
    let role = 'admin';
    let lastUrl = '';
    globalThis.fetch = async (u) => { lastUrl = String(u); return new Response(JSON.stringify([{ role }])); };
    const mod = { userId: 'm1', role: 'moderator' };
    const admin = { userId: 'a1', role: 'admin' };
    const uuid = '11111111-2222-3333-4444-555555555555';
    assert.equal((await checkOutranks(mod, uuid, {})).status, 403);
    assert.match(lastUrl, /profiles\?id=eq\./);
    role = 'user';
    assert.equal(await checkOutranks(admin, 'user_123', {}), null);
    assert.match(lastUrl, /legacy_user_id=eq\.user_123/);
    assert.equal((await checkOutranks(admin, 'a1', {})).status, 403);
  } finally {
    globalThis.fetch = realFetch;
  }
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
    { module_code: 'V1', status: 'in_progress', progress_percent: 50, updated_at: null });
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
    assert.match(calls[0].url, /sent=eq\.false&run_at=lte\.2026-12-12T10:00:00\.000Z/);
    assert.match(calls[1].url, /world=eq\.energie/);
    const queued = calls.find((c) => c.url.endsWith('/notification_queue'));
    assert.equal(JSON.parse(queued.body).length, 1);
  } finally {
    globalThis.fetch = realFetch;
  }
});
