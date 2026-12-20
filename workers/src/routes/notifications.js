import { findBlacklistedIdentity, getActiveRestrictionScopes, notifyAdmins, resolveProfileUuid } from '../lib/admin-helpers.js';
import { actorIds, allowed, clampInt, requireActor, resolveActor } from '../lib/actor.js';
import { rateLimitKey } from '../../media.mjs';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleNotificationRoutes(request, env, ctx, url, path, method) {

    // ════════════════════════════════════════════════════════════════
    // v117: Oeffentliche User-Endpoints (Notification-Loeschen + Antraege).
    // Kein Admin-Gate. InvisibleAuth-tauglich: userId kann UUID oder
    // legacy user_<ts> sein. Schreiben via service_role (RLS-Bypass), aber
    // streng auf die mitgelieferte Identitaet beschraenkt.
    // ════════════════════════════════════════════════════════════════
    if (path.startsWith('/api/notifications') || path.startsWith('/api/account/')) {
      const pubKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY || '';
      const pubHeaders = {
        'Content-Type': 'application/json',
        'apikey': pubKey,
        'Authorization': `Bearer ${pubKey}`,
      };

      // The notifications of the verified caller: stored under the profile id,
      // the token subject or the legacy id bound to the profile. A userId in
      // the query or body is ignored.
      const mineFilter = (actor) => {
        const ors = actorIds(actor).map((id) => `user_id.eq.${id}`);
        const legacy = actor.profile?.legacy_user_id;
        if (legacy) ors.push(`legacy_user_id.eq.${encodeURIComponent(JSON.stringify(String(legacy)))}`);
        return `or=(${ors.join(',')})`;
      };
      const handled = (method === 'DELETE' && /^\/api\/notifications\/[^/]+\/?$/.test(path)) ||
        (method === 'GET' && path === '/api/notifications') ||
        (method === 'POST' && path === '/api/notifications/mark-read');
      let actor = null;
      if (handled) {
        actor = await resolveActor(request, env);
        if (!actor) return errorResponse('Bitte melde dich neu an, dann siehst du deine Mitteilungen.', 401, 'auth_required');
      }

      // ── DELETE /api/notifications/all  (alle loeschen) ──────
      if (method === 'DELETE' && path === '/api/notifications/all') {
        const r = await fetch(`${SUPABASE_URL}/rest/v1/notifications?${mineFilter(actor)}`,
          { method: 'DELETE', headers: { ...pubHeaders, 'Prefer': 'return=minimal' } }).catch(() => null);
        return jsonResponse({ success: !!r?.ok });
      }

      // ── DELETE /api/notifications/:id  (eine loeschen) ──────
      if (method === 'DELETE' && /^\/api\/notifications\/[^/]+\/?$/.test(path) &&
          path !== '/api/notifications/mark-read') {
        const id = path.split('/')[3];
        if (!id) return errorResponse('id fehlt', 400);
        // Only deleted when it belongs to the caller.
        const res = await fetch(
          `${SUPABASE_URL}/rest/v1/notifications?id=eq.${encodeURIComponent(id)}&${mineFilter(actor)}`,
          { method: 'DELETE', headers: { ...pubHeaders, 'Prefer': 'return=minimal' } });
        return jsonResponse({ success: res.ok });
      }

      // ── GET /api/notifications?unreadOnly=&limit= ───────────
      if (method === 'GET' && path === '/api/notifications') {
        const unreadOnly = url.searchParams.get('unreadOnly') === 'true';
        const limit = clampInt(url.searchParams.get('limit'), 100, 1, 200);
        let q = `${SUPABASE_URL}/rest/v1/notifications?${mineFilter(actor)}&order=created_at.desc&limit=${limit}`;
        if (unreadOnly) q += `&and=(or(is_read.is.false,is_read.is.null))`;
        const r = await fetch(q, { headers: pubHeaders });
        const rows = r.ok ? await r.json().catch(() => []) : [];
        return jsonResponse({
          success: r.ok,
          notifications: Array.isArray(rows) ? rows : [],
        });
      }

      // ── POST /api/notifications/mark-read  { id? } ───────────
      // id gesetzt -> diese eine; sonst ALLE ungelesenen des Users.
      if (method === 'POST' && path === '/api/notifications/mark-read') {
        const body = await request.json().catch(() => ({}));
        const patch = { is_read: true, read_at: new Date().toISOString() };
        let target = `${SUPABASE_URL}/rest/v1/notifications?${mineFilter(actor)}`;
        if (body?.id) {
          target += `&id=eq.${encodeURIComponent(body.id)}`;
        } else {
          target += `&and=(or(is_read.is.false,is_read.is.null))`;
        }
        const r = await fetch(target, {
          method: 'PATCH',
          headers: { ...pubHeaders, 'Prefer': 'return=minimal' },
          body: JSON.stringify(patch),
        });
        return jsonResponse({ success: r.ok });
      }

      // ── GET /api/account/identity-lookup ────────────────────────────
      // Auto-Fill: findet zu Vor+Nachname den bereits hinterlegten Username.
      // Zusaetzlich Blacklist-Vorabpruefung fuer die Registrierung.
      // Query: firstName, lastName [, username, birthDate, birthPlace]
      if (method === 'GET' && path === '/api/account/identity-lookup') {
        const ip = request.headers.get('CF-Connecting-IP') || 'unknown';
        if (!(await allowed(env.IDENTITY_LOOKUP_LIMITER, `idl:${rateLimitKey(ip)}`))) {
          return errorResponse('Zu viele Anfragen. Bitte kurz warten.', 429);
        }
        const firstName = (url.searchParams.get('firstName') || '').trim().slice(0, 80);
        const lastName = (url.searchParams.get('lastName') || '').trim().slice(0, 80);
        const username = (url.searchParams.get('username') || '').trim().slice(0, 40);
        const birthDate = (url.searchParams.get('birthDate') || '').trim().slice(0, 20);
        const birthPlace = (url.searchParams.get('birthPlace') || '').trim().slice(0, 120);
        const fullName = [firstName, lastName].filter(Boolean).join(' ').trim();

        // Only says whether these details belong to a deleted account. It no
        // longer tells which name or world belongs to a real name.
        let blacklisted = false;
        let reactivationStatus = null;
        if (fullName.length >= 3 || username.length >= 3) {
          const hit = await findBlacklistedIdentity(pubHeaders, {
            username, fullName, birthDate, birthPlace,
          });
          if (hit) {
            blacklisted = true;
            reactivationStatus = hit.reactivation_status || 'blocked';
          }
        }

        return jsonResponse({
          success: true,
          matched_username: null,
          matched_world: null,
          blacklisted,
          reactivation_status: reactivationStatus,
        });
      }

      // ── GET /api/account/restrictions?userId=X  (eigene Sperren) ─────
      if (method === 'GET' && path === '/api/account/restrictions') {
        const uid = url.searchParams.get('userId');
        const uname = url.searchParams.get('username');
        if (!uid && !uname) return jsonResponse({ success: true, restrictions: [] });
        const resolved = uid ? (await resolveProfileUuid(uid, pubHeaders) ?? uid) : null;
        const scopeSet = new Set(await getActiveRestrictionScopes(pubHeaders, { userId: resolved, username: uname, hideShadowFlag: true }));
        // The signed-in profile counts as well (an older profile may be bound to it).
        const me = await resolveActor(request, env);
        if (me) {
          for (const s of await getActiveRestrictionScopes(pubHeaders, { userId: me.profileId || me.uid, username: me.username, hideShadowFlag: true })) scopeSet.add(s);
        }
        const scopes = [...scopeSet];
        // Detail-Zeilen (Grund + Ablauf) fuer die Anzeige.
        const ors = [];
        const quoted = (v) => encodeURIComponent(JSON.stringify(String(v)));
        for (const id of new Set([resolved, me?.profileId].filter(Boolean))) ors.push(`user_id.eq.${quoted(id)}`);
        for (const n of new Set([uname, me?.username].filter(Boolean))) ors.push(`username.eq.${quoted(n)}`);
        let rows = [];
        if (ors.length) {
          const nowIso = new Date().toISOString();
          const r = await fetch(
            `${SUPABASE_URL}/rest/v1/user_restrictions?or=(${ors.join(',')})` +
              `&or=(is_permanent.eq.true,expires_at.is.null,expires_at.gt.${nowIso})` +
              `&select=scope,reason,is_permanent,expires_at,created_at`,
            { headers: pubHeaders });
          rows = r.ok ? await r.json().catch(() => []) : [];
          rows = (Array.isArray(rows) ? rows : []).filter((row) => row.scope !== 'shadow_mute');
        }
        return jsonResponse({ success: true, scopes, restrictions: rows });
      }

      // ── POST /api/account/reactivation-request ──────────────────────
      // Body: { username, full_name?, birth_date?, birth_place?, message? }
      if (method === 'POST' && path === '/api/account/reactivation-request') {
        let body = {};
        try { body = await request.json(); } catch (_) {}
        const username = String(body?.username || '').trim();
        if (!username) return errorResponse('username fehlt', 400);
        // Signed in or not: with a sign-in the answer can reach the person.
        const asker = await resolveActor(request, env);
        const saved = await fetch(`${SUPABASE_URL}/rest/v1/account_requests`, {
          method: 'POST', headers: { ...pubHeaders, 'Prefer': 'return=minimal' },
          body: JSON.stringify({
            type: 'reactivation', username, user_id: asker ? asker.profileId || asker.uid : null,
            full_name: body?.full_name || null, birth_date: body?.birth_date || null,
            birth_place: body?.birth_place || null,
            message: String(body?.message || '').slice(0, 1000), status: 'pending',
          }),
        }).then((r) => r.ok, () => false);
        if (!saved) return errorResponse('Der Antrag ließ sich nicht speichern. Bitte nochmal versuchen.', 502);
        // Blacklist-Eintrag(e) auf 'requested' setzen (sichtbar fuer Admin).
        const unameLower = username.toLowerCase();
        fetch(`${SUPABASE_URL}/rest/v1/deleted_identities?username_lower=eq.${encodeURIComponent(unameLower)}&reactivation_status=eq.blocked`, {
          method: 'PATCH', headers: pubHeaders,
          body: JSON.stringify({ reactivation_status: 'requested' }),
        }).catch(() => {});
        await notifyAdmins(pubHeaders, '🔓 Reaktivierungs-Antrag',
          `${username} moechte das geloeschte Konto reaktivieren.`,
          { type: 'reactivation_request', username });
        return jsonResponse({ success: true });
      }

      // ── POST /api/account/appeal  (Einspruch gegen Sperre) ──────────
      // Body: { userId, username?, scope?, message }
      if (method === 'POST' && path === '/api/account/appeal') {
        let body = {};
        try { body = await request.json(); } catch (_) {}
        const { actor, response } = await requireActor(request, env);
        if (!actor) return response;
        if (body?.scope && !/^[a-z_]{1,30}$/.test(String(body.scope))) return errorResponse('Dieser Bereich ist unbekannt.', 400);
        const userId = actor.profileId || actor.uid;
        const saved = await fetch(`${SUPABASE_URL}/rest/v1/account_requests`, {
          method: 'POST', headers: { ...pubHeaders, 'Prefer': 'return=minimal' },
          body: JSON.stringify({
            type: 'appeal', user_id: userId, username: actor.username,
            restriction_scope: body?.scope || null,
            message: String(body?.message || '').slice(0, 1000), status: 'pending',
          }),
        }).then((r) => r.ok, () => false);
        if (!saved) return errorResponse('Der Einspruch ließ sich nicht speichern. Bitte nochmal versuchen.', 502);
        await notifyAdmins(pubHeaders, '⚖️ Einspruch eingegangen',
          `${actor.username || userId} legt Einspruch gegen eine Sperre ein.`,
          { type: 'appeal_request', user_id: userId });
        return jsonResponse({ success: true });
      }

      // ── POST /api/account/self-delete-request  (Selbst-Loeschung) ───
      // Body: { userId, username?, full_name?, birth_date?, birth_place?, message? }
      if (method === 'POST' && path === '/api/account/self-delete-request') {
        let body = {};
        try { body = await request.json(); } catch (_) {}
        const { actor, response } = await requireActor(request, env);
        if (!actor) return response;
        const userId = actor.profileId || actor.uid;
        const saved = await fetch(`${SUPABASE_URL}/rest/v1/account_requests`, {
          method: 'POST', headers: { ...pubHeaders, 'Prefer': 'return=minimal' },
          body: JSON.stringify({
            type: 'self_deletion', user_id: userId, username: actor.username,
            full_name: body?.full_name || null, birth_date: body?.birth_date || null,
            birth_place: body?.birth_place || null,
            message: String(body?.message || '').slice(0, 1000), status: 'pending',
          }),
        }).then((r) => r.ok, () => false);
        if (!saved) return errorResponse('Der Antrag ließ sich nicht speichern. Bitte nochmal versuchen.', 502);
        await notifyAdmins(pubHeaders, '🗑️ Loeschungs-Antrag',
          `${actor.username || userId} beantragt die Loeschung des eigenen Kontos.`,
          { type: 'self_deletion_request', user_id: userId });
        return jsonResponse({ success: true });
      }
      // Faellt durch zu 404 wenn kein public-Endpoint matched.
    }
    return NO_MATCH;
}
