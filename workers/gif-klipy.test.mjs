// GIF search through KLIPY: normalization, missing key, upstream errors
// without leaking the key, safe content filter and the quota cache.
import { test } from 'node:test';
import assert from 'node:assert/strict';

import { handleGifRoutes, slimKlipyResults, normalizeGifQuery, KLIPY_CONTENT_FILTER, GIF_SEARCH_TTL, GIF_TRENDING_TTL } from './src/routes/gif.js';

const ORIGIN = 'https://api.example.test';
const KEY = 'secret-klipy-key-123';

const ITEM = {
  id: 42, slug: 'katze-42', title: 'Tanzende Katze', type: 'gif', tags: ['katze'],
  blur_preview: 'data:image/jpeg;base64,AAAA',
  file: {
    hd: { gif: { url: 'https://static.klipy.com/hd.gif', width: 498, height: 400, size: 900000 } },
    md: { gif: { url: 'https://static.klipy.com/md.gif', width: 320, height: 256, size: 400000 } },
    sm: { gif: { url: 'https://static.klipy.com/sm.gif', width: 200, height: 160, size: 150000 } },
    xs: { gif: { url: 'https://static.klipy.com/xs.gif', width: 100, height: 80, size: 50000 } },
  },
};
const ANSWER = { result: true, data: { data: [ITEM], current_page: 1, per_page: 24, has_next: true } };

// Replaces fetch and console.error; records calls and log lines.
function stub(handler) {
  const realFetch = globalThis.fetch;
  const realErr = console.error;
  const seen = [];
  const logs = [];
  globalThis.fetch = async (u, init = {}) => { seen.push(String(u)); return handler(String(u), init); };
  console.error = (...a) => { logs.push(a.map(String).join(' ')); };
  return { seen, logs, restore: () => { globalThis.fetch = realFetch; console.error = realErr; } };
}

// Minimal caches.default stand-in.
function stubCache() {
  const real = globalThis.caches;
  const store = new Map();
  globalThis.caches = { default: {
    match: async (req) => { const v = store.get(req.url); return v ? new Response(v.body, { headers: v.headers }) : undefined; },
    put: async (req, res) => { store.set(req.url, { body: await res.text(), headers: Object.fromEntries(res.headers) }); },
  } };
  return { store, restore: () => { if (real === undefined) delete globalThis.caches; else globalThis.caches = real; } };
}

async function call(path, env = { KLIPY_API_KEY: KEY }) {
  const url = new URL(`${ORIGIN}${path}`);
  const req = new Request(url, { method: 'GET' });
  return handleGifRoutes(req, env, null, url, url.pathname, 'GET');
}

test('KLIPY items are normalized to the shape the app reads', () => {
  const out = slimKlipyResults(ANSWER);
  assert.deepEqual(out, [{
    id: '42', title: 'Tanzende Katze', url: 'https://static.klipy.com/md.gif',
    preview: 'https://static.klipy.com/sm.gif', width: 320, height: 256,
  }]);
  // Missing sizes fall back, items without an https gif are dropped.
  const partial = slimKlipyResults({ data: { data: [
    { id: 1, file: { hd: { gif: { url: 'https://x.test/h.gif', width: 10, height: 5 } } } },
    { id: 2, file: { md: { gif: { url: 'http://insecure.test/a.gif' } } } },
    { id: 3, type: 'ad' },
    null,
  ] } }, 'Suche');
  assert.equal(partial.length, 1);
  assert.equal(partial[0].url, 'https://x.test/h.gif');
  assert.equal(partial[0].preview, 'https://x.test/h.gif');
  assert.equal(partial[0].title, 'Suche');
  assert.deepEqual(slimKlipyResults(null), []);
  assert.deepEqual(slimKlipyResults({ result: true, data: {} }), []);
});

test('queries are normalized for the cache', () => {
  assert.equal(normalizeGifQuery('  Tanzende   KATZE '), 'tanzende katze');
  assert.equal(normalizeGifQuery(null), '');
  assert.equal(normalizeGifQuery('a'.repeat(300)).length, 100);
});

test('missing KLIPY_API_KEY answers the friendly 503 without calling out', async () => {
  const s = stub(() => new Response('{}'));
  try {
    for (const env of [{}, { KLIPY_API_KEY: '  ' }, { TENOR_API_KEY: 'old-key' }]) {
      const res = await call('/api/gif/trending', env);
      assert.equal(res.status, 503);
      const data = await res.json();
      assert.equal(data.code, 'gif_unavailable');
      assert.deepEqual(data.gifs, []);
    }
    assert.equal(s.seen.length, 0);
  } finally { s.restore(); }
});

test('upstream errors answer 503 and never leak the key or URL', async () => {
  for (const status of [401, 429, 500]) {
    const s = stub(() => new Response(`bad key ${KEY}`, { status }));
    try {
      const res = await call('/api/gif/search?q=katze');
      assert.equal(res.status, 503);
      const text = await res.text();
      assert.ok(!text.includes(KEY));
      assert.ok(!text.includes('api.klipy.com'));
      assert.ok(s.logs.every((l) => !l.includes(KEY) && !l.includes('klipy.com/api')));
    } finally { s.restore(); }
  }
  // Network error whose message carries the URL.
  const s = stub((u) => { throw new TypeError(`fetch failed for ${u}`); });
  try {
    const res = await call('/api/gif/trending');
    assert.equal(res.status, 503);
    const text = await res.text();
    assert.ok(!text.includes(KEY));
    assert.ok(s.logs.length > 0 && s.logs.every((l) => !l.includes(KEY) && !l.includes('api.klipy.com')));
  } finally { s.restore(); }
  // Answer with result=false.
  const s2 = stub(() => new Response(JSON.stringify({ result: false, errors: { message: KEY } })));
  try {
    const res = await call('/api/gif/trending');
    assert.equal(res.status, 503);
    assert.ok(!(await res.text()).includes(KEY));
  } finally { s2.restore(); }
});

test('requests use the documented path, safe content filter and no personal data', async () => {
  const s = stub(() => new Response(JSON.stringify(ANSWER)));
  try {
    const res = await call('/api/gif/search?q=Katze&limit=5');
    assert.equal(res.status, 200);
    const data = await res.json();
    assert.equal(data.success, true);
    assert.equal(data.gifs[0].url, 'https://static.klipy.com/md.gif');
    assert.ok(!JSON.stringify(data).includes(KEY));
    const u = new URL(s.seen[0]);
    assert.equal(u.origin, 'https://api.klipy.com');
    assert.equal(u.pathname, `/api/v1/${KEY}/gifs/search`);
    assert.equal(KLIPY_CONTENT_FILTER, 'high');
    assert.equal(u.searchParams.get('content_filter'), 'high');
    assert.equal(u.searchParams.get('q'), 'katze');
    assert.equal(u.searchParams.get('per_page'), '8', 'search needs at least 8');
    assert.equal(u.searchParams.get('customer_id'), 'weltenbibliothek-app');
    assert.equal(u.searchParams.get('format_filter'), 'gif');

    await call('/api/gif/trending?limit=500');
    const t = new URL(s.seen[1]);
    assert.equal(t.pathname, `/api/v1/${KEY}/gifs/trending`);
    assert.equal(t.searchParams.get('content_filter'), 'high');
    assert.equal(t.searchParams.get('per_page'), '50');
    assert.equal(t.searchParams.get('q'), null);

    // Empty search falls back to trending, as before.
    await call('/api/gif/search?q=%20%20');
    assert.match(new URL(s.seen[2]).pathname, /\/gifs\/trending$/);
  } finally { s.restore(); }
});

test('answers are cached without the key; errors are not cached', async () => {
  const c = stubCache();
  let fail = true;
  const s = stub(() => (fail ? new Response('x', { status: 429 }) : new Response(JSON.stringify(ANSWER))));
  try {
    assert.equal((await call('/api/gif/search?q=Katze')).status, 503);
    assert.equal(c.store.size, 0, 'error not cached');
    fail = false;
    assert.equal((await call('/api/gif/search?q=Katze')).status, 200);
    const again = await call('/api/gif/search?q=%20katze%20');
    assert.equal(again.status, 200);
    assert.equal((await again.json()).gifs.length, 1);
    assert.equal(s.seen.length, 2, 'second search served from cache');
    for (const [k, v] of c.store) {
      assert.ok(!k.includes(KEY) && !v.body.includes(KEY));
      assert.match(v.headers['cache-control'], new RegExp(`max-age=${GIF_SEARCH_TTL}`));
    }
    await call('/api/gif/trending');
    await call('/api/gif/trending');
    assert.equal(s.seen.length, 3, 'trending served from cache');
    assert.ok(GIF_TRENDING_TTL >= 10 * 60 && GIF_TRENDING_TTL <= 30 * 60);
  } finally { s.restore(); c.restore(); }
});

test('rate limit still applies', async () => {
  const s = stub(() => new Response(JSON.stringify(ANSWER)));
  try {
    const res = await call('/api/gif/trending', { KLIPY_API_KEY: KEY, GIF_LIMITER: { limit: async () => ({ success: false }) } });
    assert.equal(res.status, 429);
    assert.equal(s.seen.length, 0);
  } finally { s.restore(); }
});
