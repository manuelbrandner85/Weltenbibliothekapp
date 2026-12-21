// Link previews for chat messages, fetched by the worker instead of the app.
//
// Note on DNS rebinding: a Cloudflare Worker cannot pin the IP address that
// fetch() connects to, so the DNS check below and the real connection can in
// theory see different answers. This is acceptable because Workers egress
// runs on Cloudflare's public network and cannot reach private ranges, our
// own infrastructure or cloud metadata endpoints anyway. The checks are a
// second line: every hop (start URL, each manual redirect, max 3, and the
// preview image) is checked again, with strict time and size limits.
//
// The app never contacts the linked site itself (no IP leak, no CORS). The
// worker only fetches public http(s) pages: private, loopback, link-local and
// metadata addresses are refused, also when a host name resolves to them or a
// redirect points there. Every fetch is limited in time and size.

export const PREVIEW_TIMEOUT_MS = 5000;
export const PREVIEW_MAX_BYTES = 262144; // 256 KB are enough for <head>
export const PREVIEW_MAX_REDIRECTS = 3;
const MAX_URL_LENGTH = 2048;

/** Parses an IPv4 literal into four numbers, or null. */
export function parseIPv4(host) {
  const m = /^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$/.exec(host);
  if (!m) return null;
  const parts = m.slice(1).map(Number);
  return parts.every((n) => n >= 0 && n <= 255) ? parts : null;
}

/** True for addresses that must never be fetched (RFC 1918, loopback ...). */
export function isPrivateIPv4(parts) {
  const [a, b] = parts;
  return (
    a === 0 || a === 10 || a === 127 ||
    (a === 100 && b >= 64 && b <= 127) || // carrier-grade NAT
    (a === 169 && b === 254) || // link-local, cloud metadata
    (a === 172 && b >= 16 && b <= 31) ||
    (a === 192 && b === 168) ||
    (a === 192 && b === 0) || // 192.0.0.0/24 + 192.0.2.0/24
    (a === 198 && (b === 18 || b === 19)) || // benchmarking
    (a === 198 && b === 51) || (a === 203 && b === 0) || // documentation
    a >= 224 // multicast, reserved, broadcast
  );
}

/** Expands an IPv6 literal (without brackets) into 8 numbers, or null. */
export function parseIPv6(host) {
  let h = host.toLowerCase();
  if (!h.includes(':')) return null;
  const zone = h.indexOf('%');
  if (zone >= 0) h = h.slice(0, zone);
  // Embedded IPv4 (::ffff:1.2.3.4)
  const lastColon = h.lastIndexOf(':');
  const tail = h.slice(lastColon + 1);
  let v4 = null;
  if (tail.includes('.')) {
    v4 = parseIPv4(tail);
    if (!v4) return null;
    h = `${h.slice(0, lastColon + 1)}${((v4[0] << 8) | v4[1]).toString(16)}:${((v4[2] << 8) | v4[3]).toString(16)}`;
  }
  const halves = h.split('::');
  if (halves.length > 2) return null;
  const head = halves[0] ? halves[0].split(':') : [];
  const rest = halves.length === 2 && halves[1] ? halves[1].split(':') : [];
  const missing = 8 - head.length - rest.length;
  if (halves.length === 1 && missing !== 0) return null;
  if (missing < 0) return null;
  const groups = [...head, ...Array(halves.length === 2 ? missing : 0).fill('0'), ...rest];
  if (groups.length !== 8) return null;
  const out = [];
  for (const g of groups) {
    if (!/^[0-9a-f]{1,4}$/.test(g)) return null;
    out.push(parseInt(g, 16));
  }
  return out;
}

/**
 * Only global unicast (2000::/3) is allowed. Everything else is refused as a
 * whole: ::/128, ::1, ::ffff:0:0/96 (mapped), ::/96 (IPv4-compatible),
 * 64:ff9b::/96 and 64:ff9b:1::/48 (NAT64), 100::/64 (discard), fc00::/7,
 * fe80::/10, ff00::/8 and all other reserved space lie outside 2000::/3.
 * Inside 2000::/3 the special ranges are refused too.
 */
export function isPrivateIPv6(g) {
  if ((g[0] & 0xe000) !== 0x2000) return true; // not 2000::/3
  if (g[0] === 0x2001 && g[1] < 0x0200) return true; // 2001::/23 IETF (Teredo, ORCHID, ...)
  if (g[0] === 0x2001 && g[1] === 0x0db8) return true; // 2001:db8::/32 documentation
  if (g[0] === 0x2002) return true; // 2002::/16 6to4 can embed any IPv4
  if (g[0] === 0x3ffe) return true; // 3ffe::/16 old 6bone
  if (g[0] === 0x3fff && g[1] < 0x1000) return true; // 3fff::/20 documentation
  return false;
}

/** True when an address literal (IPv4 or IPv6) is not public. */
export function isPrivateAddress(ip) {
  const v4 = parseIPv4(ip);
  if (v4) return isPrivateIPv4(v4);
  const v6 = parseIPv6(ip);
  if (v6) return isPrivateIPv6(v6);
  return true; // unknown format: refuse
}

/**
 * Checks a URL before any network access. Returns the parsed URL or null.
 * Only http/https, default ports, no credentials, no internal host names.
 */
export function checkPreviewUrl(raw) {
  if (typeof raw !== 'string' || raw.length === 0 || raw.length > MAX_URL_LENGTH) return null;
  let u;
  try {
    u = new URL(raw);
  } catch (_) {
    return null;
  }
  if (u.protocol !== 'http:' && u.protocol !== 'https:') return null;
  if (u.username || u.password) return null;
  if (u.port && u.port !== '80' && u.port !== '443') return null;
  let host = u.hostname.toLowerCase();
  if (host.startsWith('[') && host.endsWith(']')) host = host.slice(1, -1);
  if (!host || host.endsWith('.')) host = host.replace(/\.+$/, '');
  if (!host) return null;
  if (host === 'localhost' || host.endsWith('.localhost')) return null;
  if (/\.(local|internal|lan|home|corp|intranet|arpa)$/.test(host)) return null;
  // Integer or hex IPv4 forms (http://2130706433/, http://0x7f.1/) are refused.
  // (The URL parser already turns most of them into dotted form.)
  if (host.split('.').every((p) => /^(0x[0-9a-f]*|\d+)$/i.test(p))) {
    const v4 = parseIPv4(host);
    if (!v4 || isPrivateIPv4(v4)) return null;
  }
  if (host.includes(':')) {
    if (isPrivateAddress(host)) return null;
  } else if (!host.includes('.')) {
    return null; // single-label names are internal
  }
  return u;
}

/**
 * Resolves a host name over DNS-over-HTTPS and refuses it when any address
 * is private (protects against DNS names that point inside).
 */
export async function hostIsPublic(host, fetchImpl = fetch) {
  let h = host.toLowerCase();
  if (h.startsWith('[')) h = h.slice(1, -1);
  if (parseIPv4(h) || h.includes(':')) return !isPrivateAddress(h);
  const addrs = [];
  for (const type of ['A', 'AAAA']) {
    try {
      const r = await fetchImpl(
        `https://cloudflare-dns.com/dns-query?name=${encodeURIComponent(h)}&type=${type}`,
        { headers: { accept: 'application/dns-json' }, signal: AbortSignal.timeout(3000) },
      );
      if (!r.ok) return false;
      const j = await r.json();
      for (const a of Array.isArray(j?.Answer) ? j.Answer : []) {
        if (a?.type === 1 || a?.type === 28) addrs.push(String(a.data));
      }
    } catch (_) {
      return false;
    }
  }
  return addrs.length > 0 && addrs.every((a) => !isPrivateAddress(a));
}

/** Reads at most [max] bytes of a body. */
export async function readBytesLimited(res, max) {
  if (!res.body) return new Uint8Array(0);
  const reader = res.body.getReader();
  const chunks = [];
  let size = 0;
  try {
    while (size < max) {
      const { done, value } = await reader.read();
      if (done) break;
      const room = max - size;
      chunks.push(value.length > room ? value.subarray(0, room) : value);
      size += Math.min(value.length, room);
    }
  } finally {
    reader.cancel().catch(() => {});
  }
  const all = new Uint8Array(size);
  let off = 0;
  for (const c of chunks) {
    all.set(c, off);
    off += c.length;
  }
  return all;
}

/** Reads at most [max] bytes of a body as text. */
export async function readLimited(res, max = PREVIEW_MAX_BYTES) {
  return new TextDecoder('utf-8', { fatal: false }).decode(await readBytesLimited(res, max));
}

function decodeEntities(s) {
  return s
    .replace(/&#(\d+);/g, (_, n) => {
      const c = Number(n);
      return c > 0 && c < 0x110000 ? String.fromCodePoint(c) : '';
    })
    .replace(/&#x([0-9a-f]+);/gi, (_, n) => {
      const c = parseInt(n, 16);
      return c > 0 && c < 0x110000 ? String.fromCodePoint(c) : '';
    })
    .replace(/&quot;/g, '"').replace(/&#39;|&apos;/g, "'")
    .replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&nbsp;/g, ' ')
    .replace(/&amp;/g, '&');
}

function clean(s, max) {
  if (!s) return null;
  const t = decodeEntities(String(s)).replace(/\s+/g, ' ').trim();
  if (!t) return null;
  return t.length > max ? `${t.slice(0, max - 1)}…` : t;
}

function metaContent(head, keys) {
  const tags = head.match(/<meta\b[^>]*>/gi) || [];
  for (const key of keys) {
    for (const tag of tags) {
      const name = /\b(?:property|name)\s*=\s*["']([^"']+)["']/i.exec(tag);
      if (!name || name[1].toLowerCase() !== key) continue;
      const content = /\bcontent\s*=\s*"([^"]*)"/i.exec(tag) || /\bcontent\s*=\s*'([^']*)'/i.exec(tag);
      if (content && content[1].trim()) return content[1];
    }
  }
  return null;
}

/** Pulls title, description, image and site name out of an HTML page. */
export function parsePreview(html, pageUrl) {
  const headEnd = html.search(/<\/head>/i);
  const head = headEnd > 0 ? html.slice(0, headEnd) : html;
  const titleTag = /<title[^>]*>([\s\S]*?)<\/title>/i.exec(head);
  const title = clean(metaContent(head, ['og:title', 'twitter:title']) || (titleTag && titleTag[1]), 160);
  const description = clean(metaContent(head, ['og:description', 'twitter:description', 'description']), 300);
  const siteName = clean(metaContent(head, ['og:site_name', 'application-name']), 80);
  let imageUrl = null;
  const img = metaContent(head, ['og:image:secure_url', 'og:image', 'twitter:image', 'twitter:image:src']);
  if (img) {
    try {
      const abs = new URL(decodeEntities(img.trim()), pageUrl);
      if (checkPreviewUrl(abs.toString())) imageUrl = abs.toString();
    } catch (_) { /* no image */ }
  }
  let host = null;
  try {
    host = new URL(pageUrl).hostname.replace(/^www\./, '');
  } catch (_) { /* ignore */ }
  return { url: pageUrl, title, description, image_url: imageUrl, site_name: siteName || host };
}

/**
 * Fetches a preview. Redirects are followed by hand so every hop is checked.
 * Returns the preview object, or null when the page is not allowed or has
 * nothing to show.
 */
export async function fetchPreview(rawUrl, { fetchImpl = fetch, resolveHost = hostIsPublic } = {}) {
  let url = checkPreviewUrl(rawUrl);
  if (!url) return { error: 'url_not_allowed' };
  for (let hop = 0; hop <= PREVIEW_MAX_REDIRECTS; hop++) {
    if (!(await resolveHost(url.hostname, fetchImpl))) return { error: 'url_not_allowed' };
    let res;
    try {
      res = await fetchImpl(url.toString(), {
        redirect: 'manual',
        headers: {
          'User-Agent': 'Mozilla/5.0 (compatible; WeltenbibliothekPreview/1.0)',
          Accept: 'text/html,application/xhtml+xml;q=0.9',
        },
        signal: AbortSignal.timeout(PREVIEW_TIMEOUT_MS),
      });
    } catch (_) {
      return { error: 'unreachable' };
    }
    if (res.status >= 300 && res.status < 400) {
      const loc = res.headers.get('location');
      res.body?.cancel?.().catch?.(() => {});
      if (!loc) return { error: 'unreachable' };
      let next;
      try {
        next = new URL(loc, url);
      } catch (_) {
        return { error: 'url_not_allowed' };
      }
      url = checkPreviewUrl(next.toString());
      if (!url) return { error: 'url_not_allowed' };
      continue;
    }
    if (!res.ok) {
      res.body?.cancel?.().catch?.(() => {});
      return { error: 'unreachable' };
    }
    const type = (res.headers.get('content-type') || '').toLowerCase();
    if (!type.includes('text/html') && !type.includes('application/xhtml')) {
      res.body?.cancel?.().catch?.(() => {});
      return { error: 'not_html' };
    }
    const declared = Number(res.headers.get('content-length') || 0);
    if (declared > 10 * PREVIEW_MAX_BYTES) {
      res.body?.cancel?.().catch?.(() => {});
      return { error: 'too_large' };
    }
    const html = await readLimited(res);
    const preview = parsePreview(html, url.toString());
    // The image URL goes to the app, which loads it directly: its host must
    // pass the same public-address check, otherwise it is dropped.
    if (preview.image_url) {
      let ok = false;
      try {
        ok = await resolveHost(new URL(preview.image_url).hostname, fetchImpl);
      } catch (_) {
        ok = false;
      }
      if (!ok) preview.image_url = null;
    }
    if (!preview.title && !preview.description && !preview.image_url) return { error: 'empty' };
    return { preview };
  }
  return { error: 'too_many_redirects' };
}
