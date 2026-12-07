import { MEDIA_ROUTE, handleUpload, serveMedia } from '../../media.mjs';
import { verifyAnonJwt } from '../lib/auth.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';
import { proxyToSupabase } from '../lib/supabase.js';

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
        const anonKey = env.SUPABASE_ANON_KEY || '';
        const authHeader = request.headers.get('Authorization') || `Bearer ${anonKey}`;
        const contentType = request.headers.get('Content-Type') || '';

        let fileBytes;
        let userId;
        let mimeType = 'image/jpeg';

        if (contentType.includes('application/json')) {
          // Flutter-Client sendet JSON mit base64-encodiertem Bild
          const body = await request.json();
          userId = body.user_id || body.userId || 'unknown';
          const b64 = body.image_data || body.imageData || '';
          if (!b64) return errorResponse('Kein Bild-Daten im JSON', 400);
          // base64 → Uint8Array
          const binaryStr = atob(b64);
          fileBytes = new Uint8Array(binaryStr.length);
          for (let i = 0; i < binaryStr.length; i++) fileBytes[i] = binaryStr.charCodeAt(i);
          // Bildformat aus ersten Bytes erkennen (JPEG / PNG / WebP)
          if (fileBytes[0] === 0x89 && fileBytes[1] === 0x50) mimeType = 'image/png';
          else if (fileBytes[0] === 0x52 && fileBytes[1] === 0x49) mimeType = 'image/webp';
        } else {
          // multipart/form-data
          const formData = await request.formData();
          const file = formData.get('file') || formData.get('avatar');
          userId = formData.get('userId') || formData.get('user_id') || 'unknown';
          if (!file) return errorResponse('Keine Datei', 400);
          fileBytes = new Uint8Array(await file.arrayBuffer());
          mimeType = file.type || 'image/jpeg';
        }

        const ext = mimeType === 'image/png' ? 'png' : mimeType === 'image/webp' ? 'webp' : 'jpg';
        const fileName = `${userId}/avatar.${ext}`;

        // In Supabase Storage hochladen (upsert → überschreibt altes Bild)
        const uploadRes = await fetch(
          `${SUPABASE_URL}/storage/v1/object/avatars/${fileName}`,
          {
            method: 'POST',
            headers: {
              'apikey': anonKey,
              'Authorization': authHeader,
              'Content-Type': mimeType,
              'x-upsert': 'true',
            },
            body: fileBytes,
          }
        );
        const data = await uploadRes.json().catch(() => ({}));
        const publicUrl = `${SUPABASE_URL}/storage/v1/object/public/avatars/${fileName}`;

        // Avatar-URL auch in profiles.avatar_url speichern
        // v5.44.7: InvisibleAuth-User haben TEXT-id (user_<ts>_<rand>),
        // nicht UUID - patche dann via legacy_user_id statt id.
        if (userId && userId !== 'unknown') {
          const looksLikeUuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(userId);
          const lookupCol = looksLikeUuid ? 'id' : 'legacy_user_id';
          await fetch(
            `${SUPABASE_URL}/rest/v1/profiles?${lookupCol}=eq.${encodeURIComponent(userId)}`,
            {
              method: 'PATCH',
              headers: {
                'apikey': anonKey,
                'Authorization': `Bearer ${env.SUPABASE_SERVICE_ROLE_KEY || anonKey}`,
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
          media_url: publicUrl,
          avatar_url: publicUrl,
          url: publicUrl,
          path: fileName,
          ...data,
        });
      } catch (e) {
        return errorResponse(`Avatar-Upload-Fehler: ${e.message}`);
      }
    }

    // ── Avatar abrufen (/api/avatar/:userId) ──────────────────
    if (path.startsWith('/api/avatar/') && !path.includes('upload')) {
      const userId = path.replace('/api/avatar/', '');
      if (userId) {
        const supaPath = `/rest/v1/profiles?select=avatar_url,username&id=eq.${userId}&limit=1`;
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
