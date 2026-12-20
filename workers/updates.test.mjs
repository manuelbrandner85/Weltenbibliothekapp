// Run: node --test workers/updates.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { LIVE_STALE_MS, handleAdminUpdates, rolloutPatch, summarizeLive, summarizeReports } from './src/routes/admin/updates.js';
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
  assert.deepEqual(rolloutPatch({ immediate: true }).patch, { rollout_immediate: true });
  assert.deepEqual(rolloutPatch({ immediate: false }).patch, { rollout_immediate: false });
  assert.ok(rolloutPatch({ immediate: "ja" }).error);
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

test('live steps are not counted as results, only "started" is', () => {
  const s = summarizeReports([
    { to_version: '5.81.0', outcome: 'download_started', run_id: 'a', progress: 0 },
    { to_version: '5.81.0', outcome: 'download_progress', run_id: 'a', progress: 40 },
    { to_version: '5.81.0', outcome: 'installed', run_id: 'a' },
    { to_version: '5.82.0', outcome: 'download_started', run_id: 'b', progress: 0 },
  ]);
  const v81 = s.find((x) => x.version === '5.81.0');
  assert.equal(v81.total, 1);
  assert.equal(v81.started, 1);
  assert.deepEqual(v81.outcomes, { installed: 1 });
  const v82 = s.find((x) => x.version === '5.82.0');
  assert.equal(v82.total, 0);
  assert.equal(v82.started, 1);
  assert.equal(v82.failRate, 0);
});

test('live runs get their state, highest step and no run id', () => {
  const now = Date.parse('2026-12-19T12:00:00Z');
  const ago = (min) => new Date(now - min * 60000).toISOString();
  const rows = [
    { run_id: 'r1', from_version: '5.80.0', to_version: '5.81.0', outcome: 'download_started', progress: 0, created_at: ago(3) },
    { run_id: 'r1', from_version: '5.80.0', to_version: '5.81.0', outcome: 'download_progress', progress: 60, created_at: ago(1) },
    { run_id: 'r2', from_version: '5.79.0', to_version: '5.81.0', outcome: 'download_progress', progress: 20, created_at: ago(40) },
    { run_id: 'r3', from_version: '5.80.0', to_version: '5.81.0', outcome: 'download_progress', progress: 80, created_at: ago(9) },
    { run_id: 'r3', from_version: '5.80.0', to_version: '5.81.0', outcome: 'download_failed', created_at: ago(8) },
    { run_id: 'r4', from_version: '5.80.0', to_version: '5.81.0', outcome: 'download_progress', progress: 80, created_at: ago(30) },
    { run_id: 'r4', from_version: '5.80.0', to_version: '5.81.0', outcome: 'installed', created_at: ago(20) },
    { run_id: 'r5', from_version: '5.80.0', to_version: '5.81.0', outcome: 'permission_missing', created_at: ago(2) },
    { run_id: null, to_version: '5.81.0', outcome: 'installed', created_at: ago(1) },
  ];
  const l = summarizeLive(rows, now);
  assert.deepEqual(l.counts, { running: 1, stalled: 1, waiting: 1, done: 1, failed: 1 });
  assert.equal(l.runs.length, 5);
  assert.equal(l.runs[0].state, 'running');
  assert.equal(l.runs[0].progress, 60);
  assert.equal(l.runs[0].startedAt, ago(3));
  assert.equal(l.runs.find((x) => x.state === 'done').progress, 100);
  for (const x of l.runs) assert.equal('run_id' in x || 'runId' in x, false);
  assert.ok(LIVE_STALE_MS >= 10 * 60000);
  assert.deepEqual(summarizeLive(null), { counts: { running: 0, stalled: 0, waiting: 0, done: 0, failed: 0 }, runs: [] });
});

test('live view answers even when the reports cannot be read', async () => {
  const orig = globalThis.fetch;
  globalThis.fetch = async () => new Response('no', { status: 500 });
  try {
    const req = new Request('https://x/api/admin/updates/live');
    const r = await handleAdminUpdates(req, {}, {}, new URL(req.url), '/api/admin/updates/live', 'GET', {}, '', {});
    const j = await r.json();
    assert.equal(j.success, true);
    assert.equal(j.available, false);
  } finally {
    globalThis.fetch = orig;
  }
});
