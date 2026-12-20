import { findBlacklistedIdentity } from '../lib/admin-helpers.js';
import { UUID_RE, pgValue, resolveActor } from '../lib/actor.js';
import { freeNameAllowed, newUsernameProblem } from '../lib/names.js';
import { isAutoName } from '../lib/person-name.js';
import { claimProfile, fileLinkRequest } from '../lib/profile-link.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';

// What other members may read of a profile (B24). Real name, birth data,
// birth place and coordinates stay with the owner.
export const PUBLIC_PROFILE_COLUMNS = 'id,username,display_name,avatar_url,avatar_emoji,bio,world,role,xp,created_at,last_seen_at,is_banned';

// Fields only the owner sees (B24), the same list as private_profile_columns()
// in migration v205, plus the internal ids.
export const PRIVATE_PROFILE_FIELDS = [
  'full_name', 'first_name', 'last_name', 'birth_date', 'birth_time', 'birth_place',
  'birth_latitude', 'birth_longitude', 'birth_time_unknown', 'birth_first_name',
  'birth_middle_names', 'birth_last_name', 'gender', 'timezone_offset_hours',
  'email', 'phone', 'legacy_user_id', 'auth_uid',
];

// The app recognises this answer by its code.
const nameTaken = () => jsonResponse({ success: false, code: 'name_taken',
  error: 'Dieser Name gehört schon zu einem anderen Konto.' }, 409);

/**
 * Sends a profile row and leaves out fields the database does not know, so
 * one missing optional column never stops the whole save.
 */
export async function saveRow(row, send) {
  for (let i = 0; ; i++) {
    const res = await send(row);
    if (res.ok || res.status !== 400 || i >= 8) return res;
    const said = await res.clone().json().catch(() => null);
    const col = said?.code === 'PGRST204' && /'([a-z_]+)' column/.exec(said.message || '')?.[1];
    if (!col || !(col in row)) return res;
    console.error('profiles has no column', col);
    delete row[col];
  }
}

/** A profile row as others may see it. */
export function publicProfile(row) {
  if (!row || typeof row !== 'object') return row;
  const out = { ...row };
  for (const k of PRIVATE_PROFILE_FIELDS) delete out[k];
  return out;
}

/** True when the verified caller owns this profile row. */
export function ownsProfile(actor, row) {
  if (!actor || !row) return false;
  const id = String(row.id || '');
  return id === actor.uid || (!!actor.profileId && id === actor.profileId) ||
    String(row.auth_uid || '') === actor.uid;
}

/**
 * Reads profiles with the server key and returns the owner's own row in
 * full, every other row without the private fields. Same array shape as
 * the former PostgREST pass-through.
 */
export async function readProfiles(request, env, query, cacheSeconds = 0) {
  const key = env.SUPABASE_SERVICE_ROLE_KEY || '';
  if (!key) {
    // Without the server key only the public columns can be read.
    const anonKey = env.SUPABASE_ANON_KEY || '';
    const r = await fetch(`${SUPABASE_URL}/rest/v1/profiles?select=${PUBLIC_PROFILE_COLUMNS}&${query}`,
      { headers: { apikey: anonKey, Authorization: `Bearer ${anonKey}` } }).catch(() => null);
    const rows = r && r.ok ? await r.json().catch(() => []) : [];
    return jsonResponse(Array.isArray(rows) ? rows : [], r && r.ok ? 200 : 502);
  }
  const [r, actor] = await Promise.all([
    fetch(`${SUPABASE_URL}/rest/v1/profiles?select=*&${query}`,
      { headers: { apikey: key, Authorization: `Bearer ${key}` } }).catch(() => null),
    resolveActor(request, env),
  ]);
  if (!r || !r.ok) return jsonResponse([], 502);
  const rows = await r.json().catch(() => []);
  const list = (Array.isArray(rows) ? rows : []).map((row) => (ownsProfile(actor, row) ? row : publicProfile(row)));
  // Rows with private data are never cached at the edge.
  const mine = list.some((row) => ownsProfile(actor, row));
  return jsonResponse(list, 200, mine ? 0 : cacheSeconds);
}

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleProfileRoutes(request, env, ctx, url, path, method) {

    // ── Profil (einzeln nach Username) ────────────────────────
    // ── Profil per userId Query (/api/profile/get?userId=xxx) ──
    if (path === '/api/profile/get' && method === 'GET') {
      const userId = url.searchParams.get('userId');
      if (!userId) return errorResponse('userId parameter required', 400);
      // The owner gets the whole row; everybody else only what a profile
      // page shows (no real name, birth data or place).
      const filter = UUID_RE.test(userId) ? `id=eq.${pgValue(userId)}` : `username=eq.${pgValue(userId)}`;
      return readProfiles(request, env, `${filter}&limit=1`);
    }

    if (path.startsWith('/api/profile/')) {
      const parts = path.split('/'); // /api/profile/{world}/{username}

      // POST: "that is my account" (new phone, app installed again).
      if (method === 'POST' && parts[3] === 'claim' && parts.length === 4) {
        const body = await request.json().catch(() => null);
        const actor = await resolveActor(request, env);
        if (!actor) {
          return jsonResponse({ success: false, code: 'auth_required',
            error: 'Bitte öffne die App noch einmal, dann klappt es.' }, 401);
        }
        const key = env.SUPABASE_SERVICE_ROLE_KEY || '';
        const done = await claimProfile({ 'apikey': key, 'Authorization': `Bearer ${key}` }, actor, body);
        return jsonResponse({ success: done.status === 200, code: done.code,
          ...(done.status === 200 ? { message: done.text } : { error: done.text }) }, done.status);
      }

      // POST: Profil speichern (username-based auth, kein Supabase Auth nötig)
      if (method === 'POST' && (parts[3] === 'materie' || parts[3] === 'energie') && parts.length === 4) {
        try {
          const body = await request.json().catch(() => null);
          if (!body || typeof body !== 'object') return errorResponse('Ungültige Anfrage.', 400);
          const world = parts[3];
          if (!body.world) body.world = world;
          // Whose profile this is comes from the verified Supabase token.
          const actor = await resolveActor(request, env);
          if (!actor) {
            return jsonResponse({ success: false, code: 'auth_required',
              error: 'Bitte melde dich neu an, dann wird dein Profil gespeichert.' }, 401);
          }

          // Admin-Passwort-Prüfung — env.ROOT_ADMIN_PASSWORD via
          // `wrangler secret put ROOT_ADMIN_PASSWORD`. Fallback auf alten
          // v95: Kein hardcoded Fallback-Passwort mehr -- wenn das Secret
          // ROOT_ADMIN_PASSWORD fehlt, ist der Root-Admin-Login deaktiviert.
          // Bei fehlendem Secret wird ein 503 zurueckgegeben statt eines
          // bekannten Passworts zu akzeptieren.
          const ADMIN_USERNAME = 'weltenbibliothek';
          // Spaces and line ends come from pasting; the app trims its field too.
          const ADMIN_PASSWORD = String(env.ROOT_ADMIN_PASSWORD || '').trim();
          // A sign-in that is connected already has proven itself: later saves
          // (also the ones the app repeats on its own) need no password.
          const mainProven = actor.profile?.role === 'root_admin' &&
            String(actor.profile.username || '').toLowerCase() === ADMIN_USERNAME;
          if (body.username && body.username.toLowerCase() === ADMIN_USERNAME && !(mainProven && !body.password)) {
            // The codes let the app say what happened instead of "saved".
            if (!ADMIN_PASSWORD) {
              return jsonResponse({ success: false, code: 'admin_not_ready',
                error: 'Das Passwort für das Hauptkonto ist auf dem Server noch nicht hinterlegt. ' +
                       'Dein Profil wurde nicht gespeichert.' }, 409);
            }
            if (!body.password || String(body.password).trim() !== ADMIN_PASSWORD) {
              return jsonResponse({ success: false, code: 'admin_password',
                error: body.password
                  ? 'Das Passwort stimmt nicht mit dem auf dem Server überein. ' +
                    'Dein Profil wurde nicht gespeichert.'
                  : 'Öffne dein Profil und gib das Passwort noch einmal ein. Es wird auf dem Handy nicht ' +
                    'aufgehoben.' }, 403);
            }
          }
          // Passwort nicht in die DB schreiben
          delete body.password;

          // v5.44.3: InvisibleAuth-User schicken ihre client-generierte ID
          // im Feld 'userId'. Mappe auf profiles.legacy_user_id.
          // A UUID in the body is never trusted: the own profile is found by
          // the token. A legacy id ('user_<ts>_<rand>') only tells that an
          // older row exists; it is not taken over (see below).
          const LEGACY_RE = /^user_[0-9a-z_]{4,80}$/i;
          const legacyCandidates = [body.legacy_user_id, body.userId, body.user_id, body.id];
          const legacyUserId = legacyCandidates.find((v) => typeof v === 'string' && LEGACY_RE.test(v)) || null;
          delete body.legacy_user_id;
          // ID-Felder vom Client immer entfernen damit profiles.id auto-generiert
          // wird (gen_random_uuid()) - vermeidet UUID-Validierungsfehler.
          delete body.userId;
          delete body.user_id;
          delete body.id;

          // v118 KRITISCH: Body gegen die echten profiles-Spalten sanitisieren.
          // Frueher sendete der Materie-Client das Feld 'name' -- das gibt es
          // in profiles NICHT -> PostgREST lehnte den INSERT mit 42703 ab und
          // das Profil persistierte NIE (verlorene User). Wir mappen bekannte
          // Aliasse und verwerfen alles, was keine echte Spalte ist.
          {
            const ALIAS = {
              name: 'display_name', displayName: 'display_name',
              fullName: 'full_name', firstName: 'birth_first_name',
              lastName: 'birth_last_name', avatarUrl: 'avatar_url',
              avatarEmoji: 'avatar_emoji', birthDate: 'birth_date',
              birthPlace: 'birth_place', birthTime: 'birth_time',
              // world_preference existiert NICHT als Spalte -- auf 'world'
              // mappen, sonst lehnt PostgREST den INSERT/PATCH mit 42703 ab.
              world_preference: 'world',
            };
            for (const [from, to] of Object.entries(ALIAS)) {
              if (body[from] !== undefined) {
                if (body[to] === undefined || body[to] === null) body[to] = body[from];
                delete body[from];
              }
            }
            const PROFILE_COLS = new Set([
              'username', 'display_name', 'avatar_url', 'avatar_emoji', 'bio',
              'world', 'role', 'full_name', 'birth_date',
              'birth_time', 'birth_place', 'birth_latitude', 'birth_longitude',
              'timezone_offset_hours', 'birth_time_unknown', 'gender',
              'birth_first_name', 'birth_middle_names', 'birth_last_name',
              'numerology_push_enabled', 'legacy_user_id', 'is_banned',
            ]);
            for (const k of Object.keys(body)) {
              if (!PROFILE_COLS.has(k)) delete body[k];
            }
            // role NIE vom Client uebernehmen (Privilege-Escalation). Die
            // INSERT-Branch setzt role='user' explizit; bestehende Profile
            // behalten ihre Rolle (PATCH ohne role).
            delete body.role;
            delete body.is_banned;
          }

          const anonKey = env.SUPABASE_ANON_KEY || '';
          const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || anonKey;

          // v5.44.3+v92: Username IMMUTABLE. Lookup-Strategie:
          //   1. Existing-Profil per legacy_user_id ODER known UUID finden
          //   2. Wenn gefunden -> PATCH ohne username-Feld
          //      (Trigger enforce_username_immutability haut sonst zurueck)
          //   3. Wenn nicht gefunden -> INSERT mit allen Feldern inkl. username
          let existing = actor.profile
            ? { id: actor.profile.id, username: actor.profile.username, role: actor.profile.role, legacy_user_id: actor.profile.legacy_user_id }
            : null;
          // The main account: its password is checked above, which is the proof
          // that this sign-in belongs to it. The name of the main account is
          // never changed here (see the PATCH below).
          const isMain = !!body.username && body.username.toLowerCase() === ADMIN_USERNAME;
          if (isMain && !mainProven) {
            const svcH = { 'Content-Type': 'application/json', 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` };
            // With a code, so the app does not take it for a missing
            // connection, and with the reason of the database.
            const unavailable = (why) => {
              console.error('main account not connected', why);
              return jsonResponse({ success: false, code: 'admin_not_ready',
                error: 'Das Passwort stimmt, aber der Server konnte dein Konto gerade nicht mit diesem Handy ' +
                       `verbinden. Bitte versuch es gleich noch einmal. (Grund: ${why})` }, 409);
            };
            const lookup = await fetch(
              `${SUPABASE_URL}/rest/v1/profiles?select=id,username,role,legacy_user_id&username=ilike.${ADMIN_USERNAME}&limit=10`,
              { headers: svcH }
            ).catch(() => null);
            const arr = lookup && lookup.ok ? await lookup.json().catch(() => null) : null;
            if (!Array.isArray(arr)) return unavailable(`Suche ${lookup?.status || 'ohne Antwort'}`);
            const main = arr.find((p) => p.role === 'root_admin');
            if (main) {
              // One step in the database (v228): connects this sign-in, also
              // when it had a profile of its own, and takes over its points.
              const bind = await fetch(`${SUPABASE_URL}/rest/v1/rpc/connect_main_account`, {
                method: 'POST', headers: svcH, body: JSON.stringify({ p_uid: actor.uid }),
              }).catch(() => null);
              const said = bind ? await bind.json().catch(() => null) : null;
              if (!bind || !bind.ok || said !== 'linked') {
                return unavailable(String(said?.code || (typeof said === 'string' && said) || bind?.status || 'ohne Antwort').slice(0, 20));
              }
              // Messages already sent from this device get the real name.
              if (existing && String(existing.id) === actor.uid && existing.username) {
                await fetch(`${SUPABASE_URL}/rest/v1/chat_messages?user_id=eq.${pgValue(actor.uid)}&username=eq.${pgValue(existing.username)}`, {
                  method: 'PATCH', headers: { ...svcH, 'Prefer': 'return=minimal' },
                  body: JSON.stringify({ username: main.username }),
                }).catch(() => null);
              }
            }
            existing = main || existing || arr[0] || null;
          }
          if (isMain && existing?.username && !isAutoName(existing.username)) body.username = existing.username;

          // An old profile row (made before sign-ins, found only by its
          // device id) is never taken over on the id alone: the id is no
          // proof. Such a row is linked to the sign-in by the team.
          if (!existing && legacyUserId) {
            const lookup = await fetch(
              `${SUPABASE_URL}/rest/v1/profiles?select=id,username&legacy_user_id=eq.${encodeURIComponent(legacyUserId)}&limit=1`,
              { headers: { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` } }
            ).catch(() => null);
            if (!lookup || !lookup.ok) return jsonResponse({ success: false, error: 'Speichern ist gerade nicht möglich. Bitte gleich noch einmal.' }, 503);
            const arr = await lookup.json().catch(() => []);
            if (Array.isArray(arr) && arr.length > 0) {
              // The team sees the request in the admin inbox and links it.
              await fileLinkRequest({ 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` }, actor, arr[0]);
              return jsonResponse({ success: false, code: 'link_required',
                error: 'Dein altes Profil muss einmalig verknüpft werden. Das Team wurde benachrichtigt.' }, 409);
            }
          }

          // Device sign-in creates a row without a name of its own.
          const unnamed = !!existing &&
            (!existing.username || /^user_([0-9]+|[0-9a-f]{32})$/.test(existing.username));

          // v117: Neu-Registrierung gegen die Loesch-Blacklist pruefen.
          // Nur bei echtem INSERT (kein existing) und nicht fuer den Root-Admin.
          if ((!existing || unnamed) && body.username &&
              body.username.toLowerCase() !== ADMIN_USERNAME) {
            const blHeaders = { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` };
            const hit = await findBlacklistedIdentity(blHeaders, {
              username: body.username,
              fullName: body.full_name || body.fullName ||
                [body.first_name, body.last_name].filter(Boolean).join(' '),
              birthDate: body.birth_date || body.birthDate,
              birthPlace: body.birth_place || body.birthPlace,
            });
            if (hit) {
              return jsonResponse({
                success: false,
                code: 'identity_blocked',
                error: 'Dieses Konto wurde gelöscht. Eine Neuanmeldung mit ' +
                       'diesen Daten ist gesperrt. Du kannst eine Freischaltung ' +
                       'beantragen.',
                reactivation_status: hit.reactivation_status || 'blocked',
              }, 403);
            }
          }

          // A newly chosen name: plain letters, and no team or bot name
          // (team roles come from the database row, never the request).
          if ((!existing || unnamed) && body.username) {
            const problem = newUsernameProblem(body.username, existing?.role);
            if (problem) return jsonResponse({ success: false, code: 'name_not_allowed', error: problem }, 400);
          }
          if (body.display_name && !freeNameAllowed(body.display_name, existing?.role)) delete body.display_name;

          let res;
          if (existing) {
            // UPDATE: username NIE veraendern (immutable). Root-Admin-Sonderfall
            // wird durch DB-Trigger gehandled - wir lassen username sicherheits-
            // halber im PATCH-Body komplett raus.
            const patchBody = { ...body };
            if (!unnamed || !patchBody.username) delete patchBody.username;
            delete patchBody.legacy_user_id; // legacy_user_id ist auch immutable
            const patch = () => saveRow(patchBody, (row) => fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(existing.id)}`, {
              method: 'PATCH',
              headers: {
                'Content-Type': 'application/json',
                'apikey': serviceKey,
                'Authorization': `Bearer ${serviceKey}`,
                'Prefer': 'return=representation',
              },
              body: JSON.stringify(row),
            }));
            res = await patch();
            if (res.status === 409 && patchBody.username) {
              // Name taken: keep the rest, but never show the name of
              // another account. The person is told and can choose.
              delete patchBody.username;
              delete patchBody.display_name;
              if (Object.keys(patchBody).length > 0) await patch();
              return nameTaken();
            }
          } else {
            // INSERT: neuer User, alles inkl. username erlaubt.
            const insertBody = { ...body, id: actor.uid };
            // Neue Profile bekommen explizit role='user'.
            insertBody.role = 'user';
            res = await saveRow(insertBody, (row) => fetch(`${SUPABASE_URL}/rest/v1/profiles`, {
              method: 'POST',
              headers: {
                'Content-Type': 'application/json',
                'apikey': serviceKey,
                'Authorization': `Bearer ${serviceKey}`,
                'Prefer': 'return=representation',
              },
              body: JSON.stringify(row),
            }));
          }
          const data = await res.json().catch(() => ({}));
          if (res.status === 409 && /username/i.test(`${data?.message || ''} ${data?.details || ''}`)) return nameTaken();
          const profile = Array.isArray(data) ? data[0] : data;
          if (profile && profile.id) {
            const isRootAdmin = (profile.role || '').toLowerCase().replace('-', '_') === 'root_admin';
            const isAdmin = ['admin', 'root_admin', 'content_editor'].includes((profile.role || '').toLowerCase().replace('-', '_'));
            return jsonResponse({
              success: true,
              userId: profile.id,
              role: profile.role || 'user',
              isAdmin,
              isRootAdmin,
              profile,
            }, 200);
          }
          if (!res.ok) {
            // The text of the database is for the log, not for people.
            console.error('profile not saved', res.status, data?.code, data?.message);
            return errorResponse('Das Profil konnte nicht gespeichert werden. Bitte versuch es gleich noch einmal.', res.status);
          }
          return jsonResponse(data, 200);
        } catch (e) {
          console.error('profile save error', e?.message);
          return errorResponse('Das Profil konnte nicht gespeichert werden. Bitte gleich noch einmal.', 500);
        }
      }

      // ── POST /api/profile/username-change-request (v92) ────────────────
      // Body: { userId, requested_username, reason? }
      // Erlaubt User einen Username-Wechsel zu beantragen. Pro User max
      // 1 pending Request gleichzeitig (DB-Constraint).
      if (method === 'POST' && parts[3] === 'username-change-request' && parts.length === 4) {
        try {
          const body = await request.json().catch(() => ({}));
          const requested = String(body.requested_username || '').trim();
          const reason = String(body.reason || '').slice(0, 500);

          // The request is always for the signed-in person's own profile.
          const actor = await resolveActor(request, env);
          if (!actor) return jsonResponse({ success: false, error: 'Bitte melde dich erneut an.', code: 'auth_required' }, 401);
          if (!actor.profile) return errorResponse('Profil nicht gefunden', 404);
          if (!requested || requested.length < 3 || requested.length > 32) {
            return errorResponse('requested_username muss 3-32 Zeichen sein', 400);
          }
          if (!freeNameAllowed(requested, actor.profile.role)) {
            return errorResponse('Dieser Name ist für das Team reserviert. Bitte wähle einen anderen.', 400);
          }
          if (!/^[a-zA-Z0-9_.\-]+$/.test(requested)) {
            return errorResponse(
              'requested_username darf nur Buchstaben/Zahlen/._- enthalten', 400
            );
          }

          const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY;
          const svcH = { 'Content-Type': 'application/json', 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` };

          const profile = actor.profile;

          // Prefer: Username schon frei? Wenn ja, bei root_admin DIREKT anwenden
          // sonst Antrag stellen.
          const isRootAdmin = (profile.role || '').toLowerCase() === 'root_admin';
          if (isRootAdmin) {
            // Direkt-Update (Trigger laesst root_admin durch)
            const patchRes = await fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${profile.id}`, {
              method: 'PATCH', headers: { ...svcH, 'Prefer': 'return=representation' },
              body: JSON.stringify({ username: requested }),
            });
            if (!patchRes.ok) {
              const t = await patchRes.text().catch(() => '');
              return errorResponse(`Direkt-Update fehlgeschlagen: ${t.slice(0, 200)}`);
            }
            return jsonResponse({
              success: true, direct: true, message: 'root_admin: direkt geaendert',
              new_username: requested,
            });
          }

          // Username schon belegt?
          const taken = await fetch(
            `${SUPABASE_URL}/rest/v1/profiles?select=id&username=eq.${encodeURIComponent(requested)}&limit=1`,
            { headers: svcH }
          );
          const takenArr = await taken.json().catch(() => []);
          if (Array.isArray(takenArr) && takenArr.length > 0) {
            return errorResponse('Username bereits vergeben', 409);
          }

          // Insert Request
          const insertRes = await fetch(
            `${SUPABASE_URL}/rest/v1/username_change_requests`,
            {
              method: 'POST', headers: { ...svcH, 'Prefer': 'return=representation' },
              body: JSON.stringify({
                profile_id: profile.id,
                legacy_user_id: profile.legacy_user_id,
                current_username: profile.username,
                requested_username: requested,
                reason: reason || null,
                status: 'pending',
              }),
            }
          );
          if (!insertRes.ok) {
            const t = await insertRes.text().catch(() => '');
            // 23505 = unique_violation -> User hat schon einen pending Request
            if (t.includes('23505') || t.includes('one_pending_per_user')) {
              return errorResponse('Du hast bereits einen offenen Antrag', 409);
            }
            return errorResponse(`Antrag-Speicherung fehlgeschlagen: ${t.slice(0, 200)}`);
          }
          const reqData = await insertRes.json().catch(() => []);
          return jsonResponse({
            success: true, direct: false,
            message: 'Antrag eingereicht - wartet auf Admin-Approval',
            request: Array.isArray(reqData) ? reqData[0] : reqData,
          });
        } catch (e) {
          return errorResponse(`Username-Change-Request-Fehler: ${e.message}`);
        }
      }

      // ── GET /api/profile/my-username-request?userId=XXX ────────────────
      // Liefert aktuellen pending Request (oder null) fuer einen User.
      if (method === 'GET' && parts[3] === 'my-username-request') {
        try {
          // Only the signed-in person's own request.
          const actor = await resolveActor(request, env);
          if (!actor || !actor.profile) return jsonResponse({ request: null }, actor ? 200 : 401);
          const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY;
          const r = await fetch(
            `${SUPABASE_URL}/rest/v1/username_change_requests?select=*&profile_id=eq.${pgValue(actor.profile.id)}&status=eq.pending&limit=1`,
            { headers: { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` } }
          );
          const arr = await r.json().catch(() => []);
          return jsonResponse({ request: Array.isArray(arr) && arr.length > 0 ? arr[0] : null });
        } catch (e) {
          return errorResponse(`My-Request-Fehler: ${e.message}`);
        }
      }

      // GET: Profil nach Username
      // v118: select=* damit ALLE Felder (full_name, birth_*, gender, ...)
      // zurueckkommen -- frueher fehlten sie -> Energie-Profil wurde
      // unvollstaendig (ohne Geburtsdaten) abgerufen.
      const username = parts[4];
      if (username) {
        return readProfiles(request, env, `username=eq.${encodeURIComponent(username)}&limit=1`);
      }

      // GET: /api/profile/{world} → eigenes Profil
      if (parts[3] && !parts[4]) {
        const world = parts[3];
        return readProfiles(request, env, `world=eq.${pgValue(world)}&order=created_at.desc&limit=50`);
      }
    }

    // ── Profil-Liste (/api/profiles/:world) ──────────────────
    if (path.startsWith('/api/profiles/')) {
      const world = path.split('/')[3];
      const username = url.searchParams.get('username');
      let query = `world=eq.${pgValue(world)}&order=created_at.desc&limit=50`;
      if (username) query += `&username=eq.${encodeURIComponent(username)}`;
      return readProfiles(request, env, query);
    }

    // ── Profil-Sync (/api/sync/*) ─────────────────────────────
    if (path.startsWith('/api/sync')) {
      if (method === 'GET') {
        const userId = url.searchParams.get('userId');
        if (!userId) return jsonResponse({ profile: null });
        if (!UUID_RE.test(userId)) return jsonResponse([]);
        return readProfiles(request, env, `id=eq.${pgValue(userId)}&limit=1`);
      }
      if (method === 'POST') {
        try {
          const body = await request.json();
          const anonKey = env.SUPABASE_ANON_KEY || '';
          const authHeader = request.headers.get('Authorization') || `Bearer ${anonKey}`;
          const res = await fetch(`${SUPABASE_URL}/rest/v1/profiles`, {
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
              'apikey': anonKey,
              'Authorization': authHeader,
              // Private columns are not readable by app keys (v205).
              'Prefer': 'return=minimal,resolution=merge-duplicates',
            },
            body: JSON.stringify(body),
          });
          return jsonResponse({ success: res.ok, profile: null });
        } catch (e) {
          return errorResponse(`Sync-Fehler: ${e.message}`);
        }
      }
    }
    return NO_MATCH;
}
