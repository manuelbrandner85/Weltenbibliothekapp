import { checkOutranks, endAreaBlock, identityHash, logAudit, resolveProfileUuid } from '../../lib/admin-helpers.js';
import { checkAdminRateLimit } from '../../lib/auth.js';
import { UUID_RE, allowed, pgValue } from '../../lib/actor.js';
import { personId } from './user-restrictions.js';
import { linkProfile } from '../../lib/profile-link.js';
import { mergeProfiles } from '../../lib/profile-merge.js';
import { readProgress } from '../../lib/module-progress.js';
import { NO_MATCH } from '../../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleAdminUserActions(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif) {

      // ── POST /api/admin/profiles/:id/link ───────────────────
      // Links an older profile row (old device id, no sign-in yet) to a
      // sign-in. Body: { auth_uid, request_id? }. Admin or root admin only.
      if (method === 'POST' && /^\/api\/admin\/profiles\/[^/]+\/link\/?$/.test(path)) {
        if (!caller.isHighPrivilege) return errorResponse('Admin oder Root-Admin erforderlich', 403, 'high_privilege_required');
        if (!svcKey || svcKey === env.SUPABASE_ANON_KEY) return errorResponse('Verknüpfen ist gerade nicht möglich.', 503);
        if (!(await allowed(env.PROFILE_LINK_LIMITER, `link:${caller.username}`))) {
          return errorResponse('Zu viele Verknüpfungen in kurzer Zeit. Bitte kurz warten.', 429, 'RATE_LIMITED');
        }
        const profileId = decodeURIComponent(path.split('/')[4] || '');
        const body = await request.clone().json().catch(() => ({}));
        const authUid = String(body?.auth_uid || '').trim();
        const requestId = typeof body?.request_id === 'string' && UUID_RE.test(body.request_id) ? body.request_id : null;
        const done = await linkProfile(svcHeaders, profileId, authUid);
        logAudit(svcHeaders, {
          admin_username: caller.username, action: 'profile_link', target_id: profileId,
          details: { auth_uid: authUid, result: done.result, request_id: requestId },
        });
        if (done.result !== 'linked') return errorResponse(done.text, done.status, done.result);
        // Close the open requests for this row and sign-in.
        await fetch(`${SUPABASE_URL}/rest/v1/account_requests?type=eq.profile_link&status=eq.pending&target_profile_id=eq.${pgValue(profileId)}&user_id=eq.${pgValue(authUid)}`, {
          method: 'PATCH', headers: svcHeaders,
          body: JSON.stringify({ status: 'approved', handled_by: caller.username, handled_at: new Date().toISOString() }),
        }).catch(() => {});
        return jsonResponse({ success: true, result: 'linked', profile_id: profileId, auth_uid: authUid });
      }

      // ── POST /api/admin/users/:oldId/merge ──────────────────
      // Two accounts of one person become one (v378). Body: { into, reason?,
      // commit? }. Without commit: true only a preview. Root admin only,
      // like the final delete in the app.
      if (method === 'POST' && /^\/api\/admin\/users\/[^/]+\/merge\/?$/.test(path)) {
        if (caller.role !== 'root_admin') return errorResponse('Nur der Haupt-Admin darf Konten zusammenführen.', 403, 'insufficient_privilege');
        if (!svcKey || svcKey === env.SUPABASE_ANON_KEY) return errorResponse('Zusammenführen ist gerade nicht möglich.', 503);
        const body = await request.clone().json().catch(() => ({}));
        const commit = body?.commit === true;
        const reason = String(body?.reason || '').trim().slice(0, 200);
        const from = await checkOutranks(caller, decodeURIComponent(path.split('/')[4] || ''), svcHeaders);
        if (from.error) return errorResponse(from.error.message, from.error.status, 'merge_old');
        const into = await checkOutranks(caller, String(body?.into || ''), svcHeaders);
        if (into.error) return errorResponse(into.error.message, into.error.status, 'merge_new');
        const done = await mergeProfiles(svcHeaders, {
          oldId: from.profileId, newId: into.profileId, by: caller.username, reason, commit });
        if (!done.ok) return errorResponse(done.text, done.status, done.result);
        if (commit) {
          logAudit(svcHeaders, {
            admin_username: caller.username, action: 'user_merge', target_id: into.profileId,
            target_username: done.data.new?.username || null,
            details: { old_id: from.profileId, old_username: done.data.old?.username || null, reason,
              points_total: done.data.points_total, entries: done.data.entries },
          });
        }
        return jsonResponse({ success: true, ...done.data });
      }

      // ── GET /api/admin/users/:userId/detail ─────────────────
      // Aggregiert Profil, Modul-Fortschritt, Warnungen, Admin-Aktionen.
      if (method === 'GET' && /^\/api\/admin\/users\/[^/]+\/detail$/.test(path)) {
        try {
          const rawUserId = path.split('/')[4];
          const userId = await resolveProfileUuid(rawUserId, svcHeaders) ?? rawUserId;

          const [profileRes, progressRes, warningsRes, actionsRes] = await Promise.all([
            fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}&select=*&limit=1`,
              { headers: svcHeaders }),
            readProgress(svcHeaders, userId),
            fetch(`${SUPABASE_URL}/rest/v1/admin_warnings?user_id=eq.${encodeURIComponent(userId)}&select=*&order=created_at.desc&limit=20`,
              { headers: svcHeaders }),
            fetch(`${SUPABASE_URL}/rest/v1/admin_audit_log?target_identity=eq.${encodeURIComponent(userId)}&select=action,details,created_at,admin_username&order=created_at.desc&limit=10`,
              { headers: svcHeaders }),
          ]);

          const profileData = profileRes.ok ? await profileRes.json().catch(() => []) : [];
          const profile = Array.isArray(profileData) ? profileData[0] || null : null;
          const progress = progressRes;
          const warnings = (warningsRes.ok ? await warningsRes.json().catch(() => []) : [])
            .map((w) => ({ id: w.id, reason: w.reason, created_at: w.created_at, admin_username: w.warned_by || w.admin_username || null }));
          const actions = actionsRes.ok ? await actionsRes.json().catch(() => []) : [];

          if (!profile) return errorResponse('Nutzer nicht gefunden', 404);

          const completedModules = (Array.isArray(progress) ? progress : []).filter(p => p.completed_at).length;
          const startedModules = Array.isArray(progress) ? progress.length : 0;

          return jsonResponse({
            success: true,
            profile,
            progress_summary: {
              started_modules: startedModules,
              completed_modules: completedModules,
              modules: progress,
            },
            warnings: Array.isArray(warnings) ? warnings : [],
            recent_actions: Array.isArray(actions) ? actions : [],
          });
        } catch (e) { return errorResponse(`Detail-Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/push/user ───────────────────────────
      // Sendet Push-Benachrichtigung an einen einzelnen Nutzer.
      // Body: { username?, userId?, title, body, type? }
      if (method === 'POST' && path === '/api/admin/push/user') {
        try {
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          const title = String(body.title || '').trim();
          const msgBody = String(body.body || '').trim();
          if (!title || !msgBody) return errorResponse('title und body pflicht', 400);

          let userId = body.userId;
          if (!userId && body.username) {
            // 2026-06-07: Suche nach Name ODER Benutzername. Reihenfolge:
            //   1) exakter username (case-insensitiv)
            //   2) exakter display_name / full_name (case-insensitiv)
            //   3) Teiltreffer (ilike) ueber username/display_name/full_name
            const q = String(body.username).trim();
            const enc = encodeURIComponent(q);
            const tryFetch = async (filter) => {
              const r = await fetch(
                `${SUPABASE_URL}/rest/v1/profiles?${filter}&select=id,username,display_name,full_name&limit=2`,
                { headers: svcHeaders });
              return r.ok ? (await r.json().catch(() => [])) : [];
            };
            // 1) exakter username
            let rows = await tryFetch(`username=ilike.${enc}`);
            // 2) exakter Name
            if (rows.length === 0) {
              rows = await tryFetch(`or=(display_name.ilike.${enc},full_name.ilike.${enc})`);
            }
            // 3) Teiltreffer
            if (rows.length === 0) {
              const wild = encodeURIComponent(`*${q}*`);
              rows = await tryFetch(`or=(username.ilike.${wild},display_name.ilike.${wild},full_name.ilike.${wild})`);
            }
            if (Array.isArray(rows) && rows.length > 1) {
              // Mehrdeutig -> Kandidaten zurueckmelden statt blind den ersten zu nehmen.
              const names = rows.map(r => r.username || r.display_name || r.full_name).filter(Boolean);
              return errorResponse(
                `Mehrere Treffer fuer "${q}": ${names.join(', ')}. Bitte praezisieren (@Username).`,
                409, 'ambiguous_recipient');
            }
            userId = Array.isArray(rows) && rows.length > 0 ? rows[0].id : null;
          }
          if (!userId) return errorResponse('Nutzer nicht gefunden (weder Name noch Benutzername)', 404);

          const sent = await pushNotif(userId, 'system', title, msgBody,
            { type: 'admin_message', source: 'admin_direct', admin: caller.username });
          if (!sent.inApp && !sent.push) return errorResponse('Die Nachricht ließ sich nicht zustellen. Bitte nochmal versuchen.', 502);
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'direct_push',
            target_id: userId,
            details: { title, body: msgBody, username: body.username || userId },
          });
          return jsonResponse({ success: true, userId });
        } catch (e) { return errorResponse(`Push-User-Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/users/:userId/status ─────────────────
      if (method === 'GET' && path.includes('/status')) {
        try {
          const userId = path.split('/')[4];
          const res = await fetch(`${SUPABASE_URL}/rest/v1/profiles?select=id,username,role,is_banned&id=eq.${userId}&limit=1`, { headers: svcHeaders });
          const data = await res.json().catch(() => []);
          const p = Array.isArray(data) ? data[0] : {};
          return jsonResponse({ success: true, userId, banned: p?.is_banned || false, muted: false, role: p?.role || 'user' });
        } catch (e) { return jsonResponse({ success: true, userId: '', banned: false, muted: false }); }
      }

      // ── POST /api/admin/promote/:world/:userId ──────────────
      // Body kann { role: 'admin'|'root_admin'|'moderator'|'content_editor' }
      // enthalten. Default 'admin'.
      //
      // AUDIT-FIX A2: Privilege-Hierarchie. Nur Root-Admin darf zu Root-
      // Admin oder Admin promoten. Moderator darf hoechstens content_editor
      // oder moderator promoten. Verhindert Self-Escalation.
      if (method === 'POST' && path.includes('/promote')) {
        try {
          const parts = path.split('/');
          const rawUserId = parts[parts.length - 1];
          const userId = await resolveProfileUuid(rawUserId, svcHeaders) ?? rawUserId;
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          const allowed = ['user','moderator','content_editor','admin','root_admin'];
          const targetRole = allowed.includes(body.role) ? body.role : 'admin';

          // Hierarchy-Guard: caller.role muss > targetRole sein.
          // root_admin > admin > moderator/content_editor > user
          const callerLevel = caller.isRootAdmin ? 3 :
                              caller.role === 'admin' ? 2 :
                              (caller.role === 'moderator' || caller.role === 'content_editor') ? 1 : 0;
          const targetLevel = targetRole === 'root_admin' ? 3 :
                              targetRole === 'admin' ? 2 :
                              (targetRole === 'moderator' || targetRole === 'content_editor') ? 1 : 0;
          if (targetLevel >= callerLevel) {
            return errorResponse(
              `Promote zu '${targetRole}' erfordert hoehere Rolle als '${caller.role}'`,
              403, 'insufficient_privilege'
            );
          }

          // AUDIT-FIX B5: Selbst-Promote/Selbst-Demote blockieren
          if (String(userId) === String(caller.userId)) {
            return errorResponse('Selbst-Promotion ist nicht erlaubt', 403);
          }
          const target = await checkOutranks(caller, rawUserId, svcHeaders);
          if (target.error) return errorResponse(target.error.message, target.error.status, 'insufficient_privilege');

          const res = await fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${userId}`, {
            method: 'PATCH', headers: { ...svcHeaders, 'Prefer': 'return=representation' },
            body: JSON.stringify({ role: targetRole }),
          });
          if (res.ok) {
            const friendly = targetRole === 'root_admin' ? 'Root-Admin'
              : targetRole === 'admin' ? 'Admin'
              : targetRole === 'moderator' ? 'Moderator'
              : targetRole === 'content_editor' ? 'Content-Editor'
              : 'User';
            await pushNotif(userId, 'system', `🌟 Neue Rolle: ${friendly}`,
              `Ein Administrator hat dich zu ${friendly} befördert.`,
              { type: 'promoted', new_role: targetRole });
            // AUDIT-FIX B1: Audit-Log (v115: korrektes Schema via logAudit)
            logAudit(svcHeaders, {
              admin_username: caller.username,
              action: 'role_promote',
              target_id: userId,
              details: { new_role: targetRole, caller_role: caller.role },
            });
          }
          return jsonResponse({
            success: res.ok,
            new_role: targetRole,
            message: res.ok ? `User zu ${targetRole} befördert` : 'Fehler beim Befördern',
          });
        } catch (e) { return errorResponse(`Promote-Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/demote/:world/:userId ───────────────
      // Body kann { role: 'user'|'moderator'|... } enthalten. Default 'user'.
      // AUDIT-FIX A2: Hierarchy-Guard. Niemand darf jemanden auf hoeheres
      // oder gleiches Level demoten als er selbst hat.
      if (method === 'POST' && path.includes('/demote')) {
        try {
          const parts = path.split('/');
          const rawUserId = parts[parts.length - 1];
          const userId = await resolveProfileUuid(rawUserId, svcHeaders) ?? rawUserId;
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          const allowed = ['user','moderator','content_editor','admin'];
          const targetRole = allowed.includes(body.role) ? body.role : 'user';

          // Hole aktuelle Rolle des Ziels -- nur jemand mit strikt hoeherer
          // Rolle als das Ziel-Aktuelle darf demoten.
          const tgtRes = await fetch(
            `${SUPABASE_URL}/rest/v1/profiles?id=eq.${userId}&select=role&limit=1`,
            { headers: svcHeaders }
          );
          const tgtRows = tgtRes.ok ? await tgtRes.json().catch(() => []) : [];
          const currentTargetRole = (tgtRows[0]?.role) || 'user';
          const callerLevel = caller.isRootAdmin ? 3 :
                              caller.role === 'admin' ? 2 :
                              (caller.role === 'moderator' || caller.role === 'content_editor') ? 1 : 0;
          const targetCurrentLevel = currentTargetRole === 'root_admin' ? 3 :
                              currentTargetRole === 'admin' ? 2 :
                              (currentTargetRole === 'moderator' || currentTargetRole === 'content_editor') ? 1 : 0;
          if (targetCurrentLevel >= callerLevel) {
            return errorResponse(
              `Demote eines '${currentTargetRole}' erfordert hoehere Rolle als '${caller.role}'`,
              403, 'insufficient_privilege'
            );
          }
          if (String(userId) === String(caller.userId)) {
            return errorResponse('Selbst-Demote ist nicht erlaubt', 403);
          }
          const res = await fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${userId}`, {
            method: 'PATCH', headers: { ...svcHeaders, 'Prefer': 'return=representation' },
            body: JSON.stringify({ role: targetRole }),
          });
          if (res.ok) {
            await pushNotif(userId, 'system', 'ℹ️ Rollenänderung',
              `Deine Rolle wurde auf ${targetRole} angepasst.`,
              { type: 'demoted', new_role: targetRole });
          }
          return jsonResponse({
            success: res.ok,
            new_role: targetRole,
            message: res.ok ? `Auf ${targetRole} degradiert` : 'Fehler beim Degradieren',
          });
        } catch (e) { return errorResponse(`Demote-Fehler: ${e.message}`); }
      }

      // ── DELETE /api/admin/users/:userId  (Hard-Delete, v98) ─────────
      // Loescht profile-Zeile (cascades zu vielen FKs). Bei vorhandener
      // auth.users-Zeile (UUID id) wird zusaetzlich auth.admin.deleteUser
      // via Service-Role aufgerufen. Fuer reine InvisibleAuth-User reicht
      // der profile-DELETE.
      if (method === 'DELETE' && /^\/api\/admin\/users\/[^/]+\/?$/.test(path)) {
        try {
          if (!env.SUPABASE_SERVICE_ROLE_KEY) {
            return errorResponse('SUPABASE_SERVICE_ROLE_KEY fehlt', 503);
          }
          const rawUserId = path.split('/')[4];
          if (!rawUserId) return errorResponse('userId fehlt', 400);
          // Hard delete is final: admins only, and never against an equal or
          // higher role. The check resolves the one profile ID used below.
          if (!caller.isHighPrivilege) {
            return errorResponse('Nur Admins dürfen Konten löschen', 403, 'insufficient_privilege');
          }
          const target = await checkOutranks(caller, rawUserId, svcHeaders);
          if (target.error) return errorResponse(target.error.message, target.error.status, 'insufficient_privilege');
          const userId = target.profileId;
          const delReason = url.searchParams.get('reason') || null;
          // block=0: only remove the account, the person may sign up again.
          const keepOut = url.searchParams.get('block') !== '0';

          // v117: Vor dem Loeschen Identitaet auf die Blacklist (deleted_identities)
          // schreiben -- verhindert Neuanmeldung mit gleichem Username/Name/
          // Geburtsdatum/-ort. Best-effort; blockiert das Loeschen nicht.
          let blProfile = null;
          try {
            const prof = await fetch(
              `${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}` +
                `&select=username,full_name,birth_date,birth_place,legacy_user_id&limit=1`,
              { headers: svcHeaders });
            const profRows = prof.ok ? await prof.json().catch(() => []) : [];
            blProfile = profRows[0] || null;
          } catch (_) {}
          if (blProfile && keepOut) {
            const norm = (s) => String(s || '').trim().toLowerCase() || null;
            const ih = await identityHash({
              username: blProfile.username, fullName: blProfile.full_name,
              birthDate: blProfile.birth_date, birthPlace: blProfile.birth_place,
            });
            fetch(`${SUPABASE_URL}/rest/v1/deleted_identities`, {
              method: 'POST',
              headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
              body: JSON.stringify({
                username_lower: norm(blProfile.username),
                full_name_lower: norm(blProfile.full_name),
                birth_date: blProfile.birth_date || null,
                birth_place_lower: norm(blProfile.birth_place),
                identity_hash: ih,
                original_user_id: blProfile.legacy_user_id || userId,
                deleted_by: caller.username,
                reason: delReason,
                reactivation_status: 'blocked',
              }),
            }).catch(() => {});
          }

          // 1. Profile-Zeile loeschen.
          const delProfile = await fetch(
            `${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}`,
            { method: 'DELETE', headers: svcHeaders },
          );

          // 2. Falls UUID-Form -> auch auth.users loeschen (Service-Role only).
          let authDeleted = false;
          const looksLikeUuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(userId);
          if (looksLikeUuid) {
            try {
              const authRes = await fetch(
                `${SUPABASE_URL}/auth/v1/admin/users/${userId}`,
                { method: 'DELETE', headers: {
                    'apikey': env.SUPABASE_SERVICE_ROLE_KEY,
                    'Authorization': `Bearer ${env.SUPABASE_SERVICE_ROLE_KEY}`,
                  } },
              );
              authDeleted = authRes.ok;
            } catch (_) { /* auth-delete ist best-effort */ }
          }

          // Audit-Log (v115: korrektes Schema via logAudit)
          // AUDIT-FIX B13: Grund aus Query-Param mit ins Audit-Log.
          {
            logAudit(svcHeaders, {
              admin_username: caller.username,
              action: 'user_hard_delete',
              target_id: userId,
              details: {
                auth_deleted: authDeleted,
                looks_like_uuid: looksLikeUuid,
                reason: delReason,
                blacklisted: !!blProfile && keepOut,
              },
            });
          }

          return jsonResponse({
            success: delProfile.ok,
            profile_deleted: delProfile.ok,
            auth_deleted: authDeleted,
            user_id: userId,
          });
        } catch (e) { return errorResponse(`Hard-Delete-Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/users/sync  (v98) ───────────────────────────
      // Synchronisiert Profile-Zeilen mit auth.users. Fuer jeden auth.user
      // ohne profile-Eintrag wird einer angelegt. Antwortet mit Statistik.
      // Ausserdem werden anonyme Sessions (InvisibleAuth-Heartbeats die
      // username + legacy_user_id im Body schicken) in profiles upserted.
      if (method === 'POST' && path === '/api/admin/users/sync') {
        try {
          if (!env.SUPABASE_SERVICE_ROLE_KEY) {
            return errorResponse('SUPABASE_SERVICE_ROLE_KEY fehlt', 503);
          }
          const body = await request.json().catch(() => ({}));
          const extraUsers = Array.isArray(body.users) ? body.users : [];

          // 1. Alle auth.users holen (paginiert via admin API).
          let authUsers = [];
          try {
            const authRes = await fetch(
              `${SUPABASE_URL}/auth/v1/admin/users?page=1&per_page=1000`,
              { headers: {
                  'apikey': env.SUPABASE_SERVICE_ROLE_KEY,
                  'Authorization': `Bearer ${env.SUPABASE_SERVICE_ROLE_KEY}`,
                } },
            );
            if (authRes.ok) {
              const data = await authRes.json().catch(() => ({}));
              authUsers = Array.isArray(data.users) ? data.users : (data || []);
            }
          } catch (_) { /* falls auth-admin fehlt, weiter mit extraUsers */ }

          // 2. Existierende profile-IDs holen.
          const existRes = await fetch(
            `${SUPABASE_URL}/rest/v1/profiles?select=id,legacy_user_id&limit=10000`,
            { headers: svcHeaders },
          );
          const existing = await existRes.json().catch(() => []);
          const existIds = new Set((Array.isArray(existing) ? existing : []).map(p => p.id));
          const existLegacy = new Set(
            (Array.isArray(existing) ? existing : [])
              .map(p => p.legacy_user_id)
              .filter(Boolean),
          );

          // 3. Fehlende Profile fuer auth.users anlegen.
          const toInsert = [];
          for (const u of authUsers) {
            if (!u || !u.id || existIds.has(u.id)) continue;
            const meta = u.user_metadata || {};
            const baseName = meta.username || meta.display_name ||
                (u.email ? u.email.split('@')[0] : null) || `user_${u.id.slice(0, 8)}`;
            toInsert.push({
              id: u.id,
              username: baseName,
              display_name: meta.display_name || baseName,
              role: 'user',
              is_banned: false,
              created_at: u.created_at || new Date().toISOString(),
              last_seen_at: u.last_sign_in_at || null,
            });
          }

          // 4. Zusaetzlich extraUsers (InvisibleAuth aus Client-Sync) upserten.
          for (const u of extraUsers) {
            if (!u || typeof u !== 'object') continue;
            const legacyId = String(u.legacy_user_id || u.user_id || '').trim();
            const username = String(u.username || '').trim();
            if (!legacyId || !username) continue;
            if (existLegacy.has(legacyId)) continue;
            // InvisibleAuth-Profile: id muss UUID sein. Wir koennen entweder
            // eine ableitbare UUID generieren oder Supabase eine geben lassen.
            // Variante: Insert ohne id -> DB generiert gen_random_uuid().
            toInsert.push({
              username,
              display_name: u.display_name || username,
              role: 'user',
              is_banned: false,
              legacy_user_id: legacyId,
              created_at: new Date().toISOString(),
              last_seen_at: u.last_seen_at || new Date().toISOString(),
            });
          }

          let inserted = 0;
          if (toInsert.length > 0) {
            const insRes = await fetch(`${SUPABASE_URL}/rest/v1/profiles`, {
              method: 'POST',
              headers: { ...svcHeaders, 'Prefer': 'return=minimal,resolution=ignore-duplicates' },
              body: JSON.stringify(toInsert),
            });
            if (insRes.ok) inserted = toInsert.length;
          }

          return jsonResponse({
            success: true,
            auth_users_seen: authUsers.length,
            extra_users_seen: extraUsers.length,
            profiles_before: existing.length || 0,
            profiles_inserted: inserted,
          });
        } catch (e) {
          return errorResponse(`Sync-Fehler: ${e.message}`);
        }
      }

      // ── DELETE /api/admin/delete/:world/:userId  (Legacy soft-delete) ──
      // Exact pattern: a loose includes('/delete') also caught
      // DELETE /api/admin/deleted-identities/:id.
      if (method === 'DELETE' && /^\/api\/admin\/delete\/[^/]+\/[^/]+$/.test(path)) {
        try {
          const parts = path.split('/');
          const target = await checkOutranks(caller, parts[parts.length - 1], svcHeaders);
          if (target.error) return errorResponse(target.error.message, target.error.status, 'insufficient_privilege');
          const userId = target.profileId;
          // Soft-delete: mark as banned + set role to deleted
          const res = await fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}`, {
            method: 'PATCH', headers: svcHeaders,
            body: JSON.stringify({ is_banned: true, role: 'user' }),
          });
          return jsonResponse({ success: res.ok, message: res.ok ? 'User gelöscht' : 'Fehler' });
        } catch (e) { return errorResponse(`Delete-Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/users/:userId/ban ───────────────────
      // v98-bugfix: vorher las path.split('/')[5] -> war immer "ban" (action),
      // nicht die userId. Damit PATCH'te der Worker eine nicht existierende
      // Zeile id=eq.ban und Ban schlug silent fehl. Jetzt [4] = userId.
      if (method === 'POST' && path.includes('/users/') && path.endsWith('/ban')) {
        try {
          const rawUserId = path.split('/')[4];
          if (!rawUserId) return errorResponse('userId fehlt', 400);
          const userId = await resolveProfileUuid(rawUserId, svcHeaders) ?? rawUserId;

          // AUDIT-FIX B14: Rate-Limit -- 30 Bans/min/Admin reicht fuer
          // legitime Bedienung, blockiert Spray-Ban-Attacken.
          const rl = await checkAdminRateLimit(env, caller.userId, 'ban', { perMinute: 30 });
          if (!rl.ok) {
            return errorResponse(
              `Rate-Limit erreicht (${rl.count}/${rl.limit} Bans pro Minute). Bitte warte eine Minute.`,
              429, 'rate_limited'
            );
          }

          // AUDIT-FIX B5: Self-Ban-Guard
          if (String(userId) === String(caller.userId)) {
            return errorResponse('Selbst-Ban ist nicht erlaubt', 403);
          }

          // AUDIT-FIX A2: Hierarchie -- niemand kann jemanden mit hoeherer
          // oder gleicher Rolle bannen.
          const tgtRes = await fetch(
            `${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}&select=role,username,is_banned&limit=1`,
            { headers: svcHeaders }
          );
          const tgtRows = tgtRes.ok ? await tgtRes.json().catch(() => []) : [];
          if (tgtRows.length === 0) return errorResponse('User nicht gefunden', 404);
          const targetCurrentRole = tgtRows[0]?.role || 'user';
          const callerLevel = caller.isRootAdmin ? 3 :
                              caller.role === 'admin' ? 2 :
                              (caller.role === 'moderator' || caller.role === 'content_editor') ? 1 : 0;
          const targetLevel = targetCurrentRole === 'root_admin' ? 3 :
                              targetCurrentRole === 'admin' ? 2 :
                              (targetCurrentRole === 'moderator' || targetCurrentRole === 'content_editor') ? 1 : 0;
          if (targetLevel >= callerLevel) {
            return errorResponse(
              `Kann '${targetCurrentRole}' nicht bannen (deine Rolle: '${caller.role}')`,
              403, 'insufficient_privilege'
            );
          }

          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}`,
            {
              method: 'PATCH',
              headers: { ...svcHeaders, 'Prefer': 'return=representation' },
              body: JSON.stringify({ is_banned: true }),
            },
          );
          if (!res.ok) {
            const t = await res.text().catch(() => '');
            return errorResponse(`Ban-Fehler: ${res.status} ${t.slice(0, 200)}`);
          }
          const updated = await res.json().catch(() => []);
          if (!Array.isArray(updated) || updated.length === 0) {
            return errorResponse('User nicht gefunden', 404);
          }

          // AUDIT-FIX A6: Spiegel-Eintrag in admin_bans (v103-Tabelle) damit
          // Client-App und Worker dasselbe Ban-System nutzen. Best-effort.
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          const reason = String(body?.reason || 'Admin-Ban').slice(0, 500);
          const expiresAt = body?.expires_at || null;
          // v115: kein expires_at -> permanenter Ban. Der Cron-Expiry-Scan
          // hebt nur befristete Bans (is_permanent=false) nach Ablauf auf.
          const isPermanent = !expiresAt;
          // For somebody already banned this sets the new reason and end.
          const dated = await fetch(`${SUPABASE_URL}/rest/v1/admin_bans?on_conflict=user_id`, {
            method: 'POST',
            headers: { ...svcHeaders, 'Prefer': 'resolution=merge-duplicates,return=minimal' },
            body: JSON.stringify({
              user_id: userId,
              username: updated[0]?.username || null,
              banned_by: caller.username,
              reason,
              is_permanent: isPermanent,
              expires_at: expiresAt,
              created_at: new Date().toISOString(),
            }),
          }).then((r) => r.ok, () => false);
          if (!dated) {
            return errorResponse('Die Person ist gesperrt, aber Grund und Dauer ließen sich nicht speichern. Bitte nochmal sperren.', 502);
          }

          await pushNotif(userId, 'system', '🚫 Konto gesperrt',
            `Dein Konto wurde gesperrt. Grund: ${reason}`,
            { type: 'banned', reason });

          // AUDIT-FIX B1: Audit-Log (v115: korrektes Schema via logAudit)
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'ban',
            target_id: userId,
            target_username: updated[0]?.username || null,
            details: { reason, expires_at: expiresAt },
            undo_payload: { action: 'unban', user_id: userId },
          });
          return jsonResponse({ success: true, action: 'banned', user_id: userId });
        } catch (e) { return errorResponse(`Ban-Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/users/:userId/unban ─────────────────
      if (method === 'POST' && path.includes('/users/') && path.endsWith('/unban')) {
        try {
          const rawUserId = path.split('/')[4];
          if (!rawUserId) return errorResponse('userId fehlt', 400);
          // Only for people of a lower rank, as for the ban itself.
          const target = await checkOutranks(caller, rawUserId, svcHeaders);
          if (target.error) return errorResponse(target.error.message, target.error.status, 'insufficient_privilege');
          const userId = target.profileId;
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}`,
            {
              method: 'PATCH',
              headers: { ...svcHeaders, 'Prefer': 'return=representation' },
              body: JSON.stringify({ is_banned: false }),
            },
          );
          if (!res.ok) {
            const t = await res.text().catch(() => '');
            return errorResponse(`Unban-Fehler: ${res.status} ${t.slice(0, 200)}`);
          }
          const updated = await res.json().catch(() => []);
          if (!Array.isArray(updated) || updated.length === 0) {
            return errorResponse('User nicht gefunden', 404);
          }

          // AUDIT-FIX A6: Ban auch in admin_bans entfernen.
          // A full block set with "Bereiche sperren" ends as well.
          await Promise.all(['admin_bans?', 'user_restrictions?scope=eq.all&'].map((t) =>
            fetch(`${SUPABASE_URL}/rest/v1/${t}user_id=eq.${encodeURIComponent(userId)}`, {
              method: 'DELETE',
              headers: svcHeaders,
            }).catch(() => {})));

          await pushNotif(userId, 'system', '✅ Sperre aufgehoben',
            'Deine Kontosperre wurde von einem Administrator aufgehoben.',
            { type: 'unbanned' });
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'unban',
            target_id: userId,
            target_username: updated[0]?.username || null,
          });
          return jsonResponse({ success: true, action: 'unbanned', user_id: userId });
        } catch (e) { return errorResponse(`Unban-Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/users/:userId/mute ──────────────────
      // AUDIT-FIX B2: war ein No-Op-Stub (return success). Jetzt persistent
      // in admin_mutes via v106-Migration. Body: { reason?, duration_h? }
      if (method === 'POST' && path.includes('/mute') && !path.includes('/unmute')) {
        try {
          const rawUserId = await personId(env, url, path.split('/')[4]);
          if (!rawUserId) return errorResponse('userId fehlt', 400);
          const target = await checkOutranks(caller, rawUserId, svcHeaders);
          if (target.error) return errorResponse(target.error.message, target.error.status, 'insufficient_privilege');
          const userId = target.profileId;
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          const reason = String(body?.reason || 'Chat-Mute').slice(0, 500);
          const durationH = Math.max(1, Math.min(8760, Number(body?.duration_h) || 24));
          const expiresAt = new Date(Date.now() + durationH * 3600 * 1000).toISOString();

          // The chat reads profiles.muted_until; without it the mute had no effect.
          const muteRes = await fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}`, {
            method: 'PATCH',
            headers: { ...svcHeaders, 'Prefer': 'return=representation' },
            body: JSON.stringify({ muted_until: expiresAt }),
          }).catch(() => null);
          const muted = muteRes && muteRes.ok ? await muteRes.json().catch(() => []) : null;
          if (!muted) return errorResponse('Stummschalten hat nicht geklappt.', 502);
          if (muted.length === 0) return errorResponse('User nicht gefunden', 404);

          await fetch(`${SUPABASE_URL}/rest/v1/admin_mutes`, {
            method: 'POST',
            headers: { ...svcHeaders, 'Prefer': 'resolution=merge-duplicates,return=minimal' },
            body: JSON.stringify({
              user_id: userId,
              muted_by: caller.userId,
              reason,
              expires_at: expiresAt,
              created_at: new Date().toISOString(),
            }),
          }).catch(() => {});

          await pushNotif(userId, 'system', '🔇 Stummgeschaltet',
            `Du wurdest für ${durationH} Stunden stummgeschaltet. Grund: ${reason}`,
            { type: 'muted', reason, expires_at: expiresAt });

          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'mute',
            target_id: userId,
            target_username: muted[0]?.username || null,
            details: { reason, duration_h: durationH, expires_at: expiresAt },
            undo_payload: { action: 'temp_unmute', user_id: userId },
          });

          return jsonResponse({ success: true, action: 'muted', user_id: userId, expires_at: expiresAt });
        } catch (e) { return errorResponse(`Mute-Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/users/:userId/unmute ────────────────
      if (method === 'POST' && path.includes('/unmute')) {
        try {
          const rawUserId = path.split('/')[4];
          if (!rawUserId) return errorResponse('userId fehlt', 400);
          const target = await checkOutranks(caller, rawUserId, svcHeaders);
          if (target.error) return errorResponse(target.error.message, target.error.status, 'insufficient_privilege');
          const userId = target.profileId;
          if (!await endAreaBlock(svcHeaders, userId, 'chat')) return errorResponse('Stummschaltung aufheben hat nicht geklappt.', 502);
          const unmuteRes = await fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}`, {
            method: 'PATCH',
            headers: svcHeaders,
            body: JSON.stringify({ muted_until: null }),
          }).catch(() => null);
          if (!unmuteRes || !unmuteRes.ok) return errorResponse('Stummschaltung aufheben hat nicht geklappt.', 502);
          await fetch(`${SUPABASE_URL}/rest/v1/admin_mutes?user_id=eq.${encodeURIComponent(userId)}`, {
            method: 'DELETE',
            headers: svcHeaders,
          }).catch(() => {});

          await pushNotif(userId, 'system', '🔊 Stummschaltung aufgehoben',
            'Du kannst wieder im Chat schreiben.',
            { type: 'unmuted' });

          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'unmute',
            target_id: userId,
          });

          return jsonResponse({ success: true, action: 'unmuted', user_id: userId });
        } catch (e) { return errorResponse(`Unmute-Fehler: ${e.message}`); }
      }
    return NO_MATCH;
}
