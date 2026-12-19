import { MEDIA_ROUTE, handleUpload, serveMedia } from '../../media.mjs';
import { verifyAnonJwt } from '../lib/auth.js';
import { pgValue, resolveActor } from '../lib/actor.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';
import { proxyToSupabase } from '../lib/supabase.js';

export const AVATAR_MAX_BYTES = 5 * 1024 * 1024;

/** Base64 to bytes, null when it is not valid base64. */
export function decodeBase64(b64) {
  if (!/^[A-Za-z0-9+/_-]*={0,2}$/.test(b64) || b64.length % 4 === 1) return null;
  try {
    const bin = atob(b64.replace(/-/g, '+').replace(/_/g, '/'));
    const out = new Uint8Array(bin.length);
    for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
    return out;
  } catch (_) {
    return null;
  }
}

/** Picture type from the first bytes: JPEG, PNG or WebP, else null. */
export function imageTypeOf(b) {
  if (!b || b.length < 12) return null;
  if (b[0] === 0xff && b[1] === 0xd8 && b[2] === 0xff) return 'image/jpeg';
  if (b[0] === 0x89 && b[1] === 0x50 && b[2] === 0x4e && b[3] === 0x47) return 'image/png';
  if (b[0] === 0x52 && b[1] === 0x49 && b[2] === 0x46 && b[3] === 0x46 &&
      b[8] === 0x57 && b[9] === 0x45 && b[10] === 0x42 && b[11] === 0x50) return 'image/webp';
  return null;
}

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleMediaRoutes(request, env, ctx, url, path, method) {

    // ── Avatar Upload ─────────────────────────────────────────
    // Unterstützt zwei Formate:
    //   1. multipart/form-data  mit field 'file' oder 'avatar'
    //   2. application/json     mit { user_id, image_data: base64 }  ← Flutter-Client
    if (path === '/api/avatar/upload' && method === 'POST') {
      try {
        const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || '';
        if (!serviceKey) return errorResponse('Hochladen ist gerade nicht möglich.', 503);
        // The picture belongs to the verified caller, never to a user_id from the body.
        const actor = await resolveActor(request, env);
        if (!actor) return errorResponse('Bitte melde dich neu an, dann klappt das Hochladen.', 401, 'auth_required');
        const contentType = request.headers.get('Content-Type') || '';

        let fileBytes;
        if (contentType.includes('application/json')) {
          const body = await request.json().catch(() => null);
          const b64 = String(body?.image_data || body?.imageData || '').replace(/^data:[^,]*,/, '').replace(/\s+/g, '');
          if (!b64) return errorResponse('Kein Bild in der Anfrage.', 400);
          if (b64.length > Math.ceil(AVATAR_MAX_BYTES * 4 / 3) + 4) return errorResponse('Das Bild ist zu groß (höchstens 5 MB).', 413);
          fileBytes = decodeBase64(b64);
          if (!fileBytes) return errorResponse('Das Bild ist beschädigt.', 400);
        } else {
          const formData = await request.formData().catch(() => null);
          const file = formData && (formData.get('file') || formData.get('avatar'));
          if (!file || typeof file.arrayBuffer !== 'function') return errorResponse('Keine Datei', 400);
          if (file.size > AVATAR_MAX_BYTES) return errorResponse('Das Bild ist zu groß (höchstens 5 MB).', 413);
          fileBytes = new Uint8Array(await file.arrayBuffer());
        }
        if (fileBytes.length > AVATAR_MAX_BYTES) return errorResponse('Das Bild ist zu groß (höchstens 5 MB).', 413);
        // The type comes from the file content, not from the client.
        const mimeType = imageTypeOf(fileBytes);
        if (!mimeType) return errorResponse('Nur JPG-, PNG- oder WebP-Bilder.', 415);

        const ownerId = actor.profileId || actor.uid;
        const ext = mimeType === 'image/png' ? 'png' : mimeType === 'image/webp' ? 'webp' : 'jpg';
        const fileName = `${ownerId}/avatar.${ext}`;

        const uploadRes = await fetch(
          `${SUPABASE_URL}/storage/v1/object/avatars/${fileName}`,
          {
            method: 'POST',
            headers: {
              'apikey': serviceKey,
              'Authorization': `Bearer ${serviceKey}`,
              'Content-Type': mimeType,
              'x-upsert': 'true',
            },
            body: fileBytes,
          }
        );
        if (!uploadRes.ok) {
          console.error('avatar upload failed', uploadRes.status);
          return errorResponse('Das Bild konnte nicht gespeichert werden. Bitte gleich noch einmal.', 502);
        }
        const data = await uploadRes.json().catch(() => ({}));
        const publicUrl = `${SUPABASE_URL}/storage/v1/object/public/avatars/${fileName}`;

        if (actor.profileId) {
          await fetch(
            `${SUPABASE_URL}/rest/v1/profiles?id=eq.${pgValue(actor.profileId)}`,
            {
              method: 'PATCH',
              headers: {
                'apikey': serviceKey,
                'Authorization': `Bearer ${serviceKey}`,
                'Content-Type': 'application/json',
                'Prefer': 'return=minimal',
              },
              body: JSON.stringify({ avatar_url: publicUrl }),
            }
          ).catch(() => null);
        }

        // v5.44.7: media_url als kanonisches Feld (Client erwartet das,
        // siehe image_upload_service.dart Zeile 81). avatar_url + url
        // bleiben fuer Rueckwaertskompatibilitaet.
        return jsonResponse({
          ...data,
          media_url: publicUrl,
          avatar_url: publicUrl,
          url: publicUrl,
          path: fileName,
        });
      } catch (e) {
        console.error('avatar upload error', e?.message);
        return errorResponse('Das Bild konnte nicht hochgeladen werden.', 500);
      }
    }

    // ── Avatar abrufen (/api/avatar/:userId) ──────────────────
    if (path.startsWith('/api/avatar/') && !path.includes('upload')) {
      const userId = path.replace('/api/avatar/', '');
      if (userId) {
        const supaPath = `/rest/v1/profiles?select=avatar_url,username&id=eq.${pgValue(userId)}&limit=1`;
        return proxyToSupabase(request, env, supaPath, 'GET');
      }
    }

    // ── Media abrufen (R2) ────────────────────────────────────
    if (path.startsWith(MEDIA_ROUTE) && (method === 'GET' || method === 'HEAD')) {
      return serveMedia(request, env.R2_BUCKET, path.slice(MEDIA_ROUTE.length));
    }

    // ── Media Upload (R2) ─────────────────────────────────────
    if (path === '/api/media/upload' && method === 'POST') {
      const user = await verifyAnonJwt(request, env);
      const result = await handleUpload(request, env.R2_BUCKET, user, 'media', env.UPLOAD_LIMITER);
      return result.status === 200
        ? jsonResponse(result.body)
        : errorResponse(result.body, result.status);
    }

    // ── Inline Tools (alle Tool-Daten in Supabase) ────────────
    if (path.startsWith('/api/tools/')) {
      const toolPath = path.replace('/api/tools/', '');
      const parts = toolPath.split('/');
      // Unterstützt: /api/tools/{toolName} UND /api/tools/{world}/{toolName}
      const toolName = (parts.length >= 2 && (parts[0] === 'energie' || parts[0] === 'materie'))
        ? parts[1]   // z.B. /api/tools/energie/meditation → 'meditation'
        : parts[0];  // z.B. /api/tools/artefakte         → 'artefakte'

      // Tool-Tabellen-Mapping (/api/tools/{name})
      const toolTableMap = {
        // Bestehende Tools (v10)
        'artefakte':        'tool_artefakte',
        'chakra-readings':  'tool_chakra_readings',
        'connections':      'tool_connections',
        'heilfrequenz':     'tool_heilfrequenz',
        'news-tracker':     'tool_news',
        'patente':          'tool_patente',
        'traeume':          'tool_traeume',
        'ufo-sichtungen':   'tool_ufo_sightings',
        'group-meditation': 'tool_group_meditation',
        'bewusstsein':      'tool_bewusstsein_journal',
        // Neue Tools (v12) – group_tools_service.dart Endpoints
        // Energie-Tools (zweistufige Pfade: /api/tools/energie/{name})
        'meditation':       'tool_group_meditation',      // energie/meditation
        'astral':           'tool_meditation_sessions',   // energie/astral
        'chakra':           'tool_chakra_readings',       // energie/chakra
        'crystals':         'tool_kristalle',             // energie/crystals
        'dreams':           'tool_traeume',               // energie/dreams
        'frequency':        'tool_heilfrequenz',          // energie/frequency
        // Materie-Tools (zweistufige Pfade: /api/tools/materie/{name})
        'ufos':             'tool_ufo_sightings',         // materie/ufos
        'geopolitics':      'tool_geopolitics_events',    // materie/geopolitics
        'history':          'tool_history_events',        // materie/history
        'healing':          'tool_healing_methods',       // materie/healing
        'network':          'tool_network_connections',   // materie/network
        'research':         'tool_research_documents',    // materie/research
      };

      const table = toolTableMap[toolName];

      if (method === 'GET') {
        if (table) {
          const roomId = url.searchParams.get('room_id') || url.searchParams.get('roomId');
          let supaPath = `/rest/v1/${table}?select=*&order=created_at.desc&limit=50`;
          if (roomId) supaPath += `&room_id=eq.${roomId}`;
          return proxyToSupabase(request, env, supaPath, 'GET');
        }
        return jsonResponse({
          tool: toolName,
          status: 'available',
          message: `Tool '${toolName}' ist bereit.`,
          items: [],
        });
      }

      if (method === 'POST' && table) {
        try {
          const body = await request.json();
          const anonKey = env.SUPABASE_ANON_KEY || '';
          const authHeader = request.headers.get('Authorization') || `Bearer ${anonKey}`;
          const res = await fetch(`${SUPABASE_URL}/rest/v1/${table}`, {
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
              'apikey': anonKey,
              'Authorization': authHeader,
              'Prefer': 'return=representation',
            },
            body: JSON.stringify(body),
          });
          const data = await res.json().catch(() => ({}));
          return jsonResponse(data, res.status < 300 ? 201 : res.status);
        } catch (e) {
          return errorResponse(`Tool-Speicher-Fehler: ${e.message}`);
        }
      }
    }
    return NO_MATCH;
}
