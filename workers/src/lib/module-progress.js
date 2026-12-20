import { SUPABASE_URL } from './http.js';

// Only these two worlds keep a progress per person.
export const PROGRESS_WORLDS = ['vorhang', 'ursprung'];

/** Progress of one person in all worlds, newest first, each row with its world. */
export async function readProgress(svcHeaders, userId) {
  const lists = await Promise.all(PROGRESS_WORLDS.map(async (world) => {
    const r = await fetch(`${SUPABASE_URL}/rest/v1/user_${world}_progress?user_id=eq.${encodeURIComponent(userId)}&select=*&order=completed_at.desc.nullslast&limit=200`,
      { headers: svcHeaders });
    const rows = r.ok ? await r.json().catch(() => []) : [];
    return (Array.isArray(rows) ? rows : []).map((x) => ({ ...x, world }));
  }));
  return lists.flat().sort((a, b) => Date.parse(b.completed_at || 0) - Date.parse(a.completed_at || 0));
}
