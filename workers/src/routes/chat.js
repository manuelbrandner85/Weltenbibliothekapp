import { handleUpload, rateLimitKey } from '../../media.mjs';
import { checkPreviewUrl, fetchPreview } from '../lib/link-preview.js';
import { getActiveRestrictionScopes, logAudit, outOfReach } from '../lib/admin-helpers.js';
import { chatMessageType } from '../lib/chat-media.js';
import { verifyAdminCaller, verifyAnonJwt } from '../lib/auth.js';
import { allowed, clampInt, pgValue, profileForUid, resolveActor } from '../lib/actor.js';
import { freeNameAllowed, isStaffRole, reservedName } from '../lib/names.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { isAutoName } from '../lib/person-name.js';
import { CORS_HEADERS, SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';
import { proxyToSupabase } from '../lib/supabase.js';
import { dropPlanned, listPlanned, plannedTime, planMessage } from '../lib/chat-scheduled.js';

export const CHAT_MAX_CHARS = 4000;
const LOGIN_AGAIN = 'Bitte melde dich neu an, dann klappt der Chat wieder.';

/**
 * Decides whether an edit/delete may skip the owner check. The body flag
 * `isAdmin` alone is not trusted: the caller must also pass the signed admin
 * headers (X-Admin-Username + X-Admin-Token), verified against profiles.role.
 * Otherwise the verified caller (Supabase token) must own the message: same
 * user_id, or for old rows without user_id the caller's profile name.
 */
export async function chatModerationAccess(request, env, body, existing, actor, verify = verifyAdminCaller, profileOf = profileForUid) {
  if (body && body.isAdmin === true) {
    const caller = await verify(request, env).catch(() => null);
    if (caller) {
      const author = existing?.user_id ? await profileOf(env, String(existing.user_id)).catch(() => null) : null;
      if (outOfReach(caller, author?.role, author?.id)) {
        return { allowed: false, status: 403, message: 'Das geht bei dieser Person nicht: gleicher oder höherer Rang.' };
      }
      return { allowed: true, asAdmin: true, caller };
    }
    return { allowed: false, status: 403, message: 'Nur Moderatoren dürfen fremde Nachrichten ändern.' };
  }
  if (!actor || !actor.uid) return { allowed: false, status: 401, message: LOGIN_AGAIN };
  const msg = existing || {};
  const owner = String(msg.user_id || '');
  if (owner) {
    if (owner === actor.uid || (actor.profileId && owner === actor.profileId)) return { allowed: true, asAdmin: false };
    return { allowed: false, status: 403, message: 'Keine Berechtigung für diese Nachricht.' };
  }
  const mine = String(actor.username || '').trim().toLowerCase();
  if (mine && String(msg.username || '').trim().toLowerCase() === mine) return { allowed: true, asAdmin: false };
  return { allowed: false, status: 403, message: 'Keine Berechtigung für diese Nachricht.' };
}

/** Message text: control characters removed, empty or too long is null. */
export function cleanChatText(raw) {
  const s = String(raw ?? '').replace(/[\u0000-\u0008\u000b-\u001f\u007f]/g, '').trim();
  if ([...s].length > CHAT_MAX_CHARS) return { error: `Die Nachricht ist zu lang (höchstens ${CHAT_MAX_CHARS} Zeichen).` };
  return { text: s };
}

/** Name a sender may show: the own profile name, or a free name nobody owns. */
export { reservedName };

export async function senderName(env, actor, wanted, headers) {
  if (actor.username && !/^user_([0-9]+|[0-9a-f]{32})/.test(actor.username)) {
    // Team names stay with the team (role from the database row).
    if (reservedName(actor.username) && !isStaffRole(actor.profile?.role)) return { name: 'Mitglied' };
    return { name: actor.username };
  }
  const name = String(wanted || '').trim().slice(0, 40);
  // An automatic account name is never shown to others.
  if (!name || isAutoName(name) || !freeNameAllowed(name, actor.profile?.role)) return { name: 'Mitglied' };
  try {
    const r = await fetch(`${SUPABASE_URL}/rest/v1/profiles?username=ilike.${pgValue(name.replace(/[%_*\\]/g, ''))}&select=id&limit=3`, { headers });
    const rows = r.ok ? await r.json().catch(() => []) : null;
    if (!Array.isArray(rows)) return { error: 'Der Chat ist gerade nicht erreichbar. Bitte gleich noch einmal.', status: 503 };
    if (rows.some((p) => String(p.id) !== actor.profileId && String(p.id) !== actor.uid)) {
      return { error: 'Dieser Name gehört jemand anderem. Bitte speichere dein Profil einmal, dann klappt der Chat.', status: 403 };
    }
  } catch (_) {
    return { error: 'Der Chat ist gerade nicht erreichbar. Bitte gleich noch einmal.', status: 503 };
  }
  return { name };
}

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleChatRoutes(request, env, ctx, url, path, method) {

    // ── Chat Nachrichten ──────────────────────────────────────
    if (path === '/api/chat/messages') {
      const roomId = url.searchParams.get('room') || url.searchParams.get('room_id');
      const limitParam = clampInt(url.searchParams.get('limit'), 50, 1, 200);

      if (method === 'GET' && roomId) {
        const anonKey = env.SUPABASE_ANON_KEY || '';
        const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || anonKey;
        // FIX: Explicit column list with avatar_emoji (added via migration v14/v15)
        const selectCols = 'id,room_id,user_id,username,avatar_url,avatar_emoji,message,content,message_type,media_url,created_at,edited_at,deleted_at,is_deleted,read_by,reply_to_id,reply_to_content,reply_to_sender_name';
        const supaPath = `/rest/v1/chat_messages?select=${selectCols}&room_id=eq.${pgValue(roomId)}&is_deleted=eq.false&order=created_at.desc&limit=${limitParam}`;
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
            media_url: m.media_url || null,
            edited_at: m.edited_at || null,
            reply_to_id: m.reply_to_id || null,
            reply_to_content: m.reply_to_content || null,
            reply_to_sender_name: m.reply_to_sender_name || null,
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
          const body = await request.json().catch(() => null);
          if (!body || typeof body !== 'object') return errorResponse('Ungültige Anfrage.', 400);
          const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || '';
          if (!serviceKey) return errorResponse('Der Chat ist gerade nicht erreichbar. Bitte gleich noch einmal.', 503);
          const svc = {
            'Content-Type': 'application/json',
            'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}`,
          };

          // The sender is the verified caller, never userId/username from the body.
          const actor = await resolveActor(request, env);
          if (!actor) return jsonResponse({ success: false, error: LOGIN_AGAIN, code: 'auth_required' }, 401);
          if (actor.profile?.is_banned === true) {
            return jsonResponse({ success: false, error: 'Du bist aktuell vom Chat gesperrt.', code: 'chat_restricted' }, 403);
          }
          if (!(await allowed(env.CHAT_SEND_LIMITER, `chat:${actor.uid}`))) {
            return jsonResponse({ success: false, error: 'Zu viele Nachrichten in kurzer Zeit. Bitte kurz warten.', code: 'RATE_LIMITED' }, 429);
          }

          const roomId = String(body.roomId || body.room_id || '').trim().slice(0, 120);
          if (!roomId) return errorResponse('Kein Raum angegeben.', 400);
          const cleaned = cleanChatText(body.message ?? body.content);
          if (cleaned.error) return errorResponse(cleaned.error, 400);
          const rawMedia = body.mediaUrl || body.media_url || null;
          const mediaUrl = typeof rawMedia === 'string' && /^https:\/\//.test(rawMedia) && rawMedia.length <= 600 ? rawMedia : null;
          if (!cleaned.text && !mediaUrl) return errorResponse('Die Nachricht ist leer.', 400);

          // The bot name is only for the team (verified admin headers). For
          // everybody else a tool post shows the own name.
          const wantsBot = body.userId === 'tool_bot' || body.user_id === 'tool_bot';
          const isToolBot = wantsBot && !!(await verifyAdminCaller(request, env).catch(() => null));
          let uname;
          if (isToolBot) {
            uname = '🤖 Tool-Bot';
          } else {
            const who = await senderName(env, actor, body.username, svc);
            if (who.error) return jsonResponse({ success: false, error: who.error }, who.status);
            uname = who.name;
          }

          // v117: Chat-Sperren durchsetzen. Scopes 'chat'/'all' -> ablehnen.
          // 'shadow_mute' -> Erfolg vortaeuschen, aber NICHT speichern.
          const scopes = await getActiveRestrictionScopes(svc, { userId: actor.profileId || actor.uid, username: actor.username || uname });
          if (scopes.includes('all') || scopes.includes('chat')) {
            return jsonResponse(
              { success: false, error: 'Du bist aktuell vom Chat gesperrt.', code: 'chat_restricted' },
              403);
          }
          if (scopes.includes('shadow_mute')) {
            return jsonResponse({ success: true, message: {
              id: `shadow-${Date.now()}`,
              room_id: roomId,
              user_id: actor.uid, username: uname,
              content: cleaned.text,
              message: cleaned.text,
              created_at: new Date().toISOString(),
            } });
          }

          const replyToId      = body.replyToId || body.reply_to_id || null;
          const replyToContent = body.replyToContent || body.reply_to_content || null;
          const replyToSender  = body.replyToSenderName || body.reply_to_sender_name || null;
          const avatarUrl = actor.profile?.avatar_url || (typeof (body.avatarUrl || body.avatar_url) === 'string' ? String(body.avatarUrl || body.avatar_url).slice(0, 600) : null);
          const avatarEmoji = actor.profile?.avatar_emoji || (typeof (body.avatarEmoji || body.avatar_emoji) === 'string' ? String(body.avatarEmoji || body.avatar_emoji).slice(0, 16) : null);

          // Planned for later: kept on the server, the cron sends it.
          if (body.sendAt) {
            const when = plannedTime(body.sendAt);
            if (when.error) return errorResponse(when.error, 400);
            if (!cleaned.text || mediaUrl) return errorResponse('Planen geht nur mit Text.', 400);
            const kept = await planMessage(svc, {
              user_id: actor.uid, room_id: roomId, username: uname,
              avatar_url: avatarUrl, avatar_emoji: avatarEmoji,
              message: cleaned.text, send_at: when.at,
            });
            if (kept.error) return errorResponse(kept.error, kept.status);
            return jsonResponse({ success: true, planned: kept.planned });
          }

          const insertBody = {
            room_id:      roomId,
            user_id:      actor.uid,
            username:     uname,
            avatar_url:   avatarUrl,
            avatar_emoji: avatarEmoji,
            content:      cleaned.text,
            message:      cleaned.text,
            message_type: chatMessageType(body.mediaType || body.media_type),
            ...(mediaUrl       ? { media_url: mediaUrl }                  : {}),
            ...(replyToId      ? { reply_to_id: String(replyToId).slice(0, 80) } : {}),
            ...(replyToContent ? { reply_to_content: String(replyToContent).substring(0, 280) } : {}),
            ...(replyToSender  ? { reply_to_sender_name: String(replyToSender).slice(0, 80) }  : {}),
          };

          const insert = () => fetch(`${SUPABASE_URL}/rest/v1/chat_messages`, {
            method: 'POST',
            headers: { ...svc, 'Prefer': 'return=representation' },
            body: JSON.stringify(insertBody),
          });
          let res = await insert();
          // The answered message may be gone by now (old ones are removed):
          // the quote stays, only the link to it goes.
          if (!res.ok && res.status < 500 && insertBody.reply_to_id) {
            delete insertBody.reply_to_id;
            res = await insert();
          }

          const rawData = await res.json().catch(() => null);
          const saved   = Array.isArray(rawData) ? rawData[0] : rawData;

          if (res.ok && saved) {
            return jsonResponse({ success: true, message: saved });
          }
          console.error('chat send failed', res.status, saved?.code || '', saved?.message || '');
          return jsonResponse(
            { success: false, error: 'Die Nachricht konnte nicht gespeichert werden. Bitte gleich noch einmal.' },
            res.status >= 400 && res.status < 500 ? 400 : 502
          );
        } catch (e) {
          console.error('chat send error', e?.message);
          return errorResponse('Die Nachricht konnte nicht gesendet werden. Bitte gleich noch einmal.', 500);
        }
      }
    }

    // ── Chat Nachricht bearbeiten (PUT /api/chat/messages/:id) ──
    if (path.startsWith('/api/chat/messages/') && method === 'PUT') {
      const messageId = path.replace('/api/chat/messages/', '');
      if (!messageId) return errorResponse('Nachrichten-ID fehlt', 400);
      try {
        const body = await request.json().catch(() => ({}));
        const svcKey = env.SUPABASE_SERVICE_ROLE_KEY || '';
        if (!svcKey) return errorResponse('Der Chat ist gerade nicht erreichbar. Bitte gleich noch einmal.', 503);
        const actor = await resolveActor(request, env);
        const cleaned = cleanChatText(body.message);
        if (cleaned.error) return errorResponse(cleaned.error, 400);
        if (!cleaned.text) return errorResponse('Die Nachricht ist leer.', 400);

        // ✅ WICHTIG: App nutzt InvisibleAuth (custom IDs), NICHT Supabase Auth.
        // user_id in der DB ist daher NULL. Wir identifizieren die Nachricht
        // ausschließlich per message-ID + username-Prüfung für Sicherheit.
        // Service-Role-Key umgeht RLS komplett.

        // Erst prüfen ob die Nachricht dem User gehört (via username oder isAdmin)
        const checkRes = await fetch(
          `${SUPABASE_URL}/rest/v1/chat_messages?id=eq.${pgValue(messageId)}&select=id,username,user_id`,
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
        // Owner check by verified identity, or verified admin headers (not the body flag alone).
        const access = await chatModerationAccess(request, env, body, existingMsg, actor);
        if (!access.allowed) return errorResponse(access.message, access.status);

        const updateRes = await fetch(
          `${SUPABASE_URL}/rest/v1/chat_messages?id=eq.${pgValue(messageId)}`,
          {
            method: 'PATCH',
            headers: {
              'Content-Type': 'application/json',
              'apikey': svcKey,
              'Authorization': `Bearer ${svcKey}`,
              'Prefer': 'return=representation',
            },
            body: JSON.stringify({
              message: cleaned.text,
              content: cleaned.text,
              edited_at: new Date().toISOString(),
            }),
          }
        );
        if (!updateRes.ok) {
          const errText = await updateRes.text().catch(() => '');
          console.error('Edit Supabase error:', updateRes.status, errText);
          return errorResponse('Die Nachricht konnte nicht bearbeitet werden.', 502);
        }
        const updated = await updateRes.json().catch(() => []);
        if (!Array.isArray(updated) || updated.length === 0) {
          return errorResponse('Nachricht konnte nicht bearbeitet werden (nicht gefunden)', 404);
        }
        return jsonResponse({ success: true, message: 'Nachricht bearbeitet', data: updated });
      } catch (e) {
        console.error('chat edit error', e?.message);
        return errorResponse('Die Nachricht konnte nicht bearbeitet werden.', 500);
      }
    }

    // ── Chat Nachricht löschen (DELETE /api/chat/messages/:id) ──
    if (path.startsWith('/api/chat/messages/') && method === 'DELETE') {
      const messageId = path.replace('/api/chat/messages/', '');
      if (!messageId) return errorResponse('Nachrichten-ID fehlt', 400);
      try {
        const body = await request.json().catch(() => ({}));
        const svcKey = env.SUPABASE_SERVICE_ROLE_KEY || '';
        if (!svcKey) return errorResponse('Der Chat ist gerade nicht erreichbar. Bitte gleich noch einmal.', 503);
        const actor = await resolveActor(request, env);

        // Owner check by verified identity, or verified admin headers.
        // The body flag isAdmin alone is not enough.
        {
          // Prüfe ob Nachricht dem User gehört (via username)
          const checkRes = await fetch(
            `${SUPABASE_URL}/rest/v1/chat_messages?id=eq.${pgValue(messageId)}&select=id,username,user_id,room_id,message,content`,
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
          const access = await chatModerationAccess(request, env, body, existingMsg, actor);
          if (!access.allowed) return errorResponse(access.message, access.status);
          if (access.asAdmin) {
            logAudit({ apikey: svcKey, Authorization: `Bearer ${svcKey}` }, {
              admin_username: access.caller?.username, action: 'chat_delete', room_name: existingMsg.room_id,
              target_id: existingMsg.user_id, target_username: existingMsg.username,
              // The text is gone afterwards; the log keeps what was removed.
              details: { message_id: messageId, text: String(existingMsg.message || existingMsg.content || '').slice(0, 200) },
            });
          }
        }

        // HARD-DELETE statt Soft-Delete:
        // 1. Soft-Delete via PATCH feuert ein UPDATE-Event im Realtime-Stream → der
        //    Client-Filter auf `is_deleted=eq.false` beim initialen Load greift, aber
        //    die laufende Realtime-Subscription aktualisiert die Message in-place und
        //    zeigt sie weiterhin an. Ergebnis: Nachricht scheint "wieder aufzutauchen".
        // 2. Hard-DELETE feuert ein DELETE-Event → alle Clients entfernen die Message
        //    sofort aus der Liste. Persistenz + UI-Konsistenz in einem Schritt.
        const deleteRes = await fetch(
          `${SUPABASE_URL}/rest/v1/chat_messages?id=eq.${pgValue(messageId)}`,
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
          return errorResponse('Die Nachricht konnte nicht gelöscht werden.', 502);
        }
        // Idempotent: auch wenn 0 Rows betroffen (schon gelöscht), gilt als Erfolg
        return jsonResponse({ success: true, message: 'Nachricht gelöscht' });
      } catch (e) {
        console.error('chat delete error', e?.message);
        return errorResponse('Die Nachricht konnte nicht gelöscht werden.', 500);
      }
    }

    // ── Voice-Upload ──────────────────────────────────────────
    // ── Planned messages of the caller ────────────────────────
    if (path === '/api/chat/scheduled' || path.startsWith('/api/chat/scheduled/')) {
      const key = env.SUPABASE_SERVICE_ROLE_KEY || '';
      if (!key) return errorResponse('Der Chat ist gerade nicht erreichbar. Bitte gleich noch einmal.', 503);
      const svc = { apikey: key, Authorization: `Bearer ${key}` };
      const actor = await resolveActor(request, env);
      if (!actor) return jsonResponse({ success: false, error: LOGIN_AGAIN, code: 'auth_required' }, 401);
      try {
        if (method === 'GET' && path === '/api/chat/scheduled') {
          return jsonResponse({ success: true, planned: await listPlanned(svc, actor.uid, String(url.searchParams.get('roomId') || '').slice(0, 120)) });
        }
        if (method === 'DELETE') {
          const gone = await dropPlanned(svc, actor.uid, path.split('/').pop());
          return gone ? jsonResponse({ success: true }) : errorResponse('Diese Nachricht ist schon raus oder gelöscht.', 404);
        }
      } catch (e) {
        console.error('planned chat:', e?.message);
        return errorResponse('Das hat gerade nicht geklappt. Bitte gleich noch einmal.', 502);
      }
      return errorResponse('Das gibt es hier nicht.', 405);
    }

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
      if (world) supaPath += `&world=eq.${pgValue(world)}`;
      // v5.44.2: 60s Edge-Cache - Raum-Liste aendert sich selten.
      return proxyToSupabase(request, env, supaPath, 'GET', null, null, 60);
    }

    // ── UFO-Sichtungen ────────────────────────────────────────
    if (path === '/materie/ufos' || path.startsWith('/materie/ufos')) {
      const roomId = url.searchParams.get('room_id');
      const limit = clampInt(url.searchParams.get('limit'), 50, 1, 200);
      let supaPath = `/rest/v1/tool_ufo_sightings?select=*&order=created_at.desc&limit=${limit}`;
      if (roomId) supaPath += `&room_id=eq.${pgValue(roomId)}`;
      return proxyToSupabase(request, env, supaPath, 'GET');
    }
    return NO_MATCH;
}
