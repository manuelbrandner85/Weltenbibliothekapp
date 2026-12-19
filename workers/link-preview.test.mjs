// Run: node --test workers/link-preview.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  checkPreviewUrl,
  fetchPreview,
  hostIsPublic,
  isPrivateAddress,
  parsePreview,
  readLimited,
  PREVIEW_MAX_BYTES,
} from './src/lib/link-preview.js';

test('only public http and https links on default ports pass', () => {
  assert.ok(checkPreviewUrl('https://example.org/artikel?id=1'));
  assert.ok(checkPreviewUrl('http://example.org'));
  assert.equal(checkPreviewUrl('ftp://example.org/'), null);
  assert.equal(checkPreviewUrl('file:///etc/passwd'), null);
  assert.equal(checkPreviewUrl('javascript:alert(1)'), null);
  assert.equal(checkPreviewUrl('https://user:pw@example.org/'), null);
  assert.equal(checkPreviewUrl('https://example.org:8443/'), null);
  assert.equal(checkPreviewUrl(''), null);
  assert.equal(checkPreviewUrl(`https://example.org/${'a'.repeat(3000)}`), null);
});

test('internal names and private addresses are refused', () => {
  for (const u of [
    'http://localhost/', 'http://api.localhost/', 'http://127.0.0.1/', 'http://10.1.2.3/',
    'http://172.16.0.1/', 'http://192.168.1.1/', 'http://169.254.169.254/latest/meta-data',
    'http://0.0.0.0/', 'http://100.64.0.1/', 'http://[::1]/', 'http://[fd00::1]/',
    'http://[fe80::1]/', 'http://[::ffff:127.0.0.1]/', 'http://[::ffff:10.0.0.1]/',
    'http://2130706433/', 'http://0x7f.0.0.1/', 'http://017700000001/',
    'http://router/', 'http://printer.local/', 'http://db.internal/', 'http://224.0.0.1/',
  ]) {
    assert.equal(checkPreviewUrl(u), null, u);
  }
  assert.ok(checkPreviewUrl('http://8.8.8.8/'));
  assert.ok(checkPreviewUrl('http://[2606:4700:4700::1111]/'));
});

test('address classification', () => {
  assert.equal(isPrivateAddress('192.168.0.10'), true);
  assert.equal(isPrivateAddress('1.1.1.1'), false);
  assert.equal(isPrivateAddress('fc00::5'), true);
  assert.equal(isPrivateAddress('2a00:1450:4001::200e'), false);
  assert.equal(isPrivateAddress('64:ff9b::a00:1'), true);
  assert.equal(isPrivateAddress('nonsense'), true);
});

function dnsFetch(answers) {
  return async (url) => {
    const type = new URL(url).searchParams.get('type');
    const list = (answers[type] || []).map((data) => ({ type: type === 'A' ? 1 : 28, data }));
    return new Response(JSON.stringify({ Answer: list }), { status: 200 });
  };
}

test('host names that resolve to private addresses are refused', async () => {
  assert.equal(await hostIsPublic('evil.example', dnsFetch({ A: ['127.0.0.1'] })), false);
  assert.equal(await hostIsPublic('mixed.example', dnsFetch({ A: ['93.184.216.34'], AAAA: ['::1'] })), false);
  assert.equal(await hostIsPublic('none.example', dnsFetch({})), false);
  assert.equal(await hostIsPublic('ok.example', dnsFetch({ A: ['93.184.216.34'] })), true);
});

test('open graph data is read and cleaned', () => {
  const html = `<html><head><title>Fallback</title>
    <meta property="og:title" content="Die &amp; Welt">
    <meta name="description" content="  Viele   Leerzeichen  ">
    <meta property="og:image" content="/bild.jpg">
    <meta property="og:site_name" content="Beispiel"></head><body>x</body></html>`;
  const p = parsePreview(html, 'https://example.org/a/b');
  assert.equal(p.title, 'Die & Welt');
  assert.equal(p.description, 'Viele Leerzeichen');
  assert.equal(p.image_url, 'https://example.org/bild.jpg');
  assert.equal(p.site_name, 'Beispiel');
});

test('preview images pointing inside are dropped', () => {
  const html = '<head><title>T</title><meta property="og:image" content="http://127.0.0.1/x.png"></head>';
  assert.equal(parsePreview(html, 'https://example.org/').image_url, null);
});

test('bodies are cut at the size limit', async () => {
  const big = 'a'.repeat(PREVIEW_MAX_BYTES * 2);
  const text = await readLimited(new Response(big));
  assert.equal(text.length, PREVIEW_MAX_BYTES);
});

const publicHost = async () => true;

test('redirects to private addresses are refused', async () => {
  const fetchImpl = async () => new Response(null, { status: 302, headers: { location: 'http://169.254.169.254/' } });
  const r = await fetchPreview('https://example.org/', { fetchImpl, resolveHost: publicHost });
  assert.equal(r.error, 'url_not_allowed');
});

test('redirect chains are limited', async () => {
  let n = 0;
  const fetchImpl = async () => new Response(null, { status: 301, headers: { location: `https://example.org/${++n}` } });
  const r = await fetchPreview('https://example.org/', { fetchImpl, resolveHost: publicHost });
  assert.equal(r.error, 'too_many_redirects');
  assert.equal(n, 4);
});

test('non-html answers give no preview', async () => {
  const fetchImpl = async () => new Response('{}', { status: 200, headers: { 'content-type': 'application/json' } });
  const r = await fetchPreview('https://example.org/', { fetchImpl, resolveHost: publicHost });
  assert.equal(r.error, 'not_html');
});

test('a normal page gives a preview, redirects are followed', async () => {
  const fetchImpl = async (url, opts) => {
    assert.equal(opts.redirect, 'manual');
    if (url === 'https://example.org/') {
      return new Response(null, { status: 301, headers: { location: '/seite' } });
    }
    return new Response('<head><meta property="og:title" content="Seite"></head>', {
      status: 200, headers: { 'content-type': 'text/html; charset=utf-8' },
    });
  };
  const r = await fetchPreview('https://example.org/', { fetchImpl, resolveHost: publicHost });
  assert.equal(r.preview.title, 'Seite');
  assert.equal(r.preview.url, 'https://example.org/seite');
});

test('a host that resolves inside stops the fetch before any request', async () => {
  let fetched = false;
  const fetchImpl = async () => {
    fetched = true;
    return new Response('');
  };
  const r = await fetchPreview('https://intern.example/', { fetchImpl, resolveHost: async () => false });
  assert.equal(r.error, 'url_not_allowed');
  assert.equal(fetched, false);
});

test('IPv6: only global unicast outside special ranges is public', () => {
  const priv = [
    '::', '::1', '::ffff:8.8.8.8', '::ffff:127.0.0.1', '::ffff:0:0', '::0808:0808', '::8.8.8.8',
    '64:ff9b::808:808', '64:ff9b:1::1', '100::1', 'fc00::1', 'fd12:3456::1', 'fe80::1', 'febf::1',
    'ff02::1', '2001:db8::1', '2002:c0a8:0101::1', '2002:0808:0808::1', '2001::1', '2001:0:4136::1',
    '2001:10::1', '2001:20::1', '3ffe::1', '3fff::1', '4000::1', 'e000::1',
  ];
  for (const ip of priv) assert.equal(isPrivateAddress(ip), true, ip);
  const pub = ['2a00:1450:4001::200e', '2606:4700:4700::1111', '2001:4860:4860::8888', '3fff:1000::1'];
  for (const ip of pub) assert.equal(isPrivateAddress(ip), false, ip);
});

test('IPv6 literals in URLs follow the same rule', () => {
  assert.equal(checkPreviewUrl('http://[::ffff:8.8.8.8]/'), null);
  assert.equal(checkPreviewUrl('http://[64:ff9b::a00:1]/'), null);
  assert.equal(checkPreviewUrl('http://[2002:a00:1::1]/'), null);
  assert.ok(checkPreviewUrl('https://[2606:4700:4700::1111]/'));
});

test('every redirect hop gets the host check again', async () => {
  const asked = [];
  const resolveHost = async (h) => {
    asked.push(h);
    return h !== 'rebind.example';
  };
  const fetchImpl = async () => new Response(null, { status: 302, headers: { location: 'https://rebind.example/x' } });
  const r = await fetchPreview('https://example.org/', { fetchImpl, resolveHost });
  assert.equal(r.error, 'url_not_allowed');
  assert.deepEqual(asked, ['example.org', 'rebind.example']);
});

test('the preview image is dropped when its host is not public', async () => {
  const page = (img) => new Response(`<head><meta property="og:title" content="T"><meta property="og:image" content="${img}"></head>`, {
    status: 200, headers: { 'content-type': 'text/html' },
  });
  const resolveHost = async (h) => h !== 'intern-bild.example';
  let r = await fetchPreview('https://example.org/', { fetchImpl: async () => page('https://intern-bild.example/a.jpg'), resolveHost });
  assert.equal(r.preview.title, 'T');
  assert.equal(r.preview.image_url, null);
  r = await fetchPreview('https://example.org/', { fetchImpl: async () => page('https://cdn.example.org/a.jpg'), resolveHost });
  assert.equal(r.preview.image_url, 'https://cdn.example.org/a.jpg');
  r = await fetchPreview('https://example.org/', { fetchImpl: async () => page('http://10.0.0.1/a.jpg'), resolveHost: async () => true });
  assert.equal(r.preview.image_url, null);
});
