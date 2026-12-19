import { allowed, clampInt } from '../lib/actor.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { errorResponse, jsonResponse } from '../lib/http.js';
import { rateLimitKey } from '../../media.mjs';

const TENOR_BASE = 'https://tenor.googleapis.com/v2';

/**
 * Reduces a Tenor result to what the app shows. Results without a GIF
 * address are left out.
 */
export function slimTenorResults(data, fallbackTitle = 'GIF') {
  const list = Array.isArray(data?.results) ? data.results : [];
  const out = [];
  for (const gif of list) {
    const media = gif?.media_formats?.gif;
    const tiny = gif?.media_formats?.tinygif;
    if (!media?.url || !/^https:\/\//.test(media.url)) continue;
    const dims = Array.isArray(media.dims) ? media.dims : [0, 0];
    out.push({
      id: String(gif.id || ''),
      title: String(gif.content_description || fallbackTitle).slice(0, 200),
      url: media.url,
      preview: tiny?.url && /^https:\/\//.test(tiny.url) ? tiny.url : media.url,
      width: Number(dims[0]) || 0,
      height: Number(dims[1]) || 0,
    });
  }
  return out;
}

// GET /api/gif/trending?limit=  and  GET /api/gif/search?q=&limit=
// The Tenor key lives only in the server secret TENOR_API_KEY. Without it
// the search answers 503 and the app shows a friendly note.
export async function handleGifRoutes(request, env, ctx, url, path, method) {
  if (path !== '/api/gif/trending' && path !== '/api/gif/search') return NO_MATCH;
  if (method !== 'GET') return errorResponse('Nur GET', 405);
  const key = env.TENOR_API_KEY || '';
  if (!key) {
    return jsonResponse({ success: false, code: 'gif_unavailable',
      error: 'Die GIF-Suche ist gerade nicht eingerichtet.', gifs: [] }, 503);
  }
  const ip = request.headers.get('CF-Connecting-IP') || 'unknown';
  if (!(await allowed(env.GIF_LIMITER, `gif:${rateLimitKey(ip)}`))) {
    return errorResponse('Zu viele Anfragen. Bitte kurz warten.', 429);
  }
  const limit = clampInt(url.searchParams.get('limit'), 20, 1, 50);
  const q = (url.searchParams.get('q') || '').trim().slice(0, 100);
  const params = new URLSearchParams({
    key, limit: String(limit), media_filter: 'gif,tinygif', contentfilter: 'medium', locale: 'de_DE',
  });
  let target = `${TENOR_BASE}/featured`;
  if (path === '/api/gif/search' && q) {
    params.set('q', q);
    target = `${TENOR_BASE}/search`;
  }
  try {
    const r = await fetch(`${target}?${params}`, { signal: AbortSignal.timeout(8000) });
    if (!r.ok) {
      console.error('tenor', r.status);
      return jsonResponse({ success: false, code: 'gif_unavailable',
        error: 'Die GIF-Suche antwortet gerade nicht.', gifs: [] }, 503);
    }
    const data = await r.json().catch(() => null);
    return jsonResponse({ success: true, gifs: slimTenorResults(data, q || 'GIF') }, 200, 300);
  } catch (e) {
    console.error('tenor', e?.message);
    return jsonResponse({ success: false, code: 'gif_unavailable',
      error: 'Die GIF-Suche antwortet gerade nicht.', gifs: [] }, 503);
  }
}
