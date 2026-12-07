import { verifyAdminCaller } from '../lib/auth.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';
import { dispatchPushQueue } from '../lib/push.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleLivekitRoutes(request, env, ctx, url, path, method) {

    // ── LiveKit Token ─────────────────────────────────────────
    // POST /api/livekit/token   { roomName, displayName? }
    // Auth: Bearer <Supabase-Access-Token>
    //
    // Generiert ein LiveKit-AccessToken (HMAC-SHA256-JWT) das exakt der
    // Mensaena-Implementierung entspricht: identity = user.id, name = displayName,
    // ttl = 4h, grants: roomJoin/canPublish/canSubscribe/canPublishData +
    // canPublishSources für Camera/Microphone/Screen-Share.
    //
    // Server-Secrets als Wrangler-Secret:
    //   wrangler secret put LIVEKIT_API_KEY
    //   wrangler secret put LIVEKIT_API_SECRET
    //   wrangler secret put LIVEKIT_URL  (optional — sonst returned der Endpoint
    //                                     leeren String und Client nutzt seinen eigenen)
    if (path === '/api/livekit/token' && method === 'POST') {
      try {
        // Body zuerst parsen — clientGuestId wird auch im Guest-Modus gebraucht
        const body = await request.json().catch(() => ({}));
        const roomName = body.roomName;
        if (!roomName || typeof roomName !== 'string') {
          return jsonResponse({ error: 'roomName fehlt' }, 400);
        }

        // ── Auth-Modus ermitteln ──────────────────────────────────────
        // 1) User-Modus: Bearer ist gültiger Supabase-Access-Token
        // 2) Guest-Modus: Bearer fehlt ODER ist nur Anon-Key → identity
        //    aus clientGuestId. Damit können sich auch nicht-eingeloggte
        //    User in den Sprach-Anruf wählen (Polished UX-Anforderung).
        let identity = null;
        let displayName = body.displayName;
        let isGuest = true;

        const authHeader = request.headers.get('Authorization') || '';
        const anonKey = env.SUPABASE_ANON_KEY || '';
        if (authHeader.startsWith('Bearer ')) {
          const supabaseToken = authHeader.slice(7);
          // Anon-Key als Bearer = guest-mode (kein Round-Trip zu /auth/v1/user)
          if (supabaseToken && supabaseToken !== anonKey) {
            try {
              const userRes = await fetch(`${SUPABASE_URL}/auth/v1/user`, {
                headers: {
                  'apikey': anonKey,
                  'Authorization': `Bearer ${supabaseToken}`,
                },
              });
              if (userRes.ok) {
                const user = await userRes.json();
                if (user && user.id) {
                  identity = user.id;
                  isGuest = false;
                  const meta = user.user_metadata || {};
                  if (!displayName) {
                    displayName = meta.username
                      || meta.display_name
                      || (user.email ? user.email.split('@')[0] : null);
                  }
                }
              }
            } catch (_) {
              // Network-Fehler beim Auth-Lookup → Guest-Fallback
            }
          }
        }

        if (isGuest) {
          // Guest-Modus: stabile Identity aus clientGuestId (vom Client als
          // SharedPreferences-UUID generiert, persistent über App-Restarts).
          const guestId = (body.clientGuestId || '').toString().trim();
          if (!guestId || guestId.length < 8) {
            return jsonResponse(
              { error: 'clientGuestId fehlt (für Gast-Modus erforderlich)' },
              400,
            );
          }
          identity = `guest-${guestId}`;
        }

        if (!displayName) displayName = 'Mitglied';

        const apiKey = env.LIVEKIT_API_KEY;
        const apiSecret = env.LIVEKIT_API_SECRET;
        if (!apiKey || !apiSecret) {
          return jsonResponse(
            { error: 'LiveKit ist serverseitig nicht konfiguriert' },
            503,
          );
        }

        // base64url-Encoding (RFC 7515) — JWT-Header/Payload/Signature
        // UTF-8-sicher: btoa() wirft bei Multi-Byte-Chars (z.B. Umlauten in
        // Display-Namen). Wir encoden zuerst zu Bytes, dann btoa über Latin-1.
        const enc = new TextEncoder();
        const b64urlBytes = (bytes) => btoa(String.fromCharCode(...bytes))
          .replace(/=/g, '').replace(/\+/g, '-').replace(/\//g, '_');
        const b64url = (str) => b64urlBytes(enc.encode(str));

        const header = b64url(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
        const now = Math.floor(Date.now() / 1000);
        const payload = b64url(JSON.stringify({
          iss: apiKey,
          sub: identity,
          name: displayName,
          nbf: now,
          exp: now + 14400, // 4 Stunden — wie Mensaena
          video: {
            roomJoin: true,
            room: roomName,
            canPublish: true,
            canSubscribe: true,
            canPublishData: true,
            canPublishSources: [
              'camera',
              'microphone',
              'screen_share',
              'screen_share_audio',
            ],
          },
        }));

        // HMAC-SHA256 Signatur — nutzt denselben TextEncoder wie b64url
        const key = await crypto.subtle.importKey(
          'raw',
          enc.encode(apiSecret),
          { name: 'HMAC', hash: 'SHA-256' },
          false,
          ['sign'],
        );
        const sigBytes = await crypto.subtle.sign(
          'HMAC',
          key,
          enc.encode(`${header}.${payload}`),
        );
        // Signatur sind raw Bytes — b64urlBytes direkt verwenden, NICHT b64url
        // (das würde durch UTF-8-Encoding Bytes >127 zu Multi-Byte expandieren).
        const signature = b64urlBytes(new Uint8Array(sigBytes));

        return jsonResponse({
          token: `${header}.${payload}.${signature}`,
          url: env.LIVEKIT_URL || '',
        });
      } catch (e) {
        return errorResponse(`LiveKit Token-Generierung fehlgeschlagen: ${e.message}`);
      }
    }

    // ── LiveKit Recording (Egress) ────────────────────────────
    // POST /api/livekit/recording/start   { roomName }
    // POST /api/livekit/recording/stop    { egressId }
    //
    // Benötigt LiveKit Egress Runner auf dem VPS + optional R2-Credentials:
    //   wrangler secret put LIVEKIT_EGRESS_S3_ENDPOINT   (z.B. https://<accountid>.r2.cloudflarestorage.com)
    //   wrangler secret put LIVEKIT_EGRESS_S3_BUCKET
    //   wrangler secret put LIVEKIT_EGRESS_S3_ACCESS_KEY
    //   wrangler secret put LIVEKIT_EGRESS_S3_SECRET
    //
    // Ohne S3-Credentials → lokale Datei-Ausgabe (Pfad: /recordings/<room>-<ts>.mp4)
    if (path === '/api/livekit/recording/start' && method === 'POST') {
      try {
        const body = await request.json().catch(() => ({}));
        const roomName = body.roomName;
        if (!roomName) return jsonResponse({ error: 'roomName fehlt' }, 400);

        const apiKey = env.LIVEKIT_API_KEY;
        const apiSecret = env.LIVEKIT_API_SECRET;
        const livekitUrl = (env.LIVEKIT_URL || '').replace(/^wss?:\/\//, 'https://');
        if (!apiKey || !apiSecret || !livekitUrl) {
          return jsonResponse({ error: 'LiveKit serverseitig nicht konfiguriert' }, 503);
        }

        // Admin-JWT für Egress API (roomAdmin-Grant)
        const enc = new TextEncoder();
        const b64urlBytes = (bytes) => btoa(String.fromCharCode(...bytes))
          .replace(/=/g, '').replace(/\+/g, '-').replace(/\//g, '_');
        const b64url = (str) => b64urlBytes(enc.encode(str));
        const now = Math.floor(Date.now() / 1000);
        const header = b64url(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
        const payload = b64url(JSON.stringify({
          iss: apiKey,
          sub: 'recording-service',
          nbf: now,
          exp: now + 3600,
          video: { roomAdmin: true, room: roomName },
        }));
        const key = await crypto.subtle.importKey(
          'raw', enc.encode(apiSecret),
          { name: 'HMAC', hash: 'SHA-256' }, false, ['sign'],
        );
        const sigBytes = await crypto.subtle.sign('HMAC', key, enc.encode(`${header}.${payload}`));
        const adminJwt = `${header}.${payload}.${b64urlBytes(new Uint8Array(sigBytes))}`;

        // Egress-Output: R2/S3 wenn konfiguriert, sonst lokale Datei
        const ts = Date.now();
        const filepath = `${roomName}-${ts}.mp4`;
        let output;
        if (env.LIVEKIT_EGRESS_S3_BUCKET && env.LIVEKIT_EGRESS_S3_ACCESS_KEY) {
          output = {
            file_type: 1, // MP4
            filepath,
            s3: {
              access_key: env.LIVEKIT_EGRESS_S3_ACCESS_KEY,
              secret: env.LIVEKIT_EGRESS_S3_SECRET || '',
              bucket: env.LIVEKIT_EGRESS_S3_BUCKET,
              endpoint: env.LIVEKIT_EGRESS_S3_ENDPOINT || '',
              region: 'auto',
            },
          };
        } else {
          // Lokale Datei auf dem LiveKit-Server (nur für Dev/Test)
          output = { file_type: 1, filepath: `/recordings/${filepath}` };
        }

        const egressRes = await fetch(
          `${livekitUrl}/twirp/livekit.Egress/StartRoomCompositeEgress`,
          {
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
              'Authorization': `Bearer ${adminJwt}`,
            },
            body: JSON.stringify({ room_name: roomName, file: output }),
          },
        );

        const egressBody = await egressRes.json().catch(() => ({}));
        if (!egressRes.ok) {
          return jsonResponse(
            { error: egressBody.message || `Egress-Fehler ${egressRes.status}` },
            502,
          );
        }

        return jsonResponse({
          egressId: egressBody.egress_id,
          status: egressBody.status,
          filepath,
        });
      } catch (e) {
        return errorResponse(`Recording-Start fehlgeschlagen: ${e.message}`);
      }
    }

    if (path === '/api/livekit/recording/stop' && method === 'POST') {
      try {
        const body = await request.json().catch(() => ({}));
        const egressId = body.egressId;
        if (!egressId) return jsonResponse({ error: 'egressId fehlt' }, 400);

        const apiKey = env.LIVEKIT_API_KEY;
        const apiSecret = env.LIVEKIT_API_SECRET;
        const livekitUrl = (env.LIVEKIT_URL || '').replace(/^wss?:\/\//, 'https://');
        if (!apiKey || !apiSecret || !livekitUrl) {
          return jsonResponse({ error: 'LiveKit serverseitig nicht konfiguriert' }, 503);
        }

        const enc = new TextEncoder();
        const b64urlBytes = (bytes) => btoa(String.fromCharCode(...bytes))
          .replace(/=/g, '').replace(/\+/g, '-').replace(/\//g, '_');
        const b64url = (str) => b64urlBytes(enc.encode(str));
        const now = Math.floor(Date.now() / 1000);
        const header = b64url(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
        const payload = b64url(JSON.stringify({
          iss: apiKey,
          sub: 'recording-service',
          nbf: now,
          exp: now + 600,
          video: { roomAdmin: true },
        }));
        const key = await crypto.subtle.importKey(
          'raw', enc.encode(apiSecret),
          { name: 'HMAC', hash: 'SHA-256' }, false, ['sign'],
        );
        const sigBytes = await crypto.subtle.sign('HMAC', key, enc.encode(`${header}.${payload}`));
        const adminJwt = `${header}.${payload}.${b64urlBytes(new Uint8Array(sigBytes))}`;

        const stopRes = await fetch(
          `${livekitUrl}/twirp/livekit.Egress/StopEgress`,
          {
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
              'Authorization': `Bearer ${adminJwt}`,
            },
            body: JSON.stringify({ egress_id: egressId }),
          },
        );

        if (!stopRes.ok) {
          const errBody = await stopRes.json().catch(() => ({}));
          return jsonResponse(
            { error: errBody.message || `Egress-Stop-Fehler ${stopRes.status}` },
            502,
          );
        }

        return jsonResponse({ status: 'stopped' });
      } catch (e) {
        return errorResponse(`Recording-Stop fehlgeschlagen: ${e.message}`);
      }
    }

    // ── LiveKit Moderation (Kick / Mute) ──────────────────────
    // POST /api/livekit/moderate
    //   Body: { roomName, identity, action: 'kick'|'mute'|'unmute', adminUsername }
    //
    // Admin/Moderator-only. Re-prüft die Rolle serverseitig gegen profiles.role
    // (verhindert dass ein normaler User per curl Teilnehmer rauswirft).
    //
    // - kick:   livekit.RoomService/RemoveParticipant
    // - mute:   ListParticipants → audio-track-sid → MutePublishedTrack(true)
    //           PLUS UpdateParticipant(permission.can_publish=false), damit
    //           der User keinen NEUEN Track publishen kann (echtes Publish-
    //           Verbot, nicht nur das Abklemmen des aktuellen Tracks).
    // - unmute: MutePublishedTrack(false) + UpdateParticipant(can_publish=true)
    //
    // Jede erfolgreiche Aktion wird in admin_audit_log persistiert.
    if (path === '/api/livekit/moderate' && method === 'POST') {
      try {
        const body = await request.json().catch(() => ({}));
        const { roomName, identity, action } = body;
        if (!roomName || !identity || !action) {
          return jsonResponse({ error: 'roomName, identity, action erforderlich' }, 400);
        }
        if (!['kick', 'mute', 'unmute'].includes(action)) {
          return jsonResponse({ error: 'action muss kick|mute|unmute sein' }, 400);
        }

        const apiKey = env.LIVEKIT_API_KEY;
        const apiSecret = env.LIVEKIT_API_SECRET;
        const livekitUrl = (env.LIVEKIT_URL || '').replace(/^wss?:\/\//, 'https://');
        if (!apiKey || !apiSecret || !livekitUrl) {
          return jsonResponse({ error: 'LiveKit serverseitig nicht konfiguriert' }, 503);
        }

        // 1) Caller must prove admin/moderator via HMAC headers. The old
        //    check trusted body.adminUsername, so anyone could kick/mute
        //    by sending a known admin's name.
        const modCaller = await verifyAdminCaller(request, env);
        const allowedRoles = ['root_admin', 'admin', 'moderator'];
        if (!modCaller || !allowedRoles.includes(modCaller.role)) {
          return jsonResponse({ error: 'Keine Berechtigung' }, 403);
        }
        const adminUsername = modCaller.username;
        const svcKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY || '';
        const svcAuthHeaders = {
          'apikey': svcKey,
          'Authorization': `Bearer ${svcKey}`,
          'Content-Type': 'application/json',
        };

        // 2) Admin-JWT für RoomService (roomAdmin-Grant auf dem konkreten Raum).
        const enc = new TextEncoder();
        const b64urlBytes = (bytes) => btoa(String.fromCharCode(...bytes))
          .replace(/=/g, '').replace(/\+/g, '-').replace(/\//g, '_');
        const b64url = (str) => b64urlBytes(enc.encode(str));
        const now = Math.floor(Date.now() / 1000);
        const header = b64url(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
        const payload = b64url(JSON.stringify({
          iss: apiKey,
          sub: 'moderation-' + adminUsername.toLowerCase(),
          nbf: now,
          exp: now + 300,
          video: { roomAdmin: true, room: roomName },
        }));
        const key = await crypto.subtle.importKey(
          'raw', enc.encode(apiSecret),
          { name: 'HMAC', hash: 'SHA-256' }, false, ['sign'],
        );
        const sigBytes = await crypto.subtle.sign('HMAC', key, enc.encode(`${header}.${payload}`));
        const adminJwt = `${header}.${payload}.${b64urlBytes(new Uint8Array(sigBytes))}`;

        const lkHeaders = {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${adminJwt}`,
        };
        const twirp = (rpc) => `${livekitUrl}/twirp/livekit.RoomService/${rpc}`;

        // Welt aus roomName ableiten (z.B. 'wb-materie-politik' → 'materie').
        // Fallback null, wenn Pattern nicht passt.
        let derivedWorld = null;
        const wMatch = String(roomName).match(/(?:^|-)(materie|energie|vorhang|ursprung)(?:-|$)/);
        if (wMatch) derivedWorld = wMatch[1];

        // Audit-Log-Schreiber: fire-and-forget, blockiert die Antwort nicht.
        // Schema: admin_audit_log mit jsonb 'details' für Extras (track_sid,
        // can_publish flag, etc).
        const writeAudit = async (act, targetUsername, details) => {
          try {
            await fetch(`${SUPABASE_URL}/rest/v1/admin_audit_log`, {
              method: 'POST',
              headers: { ...svcAuthHeaders, 'Prefer': 'return=minimal' },
              body: JSON.stringify({
                admin_username: adminUsername,
                action: act,
                target_identity: identity,
                target_username: targetUsername || null,
                room_name: roomName,
                world: derivedWorld,
                details: details || {},
              }),
            });
          } catch (_) { /* audit darf nie den Haupt-Flow stoppen */ }
        };

        // Best-effort: User-Name zum Identity finden (für lesbare Audit-Zeilen).
        const lookupUsername = async () => {
          try {
            const r = await fetch(
              `${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(identity)}&select=username&limit=1`,
              { headers: svcAuthHeaders },
            );
            const arr = await r.json().catch(() => []);
            return Array.isArray(arr) && arr[0] ? arr[0].username : null;
          } catch (_) { return null; }
        };

        // 3a) KICK
        if (action === 'kick') {
          const res = await fetch(twirp('RemoveParticipant'), {
            method: 'POST',
            headers: lkHeaders,
            body: JSON.stringify({ room: roomName, identity }),
          });
          if (!res.ok) {
            const errBody = await res.json().catch(() => ({}));
            return jsonResponse({ error: errBody.message || `Kick fehlgeschlagen (HTTP ${res.status})` }, 502);
          }
          const targetUsername = await lookupUsername();
          await writeAudit('livekit_kick', targetUsername, {});
          return jsonResponse({ success: true, action: 'kick', identity });
        }

        // 3b) MUTE / UNMUTE
        // Erst Participant + audio-track-sid ermitteln; dann sowohl
        // MutePublishedTrack (klemmt aktuellen Track) als auch
        // UpdateParticipant (verbietet/erlaubt neues Publishen) absetzen.
        const muting = action === 'mute';

        const listRes = await fetch(twirp('ListParticipants'), {
          method: 'POST',
          headers: lkHeaders,
          body: JSON.stringify({ room: roomName }),
        });
        if (!listRes.ok) {
          const errBody = await listRes.json().catch(() => ({}));
          return jsonResponse({ error: errBody.message || `ListParticipants fehlgeschlagen (HTTP ${listRes.status})` }, 502);
        }
        const listBody = await listRes.json().catch(() => ({}));
        const participants = listBody.participants || [];
        const target = participants.find((p) => p.identity === identity);
        if (!target) {
          return jsonResponse({ error: 'Teilnehmer nicht im Raum gefunden' }, 404);
        }

        // a) Aktuellen Audio-Track muten/unmuten (nice-to-have — fehlt nur
        //    wenn der User gerade nicht publisht).
        const audioTrack = (target.tracks || []).find((t) => t.type === 'AUDIO' || t.type === 0);
        let trackSid = null;
        let trackWarn = null;
        if (audioTrack && audioTrack.sid) {
          trackSid = audioTrack.sid;
          const muteRes = await fetch(twirp('MutePublishedTrack'), {
            method: 'POST',
            headers: lkHeaders,
            body: JSON.stringify({
              room: roomName,
              identity,
              track_sid: trackSid,
              muted: muting,
            }),
          });
          if (!muteRes.ok) {
            const errBody = await muteRes.json().catch(() => ({}));
            return jsonResponse({ error: errBody.message || `Mute fehlgeschlagen (HTTP ${muteRes.status})` }, 502);
          }
        } else {
          trackWarn = 'kein aktiver Audio-Track — nur Publish-Permission aktualisiert';
        }

        // b) Publish-Permission auf can_publish=false/true setzen.
        //    Diese existing-permission-Felder müssen ALLE mitgesendet werden
        //    weil LiveKit den ganzen Permission-Block ersetzt.
        const existingPerm = target.permission || {};
        const newPerm = {
          ...existingPerm,
          can_publish: !muting,                              // Kern dieser Änderung
          can_subscribe: existingPerm.can_subscribe ?? true,
          can_publish_data: existingPerm.can_publish_data ?? true,
          hidden: existingPerm.hidden ?? false,
          recorder: existingPerm.recorder ?? false,
        };
        const updRes = await fetch(twirp('UpdateParticipant'), {
          method: 'POST',
          headers: lkHeaders,
          body: JSON.stringify({
            room: roomName,
            identity,
            permission: newPerm,
          }),
        });
        if (!updRes.ok) {
          const errBody = await updRes.json().catch(() => ({}));
          return jsonResponse({
            error: errBody.message || `UpdateParticipant fehlgeschlagen (HTTP ${updRes.status})`,
          }, 502);
        }

        const targetUsername = await lookupUsername();
        await writeAudit(
          muting ? 'livekit_mute' : 'livekit_unmute',
          targetUsername,
          { track_sid: trackSid, can_publish: !muting, warn: trackWarn },
        );

        return jsonResponse({
          success: true,
          action,
          identity,
          track_sid: trackSid,
          can_publish: !muting,
          warn: trackWarn,
        });
      } catch (e) {
        return errorResponse(`Moderation fehlgeschlagen: ${e.message}`);
      }
    }

    // ── Voice-Session Tracking ────────────────────────────────
    // POST /api/voice/session/join   { roomName, world, userId, username, displayName }
    // POST /api/voice/session/leave  { sessionId }
    // GET  /api/voice/sessions?world=materie  → aktive Sessions

    if (path === '/api/voice/session/join' && method === 'POST') {
      try {
        const body = await request.json().catch(() => ({}));
        const { roomName, world, userId, username, displayName } = body;
        if (!roomName || !world) return errorResponse('roomName + world erforderlich', 400);

        const anonKey = env.SUPABASE_ANON_KEY || '';
        const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || anonKey;

        const res = await fetch(
          `${SUPABASE_URL}/rest/v1/voice_sessions`,
          {
            method: 'POST',
            headers: {
              'apikey': anonKey,
              'Authorization': `Bearer ${serviceKey}`,
              'Content-Type': 'application/json',
              'Prefer': 'return=representation',
            },
            body: JSON.stringify({
              room_name: roomName,
              world,
              user_id: userId || null,
              username: username || 'Unbekannt',
              display_name: displayName || username || 'Unbekannt',
              is_active: true,
            }),
          }
        );
        const data = await res.json().catch(() => []);
        return jsonResponse(Array.isArray(data) ? data[0] : data);
      } catch (e) {
        return errorResponse(`Session-Join-Fehler: ${e.message}`);
      }
    }

    if (path === '/api/voice/session/leave' && method === 'POST') {
      try {
        const body = await request.json().catch(() => ({}));
        const { sessionId, userId, roomName } = body;

        const anonKey = env.SUPABASE_ANON_KEY || '';
        const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || anonKey;

        // Session per ID oder per userId+roomName beenden
        let queryStr = sessionId
          ? `id=eq.${encodeURIComponent(sessionId)}`
          : `user_id=eq.${encodeURIComponent(userId)}&room_name=eq.${encodeURIComponent(roomName)}&is_active=eq.true`;

        await fetch(
          `${SUPABASE_URL}/rest/v1/voice_sessions?${queryStr}`,
          {
            method: 'PATCH',
            headers: {
              'apikey': anonKey,
              'Authorization': `Bearer ${serviceKey}`,
              'Content-Type': 'application/json',
              'Prefer': 'return=minimal',
            },
            body: JSON.stringify({ is_active: false, left_at: new Date().toISOString() }),
          }
        );
        return jsonResponse({ status: 'left' });
      } catch (e) {
        return errorResponse(`Session-Leave-Fehler: ${e.message}`);
      }
    }

    if (path === '/api/voice/sessions' && method === 'GET') {
      try {
        const world = url.searchParams.get('world') || '';
        const anonKey = env.SUPABASE_ANON_KEY || '';
        const worldFilter = world ? `&world=eq.${encodeURIComponent(world)}` : '';
        const res = await fetch(
          `${SUPABASE_URL}/rest/v1/voice_sessions?is_active=eq.true${worldFilter}&select=id,room_name,world,username,display_name,joined_at&order=joined_at.desc`,
          { headers: { 'apikey': anonKey, 'Authorization': `Bearer ${anonKey}` } }
        );
        const data = await res.json().catch(() => []);
        return jsonResponse(data);
      } catch (e) {
        return errorResponse(`Session-List-Fehler: ${e.message}`);
      }
    }

    // ── Presence: online users (for livestream invite picker) ──
    // GET /api/presence/online?exclude=<user_id>
    // Returns app users with last_seen_at within the last 15 minutes.
    if (path === '/api/presence/online' && method === 'GET') {
      try {
        const anonKey = env.SUPABASE_ANON_KEY || '';
        const excludeId = url.searchParams.get('exclude') || '';
        const cutoff = new Date(Date.now() - 15 * 60 * 1000).toISOString();
        const res = await fetch(
          `${SUPABASE_URL}/rest/v1/profiles?select=id,username,avatar_url,last_seen_at` +
            `&last_seen_at=gte.${encodeURIComponent(cutoff)}` +
            `&username=not.is.null` +
            `&order=last_seen_at.desc&limit=50`,
          { headers: { 'apikey': anonKey, 'Authorization': `Bearer ${anonKey}` } }
        );
        const rows = await res.json().catch(() => []);
        const safe = Array.isArray(rows) ? rows : [];
        const users = safe
          .filter((p) => String(p.id) !== excludeId)
          .map((p) => ({
            user_id: p.id,
            username: p.username,
            avatar_url: p.avatar_url || null,
            last_seen: p.last_seen_at || null,
          }));
        return jsonResponse({ users, count: users.length });
      } catch (e) {
        return jsonResponse({ users: [], count: 0 });
      }
    }

    // ── LiveKit invite: push notification to selected users ────
    // POST /api/livekit/invite
    // Body: { from_name, room_name, world, target_user_ids: [...] }
    if (path === '/api/livekit/invite' && method === 'POST') {
      const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || '';
      const anonKey = env.SUPABASE_ANON_KEY || '';
      const pushAuth = serviceKey
        ? { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` }
        : { 'apikey': anonKey, 'Authorization': `Bearer ${anonKey}` };
      if (!serviceKey) return errorResponse('SERVICE_ROLE_KEY required', 500);
      try {
        const body = await request.json().catch(() => ({}));
        const fromName = (body?.from_name || '').toString();
        const roomName = (body?.room_name || '').toString().trim();
        const world = (body?.world || '').toString();
        const targetIds = Array.isArray(body?.target_user_ids)
          ? body.target_user_ids
          : [];
        if (!roomName || targetIds.length === 0) {
          return errorResponse('room_name and target_user_ids required', 400);
        }
        // Build one notification_queue row per target. Mirror send-to-user:
        // legacy 'user_' ids use legacy_user_id, UUIDs use user_id.
        const rows = targetIds.map((id) => {
          const base = {
            title: '🎙️ Live-Einladung',
            body: `${fromName || 'Jemand'} lädt dich in einen Live-Call ein`,
            data: { type: 'livekit_invite', room_name: roomName, world, from_name: fromName },
            status: 'pending',
          };
          return String(id).startsWith('user_')
            ? { legacy_user_id: id, ...base }
            : { user_id: id, ...base };
        });
        const ins = await fetch(
          `${SUPABASE_URL}/rest/v1/notification_queue`,
          {
            method: 'POST',
            headers: { ...pushAuth, 'Content-Type': 'application/json', 'Prefer': 'return=minimal' },
            body: JSON.stringify(rows),
          }
        );
        if (!ins.ok) {
          const txt = await ins.text().catch(() => '');
          return errorResponse(`Enqueue ${ins.status}: ${txt.slice(0, 200)}`);
        }
        // Immediate dispatch.
        try {
          await dispatchPushQueue(env, pushAuth);
        } catch (_) {}
        return jsonResponse({ success: true, invited: targetIds.length });
      } catch (e) {
        return errorResponse(`livekit invite failed: ${e.message}`);
      }
    }

    // ── Nutzer-Suche fuer Einladungssheet ─────────────────────
    // GET /api/users/search?q=<query>&limit=20
    // Gibt Nutzerliste zurueck (gefiltert nach Username-Prefix, case-insensitive).
    if (path === '/api/users/search' && method === 'GET') {
      try {
        const q = (url.searchParams.get('q') || '').trim();
        const lim = Math.min(parseInt(url.searchParams.get('limit') || '20', 10), 50);
        const anonKey = env.SUPABASE_ANON_KEY || '';
        const filter = q.length >= 1
          ? `&username=ilike.${encodeURIComponent(q + '*')}`
          : '';
        const res = await fetch(
          `${SUPABASE_URL}/rest/v1/profiles?select=id,username,avatar_url,last_seen_at&username=not.is.null${filter}&order=username.asc&limit=${lim}`,
          { headers: { 'apikey': anonKey, 'Authorization': `Bearer ${anonKey}` } }
        );
        const rows = await res.json().catch(() => []);
        const safe = Array.isArray(rows) ? rows : [];
        const now = Date.now();
        const users = safe.map(p => ({
          user_id: p.id,
          username: p.username,
          avatar_url: p.avatar_url || null,
          is_online: p.last_seen_at
            ? (now - new Date(p.last_seen_at).getTime()) < 15 * 60 * 1000
            : false,
        }));
        return jsonResponse({ users, count: users.length });
      } catch (e) {
        return jsonResponse({ users: [], count: 0 });
      }
    }
    return NO_MATCH;
}
