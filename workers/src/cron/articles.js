import { SUPABASE_URL } from '../lib/http.js';

/** Publishes the articles whose time has come. Returns how many. */
export async function publishDueArticles(pushAuth, now = Date.now()) {
  const iso = new Date(now).toISOString();
  const r = await fetch(`${SUPABASE_URL}/rest/v1/articles?publish_at=lte.${iso}&is_published=eq.false&select=id`, {
    method: 'PATCH',
    headers: { ...pushAuth, 'Content-Type': 'application/json', Prefer: 'return=representation' },
    body: JSON.stringify({ is_published: true, published_at: iso, publish_at: null, updated_at: iso }),
  });
  if (!r.ok) throw new Error(`articles ${r.status}`);
  return (await r.json()).length;
}
