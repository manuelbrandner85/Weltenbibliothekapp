import { checkOutranks, identityHash, logAudit, resolveProfileUuid } from '../../lib/admin-helpers.js';
import { NO_MATCH } from '../../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';
import { linkProfile } from '../../lib/profile-link.js';
import { profileForUid } from '../../lib/actor.js';

/**
 * The person an action is about. With ?uid=1 the id comes from a chat message
 * or a live room (the sign-in id) and leads to the profile bound to it.
 */
async function personId(env, url, rawId) {
  if (url.searchParams.get('uid') !== '1') return rawId;
  return (await profileForUid(env, rawId))?.id || rawId;
}

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleAdminUserRestrictions(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif) {

      // ════════════════════════════════════════════════════════════════
      // v117 Feature: Granulare, kategorisierte Sperren (user_restrictions)
      // ════════════════════════════════════════════════════════════════
      const RESTRICTION_SCOPES = [
        'chat', 'livestream', 'direct_messages', 'shadow_mute',
        'create_articles', 'create_pins', 'comment', 'earn_xp',
        'spirit_tools', 'research_tools', 'all',
      ];
      const SCOPE_LABELS = {
        chat: 'Chat', livestream: 'Livestream', direct_messages: 'Private Räume und Anrufe',
        shadow_mute: 'Shadow-Mute', create_articles: 'Beiträge schreiben',
        create_pins: 'Orte eintragen', comment: 'Kommentieren',
        earn_xp: 'Punkte sammeln',
        spirit_tools: 'Spirit-Tools', research_tools: 'Recherche-Tools',
        all: 'Vollsperrung',
      };

      // ── GET /api/admin/users/:userId/restrictions ───────────────────
      if (method === 'GET' && path.includes('/users/') && path.endsWith('/restrictions')) {
        try {
          const rawUserId = await personId(env, url, path.split('/')[4]);
          if (!rawUserId) return errorResponse('userId fehlt', 400);
          const userId = await resolveProfileUuid(rawUserId, svcHeaders) ?? rawUserId;
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/user_restrictions?user_id=eq.${encodeURIComponent(userId)}` +
              `&select=id,scope,reason,is_permanent,expires_at,created_by,created_at&order=created_at.desc`,
            { headers: svcHeaders },
          );
          const rows = res.ok ? await res.json().catch(() => []) : [];
          return jsonResponse({ success: true, restrictions: rows });
        } catch (e) { return errorResponse(`Restrictions-Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/users/:userId/restrict ──────────────────────
      // Body: { scopes: string[], reason?, duration_h? }  (duration_h null/0 = permanent)
      if (method === 'POST' && path.includes('/users/') && path.endsWith('/restrict')) {
        try {
          const rawUserId = await personId(env, url, path.split('/')[4]);
          if (!rawUserId) return errorResponse('userId fehlt', 400);
          const target = await checkOutranks(caller, rawUserId, svcHeaders);
          if (target.error) return errorResponse(target.error.message, target.error.status, 'insufficient_privilege');
          const userId = target.profileId;
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          let scopes = Array.isArray(body?.scopes) ? body.scopes : [];
          // 'all' impliziert Vollsperre -> nur diesen einen Scope speichern.
          if (scopes.includes('all')) scopes = ['all'];
          scopes = [...new Set(scopes.filter((s) => RESTRICTION_SCOPES.includes(s)))];
          if (scopes.length === 0) return errorResponse('Keine gueltigen scopes angegeben', 400);

          const reason = String(body?.reason || 'Admin-Sperre').slice(0, 500);
          const durationH = Number(body?.duration_h) || 0;
          const isPermanent = durationH <= 0;
          const expiresAt = isPermanent
            ? null
            : new Date(Date.now() + Math.min(8760, durationH) * 3600 * 1000).toISOString();

          // Username fuer Restriction-Match (InvisibleAuth-Chat-Posts) mitspeichern.
          let username = null;
          try {
            const pr = await fetch(
              `${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}&select=username&limit=1`,
              { headers: svcHeaders });
            const prRows = pr.ok ? await pr.json().catch(() => []) : [];
            username = prRows[0]?.username || null;
          } catch (_) {}

          const rowsToUpsert = scopes.map((scope) => ({
            user_id: userId, username, scope, reason,
            created_by: caller.username, is_permanent: isPermanent,
            expires_at: expiresAt, created_at: new Date().toISOString(),
          }));
          const upRes = await fetch(
            `${SUPABASE_URL}/rest/v1/user_restrictions?on_conflict=user_id,scope`,
            {
              method: 'POST',
              headers: { ...svcHeaders, 'Prefer': 'resolution=merge-duplicates,return=minimal' },
              body: JSON.stringify(rowsToUpsert),
            });
          if (!upRes.ok) {
            const t = await upRes.text().catch(() => '');
            return errorResponse(`Sperr-Fehler: ${upRes.status} ${t.slice(0, 200)}`);
          }

          // 'all' spiegelt sich zusaetzlich in profiles.is_banned + admin_bans
          // (Backwards-Compat mit bestehendem Ban-System / Admin-Gate).
          if (scopes.includes('all')) {
            await fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}`, {
              method: 'PATCH', headers: svcHeaders,
              body: JSON.stringify({ is_banned: true }),
            }).catch(() => {});
            await fetch(`${SUPABASE_URL}/rest/v1/admin_bans?on_conflict=user_id`, {
              method: 'POST',
              headers: { ...svcHeaders, 'Prefer': 'resolution=merge-duplicates,return=minimal' },
              body: JSON.stringify({
                user_id: userId, username, banned_by: caller.username, reason,
                is_permanent: isPermanent, expires_at: expiresAt,
                created_at: new Date().toISOString(),
              }),
            }).catch(() => {});
          }

          const labels = scopes.map((s) => SCOPE_LABELS[s] || s).join(', ');
          const durTxt = isPermanent ? 'dauerhaft' : `fuer ${durationH}h`;
          // Shadow-Mute NICHT dem User mitteilen (sonst kein Shadow mehr).
          if (!(scopes.length === 1 && scopes[0] === 'shadow_mute')) {
            await pushNotif(userId, 'system', '🚫 Bereich gesperrt',
              `Folgende Bereiche wurden ${durTxt} gesperrt: ${labels}. Grund: ${reason}`,
              { type: 'restricted', scopes, reason, expires_at: expiresAt });
          }
          logAudit(svcHeaders, {
            admin_username: caller.username, action: 'restrict', target_id: userId,
            target_username: username, details: { scopes, reason, duration_h: durationH, expires_at: expiresAt },
          });
          return jsonResponse({ success: true, action: 'restricted', user_id: userId, scopes, expires_at: expiresAt });
        } catch (e) { return errorResponse(`Sperr-Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/users/:userId/unrestrict ────────────────────
      // Body: { scopes: string[] }  -- leer/['all'] = alle Sperren aufheben
      if (method === 'POST' && path.includes('/users/') && path.endsWith('/unrestrict')) {
        try {
          const rawUserId = await personId(env, url, path.split('/')[4]);
          if (!rawUserId) return errorResponse('userId fehlt', 400);
          const userId = await resolveProfileUuid(rawUserId, svcHeaders) ?? rawUserId;
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          let scopes = Array.isArray(body?.scopes) ? body.scopes : [];
          scopes = [...new Set(scopes.filter((s) => RESTRICTION_SCOPES.includes(s)))];

          const liftAll = scopes.length === 0 || scopes.includes('all');
          if (liftAll) {
            await fetch(`${SUPABASE_URL}/rest/v1/user_restrictions?user_id=eq.${encodeURIComponent(userId)}`,
              { method: 'DELETE', headers: svcHeaders }).catch(() => {});
            // Vollsperre aufheben -> is_banned zuruecksetzen + admin_bans loeschen.
            await fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}`, {
              method: 'PATCH', headers: svcHeaders, body: JSON.stringify({ is_banned: false }),
            }).catch(() => {});
            await fetch(`${SUPABASE_URL}/rest/v1/admin_bans?user_id=eq.${encodeURIComponent(userId)}`,
              { method: 'DELETE', headers: svcHeaders }).catch(() => {});
          } else {
            const inList = scopes.map((s) => encodeURIComponent(s)).join(',');
            await fetch(
              `${SUPABASE_URL}/rest/v1/user_restrictions?user_id=eq.${encodeURIComponent(userId)}&scope=in.(${inList})`,
              { method: 'DELETE', headers: svcHeaders }).catch(() => {});
          }

          await pushNotif(userId, 'system', '✅ Sperre aufgehoben',
            liftAll ? 'Alle Bereichs-Sperren wurden aufgehoben.'
                    : `Sperre aufgehoben fuer: ${scopes.map((s) => SCOPE_LABELS[s] || s).join(', ')}`,
            { type: 'unrestricted', scopes });
          logAudit(svcHeaders, {
            admin_username: caller.username, action: 'unrestrict', target_id: userId,
            details: { scopes: liftAll ? ['all'] : scopes },
          });
          return jsonResponse({ success: true, action: 'unrestricted', user_id: userId });
        } catch (e) { return errorResponse(`Entsperr-Fehler: ${e.message}`); }
      }

      // ════════════════════════════════════════════════════════════════
      // v117 Feature: Antrags-Inbox (Reaktivierung / Einspruch / Selbstloesch)
      // ════════════════════════════════════════════════════════════════

      // ── GET /api/admin/account-requests?status=pending ──────────────
      if (method === 'GET' && path === '/api/admin/account-requests') {
        try {
          const status = url.searchParams.get('status') || 'pending';
          const statusFilter = status === 'all' ? '' : `&status=eq.${encodeURIComponent(status)}`;
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/account_requests?select=*${statusFilter}&order=created_at.desc&limit=200`,
            { headers: svcHeaders });
          const rows = res.ok ? await res.json().catch(() => []) : [];
          return jsonResponse({ success: true, requests: rows });
        } catch (e) { return errorResponse(`Antrags-Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/account-requests/:id/resolve ────────────────
      // Body: { action: 'approve' | 'reject' }
      if (method === 'POST' && /^\/api\/admin\/account-requests\/[^/]+\/resolve\/?$/.test(path)) {
        try {
          const reqId = path.split('/')[4];
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          const action = body?.action === 'approve' ? 'approve' : 'reject';

          const getRes = await fetch(
            `${SUPABASE_URL}/rest/v1/account_requests?id=eq.${encodeURIComponent(reqId)}&select=*&limit=1`,
            { headers: svcHeaders });
          const reqRows = getRes.ok ? await getRes.json().catch(() => []) : [];
          if (reqRows.length === 0) return errorResponse('Antrag nicht gefunden', 404);
          const req = reqRows[0];

          if (action === 'approve' && req.type === 'profile_link') {
            // Same checks as POST /api/admin/profiles/:id/link.
            if (!caller.isHighPrivilege) return errorResponse('Admin oder Root-Admin erforderlich', 403, 'high_privilege_required');
            const done = await linkProfile(svcHeaders, req.target_profile_id, req.user_id);
            logAudit(svcHeaders, {
              admin_username: caller.username, action: 'profile_link', target_id: req.target_profile_id,
              details: { auth_uid: req.user_id, result: done.result, request_id: reqId },
            });
            if (done.result !== 'linked') return errorResponse(done.text, done.status, done.result);
            await pushNotif(req.user_id, 'system', 'Dein Konto ist wieder da',
              'Das Team hat dein früheres Konto mit diesem Gerät verbunden. Schließe die App einmal und öffne sie neu.',
              { type: 'profile_link_approved' });
          }

          if (action === 'approve') {
            if (req.type === 'reactivation') {
              // Blacklist-Eintrag(e) auf 'approved' setzen -> Neuanmeldung erlaubt.
              const ih = await identityHash({
                username: req.username, fullName: req.full_name,
                birthDate: req.birth_date, birthPlace: req.birth_place });
              const unameLower = String(req.username || '').trim().toLowerCase();
              const ors = [`identity_hash.eq.${encodeURIComponent(ih)}`];
              if (unameLower) ors.push(`username_lower.eq.${encodeURIComponent(unameLower)}`);
              fetch(`${SUPABASE_URL}/rest/v1/deleted_identities?or=(${ors.join(',')})`, {
                method: 'PATCH', headers: svcHeaders,
                body: JSON.stringify({ reactivation_status: 'approved' }),
              }).catch(() => {});
            } else if (req.type === 'appeal' && req.user_id) {
              // Sperre aufheben (gezielter Scope oder alle).
              if (req.restriction_scope && req.restriction_scope !== 'all') {
                fetch(`${SUPABASE_URL}/rest/v1/user_restrictions?user_id=eq.${encodeURIComponent(req.user_id)}&scope=eq.${encodeURIComponent(req.restriction_scope)}`,
                  { method: 'DELETE', headers: svcHeaders }).catch(() => {});
              } else {
                fetch(`${SUPABASE_URL}/rest/v1/user_restrictions?user_id=eq.${encodeURIComponent(req.user_id)}`,
                  { method: 'DELETE', headers: svcHeaders }).catch(() => {});
                fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(req.user_id)}`,
                  { method: 'PATCH', headers: svcHeaders, body: JSON.stringify({ is_banned: false }) }).catch(() => {});
                fetch(`${SUPABASE_URL}/rest/v1/admin_bans?user_id=eq.${encodeURIComponent(req.user_id)}`,
                  { method: 'DELETE', headers: svcHeaders }).catch(() => {});
              }
              await pushNotif(req.user_id, 'system', '✅ Einspruch angenommen',
                'Dein Einspruch wurde angenommen, die Sperre wurde aufgehoben.',
                { type: 'appeal_approved' });
            } else if (req.type === 'self_deletion' && req.user_id) {
              // Eigenes Konto auf Wunsch loeschen (inkl. Blacklist-Eintrag).
              const uid = await resolveProfileUuid(req.user_id, svcHeaders) ?? req.user_id;
              const ih = await identityHash({
                username: req.username, fullName: req.full_name,
                birthDate: req.birth_date, birthPlace: req.birth_place });
              const norm = (s) => String(s || '').trim().toLowerCase() || null;
              fetch(`${SUPABASE_URL}/rest/v1/deleted_identities`, {
                method: 'POST', headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
                body: JSON.stringify({
                  username_lower: norm(req.username), full_name_lower: norm(req.full_name),
                  birth_date: req.birth_date || null, birth_place_lower: norm(req.birth_place),
                  identity_hash: ih, original_user_id: req.user_id,
                  deleted_by: caller.username, reason: 'Selbst-Loeschung',
                  reactivation_status: 'blocked',
                }),
              }).catch(() => {});
              fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(uid)}`,
                { method: 'DELETE', headers: svcHeaders }).catch(() => {});
            }
          }

          await fetch(`${SUPABASE_URL}/rest/v1/account_requests?id=eq.${encodeURIComponent(reqId)}`, {
            method: 'PATCH', headers: svcHeaders,
            body: JSON.stringify({
              status: action === 'approve' ? 'approved' : 'rejected',
              handled_by: caller.username, handled_at: new Date().toISOString(),
            }),
          }).catch(() => {});

          logAudit(svcHeaders, {
            admin_username: caller.username, action: `account_request_${action}`,
            target_id: req.user_id || req.username, details: { type: req.type, request_id: reqId },
          });
          return jsonResponse({ success: true, action, type: req.type });
        } catch (e) { return errorResponse(`Antrags-Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/deleted-identities ───────────────────────────
      if (method === 'GET' && path === '/api/admin/deleted-identities') {
        try {
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/deleted_identities?select=*&order=deleted_at.desc&limit=200`,
            { headers: svcHeaders });
          const rows = res.ok ? await res.json().catch(() => []) : [];
          return jsonResponse({ success: true, identities: rows });
        } catch (e) { return errorResponse(`Blacklist-Fehler: ${e.message}`); }
      }

      // ── DELETE /api/admin/deleted-identities/:id  (Freigabe) ────────
      if (method === 'DELETE' && /^\/api\/admin\/deleted-identities\/[^/]+\/?$/.test(path)) {
        try {
          const id = path.split('/')[4];
          await fetch(`${SUPABASE_URL}/rest/v1/deleted_identities?id=eq.${encodeURIComponent(id)}`,
            { method: 'DELETE', headers: svcHeaders }).catch(() => {});
          logAudit(svcHeaders, {
            admin_username: caller.username, action: 'blacklist_remove', target_id: id,
          });
          return jsonResponse({ success: true });
        } catch (e) { return errorResponse(`Blacklist-Fehler: ${e.message}`); }
      }

      // ════════════════════════════════════════════════════════════════
      // v115 Feature B: Verwarnungssystem (3 Verwarnungen = Auto-Ban)
      // ════════════════════════════════════════════════════════════════

      // ── GET /api/admin/users/:userId/warnings ───────────────────────
      // Liefert alle Verwarnungen eines Users + Count.
      if (method === 'GET' && path.includes('/users/') && path.endsWith('/warnings')) {
        try {
          const userId = path.split('/')[4];
          if (!userId) return errorResponse('userId fehlt', 400);
          const r = await fetch(
            `${SUPABASE_URL}/rest/v1/admin_warnings?user_id=eq.${encodeURIComponent(userId)}&select=*&order=created_at.desc&limit=50`,
            { headers: svcHeaders },
          );
          const rows = r.ok ? await r.json().catch(() => []) : [];
          return jsonResponse({
            success: true,
            warnings: Array.isArray(rows) ? rows : [],
            count: Array.isArray(rows) ? rows.length : 0,
          });
        } catch (e) { return errorResponse(`Warnings-Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/users/:userId/warn ──────────────────────────
      // Body: { reason: string }. Legt eine Verwarnung an. Bei der 3.
      // Verwarnung wird der User automatisch fuer 7 Tage gebannt.
      if (method === 'POST' && path.includes('/users/') && path.endsWith('/warn')) {
        try {
          const rawUserId = path.split('/')[4];
          if (!rawUserId) return errorResponse('userId fehlt', 400);
          const userId = await resolveProfileUuid(rawUserId, svcHeaders) ?? rawUserId;
          if (String(userId) === String(caller.userId)) {
            return errorResponse('Selbst-Verwarnung ist nicht erlaubt', 403);
          }
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          const reason = String(body?.reason || '').trim().slice(0, 500);
          if (reason.length < 3) {
            return errorResponse('Grund (min. 3 Zeichen) ist Pflicht', 400);
          }

          // Ziel-Username + bisherige Verwarnungen holen.
          const tgtRes = await fetch(
            `${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}&select=username&limit=1`,
            { headers: svcHeaders },
          );
          const tgtRows = tgtRes.ok ? await tgtRes.json().catch(() => []) : [];
          if (tgtRows.length === 0) return errorResponse('User nicht gefunden', 404);
          const targetUsername = tgtRows[0]?.username || null;

          // Verwarnung anlegen.
          const insRes = await fetch(`${SUPABASE_URL}/rest/v1/admin_warnings`, {
            method: 'POST',
            headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
            body: JSON.stringify({
              user_id: userId,
              username: targetUsername,
              warned_by: caller.username,
              reason,
              created_at: new Date().toISOString(),
            }),
          });
          if (!insRes.ok) {
            const t = await insRes.text().catch(() => '');
            return errorResponse(`Verwarnung-Fehler: ${insRes.status} ${t.slice(0, 200)}`);
          }

          // Aktuelle Anzahl ermitteln (count=exact via Range-Header).
          const cntRes = await fetch(
            `${SUPABASE_URL}/rest/v1/admin_warnings?user_id=eq.${encodeURIComponent(userId)}&select=id`,
            { headers: { ...svcHeaders, 'Prefer': 'count=exact', 'Range': '0-0' } },
          );
          const warnCount = parseInt(
            cntRes.headers.get('content-range')?.split('/')[1] || '1', 10);

          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'warning',
            target_id: userId,
            target_username: targetUsername,
            details: { reason, warning_count: warnCount },
          });

          // 3-Strike: ab der 3. Verwarnung Auto-Ban (7 Tage).
          let autoBanned = false;
          if (warnCount >= 3) {
            const expiresAt = new Date(Date.now() + 7 * 24 * 3600 * 1000).toISOString();
            await fetch(
              `${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}`,
              {
                method: 'PATCH',
                headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
                body: JSON.stringify({ is_banned: true }),
              },
            ).catch(() => {});
            await fetch(`${SUPABASE_URL}/rest/v1/admin_bans`, {
              method: 'POST',
              headers: { ...svcHeaders, 'Prefer': 'resolution=merge-duplicates,return=minimal' },
              body: JSON.stringify({
                user_id: userId,
                username: targetUsername,
                banned_by: 'system',
                reason: `Auto-Ban nach ${warnCount} Verwarnungen`,
                is_permanent: false,
                expires_at: expiresAt,
                created_at: new Date().toISOString(),
              }),
            }).catch(() => {});
            autoBanned = true;
            logAudit(svcHeaders, {
              admin_username: 'system',
              action: 'ban',
              target_id: userId,
              target_username: targetUsername,
              details: { reason: `Auto-Ban nach ${warnCount} Verwarnungen`, expires_at: expiresAt, auto: true },
            });
            await pushNotif(userId, 'system', '🚫 Konto gesperrt',
              `Du wurdest nach ${warnCount} Verwarnungen automatisch fuer 7 Tage gesperrt.`,
              { type: 'banned', auto: true });
          } else if (warnCount === 2) {
            // v117 Eskalation: 2. Verwarnung -> automatisch 24h Chat-Sperre.
            const chatExpires = new Date(Date.now() + 24 * 3600 * 1000).toISOString();
            fetch(`${SUPABASE_URL}/rest/v1/user_restrictions?on_conflict=user_id,scope`, {
              method: 'POST',
              headers: { ...svcHeaders, 'Prefer': 'resolution=merge-duplicates,return=minimal' },
              body: JSON.stringify({
                user_id: userId, username: targetUsername, scope: 'chat',
                reason: `Auto-Chatsperre nach ${warnCount} Verwarnungen`,
                created_by: 'system', is_permanent: false,
                expires_at: chatExpires, created_at: new Date().toISOString(),
              }),
            }).catch(() => {});
            await pushNotif(userId, 'system', '⚠️ Verwarnung + Chat-Sperre',
              `Du wurdest verwarnt (${warnCount}/3) und fuer 24h vom Chat gesperrt. Grund: ${reason}`,
              { type: 'warning', count: warnCount, reason, auto_chat_block: true });
          } else {
            await pushNotif(userId, 'system', '⚠️ Verwarnung',
              `Du wurdest verwarnt (${warnCount}/3). Grund: ${reason}`,
              { type: 'warning', count: warnCount, reason });
          }

          return jsonResponse({
            success: true,
            warning_count: warnCount,
            auto_banned: autoBanned,
          });
        } catch (e) { return errorResponse(`Verwarnung-Fehler: ${e.message}`); }
      }

      // ════════════════════════════════════════════════════════════════
      // v115 Feature C: Interne Admin-Notizen pro User
      // ════════════════════════════════════════════════════════════════

      // ── GET /api/admin/users/:userId/notes ──────────────────────────
      if (method === 'GET' && path.includes('/users/') && path.endsWith('/notes')) {
        try {
          const userId = path.split('/')[4];
          if (!userId) return errorResponse('userId fehlt', 400);
          const r = await fetch(
            `${SUPABASE_URL}/rest/v1/admin_user_notes?user_id=eq.${encodeURIComponent(userId)}&select=*&order=created_at.desc&limit=100`,
            { headers: svcHeaders },
          );
          const rows = r.ok ? await r.json().catch(() => []) : [];
          return jsonResponse({
            success: true,
            notes: Array.isArray(rows) ? rows : [],
          });
        } catch (e) { return errorResponse(`Notes-Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/users/:userId/notes ─────────────────────────
      // Body: { note: string }
      if (method === 'POST' && path.includes('/users/') && path.endsWith('/notes')) {
        try {
          const userId = path.split('/')[4];
          if (!userId) return errorResponse('userId fehlt', 400);
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          const note = String(body?.note || '').trim().slice(0, 1000);
          if (note.length < 1) return errorResponse('Notiz darf nicht leer sein', 400);
          const insRes = await fetch(`${SUPABASE_URL}/rest/v1/admin_user_notes`, {
            method: 'POST',
            headers: { ...svcHeaders, 'Prefer': 'return=representation' },
            body: JSON.stringify({
              user_id: userId,
              note,
              author_username: caller.username,
              created_at: new Date().toISOString(),
            }),
          });
          if (!insRes.ok) {
            const t = await insRes.text().catch(() => '');
            return errorResponse(`Notes-Fehler: ${insRes.status} ${t.slice(0, 200)}`);
          }
          const created = await insRes.json().catch(() => []);
          return jsonResponse({
            success: true,
            note: Array.isArray(created) ? created[0] : created,
          });
        } catch (e) { return errorResponse(`Notes-Fehler: ${e.message}`); }
      }

      // ── DELETE /api/admin/users/:userId/notes/:noteId ───────────────
      if (method === 'DELETE' && path.includes('/users/') && path.includes('/notes/')) {
        try {
          const parts = path.split('/');
          const noteId = parts[parts.length - 1];
          if (!noteId) return errorResponse('noteId fehlt', 400);
          await fetch(
            `${SUPABASE_URL}/rest/v1/admin_user_notes?id=eq.${encodeURIComponent(noteId)}`,
            { method: 'DELETE', headers: svcHeaders },
          );
          return jsonResponse({ success: true });
        } catch (e) { return errorResponse(`Notes-Delete-Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/users/:userId/xp  (Admin vergibt XP manuell) ──
      // Body: { amount: int, reason: string, admin: string }
      // amount kann positiv (Bonus) oder negativ (Abzug) sein, |amount| ≤ 10000.
      // Versucht zuerst RPC add_user_xp; bei Fehler direkter PATCH auf profiles.xp.
      // Schreibt admin_audit_log und sendet In-App + Push-Benachrichtigung.
      if (method === 'POST' && path.includes('/users/') && path.endsWith('/xp')) {
        try {
          const rawUserId = path.split('/')[4];
          if (!rawUserId) return errorResponse('userId fehlt', 400);
          const userId = await resolveProfileUuid(rawUserId, svcHeaders) ?? rawUserId;
          const body = await request.json().catch(() => ({}));
          const amountRaw = Number(body.amount);
          if (!Number.isFinite(amountRaw) || amountRaw === 0) {
            return errorResponse('amount muss eine Zahl ≠ 0 sein', 400);
          }
          const amount = Math.max(-10000, Math.min(10000, Math.trunc(amountRaw)));
          const reason = String(body.reason || 'admin_grant').slice(0, 200);
          const adminUsername = caller.username; // AUDIT-FIX B1: aus verifiziertem Header

          // Versuch 1: RPC add_user_xp (atomares Increment).
          let newXp = null;
          let usedRpc = false;
          try {
            const rpcRes = await fetch(`${SUPABASE_URL}/rest/v1/rpc/add_user_xp`, {
              method: 'POST', headers: svcHeaders,
              body: JSON.stringify({ p_user_id: userId, p_amount: amount, p_reason: `admin:${reason}` }),
            });
            if (rpcRes.ok) {
              usedRpc = true;
              const r = await rpcRes.json().catch(() => null);
              if (typeof r === 'number') newXp = r;
              else if (r && typeof r === 'object' && 'xp' in r) newXp = r.xp;
            }
          } catch (_) { /* fall through to PATCH */ }

          // Versuch 2: Direkter PATCH wenn RPC nicht existiert.
          if (!usedRpc) {
            // Aktuellen XP lesen
            const cur = await fetch(
              `${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}&select=xp,username&limit=1`,
              { headers: svcHeaders }
            );
            const curData = await cur.json().catch(() => []);
            const curXp = Number((Array.isArray(curData) && curData[0]?.xp) || 0);
            newXp = Math.max(0, curXp + amount);
            const patch = await fetch(
              `${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}`,
              {
                method: 'PATCH',
                headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
                body: JSON.stringify({ xp: newXp }),
              }
            );
            if (!patch.ok) {
              const t = await patch.text().catch(() => '');
              return errorResponse(`XP-Patch fehlgeschlagen: ${t}`, patch.status);
            }
          }

          // Audit-Log (fire-and-forget)
          fetch(`${SUPABASE_URL}/rest/v1/admin_audit_log`, {
            method: 'POST',
            headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
            body: JSON.stringify({
              admin_username: adminUsername,
              action: amount > 0 ? 'xp_grant' : 'xp_revoke',
              target_identity: userId,
              target_username: null,
              details: { amount, reason, new_xp: newXp, used_rpc: usedRpc },
            }),
          }).catch(() => {});

          // Push-Benachrichtigung an User
          if (amount > 0) {
            await pushNotif(userId, 'xp_grant', '✨ XP-Bonus erhalten',
              `Du hast ${amount} XP von einem Admin erhalten · ${reason}`,
              { type: 'xp_grant', amount, reason });
          } else {
            await pushNotif(userId, 'xp_revoke', '⚠️ XP-Anpassung',
              `Ein Admin hat ${amount} XP angepasst · ${reason}`,
              { type: 'xp_revoke', amount, reason });
          }

          return jsonResponse({
            success: true,
            action: amount > 0 ? 'xp_grant' : 'xp_revoke',
            amount, new_xp: newXp, used_rpc: usedRpc,
          });
        } catch (e) {
          return errorResponse(`XP-Fehler: ${e.message}`);
        }
      }

      // ── GET /api/admin/username-change-requests (v92) ─────────────────
      // Liefert alle pending Username-Change-Requests fuer den Admin-Dashboard.
      if (method === 'GET' && path === '/api/admin/username-change-requests') {
        try {
          const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY;
          const r = await fetch(
            `${SUPABASE_URL}/rest/v1/username_change_requests_pending?select=*`,
            { headers: { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` } }
          );
          const arr = await r.json().catch(() => []);
          return jsonResponse({
            success: true,
            requests: Array.isArray(arr) ? arr : [],
            total: Array.isArray(arr) ? arr.length : 0,
          });
        } catch (e) {
          return errorResponse(`Requests-Fehler: ${e.message}`);
        }
      }

      // ── POST /api/admin/username-change-requests/:id/approve|reject ────
      // Body: { admin?: string (Username des Entscheiders), note?: string }
      if (method === 'POST' &&
          path.startsWith('/api/admin/username-change-requests/') &&
          (path.endsWith('/approve') || path.endsWith('/reject'))) {
        try {
          const reqId = path.split('/')[4];
          const decision = path.endsWith('/approve') ? 'approved' : 'rejected';
          const body = await request.json().catch(() => ({}));
          const adminUsername = caller.username; // AUDIT-FIX B1: aus verifiziertem Header
          const note = String(body.note || '').slice(0, 500);

          const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY;
          const svcH = {
            'Content-Type': 'application/json',
            'apikey': serviceKey,
            'Authorization': `Bearer ${serviceKey}`,
          };

          // Fetch request
          const fetchReq = await fetch(
            `${SUPABASE_URL}/rest/v1/username_change_requests?id=eq.${reqId}&limit=1`,
            { headers: svcH }
          );
          const reqArr = await fetchReq.json().catch(() => []);
          if (!Array.isArray(reqArr) || reqArr.length === 0) {
            return errorResponse('Request nicht gefunden', 404);
          }
          const reqRow = reqArr[0];
          if (reqRow.status !== 'pending') {
            return errorResponse(`Request bereits ${reqRow.status}`, 400);
          }

          const setStatus = (status, decisionNote) => fetch(
            `${SUPABASE_URL}/rest/v1/username_change_requests?id=eq.${reqId}`,
            {
              method: 'PATCH',
              headers: { ...svcH, 'Prefer': 'return=minimal' },
              body: JSON.stringify({
                status,
                decided_by_username: adminUsername,
                decided_at: new Date().toISOString(),
                decision_note: decisionNote || null,
              }),
            }
          );

          // Check the name BEFORE marking the request approved; otherwise a
          // taken name left an "approved" request without a name change.
          if (decision === 'approved' && reqRow.profile_id) {
            const taken = await fetch(
              `${SUPABASE_URL}/rest/v1/profiles?select=id&username=eq.${encodeURIComponent(reqRow.requested_username)}&limit=1`,
              { headers: svcH }
            );
            const takenArr = await taken.json().catch(() => []);
            if (Array.isArray(takenArr) && takenArr.length > 0
                && takenArr[0].id !== reqRow.profile_id) {
              await setStatus('rejected', 'Name ist schon vergeben').catch(() => null);
              return errorResponse(
                'Username ist mittlerweile vergeben - Request abgelehnt', 409
              );
            }
          }

          // The profile trigger only lets the rename through with an
          // approved request, so the status goes first.
          const statusRes = await setStatus(decision, note);
          if (!statusRes.ok) {
            const t = await statusRes.text().catch(() => '');
            return errorResponse(`Status konnte nicht gespeichert werden: ${statusRes.status} ${t.slice(0, 200)}`, 502);
          }

          if (decision === 'approved' && reqRow.profile_id) {
            const renameRes = await fetch(
              `${SUPABASE_URL}/rest/v1/profiles?id=eq.${reqRow.profile_id}`,
              {
                method: 'PATCH',
                headers: { ...svcH, 'Prefer': 'return=minimal' },
                body: JSON.stringify({ username: reqRow.requested_username }),
              }
            );
            if (!renameRes.ok) {
              const t = await renameRes.text().catch(() => '');
              return errorResponse(`Name konnte nicht geändert werden: ${renameRes.status} ${t.slice(0, 200)}`, 502);
            }
          }

          return jsonResponse({
            success: true,
            decision,
            request_id: reqId,
            new_username: decision === 'approved' ? reqRow.requested_username : null,
          });
        } catch (e) {
          return errorResponse(`Decision-Fehler: ${e.message}`);
        }
      }

      // ── PUT /api/admin/users/:userId/role  (v5.44.3 Admin Rolle aendern) ──
      // Body: { role: 'user'|'moderator'|'admin'|'content_editor'|'root_admin',
      //         admin?: string (Username des Admin der die Aenderung macht) }
      // Service-Role-Key umgeht RLS damit das Worker-Endpoint die einzige
      // Server-Seitige Schreib-Stelle fuer role bleibt (siehe v91 RLS-Policy
      // profiles_role_update_admin_only). Schreibt automatisch in
      // admin_audit_log via v91 trigger profiles_role_change_audit.
      if ((method === 'PUT' || method === 'POST') && path.includes('/users/') && path.endsWith('/role')) {
        try {
          const rawUserId = path.split('/')[4];
          if (!rawUserId) return errorResponse('userId fehlt', 400);
          const userId = await resolveProfileUuid(rawUserId, svcHeaders) ?? rawUserId;
          const body = await request.json().catch(() => ({}));
          const newRole = String(body.role || '').toLowerCase().replace('-', '_');
          const allowedRoles = ['user', 'moderator', 'admin', 'content_editor', 'root_admin'];
          if (!allowedRoles.includes(newRole)) {
            return errorResponse(
              `role muss einer von ${allowedRoles.join(', ')} sein`, 400
            );
          }
          // AUDIT-FIX A2 + B5: Hierarchie + Selbst-Aenderung-Block
          if (String(userId) === String(caller.userId)) {
            return errorResponse('Selbst-Rollenaenderung ist nicht erlaubt', 403);
          }
          const callerLevel = caller.isRootAdmin ? 3 :
                              caller.role === 'admin' ? 2 :
                              (caller.role === 'moderator' || caller.role === 'content_editor') ? 1 : 0;
          const targetLevel = newRole === 'root_admin' ? 3 :
                              newRole === 'admin' ? 2 :
                              (newRole === 'moderator' || newRole === 'content_editor') ? 1 : 0;
          if (targetLevel >= callerLevel) {
            return errorResponse(
              `Rolle '${newRole}' erfordert hoehere Caller-Rolle als '${caller.role}'`,
              403, 'insufficient_privilege'
            );
          }
          const adminUsername = caller.username;

          // PATCH profiles via Service-Role
          const patchRes = await fetch(
            `${SUPABASE_URL}/rest/v1/profiles?id=eq.${userId}`,
            {
              method: 'PATCH',
              headers: {
                'Content-Type': 'application/json',
                'apikey': env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY,
                'Authorization': `Bearer ${env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY}`,
                'Prefer': 'return=representation',
              },
              body: JSON.stringify({ role: newRole }),
            }
          );
          if (!patchRes.ok) {
            const t = await patchRes.text().catch(() => '');
            return errorResponse(
              `Rolle-Update fehlgeschlagen: ${patchRes.status} ${t.slice(0, 200)}`
            );
          }
          const data = await patchRes.json().catch(() => []);
          const updated = Array.isArray(data) ? data[0] : data;
          if (!updated) {
            return errorResponse('User nicht gefunden', 404);
          }

          // Audit-Log (v115: korrektes Schema via logAudit).
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'role_change_explicit',
            target_id: userId,
            details: { new_role: newRole, source: 'api/admin/users/role' },
          });

          return jsonResponse({
            success: true,
            user_id: userId,
            new_role: newRole,
            username: updated.username || null,
          });
        } catch (e) {
          return errorResponse(`Rolle-Update-Fehler: ${e.message}`);
        }
      }

      // ── GET /api/admin/users/:userId/module-access ───────────────────────────
      // Liefert ALLE Admin-Overrides fuer einen User -- inkl. evtl. Altlasten
      // unter Legacy-IDs ('user_*'). Sucht parallel unter beiden IDs (UUID +
      // legacy) damit der Admin im UI sieht, wenn ein Eintrag unter einer
      // veralteten ID liegt (Task 2: Status-Anzeige im Dashboard).
      // user_id wird im Response explizit zurueckgegeben damit die UI die
      // Heuristik (UUID vs Legacy) anwenden kann.
      if (method === 'GET' && path.includes('/users/') && path.endsWith('/module-access')) {
        try {
          const userId = path.split('/')[4];
          if (!userId) return errorResponse('userId fehlt', 400);
          // Beide IDs ermitteln: was als Eingabe kam + die jeweils andere.
          const candidates = new Set([userId]);
          const uuid = await resolveProfileUuid(userId, svcHeaders);
          if (uuid) candidates.add(uuid);
          // Wenn Eingabe UUID war: zugehoerige legacy_user_id mitsuchen.
          if (/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(userId)) {
            try {
              const lr = await fetch(
                `${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}&select=legacy_user_id&limit=1`,
                { headers: svcHeaders },
              );
              if (lr.ok) {
                const arr = await lr.json().catch(() => []);
                const legacy = Array.isArray(arr) && arr[0]?.legacy_user_id;
                if (legacy) candidates.add(legacy);
              }
            } catch (_) {}
          }
          const idList = [...candidates].map(encodeURIComponent).join(',');
          const r = await fetch(
            `${SUPABASE_URL}/rest/v1/admin_module_access?user_id=in.(${idList})&select=user_id,module_code,module_type,is_granted,granted_by,reason,created_at&order=created_at.desc`,
            { headers: svcHeaders },
          );
          const rows = r.ok ? await r.json().catch(() => []) : [];
          return jsonResponse({
            success: true,
            overrides: Array.isArray(rows) ? rows : [],
            // UI-Hinweise: kanonische UUID + alle abgefragten IDs.
            canonical_uuid: uuid,
            queried_ids: [...candidates],
          });
        } catch (e) { return errorResponse(`module-access GET Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/users/:userId/module-access ──────────────────────────
      // Setzt oder entfernt einen Modul-Override fuer einen User.
      // Body fuer setzen:   { module_code, module_type, is_granted, reason? }
      //   is_granted=true  → Force-Unlock (Prerequisites ignorieren)
      //   is_granted=false → Force-Block  (auch wenn Prerequisites erfuellt)
      // Body fuer entfernen: { module_code, action: 'remove' }
      //
      // Task 1 (2026-06-07): KANONISCHE UUID. Der Schreibpfad loest die
      // Eingabe-ID immer auf profiles.id (UUID) auf. Dadurch landet die
      // user_id-Spalte konsistent bei der UUID und der Lesepfad in
      // vorhang_service.dart (sucht via .inFilter ueber UUID + legacy)
      // matched IMMER. Verhindert das frueher beobachtete "Override
      // gespeichert aber User sieht nichts"-Problem.
      if (method === 'POST' && path.includes('/users/') && path.endsWith('/module-access')) {
        try {
          const rawUserId = path.split('/')[4];
          if (!rawUserId) return errorResponse('userId fehlt', 400);

          // Nur Admin+ darf Modul-Overrides setzen (Moderatoren nicht).
          if (!['admin', 'root_admin'].includes(caller.role)) {
            return errorResponse('Keine Berechtigung: Modul-Overrides erfordern Admin-Rolle', 403);
          }

          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          const moduleCode = String(body?.module_code || '').trim().toUpperCase();
          if (!moduleCode) return errorResponse('module_code fehlt', 400);

          // ─── KANONISCHE UUID aufloesen ──────────────────────────────
          // Eingabe kann UUID ODER Legacy-ID ('user_*') sein -- die admin
          // user-list im Worker liefert beides je nach Datenstand. Wir
          // brauchen IMMER die profiles.id (UUID) damit der Lesepfad
          // konsistent matched.
          const canonicalUuid = await resolveProfileUuid(rawUserId, svcHeaders);
          // Wenn kein Profil-Match: Eingabe-ID als Fallback verwenden +
          // Warnung loggen (der User existiert evtl. nur in der alten
          // InvisibleAuth-Welt und wurde noch nie zu profiles syncronisiert).
          const writeUserId = canonicalUuid || rawUserId;
          if (!canonicalUuid) {
            console.warn(`[module-access] WARN: keine UUID fuer rawUserId='${rawUserId}' -- schreibe mit Fallback. User-Sync evtl. noetig.`);
          }

          // Remove-Aktion: ALLE Override-Zeilen fuer diesen User+Modul
          // loeschen -- auch evtl. Altlasten unter Legacy-ID, damit der
          // User wirklich auf die Prerequisite-Logik zurueckfaellt.
          if (body?.action === 'remove') {
            const removalIds = new Set([rawUserId]);
            if (canonicalUuid) removalIds.add(canonicalUuid);
            // Zusaetzlich legacy_user_id ermitteln wenn nur UUID bekannt war.
            if (canonicalUuid === rawUserId) {
              try {
                const lr = await fetch(
                  `${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(canonicalUuid)}&select=legacy_user_id&limit=1`,
                  { headers: svcHeaders },
                );
                if (lr.ok) {
                  const arr = await lr.json().catch(() => []);
                  const legacy = Array.isArray(arr) && arr[0]?.legacy_user_id;
                  if (legacy) removalIds.add(legacy);
                }
              } catch (_) {}
            }
            const idList = [...removalIds].map(encodeURIComponent).join(',');
            await fetch(
              `${SUPABASE_URL}/rest/v1/admin_module_access?user_id=in.(${idList})&module_code=eq.${encodeURIComponent(moduleCode)}`,
              { method: 'DELETE', headers: svcHeaders },
            );
            logAudit(svcHeaders, {
              admin_username: caller.username,
              action: 'module_access_remove',
              target_id: writeUserId,
              details: { module_code: moduleCode, queried_ids: [...removalIds] },
            });
            return jsonResponse({ success: true, action: 'removed', module_code: moduleCode });
          }

          // Setzen: is_granted + module_type pflicht.
          const moduleType = String(body?.module_type || '').toLowerCase();
          if (!['vorhang', 'ursprung'].includes(moduleType)) {
            return errorResponse('module_type muss "vorhang" oder "ursprung" sein', 400);
          }
          if (typeof body?.is_granted !== 'boolean') {
            return errorResponse('is_granted (boolean) fehlt', 400);
          }
          const isGranted = body.is_granted;
          const reason = String(body?.reason || '').trim().slice(0, 300) || null;

          // Falls eine alte Zeile unter Legacy-ID existiert: erst loeschen,
          // damit nicht zwei widerspruechliche Zeilen entstehen.
          if (canonicalUuid && rawUserId !== canonicalUuid) {
            await fetch(
              `${SUPABASE_URL}/rest/v1/admin_module_access?user_id=eq.${encodeURIComponent(rawUserId)}&module_code=eq.${encodeURIComponent(moduleCode)}`,
              { method: 'DELETE', headers: svcHeaders },
            ).catch(() => {});
          }

          // UPSERT mit kanonischer UUID.
          const upsertRes = await fetch(
            `${SUPABASE_URL}/rest/v1/admin_module_access?on_conflict=user_id,module_code`,
            {
              method: 'POST',
              headers: { ...svcHeaders, 'Prefer': 'resolution=merge-duplicates,return=representation' },
              body: JSON.stringify({
                user_id: writeUserId,
                module_code: moduleCode,
                module_type: moduleType,
                is_granted: isGranted,
                granted_by: caller.username,
                reason,
                created_at: new Date().toISOString(),
              }),
            },
          );
          if (!upsertRes.ok) {
            const t = await upsertRes.text().catch(() => '');
            return errorResponse(`module-access UPSERT Fehler: ${upsertRes.status} ${t.slice(0, 200)}`);
          }

          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: isGranted ? 'module_access_grant' : 'module_access_block',
            target_id: writeUserId,
            details: {
              module_code: moduleCode,
              module_type: moduleType,
              reason,
              uuid_resolved: !!canonicalUuid,
              raw_input_id: rawUserId,
            },
          });

          return jsonResponse({
            success: true,
            action: isGranted ? 'granted' : 'blocked',
            module_code: moduleCode,
            module_type: moduleType,
            stored_user_id: writeUserId,
            uuid_resolved: !!canonicalUuid,
          });
        } catch (e) { return errorResponse(`module-access POST Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/users/:userId/module-access/batch-all ────────────
      // Setzt is_granted fuer ALLE Module in BEIDEN Welten (vorhang + ursprung)
      // auf einmal. Body: { is_granted: bool }
      // v130: "Beide Welten" Bulk-Aktion.
      if (method === 'POST' && path.includes('/users/') && path.endsWith('/module-access/batch-all')) {
        try {
          const rawUserId = path.split('/')[4];
          if (!rawUserId) return errorResponse('userId fehlt', 400);
          if (!['admin', 'root_admin'].includes(caller.role)) {
            return errorResponse('Admin-Rolle erforderlich', 403);
          }
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          if (typeof body?.is_granted !== 'boolean') {
            return errorResponse('is_granted (boolean) fehlt', 400);
          }
          const isGranted = body.is_granted;
          const canonicalUuid = await resolveProfileUuid(rawUserId, svcHeaders);
          const writeUserId = canonicalUuid || rawUserId;

          // Alle Module beider Welten laden
          const [vhRaw, urRaw] = await Promise.all([
            fetch(`${SUPABASE_URL}/rest/v1/vorhang_modules?select=module_code`, { headers: svcHeaders })
              .then(r => r.ok ? r.json().catch(() => []) : []),
            fetch(`${SUPABASE_URL}/rest/v1/ursprung_modules?select=module_code`, { headers: svcHeaders })
              .then(r => r.ok ? r.json().catch(() => []) : []),
          ]);

          const rows = [
            ...((Array.isArray(vhRaw) ? vhRaw : []).map(m => ({
              user_id: writeUserId,
              module_code: m.module_code,
              module_type: 'vorhang',
              is_granted: isGranted,
              granted_by: caller.username,
              created_at: new Date().toISOString(),
            }))),
            ...((Array.isArray(urRaw) ? urRaw : []).map(m => ({
              user_id: writeUserId,
              module_code: m.module_code,
              module_type: 'ursprung',
              is_granted: isGranted,
              granted_by: caller.username,
              created_at: new Date().toISOString(),
            }))),
          ];

          if (rows.length === 0) return jsonResponse({ success: true, count: 0 });

          const upsRes = await fetch(
            `${SUPABASE_URL}/rest/v1/admin_module_access?on_conflict=user_id,module_code`,
            {
              method: 'POST',
              headers: { ...svcHeaders, 'Prefer': 'resolution=merge-duplicates,return=minimal' },
              body: JSON.stringify(rows),
            },
          );
          if (!upsRes.ok) {
            const t = await upsRes.text().catch(() => '');
            return errorResponse(`batch-all UPSERT Fehler: ${upsRes.status} ${t.slice(0, 200)}`);
          }

          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: isGranted ? 'module_access_batch_grant' : 'module_access_batch_block',
            target_id: writeUserId,
            details: { count: rows.length, worlds: ['vorhang', 'ursprung'] },
          });

          return jsonResponse({
            success: true,
            count: rows.length,
            action: isGranted ? 'granted' : 'blocked',
            worlds: ['vorhang', 'ursprung'],
          });
        } catch (e) { return errorResponse(`batch-all Fehler: ${e.message}`); }
      }
    return NO_MATCH;
}
