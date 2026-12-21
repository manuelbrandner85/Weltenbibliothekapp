// Areas the admin can close for one person, checked in one place before the
// routes run. Who is asking comes from the verified sign-in only.
import { resolveActor } from './actor.js';
import { getActiveRestrictionScopes } from './admin-helpers.js';
import { jsonResponse } from './http.js';

/** Stay open also for a fully closed account: own state, appeal, reports. */
const ALWAYS_OPEN = ['/api/account/', '/api/admin/', '/api/notifications', '/api/push/', '/auth/',
  '/errors/report', '/api/livekit/webhook', '/api/call/leave', '/api/voice/session/leave', '/voice/leave', '/api/update'];

const CALL_WRITE = ['/api/call/start', '/api/call/invite', '/api/call/answer', '/api/call/reply'];
const PRIVATE_WRITE = ['/api/private/create', '/api/private/invite', '/api/private/respond', '/api/private/send'];
// Own protection: reporting, deleting own messages, leaving, ending a
// friendship, who may reach me. These stay open.
const FRIENDS_OPEN = ['/api/dm/report', '/api/dm/delete', '/api/dm/group-leave', '/api/dm/badge',
  '/api/friends/remove', '/api/friends/settings'];
const LIVE = ['/api/livekit/token', '/api/livekit/lead', '/api/livekit/moment', '/api/livekit/invite',
  '/api/livekit/stream/start', '/api/livekit/recording/start', '/api/voice/session/join', '/voice/join'];
const RESEARCH = ['/recherche', '/api/recherche', '/api/rabbit-hole', '/api/spurensuche', '/api/osint', '/api/tools/osint'];

/**
 * The area a request belongs to, or null when it needs no check.
 * room is the live room name for the token route: a private call counts as
 * direct message, everything else as livestream.
 */
export function areaOf(method, path, room = '') {
  if (method === 'OPTIONS' || ALWAYS_OPEN.some((p) => path.startsWith(p))) return null;
  if (path === '/api/livekit/token' && /^call[-_]/.test(String(room))) return 'direct_messages';
  if (LIVE.includes(path) || /^\/voice\/.+\/join$/.test(path)) return 'livestream';
  if (RESEARCH.some((p) => path === p || path.startsWith(`${p}/`))) return 'research_tools';
  if (FRIENDS_OPEN.includes(path)) return null;
  if (path.startsWith('/api/dm/')) return 'direct_messages';
  if (path.startsWith('/api/friends/') && method !== 'GET' && method !== 'HEAD') return 'direct_messages';
  if (method === 'GET' || method === 'HEAD') {
    return path.startsWith('/api/private/') ? 'direct_messages' : null;
  }
  if (path === '/api/chat/messages' || path === '/api/chat/voice-upload'
    || (method === 'PUT' && path.startsWith('/api/chat/messages/'))) return 'chat';
  if (CALL_WRITE.includes(path) || PRIVATE_WRITE.includes(path)) return 'direct_messages';
  if (path.startsWith('/api/call/')) return null; // running calls: hang up, notes, log
  if (path === '/posts/create' || path === '/api/articles') return 'create_articles';
  if (path === '/comments/create' || /^\/api\/community\/comment/.test(path)) return 'comment';
  if (path === '/api/gamification/add-xp') return 'earn_xp';
  return 'all';
}

const NAMES = {
  chat: 'Der Chat', livestream: 'Der Livestream', direct_messages: 'Private Nachrichten und Anrufe',
  create_articles: 'Beiträge schreiben', comment: 'Kommentieren', earn_xp: 'Punkte sammeln',
  research_tools: 'Die Recherche', all: 'Dein Konto',
};

export function closedResponse(area, scopes) {
  const full = scopes.includes('all');
  return jsonResponse({
    success: false,
    error: full ? 'Dein Konto ist gerade gesperrt.' : `${NAMES[area]} ist für dich gerade gesperrt.`,
    code: full ? 'account_restricted' : `${area}_restricted`,
  }, 403);
}

/** A 403 answer when the area is closed for the caller, otherwise null. */
export async function areaGate(request, env, path, method, deps = {}) {
  const who = deps.actor || resolveActor;
  const scopesOf = deps.scopes || getActiveRestrictionScopes;
  if (!env.SUPABASE_SERVICE_ROLE_KEY || !areaOf(method, path)) return null;
  let room = '';
  let shownName = '';
  if (path === '/api/livekit/token' && method === 'POST') {
    const body = await request.clone().json().catch(() => null);
    room = typeof body?.roomName === 'string' ? body.roomName : '';
    shownName = typeof body?.displayName === 'string' ? body.displayName.trim().slice(0, 80) : '';
  }
  const area = areaOf(method, path, room);
  const actor = await who(request, env);
  if (!actor && !shownName) return null;
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  const scopes = await scopesOf({ apikey: key, Authorization: `Bearer ${key}` }, {
    userId: actor?.profileId || actor?.uid || null,
    username: actor?.username || shownName || null,
  });
  return scopes.includes('all') || scopes.includes(area) ? closedResponse(area, scopes) : null;
}
