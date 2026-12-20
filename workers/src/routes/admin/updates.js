import { logAudit } from '../../lib/admin-helpers.js';
import { NO_MATCH } from '../../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';
import { newestUpdate, summarizePeople } from '../../lib/update-people.js';
import { AUTO_PAUSE, neededFails, shouldAutoPause } from '../update_reports.js';

// Update control centre (Weltenbibliothek 7.0, item 25).
//   GET  /api/admin/updates          current release, rollout, reports
//   GET  /api/admin/updates/live     downloads running right now
//   GET  /api/admin/updates/people   who runs the newest update (root admin)
//   POST /api/admin/updates/rollout  { paused?: bool, percent?: 0..100, immediate?: bool }
// Reports in update_reports are anonymous (versions + outcome only; live
// steps carry a random run id that is made new for every update).
// Item 26: reports of signed-in accounts (update_verified_reports, v203) can
// pause the rollout by themselves; GET shows their counts and who paused.

const FAILS = ['download_failed', 'verify_failed', 'install_failed'];
// Steps of a running download; not results, so not counted as such.
const STEPS = ['download_started', 'download_progress'];
const ENDS = { installed: 'done', permission_missing: 'waiting', manifest_invalid: 'failed' };
for (const k of FAILS) ENDS[k] = 'failed';

/** A run without news for this long counts as stalled (app closed, no net). */
export const LIVE_STALE_MS = 15 * 60 * 1000;

/**
 * Groups live rows by run id. Each run gets its state (running, stalled,
 * waiting, done, failed), the highest progress step and the last time.
 * The run id itself is not returned.
 */
export function summarizeLive(rows, nowMs = Date.now()) {
  const runs = new Map();
  for (const r of rows || []) {
    const id = String(r.run_id || '');
    if (!id) continue;
    const t = String(r.created_at || '');
    if (!runs.has(id)) runs.set(id, { from: r.from_version || null, to: r.to_version || null, progress: 0, first: t, last: '', lastOutcome: null });
    const x = runs.get(id);
    if (Number.isFinite(r.progress) && r.progress > x.progress) x.progress = r.progress;
    if (t && t < x.first) x.first = t;
    if (t >= x.last) { x.last = t; x.lastOutcome = r.outcome; }
  }
  const list = [...runs.values()].map((x) => {
    let state = ENDS[x.lastOutcome] || null;
    if (!state) {
      const age = nowMs - Date.parse(x.last || 0);
      state = Number.isFinite(age) && age <= LIVE_STALE_MS ? 'running' : 'stalled';
    }
    return { fromVersion: x.from, toVersion: x.to, progress: state === 'done' ? 100 : x.progress, state, startedAt: x.first || null, lastAt: x.last || null };
  });
  list.sort((a, b) => String(b.lastAt).localeCompare(String(a.lastAt)));
  const counts = { running: 0, stalled: 0, waiting: 0, done: 0, failed: 0 };
  for (const x of list) counts[x.state]++;
  return { counts, runs: list.slice(0, 30) };
}

/** Groups report rows by target version: counts per outcome, top reasons. */
export function summarizeReports(rows) {
  const by = new Map();
  for (const r of rows || []) {
    const v = String(r.to_version || '');
    if (!v) continue;
    if (STEPS.includes(r.outcome)) {
      // Only "started" is counted, as how many downloads began.
      if (r.outcome === 'download_started') {
        if (!by.has(v)) by.set(v, { version: v, total: 0, started: 0, outcomes: {}, reasons: {}, last: null });
        by.get(v).started = (by.get(v).started || 0) + 1;
      }
      continue;
    }
    if (!by.has(v)) by.set(v, { version: v, total: 0, started: 0, outcomes: {}, reasons: {}, last: null });
    const s = by.get(v);
    s.total++;
    s.outcomes[r.outcome] = (s.outcomes[r.outcome] || 0) + 1;
    if (r.reason && FAILS.includes(r.outcome)) {
      const k = String(r.reason).slice(0, 80);
      s.reasons[k] = (s.reasons[k] || 0) + 1;
    }
    if (!s.last || String(r.created_at) > s.last) s.last = r.created_at;
  }
  return [...by.values()]
    .map((s) => {
      const fails = FAILS.reduce((n, k) => n + (s.outcomes[k] || 0), 0);
      const ok = s.outcomes.installed || 0;
      return {
        version: s.version,
        total: s.total,
        started: s.started || 0,
        installed: ok,
        failed: fails,
        failRate: ok + fails > 0 ? Math.round((fails / (ok + fails)) * 100) : 0,
        outcomes: s.outcomes,
        topReasons: Object.entries(s.reasons)
          .sort((a, b) => b[1] - a[1])
          .slice(0, 5)
          .map(([reason, count]) => ({ reason, count })),
        last: s.last,
      };
    })
    .sort((a, b) => cmpVersion(b.version, a.version));
}

function cmpVersion(a, b) {
  const p = (v) => v.split('.').map((x) => parseInt(x, 10) || 0);
  const x = p(a), y = p(b);
  for (let i = 0; i < 3; i++) if ((x[i] || 0) !== (y[i] || 0)) return (x[i] || 0) - (y[i] || 0);
  return 0;
}

/**
 * Counts of verified reports for the version being rolled out, after the
 * last resume, and whether the auto-pause rule is met.
 */
export function summarizeVerified(rows, resumedAt, offered = 0) {
  const since = resumedAt ? Date.parse(resumedAt) : NaN;
  let failed = 0, installed = 0;
  for (const r of rows || []) {
    if (Number.isFinite(since) && !(Date.parse(r.created_at) > since)) continue;
    if (r.outcome === 'failed') failed++;
    else if (r.outcome === 'installed') installed++;
  }
  const total = failed + installed;
  return {
    failed,
    installed,
    failRate: total > 0 ? Math.round((failed / total) * 100) : 0,
    offered: Math.max(0, Number(offered) || 0),
    neededFails: neededFails(offered),
    ruleMet: shouldAutoPause(failed, total, offered),
    minFails: AUTO_PAUSE.MIN_FAILS,
    cohortPct: AUTO_PAUSE.COHORT_PCT,
    minRate: AUTO_PAUSE.MIN_RATE,
    minAccountDays: AUTO_PAUSE.MIN_ACCOUNT_DAYS,
  };
}

/** Total from a PostgREST Content-Range header such as "0-0/42". */
export function countFromRange(h) {
  const m = /\/(\d+)$/.exec(String(h || ''));
  return m ? parseInt(m[1], 10) : 0;
}

/** Who/when fields for a pause or resume by an admin (columns of v203). */
export function rolloutAudit(patch, username, nowIso = new Date().toISOString()) {
  if (!('rollout_paused' in patch)) return {};
  return patch.rollout_paused
    ? { rollout_paused_by: String(username || 'admin').slice(0, 60), rollout_paused_at: nowIso }
    : { rollout_paused_by: null, rollout_paused_at: null, rollout_resumed_at: nowIso };
}

/** Validates the rollout change; returns { patch } or { error }. */
export function rolloutPatch(body) {
  const patch = {};
  if (body && 'paused' in body) {
    if (typeof body.paused !== 'boolean') return { error: 'paused muss true oder false sein' };
    patch.rollout_paused = body.paused;
    patch.rollout_paused_reason = body.paused
      ? String(body.reason || 'vom Admin angehalten').slice(0, 120)
      : null;
  }
  if (body && 'percent' in body) {
    const n = Number(body.percent);
    if (!Number.isInteger(n) || n < 0 || n > 100) return { error: 'percent muss 0 bis 100 sein' };
    patch.rollout_percent = n;
  }
  if (body && 'immediate' in body) {
    if (typeof body.immediate !== 'boolean') return { error: 'immediate muss true oder false sein' };
    patch.rollout_immediate = body.immediate;
  }
  if (Object.keys(patch).length === 0) return { error: 'Nichts zu ändern' };
  return { patch };
}

export async function handleAdminUpdates(request, env, ctx, url, path, method, caller, svcKey, svcHeaders) {
  if (method === 'GET' && path === '/api/admin/updates/live') {
    try {
      const since = new Date(Date.now() - 6 * 3600e3).toISOString();
      const r = await fetch(`${SUPABASE_URL}/rest/v1/update_reports?run_id=not.is.null&created_at=gte.${encodeURIComponent(since)}&select=run_id,from_version,to_version,outcome,progress,created_at&order=created_at.asc&limit=3000`, { headers: svcHeaders });
      if (!r.ok) return jsonResponse({ success: true, available: false, counts: {}, runs: [] });
      const live = summarizeLive(await r.json(), Date.now());
      return jsonResponse({ success: true, available: true, ...live, at: new Date().toISOString() });
    } catch (e) {
      return errorResponse(`Live-Daten nicht lesbar: ${e.message}`);
    }
  }

  if (method === 'GET' && path === '/api/admin/updates/people') {
    if (!caller.isRootAdmin) return errorResponse('Nur für den Haupt-Admin.', 403, 'root_admin_required');
    try {
      const get = async (q) => {
        const r = await fetch(`${SUPABASE_URL}/rest/v1/${q}`, { headers: svcHeaders });
        if (!r.ok) throw new Error(`${q.split('?')[0]} ${r.status}`);
        return r.json();
      };
      const cols = 'id,auth_uid,username,display_name,avatar_url,last_seen_at';
      const since = encodeURIComponent(new Date(Date.now() - 30 * 864e5).toISOString());
      const [history, status, recent] = await Promise.all([
        get('update_history?select=type,version,build_stamp,published_at&order=published_at.desc&limit=20'),
        get('update_status?select=*&order=seen_at.desc&limit=1000'),
        get(`profiles?select=${cols}&last_seen_at=gte.${since}&order=last_seen_at.desc&limit=1000`),
      ]);
      // Profiles of reporting devices that were not seen lately.
      const known = new Set(recent.flatMap((p) => [p.id, p.auth_uid]));
      const missing = status.map((r) => r.user_id).filter((u) => !known.has(u));
      const more = [];
      for (let i = 0; i < missing.length; i += 80) {
        const ids = missing.slice(i, i + 80).join(',');
        more.push(...await get(`profiles?select=${cols}&or=(id.in.(${ids}),auth_uid.in.(${ids}))`));
      }
      const newest = newestUpdate(history);
      return jsonResponse({
        success: true,
        newest: newest && { type: newest.type, version: newest.version, publishedAt: newest.published_at },
        ...summarizePeople(status, [...recent, ...more], newest),
      });
    } catch (e) {
      return errorResponse(`Update-Stand nicht lesbar: ${e.message}`, 502);
    }
  }

  if (method === 'GET' && path === '/api/admin/updates') {
    try {
      const since = new Date(Date.now() - 14 * 864e5).toISOString();
      const [cfgR, repR, histR] = await Promise.all([
        fetch(`${SUPABASE_URL}/rest/v1/app_config?platform=eq.android&select=*`, { headers: svcHeaders }),
        fetch(`${SUPABASE_URL}/rest/v1/update_reports?created_at=gte.${encodeURIComponent(since)}&select=to_version,outcome,reason,created_at&order=created_at.desc&limit=5000`, { headers: svcHeaders }),
        fetch(`${SUPABASE_URL}/rest/v1/update_history?select=type,version,patch_number,published_at&order=published_at.desc&limit=12`, { headers: svcHeaders }),
      ]);
      if (!cfgR.ok) return errorResponse(`app_config ${cfgR.status}`, 502);
      const cfg = (await cfgR.json())[0] || {};
      const reports = repR.ok ? await repR.json() : [];
      const history = histR.ok ? await histR.json() : [];
      let verified = null;
      if (cfg.latest_version) {
        const v = encodeURIComponent(cfg.latest_version);
        const [vR, oR] = await Promise.all([
          fetch(`${SUPABASE_URL}/rest/v1/update_verified_reports?to_version=eq.${v}&select=outcome,created_at&limit=10000`, { headers: svcHeaders }).catch(() => null),
          fetch(`${SUPABASE_URL}/rest/v1/update_offers?to_version=eq.${v}&select=user_id`, { headers: { ...svcHeaders, Prefer: 'count=exact', Range: '0-0' } }).catch(() => null),
        ]);
        const offered = oR && oR.ok ? countFromRange(oR.headers.get('Content-Range')) : 0;
        if (vR && vR.ok) verified = summarizeVerified(await vR.json(), cfg.rollout_resumed_at || null, offered);
      }
      let releasedAt = null;
      try { releasedAt = cfg.update_manifest ? JSON.parse(cfg.update_manifest).releasedAt || null : null; } catch (_) {}
      return jsonResponse({
        success: true,
        config: {
          latestVersion: cfg.latest_version || null,
          minVersion: cfg.min_version || null,
          apkSize: cfg.apk_size || null,
          hasChecksum: !!cfg.apk_sha256,
          signed: !!(cfg.update_manifest && cfg.update_signature),
          releasedAt,
          rolloutPercent: cfg.rollout_percent ?? 100,
          rolloutPaused: cfg.rollout_paused === true,
          rolloutImmediate: cfg.rollout_immediate === true,
          rolloutPausedReason: cfg.rollout_paused_reason || null,
          rolloutPausedAuto: cfg.rollout_paused === true && cfg.rollout_paused_by === 'auto',
          rolloutPausedBy: cfg.rollout_paused_by || null,
          rolloutPausedAt: cfg.rollout_paused_at || null,
          patchChangelog: cfg.patch_changelog || null,
          updatedAt: cfg.updated_at || null,
        },
        reportsAvailable: repR.ok,
        versions: summarizeReports(reports),
        verified,
        history,
        actionsUrl: 'https://github.com/manuelbrandner85/Weltenbibliothekapp/actions',
      });
    } catch (e) {
      return errorResponse(`Update-Daten nicht lesbar: ${e.message}`);
    }
  }

  if (method === 'POST' && path === '/api/admin/updates/rollout') {
    if (!caller.isHighPrivilege) return errorResponse('Admin oder Root-Admin erforderlich', 403, 'high_privilege_required');
    const body = await request.json().catch(() => ({}));
    const { patch, error } = rolloutPatch(body);
    if (error) return errorResponse(error, 400);
    const send = (b) => fetch(`${SUPABASE_URL}/rest/v1/app_config?platform=eq.android`, {
      method: 'PATCH',
      headers: { ...svcHeaders, 'Prefer': 'return=representation' },
      body: JSON.stringify(b),
    });
    const extra = rolloutAudit(patch, caller.username);
    let r = await send({ ...patch, ...extra });
    // Before migration v203 the who/when columns do not exist yet.
    if (!r.ok && r.status === 400 && Object.keys(extra).length) r = await send(patch);
    if (!r.ok) return errorResponse(`Supabase ${r.status}`, 502);
    logAudit(svcHeaders, {
      admin_username: caller.username,
      action: 'update_rollout',
      target_id: 'android',
      details: patch,
    });
    const row = (await r.json().catch(() => []))[0] || {};
    return jsonResponse({
      success: true,
      rolloutPercent: row.rollout_percent ?? patch.rollout_percent ?? null,
      rolloutPaused: row.rollout_paused ?? patch.rollout_paused ?? null,
      rolloutImmediate: row.rollout_immediate ?? patch.rollout_immediate ?? null,
    });
  }

  return NO_MATCH;
}
