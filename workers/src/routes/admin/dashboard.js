// Newer routes of the admin area: livestreams, chat supervision, pictures
// for articles and planned messages.
import { canonicalUserId, logAudit } from '../../lib/admin-helpers.js';
import { NO_MATCH } from '../../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';
import { endLive, listLives } from '../../lib/live-admin.js';
import { searchArticleImages } from '../../lib/article-images.js';

const ROOMS = ['materie-allgemein', 'energie-allgemein', 'vorhang-allgemein', 'ursprung-allgemein'];
const MSG = 'id,room_id,user_id,username,avatar_url,avatar_emoji,message,content,message_type,created_at,edited_at';

/** PostgREST query for one page of a chat room, newest first. */
export function chatPageQuery(params) {
  const room = ROOMS.includes(params.get('room')) ? params.get('room') : null;
  if (!room) return null;
  const limit = Math.min(100, Math.max(1, parseInt(params.get('limit') || '50', 10) || 50));
  const out = [`select=${MSG}`, `room_id=eq.${room}`, 'is_deleted=eq.false',
    'order=created_at.desc,id.desc', `limit=${limit}`];
  const before = Date.parse(params.get('before') || '');
  if (Number.isFinite(before)) out.push(`created_at=lt.${encodeURIComponent(new Date(before).toISOString())}`);
  // Commas, brackets and quotes would change the filter, * and % are wildcards.
  const q = String(params.get('q') || '').replace(/[,()"\\*%]/g, ' ').replace(/\s+/g, ' ').trim().slice(0, 80);
  if (q) {
    const v = encodeURIComponent(`"*${q}*"`);
    out.push(`or=(message.ilike.${v},content.ilike.${v},username.ilike.${v})`);
  }
  return { query: out.join('&'), limit };
}

/** Where a planned message stands: sent, planned or missed. */
export function announcementState(row, now = Date.now()) {
  if (row?.sent === true) return 'sent';
  const due = Date.parse(row?.run_at || '');
  // The sender runs every five minutes and gives up after 24 hours.
  return Number.isFinite(due) && due < now - 24 * 3600000 ? 'missed' : 'planned';
}

/** Checked fields of a planned message, or { error }. */
export function announcementFields(body, now = Date.now(), { partial = false } = {}) {
  const out = {};
  if (!partial || 'title' in body) {
    out.title = String(body.title || '').trim().slice(0, 200);
    if (!out.title) return { error: 'Bitte einen Titel eingeben.' };
  }
  if (!partial || 'body' in body) {
    out.body = String(body.body || '').trim().slice(0, 2000);
    if (!out.body) return { error: 'Bitte einen Text eingeben.' };
  }
  if (!partial || 'run_at' in body) {
    const at = Date.parse(body.run_at || '');
    if (!Number.isFinite(at)) return { error: 'Bitte einen Zeitpunkt wählen.' };
    if (at < now - 5 * 60000) return { error: 'Der Zeitpunkt liegt in der Vergangenheit.' };
    out.run_at = new Date(at).toISOString();
  }
  if (!partial || 'world' in body) {
    const w = body.world && body.world !== 'all' ? String(body.world) : null;
    if (w && !['materie', 'energie', 'vorhang', 'ursprung'].includes(w)) return { error: 'Diese Welt gibt es nicht.' };
    out.world = w;
  }
  if (!partial || 'push' in body) out.push = body.push === true;
  return { fields: out };
}

export async function handleAdminDashboard(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif) {
  const rest = `${SUPABASE_URL}/rest/v1`;
  const json = async () => (await request.json().catch(() => null)) || {};

  if (path === '/api/admin/lives' && method === 'GET') {
    const res = await listLives(env, svcHeaders, caller).catch(() => ({ error: 'Der Live-Server antwortet gerade nicht. Bitte gleich noch einmal.', status: 502 }));
    return res.error ? errorResponse(res.error, res.status) : jsonResponse({ success: true, ...res });
  }
  if (path === '/api/admin/lives/end' && method === 'POST') {
    const body = await json();
    const room = String(body.room || '');
    const res = await endLive(env, caller, room).catch(() => ({ error: 'Der Livestream ließ sich nicht beenden. Bitte nochmal versuchen.', status: 502 }));
    if (res.error) return errorResponse(res.error, res.status);
    const reason = String(body.reason || '').trim().slice(0, 200);
    logAudit(svcHeaders, {
      admin_username: caller.username, action: 'live_end', room_name: room,
      details: { people: res.count, ...(reason ? { reason } : {}) },
    });
    const text = `Das Team hat den Livestream beendet.${reason ? ` Grund: ${reason}` : ''}`;
    await Promise.all(res.ids.slice(0, 50).map((id) => pushNotif(id, 'system', 'Livestream beendet', text, { type: 'live_end' })));
    return jsonResponse({ success: true, count: res.count });
  }

  if (path === '/api/admin/chat-messages' && method === 'GET') {
    const page = chatPageQuery(url.searchParams);
    if (!page) return errorResponse('Diesen Raum gibt es nicht.', 400);
    const r = await fetch(`${rest}/chat_messages?${page.query}`, { headers: svcHeaders });
    if (!r.ok) return errorResponse('Die Nachrichten ließen sich nicht laden.', 502);
    const rows = await r.json().catch(() => []);
    const messages = (Array.isArray(rows) ? rows : []).map((m) => ({
      ...m, message_id: m.id, content: m.content || m.message || '', message: m.message || m.content || '',
    }));
    return jsonResponse({ success: true, messages, has_more: messages.length >= page.limit });
  }

  if (path === '/api/admin/article-images' && method === 'GET') {
    const q = String(url.searchParams.get('q') || '').trim().slice(0, 120);
    if (q.length < 2) return errorResponse('Bitte einen Suchbegriff eingeben.', 400);
    try {
      return jsonResponse({ success: true, images: await searchArticleImages(q) });
    } catch (_) {
      return errorResponse('Die Bildersuche antwortet gerade nicht. Bitte gleich noch einmal.', 502);
    }
  }

  if (path === '/api/admin/announcements' && method === 'GET') {
    const r = await fetch(`${rest}/scheduled_announcements?select=*&order=run_at.desc&limit=200`, { headers: svcHeaders });
    if (!r.ok) return errorResponse('Die geplanten Mitteilungen ließen sich nicht laden.', 502);
    const rows = await r.json().catch(() => []);
    return jsonResponse({
      success: true,
      announcements: (Array.isArray(rows) ? rows : []).map((a) => ({ ...a, state: announcementState(a) })),
    });
  }
  if (path === '/api/admin/announcements' && method === 'POST') {
    if (!caller.isHighPrivilege) return errorResponse('Nur Admins dürfen Mitteilungen planen.', 403, 'insufficient_privilege');
    const done = announcementFields(await json());
    if (done.error) return errorResponse(done.error, 400);
    const r = await fetch(`${rest}/scheduled_announcements`, {
      method: 'POST',
      headers: { ...svcHeaders, Prefer: 'return=representation' },
      body: JSON.stringify({ ...done.fields, sent: false, created_by: caller.username }),
    });
    const row = r.ok ? (await r.json().catch(() => []))[0] : null;
    if (!row) return errorResponse('Die Mitteilung ließ sich nicht speichern. Bitte nochmal versuchen.', 502);
    logAudit(svcHeaders, {
      admin_username: caller.username, action: 'announcement_scheduled',
      details: { title: row.title, run_at: row.run_at, world: row.world },
    });
    return jsonResponse({ success: true, announcement: { ...row, state: announcementState(row) } });
  }
  if (path.startsWith('/api/admin/announcements/') && method === 'PATCH') {
    if (!caller.isHighPrivilege) return errorResponse('Nur Admins dürfen Mitteilungen ändern.', 403, 'insufficient_privilege');
    const id = canonicalUserId(path.split('/').pop());
    if (!id) return errorResponse('Diese Mitteilung gibt es nicht.', 400);
    const done = announcementFields(await json(), Date.now(), { partial: true });
    if (done.error) return errorResponse(done.error, 400);
    if (Object.keys(done.fields).length === 0) return errorResponse('Es wurde nichts geändert.', 400);
    // Not sent yet: what is out cannot be changed any more.
    const r = await fetch(`${rest}/scheduled_announcements?id=eq.${encodeURIComponent(id)}&sent=eq.false`, {
      method: 'PATCH', headers: { ...svcHeaders, Prefer: 'return=representation' }, body: JSON.stringify(done.fields),
    });
    if (!r.ok) return errorResponse('Die Änderung ließ sich nicht speichern. Bitte nochmal versuchen.', 502);
    const row = (await r.json().catch(() => []))[0];
    if (!row) return errorResponse('Diese Mitteilung wurde schon verschickt oder gelöscht.', 404);
    logAudit(svcHeaders, {
      admin_username: caller.username, action: 'announcement_edit',
      details: { title: row.title, run_at: row.run_at, world: row.world },
    });
    return jsonResponse({ success: true, announcement: { ...row, state: announcementState(row) } });
  }
  return NO_MATCH;
}
