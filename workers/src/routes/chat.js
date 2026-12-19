import { handleUpload, rateLimitKey } from '../../media.mjs';
import { checkPreviewUrl, fetchPreview } from '../lib/link-preview.js';
import { getActiveRestrictionScopes } from '../lib/admin-helpers.js';
import { chatMessageType } from '../lib/chat-media.js';
import { verifyAdminCaller, verifyAnonJwt } from '../lib/auth.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { CORS_HEADERS, SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';
import { proxyToSupabase } from '../lib/supabase.js';

/**
 * Decides whether an edit/delete may skip the owner check. The body flag
 * `isAdmin` alone is not trusted: the caller must also pass the signed admin
 * headers (X-Admin-Username + X-Admin-Token), verified against profiles.role.
 * Without it, an owner check by username is required (no username -> deny).
 */
export async function chatModerationAccess(request, env, body, existingUsername, verify = verifyAdminCaller) {
  if (body && body.isAdmin === true) {
    const caller = await verify(request, env).catch(() => null);
    if (caller) return { allowed: true, asAdmin: true };
    return { allowed: false, status: 403, message: 'Nur Moderatoren dürfen fremde Nachrichten ändern.' };
  }
  const username = String((body && body.username) || '').trim().toLowerCase();
  if (!username) return { allowed: false, status: 403, message: 'Keine Berechtigung: Absender fehlt.' };
  if (String(existingUsername || '').toLowerCase() !== username) {
    return { allowed: false, status: 403, message: 'Keine Berechtigung für diese Nachricht.' };
  }
  return { allowed: true, asAdmin: false };
}

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleChatRoutes(request, env, ctx, url, path, method) {

    // ── Chat Nachrichten ──────────────────────────────────────
    if (path === '/api/chat/messages') {
      const roomId = url.searchParams.get('room') || url.searchParams.get('room_id');
      const limitParam = parseInt(url.searchParams.get('limit') || '50', 10);

      if (method === 'GET' && roomId) {
        const anonKey = env.SUPABASE_ANON_KEY || '';
        const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || anonKey;
        // FIX: Explicit column list with avatar_emoji (added via migration v14/v15)
        const selectCols = 'id,room_id,user_id,username,avatar_url,avatar_emoji,message,content,message_type,created_at,edited_at,deleted_at,is_deleted,read_by';
        const supaPath = `/rest/v1/chat_messages?select=${selectCols}&room_id=eq.${encodeURIComponent(roomId)}&is_deleted=eq.false&order=created_at.desc&limit=${limitParam}`;
        const res = await fetch(`${SUPABASE_URL}${supaPath}`, {
          method: 'GET',
          headers: {
            'Content-Type': 'application/json',
            'apikey': serviceKey,
            'Authorization': `Bearer ${serviceKey}`,
          },
        });
        const messages = await res.json().catch(() => []);
        const safeMessages = Array.isArray(messages) ? messages.reverse() : [];
        return jsonResponse({
          messages: safeMessages.map(m => ({
            message_id: m.id,
            id: m.id,
            room_id: m.room_id,
            user_id: m.user_id,
            userId: m.user_id,
            username: m.username || 'Anonym',
            avatar_url: m.avatar_url || null,
            avatar_emoji: m.avatar_emoji || null,  // null-safe: Spalte existiert nach Migration v15
            message: m.message || m.content || '',
            content: m.content || m.message || '',
            message_type: m.message_type || 'text',
            created_at: m.created_at,
            timestamp: m.created_at,
            is_deleted: m.is_deleted || false,
            deleted: m.is_deleted || false,
          })),
          total: safeMessages.length,
          hasMore: safeMessages.length >= limitParam,
        });
      }

      if (method === 'POST') {
        try {
          const body = await request.json();
          const anonKey = env.SUPABASE_ANON_KEY || '';
          // Use service role key so non-UUID user_ids and anonymous inserts work
          const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || anonKey;

          // Sanitize userId: only keep valid UUIDs (must exist in auth.users due to FK)
          const rawUserId = body.userId || body.user_id || null;
          const isUUID = rawUserId && /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(rawUserId);
          // Only use UUID if it's a valid format; null is allowed (user_id is nullable in DB)
          const finalUserId = isUUID ? rawUserId : null;

          // v117: Chat-Sperren durchsetzen. Scopes 'chat'/'all' -> ablehnen.
          // 'shadow_mute' -> Erfolg vortaeuschen, aber NICHT speichern (nur der
          // Sender glaubt er postet; niemand sonst sieht die Nachricht).
          {
            const chatSvcKey = env.SUPABASE_SERVICE_ROLE_KEY || anonKey;
            const chatHeaders = {
              'Content-Type': 'application/json',
              'apikey': chatSvcKey, 'Authorization': `Bearer ${chatSvcKey}`,
            };
            const uname = body.username || null;
            const scopes = await getActiveRestrictionScopes(chatHeaders, { userId: rawUserId, username: uname });
            if (scopes.includes('all') || scopes.includes('chat')) {
              return jsonResponse(
                { success: false, error: 'Du bist aktuell vom Chat gesperrt.', code: 'chat_restricted' },
                403);
            }
            if (scopes.includes('shadow_mute')) {
              // Optimistisches Echo zurueckgeben, aber nichts persistieren.
              return jsonResponse({ success: true, message: {
                id: `shadow-${Date.now()}`,
                room_id: body.roomId || body.room_id || '',
                user_id: finalUserId, username: uname || 'Anonym',
                content: body.message || body.content || '',
                message: body.message || body.content || '',
                created_at: new Date().toISOString(),
              } });
            }
          }

          const replyToId      = body.replyToId || body.reply_to_id || null;
          const replyToContent = body.replyToContent || body.reply_to_content || null;
          const replyToSender  = body.replyToSenderName || body.reply_to_sender_name || null;
          const mediaUrl       = body.mediaUrl || body.media_url || null;

          const insertBody = {
            room_id:      body.roomId || body.room_id || '',
            user_id:      finalUserId,
            username:     body.username || 'Anonym',
            avatar_url:   body.avatarUrl || body.avatar_url || null,
            avatar_emoji: body.avatarEmoji || body.avatar_emoji || null,
            content:      body.message || body.content || '',
            message:      body.message || body.content || '',
            message_type: chatMessageType(body.mediaType || body.media_type),
            ...(mediaUrl       ? { media_url: mediaUrl }                  : {}),
            ...(replyToId      ? { reply_to_id: replyToId }               : {}),
            ...(replyToContent ? { reply_to_content: replyToContent.substring(0, 280) } : {}),
            ...(replyToSender  ? { reply_to_sender_name: replyToSender }  : {}),
          };

          const res = await fetch(`${SUPABASE_URL}/rest/v1/chat_messages`, {
            method: 'POST',
            headers: {
              'Content-Type':  'application/json',
              'apikey':        serviceKey,
              'Authorization': `Bearer ${serviceKey}`,
              'Prefer':        'return=representation',
            },
            body: JSON.stringify(insertBody),
          });

          const rawData = await res.json().catch(() => null);
          const saved   = Array.isArray(rawData) ? rawData[0] : rawData;

          if (res.ok && saved) {
            return jsonResponse({ success: true, message: saved });
          }
          // Surface Supabase error for debugging
          return jsonResponse(
            { success: false, error: saved?.message || `Supabase ${res.status}` },
            res.status
          );
        } catch (e) {
          return errorResponse(`Chat-Send-Fehler: ${e.message}`);
        }
      }
    }

    // ── Chat Nachricht bearbeiten (PUT /api/chat/messages/:id) ──
    if (path.startsWith('/api/chat/messages/') && method === 'PUT') {
      const messageId = path.replace('/api/chat/messages/', '');
      if (!messageId) return errorResponse('Nachrichten-ID fehlt', 400);
      try {
        const body = await request.json().catch(() => ({}));
        const { roomId, userId, username, message, realm, isAdmin } = body;
        const svcKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY || '';

        // ✅ WICHTIG: App nutzt InvisibleAuth (custom IDs), NICHT Supabase Auth.
        // user_id in der DB ist daher NULL. Wir identifizieren die Nachricht
        // ausschließlich per message-ID + username-Prüfung für Sicherheit.
        // Service-Role-Key umgeht RLS komplett.

        // Erst prüfen ob die Nachricht dem User gehört (via username oder isAdmin)
        const checkRes = await fetch(
          `${SUPABASE_URL}/rest/v1/chat_messages?id=eq.${messageId}&select=id,username,user_id`,
          {
            method: 'GET',
            headers: {
              'Content-Type': 'application/json',
              'apikey': svcKey,
              'Authorization': `Bearer ${svcKey}`,
            },
          }
        );
        const checkData = await checkRes.json().catch(() => []);
        if (!Array.isArray(checkData) || checkData.length === 0) {
          return errorResponse('Nachricht nicht gefunden', 404);
        }
        const existingMsg = checkData[0];
        // Owner check by username, or verified admin headers (not the body flag alone).
        const access = await chatModerationAccess(request, env, body, existingMsg.username);
        if (!access.allowed) return errorResponse(access.message, access.status);

        const updateRes = await fetch(
          `${SUPABASE_URL}/rest/v1/chat_messages?id=eq.${messageId}`,
          {
            method: 'PATCH',
            headers: {
              'Content-Type': 'application/json',
              'apikey': svcKey,
              'Authorization': `Bearer ${svcKey}`,
              'Prefer': 'return=representation',
            },
            body: JSON.stringify({
              message: message || '',
              content: message || '',
              edited_at: new Date().toISOString(),
            }),
          }
        );
        if (!updateRes.ok) {
          const errText = await updateRes.text().catch(() => '');
          console.error('Edit Supabase error:', updateRes.status, errText);
          return errorResponse(`Supabase Fehler beim Bearbeiten: ${updateRes.status}`, updateRes.status);
        }
        const updated = await updateRes.json().catch(() => []);
        if (!Array.isArray(updated) || updated.length === 0) {
          return errorResponse('Nachricht konnte nicht bearbeitet werden (nicht gefunden)', 404);
        }
        return jsonResponse({ success: true, message: 'Nachricht bearbeitet', data: updated });
      } catch (e) {
        return errorResponse(`Edit-Fehler: ${e.message}`);
      }
    }

    // ── Chat Nachricht löschen (DELETE /api/chat/messages/:id) ──
    if (path.startsWith('/api/chat/messages/') && method === 'DELETE') {
      const messageId = path.replace('/api/chat/messages/', '');
      if (!messageId) return errorResponse('Nachrichten-ID fehlt', 400);
      try {
        const body = await request.json().catch(() => ({}));
        const { userId, username, roomId, realm, isAdmin } = body;
        const svcKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY || '';

        // user_id in DB is NULL (InvisibleAuth): owner check by username, or
        // verified admin headers. The body flag isAdmin alone is not enough.
        {
          // Prüfe ob Nachricht dem User gehört (via username)
          const checkRes = await fetch(
            `${SUPABASE_URL}/rest/v1/chat_messages?id=eq.${messageId}&select=id,username,user_id`,
            {
              method: 'GET',
              headers: {
                'Content-Type': 'application/json',
                'apikey': svcKey,
                'Authorization': `Bearer ${svcKey}`,
              },
            }
          );
          const checkData = await checkRes.json().catch(() => []);
          if (!Array.isArray(checkData) || checkData.length === 0) {
            return errorResponse('Nachricht nicht gefunden', 404);
          }
          const existingMsg = checkData[0];
          const access = await chatModerationAccess(request, env, body, existingMsg.username);
          if (!access.allowed) return errorResponse(access.message, access.status);
        }

        // HARD-DELETE statt Soft-Delete:
        // 1. Soft-Delete via PATCH feuert ein UPDATE-Event im Realtime-Stream → der
        //    Client-Filter auf `is_deleted=eq.false` beim initialen Load greift, aber
        //    die laufende Realtime-Subscription aktualisiert die Message in-place und
        //    zeigt sie weiterhin an. Ergebnis: Nachricht scheint "wieder aufzutauchen".
        // 2. Hard-DELETE feuert ein DELETE-Event → alle Clients entfernen die Message
        //    sofort aus der Liste. Persistenz + UI-Konsistenz in einem Schritt.
        const deleteRes = await fetch(
          `${SUPABASE_URL}/rest/v1/chat_messages?id=eq.${messageId}`,
          {
            method: 'DELETE',
            headers: {
              'apikey': svcKey,
              'Authorization': `Bearer ${svcKey}`,
              'Prefer': 'return=minimal',
            },
          }
        );
        if (!deleteRes.ok) {
          const errText = await deleteRes.text().catch(() => '');
          console.error('Delete Supabase error:', deleteRes.status, errText);
          return errorResponse(`Supabase Fehler beim Löschen: ${deleteRes.status}`, deleteRes.status);
        }
        // Idempotent: auch wenn 0 Rows betroffen (schon gelöscht), gilt als Erfolg
        return jsonResponse({ success: true, message: 'Nachricht gelöscht' });
      } catch (e) {
        return errorResponse(`Delete-Fehler: ${e.message}`);
      }
    }

    // ── Voice-Upload ──────────────────────────────────────────
    if (path === '/api/chat/voice-upload' && method === 'POST') {
      const user = await verifyAnonJwt(request, env);
      const result = await handleUpload(request, env.R2_BUCKET, user, 'voice', env.UPLOAD_LIMITER);
      return result.status === 200
        ? jsonResponse(result.body)
        : errorResponse(result.body, result.status);
    }

    // ── Link preview (fetched here, never by the app) ─────────
    if (path === '/api/chat/link-preview' && method === 'GET') {
      const target = url.searchParams.get('url') || '';
      if (!checkPreviewUrl(target)) return errorResponse('Dieser Link kann nicht angezeigt werden.', 400);
      const cache = typeof caches !== 'undefined' ? caches.default : null;
      const cacheKey = new Request(`https://link-preview.cache/${encodeURIComponent(target)}`);
      if (cache) {
        const hit = await cache.match(cacheKey).catch(() => null);
        if (hit) return new Response(hit.body, { status: hit.status, headers: CORS_HEADERS });
      }
      if (env.CHAT_LINK_LIMITER) {
        const key = `lp:${rateLimitKey(request.headers.get('CF-Connecting-IP') || 'unknown')}`;
        const ok = await env.CHAT_LINK_LIMITER.limit({ key });
        if (!ok.success) return errorResponse('Zu viele Vorschauen. Bitte kurz warten.', 429);
      }
      const result = await fetchPreview(target);
      const res = result.preview
        ? jsonResponse({ preview: result.preview })
        : jsonResponse({ preview: null, reason: result.error });
      if (cache) {
        const stored = new Response(res.clone().body, {
          headers: { 'Content-Type': 'application/json', 'Cache-Control': `public, max-age=${result.preview ? 86400 : 3600}` },
        });
        ctx?.waitUntil?.(cache.put(cacheKey, stored).catch(() => {}));
      }
      return res;
    }

    // ── Chat Räume ────────────────────────────────────────────
    if (path === '/voice/rooms' || path === '/api/chat/rooms') {
      const world = url.searchParams.get('realm') || url.searchParams.get('world');
      let supaPath = '/rest/v1/chat_rooms?select=*&is_active=eq.true&order=name.asc';
      if (world) supaPath += `&world=eq.${world}`;
      // v5.44.2: 60s Edge-Cache - Raum-Liste aendert sich selten.
      return proxyToSupabase(request, env, supaPath, 'GET', null, null, 60);
    }

    // ── UFO-Sichtungen ────────────────────────────────────────
    if (path === '/materie/ufos' || path.startsWith('/materie/ufos')) {
      const roomId = url.searchParams.get('room_id');
      const limit = url.searchParams.get('limit') || '50';
      let supaPath = `/rest/v1/tool_ufo_sightings?select=*&order=created_at.desc&limit=${limit}`;
      if (roomId) supaPath += `&room_id=eq.${roomId}`;
      return proxyToSupabase(request, env, supaPath, 'GET');
    }
    return NO_MATCH;
}
