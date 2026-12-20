import { SUPABASE_URL } from './http.js';

// The types the table notifications accepts (notifications_type_check).
const TYPES = ['like', 'comment', 'follow', 'mention', 'system', 'message', 'achievement'];

/** A type the table accepts. Anything else was refused and never arrived. */
export function noticeType(type) {
  return TYPES.includes(type) ? type : 'system';
}

/**
 * Stores a notice in the app and queues the push. Returns
 * { inApp, push }: what was really stored.
 */
export async function storeNotice(headers, userId, type, title, body, data = {}) {
  if (!userId) return { inApp: false, push: false };
  const who = String(userId).startsWith('user_') ? { legacy_user_id: userId } : { user_id: userId };
  const h = { ...headers, 'Content-Type': 'application/json', Prefer: 'return=minimal' };
  const write = async (table, row) => {
    try {
      const r = await fetch(`${SUPABASE_URL}/rest/v1/${table}`, { method: 'POST', headers: h, body: JSON.stringify(row) });
      if (!r.ok) console.error(`${table}:`, r.status);
      return r.ok;
    } catch (_) {
      return false;
    }
  };
  const extra = data.type || type === noticeType(type) ? data : { type, ...data };
  const [inApp, push] = await Promise.all([
    write('notifications', { ...who, type: noticeType(type), title, body, data: extra }),
    write('notification_queue', { ...who, title, body, data: extra, status: 'pending' }),
  ]);
  return { inApp, push };
}
