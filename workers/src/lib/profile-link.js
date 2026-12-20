// Linking an older profile row (only an old device id) to a sign-in.
// The device id is no proof, so only the team links (migration v208).
import { UUID_RE, pgValue } from './actor.js';
import { notifyAdmins } from './admin-helpers.js';
import { SUPABASE_URL } from './http.js';
import { isAutoName } from './person-name.js';

// Database answer -> HTTP status and German text for the team.
export const LINK_RESULTS = {
  linked: { status: 200, text: 'Konto verknüpft.' },
  not_found: { status: 404, text: 'Profil nicht gefunden.' },
  not_legacy: { status: 400, text: 'Dieses Profil ist kein altes Geräteprofil.' },
  already_linked: { status: 409, text: 'Dieses Profil ist schon mit einer Anmeldung verknüpft.' },
  uid_has_profile: { status: 409, text: 'Diese Anmeldung hat schon ein eigenes Profil.' },
  team_account: { status: 403, text: 'Team-Konten werden nur mit dem eigenen Passwort verbunden.' },
  no_user: { status: 404, text: 'Diese Anmeldung gibt es nicht.' },
};

/** Links profileId to authUid. Returns { result, status, text }. */
export async function linkProfile(svcHeaders, profileId, authUid) {
  if (!UUID_RE.test(String(profileId || '')) || !UUID_RE.test(String(authUid || ''))) {
    return { result: 'invalid', status: 400, text: 'Ungültige ID.' };
  }
  const r = await fetch(`${SUPABASE_URL}/rest/v1/rpc/link_profile_auth_uid`, {
    method: 'POST',
    headers: { ...svcHeaders, 'Content-Type': 'application/json' },
    body: JSON.stringify({ p_profile_id: profileId, p_auth_uid: authUid }),
  }).catch(() => null);
  if (!r || !r.ok) return { result: 'error', status: 502, text: 'Verknüpfen hat nicht geklappt. Bitte gleich noch einmal.' };
  const result = String(await r.json().catch(() => ''));
  const known = LINK_RESULTS[result];
  if (!known) return { result: 'error', status: 502, text: 'Verknüpfen hat nicht geklappt. Bitte gleich noch einmal.' };
  return { result, ...known };
}

/**
 * Files an open link request for the team (one per sign-in and row; a
 * second one is ignored by the unique index). Never throws.
 */
export async function fileLinkRequest(svcHeaders, actor, row, message) {
  try {
    await fetch(`${SUPABASE_URL}/rest/v1/account_requests`, {
      method: 'POST',
      headers: { ...svcHeaders, 'Content-Type': 'application/json', 'Prefer': 'return=minimal' },
      body: JSON.stringify({
        type: 'profile_link',
        user_id: actor.uid,
        target_profile_id: row.id,
        username: row.username || null,
        message: message || 'Altes Profil soll mit dieser Anmeldung verknüpft werden.',
        status: 'pending',
      }),
    });
  } catch (_) {
    // The person sees the notice either way; the next save tries again.
  }
}

const TEAM_ROLES = new Set(['root_admin', 'root-admin', 'admin', 'moderator', 'content_editor']);
const norm = (v) => String(v || '').trim().toLowerCase().replace(/\s+/g, ' ');

/** What the team sees: which details of the person match the old account. */
export function claimEvidence(row, given) {
  const check = (label, mine, stored) => {
    if (!norm(mine)) return `${label}: nicht angegeben`;
    if (!norm(stored)) return `${label}: im Konto nicht hinterlegt`;
    return `${label}: ${norm(mine) === norm(stored) ? 'stimmt' : 'stimmt NICHT'}`;
  };
  const day = (v) => String(v || '').slice(0, 10);
  return 'Möchte dieses Konto auf einem neuen Gerät weiter nutzen. ' + [
    check('Vor- und Nachname', given.full_name, row.full_name),
    check('Geburtsdatum', day(given.birth_date), day(row.birth_date)),
    check('Geburtsort', given.birth_place, row.birth_place),
    ...(given.legacy_user_id && given.legacy_user_id === row.legacy_user_id ? ['gleiches Gerät'] : []),
  ].join(', ') + '.';
}

/**
 * "That is my account": the name belongs to an older account of the same
 * person (new phone, app installed again). Nothing is handed over here;
 * the team gets a request with the matching details and decides.
 * Returns { status, code, text }.
 */
export async function claimProfile(svcHeaders, actor, body) {
  const name = String(body?.username || '').trim();
  if (!/^[a-zA-Z0-9_.-]{3,32}$/.test(name)) {
    return { status: 400, code: 'invalid_name', text: 'Bitte den Benutzernamen von früher eingeben.' };
  }
  const mine = actor.profile;
  if (mine && mine.username && !isAutoName(mine.username)) {
    return norm(mine.username) === norm(name)
      ? { status: 200, code: 'own', text: 'Das ist schon dein Konto.' }
      : { status: 409, code: 'has_account', text: `Du bist schon als ${mine.username} angemeldet. Bitte schreib dem Team.` };
  }
  // "_" stands for any letter in a pattern, so it is escaped.
  const r = await fetch(
    `${SUPABASE_URL}/rest/v1/profiles?username=ilike.${pgValue(name.replace(/_/g, '\\_'))}` +
      '&select=id,username,role,full_name,birth_date,birth_place,legacy_user_id&limit=5',
    { headers: svcHeaders }).catch(() => null);
  const rows = r && r.ok ? await r.json().catch(() => null) : null;
  if (!Array.isArray(rows)) return { status: 503, code: 'unavailable', text: 'Das geht gerade nicht. Bitte gleich noch einmal.' };
  const row = rows.find((p) => norm(p.username) === norm(name));
  if (!row) return { status: 404, code: 'not_found', text: 'Dieser Name ist frei. Du kannst ihn einfach nehmen.' };
  if (TEAM_ROLES.has(norm(row.role))) return { status: 403, code: 'team_account', text: LINK_RESULTS.team_account.text };
  const open = await fetch(
    `${SUPABASE_URL}/rest/v1/account_requests?type=eq.profile_link&status=eq.pending&user_id=eq.${pgValue(actor.uid)}&select=id,target_profile_id&limit=5`,
    { headers: svcHeaders }).catch(() => null);
  const pending = open && open.ok ? await open.json().catch(() => null) : null;
  if (!Array.isArray(pending)) return { status: 503, code: 'unavailable', text: 'Das geht gerade nicht. Bitte gleich noch einmal.' };
  if (pending.some((p) => String(p.target_profile_id) === String(row.id))) {
    return { status: 200, code: 'pending', text: 'Deine Anfrage liegt schon beim Team.' };
  }
  if (pending.length >= 3) return { status: 429, code: 'too_many', text: 'Du hast schon mehrere Anfragen offen. Bitte warte auf das Team.' };
  const saved = await fetch(`${SUPABASE_URL}/rest/v1/account_requests`, {
    method: 'POST',
    headers: { ...svcHeaders, 'Content-Type': 'application/json', 'Prefer': 'return=minimal' },
    body: JSON.stringify({
      type: 'profile_link', user_id: actor.uid, target_profile_id: row.id, username: row.username,
      message: claimEvidence(row, body), status: 'pending',
    }),
  }).catch(() => null);
  if (!saved || (!saved.ok && saved.status !== 409)) {
    return { status: 502, code: 'not_saved', text: 'Die Anfrage konnte nicht gesendet werden. Bitte gleich noch einmal.' };
  }
  await notifyAdmins({ ...svcHeaders, 'Content-Type': 'application/json' }, 'Konto wiederfinden',
    `Jemand möchte das Konto ${row.username} zurück.`, { type: 'profile_link' });
  return { status: 200, code: 'filed', text: 'Deine Anfrage ist beim Team. Du bekommst Bescheid, sobald dein Konto wieder da ist.' };
}
