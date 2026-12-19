import { findBlacklistedIdentity, getActiveRestrictionScopes, notifyAdmins, resolveProfileUuid } from '../lib/admin-helpers.js';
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

      // Helper: notifications-Filter fuer eine (Invisible)Auth-Identitaet.
      const notifIdentityFilter = (uid) => String(uid).startsWith('user_')
        ? `legacy_user_id=eq.${encodeURIComponent(uid)}`
        : `user_id=eq.${encodeURIComponent(uid)}`;

      // ── DELETE /api/notifications/all?userId=X  (alle loeschen) ──────
      if (method === 'DELETE' && path === '/api/notifications/all') {
        const uid = url.searchParams.get('userId');
        if (!uid) return errorResponse('userId fehlt', 400);
        await fetch(`${SUPABASE_URL}/rest/v1/notifications?${notifIdentityFilter(uid)}`,
          { method: 'DELETE', headers: pubHeaders }).catch(() => {});
        return jsonResponse({ success: true });
      }

      // ── DELETE /api/notifications/:id?userId=X  (eine loeschen) ──────
      if (method === 'DELETE' && /^\/api\/notifications\/[^/]+\/?$/.test(path) &&
          path !== '/api/notifications/mark-read') {
        const id = path.split('/')[3];
        const uid = url.searchParams.get('userId');
        if (!id || !uid) return errorResponse('id/userId fehlt', 400);
        // Nur loeschen wenn die Notification der mitgelieferten Identitaet gehoert.
        const res = await fetch(
          `${SUPABASE_URL}/rest/v1/notifications?id=eq.${encodeURIComponent(id)}&${notifIdentityFilter(uid)}`,
          { method: 'DELETE', headers: { ...pubHeaders, 'Prefer': 'return=minimal' } });
        return jsonResponse({ success: res.ok });
      }

      // ── GET /api/notifications?userId=X&unreadOnly=&limit= ───────────
      // Liest die In-App-Notifications via service_role (umgeht RLS).
      // KRITISCH fuer InvisibleAuth-User: die haben kein auth.uid(), koennen
      // die notifications-Tabelle also NICHT direkt via Supabase lesen
      // (RLS-Policy auth.uid()=user_id schlaegt fehl). Der Worker liefert
      // die Daten identitaetsgefiltert (user_id ODER legacy_user_id).
      if (method === 'GET' && path === '/api/notifications') {
        const uid = url.searchParams.get('userId');
        if (!uid) return errorResponse('userId fehlt', 400);
        const unreadOnly = url.searchParams.get('unreadOnly') === 'true';
        const limit = Math.min(
          parseInt(url.searchParams.get('limit') || '100', 10) || 100, 200);
        let q = `${SUPABASE_URL}/rest/v1/notifications?${notifIdentityFilter(uid)}&order=created_at.desc&limit=${limit}`;
        if (unreadOnly) q += `&or=(is_read.is.false,is_read.is.null)`;
        const r = await fetch(q, { headers: pubHeaders });
        const rows = r.ok ? await r.json().catch(() => []) : [];
        return jsonResponse({
          success: true,
          notifications: Array.isArray(rows) ? rows : [],
        });
      }

      // ── POST /api/notifications/mark-read  { userId, id? } ───────────
      // id gesetzt -> diese eine; sonst ALLE ungelesenen des Users.
      // Setzt beide Gelesen-Spalten (is_read + read_at) konsistent.
      if (method === 'POST' && path === '/api/notifications/mark-read') {
        const body = await request.json().catch(() => ({}));
        const uid = body.userId;
        if (!uid) return errorResponse('userId fehlt', 400);
        const patch = { is_read: true, read_at: new Date().toISOString() };
        let target = `${SUPABASE_URL}/rest/v1/notifications?${notifIdentityFilter(uid)}`;
        if (body.id) {
          target += `&id=eq.${encodeURIComponent(body.id)}`;
        } else {
          target += `&or=(is_read.is.false,is_read.is.null)`;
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
        const firstName = (url.searchParams.get('firstName') || '').trim();
        const lastName = (url.searchParams.get('lastName') || '').trim();
        const username = (url.searchParams.get('username') || '').trim();
        const birthDate = (url.searchParams.get('birthDate') || '').trim();
        const birthPlace = (url.searchParams.get('birthPlace') || '').trim();
        const fullName = [firstName, lastName].filter(Boolean).join(' ').trim();

        let matchedUsername = null;
        let matchedWorld = null;
        if (fullName.length >= 3) {
          try {
            // Case-insensitive Exakt-Match auf full_name.
            const r = await fetch(
              `${SUPABASE_URL}/rest/v1/profiles?full_name=ilike.${encodeURIComponent(fullName)}` +
                `&select=username,world&limit=1`,
              { headers: pubHeaders });
            if (r.ok) {
              const rows = await r.json().catch(() => []);
              if (Array.isArray(rows) && rows.length > 0) {
                matchedUsername = rows[0].username || null;
                matchedWorld = rows[0].world || null;
              }
            }
          } catch (_) {}
        }

        // Blacklist-Check (geloeschte Identitaet).
        let blacklisted = false;
        let reactivationStatus = null;
        if (fullName.length >= 3 || username.length >= 3) {
          const hit = await findBlacklistedIdentity(pubHeaders, {
            username: username || matchedUsername,
            fullName, birthDate, birthPlace,
          });
          if (hit) {
            blacklisted = true;
            reactivationStatus = hit.reactivation_status || 'blocked';
          }
        }

        return jsonResponse({
          success: true,
          matched_username: matchedUsername,
          matched_world: matchedWorld,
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
        const scopes = await getActiveRestrictionScopes(pubHeaders, { userId: resolved, username: uname, hideShadowFlag: true });
        // Detail-Zeilen (Grund + Ablauf) fuer die Anzeige.
        const ors = [];
        if (resolved) ors.push(`user_id.eq.${encodeURIComponent(resolved)}`);
        if (uname) ors.push(`username.eq.${encodeURIComponent(uname)}`);
        let rows = [];
        if (ors.length) {
          const nowIso = new Date().toISOString();
          const r = await fetch(
            `${SUPABASE_URL}/rest/v1/user_restrictions?or=(${ors.join(',')})` +
              `&or=(is_permanent.eq.true,expires_at.is.null,expires_at.gt.${nowIso})` +
              `&select=scope,reason,is_permanent,expires_at,created_at`,
            { headers: pubHeaders });
          rows = r.ok ? await r.json().catch(() => []) : [];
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
        await fetch(`${SUPABASE_URL}/rest/v1/account_requests`, {
          method: 'POST', headers: { ...pubHeaders, 'Prefer': 'return=minimal' },
          body: JSON.stringify({
            type: 'reactivation', username,
            full_name: body?.full_name || null, birth_date: body?.birth_date || null,
            birth_place: body?.birth_place || null,
            message: String(body?.message || '').slice(0, 1000), status: 'pending',
          }),
        }).catch(() => {});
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
        const userId = String(body?.userId || '').trim();
        if (!userId) return errorResponse('userId fehlt', 400);
        await fetch(`${SUPABASE_URL}/rest/v1/account_requests`, {
          method: 'POST', headers: { ...pubHeaders, 'Prefer': 'return=minimal' },
          body: JSON.stringify({
            type: 'appeal', user_id: userId, username: body?.username || null,
            restriction_scope: body?.scope || null,
            message: String(body?.message || '').slice(0, 1000), status: 'pending',
          }),
        }).catch(() => {});
        await notifyAdmins(pubHeaders, '⚖️ Einspruch eingegangen',
          `${body?.username || userId} legt Einspruch gegen eine Sperre ein.`,
          { type: 'appeal_request', user_id: userId });
        return jsonResponse({ success: true });
      }

      // ── POST /api/account/self-delete-request  (Selbst-Loeschung) ───
      // Body: { userId, username?, full_name?, birth_date?, birth_place?, message? }
      if (method === 'POST' && path === '/api/account/self-delete-request') {
        let body = {};
        try { body = await request.json(); } catch (_) {}
        const userId = String(body?.userId || '').trim();
        if (!userId) return errorResponse('userId fehlt', 400);
        await fetch(`${SUPABASE_URL}/rest/v1/account_requests`, {
          method: 'POST', headers: { ...pubHeaders, 'Prefer': 'return=minimal' },
          body: JSON.stringify({
            type: 'self_deletion', user_id: userId, username: body?.username || null,
            full_name: body?.full_name || null, birth_date: body?.birth_date || null,
            birth_place: body?.birth_place || null,
            message: String(body?.message || '').slice(0, 1000), status: 'pending',
          }),
        }).catch(() => {});
        await notifyAdmins(pubHeaders, '🗑️ Loeschungs-Antrag',
          `${body?.username || userId} beantragt die Loeschung des eigenen Kontos.`,
          { type: 'self_deletion_request', user_id: userId });
        return jsonResponse({ success: true });
      }
      // Faellt durch zu 404 wenn kein public-Endpoint matched.
    }
    return NO_MATCH;
}
