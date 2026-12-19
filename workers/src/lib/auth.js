import { SUPABASE_URL, errorResponse } from './http.js';


// ══════════════════════════════════════════════════════════════════════════
// ADMIN-AUTH-HELPER (v106 -- Audit-Fix A1/A2/A4)
// ══════════════════════════════════════════════════════════════════════════
//
// Vorher: /api/admin/* + /api/push/(broadcast|send-*) akzeptierten body.admin
// als Klartext-Username und vertrauten dem -- Jeder konnte bannen/promoten/
// XP-vergeben/Massen-Spam senden indem er body.admin='Weltenbibliothek'
// schickte. Auth-Bypass.
//
// Jetzt: Caller muss sich mit X-Admin-Username + X-Admin-Token authen-
// tifizieren. Token = HMAC-SHA256(username, env.ADMIN_AUTH_SECRET).
// Server validiert (a) Token-Korrektheit (b) Rolle aus profiles.role.
// Bei kompromittiertem Geraet wird der User serverseitig automatisch
// blockiert wenn profiles.role auf 'user' zurueckgesetzt wird -- der
// Token allein reicht NICHT.
//
// Tokens werden client-seitig in AdminAuthService aus dem AdminStateNotifier
// gepullt und in allen Worker-Calls als Header mitgegeben.

export const ADMIN_ROLES = new Set(['root_admin', 'admin', 'moderator', 'content_editor']);
export const HIGH_PRIVILEGE = new Set(['root_admin', 'admin']);
export const SUPER_PRIVILEGE = new Set(['root_admin']);

export async function _hmacSha256Hex(secret, message) {
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey(
    'raw', enc.encode(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false, ['sign']
  );
  const sig = await crypto.subtle.sign('HMAC', key, enc.encode(message));
  return [...new Uint8Array(sig)]
    .map(b => b.toString(16).padStart(2, '0')).join('');
}

// v124: Pseudonymer Geraete/IP-Fingerprint fuer Multi-Account-Erkennung.
// Schreibt KEINE Klartext-IP -- nur HMAC-Hash mit ADMIN_AUTH_SECRET.
// Fire-and-forget: Fehler werden geschluckt, damit die eigentliche Aktion
// (Activity-Log etc.) nie blockiert. Retention 90 Tage via Cron.
export async function recordProfileSession(profileId, request, env, svcHeaders) {
  if (!profileId) return;
  try {
    const ip = request.headers.get('CF-Connecting-IP') || 'unknown';
    const ua = request.headers.get('User-Agent') || 'unknown';
    const secret = env.ADMIN_AUTH_SECRET ||
        env.SUPABASE_SERVICE_ROLE_KEY || 'fallback-do-not-use';
    const ipHash = await _hmacSha256Hex(secret, `ip:${ip}`);
    const uaHash = await _hmacSha256Hex(secret, `ua:${ua}`);
    await fetch(
      `${SUPABASE_URL}/rest/v1/profile_sessions?on_conflict=profile_id,ip_hash,ua_hash`,
      {
        method: 'POST',
        headers: {
          ...svcHeaders,
          'Prefer': 'resolution=merge-duplicates,return=minimal',
        },
        body: JSON.stringify({
          profile_id: String(profileId),
          ip_hash: ipHash,
          ua_hash: uaHash,
          last_seen: new Date().toISOString(),
        }),
      },
    );
  } catch (_) {
    /* fire-and-forget -- session tracking ist best-effort */
  }
}

// base64url -> Uint8Array (JWT segments use URL-safe base64 without padding).
export function _b64urlToBytes(s) {
  s = s.replace(/-/g, '+').replace(/_/g, '/');
  const pad = s.length % 4;
  if (pad) s += '='.repeat(4 - pad);
  const bin = atob(s);
  const bytes = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
  return bytes;
}

// base64url segment -> parsed JSON (JWT header/payload). Wirft nie.
export function _b64urlToJson(seg) {
  try {
    return JSON.parse(new TextDecoder().decode(_b64urlToBytes(seg)));
  } catch (_) {
    return null;
  }
}

// In-memory JWKS cache (per Worker-Isolate). Supabase rotiert die ECC-Signier-
// schluessel selten; 1h TTL haelt Netzwerk-Calls minimal ohne Stale-Risiko.
export let _jwksCache = { keys: null, exp: 0 };

/**
 * Laedt die oeffentlichen JWT-Signier-Schluessel (JWKS) des Supabase-Projekts.
 * Diese sind oeffentlich -- es ist KEIN Secret noetig. Ergebnis wird gecacht.
 * @returns {Promise<Array|null>} Array von JWKs oder null bei Fehler.
 */
export async function _getSupabaseJwks() {
  const now = Date.now();
  if (_jwksCache.keys && now < _jwksCache.exp) return _jwksCache.keys;
  try {
    const resp = await fetch(
      `${SUPABASE_URL}/auth/v1/.well-known/jwks.json`,
      { cf: { cacheTtl: 3600, cacheEverything: true } }
    );
    if (!resp.ok) return _jwksCache.keys; // alten Cache behalten falls vorhanden
    const data = await resp.json();
    const keys = Array.isArray(data && data.keys) ? data.keys : [];
    if (keys.length) {
      _jwksCache = { keys, exp: now + 3600 * 1000 };
    }
    return keys.length ? keys : _jwksCache.keys;
  } catch (_) {
    return _jwksCache.keys;
  }
}

/**
 * AUTH-REFACTOR Phase 2 (additiv, NICHT erzwingend):
 * Verifiziert ein Supabase Anon-JWT LOKAL und liefert den dekodierten Payload
 * ({ sub, role, exp, ... }). sub ist die kanonische auth.uid().
 *
 * Unterstuetzt beide Signatur-Verfahren:
 *  - ES256 (ECC P-256): aktueller Supabase-Signier-Schluessel. Verifikation
 *    via oeffentlichem JWKS -- KEIN Secret noetig.
 *  - HS256: alter Legacy-Schluessel (nur fuer noch gueltige Alt-Tokens).
 *    Fallback gegen SUPABASE_JWT_SECRET, nur falls gesetzt.
 *
 * Gibt null zurueck wenn: kein X-Supabase-Token Header, falsches Format,
 * unbekannter Algorithmus, ungueltige Signatur oder abgelaufen. In Phase 2
 * (Vorbereitung) wird das Ergebnis nur geloggt -- spaeter gated es
 * user-scoped Endpoints gegen Impersonation.
 */
/**
 * The Supabase access token of a request. The app sends it as
 * X-Supabase-Token; older chat calls used X-Supabase-Auth ("Bearer <jwt>").
 * Authorization is used only when it carries a JWT (the app also sends a
 * plain API token there).
 */
export function supabaseTokenOf(request) {
  const strip = (v) => String(v || '').trim().replace(/^Bearer\s+/i, '').trim();
  const looksJwt = (v) => /^[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+$/.test(v);
  for (const name of ['X-Supabase-Token', 'X-Supabase-Auth', 'Authorization']) {
    const v = strip(request.headers.get(name));
    if (v && looksJwt(v)) return v;
  }
  return '';
}

export async function verifyAnonJwt(request, env) {
  const token = supabaseTokenOf(request);
  if (!token) return null;
  const parts = token.split('.');
  if (parts.length !== 3) return null;
  const header = _b64urlToJson(parts[0]);
  if (!header) return null;
  const signingInput = new TextEncoder().encode(`${parts[0]}.${parts[1]}`);
  const sig = _b64urlToBytes(parts[2]);
  try {
    let ok = false;
    if (header.alg === 'ES256') {
      // Asymmetrisch: oeffentlichen Schluessel per kid aus JWKS waehlen.
      const keys = await _getSupabaseJwks();
      if (!keys || !keys.length) return null;
      const jwk = keys.find(k => k.kid === header.kid) || keys[0];
      if (!jwk) return null;
      const key = await crypto.subtle.importKey(
        'jwk', jwk,
        { name: 'ECDSA', namedCurve: 'P-256' },
        false, ['verify']
      );
      ok = await crypto.subtle.verify(
        { name: 'ECDSA', hash: 'SHA-256' }, key, sig, signingInput
      );
    } else if (header.alg === 'HS256') {
      // Legacy symmetrisch: nur moeglich wenn Secret gesetzt ist.
      const secret = env.SUPABASE_JWT_SECRET || '';
      if (!secret) return null;
      const key = await crypto.subtle.importKey(
        'raw', new TextEncoder().encode(secret),
        { name: 'HMAC', hash: 'SHA-256' },
        false, ['verify']
      );
      ok = await crypto.subtle.verify('HMAC', key, sig, signingInput);
    } else {
      return null; // unbekannter Algorithmus
    }
    if (!ok) return null;
    const payload = _b64urlToJson(parts[1]);
    if (!payload) return null;
    if (payload.exp && Date.now() / 1000 > payload.exp) return null;
    return payload;
  } catch (_) {
    return null;
  }
}

/**
 * AUTH-REFACTOR Phase 2 telemetry: vergleicht die client-behauptete Identitaet
 * (X-User-ID) gegen den verifizierten JWT-sub und LOGGT einen Mismatch.
 * Erzwingt nichts (kein 403) -- dient nur dazu, vor der Umstellung auf
 * Enforcement zu messen wie oft echte vs. gefaelschte Identitaeten auftreten.
 * Best-effort, niemals werfen.
 */
export async function logIdentityTelemetry(request, env) {
  try {
    const payload = await verifyAnonJwt(request, env);
    if (!payload) return; // kein/ungueltiges JWT -> Legacy-Pfad, nichts zu tun.
    const sub = String(payload.sub || '');
    const claimed = (request.headers.get('X-User-ID') || '').trim();
    const looksUuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(claimed);
    // Nur loggen wenn claimed AUCH wie eine UUID aussieht und abweicht --
    // legacy 'user_<ts>'-IDs weichen erwartungsgemaess ab und sind kein Angriff.
    if (looksUuid && sub && claimed && claimed !== sub) {
      console.warn(`[auth-phase2] identity mismatch: claimed=${claimed} jwt.sub=${sub} path=${new URL(request.url).pathname}`);
    }
  } catch (_) { /* best-effort */ }
}

/**
 * Validiert dass der Caller ein Admin ist und liefert seinen profiles-Eintrag.
 *
 * @returns {Object|null} {userId, username, role, isAdmin, isRootAdmin,
 *                         isHighPrivilege} oder null bei Fehler.
 *
 * Header-Schema:
 *   X-Admin-Username: <username>
 *   X-Admin-Token:    <HMAC-SHA256(username, ADMIN_AUTH_SECRET)>
 *
 * Bei fehlendem ADMIN_AUTH_SECRET (z.B. lokales Dev ohne secret) wird
 * ein Warn-Log produziert UND der Caller wird zurueckgewiesen --
 * niemals fail-open im Production-Worker.
 */
export async function verifyAdminCaller(request, env) {
  const username = (request.headers.get('X-Admin-Username') || '').trim();
  const token = (request.headers.get('X-Admin-Token') || '').trim();
  if (!username || !token) return null;

  const secret = env.ADMIN_AUTH_SECRET || '';
  if (!secret) {
    console.warn('verifyAdminCaller: ADMIN_AUTH_SECRET fehlt -- Auth wird abgelehnt');
    return null;
  }

  // Konstante-Zeit-Vergleich des Tokens
  const expected = await _hmacSha256Hex(secret, username.toLowerCase());
  if (expected.length !== token.length) return null;
  let diff = 0;
  for (let i = 0; i < expected.length; i++) {
    diff |= expected.charCodeAt(i) ^ token.charCodeAt(i);
  }
  if (diff !== 0) return null;

  // Rolle live aus profiles holen -- nicht aus dem Token!
  // Damit wirken Demotions sofort, kein Token-Refresh noetig.
  const svcKey = env.SUPABASE_SERVICE_ROLE_KEY || '';
  if (!svcKey) return null;
  try {
    const headers = {
      apikey: svcKey,
      Authorization: `Bearer ${svcKey}`,
    };
    // Identity-Chain-Fix: erst per username queryen (Standardfall fuer
    // echte Supabase-Auth-User UND InvisibleAuth-User die ein Profil
    // mit z.B. 'Weltenbibliothek' angelegt haben). Wenn das leer ist
    // UND der Header-Wert wie eine InvisibleAuth-ID aussieht
    // ('user_<ts>_<rand>'), nochmal per legacy_user_id versuchen.
    // Damit funktioniert HMAC fuer beide Identity-Quellen.
    let res = await fetch(
      `${env.SUPABASE_URL}/rest/v1/profiles?username=eq.${encodeURIComponent(username)}&select=id,role,is_banned,username,legacy_user_id&limit=1`,
      { headers }
    );
    if (!res.ok) return null;
    let rows = await res.json();
    if ((!Array.isArray(rows) || rows.length === 0) &&
        username.startsWith('user_')) {
      res = await fetch(
        `${env.SUPABASE_URL}/rest/v1/profiles?legacy_user_id=eq.${encodeURIComponent(username)}&select=id,role,is_banned,username,legacy_user_id&limit=1`,
        { headers }
      );
      if (!res.ok) return null;
      rows = await res.json();
    }
    if (!Array.isArray(rows) || rows.length === 0) {
      console.warn(`verifyAdminCaller: no profile for username='${username}'`);
      return null;
    }
    const row = rows[0];
    if (row.is_banned === true) return null;
    const role = String(row.role || 'user');
    if (!ADMIN_ROLES.has(role)) {
      console.warn(`verifyAdminCaller: profile found but role='${role}' not admin`);
      return null;
    }
    return {
      userId: row.id,
      username: row.username || username,
      role,
      isAdmin: ADMIN_ROLES.has(role),
      isHighPrivilege: HIGH_PRIVILEGE.has(role),
      isRootAdmin: SUPER_PRIVILEGE.has(role),
    };
  } catch (e) {
    console.error('verifyAdminCaller error:', e);
    return null;
  }
}

/**
 * AUDIT-FIX B14: Rate-Limiter fuer Admin-Mutationen.
 *
 * Schreibt einen Counter pro (admin_id, action, minute-bucket) in
 * admin_rate_limits. Bei Ueberschreitung wird der Aufruf mit 429
 * abgewiesen. Standard-Limit: 30 Mutationen pro Minute pro Admin
 * (genug fuer normale Bedienung, blockiert Massenbans-Spam).
 *
 * Best-effort: Bei Supabase-Fehler wird das Limit ignoriert (kein
 * Fail-Closed, weil sonst legitime Admin-Aktionen gestoppt waeren).
 */
export async function checkAdminRateLimit(env, adminId, action, { perMinute = 30 } = {}) {
  try {
    const svcKey = env.SUPABASE_SERVICE_ROLE_KEY || '';
    if (!svcKey || !adminId) return { ok: true };
    const bucket = new Date();
    bucket.setSeconds(0, 0);
    const bucketIso = bucket.toISOString();

    // Read current count
    const readRes = await fetch(
      `${env.SUPABASE_URL}/rest/v1/admin_rate_limits?admin_id=eq.${adminId}&action=eq.${encodeURIComponent(action)}&bucket_minute=eq.${encodeURIComponent(bucketIso)}&select=count&limit=1`,
      { headers: { apikey: svcKey, Authorization: `Bearer ${svcKey}` } }
    );
    const rows = readRes.ok ? await readRes.json().catch(() => []) : [];
    const currentCount = (rows[0]?.count) || 0;
    if (currentCount >= perMinute) {
      return { ok: false, count: currentCount, limit: perMinute };
    }

    // Upsert (increment)
    fetch(`${env.SUPABASE_URL}/rest/v1/admin_rate_limits`, {
      method: 'POST',
      headers: {
        apikey: svcKey,
        Authorization: `Bearer ${svcKey}`,
        'Content-Type': 'application/json',
        'Prefer': 'resolution=merge-duplicates,return=minimal',
      },
      body: JSON.stringify({
        admin_id: adminId,
        action,
        bucket_minute: bucketIso,
        count: currentCount + 1,
      }),
    }).catch(() => {});

    return { ok: true, count: currentCount + 1 };
  } catch (_) {
    return { ok: true }; // fail-open on infra error
  }
}

/** Convenience: 403 wenn nicht-admin, sonst null. */
export async function requireAdmin(request, env, { needHighPrivilege = false, needRootAdmin = false } = {}) {
  const caller = await verifyAdminCaller(request, env);
  if (!caller) {
    return {
      caller: null,
      response: errorResponse('Admin-Auth erforderlich (X-Admin-Username + X-Admin-Token Header)', 403, 'admin_auth_required'),
    };
  }
  if (needRootAdmin && !caller.isRootAdmin) {
    return {
      caller,
      response: errorResponse('Root-Admin erforderlich', 403, 'root_admin_required'),
    };
  }
  if (needHighPrivilege && !caller.isHighPrivilege) {
    return {
      caller,
      response: errorResponse('Admin oder Root-Admin erforderlich', 403, 'high_privilege_required'),
    };
  }
  return { caller, response: null };
}
