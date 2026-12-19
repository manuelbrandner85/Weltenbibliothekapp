import assert from 'node:assert/strict';
import { test } from 'node:test';
import { NO_MATCH } from './src/lib/dispatch.js';
import { handleAdminKarten, pruefeVideoWahl } from './src/routes/admin/karten.js';

const admin = { username: 'pruefer', role: 'admin' };
const svc = { 'Content-Type': 'application/json', apikey: 'k', Authorization: 'Bearer k' };

async function rufe(method, path, { body, caller = admin, antworten = [] } = {}) {
  const alt = globalThis.fetch;
  const gesendet = [];
  globalThis.fetch = async (url, init = {}) => {
    gesendet.push({ url: String(url), method: init.method || 'GET', body: init.body });
    const a = antworten.shift() ?? { ok: true, json: [] };
    return new Response(JSON.stringify(a.json), { status: a.ok === false ? 500 : 200 });
  };
  try {
    const url = new URL(`https://w.example${path}`);
    const request = new Request(url, { method, body: body ? JSON.stringify(body) : undefined });
    const r = await handleAdminKarten(request, {}, {}, url, url.pathname, method, caller, 'k', svc);
    return { r, gesendet };
  } finally {
    globalThis.fetch = alt;
  }
}

test('other paths are not handled here', async () => {
  const { r } = await rufe('GET', '/api/admin/podcast');
  assert.equal(r, NO_MATCH);
});

test('only admins and editors may change the map', async () => {
  const { r } = await rufe('GET', '/api/admin/karten/vorschlaege', { caller: { username: 'x', role: 'moderator' } });
  assert.equal(r.status, 403);
});

test('a video choice needs a world, a place and a real YouTube id', () => {
  assert.equal(pruefeVideoWahl({ world: 'mars', ort: 'A', videoId: 'abcdefghijk' }).fehler, 'Unbekannte Welt.');
  assert.match(pruefeVideoWahl({ world: 'energie', ort: '', videoId: 'abcdefghijk' }).fehler, /Ort/);
  assert.match(pruefeVideoWahl({ world: 'energie', ort: 'Delphi', videoId: 'kurz' }).fehler, /YouTube/);
  const ok = pruefeVideoWahl({ world: 'energie', ort: ' Delphi ', videoId: 'abcdefghijk', titel: 'T' });
  assert.deepEqual(ok.zeile, { welt: 'energie', ort: 'Delphi', video_id: 'abcdefghijk', titel: 'T', kanal: '' });
});

test('listing filters by status and rejects unknown ones', async () => {
  const { r, gesendet } = await rufe('GET', '/api/admin/karten/vorschlaege?status=freigegeben&world=vorhang', {
    antworten: [{ json: [{ id: '1', name: 'A' }] }],
  });
  assert.equal(r.status, 200);
  assert.match(gesendet[0].url, /status=eq\.freigegeben&welt=eq\.vorhang/);
  assert.equal((await rufe('GET', '/api/admin/karten/vorschlaege?status=alles')).r.status, 400);
});

test('approving sets the status, the reviewer and writes the log', async () => {
  const id = '0f8fad5b-d9cb-469f-a165-70867728950e';
  const { r, gesendet } = await rufe('POST', `/api/admin/karten/vorschlaege/${id}/freigeben`, {
    antworten: [{ json: [{ id, welt: 'ursprung', name: 'Ort' }] }, { json: [] }],
  });
  assert.equal(r.status, 200);
  const patch = JSON.parse(gesendet[0].body);
  assert.equal(patch.status, 'freigegeben');
  assert.equal(patch.geprueft_von_name, 'pruefer');
  assert.ok(gesendet.some((g) => /admin_audit|audit/.test(g.url)));
});

test('rejecting keeps the reason; bad ids are refused', async () => {
  const id = '0f8fad5b-d9cb-469f-a165-70867728950e';
  const { gesendet } = await rufe('POST', `/api/admin/karten/vorschlaege/${id}/ablehnen`, {
    body: { grund: 'Keine Quelle' }, antworten: [{ json: [{ id, welt: 'materie', name: 'X' }] }],
  });
  assert.equal(JSON.parse(gesendet[0].body).grund, 'Keine Quelle');
  assert.equal((await rufe('POST', '/api/admin/karten/vorschlaege/abc/freigeben')).r.status, 400);
});

test('a video that YouTube does not know is not saved', async () => {
  const { r, gesendet } = await rufe('PUT', '/api/admin/karten/videos', {
    body: { world: 'energie', ort: 'Delphi', videoId: 'abcdefghijk' },
    antworten: [{ ok: false, json: {} }],
  });
  assert.equal(r.status, 422);
  assert.equal(gesendet.length, 1);
  assert.match(gesendet[0].url, /youtube\.com\/oembed/);
});

test('a checked video is stored once per place', async () => {
  const { r, gesendet } = await rufe('PUT', '/api/admin/karten/videos', {
    body: { world: 'energie', ort: 'Delphi', videoId: 'abcdefghijk' },
    antworten: [{ json: { title: 'Delphi Doku', author_name: 'Terra X' } }, { json: [{ ort: 'Delphi' }] }, { json: [] }],
  });
  assert.equal(r.status, 200);
  assert.match(gesendet[1].url, /karten_video_wahl\?on_conflict=welt,ort/);
  const zeile = JSON.parse(gesendet[1].body);
  assert.equal(zeile.titel, 'Delphi Doku');
  assert.equal(zeile.kanal, 'Terra X');
});
