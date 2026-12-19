import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';
import { proxyToSupabase } from '../lib/supabase.js';
import { requireAdmin, verifyAnonJwt } from '../lib/auth.js';
import { chatFlagId, fileChatReport, listChatFlags, updateReportStatus } from '../lib/reports.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleMiscRoutes(request, env, ctx, url, path, method) {

    // ── AI Endpunkte ──────────────────────────────────────────
    if (path.startsWith('/api/ai/') || path.startsWith('/ai/')) {
      const gatewayUrl = env.OPENCLAW_GATEWAY_URL || 'http://72.62.154.95:50074';
      const aiPath = path.startsWith('/api/ai/') ? path.replace('/api/ai/', '') : path.replace('/ai/', '');

      try {
        if (method === 'POST') {
          const body = await request.json();
          const res = await fetch(`${gatewayUrl}/api/ai/${aiPath}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(body),
          }).catch(() => null);

          if (!res || !res.ok) {
            // Graceful fallbacks
            if (aiPath === 'auto-tag') return jsonResponse({ tags: [] });
            if (aiPath === 'recommendations') return jsonResponse({ recommendations: [] });
            if (aiPath === 'suggestions') return jsonResponse({ suggestions: [] });
            if (aiPath === 'similar') return jsonResponse({ similar: [] });
            if (aiPath === 'trending') return jsonResponse({ trending: [] });
            return jsonResponse({ result: null, error: 'AI-Gateway nicht erreichbar' });
          }
          const data = await res.json();
          return jsonResponse(data);
        }

        if (method === 'GET') {
          if (aiPath === 'trending') {
            const limit = url.searchParams.get('limit') || '10';
            const anonKey = env.SUPABASE_ANON_KEY || '';
            const res = await fetch(
              `${SUPABASE_URL}/rest/v1/articles?select=tags,category&is_published=eq.true&order=created_at.desc&limit=100`,
              { headers: { 'apikey': anonKey, 'Authorization': `Bearer ${anonKey}` } }
            );
            const articles = await res.json().catch(() => []);
            const tagCounts = {};
            (Array.isArray(articles) ? articles : []).forEach(a => {
              (a.tags || []).forEach(tag => { tagCounts[tag] = (tagCounts[tag] || 0) + 1; });
              if (a.category) tagCounts[a.category] = (tagCounts[a.category] || 0) + 1;
            });
            const trending = Object.entries(tagCounts)
              .sort((a, b) => b[1] - a[1])
              .slice(0, parseInt(limit))
              .map(([tag, count]) => ({ tag, count }));
            return jsonResponse({ trending });
          }
          return jsonResponse({ data: [], status: 'ok' });
        }
      } catch (e) {
        return errorResponse(`AI-Fehler: ${e.message}`);
      }
    }

    // ── Tags Trending ─────────────────────────────────────────
    if (path.startsWith('/api/tags/trending')) {
      const limit = url.searchParams.get('limit') || '10';
      const anonKey = env.SUPABASE_ANON_KEY || '';
      const res = await fetch(
        `${SUPABASE_URL}/rest/v1/articles?select=tags,category&is_published=eq.true&limit=200`,
        { headers: { 'apikey': anonKey, 'Authorization': `Bearer ${anonKey}` } }
      );
      const articles = await res.json().catch(() => []);
      const tagCounts = {};
      (Array.isArray(articles) ? articles : []).forEach(a => {
        (a.tags || []).forEach(tag => { tagCounts[tag] = (tagCounts[tag] || 0) + 1; });
        if (a.category) tagCounts[a.category] = (tagCounts[a.category] || 0) + 1;
      });
      const trending = Object.entries(tagCounts)
        .sort((a, b) => b[1] - a[1])
        .slice(0, parseInt(limit))
        .map(([tag, count]) => ({ tag, count }));
      return jsonResponse(trending);
    }

    // ── Community Aktionen ────────────────────────────────────
    // ── Moderation Endpoints ──────────────────────────────────
    if (path.startsWith('/api/moderation/')) {
      const svcKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY || '';
      const svcHeaders = { 'Content-Type': 'application/json', 'apikey': svcKey, 'Authorization': `Bearer ${svcKey}` };
      try {
        // GET /api/moderation/flagged-content/:world -- reported chat
        // messages from reported_messages (admins only).
        if (method === 'GET' && path.includes('/flagged-content')) {
          const auth = await requireAdmin(request, env);
          if (auth.response) return auth.response;
          const world = path.split('/')[4] || 'all';
          const list = await listChatFlags(svcHeaders, {
            world,
            status: url.searchParams.get('status') || 'pending',
            limit: url.searchParams.get('limit') || '50',
          });
          if (list.error) return errorResponse(list.error, list.status);
          return jsonResponse({ success: true, flagged_content: list.flagged_content, count: list.flagged_content.length });
        }
        // POST /api/moderation/resolve-flag | dismiss-flag (admins only).
        if (method === 'POST' && (path.includes('/resolve-flag') || path.includes('/dismiss-flag'))) {
          const auth = await requireAdmin(request, env);
          if (auth.response) return auth.response;
          const body = await request.json().catch(() => ({}));
          const resolving = path.includes('/resolve-flag');
          const action = resolving ? String(body.resolution_action || '').slice(0, 60) : '';
          const text = String((resolving ? body.resolution_notes : body.notes) || '').slice(0, 400);
          const note = [action, text].filter(Boolean).join(': ') || null;
          const done = await updateReportStatus(svcHeaders, chatFlagId(body.flag_id),
            resolving ? 'resolved' : 'dismissed', auth.caller.username, note);
          if (done.error) return errorResponse(done.error, done.status);
          return jsonResponse({ success: true, flag_id: chatFlagId(body.flag_id), status: resolving ? 'resolved' : 'dismissed' });
        }
        // POST /api/moderation/flag-content -- a member reports a chat
        // message. Stored in reported_messages with a copy of the text.
        if (method === 'POST' && path.includes('/flag-content')) {
          if (!env.SUPABASE_SERVICE_ROLE_KEY) return errorResponse('Melden ist gerade nicht moeglich.', 503);
          const body = await request.json().catch(() => ({}));
          const jwt = await verifyAnonJwt(request, env);
          const reporter = {
            id: (jwt && jwt.sub) || String(body.reporter_id || '').trim(),
            name: String(body.reporter_name || '').trim(),
          };
          const saved = await fileChatReport(svcHeaders, body, reporter);
          if (saved.error) return errorResponse(saved.error, saved.status);
          return jsonResponse({ success: true, message: 'Content flagged', flag_id: saved.flag_id, already: saved.already === true });
        }
        // POST /api/moderation/mute-user
        if (method === 'POST' && path.includes('/mute-user')) {
          const auth = await requireAdmin(request, env);
          if (auth.response) return auth.response;
          const body = await request.json().catch(() => ({}));
          const userId = body.user_id || body.userId;
          if (userId) {
            await fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${userId}`, {
              method: 'PATCH', headers: svcHeaders,
              body: JSON.stringify({ is_banned: true }),
            }).catch(() => null);
          }
          return jsonResponse({ success: true, action: 'muted' });
        }
        // POST /api/moderation/unmute-user
        if (method === 'POST' && path.includes('/unmute-user')) {
          const auth = await requireAdmin(request, env);
          if (auth.response) return auth.response;
          const body = await request.json().catch(() => ({}));
          const userId = body.user_id || body.userId;
          if (userId) {
            await fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${userId}`, {
              method: 'PATCH', headers: svcHeaders,
              body: JSON.stringify({ is_banned: false }),
            }).catch(() => null);
          }
          return jsonResponse({ success: true, action: 'unmuted' });
        }
        // GET /api/moderation/check-mute/:world/:userId
        if (method === 'GET' && path.includes('/check-mute')) {
          const parts = path.split('/');
          const userId = parts[parts.length - 1];
          let is_muted = false;
          if (userId && userId.length > 8) {
            const res = await fetch(
              `${SUPABASE_URL}/rest/v1/profiles?select=is_banned&id=eq.${userId}&limit=1`,
              { headers: svcHeaders }
            );
            const data = await res.json().catch(() => []);
            is_muted = Array.isArray(data) && data[0]?.is_banned === true;
          }
          return jsonResponse({ success: true, is_muted, mute_expires_at: null });
        }
        // GET /api/moderation/log/:world
        if (method === 'GET' && path.includes('/log/')) {
          const world = path.split('/')[4] || 'materie';
          const limit = url.searchParams.get('limit') || '50';
          // Lade Profil-Updates als Moderation-Log (Proxy)
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/profiles?select=id,username,role,updated_at&world=eq.${world}&order=updated_at.desc&limit=${limit}`,
            { headers: svcHeaders }
          );
          const data = await res.json().catch(() => []);
          const logs = (Array.isArray(data) ? data : []).map((u, i) => ({
            id: i + 1,
            log_id: `log_${i + 1}`,
            world: world,
            action_type: 'profile_update',
            action: 'profile_update',
            moderator_id: 'system',
            moderator_username: 'system',
            admin_username: 'system',
            moderator_role: 'admin',
            target_type: 'user',
            target_id: u.id || '',
            target_username: u.username || '',
            reason: null,
            metadata: null,
            created_at: u.updated_at || new Date().toISOString(),
          }));
          return jsonResponse({ success: true, logs, count: logs.length });
        }
        return jsonResponse({ success: true });
      } catch (e) {
        return jsonResponse({ success: false, error: e.message });
      }
    }

    if (path.startsWith('/api/community/') || path === '/posts/create' || path === '/comments/create') {
      const anonKey = env.SUPABASE_ANON_KEY || '';
      const authHeader = request.headers.get('Authorization') || `Bearer ${anonKey}`;

      if (path.includes('/likes') && method === 'POST') {
        const body = await request.json().catch(() => ({}));
        const res = await fetch(`${SUPABASE_URL}/rest/v1/likes`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', 'apikey': anonKey, 'Authorization': authHeader, 'Prefer': 'return=representation' },
          body: JSON.stringify(body),
        });
        return jsonResponse(await res.json().catch(() => ({})), res.status);
      }

      if (path.includes('/comments') && method === 'GET') {
        const postId = path.split('/').pop();
        const supaPath = `/rest/v1/comments?select=*,profiles(username,avatar_url)&article_id=eq.${postId}&is_deleted=eq.false&order=created_at.asc`;
        return proxyToSupabase(request, env, supaPath, 'GET');
      }

      if (path === '/comments/create' || path.includes('/comment')) {
        const body = await request.json().catch(() => ({}));
        const res = await fetch(`${SUPABASE_URL}/rest/v1/comments`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', 'apikey': anonKey, 'Authorization': authHeader, 'Prefer': 'return=representation' },
          body: JSON.stringify({ ...body, content: body.content || body.text || '' }),
        });
        return jsonResponse(await res.json().catch(() => ({})), res.status);
      }

      if (path.includes('/share') && method === 'POST') {
        return jsonResponse({ success: true, shared: true });
      }

      if (path.includes('/user/') && path.includes('/stats')) {
        const userId = path.split('/user/')[1]?.split('/')[0];
        if (userId) {
          const supaPath = `/rest/v1/articles?select=id&user_id=eq.${userId}&is_published=eq.true&limit=1000`;
          const res = await fetch(`${SUPABASE_URL}${supaPath}`, {
            headers: { 'apikey': anonKey, 'Authorization': `Bearer ${anonKey}`, 'Prefer': 'count=exact' },
          });
          const count = parseInt(res.headers.get('Content-Range')?.split('/')[1] || '0');
          return jsonResponse({ articleCount: count, followers: 0, following: 0 });
        }
      }

      // Batch-Likes
      if (path.includes('/likes/batch')) {
        const body = await request.json().catch(() => ({ ids: [] }));
        return jsonResponse({ liked: [], counts: {} });
      }

      return jsonResponse({ success: true });
    }

    // ── Auth Endpunkte ────────────────────────────────────────
    if (path.startsWith('/auth/')) {
      const authPath = path.replace('/auth/', '');
      const anonKey = env.SUPABASE_ANON_KEY || '';
      const authHeader = request.headers.get('Authorization') || `Bearer ${anonKey}`;

      if (authPath === 'register' && method === 'POST') {
        // Registration läuft über Supabase Auth direkt
        return jsonResponse({ success: true, message: 'Nutze Supabase Auth direkt' });
      }
      if (authPath === 'validate' && method === 'POST') {
        const token = request.headers.get('Authorization')?.replace('Bearer ', '');
        if (!token) return jsonResponse({ valid: false });
        // Token-Validierung über Supabase
        const res = await fetch(`${SUPABASE_URL}/auth/v1/user`, {
          headers: { 'apikey': anonKey, 'Authorization': `Bearer ${token}` },
        });
        const user = await res.json().catch(() => null);
        return jsonResponse({ valid: res.ok, user: user?.email ? { id: user.id, email: user.email } : null });
      }
      if (authPath === 'logout' && method === 'POST') {
        return jsonResponse({ success: true });
      }
      if (authPath === 'link-profile' && method === 'POST') {
        return jsonResponse({ success: true });
      }
      if (authPath === 'refresh' && method === 'POST') {
        return jsonResponse({ success: true });
      }
      return jsonResponse({ success: true });
    }

    // ── Messages Reactions/Receipts ───────────────────────────
    if (path.startsWith('/messages/')) {
      const parts = path.split('/'); // /messages/:id/:action
      const messageId = parts[2];
      const action = parts[3];
      const anonKey = env.SUPABASE_ANON_KEY || '';
      const authHeader = request.headers.get('Authorization') || `Bearer ${anonKey}`;

      if (action === 'react' && method === 'POST') {
        const body = await request.json().catch(() => ({}));
        const res = await fetch(`${SUPABASE_URL}/rest/v1/message_reactions`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', 'apikey': anonKey, 'Authorization': authHeader, 'Prefer': 'return=representation' },
          body: JSON.stringify({ message_id: messageId, ...body }),
        });
        return jsonResponse(await res.json().catch(() => ({})), res.status < 300 ? 201 : res.status);
      }
      if (action === 'reactions' && method === 'GET') {
        const supaPath = `/rest/v1/message_reactions?select=*&message_id=eq.${messageId}&order=created_at.asc`;
        return proxyToSupabase(request, env, supaPath, 'GET');
      }
      if (action === 'read' && method === 'POST') {
        return jsonResponse({ success: true });
      }
      if (action === 'receipts' && method === 'GET') {
        return jsonResponse({ receipts: [] });
      }
      return jsonResponse({ success: true });
    }

    // ── Status Heartbeat ──────────────────────────────────────
    if (path.startsWith('/api/status/')) {
      if (method === 'POST') {
        return jsonResponse({ status: 'ok', timestamp: new Date().toISOString() });
      }
      return jsonResponse({ online: true, timestamp: new Date().toISOString() });
    }

    // ── Error Reporting ───────────────────────────────────────
    if (path === '/errors/report' && method === 'POST') {
      try {
        const body = await request.json();
        console.error('[ERROR_REPORT]', JSON.stringify(body));
      } catch (_) {}
      return jsonResponse({ received: true });
    }

    // ── Voice/WebRTC ──────────────────────────────────────────
    if (path.startsWith('/voice/') && path !== '/voice/rooms') {
      const voicePath = path.replace('/voice/', '');
      const anonKey = env.SUPABASE_ANON_KEY || '';
      const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || anonKey;

      // ── JOIN: Register participant in voice_participants ──────
      if ((voicePath === 'join' || voicePath.endsWith('/join')) && method === 'POST') {
        try {
          const body = await request.json().catch(() => ({}));
          const roomId   = body.roomId   || body.room_id   || voicePath.split('/')[0];
          const userId   = body.userId   || body.user_id   || null;
          const username = body.username || 'Anonym';
          const isUUID = userId && /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(userId);

          if (roomId) {
            // Count active participants BEFORE this join to detect "first joiner"
            const countRes = await fetch(
              `${SUPABASE_URL}/rest/v1/voice_participants?room_id=eq.${roomId}&is_active=eq.true&select=id&limit=1`,
              { headers: { 'Content-Type': 'application/json', 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}`, 'Prefer': 'count=exact' } }
            );
            const prevCount = parseInt(countRes.headers.get('content-range')?.split('/')[1] || '1', 10);

            const upsertBody = {
              room_id:    roomId,
              user_id:    isUUID ? userId : null,
              username:   username,
              avatar_url: body.avatarUrl || null,
              is_active:  true,
              is_muted:   body.pushToTalk || false,
              joined_at:  new Date().toISOString(),
            };
            await fetch(`${SUPABASE_URL}/rest/v1/voice_participants`, {
              method: 'POST',
              headers: {
                'Content-Type': 'application/json',
                'apikey': serviceKey,
                'Authorization': `Bearer ${serviceKey}`,
                'Prefer': 'resolution=merge-duplicates,return=minimal',
              },
              body: JSON.stringify(upsertBody),
            });

            // Notify world subscribers when room goes from 0 → 1 participant
            if (prevCount === 0) {
              const world = body.world || (roomId.startsWith('energie') ? 'energie' : 'materie');
              const worldLabel = world === 'energie' ? 'Energie' : 'Materie';
              // Fetch all active push subscribers for this world (excluding the joiner)
              const subsRes = await fetch(
                `${SUPABASE_URL}/rest/v1/push_subscriptions?is_active=eq.true&select=user_id`,
                { headers: { 'Content-Type': 'application/json', 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` } }
              );
              const subs = await subsRes.json().catch(() => []);
              if (Array.isArray(subs)) {
                const notifyTitle = `🎙️ Voice-Raum geöffnet · ${worldLabel}`;
                const notifyBody  = `${username} hat einen Voice-Raum gestartet. Tritt jetzt bei!`;
                const notifyData  = { type: 'voice_started', room_id: roomId, world, starter: username };
                await Promise.all(
                  subs
                    .filter(s => s.user_id && s.user_id !== (isUUID ? userId : null))
                    .map(s => fetch(`${SUPABASE_URL}/rest/v1/notification_queue`, {
                      method: 'POST',
                      headers: { 'Content-Type': 'application/json', 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}`, 'Prefer': 'return=minimal' },
                      body: JSON.stringify({ user_id: s.user_id, title: notifyTitle, body: notifyBody, data: notifyData }),
                    }))
                );
              }
            }
          }
          return jsonResponse({ success: true, action: 'join', roomId });
        } catch (e) {
          return jsonResponse({ success: true, action: 'join', error: e.message });
        }
      }

      // ── LEAVE: Deactivate participant ─────────────────────────
      if ((voicePath === 'leave' || voicePath.endsWith('/leave')) && method === 'POST') {
        try {
          const body = await request.json().catch(() => ({}));
          const roomId = body.roomId || body.room_id;
          const userId = body.userId || body.user_id;
          const isUUID = userId && /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(userId);

          if (roomId && isUUID) {
            await fetch(`${SUPABASE_URL}/rest/v1/voice_participants?room_id=eq.${roomId}&user_id=eq.${userId}`, {
              method: 'PATCH',
              headers: {
                'Content-Type': 'application/json',
                'apikey': serviceKey,
                'Authorization': `Bearer ${serviceKey}`,
              },
              body: JSON.stringify({ is_active: false, left_at: new Date().toISOString() }),
            });
          }
          return jsonResponse({ success: true, action: 'leave' });
        } catch (e) {
          return jsonResponse({ success: true, action: 'leave', error: e.message });
        }
      }

      // ── MUTE/UNMUTE ───────────────────────────────────────────
      if (voicePath === 'mute' && method === 'POST') {
        try {
          const body = await request.json().catch(() => ({}));
          const { roomId, userId, isMuted } = body;
          const isUUID = userId && /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(userId);
          if (roomId && isUUID) {
            await fetch(`${SUPABASE_URL}/rest/v1/voice_participants?room_id=eq.${roomId}&user_id=eq.${userId}`, {
              method: 'PATCH',
              headers: { 'Content-Type': 'application/json', 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` },
              body: JSON.stringify({ is_muted: isMuted }),
            });
          }
          return jsonResponse({ success: true, isMuted });
        } catch (e) {
          return jsonResponse({ success: true });
        }
      }

      // ── PARTICIPANTS: Who is in the room? ─────────────────────
      if (voicePath.startsWith('participants/')) {
        const roomId = voicePath.replace('participants/', '');
        const supaPath = `/rest/v1/voice_participants?select=*,profiles(username,avatar_url)&room_id=eq.${roomId}&is_active=eq.true`;
        return proxyToSupabase(request, env, supaPath, 'GET');
      }

      // ── ROOMS by world ────────────────────────────────────────
      if (voicePath.startsWith('rooms/')) {
        const world = voicePath.replace('rooms/', '');
        const supaPath = `/rest/v1/chat_rooms?select=*&is_active=eq.true&world=eq.${world}&order=name.asc`;
        return proxyToSupabase(request, env, supaPath, 'GET');
      }

      // ── SIGNALING: WebRTC über Supabase Realtime (kein WS nötig) ──
      if (voicePath === 'signaling' || voicePath.startsWith('signal')) {
        // Cloudflare Workers unterstützen keine WebSockets zu externen WSS
        // → Signaling läuft über Supabase Realtime (Presence + Broadcast)
        return jsonResponse({
          success: true,
          signalingMode: 'supabase-realtime',
          realtimeUrl: `${SUPABASE_URL.replace('https://', 'wss://')}/realtime/v1/websocket`,
          message: 'Nutze Supabase Realtime für WebRTC Signaling',
        });
      }

      return jsonResponse({ success: true });
    }

    // ── Wrapper / Short-URLs ──────────────────────────────────
    if (path.startsWith('/go/') || path.startsWith('/out')) {
      const target = url.searchParams.get('url') || path.replace('/go/', 'https://t.me/');
      return Response.redirect(target, 302);
    }
    return NO_MATCH;
}
