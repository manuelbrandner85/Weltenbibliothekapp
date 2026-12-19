import { allowed, clampInt } from '../lib/actor.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { jsonResponse, errorResponse } from '../lib/http.js';
import { rateLimitKey } from '../../media.mjs';

// KLIPY GIF API (https://docs.klipy.com/gifs-api). The app key is part of
// the path, so the upstream URL must never be logged or returned.
const KLIPY_BASE = 'https://api.klipy.com/api/v1';
// Strictest content filter, the app is for all ages.
export const KLIPY_CONTENT_FILTER = 'high';
const KLIPY_LOCALE = 'de';
// Stable, non-personal id: answers are cached and shared by everyone, so
// no per-person id is sent to the provider.
const KLIPY_CUSTOMER_ID = 'weltenbibliothek-app';
// Search accepts 8..50 per page; trending 1..50.
const KLIPY_MIN_PER_PAGE = 8;

// Server-side cache to save provider quota.
export const GIF_TRENDING_TTL = 20 * 60;
export const GIF_SEARCH_TTL = 10 * 60;
const CACHE_ORIGIN = 'https://gif-cache.weltenbibliothek.internal';

const isHttps = (u) => typeof u === 'string' && /^https:\/\//.test(u);

/** Picks the first size variant that has an https GIF. */
function pickGif(file, sizes) {
  for (const s of sizes) {
    const g = file?.[s]?.gif;
    if (g && isHttps(g.url)) return g;
  }
  return null;
}

/**
 * Reduces a KLIPY answer to what the app shows:
 * { id, title, url, preview, width, height }. Items without a GIF address
 * (for example ads or stickers without a gif file) are left out.
 */
export function slimKlipyResults(data, fallbackTitle = 'GIF') {
  const list = Array.isArray(data?.data?.data) ? data.data.data : [];
  const out = [];
  for (const item of list) {
    if (!item || typeof item !== 'object') continue;
    const main = pickGif(item.file, ['md', 'hd', 'sm', 'xs']);
    if (!main) continue;
    const small = pickGif(item.file, ['sm', 'xs', 'md']) || main;
    out.push({
      id: String(item.id ?? item.slug ?? ''),
      title: String(item.title || fallbackTitle).slice(0, 200),
      url: main.url,
      preview: small.url,
      width: Number(main.width) || 0,
      height: Number(main.height) || 0,
    });
  }
  return out;
}

/** Same query, same cache entry: trimmed, lower case, single spaces. */
export function normalizeGifQuery(q) {
  return String(q || '').trim().toLowerCase().replace(/\s+/g, ' ').slice(0, 100);
}

const unavailable = (error) => jsonResponse({ success: false, code: 'gif_unavailable', error, gifs: [] }, 503);

// GET /api/gif/trending?limit=  and  GET /api/gif/search?q=&limit=
// The KLIPY key lives only in the server secret KLIPY_API_KEY. Without it
// the search answers 503 and the app shows a friendly note.
export async function handleGifRoutes(request, env, ctx, url, path, method) {
  if (path !== '/api/gif/trending' && path !== '/api/gif/search') return NO_MATCH;
  if (method !== 'GET') return errorResponse('Nur GET', 405);
  const key = String(env.KLIPY_API_KEY || '').trim();
  if (!key) return unavailable('Die GIF-Suche ist gerade nicht eingerichtet.');
  const ip = request.headers.get('CF-Connecting-IP') || 'unknown';
  if (!(await allowed(env.GIF_LIMITER, `gif:${rateLimitKey(ip)}`))) {
    return errorResponse('Zu viele Anfragen. Bitte kurz warten.', 429);
  }
  const limit = clampInt(url.searchParams.get('limit'), 20, 1, 50);
  const q = normalizeGifQuery(url.searchParams.get('q'));
  const isSearch = path === '/api/gif/search' && q.length > 0;

  // Cache key never contains the provider key.
  const cacheKey = new Request(`${CACHE_ORIGIN}/${isSearch ? 'search' : 'trending'}?${new URLSearchParams(
    isSearch ? { q, limit: String(limit) } : { limit: String(limit) })}`);
  const cache = typeof caches !== 'undefined' ? caches.default : null;
  if (cache) {
    try {
      const hit = await cache.match(cacheKey);
      if (hit) return jsonResponse(await hit.json(), 200, 300);
    } catch (_) { /* cache miss */ }
  }

  const params = new URLSearchParams({
    page: '1',
    per_page: String(Math.max(limit, KLIPY_MIN_PER_PAGE)),
    customer_id: KLIPY_CUSTOMER_ID,
    locale: KLIPY_LOCALE,
    content_filter: KLIPY_CONTENT_FILTER,
    format_filter: 'gif',
  });
  if (isSearch) params.set('q', q);
  const target = `${KLIPY_BASE}/${encodeURIComponent(key)}/gifs/${isSearch ? 'search' : 'trending'}?${params}`;

  let r;
  try {
    r = await fetch(target, { signal: AbortSignal.timeout(8000) });
  } catch (e) {
    // Only the error name: messages may contain the request URL.
    console.error('klipy fetch failed', e?.name || 'Error');
    return unavailable('Die GIF-Suche antwortet gerade nicht.');
  }
  if (!r.ok) {
    console.error('klipy status', r.status);
    return unavailable(r.status === 429
      ? 'Die GIF-Suche ist gerade ausgelastet. Bitte später noch einmal versuchen.'
      : 'Die GIF-Suche antwortet gerade nicht.');
  }
  const data = await r.json().catch(() => null);
  if (!data || data.result === false) {
    console.error('klipy bad answer');
    return unavailable('Die GIF-Suche antwortet gerade nicht.');
  }
  const body = { success: true, provider: 'klipy', gifs: slimKlipyResults(data, q || 'GIF').slice(0, limit) };
  if (cache && body.gifs.length > 0) {
    const ttl = isSearch ? GIF_SEARCH_TTL : GIF_TRENDING_TTL;
    const put = cache.put(cacheKey, new Response(JSON.stringify(body), {
      headers: { 'Content-Type': 'application/json', 'Cache-Control': `public, max-age=${ttl}` },
    })).catch(() => {});
    if (ctx?.waitUntil) ctx.waitUntil(put); else await put;
  }
  return jsonResponse(body, 200, 300);
}
