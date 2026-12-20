import { berlinDate } from '../../lib/actor.js';
import { logAudit } from '../../lib/admin-helpers.js';
import { appConfigProblem } from '../../lib/app-config.js';
import { quizProblem, normTestQuestions } from '../../lib/workshop.js';
import { NO_MATCH } from '../../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
const MODULE_WORLDS = ['vorhang', 'ursprung', 'materie', 'energie'];
// These two fields exist only in the older module tables.
const ONLY_OLD = ['exercise_duration_minutes', 'audio_frequency_hz'];

export async function handleAdminConfig(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif) {

      // ── PATCH /api/admin/module/:type/:code  (Modul-Felder editieren) ──
      // type ∈ {vorhang, ursprung}; nur sichere Felder erlaubt.
      if (method === 'PATCH' && path.startsWith('/api/admin/module/')) {
        try {
          const parts = path.split('/');
          const moduleType = parts[4]; // vorhang|ursprung
          const moduleCode = parts[5];
          if (!MODULE_WORLDS.includes(moduleType) || !moduleCode) {
            return errorResponse('Invalid module path', 400);
          }
          const tableName = `${moduleType}_modules`;
          const body = await request.json().catch(() => ({}));
          // Whitelist editierbare Felder
          const allowed = ['title', 'subtitle', 'theory_content', 'case_study',
            'exercise_description', 'exercise_duration_minutes', 'xp_reward',
            'youtube_search_query', 'audio_frequency_hz', 'test_questions'];
          const patch = {};
          for (const k of allowed) {
            if (k in body && !(ONLY_OLD.includes(k) && ['materie', 'energie'].includes(moduleType))) patch[k] = body[k];
          }
          if (Object.keys(patch).length === 0) {
            return errorResponse('Es wurde nichts geändert.', 400);
          }
          if ('test_questions' in patch) {
            const problem = quizProblem(patch.test_questions);
            if (problem) return errorResponse(problem, 400, 'quiz_invalid');
            patch.test_questions = normTestQuestions(patch.test_questions);
          }
          const reviewer = caller.username; // AUDIT-FIX B1: aus verifiziertem Header
          const r = await fetch(
            `${SUPABASE_URL}/rest/v1/${tableName}?module_code=eq.${encodeURIComponent(moduleCode)}`,
            {
              method: 'PATCH',
              headers: { ...svcHeaders, 'Prefer': 'return=representation' },
              body: JSON.stringify(patch),
            }
          );
          if (!r.ok) {
            const txt = await r.text().catch(() => '');
            return errorResponse(`Supabase ${r.status}: ${txt.substring(0, 200)}`);
          }
          const updated = await r.json().catch(() => []);
          if (Array.isArray(updated) && updated.length === 0) return errorResponse('Dieses Modul gibt es nicht mehr.', 404);
          fetch(`${SUPABASE_URL}/rest/v1/admin_audit_log`, {
            method: 'POST',
            headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
            body: JSON.stringify({
              admin_username: reviewer,
              action: 'module_edit',
              target_identity: `${moduleType}:${moduleCode}`,
              details: { fields: Object.keys(patch) },
            }),
          }).catch(() => {});
          return jsonResponse({ success: true, module: Array.isArray(updated) ? updated[0] : updated });
        } catch (e) { return errorResponse(`Module-PATCH-Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/module/:type/:code  (volles Modul-Detail) ──
      if (method === 'GET' && path.startsWith('/api/admin/module/')) {
        try {
          const parts = path.split('/');
          const moduleType = parts[4];
          const moduleCode = parts[5];
          if (!MODULE_WORLDS.includes(moduleType) || !moduleCode) {
            return errorResponse('Invalid module path', 400);
          }
          const r = await fetch(
            `${SUPABASE_URL}/rest/v1/${moduleType}_modules?module_code=eq.${encodeURIComponent(moduleCode)}&limit=1`,
            { headers: svcHeaders }
          );
          if (!r.ok) return errorResponse(`Supabase ${r.status}`);
          const rows = await r.json().catch(() => []);
          if (rows.length === 0) return errorResponse('Modul nicht gefunden', 404);
          return jsonResponse({ success: true, module: rows[0] });
        } catch (e) { return errorResponse(`Module-GET-Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/spirit-stats ─────────────────────────
      // Aggregiert spirit_readings nach Tool: Total, unique-User, last-7d.
      // Optional ?days=30 für anderes Zeitfenster.
      if (method === 'GET' && path === '/api/admin/spirit-stats') {
        try {
          const days = Math.max(1, Math.min(365, parseInt(url.searchParams.get('days') || '7')));
          const since = new Date(Date.now() - days * 86400000).toISOString();

          const fetchReadings = async (extra = '') => {
            const r = await fetch(
              `${SUPABASE_URL}/rest/v1/spirit_readings?select=user_id,tool,created_at${extra}&limit=20000`,
              { headers: svcHeaders }
            );
            if (!r.ok) return [];
            return (await r.json().catch(() => [])) || [];
          };

          const [allReadings, recentReadings] = await Promise.all([
            fetchReadings(),
            fetchReadings(`&created_at=gte.${since}`),
          ]);

          const aggregate = (rows) => {
            const byTool = {};
            for (const r of rows) {
              const t = r.tool || 'unknown';
              const e = byTool[t] || { tool: t, total: 0, users: new Set() };
              e.total++;
              if (r.user_id) e.users.add(r.user_id);
              byTool[t] = e;
            }
            return Object.values(byTool)
              .map(e => ({ tool: e.tool, total: e.total, unique_users: e.users.size }))
              .sort((a, b) => b.total - a.total);
          };

          // Pro Tag (für Sparkline der letzten N Tage)
          const perDay = {};
          for (const r of recentReadings) {
            if (!r.created_at) continue;
            const d = berlinDate(new Date(r.created_at));
            perDay[d] = (perDay[d] || 0) + 1;
          }
          const dailyOut = [];
          for (let i = days - 1; i >= 0; i--) {
            const d = berlinDate(new Date(Date.now() - i * 86400000));
            dailyOut.push({ date: d, count: perDay[d] || 0 });
          }

          const all = aggregate(allReadings);
          const recent = aggregate(recentReadings);
          const totalUsers = new Set(allReadings.map(r => r.user_id).filter(Boolean)).size;

          return jsonResponse({
            success: true,
            window_days: days,
            total_readings: allReadings.length,
            total_users: totalUsers,
            recent_readings: recentReadings.length,
            tools_all: all,
            tools_recent: recent,
            daily: dailyOut,
          });
        } catch (e) { return errorResponse(`Spirit-Stats-Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/app-config ─────────────────────────
      // Liest app_config (Update-Konfiguration). Nur root_admin.
      if (method === 'GET' && path === '/api/admin/app-config') {
        if (!caller.isRootAdmin) return errorResponse('Nur Root-Admin', 403);
        try {
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/app_config?select=*&order=platform.asc`,
            { headers: svcHeaders }
          );
          if (!res.ok) return errorResponse('Supabase-Fehler', res.status);
          const rows = await res.json().catch(() => []);
          return jsonResponse({ success: true, rows });
        } catch (e) { return errorResponse(`app-config-Fehler: ${e.message}`); }
      }

      // ── PATCH /api/admin/app-config ───────────────────────
      // Aktualisiert app_config-Zeile fuer eine Plattform. Nur root_admin.
      // Body: { platform, latest_version?, min_version?, apk_download_url?,
      //         changelog?, patch_changelog?, release_notes_url? }
      if (method === 'PATCH' && path === '/api/admin/app-config') {
        if (!caller.isRootAdmin) return errorResponse('Nur Root-Admin', 403);
        try {
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          const platform = (body.platform || 'android').toLowerCase();
          if (!['android', 'ios'].includes(platform)) {
            return errorResponse('platform muss android oder ios sein', 400);
          }
          const allowed = ['latest_version','min_version','apk_download_url','changelog','patch_changelog','release_notes_url'];
          const updates = {};
          for (const k of allowed) {
            if (k in body && body[k] !== undefined) updates[k] = body[k];
          }
          if (Object.keys(updates).length === 0) {
            return errorResponse('Es wurde nichts geändert.', 400);
          }
          const cur = await fetch(`${SUPABASE_URL}/rest/v1/app_config?platform=eq.${platform}&select=*&limit=1`, { headers: svcHeaders });
          const old = cur.ok ? (await cur.json().catch(() => []))[0] : null;
          if (!old) return errorResponse('Die jetzigen Werte ließen sich nicht lesen. Es wurde nichts geändert.', 502);
          const problem = appConfigProblem({ ...old, ...updates }, updates);
          if (problem) return errorResponse(problem, 400, 'config_invalid');
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/app_config?platform=eq.${platform}`,
            {
              method: 'PATCH',
              headers: { ...svcHeaders, 'Prefer': 'return=representation' },
              body: JSON.stringify(updates),
            }
          );
          if (!res.ok) {
            const err = await res.text().catch(() => 'Fehler');
            return errorResponse(`Update fehlgeschlagen: ${err}`, res.status);
          }
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'app_config_update',
            target_id: platform,
            details: updates,
            undo_payload: { action: 'app_config_restore', platform, values: Object.fromEntries(Object.keys(updates).map((k) => [k, old[k] ?? null])) },
          });
          return jsonResponse({ success: true, platform, updated: updates });
        } catch (e) { return errorResponse(`app-config-Update-Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/progress ─────────────────────────────
      // Aggregierte Modul-Fortschritte für Vorhang + Ursprung.
      // Pro Branch: total_modules, users_started, users_completed_all,
      // avg_completion_rate. Pro Modul: started/completed counts.
      // Komplett SERVICE_ROLE, umgeht RLS.
      if (method === 'GET' && path === '/api/admin/progress') {
        try {
          const fetchAll = async (table, cols = 'module_code,exercise_completed,test_passed,completed_at,user_id') => {
            const r = await fetch(
              `${SUPABASE_URL}/rest/v1/${table}?select=${cols}&limit=10000`,
              { headers: svcHeaders }
            );
            if (!r.ok) return [];
            return (await r.json().catch(() => [])) || [];
          };
          const fetchModules = async (table) => {
            const r = await fetch(
              `${SUPABASE_URL}/rest/v1/${table}?select=module_code,branch,title,subtitle,xp_reward&order=branch_order.asc&limit=200`,
              { headers: svcHeaders }
            );
            if (!r.ok) return [];
            return (await r.json().catch(() => [])) || [];
          };

          const [vorhangMods, ursprungMods, vorhangProg, ursprungProg] = await Promise.all([
            fetchModules('vorhang_modules'),
            fetchModules('ursprung_modules'),
            fetchAll('user_vorhang_progress'),
            fetchAll('user_ursprung_progress'),
          ]);

          const aggregate = (modules, progress) => {
            const byCode = {};
            for (const m of modules) {
              byCode[m.module_code] = {
                code: m.module_code,
                title: m.title || '',
                subtitle: m.subtitle || '',
                branch: m.branch || 'unknown',
                xp_reward: m.xp_reward || 0,
                started: 0,
                completed: 0,
                users_started: new Set(),
                users_completed: new Set(),
              };
            }
            for (const p of progress) {
              const e = byCode[p.module_code];
              if (!e) continue;
              if (p.user_id) e.users_started.add(p.user_id);
              e.started++;
              const done = (p.exercise_completed === true) || (p.test_passed === true) || !!p.completed_at;
              if (done) {
                e.completed++;
                if (p.user_id) e.users_completed.add(p.user_id);
              }
            }
            const modulesOut = Object.values(byCode).map(m => ({
              code: m.code, title: m.title, subtitle: m.subtitle, branch: m.branch,
              xp_reward: m.xp_reward,
              users_started: m.users_started.size,
              users_completed: m.users_completed.size,
              completion_rate: m.users_started.size > 0
                ? Math.round((m.users_completed.size / m.users_started.size) * 100)
                : 0,
            }));
            // Pro Branch aggregieren
            const byBranch = {};
            for (const m of modulesOut) {
              const b = byBranch[m.branch] || { branch: m.branch, modules: 0, users_started: new Set(), users_completed: new Set() };
              b.modules++;
              byBranch[m.branch] = b;
            }
            for (const p of progress) {
              if (!p.user_id) continue;
              const code = p.module_code;
              const mod = byCode[code];
              if (!mod) continue;
              const b = byBranch[mod.branch];
              if (!b) continue;
              b.users_started.add(p.user_id);
              const done = (p.exercise_completed === true) || (p.test_passed === true) || !!p.completed_at;
              if (done) b.users_completed.add(p.user_id);
            }
            const branchesOut = Object.values(byBranch).map(b => ({
              branch: b.branch,
              modules: b.modules,
              users_started: b.users_started.size,
              users_completed: b.users_completed.size,
            }));
            // Top + Stuck (Module mit mindestens 3 Startern, sortiert nach Rate)
            const withUsers = modulesOut.filter(m => m.users_started >= 3);
            const top = [...withUsers].sort((a, b) => b.completion_rate - a.completion_rate).slice(0, 8);
            const stuck = [...withUsers].sort((a, b) => a.completion_rate - b.completion_rate).slice(0, 8);
            return { total: modules.length, modules: modulesOut, branches: branchesOut, top, stuck };
          };

          return jsonResponse({
            success: true,
            vorhang: aggregate(vorhangMods, vorhangProg),
            ursprung: aggregate(ursprungMods, ursprungProg),
          });
        } catch (e) { return errorResponse(`Progress-Fehler: ${e.message}`); }
      }
    return NO_MATCH;
}
