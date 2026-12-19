// Run: node --test workers/update-autopause.test.mjs
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { countFromRange, handleAdminUpdates, rolloutAudit, summarizeVerified } from './src/routes/admin/updates.js';
import {
  AUTO_PAUSE, UPDATE_OFFER_PATH, UPDATE_REPORT_PATH, cleanOffer, cleanReport, handleUpdateReportRoutes,
  neededFails, reporterId, shouldAutoPause,
} from './src/routes/update_reports.js';
import { NO_MATCH } from './src/lib/dispatch.js';

const read = (p) => readFileSync(new URL(p, import.meta.url), 'utf8');
const MIGRATION = '../supabase/migrations/20261219_v203_update_auto_pause.sql';
const UID = '11111111-2222-4333-8444-555555555555';
const okUser = { sub: UID, role: 'authenticated' };

function call(body, { user = okUser, env = { SUPABASE_SERVICE_ROLE_KEY: 'k' }, fetchFn, method = 'POST', path = UPDATE_REPORT_PATH } = {}) {
  const req = new Request(`https://x${path}`, {
    method, body: method === 'POST' ? (typeof body === 'string' ? body : JSON.stringify(body)) : undefined,
  });
  return handleUpdateReportRoutes(req, env, {}, new URL(req.url), path, method, {
    verify: async () => user,
    fetch: fetchFn || (async () => Response.json({ counted: true, paused: false })),
  });
}

test('auto-pause rule: at least 5 failures and at least 20 percent', () => {
  assert.equal(AUTO_PAUSE.MIN_FAILS, 5);
  assert.equal(AUTO_PAUSE.COHORT_PCT, 2);
  assert.equal(AUTO_PAUSE.MIN_RATE, 20);
  assert.equal(AUTO_PAUSE.MIN_ACCOUNT_DAYS, 7);
  assert.equal(shouldAutoPause(4, 4), false, '4 failures are not enough');
  assert.equal(shouldAutoPause(5, 25), true, 'exactly 20 percent');
  assert.equal(shouldAutoPause(5, 26), false, '19 percent');
  assert.equal(shouldAutoPause(6, 27), true, '22 percent');
  assert.equal(shouldAutoPause(0, 0), false);
});

test('the needed failures grow with the accounts offered', () => {
  assert.equal(neededFails(0), 5);
  assert.equal(neededFails(250), 5);
  assert.equal(neededFails(251), 6);
  assert.equal(neededFails(300), 6);
  assert.equal(neededFails(10000), 200);
  assert.equal(shouldAutoPause(5, 5, 300), false);
  assert.equal(shouldAutoPause(6, 6, 300), true);
});

test('the SQL function uses the same numbers and only pauses', () => {
  const sql = read(MIGRATION);
  assert.match(sql, /c_min_fails\s+CONSTANT int := 5;/);
  assert.match(sql, /c_cohort_pct\s+CONSTANT int := 2;/);
  assert.match(sql, /c_min_rate\s+CONSTANT int := 20;/);
  assert.match(sql, /c_min_age CONSTANT interval := interval '7 days';/);
  assert.match(sql, /v_need := greatest\(c_min_fails, ceil\(v_offered \* c_cohort_pct \/ 100\.0\)::int\);/);
  assert.match(sql, /v_fails >= v_need AND v_fails \* 100 >= c_min_rate \* v_total/);
  // Age from auth.users, not from the profile; an earlier offer is needed.
  assert.match(sql, /FROM auth\.users x WHERE x\.id = p_user/);
  assert.match(sql, /NEW\.created_at := OLD\.created_at;/);
  assert.match(sql, /FROM public\.update_offers o[\s\S]*?o\.created_at < now\(\)/);
  assert.match(sql, /INSERT INTO public\.admin_audit_log/);
  // Forced offers (device names its old version) never count.
  assert.match(sql, /AND NOT o\.forced AND o\.created_at < now\(\)/);
  assert.match(sql, /WHERE to_version = p_to_version AND NOT forced;/);
  assert.match(sql, /SECURITY DEFINER\s+SET search_path = public, pg_temp/);
  assert.match(sql, /ENABLE ROW LEVEL SECURITY/);
  assert.match(sql, /PRIMARY KEY \(user_id, to_version\)/);
  assert.match(sql, /GRANT EXECUTE ON FUNCTION public\.update_report_verified\(uuid, text, text\) TO service_role;/);
  assert.match(sql, /Automatisch angehalten: %s Geräte melden Probleme mit %s/);
  // Pause only: no rollback of the release, minimum version never set.
  assert.doesNotMatch(sql, /min_version\s*=/);
  assert.doesNotMatch(sql, /latest_version\s*=\s*(?!p_to_version)\S/);
  assert.doesNotMatch(sql, /rollout_percent\s*=/);
  assert.doesNotMatch(sql, /TO (anon|authenticated)\b/);
});

test('the SQL test is registered and the limiter has its own namespace', () => {
  const wf = read('../.github/workflows/test_signup_sql.yml');
  assert.ok(wf.includes(' update_pause'));
  assert.ok(read('../supabase/tests/update_pause.sql').includes('20261219_v203_update_auto_pause.sql'));
  const toml = read('./wrangler.toml');
  assert.match(toml, /name\s+= "UPDATE_REPORT_LIMITER"[\s\S]*?namespace_id = "1023"/);
  const ids = [...toml.matchAll(/namespace_id = "(\d+)"/g)].map((m) => m[1]);
  assert.equal(new Set(ids).size, ids.length, 'namespace ids are unique');
  assert.ok(read('./api-worker.js').includes('handleUpdateReportRoutes'));
});

test('only real signed-in accounts can report', () => {
  assert.equal(reporterId(okUser), UID);
  assert.equal(reporterId(null), null);
  assert.equal(reporterId({ sub: UID, role: 'anon' }), null);
  assert.equal(reporterId({ sub: UID, role: 'authenticated', is_anonymous: true }), null);
  assert.equal(reporterId({ sub: 'user_123', role: 'authenticated' }), null);
});

test('offers are validated', () => {
  assert.deepEqual(cleanOffer({ from_version: '5.80.0', to_version: '5.81.1' }), { from: '5.80.0', version: '5.81.1' });
  assert.equal(cleanOffer({ from_version: '5.80', to_version: '5.81.1' }), null);
  assert.equal(cleanOffer({ to_version: '5.81.1' }), null);
  assert.equal(cleanOffer(null), null);
});

test('offer route: token required, account id from the token', async () => {
  assert.equal((await call({ from_version: '5.80.0', to_version: '5.81.1' }, { path: UPDATE_OFFER_PATH, user: null })).status, 401);
  assert.equal((await call({ from_version: 'x', to_version: '5.81.1' }, { path: UPDATE_OFFER_PATH })).status, 400);
  let sent;
  const keys = [];
  const env = { SUPABASE_SERVICE_ROLE_KEY: 'k', UPDATE_REPORT_LIMITER: { limit: async ({ key }) => { keys.push(key); return { success: true }; } } };
  const r = await call({ from_version: '5.80.0', to_version: '5.81.1', user_id: 'x' }, {
    path: UPDATE_OFFER_PATH, env,
    fetchFn: async (u, init) => { sent = { u, body: JSON.parse(init.body) }; return Response.json({ offered: true }); },
  });
  assert.equal(r.status, 200);
  assert.deepEqual(await r.json(), { ok: true, offered: true });
  assert.match(sent.u, /\/rest\/v1\/rpc\/update_offer_verified$/);
  assert.deepEqual(sent.body, { p_user: UID, p_from_version: '5.80.0', p_to_version: '5.81.1' });
  assert.deepEqual(keys, [`offer:${UID}`]);
});

test('reports are validated', () => {
  assert.deepEqual(cleanReport({ to_version: '5.81.1', outcome: 'install_failed' }),
    { version: '5.81.1', outcome: 'install_failed' });
  assert.deepEqual(cleanReport({ to_version: '5.81.1', outcome: 'installed' }).outcome, 'installed');
  assert.equal(cleanReport({ to_version: '5.81', outcome: 'installed' }), null);
  assert.equal(cleanReport({ to_version: '5.81.1', outcome: 'permission_missing' }), null);
  assert.equal(cleanReport({ to_version: '5.81.1; drop', outcome: 'installed' }), null);
  assert.equal(cleanReport(null), null);
});

test('report route: other paths, method, token', async () => {
  const req = new Request('https://x/api/other');
  assert.equal(await handleUpdateReportRoutes(req, {}, {}, new URL(req.url), '/api/other', 'GET'), NO_MATCH);
  assert.equal((await call(null, { method: 'GET' })).status, 405);
  assert.equal((await call({ to_version: '5.81.1', outcome: 'installed' }, { user: null })).status, 401);
  assert.equal((await call({ to_version: '5.81.1', outcome: 'installed' },
    { user: { ...okUser, is_anonymous: true } })).status, 401);
  assert.equal((await call({ to_version: '5.81.1', outcome: 'installed' }, { env: {} })).status, 503);
  assert.equal((await call('{nope')).status, 400);
  assert.equal((await call({ to_version: 'x', outcome: 'installed' })).status, 400);
  assert.equal((await call('x'.repeat(2000))).status, 413);
});

test('report route: rate limit per account', async () => {
  const keys = [];
  const env = {
    SUPABASE_SERVICE_ROLE_KEY: 'k',
    UPDATE_REPORT_LIMITER: { limit: async ({ key }) => { keys.push(key); return { success: false }; } },
  };
  const r = await call({ to_version: '5.81.1', outcome: 'installed' }, { env });
  assert.equal(r.status, 429);
  assert.deepEqual(keys, [`upd:${UID}`]);
});

test('report route: the account id comes from the token, not the body', async () => {
  let sent;
  const r = await call({ to_version: '5.81.1', outcome: 'install_failed', user_id: 'someone-else' }, {
    fetchFn: async (u, init) => { sent = { u, body: JSON.parse(init.body) }; return Response.json({ counted: true, paused: true }); },
  });
  assert.equal(r.status, 200);
  assert.deepEqual(await r.json(), { ok: true, counted: true });
  assert.match(sent.u, /\/rest\/v1\/rpc\/update_report_verified$/);
  assert.deepEqual(sent.body, { p_user: UID, p_to_version: '5.81.1', p_outcome: 'install_failed' });
});

test('report route: database errors are not passed on', async () => {
  const r = await call({ to_version: '5.81.1', outcome: 'installed' }, { fetchFn: async () => new Response('x', { status: 500 }) });
  assert.equal(r.status, 502);
  const r2 = await call({ to_version: '5.81.1', outcome: 'installed' }, { fetchFn: async () => { throw new Error('net'); } });
  assert.equal(r2.status, 502);
});

test('verified counts start after the last resume', () => {
  const rows = [
    { outcome: 'failed', created_at: '2026-12-19T08:00:00Z' },
    { outcome: 'failed', created_at: '2026-12-19T10:00:00Z' },
    { outcome: 'installed', created_at: '2026-12-19T11:00:00Z' },
    { outcome: 'installed', created_at: '2026-12-19T07:00:00Z' },
  ];
  const all = summarizeVerified(rows, null);
  assert.equal(all.failed, 2);
  assert.equal(all.installed, 2);
  assert.equal(all.failRate, 50);
  assert.equal(all.ruleMet, false);
  assert.equal(all.minFails, 5);
  const big = summarizeVerified(rows, null, 300);
  assert.equal(big.offered, 300);
  assert.equal(big.neededFails, 6);
  assert.equal(countFromRange('0-0/42'), 42);
  assert.equal(countFromRange('*/0'), 0);
  assert.equal(countFromRange(null), 0);
  const after = summarizeVerified(rows, '2026-12-19T09:00:00Z');
  assert.equal(after.failed, 1);
  assert.equal(after.installed, 1);
  assert.deepEqual(summarizeVerified(null, null).failed, 0);
});

test('admin pause and resume record who and when', () => {
  const t = '2026-12-19T12:00:00.000Z';
  assert.deepEqual(rolloutAudit({ rollout_paused: true }, 'Chef', t),
    { rollout_paused_by: 'Chef', rollout_paused_at: t });
  assert.deepEqual(rolloutAudit({ rollout_paused: false }, 'Chef', t),
    { rollout_paused_by: null, rollout_paused_at: null, rollout_resumed_at: t });
  assert.deepEqual(rolloutAudit({ rollout_percent: 25 }, 'Chef', t), {});
});

test('update centre shows an automatic pause and the verified counts', async () => {
  const orig = globalThis.fetch;
  globalThis.fetch = async (u) => {
    const s = String(u);
    if (s.includes('/app_config')) {
      return Response.json([{ latest_version: '5.81.1', rollout_paused: true, rollout_paused_by: 'auto',
        rollout_paused_reason: 'Automatisch angehalten: 6 Geräte melden Probleme mit 5.81.1',
        rollout_paused_at: '2026-12-19T10:00:00Z', rollout_resumed_at: null }]);
    }
    if (s.includes('/update_offers')) {
      return new Response('[]', { status: 200, headers: { 'Content-Range': '0-0/40' } });
    }
    if (s.includes('/update_verified_reports')) {
      assert.match(s, /to_version=eq\.5\.81\.1/);
      return Response.json([...Array(6)].map(() => ({ outcome: 'failed', created_at: '2026-12-19T09:00:00Z' })));
    }
    return Response.json([]);
  };
  try {
    const req = new Request('https://x/api/admin/updates');
    const r = await handleAdminUpdates(req, {}, {}, new URL(req.url), '/api/admin/updates', 'GET', {}, '', {});
    const j = await r.json();
    assert.equal(j.config.rolloutPausedAuto, true);
    assert.equal(j.config.rolloutPausedAt, '2026-12-19T10:00:00Z');
    assert.equal(j.verified.failed, 6);
    assert.equal(j.verified.ruleMet, true);
    assert.equal(j.verified.offered, 40);
  } finally {
    globalThis.fetch = orig;
  }
});

test('admin resume falls back when the new columns are missing', async () => {
  const orig = globalThis.fetch;
  const bodies = [];
  globalThis.fetch = async (u, init) => {
    if (String(u).includes('/admin_audit_log')) return new Response(null, { status: 201 });
    bodies.push(JSON.parse(init.body));
    return bodies.length === 1 ? new Response('bad', { status: 400 }) : Response.json([{ rollout_paused: false }]);
  };
  try {
    const req = new Request('https://x/api/admin/updates/rollout', { method: 'POST', body: '{"paused":false}' });
    const r = await handleAdminUpdates(req, {}, {}, new URL(req.url), '/api/admin/updates/rollout', 'POST',
      { username: 'Chef', isHighPrivilege: true }, '', {});
    assert.equal(r.status, 200);
    assert.ok('rollout_resumed_at' in bodies[0]);
    assert.deepEqual(bodies[1], { rollout_paused: false, rollout_paused_reason: null });
  } finally {
    globalThis.fetch = orig;
  }
});
