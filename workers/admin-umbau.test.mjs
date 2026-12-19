// Run: node --test workers/admin-umbau.test.mjs
// Admin rebuild (W2): fixes found in the admin audit (docs/ADMIN_UMBAU.md).
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { scopesFromProfileFlags, getActiveRestrictionScopes } from './src/lib/admin-helpers.js';
import { chatModerationAccess } from './src/routes/chat.js';
import { berlinWeekdayHour } from './src/routes/admin/misc.js';
import { unknownAdminRoute } from './src/routes/admin/index.js';

test('temp-mute and shadow-ban profile flags become chat scopes', () => {
  const now = Date.parse('2026-12-19T12:00:00Z');
  assert.deepEqual(scopesFromProfileFlags({ muted_until: '2026-12-19T13:00:00Z' }, now), ['chat']);
  assert.deepEqual(scopesFromProfileFlags({ muted_until: '2026-12-19T11:00:00Z' }, now), []);
  assert.deepEqual(scopesFromProfileFlags({ muted_until: null, shadow_banned: true }, now), ['shadow_mute']);
  assert.deepEqual(scopesFromProfileFlags(null, now), []);
});

test('restriction scopes merge user_restrictions rows and profile flags', async () => {
  const realFetch = globalThis.fetch;
  const urls = [];
  try {
    globalThis.fetch = async (u) => {
      urls.push(String(u));
      if (String(u).includes('/profiles?')) {
        return new Response(JSON.stringify([{ muted_until: '2999-01-01T00:00:00Z', shadow_banned: true }]));
      }
      return new Response(JSON.stringify([{ scope: 'live' }]));
    };
    const scopes = await getActiveRestrictionScopes({}, { userId: 'user_123_ab', username: 'anna' });
    assert.deepEqual(scopes.sort(), ['chat', 'live', 'shadow_mute']);
    assert.ok(urls.some((u) => u.includes('legacy_user_id.eq.')));
    // User-facing callers never learn about a shadow ban.
    const visible = await getActiveRestrictionScopes({}, { username: 'anna', hideShadowFlag: true });
    assert.deepEqual(visible.sort(), ['chat', 'live']);
  } finally {
    globalThis.fetch = realFetch;
  }
});

test('chat edit/delete: isAdmin body flag needs verified admin headers', async () => {
  const req = new Request('https://x/api/chat/messages/1', { method: 'DELETE' });
  const noAdmin = async () => null;
  const admin = async () => ({ role: 'moderator' });
  // Body flag alone is no longer enough.
  let r = await chatModerationAccess(req, {}, { isAdmin: true }, 'bob', noAdmin);
  assert.equal(r.allowed, false);
  assert.equal(r.status, 403);
  r = await chatModerationAccess(req, {}, { isAdmin: true }, 'bob', admin);
  assert.equal(r.allowed, true);
  assert.equal(r.asAdmin, true);
  // Owner check: missing username is denied, mismatch denied, match allowed.
  assert.equal((await chatModerationAccess(req, {}, {}, 'bob', admin)).allowed, false);
  assert.equal((await chatModerationAccess(req, {}, { username: 'eve' }, 'bob', admin)).allowed, false);
  assert.equal((await chatModerationAccess(req, {}, { username: 'BOB' }, 'bob', admin)).allowed, true);
});

test('heatmap uses German time, not worker UTC', () => {
  // 2026-12-19 is a Saturday. 23:30 UTC = 00:30 Sunday in Berlin (CET).
  assert.deepEqual(berlinWeekdayHour('2026-12-19T23:30:00Z'), { weekday: 7, hour: 0 });
  // Summer time: 10:00 UTC = 12:00 Berlin, Monday 2026-07-06.
  assert.deepEqual(berlinWeekdayHour('2026-07-06T10:00:00Z'), { weekday: 1, hour: 12 });
  assert.equal(berlinWeekdayHour('kaputt'), null);
});

test('unknown admin routes answer 404 instead of fake success', async () => {
  const res = unknownAdminRoute('POST', '/api/admin/gibt-es-nicht');
  assert.equal(res.status, 404);
  const body = await res.json();
  assert.equal(body.success, false);
  assert.equal(body.code, 'admin_route_unknown');
});
