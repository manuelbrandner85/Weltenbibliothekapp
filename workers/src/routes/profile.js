import { findBlacklistedIdentity } from '../lib/admin-helpers.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';
import { proxyToSupabase } from '../lib/supabase.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleProfileRoutes(request, env, ctx, url, path, method) {

    // ── Profil (einzeln nach Username) ────────────────────────
    // ── Profil per userId Query (/api/profile/get?userId=xxx) ──
    if (path === '/api/profile/get' && method === 'GET') {
      const userId = url.searchParams.get('userId');
      if (userId) {
        const supaPath = `/rest/v1/profiles?select=*&id=eq.${encodeURIComponent(userId)}&limit=1`;
        return proxyToSupabase(request, env, supaPath, 'GET');
      }
      return errorResponse('userId parameter required');
    }

    if (path.startsWith('/api/profile/')) {
      const parts = path.split('/'); // /api/profile/{world}/{username}

      // POST: Profil speichern (username-based auth, kein Supabase Auth nötig)
      if (method === 'POST' && (parts[3] === 'materie' || parts[3] === 'energie') && parts.length === 4) {
        try {
          const body = await request.json();
          const world = parts[3];
          if (!body.world) body.world = world;

          // Admin-Passwort-Prüfung — env.ROOT_ADMIN_PASSWORD via
          // `wrangler secret put ROOT_ADMIN_PASSWORD`. Fallback auf alten
          // v95: Kein hardcoded Fallback-Passwort mehr -- wenn das Secret
          // ROOT_ADMIN_PASSWORD fehlt, ist der Root-Admin-Login deaktiviert.
          // Bei fehlendem Secret wird ein 503 zurueckgegeben statt eines
          // bekannten Passworts zu akzeptieren.
          const ADMIN_USERNAME = 'weltenbibliothek';
          const ADMIN_PASSWORD = env.ROOT_ADMIN_PASSWORD;
          if (body.username && body.username.toLowerCase() === ADMIN_USERNAME) {
            if (!ADMIN_PASSWORD) {
              return jsonResponse({
                success: false,
                error: 'Root-Admin-Login serverseitig nicht konfiguriert. ' +
                       'ROOT_ADMIN_PASSWORD muss via wrangler secret gesetzt werden.',
              }, 503);
            }
            if (!body.password || body.password !== ADMIN_PASSWORD) {
              return jsonResponse({ success: false, error: 'Falsches Admin-Passwort.' }, 403);
            }
          }
          // Passwort nicht in die DB schreiben
          delete body.password;

          // v5.44.3: InvisibleAuth-User schicken ihre client-generierte ID
          // im Feld 'userId'. Mappe auf profiles.legacy_user_id.
          const incomingUserId = body.userId || body.user_id || body.id;
          let legacyUserId = null;
          let knownUuid = null;
          if (incomingUserId && typeof incomingUserId === 'string') {
            const looksLikeUuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(incomingUserId);
            if (looksLikeUuid) knownUuid = incomingUserId;
            else legacyUserId = incomingUserId;
          }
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
          let existing = null;
          if (knownUuid) {
            const lookup = await fetch(
              `${SUPABASE_URL}/rest/v1/profiles?select=id,username,role,legacy_user_id&id=eq.${knownUuid}&limit=1`,
              { headers: { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` } }
            );
            const arr = await lookup.json().catch(() => []);
            if (Array.isArray(arr) && arr.length > 0) existing = arr[0];
          }
          if (!existing && legacyUserId) {
            const lookup = await fetch(
              `${SUPABASE_URL}/rest/v1/profiles?select=id,username,role,legacy_user_id&legacy_user_id=eq.${encodeURIComponent(legacyUserId)}&limit=1`,
              { headers: { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` } }
            );
            const arr = await lookup.json().catch(() => []);
            if (Array.isArray(arr) && arr.length > 0) existing = arr[0];
          }

          // The main account signs in without an id. Its password is checked above.
          if (!existing && body.username && body.username.toLowerCase() === ADMIN_USERNAME) {
            const lookup = await fetch(
              `${SUPABASE_URL}/rest/v1/profiles?select=id,username,role,legacy_user_id&username=ilike.${ADMIN_USERNAME}&limit=10`,
              { headers: { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` } }
            );
            const arr = await lookup.json().catch(() => []);
            if (Array.isArray(arr)) existing = arr.find((p) => p.role === 'root_admin') || arr[0] || null;
            if (existing) body.username = existing.username;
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
                error: 'Dieser Account wurde geloescht. Eine Neuanmeldung mit ' +
                       'diesen Daten ist gesperrt. Du kannst eine Freischaltung ' +
                       'beantragen.',
                reactivation_status: hit.reactivation_status || 'blocked',
              }, 403);
            }
          }

          let res;
          if (existing) {
            // UPDATE: username NIE veraendern (immutable). Root-Admin-Sonderfall
            // wird durch DB-Trigger gehandled - wir lassen username sicherheits-
            // halber im PATCH-Body komplett raus.
            const isRootAdmin = (existing.role || '').toLowerCase().replace('-', '_') === 'root_admin';
            const patchBody = { ...body };
            if (!isRootAdmin) {
              if (!unnamed || !patchBody.username) delete patchBody.username;
              delete patchBody.legacy_user_id; // legacy_user_id ist auch immutable
            }
            const patch = () => fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${existing.id}`, {
              method: 'PATCH',
              headers: {
                'Content-Type': 'application/json',
                'apikey': serviceKey,
                'Authorization': `Bearer ${serviceKey}`,
                'Prefer': 'return=representation',
              },
              body: JSON.stringify(patchBody),
            });
            res = await patch();
            if (res.status === 409 && patchBody.username) {
              // Name taken: keep the rest, show it as the display name.
              patchBody.display_name = patchBody.display_name || patchBody.username;
              delete patchBody.username;
              res = await patch();
            }
          } else {
            // INSERT: neuer User, alles inkl. username erlaubt.
            const insertBody = { ...body };
            if (legacyUserId) insertBody.legacy_user_id = legacyUserId;
            // Neue Profile bekommen explizit role='user'.
            insertBody.role = 'user';
            res = await fetch(`${SUPABASE_URL}/rest/v1/profiles`, {
              method: 'POST',
              headers: {
                'Content-Type': 'application/json',
                'apikey': serviceKey,
                'Authorization': `Bearer ${serviceKey}`,
                'Prefer': 'return=representation',
              },
              body: JSON.stringify(insertBody),
            });
          }
          const data = await res.json().catch(() => ({}));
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
          return jsonResponse(data, res.status < 300 ? 200 : res.status);
        } catch (e) {
          return errorResponse(`Profil-Speicher-Fehler: ${e.message}`);
        }
      }

      // ── POST /api/profile/username-change-request (v92) ────────────────
      // Body: { userId, requested_username, reason? }
      // Erlaubt User einen Username-Wechsel zu beantragen. Pro User max
      // 1 pending Request gleichzeitig (DB-Constraint).
      if (method === 'POST' && parts[3] === 'username-change-request' && parts.length === 4) {
        try {
          const body = await request.json().catch(() => ({}));
          const incomingUserId = body.userId || body.user_id;
          const requested = String(body.requested_username || '').trim();
          const reason = String(body.reason || '').slice(0, 500);

          if (!incomingUserId) return errorResponse('userId fehlt', 400);
          if (!requested || requested.length < 3 || requested.length > 32) {
            return errorResponse('requested_username muss 3-32 Zeichen sein', 400);
          }
          if (!/^[a-zA-Z0-9_.\-]+$/.test(requested)) {
            return errorResponse(
              'requested_username darf nur Buchstaben/Zahlen/._- enthalten', 400
            );
          }

          const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY;
          const svcH = { 'Content-Type': 'application/json', 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` };

          // Lookup Profil
          const looksLikeUuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(incomingUserId);
          const lookupCol = looksLikeUuid ? 'id' : 'legacy_user_id';
          const lookup = await fetch(
            `${SUPABASE_URL}/rest/v1/profiles?select=id,username,legacy_user_id,role&${lookupCol}=eq.${encodeURIComponent(incomingUserId)}&limit=1`,
            { headers: svcH }
          );
          const arr = await lookup.json().catch(() => []);
          const profile = Array.isArray(arr) && arr.length > 0 ? arr[0] : null;
          if (!profile) return errorResponse('Profil nicht gefunden', 404);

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
          const incomingUserId = url.searchParams.get('userId');
          if (!incomingUserId) return errorResponse('userId fehlt', 400);
          const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY;
          const looksLikeUuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(incomingUserId);
          const lookupCol = looksLikeUuid ? 'profile_id' : 'legacy_user_id';
          const r = await fetch(
            `${SUPABASE_URL}/rest/v1/username_change_requests?select=*&${lookupCol}=eq.${encodeURIComponent(incomingUserId)}&status=eq.pending&limit=1`,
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
        const supaPath = `/rest/v1/profiles?select=*&username=eq.${encodeURIComponent(username)}&limit=1`;
        return proxyToSupabase(request, env, supaPath, 'GET');
      }

      // GET: /api/profile/{world} → eigenes Profil
      if (parts[3] && !parts[4]) {
        const world = parts[3];
        const supaPath = `/rest/v1/profiles?select=*&world=eq.${world}&order=created_at.desc&limit=50`;
        return proxyToSupabase(request, env, supaPath, 'GET');
      }
    }

    // ── Profil-Liste (/api/profiles/:world) ──────────────────
    if (path.startsWith('/api/profiles/')) {
      const world = path.split('/')[3];
      const username = url.searchParams.get('username');
      let supaPath = `/rest/v1/profiles?select=*&world=eq.${world}&order=created_at.desc&limit=50`;
      if (username) supaPath += `&username=eq.${encodeURIComponent(username)}`;
      return proxyToSupabase(request, env, supaPath, 'GET');
    }

    // ── Profil-Sync (/api/sync/*) ─────────────────────────────
    if (path.startsWith('/api/sync')) {
      if (method === 'GET') {
        const userId = url.searchParams.get('userId');
        if (!userId) return jsonResponse({ profile: null });
        const supaPath = `/rest/v1/profiles?select=*&id=eq.${userId}&limit=1`;
        return proxyToSupabase(request, env, supaPath, 'GET');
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
              'Prefer': 'return=representation,resolution=merge-duplicates',
            },
            body: JSON.stringify(body),
          });
          const data = await res.json().catch(() => ({}));
          return jsonResponse({ success: res.ok, profile: Array.isArray(data) ? data[0] : data });
        } catch (e) {
          return errorResponse(`Sync-Fehler: ${e.message}`);
        }
      }
    }
    return NO_MATCH;
}
