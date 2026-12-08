import { SUPABASE_URL } from './http.js';


/**
 * Schreibt eine Zeile ins admin_audit_log -- mit dem TATSAECHLICHEN
 * Tabellen-Schema (admin_username, action, target_identity, target_username,
 * world, room_name, details jsonb).
 *
 * Frueherer Code schrieb actor_id/target_type/target_id/payload -- diese
 * Spalten existieren NICHT, daher schlugen alle Audit-Inserts (ban, unban,
 * promote, delete, role-change...) silent fehl (fire-and-forget .catch).
 * Diese Helper-Funktion normalisiert auf das echte Schema.
 *
 * Fire-and-forget: gibt kein await zurueck, Fehler werden geschluckt.
 */
export function logAudit(svcHeaders, fields) {
  try {
    fetch(`${SUPABASE_URL}/rest/v1/admin_audit_log`, {
      method: 'POST',
      headers: {
        ...svcHeaders,
        'Content-Type': 'application/json',
        'Prefer': 'return=minimal',
      },
      body: JSON.stringify({
        admin_username: fields.admin_username || 'unknown',
        action: fields.action || 'unknown',
        target_identity:
          fields.target_id != null ? String(fields.target_id) : null,
        target_username: fields.target_username || null,
        world: fields.world || null,
        room_name: fields.room_name || null,
        details: fields.details || {},
      }),
    }).catch(() => {});
  } catch (_) { /* never throw from audit logging */ }
}

/**
 * Resolves any user ID to the profiles.id UUID.
 * Legacy InvisibleAuth IDs ('user_*') are stored in profiles.legacy_user_id.
 * Returns the UUID string, or null if no matching profile found.
 * Used by all admin action endpoints so that legacy IDs work transparently.
 */
export async function resolveProfileUuid(userId, svcHeaders) {
  if (/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(userId)) {
    return userId;
  }
  try {
    const res = await fetch(
      `${SUPABASE_URL}/rest/v1/profiles?legacy_user_id=eq.${encodeURIComponent(userId)}&select=id&limit=1`,
      { headers: svcHeaders },
    );
    if (!res.ok) return null;
    const rows = await res.json().catch(() => []);
    return (Array.isArray(rows) && rows.length > 0) ? rows[0].id : null;
  } catch (_) { return null; }
}

/**
 * v117: Liefert die aktiven Restriction-Scopes eines Users.
 * Sucht in user_restrictions per user_id ODER username (InvisibleAuth-User
 * haben keine UUID-Identitaet im Chat-POST, daher Match auch ueber username).
 * Abgelaufene befristete Sperren (expires_at < now, !is_permanent) zaehlen NICHT.
 * Gibt ein Set-aehnliches Array eindeutiger scope-Strings zurueck.
 */
export async function getActiveRestrictionScopes(svcHeaders, { userId, username } = {}) {
  const quoted = (v) => encodeURIComponent(JSON.stringify(String(v)));
  const ors = [];
  if (userId) ors.push(`user_id.eq.${quoted(userId)}`);
  if (username) ors.push(`username.eq.${quoted(username)}`);
  if (ors.length === 0) return [];
  try {
    const nowIso = new Date().toISOString();
    // expires_at IS NULL (permanent) ODER expires_at > now (noch aktiv).
    const res = await fetch(
      `${SUPABASE_URL}/rest/v1/user_restrictions?or=(${ors.join(',')})` +
        `&or=(is_permanent.eq.true,expires_at.is.null,expires_at.gt.${nowIso})` +
        `&select=scope`,
      { headers: svcHeaders },
    );
    if (!res.ok) return [];
    const rows = await res.json().catch(() => []);
    if (!Array.isArray(rows)) return [];
    return [...new Set(rows.map((r) => r.scope).filter(Boolean))];
  } catch (_) {
    return [];
  }
}

/**
 * v117: SHA-256-Hex einer normalisierten Identitaet (username|name|gebdatum|gebort),
 * lowercased + getrimmt. Dient als Match-Schluessel fuer die Loesch-Blacklist
 * (deleted_identities). Gleiche Person -> gleicher Hash, auch ohne PII im Klartext.
 */
export async function identityHash({ username, fullName, birthDate, birthPlace } = {}) {
  const norm = (s) => String(s || '').trim().toLowerCase();
  const material = [norm(username), norm(fullName), norm(birthDate), norm(birthPlace)].join('|');
  const buf = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(material));
  return [...new Uint8Array(buf)].map((b) => b.toString(16).padStart(2, '0')).join('');
}

/**
 * v117: Prueft ob eine Anmelde-Identitaet auf der Loesch-Blacklist steht.
 * Match per username (exakt, lowercased) ODER kombiniertem identity_hash.
 * Eintraege mit reactivation_status='approved' blockieren NICHT mehr.
 * Gibt das blockierende deleted_identities-Row zurueck oder null.
 */
export async function findBlacklistedIdentity(svcHeaders, { username, fullName, birthDate, birthPlace } = {}) {
  try {
    const hash = await identityHash({ username, fullName, birthDate, birthPlace });
    const unameLower = String(username || '').trim().toLowerCase();
    const ors = [`identity_hash.eq.${encodeURIComponent(hash)}`];
    if (unameLower) ors.push(`username_lower.eq.${encodeURIComponent(unameLower)}`);
    const res = await fetch(
      `${SUPABASE_URL}/rest/v1/deleted_identities?or=(${ors.join(',')})` +
        `&reactivation_status=neq.approved&select=id,username_lower,reactivation_status&limit=1`,
      { headers: svcHeaders },
    );
    if (!res.ok) return null;
    const rows = await res.json().catch(() => []);
    return (Array.isArray(rows) && rows.length > 0) ? rows[0] : null;
  } catch (_) {
    return null;
  }
}

/**
 * v117: Benachrichtigt alle Admins/Root-Admins (In-App + FCM-Queue) ueber ein
 * Ereignis (z.B. neuer Reaktivierungs-/Einspruchs-Antrag). Fire-and-forget.
 */
export async function notifyAdmins(svcHeaders, title, body, data = {}) {
  try {
    const res = await fetch(
      `${SUPABASE_URL}/rest/v1/profiles?role=in.(admin,root_admin,root-admin)&select=id&limit=50`,
      { headers: svcHeaders },
    );
    if (!res.ok) return;
    const admins = await res.json().catch(() => []);
    if (!Array.isArray(admins)) return;
    await Promise.all(admins.flatMap((a) => {
      if (!a.id) return [];
      const notifRow = { user_id: a.id, type: 'admin_alert', title, body, data };
      const queueRow = { user_id: a.id, title, body, data, status: 'pending' };
      return [
        fetch(`${SUPABASE_URL}/rest/v1/notifications`, {
          method: 'POST', headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
          body: JSON.stringify(notifRow),
        }).catch(() => {}),
        fetch(`${SUPABASE_URL}/rest/v1/notification_queue`, {
          method: 'POST', headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
          body: JSON.stringify(queueRow),
        }).catch(() => {}),
      ];
    }));
  } catch (_) { /* best-effort */ }
}

/**
 * v115: Enqueued eine Push-Notification (In-App + FCM-Queue) ausserhalb des
 * fetch-Handlers (z.B. im Cron). Spiegelt die pushNotif-Closure-Logik:
 * InvisibleAuth-IDs (user_*) -> legacy_user_id, sonst user_id.
 * Fire-and-forget, schluckt Fehler.
 */
export async function enqueuePush(pushAuth, userId, type, title, body, data = {}) {
  if (!userId) return;
  const h = { ...pushAuth, 'Content-Type': 'application/json', 'Prefer': 'return=minimal' };
  const isLegacy = String(userId).startsWith('user_');
  const queueRow = isLegacy
    ? { legacy_user_id: userId, title, body, data, status: 'pending' }
    : { user_id: userId, title, body, data, status: 'pending' };
  const notifRow = isLegacy
    ? { legacy_user_id: userId, type, title, body, data }
    : { user_id: userId, type, title, body, data };
  await Promise.all([
    fetch(`${SUPABASE_URL}/rest/v1/notifications`, {
      method: 'POST', headers: h, body: JSON.stringify(notifRow),
    }).catch(() => {}),
    fetch(`${SUPABASE_URL}/rest/v1/notification_queue`, {
      method: 'POST', headers: h, body: JSON.stringify(queueRow),
    }).catch(() => {}),
  ]);
}
