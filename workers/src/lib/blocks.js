// People a member has blocked (migration v225). The list belongs to the
// account, so it is the same on every phone.
import { SUPABASE_URL } from './http.js';

export async function blockRpc(env, name, args) {
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  if (!key) throw new Error('no key');
  const r = await fetch(`${SUPABASE_URL}/rest/v1/rpc/${name}`, {
    method: 'POST',
    headers: { apikey: key, Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
    body: JSON.stringify(args),
    signal: AbortSignal.timeout(8000),
  });
  if (!r.ok) throw new Error(`supabase ${r.status}`);
  return r.json();
}

/**
 * The people of [targets] who have not blocked [me]. When the check itself
 * fails, nobody is dropped: a fault must not stop every call.
 */
export async function notBlocked(env, me, targets) {
  if (!targets.length) return targets;
  try {
    const free = await blockRpc(env, 'not_blocked_by', { p_me: me, p_targets: targets });
    return Array.isArray(free) ? targets.filter((t) => free.includes(t)) : targets;
  } catch (e) {
    console.error('block check', e?.message);
    return targets;
  }
}
