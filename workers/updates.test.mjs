// Run: node --test workers/updates.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { handleAdminUpdates, rolloutPatch, summarizeReports } from './src/routes/admin/updates.js';
import { NO_MATCH } from './src/lib/dispatch.js';

test('reports are grouped per version with fail rate and reasons', () => {
  const rows = [
    { to_version: '5.80.0', outcome: 'installed', created_at: '2026-12-18T10:00:00Z' },
    { to_version: '5.80.0', outcome: 'installed', created_at: '2026-12-18T11:00:00Z' },
    { to_version: '5.80.0', outcome: 'install_failed', reason: 'attempt 1', created_at: '2026-12-18T12:00:00Z' },
    { to_version: '5.80.0', outcome: 'download_failed', reason: 'attempt 1', created_at: '2026-12-18T09:00:00Z' },
    { to_version: '5.80.0', outcome: 'permission_missing', created_at: '2026-12-18T08:00:00Z' },
    { to_version: '5.79.0', outcome: 'installed', created_at: '2026-12-17T08:00:00Z' },
  ];
  const s = summarizeReports(rows);
  assert.equal(s[0].version, '5.80.0');
  assert.equal(s[0].total, 5);
  assert.equal(s[0].installed, 2);
  assert.equal(s[0].failed, 2);
  assert.equal(s[0].failRate, 50);
  assert.deepEqual(s[0].topReasons, [{ reason: 'attempt 1', count: 2 }]);
  assert.equal(s[0].last, '2026-12-18T12:00:00Z');
  assert.equal(s[1].version, '5.79.0');
  assert.deepEqual(summarizeReports(null), []);
});

test('versions sort numerically, not as text', () => {
  const s = summarizeReports([
    { to_version: '5.9.0', outcome: 'installed' },
    { to_version: '5.10.0', outcome: 'installed' },
  ]);
  assert.deepEqual(s.map((x) => x.version), ['5.10.0', '5.9.0']);
});

test('rollout changes are validated', () => {
  assert.deepEqual(rolloutPatch({ paused: true }).patch,
    { rollout_paused: true, rollout_paused_reason: 'vom Admin angehalten' });
  assert.deepEqual(rolloutPatch({ paused: false }).patch,
    { rollout_paused: false, rollout_paused_reason: null });
  assert.deepEqual(rolloutPatch({ percent: 25 }).patch, { rollout_percent: 25 });
  assert.ok(rolloutPatch({ percent: 101 }).error);
  assert.ok(rolloutPatch({ percent: 2.5 }).error);
  assert.ok(rolloutPatch({ paused: 'ja' }).error);
  assert.ok(rolloutPatch({}).error);
});

test('only high-privilege admins may change the rollout', async () => {
  const req = new Request('https://x/api/admin/updates/rollout', { method: 'POST', body: '{"paused":true}' });
  const r = await handleAdminUpdates(req, {}, {}, new URL(req.url), '/api/admin/updates/rollout', 'POST',
    { username: 'mod', isHighPrivilege: false }, '', {});
  assert.equal(r.status, 403);
});

test('other paths are left to the next group', async () => {
  const req = new Request('https://x/api/admin/users');
  const r = await handleAdminUpdates(req, {}, {}, new URL(req.url), '/api/admin/users', 'GET', {}, '', {});
  assert.equal(r, NO_MATCH);
});
