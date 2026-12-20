import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';
import { proxyToSupabase } from '../lib/supabase.js';
import { requireAdmin, verifyAnonJwt } from '../lib/auth.js';
import { UUID_RE, allowed, clampInt, pgValue, profileForUid, resolveActor } from '../lib/actor.js';
import { canonicalUserId, checkOutranks, endAreaBlock, logAudit, outOfReach } from '../lib/admin-helpers.js';
import { rateLimitKey } from '../../media.mjs';
import {
  chatFlagId, fileChatReport, fileCommentReport, findCommunityItem, listChatFlags, removeCommunityItem, updateReportStatus,
} from '../lib/reports.js';

// AI gateway functions the app may call (POST /api/ai/<name>).
const GATEWAY_AI_PATHS = new Set(['auto-tag', 'recommendations', 'suggestions', 'similar', 'trending', 'autocomplete']);

// Hosts the short links may lead to.
export const REDIRECT_HOSTS = ['t.me', 'telegram.me', 'weltenbibliothek-api.brandy13062.workers.dev', 'github.com'];

/**
 * Target of /go/<name> (a Telegram channel) or /out?url=... (only to the
 * allowed hosts, https). Null when the link is not allowed.
 */
export function redirectTarget(path, rawUrl) {
  if (path.startsWith('/go/')) {
    const name = path.slice(4);
    if (!/^[A-Za-z0-9_]{3,64}(\/[0-9]{1,10})?$/.test(name)) return null;
    return `https://t.me/${name}`;
  }
  if (!rawUrl) return null;
  let u;
  try { u = new URL(rawUrl); } catch (_) { return null; }
  if (u.protocol !== 'https:' || u.username || u.password) return null;
  if (!REDIRECT_HOSTS.includes(u.hostname.toLowerCase())) return null;
  return u.toString();
}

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
          if (!GATEWAY_AI_PATHS.has(aiPath)) return errorResponse('Unbekannte KI-Funktion.', 404);
          const ip = request.headers.get('CF-Connecting-IP') || 'unknown';
          if (!(await allowed(env.AI_ASK_LIMITER, `aigw:${rateLimitKey(ip)}`))) {
            return errorResponse('Zu viele KI-Anfragen. Bitte kurz warten.', 429);
          }
          const raw = await request.text().catch(() => '');
          if (raw.length > 20000) return errorResponse('Die Anfrage ist zu lang.', 413);
          let body;
          try { body = JSON.parse(raw || '{}'); } catch (_) { return errorResponse('Ungültige Anfrage.', 400); }
          if (!body || typeof body !== 'object' || Array.isArray(body)) return errorResponse('Ungültige Anfrage.', 400);
          // The client never sets the instructions of the model.
          delete body.system;
          delete body.system_prompt;
          delete body.systemPrompt;
          const res = await fetch(`${gatewayUrl}/api/ai/${aiPath}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(body),
            signal: AbortSignal.timeout(30000),
          }).catch(() => null);

          if (!res || !res.ok) {
            return errorResponse('Die KI ist gerade nicht erreichbar. Bitte gleich noch einmal.', 503, 'EXTERNAL_API_FAILED');
          }
          const data = await res.json().catch(() => null);
          if (data === null) return errorResponse('Die KI ist gerade nicht erreichbar. Bitte gleich noch einmal.', 503, 'EXTERNAL_API_FAILED');
          return jsonResponse(data);
        }

        if (method === 'GET') {
          if (aiPath === 'trending') {
            const limit = clampInt(url.searchParams.get('limit'), 10, 1, 50);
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
              .slice(0, limit)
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
        // POST /api/moderation/report-comment { comment_id, reason } -- a
        // signed-in member reports a comment.
        if (method === 'POST' && path === '/api/moderation/report-comment') {
          const actor = await resolveActor(request, env);
          if (!actor) return errorResponse('Bitte melde dich an, um etwas zu melden.', 401);
          const saved = await fileCommentReport(svcHeaders, await request.json().catch(() => ({})),
            { id: actor.uid, name: actor.username });
          if (saved.error) return errorResponse(saved.error, saved.status);
          return jsonResponse({ success: true, already: saved.already === true });
        }
        // POST /api/moderation/remove-content { kind: post|comment, id, reason }
        // -- the team removes something of a person below its own rank.
        if (method === 'POST' && path === '/api/moderation/remove-content') {
          const auth = await requireAdmin(request, env);
          if (auth.response) return auth.response;
          if (auth.caller.role === 'content_editor') return errorResponse('Das dürfen nur Moderatoren und Admins.', 403);
          const body = await request.json().catch(() => ({}));
          const reason = String(body.reason || '').trim().slice(0, 300);
          if (reason.length < 3) return errorResponse('Bitte gib einen Grund an.', 400);
          const item = await findCommunityItem(svcHeaders, body.kind, body.id);
          if (item.error) return errorResponse(item.error, item.status);
          const author = item.row.user_id ? await profileForUid(env, String(item.row.user_id)) : null;
          if (item.row.user_id && !author?.id && !auth.caller.isRootAdmin) {
            return errorResponse('Der Rang der Person ließ sich nicht prüfen. Bitte gleich noch einmal.', 503);
          }
          if (author && outOfReach(auth.caller, author.role, author.id)) {
            return errorResponse('Das darf nur jemand mit höherem Rang entfernen.', 403);
          }
          const done = await removeCommunityItem(svcHeaders, body.kind, item.row, { reason, reviewer: auth.caller.username });
          if (done.error) return errorResponse(done.error, done.status);
          logAudit(svcHeaders, {
            admin_username: auth.caller.username, action: `community_${body.kind}_remove`,
            target_id: author?.id || item.row.user_id || null,
            target_username: item.row.username || item.row.author || null, world: item.row.world || null,
            details: { reason, id: item.row.id, text: String(item.row.content || '').slice(0, 500) },
          });
          return jsonResponse({ success: true, closed_reports: done.closed });
        }
        // POST /api/moderation/pin { room_id, message_id, preview, off } --
        // pins a chat message for everybody, or takes the pin away.
        if (method === 'POST' && path === '/api/moderation/pin') {
          const auth = await requireAdmin(request, env);
          if (auth.response) return auth.response;
          if (auth.caller.role === 'content_editor') return errorResponse('Das dürfen nur Moderatoren und Admins.', 403);
          const body = await request.json().catch(() => ({}));
          const room = String(body.room_id || '');
          const messageId = String(body.message_id || '');
          if (!/^[a-z0-9_-]{3,80}$/i.test(room) || !/^[\w-]{1,80}$/.test(messageId)) {
            return errorResponse('Die Nachricht wurde nicht gefunden.', 400);
          }
          const off = body.off === true;
          const r = off
            ? await fetch(`${SUPABASE_URL}/rest/v1/pinned_messages?room_id=eq.${pgValue(room)}&message_id=eq.${pgValue(messageId)}`,
              { method: 'DELETE', headers: svcHeaders })
            : await fetch(`${SUPABASE_URL}/rest/v1/pinned_messages?on_conflict=room_id,message_id`, {
              method: 'POST',
              headers: { ...svcHeaders, Prefer: 'resolution=merge-duplicates,return=minimal' },
              body: JSON.stringify({
                room_id: room, message_id: messageId, preview: [...String(body.preview || '')].slice(0, 280).join(''),
                pinned_by: auth.caller.username, pinned_by_role: auth.caller.role,
              }),
            });
          if (!r.ok) return errorResponse('Das Anpinnen hat nicht geklappt. Bitte gleich noch einmal.', 502);
          logAudit(svcHeaders, {
            admin_username: auth.caller.username, action: off ? 'chat_unpin' : 'chat_pin',
            room_name: room, details: { message_id: messageId },
          });
          return jsonResponse({ success: true, pinned: !off });
        }
        // POST /api/moderation/mute-user -- silences chat writing for a while
        // (profiles.muted_until, read by the chat). It never bans.
        if (method === 'POST' && path.includes('/mute-user') && !path.includes('/unmute-user')) {
          const auth = await requireAdmin(request, env);
          if (auth.response) return auth.response;
          const body = await request.json().catch(() => ({}));
          const target = canonicalUserId(body.user_id || body.userId);
          if (!target) return errorResponse('Ungültige userId', 400);
          const checked = await checkOutranks(auth.caller, target, svcHeaders);
          if (checked.error) return errorResponse(checked.error.message, checked.error.status);
          const { profileId } = checked;
          const minutes = clampInt(body.duration_minutes ?? body.durationMinutes, 60, 1, 60 * 24 * 30);
          const until = new Date(Date.now() + minutes * 60000).toISOString();
          const r = await fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${pgValue(profileId)}`, {
            method: 'PATCH', headers: { ...svcHeaders, 'Prefer': 'return=representation' },
            body: JSON.stringify({ muted_until: until }),
          }).catch(() => null);
          const rows = r && r.ok ? await r.json().catch(() => []) : null;
          if (!rows) return errorResponse('Stummschalten hat nicht geklappt.', 502);
          if (rows.length === 0) return errorResponse('Profil nicht gefunden', 404);
          return jsonResponse({ success: true, action: 'muted', mute_type: 'temporary', expires_at: until, mute_expires_at: until });
        }
        // POST /api/moderation/unmute-user -- ends only the mute.
        if (method === 'POST' && path.includes('/unmute-user')) {
          const auth = await requireAdmin(request, env);
          if (auth.response) return auth.response;
          const body = await request.json().catch(() => ({}));
          const target = canonicalUserId(body.user_id || body.userId);
          if (!target) return errorResponse('Ungültige userId', 400);
          const checked = await checkOutranks(auth.caller, target, svcHeaders);
          if (checked.error) return errorResponse(checked.error.message, checked.error.status);
          const { profileId } = checked;
          if (!await endAreaBlock(svcHeaders, profileId, 'chat')) return errorResponse('Stummschaltung aufheben hat nicht geklappt.', 502);
          const r = await fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${pgValue(profileId)}`, {
            method: 'PATCH', headers: svcHeaders,
            body: JSON.stringify({ muted_until: null }),
          }).catch(() => null);
          if (!r || !r.ok) return errorResponse('Stummschaltung aufheben hat nicht geklappt.', 502);
          // Also the admin quick-action record (admin_mutes), so both agree.
          fetch(`${SUPABASE_URL}/rest/v1/admin_mutes?user_id=eq.${pgValue(profileId)}`, {
            method: 'DELETE', headers: svcHeaders,
          }).catch(() => {});
          return jsonResponse({ success: true, action: 'unmuted' });
        }
        // GET /api/moderation/check-mute/:world/:userId
        if (method === 'GET' && path.includes('/check-mute')) {
          const parts = path.split('/');
          const target = canonicalUserId(parts[parts.length - 1]);
          let is_muted = false;
          let mute_expires_at = null;
          if (target) {
            const col = UUID_RE.test(target) ? 'id' : 'legacy_user_id';
            const res = await fetch(
              `${SUPABASE_URL}/rest/v1/profiles?select=muted_until&${col}=eq.${pgValue(target)}&limit=1`,
              { headers: svcHeaders }
            );
            const data = await res.json().catch(() => []);
            const until = Array.isArray(data) ? Date.parse(data[0]?.muted_until || '') : NaN;
            if (!Number.isNaN(until) && until > Date.now()) {
              is_muted = true;
              mute_expires_at = new Date(until).toISOString();
            }
          }
          return jsonResponse({ success: true, is_muted, mute_expires_at });
        }
        // GET /api/moderation/log/:world
        if (method === 'GET' && path.includes('/log/')) {
          const auth = await requireAdmin(request, env);
          if (auth.response) return auth.response;
          const world = path.split('/')[4] || 'materie';
          const limit = clampInt(url.searchParams.get('limit'), 50, 1, 200);
          // Lade Profil-Updates als Moderation-Log (Proxy)
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/profiles?select=id,username,role,updated_at&world=eq.${pgValue(world)}&order=updated_at.desc&limit=${limit}`,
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
        console.error('moderation error', e?.message);
        return jsonResponse({ success: false, error: 'Das hat nicht geklappt. Bitte gleich noch einmal.' }, 500);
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

    // ── Voice/WebRTC ──────────────────────────────────────────
    if (path.startsWith('/voice/') && path !== '/voice/rooms') {
      const voicePath = path.replace('/voice/', '');
      const anonKey = env.SUPABASE_ANON_KEY || '';
      const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || anonKey;

      // ── JOIN: Register participant in voice_participants ──────
      if ((voicePath === 'join' || voicePath.endsWith('/join')) && method === 'POST') {
        try {
          // Who joins comes from the verified token.
          const actor = await resolveActor(request, env);
          if (!actor) return errorResponse('Bitte melde dich neu an.', 401, 'auth_required');
          if (!(await allowed(env.VOICE_JOIN_LIMITER, `vj:${actor.uid}`))) {
            return errorResponse('Zu viele Versuche. Bitte kurz warten.', 429);
          }
          const body = await request.json().catch(() => ({}));
          const roomId   = String(body.roomId || body.room_id || voicePath.split('/')[0] || '').slice(0, 120);
          if (!roomId || roomId === 'join') return errorResponse('Kein Raum angegeben.', 400);
          const userId   = actor.uid;
          const username = actor.username || 'Mitglied';

          {
            // Count active participants BEFORE this join to detect "first joiner"
            const countRes = await fetch(
              `${SUPABASE_URL}/rest/v1/voice_participants?room_id=eq.${pgValue(roomId)}&is_active=eq.true&select=id&limit=1`,
              { headers: { 'Content-Type': 'application/json', 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}`, 'Prefer': 'count=exact' } }
            );
            const prevCount = parseInt(countRes.headers.get('content-range')?.split('/')[1] || '1', 10);

            const upsertBody = {
              room_id:    roomId,
              user_id:    userId,
              username:   username,
              avatar_url: actor.profile?.avatar_url || null,
              is_active:  true,
              is_muted:   body.pushToTalk === true,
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

            // Notify the members of this world when the room goes from 0 to 1,
            // at most once per room in ten minutes.
            if (prevCount === 0) {
              const world = ['materie', 'energie', 'vorhang', 'ursprung'].includes(body.world)
                ? body.world : (roomId.startsWith('energie') ? 'energie' : 'materie');
              const worldLabel = world.charAt(0).toUpperCase() + world.slice(1);
              const svc = { 'Content-Type': 'application/json', 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` };
              const since = new Date(Date.now() - 10 * 60000).toISOString();
              const recent = await fetch(
                `${SUPABASE_URL}/rest/v1/notification_queue?data->>type=eq.voice_started&data->>room_id=eq.${pgValue(roomId)}&created_at=gte.${since}&select=id&limit=1`,
                { headers: svc }
              ).then((r) => (r.ok ? r.json() : [])).catch(() => []);
              if (!Array.isArray(recent) || recent.length === 0) {
                const subs = await fetch(
                  `${SUPABASE_URL}/rest/v1/push_subscriptions?is_active=eq.true&select=user_id&limit=2000`,
                  { headers: svc }
                ).then((r) => (r.ok ? r.json() : [])).catch(() => []);
                const ids = [...new Set((Array.isArray(subs) ? subs : [])
                  .map((x) => String(x.user_id || ''))
                  .filter((id) => UUID_RE.test(id) && id !== actor.uid && id !== actor.profileId))];
                // Only members whose profile belongs to this world.
                const inWorld = new Set();
                for (let i = 0; i < ids.length; i += 100) {
                  const chunk = ids.slice(i, i + 100);
                  const rows = await fetch(
                    `${SUPABASE_URL}/rest/v1/profiles?id=in.(${chunk.join(',')})&world=eq.${pgValue(world)}&select=id`,
                    { headers: svc }
                  ).then((r) => (r.ok ? r.json() : [])).catch(() => []);
                  for (const p of Array.isArray(rows) ? rows : []) inWorld.add(String(p.id));
                }
                const notifyTitle = `🎙️ Voice-Raum geöffnet · ${worldLabel}`;
                const notifyBody  = `${username} hat einen Voice-Raum gestartet. Tritt jetzt bei!`;
                const notifyData  = { type: 'voice_started', room_id: roomId, world, starter: username };
                const rows = [...inWorld].map((id) => ({ user_id: id, title: notifyTitle, body: notifyBody, data: notifyData }));
                if (rows.length > 0) {
                  await fetch(`${SUPABASE_URL}/rest/v1/notification_queue`, {
                    method: 'POST',
                    headers: { ...svc, 'Prefer': 'return=minimal' },
                    body: JSON.stringify(rows),
                  }).catch(() => null);
                }
              }
            }
          }
          return jsonResponse({ success: true, action: 'join', roomId });
        } catch (e) {
          console.error('voice join error', e?.message);
          return errorResponse('Beitreten hat nicht geklappt. Bitte gleich noch einmal.', 500);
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
        const supaPath = `/rest/v1/voice_participants?select=*,profiles(username,avatar_url)&room_id=eq.${pgValue(roomId)}&is_active=eq.true`;
        return proxyToSupabase(request, env, supaPath, 'GET');
      }

      // ── ROOMS by world ────────────────────────────────────────
      if (voicePath.startsWith('rooms/')) {
        const world = voicePath.replace('rooms/', '');
        const supaPath = `/rest/v1/chat_rooms?select=*&is_active=eq.true&world=eq.${pgValue(world)}&order=name.asc`;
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
    if (path.startsWith('/go/') || path === '/out' || path.startsWith('/out/')) {
      const target = redirectTarget(path, url.searchParams.get('url'));
      if (!target) return errorResponse('Dieser Link ist nicht erlaubt.', 400);
      return Response.redirect(target, 302);
    }
    return NO_MATCH;
}
