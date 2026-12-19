// YouTube search without an API key: the same search endpoint the YouTube
// website itself uses (no quota, no cost). The public Piped mirrors the app
// used before are shut down, so this is the primary way now; Piped and the
// YouTube Data API (when a key is set) stay as fallbacks in the routes.

const SEARCH_URL = 'https://www.youtube.com/youtubei/v1/search?prettyPrint=false';
// "Videos only" search filter.
const ONLY_VIDEOS = 'EgIQAQ%3D%3D';

function textOf(t) {
  if (!t) return '';
  if (typeof t.simpleText === 'string') return t.simpleText;
  if (Array.isArray(t.runs)) return t.runs.map((r) => r.text || '').join('');
  return '';
}

/// All videoRenderer objects anywhere in the answer, in order.
export function videoRenderers(node, out = []) {
  if (Array.isArray(node)) {
    for (const v of node) videoRenderers(v, out);
  } else if (node && typeof node === 'object') {
    if (node.videoRenderer && typeof node.videoRenderer === 'object') {
      out.push(node.videoRenderer);
    }
    for (const k of Object.keys(node)) {
      if (k !== 'videoRenderer') videoRenderers(node[k], out);
    }
  }
  return out;
}

/// Turns the raw answer into plain video entries.
export function parseSearch(data, max = 10) {
  const seen = new Set();
  const videos = [];
  for (const v of videoRenderers(data)) {
    const id = String(v.videoId || '');
    if (!/^[A-Za-z0-9_-]{11}$/.test(id) || seen.has(id)) continue;
    // Live streams and upcoming premieres have no fixed length; skip them.
    if (!v.lengthText) continue;
    seen.add(id);
    videos.push({
      video_id: id,
      title: textOf(v.title),
      thumbnail_url: `https://img.youtube.com/vi/${id}/mqdefault.jpg`,
      channel_title: textOf(v.ownerText) || textOf(v.longBylineText) || null,
      description: textOf(v.detailedMetadataSnippets?.[0]?.snippetText) ||
        textOf(v.descriptionSnippet) || '',
      duration: textOf(v.lengthText),
    });
    if (videos.length >= max) break;
  }
  return videos;
}

/// Searches YouTube for videos. Returns [] when YouTube cannot be reached.
export async function searchYouTube(query, { max = 10, fetchImpl = fetch } = {}) {
  const q = String(query || '').trim().slice(0, 200);
  if (!q) return [];
  try {
    const res = await fetchImpl(SEARCH_URL, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Accept-Language': 'de-DE,de;q=0.9',
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36',
      },
      body: JSON.stringify({
        context: { client: { clientName: 'WEB', clientVersion: '2.20241210.01.00', hl: 'de', gl: 'DE' } },
        query: q,
        params: decodeURIComponent(ONLY_VIDEOS),
      }),
      signal: AbortSignal.timeout(8000),
    });
    if (!res.ok) return [];
    const n = Number.isFinite(Number(max)) ? Number(max) : 10;
    return parseSearch(await res.json(), Math.max(1, Math.min(20, n)));
  } catch (_) {
    return [];
  }
}
