// A person and the nameless row of their own device are one entry.
import test from 'node:test';
import assert from 'node:assert/strict';
import { withoutOwnDevices } from './src/lib/admin-stats.js';
import { handleAdminUsers } from './src/routes/admin/users.js';

const MAIN = '11111111-1111-4111-8111-111111111111';
const DEVICE = '22222222-2222-4222-8222-222222222222';
const rows = () => [
  { id: DEVICE, username: `user_${'0a'.repeat(16)}`, display_name: 'Max Muster', role: 'user', last_seen_at: '2026-12-20T03:00:00Z' },
  { id: MAIN, auth_uid: DEVICE, username: 'Hauptkonto', role: 'root_admin', last_seen_at: '2026-12-01T03:00:00Z' },
  { id: '33333333-3333-4333-8333-333333333333', username: null, display_name: 'Max Muster', role: 'user' },
];

test('only the own nameless device row is folded in', () => {
  const out = withoutOwnDevices(rows());
  assert.deepEqual(out.map((p) => p.username), ['Hauptkonto', null]);
  assert.equal(out[0].last_seen_at, '2026-12-20T03:00:00Z');
  const named = rows();
  named[0].username = 'Anna';
  assert.equal(withoutOwnDevices(named).length, 2, 'the main account and its device are one person');
  const member = rows();
  member[0].username = 'Anna';
  member[1].role = 'user';
  assert.equal(withoutOwnDevices(member).length, 3, 'the chosen name of a member is never hidden');
  const free = rows();
  free[1].auth_uid = null;
  assert.equal(withoutOwnDevices(free).length, 3, 'without the link nothing is hidden');
});

test('the admin list shows the person once and keeps the link private', async () => {
  const real = globalThis.fetch;
  globalThis.fetch = async (url) => new Response(JSON.stringify(String(url).includes('/profiles?') ? rows() : []), { status: 200 });
  try {
    for (const path of ['/api/admin/users', '/api/admin/users/materie']) {
      const req = new Request(`https://x${path}`);
      const r = await handleAdminUsers(req, { SUPABASE_SERVICE_ROLE_KEY: 'k' }, {}, new URL(req.url), path, 'GET', {}, 'k', {});
      const { users } = await r.json();
      assert.deepEqual(users.map((u) => u.role), ['root_admin', 'user'], path);
      assert.ok(!JSON.stringify(users).includes('auth_uid'));
    }
  } finally { globalThis.fetch = real; }
});
