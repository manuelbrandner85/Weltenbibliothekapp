import { callerLevel, canonicalUserId, checkOutranks, logAudit, resolveProfileUuid, roleLevel } from '../../lib/admin-helpers.js';
import { berlinDay, fetchNamedProfiles, joinedWithinDays } from '../../lib/admin-stats.js';
import { recordProfileSession } from '../../lib/auth.js';
import { NO_MATCH } from '../../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';
import { parseSuggestRequest, suggestNoticeTexts } from '../../lib/schalter-ki.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
/** Mute length in minutes (0..10080). 0 lifts the mute; missing means 60. */
export function parseMuteMinutes(value) {
  if (value === undefined || value === null || value === '') return 60;
  const n = Number(value);
  if (!Number.isFinite(n)) return 60;
  return Math.max(0, Math.min(10080, Math.round(n)));
}

/** PostgREST query for the filtered audit search. Inputs are encoded. */
// Longest stored switch value: 300 characters of notice text plus the
// settings trailer (kind, automatic end, expected end) the admin app adds.
export const FLAG_VALUE_MAX = 1000;

// Checks the value of a feature flag: a string (or empty = cleared) of at
// most FLAG_VALUE_MAX characters. Returns { ok, value } or { ok, error }.
export function parseFlagValue(raw) {
  if (raw === undefined || raw === null || raw === '') return { ok: true, value: null };
  if (typeof raw !== 'string') return { ok: false, error: 'value muss Text sein' };
  if (raw.length > FLAG_VALUE_MAX) {
    return { ok: false, error: `value zu lang (max. ${FLAG_VALUE_MAX} Zeichen)` };
  }
  return { ok: true, value: raw };
}

export function buildAuditLogQuery(params) {
  const clean = (v) => String(v || '').replace(/[*,()]/g, ' ').trim().slice(0, 80);
  const limit = Math.max(1, Math.min(500, parseInt(params.get('limit') || '100', 10) || 100));
  const parts = ['select=*', 'order=created_at.desc', `limit=${limit}`];
  const actor = clean(params.get('actor'));
  const action = clean(params.get('action'));
  if (actor) parts.push(`admin_username=ilike.${encodeURIComponent(`*${actor}*`)}`);
  if (action) parts.push(`action=ilike.${encodeURIComponent(`*${action}*`)}`);
  const from = Date.parse(params.get('from') || '');
  const to = Date.parse(params.get('to') || '');
  if (!Number.isNaN(from)) parts.push(`created_at=gte.${new Date(from).toISOString()}`);
  if (!Number.isNaN(to)) parts.push(`created_at=lte.${new Date(to).toISOString()}`);
  return parts.join('&');
}

/** user_vorhang_progress row -> { module_code, status, progress_percent, updated_at }. */
export function moduleProgressRow(r) {
  const steps = [r.theory_read, r.case_study_read, r.exercise_completed, r.test_passed];
  const done = steps.filter(Boolean).length;
  const finished = Boolean(r.completed_at) || r.test_passed === true;
  return {
    module_code: r.vorhang_modules?.module_code || '-',
    status: finished ? 'completed' : done > 0 ? 'in_progress' : 'not_started',
    progress_percent: finished ? 100 : Math.round((done / steps.length) * 100),
    updated_at: r.completed_at || null,
  };
}

const _BERLIN_PARTS = new Intl.DateTimeFormat('en-GB', {
  timeZone: 'Europe/Berlin', weekday: 'short', hour: '2-digit', hourCycle: 'h23',
});
const _WEEKDAYS = { Mon: 1, Tue: 2, Wed: 3, Thu: 4, Fri: 5, Sat: 6, Sun: 7 };

/**
 * Weekday (1=Mon..7=Sun) and hour (0..23) of a timestamp in German time.
 * The worker runs in UTC, so getHours() would shift the heatmap by 1-2 h.
 */
export function berlinWeekdayHour(iso) {
  const ms = Date.parse(iso || '');
  if (Number.isNaN(ms)) return null;
  const parts = Object.fromEntries(_BERLIN_PARTS.formatToParts(new Date(ms)).map((p) => [p.type, p.value]));
  const weekday = _WEEKDAYS[parts.weekday];
  const hour = Number(parts.hour) % 24;
  if (!weekday || !Number.isFinite(hour)) return null;
  return { weekday, hour };
}

export async function handleAdminMisc(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif) {

      // ════════════════════════════════════════════════════════════════
      // v123: NEW ENDPOINTS -- Shadow-ban, Temp-Mute, Bulk, Feature Flags,
      //   Announcements, Insights, Health (enriched).
      // ════════════════════════════════════════════════════════════════

      // ── POST /api/admin/users/:userId/shadow-ban ─────────────────
      if (method === 'POST' && path.includes('/users/') && path.endsWith('/shadow-ban')) {
        if (!caller.isRootAdmin) return errorResponse('Root-Admin erforderlich', 403);
        try {
          const rawUserId = path.split('/')[4];
          if (!rawUserId) return errorResponse('userId fehlt', 400);
          const userId = await resolveProfileUuid(rawUserId, svcHeaders) ?? rawUserId;
          const body = await request.json().catch(() => ({}));
          const enable = body.enable !== false;
          const patchRes = await fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${userId}`, {
            method: 'PATCH',
            headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
            body: JSON.stringify({ shadow_banned: enable }),
          });
          if (!patchRes.ok) return errorResponse(`Shadow-ban patch failed: ${patchRes.status}`);
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: enable ? 'shadow_ban' : 'shadow_unban',
            target_id: userId,
            details: { enable },
            undo_payload: JSON.stringify({ action: enable ? 'shadow_unban' : 'shadow_ban', user_id: userId }),
          });
          return jsonResponse({ success: true, shadow_banned: enable, user_id: userId });
        } catch (e) { return errorResponse(`Shadow-ban Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/users/:userId/temp-mute ──────────────────
      // duration_minutes=0 = unmute
      if (method === 'POST' && path.includes('/users/') && path.endsWith('/temp-mute')) {
        try {
          const rawUserId = path.split('/')[4];
          if (!rawUserId) return errorResponse('userId fehlt', 400);
          const target = await checkOutranks(caller, rawUserId, svcHeaders);
          if (target.error) return errorResponse(target.error.message, target.error.status, 'insufficient_privilege');
          const userId = target.profileId;
          const body = await request.json().catch(() => ({}));
          // 0 lifts the mute; only a missing value means the default hour.
          const durationMinutes = parseMuteMinutes(body.duration_minutes);
          const mutedUntil = durationMinutes > 0
            ? new Date(Date.now() + durationMinutes * 60 * 1000).toISOString()
            : null;
          const patchRes = await fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}`, {
            method: 'PATCH',
            headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
            body: JSON.stringify({ muted_until: mutedUntil }),
          });
          if (!patchRes.ok) return errorResponse(`Temp-mute patch failed: ${patchRes.status}`);
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: durationMinutes > 0 ? 'temp_mute' : 'temp_unmute',
            target_id: userId,
            details: { duration_minutes: durationMinutes, muted_until: mutedUntil, reason: body.reason },
            undo_payload: JSON.stringify({ action: 'temp_unmute', user_id: userId }),
          });
          return jsonResponse({ success: true, muted_until: mutedUntil, user_id: userId });
        } catch (e) { return errorResponse(`Temp-mute Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/users/bulk-warn ──────────────────────────
      if (method === 'POST' && path === '/api/admin/users/bulk-warn') {
        try {
          const body = await request.json().catch(() => ({}));
          const userIds = Array.isArray(body.user_ids) ? body.user_ids : [];
          const reason = String(body.reason || 'Regelverstoß (Bulk)').slice(0, 500);
          if (userIds.length === 0) return errorResponse('user_ids erforderlich', 400);
          let warned = 0;
          for (const rawUid of userIds) {
            try {
              const uid = await resolveProfileUuid(rawUid, svcHeaders) ?? rawUid;
              // Insert into admin_warnings
              await fetch(`${SUPABASE_URL}/rest/v1/admin_warnings`, {
                method: 'POST',
                headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
                body: JSON.stringify({
                  user_id: uid,
                  warned_by: caller.userId,
                  reason,
                  created_at: new Date().toISOString(),
                }),
              });
              warned++;
            } catch (_) {}
          }
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'bulk_warn',
            details: { count: warned, reason, user_ids: userIds.slice(0, 10) },
          });
          return jsonResponse({ success: true, warned });
        } catch (e) { return errorResponse(`Bulk-warn Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/users/bulk-role ──────────────────────────
      if (method === 'POST' && path === '/api/admin/users/bulk-role') {
        try {
          const body = await request.json().catch(() => ({}));
          const userIds = Array.isArray(body.user_ids) ? body.user_ids : [];
          const newRole = String(body.role || '').toLowerCase().replace('-', '_');
          const allowedRoles = ['user', 'moderator', 'content_editor', 'admin', 'root_admin'];
          if (!allowedRoles.includes(newRole)) return errorResponse('Ungueltige Rolle', 400);
          if (userIds.length === 0) return errorResponse('user_ids erforderlich', 400);
          // Role hierarchy check
          const myLevel = callerLevel(caller);
          if (Math.max(1, roleLevel(newRole)) >= myLevel) return errorResponse('Unzureichende Berechtigung', 403);
          let changed = 0;
          let skipped = 0;
          for (const rawUid of userIds) {
            try {
              // Never change the role of someone with an equal or higher rank,
              // and only ever the resolved profile.
              const target = await checkOutranks(caller, rawUid, svcHeaders);
              if (target.error) { skipped++; continue; }
              const uid = target.profileId;
              const res = await fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(uid)}`, {
                method: 'PATCH',
                headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
                body: JSON.stringify({ role: newRole }),
              });
              if (res.ok) changed++;
            } catch (_) {}
          }
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'bulk_role_change',
            details: { new_role: newRole, count: changed, user_ids: userIds.slice(0, 10) },
          });
          return jsonResponse({ success: true, changed, skipped, new_role: newRole });
        } catch (e) { return errorResponse(`Bulk-role Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/feature-flags ──────────────────────────────
      if (method === 'GET' && path === '/api/admin/feature-flags') {
        try {
          const res = await fetch(`${SUPABASE_URL}/rest/v1/feature_flags?select=*&order=key.asc`, {
            headers: svcHeaders,
          });
          const flags = res.ok ? await res.json() : [];
          return jsonResponse({ success: true, flags });
        } catch (e) { return errorResponse(`Feature-flags Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/notice-suggestions ────────────────────────
      // Three AI suggestions for a Schalter notice text. Nothing is stored.
      if (method === 'POST' && path === '/api/admin/notice-suggestions') {
        if (!caller.isRootAdmin) return errorResponse('Root-Admin erforderlich', 403);
        // Shares the AI limiter binding with its own key prefix.
        const limiter = env.DETECTOR_LIMITER;
        if (limiter && !(await limiter.limit({ key: `schalter-ki:${caller.username || 'root'}` })).success) {
          return errorResponse('Zu viele Anfragen in kurzer Zeit. Bitte warte eine Minute.', 429, 'RATE_LIMITED');
        }
        const req = parseSuggestRequest(await request.json().catch(() => ({})));
        if (!req.ok) return errorResponse(req.error, 400);
        try {
          const suggestions = await suggestNoticeTexts(env, req);
          return jsonResponse({ success: true, suggestions });
        } catch (e) {
          return errorResponse(e.message || 'Die KI ist gerade nicht erreichbar.', 503);
        }
      }

      // ── POST /api/admin/feature-flags/:key ────────────────────────
      if (method === 'POST' && path.startsWith('/api/admin/feature-flags/')) {
        if (!caller.isRootAdmin) return errorResponse('Root-Admin erforderlich', 403);
        try {
          const key = path.split('/').pop();
          if (!key) return errorResponse('key fehlt', 400);
          const body = await request.json().catch(() => ({}));
          const enabled = body.enabled !== false;
          const world = body.world || null;
          const checked = parseFlagValue(body.value);
          if (!checked.ok) return errorResponse(checked.error, 400);
          const value = checked.value;
          const upsertRes = await fetch(`${SUPABASE_URL}/rest/v1/feature_flags`, {
            method: 'POST',
            headers: { ...svcHeaders, 'Prefer': 'resolution=merge-duplicates,return=minimal' },
            body: JSON.stringify({
              key,
              enabled,
              world,
              value,
              updated_by: caller.username,
              updated_at: new Date().toISOString(),
            }),
          });
          if (!upsertRes.ok) return errorResponse(`Feature-flag upsert failed: ${upsertRes.status}`);
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: enabled ? 'feature_flag_enable' : 'feature_flag_disable',
            details: { key, world, value },
            undo_payload: JSON.stringify({ action: enabled ? 'feature_flag_disable' : 'feature_flag_enable', key, world }),
          });
          return jsonResponse({ success: true, key, enabled });
        } catch (e) { return errorResponse(`Feature-flag Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/announcements ──────────────────────────────
      if (method === 'GET' && path === '/api/admin/announcements') {
        try {
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/scheduled_announcements?select=*&order=run_at.asc&limit=100`,
            { headers: svcHeaders }
          );
          const announcements = res.ok ? await res.json() : [];
          return jsonResponse({ success: true, announcements });
        } catch (e) { return errorResponse(`Announcements Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/announcements ─────────────────────────────
      if (method === 'POST' && path === '/api/admin/announcements') {
        // Reaches many users, like the broadcast routes: admins only.
        if (!caller.isHighPrivilege) {
          return errorResponse('Nur Admins dürfen Ankündigungen planen', 403, 'insufficient_privilege');
        }
        try {
          const body = await request.json().catch(() => ({}));
          const title = String(body.title || '').slice(0, 200);
          const msgBody = String(body.body || '').slice(0, 2000);
          const runAt = body.run_at ? new Date(body.run_at).toISOString() : new Date(Date.now() + 3600000).toISOString();
          if (!title || !msgBody) return errorResponse('title und body erforderlich', 400);
          const insRes = await fetch(`${SUPABASE_URL}/rest/v1/scheduled_announcements`, {
            method: 'POST',
            headers: { ...svcHeaders, 'Prefer': 'return=representation' },
            body: JSON.stringify({
              title,
              body: msgBody,
              run_at: runAt,
              world: body.world || null,
              push: body.push === true,
              sent: false,
              created_by: caller.username,
            }),
          });
          const row = insRes.ok ? (await insRes.json())[0] : null;
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'announcement_scheduled',
            details: { title, run_at: runAt, world: body.world },
          });
          return jsonResponse({ success: insRes.ok, announcement: row });
        } catch (e) { return errorResponse(`Announcement Fehler: ${e.message}`); }
      }

      // ── DELETE /api/admin/announcements/:id ───────────────────────
      if (method === 'DELETE' && path.startsWith('/api/admin/announcements/')) {
        if (!caller.isHighPrivilege) {
          return errorResponse('Nur Admins dürfen Ankündigungen löschen', 403, 'insufficient_privilege');
        }
        try {
          const id = canonicalUserId(path.split('/').pop());
          if (!id) return errorResponse('Ungültige id', 400);
          const delRes = await fetch(
            `${SUPABASE_URL}/rest/v1/scheduled_announcements?id=eq.${encodeURIComponent(id)}&sent=eq.false`,
            { method: 'DELETE', headers: svcHeaders }
          );
          return jsonResponse({ success: delRes.ok });
        } catch (e) { return errorResponse(`Announcement-Delete Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/audit-log?actor=&action=&from=&to=&limit= ──
      // Filtered audit search (admin search sheet).
      if (method === 'GET' && path === '/api/admin/audit-log') {
        try {
          const q = buildAuditLogQuery(url.searchParams);
          const res = await fetch(`${SUPABASE_URL}/rest/v1/admin_audit_log?${q}`, { headers: svcHeaders });
          if (!res.ok) return errorResponse(`Audit-Suche fehlgeschlagen: ${res.status}`, 502);
          const entries = await res.json().catch(() => []);
          return jsonResponse({ success: true, entries: Array.isArray(entries) ? entries : [] });
        } catch (e) { return errorResponse(`Audit-Suche Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/audit-log/:id/undo ──────────────────────
      if (method === 'POST' && path.includes('/audit-log/') && path.endsWith('/undo')) {
        if (!caller.isRootAdmin) return errorResponse('Root-Admin erforderlich', 403);
        try {
          const parts = path.split('/');
          const entryId = parts[parts.length - 2];
          // Fetch entry to get undo_payload
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/admin_audit_log?id=eq.${encodeURIComponent(entryId)}&select=*&limit=1`,
            { headers: svcHeaders }
          );
          const rows = res.ok ? await res.json() : [];
          const entry = rows[0];
          if (!entry) return errorResponse('Eintrag nicht gefunden', 404);
          const undoPayload = entry.undo_payload;
          if (!undoPayload) return errorResponse('Keine Undo-Information vorhanden', 422);
          let payload;
          try { payload = typeof undoPayload === 'string' ? JSON.parse(undoPayload) : undoPayload; } catch (_) {
            return errorResponse('Undo-Payload konnte nicht geparst werden', 422);
          }
          // Execute undo based on action
          const undoAction = payload.action;
          if (undoAction === 'shadow_unban' || undoAction === 'shadow_ban') {
            const enable = undoAction === 'shadow_ban';
            await fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${payload.user_id}`, {
              method: 'PATCH',
              headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
              body: JSON.stringify({ shadow_banned: enable }),
            });
          } else if (undoAction === 'temp_unmute') {
            await fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${payload.user_id}`, {
              method: 'PATCH',
              headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
              body: JSON.stringify({ muted_until: null }),
            });
          } else if (undoAction === 'feature_flag_enable' || undoAction === 'feature_flag_disable') {
            const enable = undoAction === 'feature_flag_enable';
            await fetch(`${SUPABASE_URL}/rest/v1/feature_flags`, {
              method: 'POST',
              headers: { ...svcHeaders, 'Prefer': 'resolution=merge-duplicates,return=minimal' },
              body: JSON.stringify({ key: payload.key, enabled: enable, world: payload.world, updated_by: caller.username, updated_at: new Date().toISOString() }),
            });
          } else {
            return errorResponse(`Undo fuer Aktion '${undoAction}' nicht unterstuetzt`, 422);
          }
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: `undo_${entry.action || 'action'}`,
            details: { original_entry_id: entryId, undo_action: undoAction },
          });
          return jsonResponse({ success: true, undo_action: undoAction });
        } catch (e) { return errorResponse(`Undo Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/insights ───────────────────────────────────
      if (method === 'GET' && path === '/api/admin/insights') {
        try {
          // Parallel fetch for all insights data.
          // People with a profile of their own, as in the user list.
          const DAY = 86400000;
          const today = berlinDay(Date.now());
          const weekAgo = new Date(Date.now() - 7 * DAY).toISOString();
          const [named, activityRows, videos] = await Promise.all([
            fetchNamedProfiles(svcHeaders),
            ...[
              `user_activity_log?select=world,created_at&created_at=gte.${weekAgo}&order=created_at.desc&limit=1000`,
              `archive_videos?select=youtube_title,worlds&status=eq.confirmed&order=created_at.desc&limit=5`,
            ].map(async (q) => {
              const r = await fetch(`${SUPABASE_URL}/rest/v1/${q}`, { headers: svcHeaders });
              return r.ok ? r.json() : [];
            }),
          ]);
          const seen = (p) => (p.last_seen_at ? Date.parse(p.last_seen_at) : 0);
          const online = named.filter((p) => Date.now() - seen(p) < 5 * 60000);
          const daily = [];
          for (let d = 6; d >= 0; d--) {
            const day = berlinDay(Date.now() - d * DAY);
            daily.push({
              date: day,
              count: named.filter((p) => berlinDay(Date.parse(p.created_at)) === day).length,
            });
          }
          const worlds = {};
          for (const p of named) {
            const w = worlds[p.world || 'materie'] ||= { users: 0, active_today: 0 };
            w.users++;
            if (seen(p) && berlinDay(seen(p)) === today) w.active_today++;
          }

          // Heatmap from activity log (hour x weekday)
          const heatmap = [];
          const heatmapCells = {};
          for (const row of activityRows) {
            const cell = berlinWeekdayHour(row.created_at);
            if (!cell) continue;
            const k = `${cell.weekday}-${cell.hour}`;
            heatmapCells[k] = (heatmapCells[k] || 0) + 1;
          }
          for (const [k, count] of Object.entries(heatmapCells)) {
            const [wd, h] = k.split('-').map(Number);
            heatmap.push({ weekday: wd, hour: h, count });
          }

          const topVideos = videos.map((v) => ({ title: v.youtube_title }));

          return jsonResponse({
            success: true,
            growth: {
              total_users: named.length,
              users_today: daily[6].count,
              users_week: joinedWithinDays(named, 7),
              daily_new: daily,
            },
            online_now: online.length,
            online_worlds: [...new Set(online.map((p) => p.world).filter(Boolean))],
            heatmap,
            worlds,
            top_articles: [],
            top_videos: topVideos,
          });
        } catch (e) { return errorResponse(`Insights Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/health (enriched) ──────────────────────────
      if (method === 'GET' && path === '/api/admin/health') {
        try {
          const checks = await Promise.allSettled([
            fetch(`${SUPABASE_URL}/rest/v1/profiles?select=count&limit=1`, { headers: svcHeaders, signal: AbortSignal.timeout(5000) }),
          ]);
          const dbOk = checks[0].status === 'fulfilled' && checks[0].value.ok;
          return jsonResponse({
            success: true,
            services: {
              supabase: { status: dbOk ? 'green' : 'red', label: dbOk ? 'Verbunden' : 'Fehler' },
              worker: { status: 'green', label: 'Laufend' },
            },
            timestamp: new Date().toISOString(),
          });
        } catch (e) { return errorResponse(`Health Fehler: ${e.message}`); }
      }

      // ════════════════════════════════════════════════════════════════
      // v124: SENSITIVE ADMIN -- Impersonation (read-only) + IP/Device-Linking
      // ════════════════════════════════════════════════════════════════

      // ── POST /api/admin/impersonation/start ──────────────────────
      // Body: { target_user_id }
      // Schreibt Audit-Eintrag (action='impersonation_view') und gibt OK
      // zurueck. Der Client zeigt danach einen read-only Snapshot des Users
      // an -- KEIN echter Login-Wechsel, keine Schreibrechte.
      if (method === 'POST' && path === '/api/admin/impersonation/start') {
        if (!caller.isRootAdmin) {
          return errorResponse('Root-Admin erforderlich', 403);
        }
        try {
          const body = await request.clone().json().catch(() => ({}));
          const targetId = String(body.target_user_id || '').trim();
          if (!targetId) return errorResponse('target_user_id fehlt', 400);
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'impersonation_view',
            target_id: targetId,
            details: {
              reason: String(body.reason || '').slice(0, 240) || null,
              read_only: true,
            },
          });
          return jsonResponse({
            success: true,
            target_user_id: targetId,
            read_only: true,
          });
        } catch (e) {
          return errorResponse(`Impersonation-Start Fehler: ${e.message}`);
        }
      }

      // ── GET /api/admin/users/:userId/linked-accounts ─────────────
      // Findet andere Profile die SHA256-gleiche ip_hash oder ua_hash
      // teilen. Liefert pseudonyme Treffer (nur Profil-ID/Username/Avatar,
      // KEINE Klartext-IPs). Root-Admin only. 90-Tage-Fenster.
      if (method === 'GET' && path.startsWith('/api/admin/users/') &&
          path.endsWith('/linked-accounts')) {
        if (!caller.isRootAdmin) {
          return errorResponse('Root-Admin erforderlich', 403);
        }
        try {
          const userId = path.split('/')[4];
          if (!userId) return errorResponse('userId fehlt', 400);

          // Audit log fuer DSGVO-Nachweis: jede Abfrage protokollieren.
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'linked_accounts_query',
            target_id: userId,
            details: {},
          });

          // 1) Alle Sessions des Ziel-Users holen (max 200, last 90d).
          const cutoff = new Date(Date.now() - 90 * 24 * 60 * 60 * 1000)
              .toISOString();
          const ownRes = await fetch(
            `${SUPABASE_URL}/rest/v1/profile_sessions?profile_id=eq.${encodeURIComponent(userId)}&last_seen=gte.${encodeURIComponent(cutoff)}&select=ip_hash,ua_hash,first_seen,last_seen&order=last_seen.desc&limit=200`,
            { headers: svcHeaders },
          );
          const ownSessions = ownRes.ok ? await ownRes.json().catch(() => []) : [];
          if (!Array.isArray(ownSessions) || ownSessions.length === 0) {
            return jsonResponse({
              success: true,
              linked: [],
              own_sessions: 0,
              note: 'Keine Sessions in den letzten 90 Tagen.',
            });
          }
          const ipHashes = [...new Set(ownSessions.map(s => s.ip_hash))];

          // 2) Andere Profile mit gleicher ip_hash finden.
          const ipList = ipHashes
              .slice(0, 50)
              .map(h => `"${h}"`)
              .join(',');
          const matchRes = await fetch(
            `${SUPABASE_URL}/rest/v1/profile_sessions?ip_hash=in.(${ipList})&profile_id=neq.${encodeURIComponent(userId)}&last_seen=gte.${encodeURIComponent(cutoff)}&select=profile_id,ip_hash,ua_hash,first_seen,last_seen&order=last_seen.desc&limit=500`,
            { headers: svcHeaders },
          );
          const matches = matchRes.ok ? await matchRes.json().catch(() => []) : [];

          // 3) Aggregieren pro profile_id.
          const byProfile = new Map();
          for (const m of matches) {
            const pid = m.profile_id;
            if (!byProfile.has(pid)) {
              byProfile.set(pid, {
                profile_id: pid,
                shared_ips: new Set(),
                shared_uas: new Set(),
                first_seen: m.first_seen,
                last_seen: m.last_seen,
                hit_count: 0,
              });
            }
            const agg = byProfile.get(pid);
            agg.shared_ips.add(m.ip_hash);
            agg.shared_uas.add(m.ua_hash);
            agg.hit_count += 1;
            if (m.last_seen > agg.last_seen) agg.last_seen = m.last_seen;
            if (m.first_seen < agg.first_seen) agg.first_seen = m.first_seen;
          }
          const linkedIds = [...byProfile.keys()].slice(0, 50);

          // 4) Anreichern: username/role/avatar fuer Anzeige (kein PII darueber hinaus).
          let profilesById = {};
          if (linkedIds.length > 0) {
            const idList = linkedIds.map(i => encodeURIComponent(i)).join(',');
            const profRes = await fetch(
              `${SUPABASE_URL}/rest/v1/profiles?id=in.(${idList})&select=id,username,display_name,role,avatar_emoji,created_at`,
              { headers: svcHeaders },
            );
            const profRows = profRes.ok ? await profRes.json().catch(() => []) : [];
            for (const p of profRows) {
              profilesById[p.id] = p;
            }
          }
          const linked = linkedIds.map(pid => {
            const agg = byProfile.get(pid);
            const profile = profilesById[pid] || {};
            return {
              profile_id: pid,
              username: profile.username || null,
              display_name: profile.display_name || null,
              role: profile.role || null,
              avatar_emoji: profile.avatar_emoji || null,
              created_at: profile.created_at || null,
              shared_ip_count: agg.shared_ips.size,
              shared_ua_count: agg.shared_uas.size,
              hit_count: agg.hit_count,
              first_seen: agg.first_seen,
              last_seen: agg.last_seen,
            };
          });

          return jsonResponse({
            success: true,
            own_sessions: ownSessions.length,
            linked,
            window_days: 90,
          });
        } catch (e) {
          return errorResponse(`Linked-Accounts Fehler: ${e.message}`);
        }
      }

      // ── GET /api/admin/users/:userId/impersonation-snapshot ──────
      // Read-only Snapshot fuer "View as User" -- nur Daten die der User
      // selber sehen wuerde: Aktivitaet, Notification-Prefs, Module-Progress.
      if (method === 'GET' && path.startsWith('/api/admin/users/') &&
          path.endsWith('/impersonation-snapshot')) {
        if (!caller.isRootAdmin) {
          return errorResponse('Root-Admin erforderlich', 403);
        }
        try {
          const userId = path.split('/')[4];
          if (!userId) return errorResponse('userId fehlt', 400);

          const [actRes, prefRes, progRes] = await Promise.allSettled([
            fetch(
              `${SUPABASE_URL}/rest/v1/user_activity_log?user_id=eq.${encodeURIComponent(userId)}&select=kind,world,label,created_at&order=created_at.desc&limit=30`,
              { headers: svcHeaders },
            ),
            // Profile selection: stick to fields that are guaranteed to exist
            // post-v128. notification_preferences / locale may not exist on
            // every schema -- the snapshot is best-effort.
            fetch(
              `${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}&select=xp,world,created_at,last_seen_at`,
              { headers: svcHeaders },
            ),
            fetch(
              // user_module_progress does not exist; progress lives in
              // user_vorhang_progress (one row per module, see v60).
              `${SUPABASE_URL}/rest/v1/user_vorhang_progress?user_id=eq.${encodeURIComponent(userId)}&select=theory_read,case_study_read,exercise_completed,test_passed,completed_at,vorhang_modules(module_code)&limit=20`,
              { headers: svcHeaders },
            ),
          ]);

          const activity = actRes.status === 'fulfilled' && actRes.value.ok
              ? await actRes.value.json().catch(() => []) : [];
          const prefRows = prefRes.status === 'fulfilled' && prefRes.value.ok
              ? await prefRes.value.json().catch(() => []) : [];
          const progRows = progRes.status === 'fulfilled' && progRes.value.ok
              ? await progRes.value.json().catch(() => []) : [];
          const modules = (Array.isArray(progRows) ? progRows : []).map(moduleProgressRow);

          return jsonResponse({
            success: true,
            user_id: userId,
            read_only: true,
            activity: Array.isArray(activity) ? activity : [],
            prefs: Array.isArray(prefRows) && prefRows.length > 0
                ? prefRows[0] : {},
            modules: Array.isArray(modules) ? modules : [],
          });
        } catch (e) {
          return errorResponse(`Snapshot Fehler: ${e.message}`);
        }
      }

      // ── POST /api/activity/log  (v95 Echtzeit Activity Tracking) ──
      // Body: { user_id?, username?, kind, world, label, metadata?, xp, ts }
      // Schreibt in user_activity_log. Punkte zaehlt add_points.
      // Idempotenz: keine -- die App soll selbst dedupen (z.B. tool_open
      // pro Session max 1x).
      if (method === 'POST' && path === '/api/activity/log') {
        try {
          const data = await request.json().catch(() => null);
          if (!data) return errorResponse('Invalid JSON', 400);
          const serviceKey =
              env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY || '';
          if (!serviceKey) return errorResponse('Service-Key fehlt', 500);
          const auth = {
            'Content-Type': 'application/json',
            'apikey': serviceKey,
            'Authorization': `Bearer ${serviceKey}`,
          };
          const userId = data.user_id || null;
          const username = data.username || null;
          const xp = Math.max(0, Math.min(500, Number(data.xp) || 0));

          // 1) Activity-Row einfuegen (best-effort).
          const insertRes = await fetch(
              `${SUPABASE_URL}/rest/v1/user_activity_log`, {
            method: 'POST',
            headers: { ...auth, 'Prefer': 'return=minimal' },
            body: JSON.stringify({
              user_id: userId,
              username,
              kind: String(data.kind || 'custom').substring(0, 40),
              world: String(data.world || 'meta').substring(0, 20),
              label: String(data.label || '').substring(0, 120),
              metadata: data.metadata || {},
              xp,
              created_at: data.ts || new Date().toISOString(),
            }),
          });
          const inserted = insertRes.ok;

          // v124: pseudonymer Device-Fingerprint fuer Multi-Account-Erkennung.
          // Best-effort -- blockiert nie das Activity-Log.
          if (userId) {
            // Awaited NICHT -- fire-and-forget damit die App-Antwort nicht
            // auf das Upsert wartet. Crypto+REST kann 20-30ms kosten.
            ctx.waitUntil?.(recordProfileSession(userId, request, env, auth));
          }
          return jsonResponse({
            success: inserted,
            xp_added: false, // points are counted by add_points
          });
        } catch (e) {
          return errorResponse(`Activity-Log-Fehler: ${e.message}`);
        }
      }

      // ── POST /api/devices/register  (v5.44.3 FCM-Token Persistenz) ──
      // Body: { fcm_token, platform: 'android'|'ios'|'web', profile_id?,
      //         legacy_user_id?, app_version?, device_model? }
      // Mindestens eines von profile_id ODER legacy_user_id muss gesetzt sein.
      // Upsert auf fcm_token - 1 Token = 1 Device (egal welcher User).
      if (method === 'POST' && path === '/api/devices/register') {
        try {
          const body = await request.json().catch(() => ({}));
          const fcmToken = String(body.fcm_token || '').trim();
          const platform = String(body.platform || '').toLowerCase();
          const profileId = body.profile_id || null;
          const legacyUserId = body.legacy_user_id || null;
          if (!fcmToken) return errorResponse('fcm_token fehlt', 400);
          if (!['android', 'ios', 'web'].includes(platform)) {
            return errorResponse('platform muss android|ios|web sein', 400);
          }
          if (!profileId && !legacyUserId) {
            return errorResponse(
              'profile_id ODER legacy_user_id muss gesetzt sein', 400
            );
          }

          const upsertRes = await fetch(
            `${SUPABASE_URL}/rest/v1/user_devices?on_conflict=fcm_token`,
            {
              method: 'POST',
              headers: {
                'Content-Type': 'application/json',
                'apikey': env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY,
                'Authorization': `Bearer ${env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY}`,
                'Prefer': 'resolution=merge-duplicates,return=representation',
              },
              body: JSON.stringify({
                fcm_token: fcmToken,
                // Nur gesendete Kennungen schreiben, die andere bleibt erhalten.
                ...(profileId && { profile_id: profileId }),
                ...(legacyUserId && { legacy_user_id: legacyUserId }),
                platform,
                app_version: body.app_version || null,
                device_model: body.device_model || null,
                last_seen_at: new Date().toISOString(),
              }),
            }
          );
          if (!upsertRes.ok) {
            const t = await upsertRes.text().catch(() => '');
            return errorResponse(
              `Device-Register fehlgeschlagen: ${upsertRes.status} ${t.slice(0, 200)}`
            );
          }
          const data = await upsertRes.json().catch(() => []);
          return jsonResponse({
            success: true,
            device: Array.isArray(data) ? data[0] : data,
          });
        } catch (e) {
          return errorResponse(`Device-Register-Fehler: ${e.message}`);
        }
      }

      // ── Fallback GET ─────────────────────────────────────────
      if (method === 'GET') {
        if (path.includes('/users')) {
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/profiles?select=id,username,display_name,role,is_banned,created_at&order=created_at.desc&limit=100`,
            { headers: svcHeaders }
          );
          const data = await res.json().catch(() => []);
          const users = (Array.isArray(data) ? data : []).map(u => ({
            profile_id: u.id, user_id: u.id,
            username: u.username || '', role: u.role || 'user',
            is_banned: u.is_banned || false, created_at: u.created_at || '',
          }));
          return jsonResponse({ success: true, users });
        }
        return jsonResponse({ success: true, data: [], message: 'Admin-Endpunkt' });
      }
    return NO_MATCH;
}
