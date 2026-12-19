// Linking an older profile row (only an old device id) to a sign-in.
// The device id is no proof, so only the team links (migration v208).
import { UUID_RE } from './actor.js';
import { SUPABASE_URL } from './http.js';

// Database answer -> HTTP status and German text for the team.
export const LINK_RESULTS = {
  linked: { status: 200, text: 'Konto verknüpft.' },
  not_found: { status: 404, text: 'Profil nicht gefunden.' },
  not_legacy: { status: 400, text: 'Dieses Profil ist kein altes Geräteprofil.' },
  already_linked: { status: 409, text: 'Dieses Profil ist schon mit einer Anmeldung verknüpft.' },
  uid_has_profile: { status: 409, text: 'Diese Anmeldung hat schon ein eigenes Profil.' },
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
export async function fileLinkRequest(svcHeaders, actor, row) {
  try {
    await fetch(`${SUPABASE_URL}/rest/v1/account_requests`, {
      method: 'POST',
      headers: { ...svcHeaders, 'Content-Type': 'application/json', 'Prefer': 'return=minimal' },
      body: JSON.stringify({
        type: 'profile_link',
        user_id: actor.uid,
        target_profile_id: row.id,
        username: row.username || null,
        message: 'Altes Profil soll mit dieser Anmeldung verknüpft werden.',
        status: 'pending',
      }),
    });
  } catch (_) {
    // The person sees the notice either way; the next save tries again.
  }
}
