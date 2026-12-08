import { logAudit } from '../../lib/admin-helpers.js';
import { aiJson } from '../../lib/ai.js';
import { NO_MATCH } from '../../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleAdminUsers(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif) {

      // ── GET /api/admin/users  (ALLE Welten · für Admin-Dashboard) ──
      // SERVICE_ROLE_KEY umgeht RLS — Client kann sonst keine fremden
      // Profile sehen. Inkl. last_seen_at + world, gefiltert
      // System-Profile (id 00000000-...) raus.
      // world_preference-Spalte wurde aus dem Schema entfernt — robustly
      // versuche zuerst mit, dann ohne (Fallback bei 42703 column not exist).
      if (method === 'GET' && path === '/api/admin/users') {
        try {
          // v95: Kein Anon-Fallback mehr -- ohne SERVICE_ROLE_KEY wuerde der
          // Endpoint via RLS nur die eigene Profile-Zeile zurueckgeben oder
          // (schlimmer) gar nichts. Lieber explizit 503 statt geheime
          // User-Liste mit anonymem Token zu exponieren.
          const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY;
          if (!serviceKey) {
            return errorResponse(
              'SUPABASE_SERVICE_ROLE_KEY fehlt -- Admin-User-Endpoint deaktiviert. ' +
              'Service-Role-Secret muss via wrangler secret put gesetzt werden.',
              503,
            );
          }
          // v5.44.7: legacy_user_id (v91) + xp dazu, damit InvisibleAuth-User
          // korrekt erscheinen + Admin XP-Statistik sieht.
          // v123: shadow_banned + muted_until fuer neue Moderation-Features.
          const baseCols = ['id','username','display_name','role','is_banned','avatar_url','avatar_emoji','created_at'];
          // world_preference existiert nicht (entfernt) -> nicht mehr anfragen.
          // xp existiert ab v128. Restliche optionalCols bleiben fuer den
          // 42703-Fallback-Loop defensiv erhalten.
          // v123: shadow_banned + muted_until fuer Moderation-Features.
          const optionalCols = ['world','last_seen_at','legacy_user_id','xp','full_name','shadow_banned','muted_until'];
          // Versuche zuerst mit allen Spalten, droppe optional bei 42703.
          let cols = [...baseCols, ...optionalCols];
          let res;
          // Supabase REST answers with at most 1000 rows, so read page by page.
          // Devices without a profile of their own are left out here already,
          // otherwise they push real people off the list.
          const PAGE = 1000;
          const pageUrl = (offset) =>
            `${SUPABASE_URL}/rest/v1/profiles?select=${cols.join(',')}` +
            '&or=(username.not.is.null,display_name.not.is.null,legacy_user_id.not.is.null)' +
            `&order=created_at.desc,id&limit=${PAGE}&offset=${offset}`;
          for (let attempt = 0; attempt < optionalCols.length + 2; attempt++) {
            res = await fetch(
              pageUrl(0),
              { headers: {
                  'Content-Type': 'application/json',
                  'apikey': serviceKey,
                  'Authorization': `Bearer ${serviceKey}`,
                  'Prefer': 'count=exact',
                } }
            );
            if (res.ok) break;
            const txt = await res.text().catch(() => '');
            // 42703 = undefined_column → droppe die im Fehler genannte Optional-Spalte
            if (txt.includes('42703')) {
              const dropped = optionalCols.find(c => txt.includes(c) && cols.includes(c));
              if (dropped) {
                cols = cols.filter(c => c !== dropped);
                continue;
              }
            }
            return errorResponse(`Supabase ${res.status}: ${txt.substring(0, 200)}`);
          }
          if (!res || !res.ok) return errorResponse('Supabase: alle Fallbacks gescheitert');
          const totalHeader = res.headers.get('Content-Range') || '';
          const all = await res.json().catch(() => []);
          const list = Array.isArray(all) ? all : [];
          for (let got = list.length; got === PAGE && list.length < 20000;) {
            const next = await fetch(pageUrl(list.length), {
              headers: { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` },
            });
            if (!next.ok) return errorResponse(`Supabase ${next.status}: Nutzerliste unvollstaendig`);
            const rows = await next.json();
            got = rows.length;
            list.push(...rows);
          }

          // v115 (Feature B): Verwarnungs-Counts pro User aggregieren --
          // eine einzige Query statt N. Wird ins User-Tile als Badge gezeigt.
          const warnCounts = {};
          try {
            const wRes = await fetch(
              `${SUPABASE_URL}/rest/v1/admin_warnings?select=user_id&limit=5000`,
              { headers: { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` } },
            );
            if (wRes.ok) {
              const wRows = await wRes.json().catch(() => []);
              for (const w of (Array.isArray(wRows) ? wRows : [])) {
                if (w.user_id) warnCounts[w.user_id] = (warnCounts[w.user_id] || 0) + 1;
              }
            }
          } catch (_) { /* best-effort, Counts sind optional */ }

          // v5.44.7 KEINE Filterung mehr nach role='system' weil das echte
          // User mit administrativen Rollen ausschloss. NUR System-Profile
          // (id 00000000-...) bleiben gefiltert.
          // Profile gelten als App-Profile. 'web' sind nur die Eintraege aus
          // web_access_requests weiter unten.
          const filtered = list
            .filter(u => !(u.id || '').startsWith('00000000-'))
            // Angemeldete Geraete ohne eigenes Profil sind keine Nutzer.
            .filter(u => u.username || u.display_name || u.legacy_user_id)
            .map(u => ({
              profile_id: u.id,
              user_id: u.id,
              legacy_user_id: u.legacy_user_id || null,
              username: u.username || u.display_name || u.full_name || '(ohne Namen)',
              display_name: u.display_name || u.full_name || '',
              role: u.role || 'user',
              is_banned: u.is_banned || false,
              avatar_url: u.avatar_url,
              avatar_emoji: u.avatar_emoji || null,
              created_at: u.created_at || '',
              world: u.world || null,
              last_seen_at: u.last_seen_at || null,
              xp: u.xp || 0,
              full_name: u.full_name || null,
              warning_count: warnCounts[u.id] || 0,
              source: 'app',
              shadow_banned: u.shadow_banned || false,
              muted_until: u.muted_until || null,
              // v123: Bot-suspect heuristic: account < 24h AND warning_count > 0
              is_bot_suspect: (() => {
                if (!u.created_at) return false;
                const ageSec = (Date.now() - new Date(u.created_at).getTime()) / 1000;
                return ageSec < 86400 && (warnCounts[u.id] || 0) > 0;
              })(),
            }));

          // v117: Genehmigte Web-Zugangs-Antraege (web_access_requests) als
          // Web-User mit anzeigen. Diese registrieren sich ueber die Web-App
          // und haben (noch) keine profiles-Zeile -> tauchten bisher gar
          // nicht im Dashboard auf. is_web_only=true markiert sie, damit die
          // UI weiss dass User-Aktionen (Ban/Delete) hier nicht greifen.
          let webUsers = [];
          try {
            const profileUsernames = new Set(
              list.map(u => (u.username || '').toLowerCase()).filter(Boolean));
            const webRes = await fetch(
              `${SUPABASE_URL}/rest/v1/web_access_requests?status=eq.approved` +
                `&select=id,display_name,requested_at,last_login_at&order=requested_at.desc&limit=1000`,
              { headers: { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` } });
            if (webRes.ok) {
              const webRows = await webRes.json().catch(() => []);
              webUsers = (Array.isArray(webRows) ? webRows : [])
                // Wer schon ein echtes Profil mit gleichem Namen hat, nicht doppeln.
                .filter(w => !profileUsernames.has((w.display_name || '').toLowerCase()))
                .map(w => ({
                  profile_id: w.id,
                  user_id: w.id,
                  legacy_user_id: null,
                  username: w.display_name || '(Web-User)',
                  display_name: w.display_name || '',
                  role: 'user',
                  is_banned: false,
                  avatar_url: null,
                  avatar_emoji: null,
                  created_at: w.requested_at || '',
                  world: null,
                  last_seen_at: w.last_login_at || null,
                  xp: 0,
                  full_name: null,
                  warning_count: 0,
                  source: 'web',
                  is_web_only: true,
                }));
            }
          } catch (_) { /* best-effort */ }

          const merged = [...filtered, ...webUsers];
          return jsonResponse({
            success: true,
            users: merged,
            total: merged.length,
            total_in_db: totalHeader,
            debug: {
              loaded: list.length,
              profiles: filtered.length,
              web_only: webUsers.length,
              app: filtered.filter(u => u.source === 'app').length,
              web: filtered.filter(u => u.source === 'web').length,
            },
          });
        } catch (e) { return errorResponse(`Users-Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/users/:world ─────────────────────────
      // v115: Regex anchored auf genau EIN Segment nach /users/ damit
      // Sub-Routen wie /users/:id/warnings|notes|status NICHT faelschlich
      // hier landen (die werden weiter unten spezifisch behandelt).
      if (method === 'GET' && /^\/api\/admin\/users\/[^/]+\/?$/.test(path) && !path.includes('/status')) {
        try {
          const world = path.split('/')[4];
          const anonKey = env.SUPABASE_ANON_KEY || '';
          const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || anonKey;
          // world_preference-Spalte existiert nicht -> nur nach world filtern.
          // (Frueher zweiter Request gegen world_preference schlug bei jedem
          //  Dashboard-Load mit 42703 fehl und kostete einen Worker-Subrequest.)
          const res1 = await fetch(
            `${SUPABASE_URL}/rest/v1/profiles?select=id,username,display_name,full_name,role,is_banned,avatar_url,avatar_emoji,created_at,legacy_user_id,last_seen_at&world=eq.${world}&order=created_at.desc&limit=5000`,  // avatar_emoji now exists after migration v14
            { headers: { 'Content-Type': 'application/json', 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` } }
          );
          const data1 = await res1.json().catch(() => []);
          // Deduplicate by id
          const allProfiles = [...(Array.isArray(data1) ? data1 : [])];
          const seen = new Set();
          const unique = allProfiles.filter(u => { if (seen.has(u.id)) return false; seen.add(u.id); return true; });
          const users = unique.map(u => ({
            profile_id: u.id, user_id: u.id,
            legacy_user_id: u.legacy_user_id || null,
            username: u.username || '(ohne Username)',
            display_name: u.display_name || u.full_name || '',
            full_name: u.full_name || null,
            role: u.role || 'user', is_banned: u.is_banned || false,
            avatar_url: u.avatar_url, avatar_emoji: u.avatar_emoji || null,
            created_at: u.created_at || '',
            last_seen_at: u.last_seen_at || null,
          }));
          return jsonResponse({ success: true, users, total: users.length });
        } catch (e) { return errorResponse(`Users-Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/audit/:world ─────────────────────────
      // Merge-Quelle 1: admin_audit_log (echtes Audit-Log, ab v76).
      // Merge-Quelle 2: chat_messages (edited/deleted) als historisches
      // Aktivitäts-Feed. Beide werden zusammengeführt + nach Zeit sortiert.
      // v100: world='all' -> kein Welt-Filter, alle Eintraege zurueck.
      if (method === 'GET' && path.match(/\/api\/admin\/audit\/\w+/)) {
        try {
          const world = path.split('/')[4];
          const limit = parseInt(url.searchParams.get('limit') || '100', 10);
          const isAllWorlds = world === 'all';
          const auditFilter = isAllWorlds
            ? ''
            : `or=(world.eq.${world},world.is.null)&`;

          const [auditRes, editedRes, deletedRes] = await Promise.all([
            fetch(
              `${SUPABASE_URL}/rest/v1/admin_audit_log?${auditFilter}order=created_at.desc&limit=${limit}`,
              { headers: svcHeaders }
            ).catch(() => null),
            fetch(
              `${SUPABASE_URL}/rest/v1/chat_messages?select=id,username,message,edited_at,room_id&edited_at=not.is.null&room_id=like.${world}%25&order=edited_at.desc&limit=${limit}`,
              { headers: svcHeaders }
            ),
            fetch(
              `${SUPABASE_URL}/rest/v1/chat_messages?select=id,username,message,deleted_at,room_id&is_deleted=eq.true&room_id=like.${world}%25&order=deleted_at.desc&limit=${limit}`,
              { headers: svcHeaders }
            ),
          ]);

          const auditData = auditRes && auditRes.ok ? await auditRes.json().catch(() => []) : [];
          const editedData = await editedRes.json().catch(() => []);
          const deletedData = await deletedRes.json().catch(() => []);

          const audit = (Array.isArray(auditData) ? auditData : []).map((r) => ({
            log_id: `audit_${r.id}`,
            admin_username: r.admin_username || 'unknown',
            action: r.action || '',
            target_username: r.target_username || r.target_identity || '',
            details: typeof r.details === 'object'
              ? Object.entries(r.details || {}).map(([k, v]) => `${k}=${v}`).join(' · ')
              : String(r.details || ''),
            room_id: r.room_name || '',
            timestamp: r.created_at || new Date().toISOString(),
          }));
          const edited = (Array.isArray(editedData) ? editedData : []).map((m, i) => ({
            log_id: `edit_${m.id || i}`, admin_username: m.username || 'unknown',
            action: 'edit_message', target_username: m.username || '',
            details: `Nachricht bearbeitet: "${(m.message || '').substring(0, 60)}"`,
            room_id: m.room_id || '',
            timestamp: m.edited_at || new Date().toISOString(),
          }));
          const deleted = (Array.isArray(deletedData) ? deletedData : []).map((m, i) => ({
            log_id: `del_${m.id || i}`, admin_username: m.username || 'unknown',
            action: 'delete_message', target_username: m.username || '',
            details: `Nachricht gelöscht: "${(m.message || '').substring(0, 60)}"`,
            room_id: m.room_id || '',
            timestamp: m.deleted_at || new Date().toISOString(),
          }));
          const logs = [...audit, ...edited, ...deleted].sort((a, b) =>
            new Date(b.timestamp) - new Date(a.timestamp)
          ).slice(0, limit);
          return jsonResponse({ success: true, logs });
        } catch (e) { return errorResponse(`Audit-Fehler: ${e.message}`); }
      }

      // ── DELETE /api/admin/audit/:world ──────────────────────
      // Loescht Audit-/Log-Eintraege. NUR root_admin.
      //   ?id=audit_<uuid>  -> einzelnen Eintrag loeschen
      //   ?all=true         -> alle Eintraege loeschen (world!='all' -> nur
      //                        dieser World + welt-lose Eintraege)
      // edit_/del_-Eintraege stammen aus chat_messages und sind hier nicht
      // loeschbar (nur das echte admin_audit_log).
      if (method === 'DELETE' && path.match(/\/api\/admin\/audit\/\w+/)) {
        try {
          if (caller.role !== 'root_admin') {
            return errorResponse('Nur Root-Admin darf Audit-Logs loeschen', 403, 'insufficient_privilege');
          }
          const world = path.split('/')[4];
          const rawId = url.searchParams.get('id');
          const clearAll = url.searchParams.get('all') === 'true';

          if (rawId) {
            // Prefix 'audit_' entfernen -> echte admin_audit_log.id.
            const realId = rawId.startsWith('audit_') ? rawId.slice(6) : rawId;
            const r = await fetch(
              `${SUPABASE_URL}/rest/v1/admin_audit_log?id=eq.${encodeURIComponent(realId)}`,
              { method: 'DELETE', headers: { ...svcHeaders, 'Prefer': 'return=minimal' } });
            if (!r.ok) {
              const t = await r.text().catch(() => '');
              return errorResponse(`Audit-Delete-Fehler: ${r.status} ${t.slice(0, 200)}`);
            }
            logAudit(svcHeaders, { admin_username: caller.username, action: 'audit_delete_one', target_id: realId, details: {} });
            return jsonResponse({ success: true, action: 'deleted', id: realId });
          }

          if (clearAll) {
            const isAllWorlds = world === 'all';
            const filter = isAllWorlds
              ? 'id=not.is.null'
              : `or=(world.eq.${encodeURIComponent(world)},world.is.null)`;
            const r = await fetch(
              `${SUPABASE_URL}/rest/v1/admin_audit_log?${filter}`,
              { method: 'DELETE', headers: { ...svcHeaders, 'Prefer': 'return=minimal' } });
            if (!r.ok) {
              const t = await r.text().catch(() => '');
              return errorResponse(`Audit-Clear-Fehler: ${r.status} ${t.slice(0, 200)}`);
            }
            return jsonResponse({ success: true, action: 'cleared', world });
          }

          return errorResponse('id oder all=true erforderlich', 400);
        } catch (e) { return errorResponse(`Audit-Delete-Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/voice-calls/:world ───────────────────
      if (method === 'GET' && path.includes('/voice-calls')) {
        return jsonResponse({ success: true, world: path.split('/')[4] || '', calls: [] });
      }

      // ── GET /api/admin/analytics/:world ────────────────────
      if (method === 'GET' && path.includes('/analytics')) {
        try {
          const [msgRes, userRes] = await Promise.all([
            fetch(`${SUPABASE_URL}/rest/v1/chat_messages?select=id&limit=1`, { headers: { ...svcHeaders, 'Prefer': 'count=exact' } }),
            fetch(`${SUPABASE_URL}/rest/v1/profiles?select=id&limit=1`, { headers: { ...svcHeaders, 'Prefer': 'count=exact' } }),
          ]);
          const totalMessages = parseInt(msgRes.headers.get('content-range')?.split('/')[1] || '0');
          const totalUsers = parseInt(userRes.headers.get('content-range')?.split('/')[1] || '0');
          return jsonResponse({ success: true, views: totalMessages, interactions: totalMessages, newUsers: totalUsers, totalUsers, totalMessages });
        } catch (e) { return jsonResponse({ success: true, views: 0, interactions: 0, newUsers: 0 }); }
      }

      // ── GET /api/admin/reports ──────────────────────────────
      // Liste user_reports (filterbar via ?status=open|reviewing|resolved|dismissed
      // und ?type=bug|content|feedback|voice).
      if (method === 'GET' && path === '/api/admin/reports') {
        try {
          const status = url.searchParams.get('status');
          const type = url.searchParams.get('type');
          const limit = Math.max(1, Math.min(200, parseInt(url.searchParams.get('limit') || '50')));
          let q = `${SUPABASE_URL}/rest/v1/user_reports?select=*&order=created_at.desc&limit=${limit}`;
          if (status && status !== 'all') q += `&status=eq.${encodeURIComponent(status)}`;
          if (type && type !== 'all') q += `&type=eq.${encodeURIComponent(type)}`;
          const r = await fetch(q, { headers: svcHeaders });
          if (!r.ok) {
            const txt = await r.text().catch(() => '');
            return errorResponse(`Supabase ${r.status}: ${txt.substring(0, 200)}`);
          }
          const rows = await r.json().catch(() => []);

          // Counts pro Status für Filter-Badges
          const countsRes = await fetch(
            `${SUPABASE_URL}/rest/v1/user_reports?select=status,type&limit=2000`,
            { headers: svcHeaders }
          );
          const allRows = countsRes.ok ? (await countsRes.json().catch(() => [])) : [];
          const counts = { open: 0, reviewing: 0, resolved: 0, dismissed: 0 };
          const byType = { bug: 0, content: 0, feedback: 0, voice: 0 };
          for (const x of allRows) {
            if (counts[x.status] != null) counts[x.status]++;
            if (byType[x.type] != null) byType[x.type]++;
          }
          return jsonResponse({ success: true, reports: rows, counts, by_type: byType });
        } catch (e) { return errorResponse(`Reports-Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/reports/triage  (B2: KI-Moderation, 2026-06-07) ──
      // Body: { title, body?, type? }  -> klassifiziert eine Meldung.
      // Returns: { severity, action, summary }.
      if (method === 'POST' && path === '/api/admin/reports/triage') {
        try {
          if (!['admin', 'root_admin', 'moderator'].includes(caller.role)) {
            return errorResponse('Keine Berechtigung', 403);
          }
          const body = await request.json().catch(() => ({}));
          const title = String(body.title || '').slice(0, 300);
          const text = String(body.body || '').slice(0, 3000);
          const type = String(body.type || 'content');
          if (!title && !text) return errorResponse('title oder body noetig', 400);

          const system = [
            'Du bist Moderations-Assistent einer Community-App. Klassifiziere eine Nutzer-Meldung.',
            'Antworte als JSON-Objekt:',
            '{',
            '  "severity": einer aus "niedrig"|"mittel"|"hoch"|"kritisch",',
            '  "action": kurzer konkreter Handlungsvorschlag fuer den Moderator (1 Satz, Deutsch),',
            '  "summary": 1-Satz-Zusammenfassung der Meldung (Deutsch)',
            '}.',
            'kritisch = Gewaltandrohung/illegale Inhalte/akute Gefahr. hoch = Hassrede/Belaestigung.',
            'mittel = Spam/Regelverstoss. niedrig = Feedback/Bagatelle.',
          ].join('\n');
          const user = `Meldungstyp: ${type}\nTitel: ${title}\nInhalt: ${text || '(kein Text)'}`;
          const c = await aiJson(env, system, user, 300);
          const sev = ['niedrig', 'mittel', 'hoch', 'kritisch'].includes((c.severity || '').toLowerCase())
            ? c.severity.toLowerCase() : 'mittel';
          return jsonResponse({
            success: true,
            severity: sev,
            action: String(c.action || '').slice(0, 300),
            summary: String(c.summary || '').slice(0, 300),
          });
        } catch (e) { return errorResponse(`Triage-Fehler: ${e.message}`); }
      }

      // ── PATCH /api/admin/reports/:id  (Status setzen + reviewer) ──
      if (method === 'PATCH' && path.startsWith('/api/admin/reports/')) {
        try {
          const reportId = path.split('/')[4];
          if (!reportId) return errorResponse('reportId fehlt', 400);
          const body = await request.json().catch(() => ({}));
          const newStatus = String(body.status || '').trim();
          const note = body.resolution_note ? String(body.resolution_note).slice(0, 500) : null;
          const reviewer = caller.username; // AUDIT-FIX B1: aus verifiziertem Header
          if (!['open','reviewing','resolved','dismissed'].includes(newStatus)) {
            return errorResponse('status invalid', 400);
          }
          const patch = {
            status: newStatus,
            reviewed_by: reviewer,
            reviewed_at: new Date().toISOString(),
          };
          if (note) patch.resolution_note = note;
          const r = await fetch(
            `${SUPABASE_URL}/rest/v1/user_reports?id=eq.${encodeURIComponent(reportId)}`,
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
          // Audit-Log
          fetch(`${SUPABASE_URL}/rest/v1/admin_audit_log`, {
            method: 'POST',
            headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
            body: JSON.stringify({
              admin_username: reviewer,
              action: `report_${newStatus}`,
              target_identity: reportId,
              details: { resolution_note: note },
            }),
          }).catch(() => {});
          return jsonResponse({ success: true });
        } catch (e) { return errorResponse(`Reports-PATCH-Fehler: ${e.message}`); }
      }

      // ── DELETE /api/admin/reports[/:id]  (Meldungen loeschen) ──
      // Admin + Root-Admin.  /api/admin/reports/:id -> einzeln
      //                      /api/admin/reports?all=true -> alle (opt. ?status=)
      if (method === 'DELETE' && path.startsWith('/api/admin/reports')) {
        try {
          if (!['admin', 'root_admin'].includes(caller.role)) {
            return errorResponse('Admin-Rolle erforderlich um Meldungen zu loeschen', 403, 'insufficient_privilege');
          }
          const parts = path.split('/');
          const reportId = parts[4]; // undefined bei /api/admin/reports
          if (reportId) {
            const r = await fetch(
              `${SUPABASE_URL}/rest/v1/user_reports?id=eq.${encodeURIComponent(reportId)}`,
              { method: 'DELETE', headers: { ...svcHeaders, 'Prefer': 'return=minimal' } });
            if (!r.ok) {
              const t = await r.text().catch(() => '');
              return errorResponse(`Report-Delete-Fehler: ${r.status} ${t.slice(0, 200)}`);
            }
            logAudit(svcHeaders, { admin_username: caller.username, action: 'report_delete_one', target_id: reportId, details: {} });
            return jsonResponse({ success: true, action: 'deleted', id: reportId });
          }
          if (url.searchParams.get('all') === 'true') {
            const status = url.searchParams.get('status');
            const filter = (status && status !== 'all')
              ? `status=eq.${encodeURIComponent(status)}`
              : 'id=not.is.null';
            const r = await fetch(
              `${SUPABASE_URL}/rest/v1/user_reports?${filter}`,
              { method: 'DELETE', headers: { ...svcHeaders, 'Prefer': 'return=minimal' } });
            if (!r.ok) {
              const t = await r.text().catch(() => '');
              return errorResponse(`Reports-Clear-Fehler: ${r.status} ${t.slice(0, 200)}`);
            }
            logAudit(svcHeaders, { admin_username: caller.username, action: 'report_clear', target_id: status || 'all', details: {} });
            return jsonResponse({ success: true, action: 'cleared' });
          }
          return errorResponse('reportId oder all=true erforderlich', 400);
        } catch (e) { return errorResponse(`Report-Delete-Fehler: ${e.message}`); }
      }
    return NO_MATCH;
}
