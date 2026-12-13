import test, { afterEach } from 'node:test';
import assert from 'node:assert/strict';

import worker from './api-worker.js';
import {
  isBanned, isExactThing, isFreeLicense, looksLikeSymbol, mapHit, mapPicture, pictureFile, validateQid, validateSearch,
} from './src/routes/symbole.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

const get = (path) => worker.fetch(new Request(`https://worker.test${path}`), {}, { waitUntil() {} });
const json = (body) => new Response(JSON.stringify(body), { status: 200, headers: { 'content-type': 'application/json' } });
const params = (o) => new URLSearchParams(o);
const item = (id, name, desc, { classes = [], file, sitelink = name, claims = {} } = {}) => ({
  id,
  labels: { de: { value: name } },
  descriptions: { de: { value: desc } },
  aliases: {},
  sitelinks: sitelink ? { dewiki: { title: sitelink } } : {},
  claims: {
    ...(classes.length ? { P31: classes.map((c) => ({ rank: 'normal', mainsnak: { datavalue: { value: { id: c } } } })) } : {}),
    ...(file ? { P18: [{ rank: 'normal', mainsnak: { datavalue: { value: file } } }] } : {}),
    ...claims,
  },
});
const filePage = (title, license = 'CC BY-SA 4.0') => ({
  title: `File:${title}`,
  imageinfo: [{
    thumburl: `https://upload.wikimedia.org/${title}/500px.png?utm_source=x`,
    descriptionurl: `https://commons.wikimedia.org/wiki/File:${title}`,
    extmetadata: { Artist: { value: '<a href="x">Erika Muster</a>' }, LicenseShortName: { value: license } },
  }],
});

// Offline stand-in for Wikidata, Wikipedia and Commons.
function fakeSources({ named = [], classed = [], entities = [], files = [], extract = '', more = false, sparqlDown = true, calls = [] }) {
  globalThis.fetch = async (input) => {
    const url = new URL(typeof input === 'string' ? input : input.url);
    calls.push(url);
    if (url.hostname === 'query.wikidata.org') {
      return sparqlDown ? new Response('bad gateway', { status: 502 }) : json({ results: { bindings: [{ c: { value: 'http://www.wikidata.org/entity/Q777' } }] } });
    }
    if (url.hostname === 'commons.wikimedia.org') return json({ query: { pages: files } });
    if (url.hostname === 'de.wikipedia.org') return json({ query: { pages: [{ extract }] } });
    const action = url.searchParams.get('action');
    if (action === 'wbsearchentities') return json({ search: named.map((id) => ({ id })) });
    if (action === 'query') return json({ ...(more ? { continue: { sroffset: 12 } } : {}), query: { search: classed.map((title) => ({ title })) } });
    const ids = url.searchParams.get('ids').split('|');
    return json({ entities: Object.fromEntries(ids.map((id) => [id, entities.find((e) => e.id === id) || { id, missing: '' }])) });
  };
}

test('search input is checked strictly', () => {
  assert.deepEqual(validateSearch(params({ q: '  Auge   der Vorsehung ' })), { q: 'Auge der Vorsehung', seite: 1 });
  assert.deepEqual(validateSearch(params({ q: '☯ Yin', seite: '3' })), { q: '☯ Yin', seite: 3 });
  for (const q of ['', 'x', 'a'.repeat(81), 'a<script>', 'a|b', 'a"b', 'a{b}']) assert.ok(validateSearch(params({ q })).error, q);
  for (const seite of ['0', '-1', '21', '1.5', 'zwei']) assert.ok(validateSearch(params({ q: 'Rune', seite })).error, seite);
});

test('only real item numbers pass', () => {
  assert.equal(validateQid(' Q42 '), 'Q42');
  for (const bad of ['', 'Q0', 'q42', 'Q42|Q43', 'P31', 'Q12x', null]) assert.equal(validateQid(bad), null);
});

test('only free licences are shown', () => {
  for (const ok of ['Public domain', 'CC0', 'CC BY 4.0', 'CC BY-SA 3.0 de', 'GFDL']) assert.ok(isFreeLicense(ok), ok);
  for (const no of ['', 'Fair use', 'CC BY-NC 4.0', 'CC BY-ND 2.0', 'CC BY-NC-SA 3.0', 'All rights reserved']) assert.ok(!isFreeLicense(no), no);
  assert.equal(mapPicture(filePage('a.png', 'Fair use')), null);
  assert.deepEqual(mapPicture(filePage('a.png')), {
    url: 'https://upload.wikimedia.org/a.png/500px.png', seite: 'https://commons.wikimedia.org/wiki/File:a.png',
    urheber: 'Erika Muster', lizenz: 'CC BY-SA 4.0', lizenz_url: '',
  });
});

test('banned signs are recognised by name, number and link', () => {
  assert.ok(isBanned(item('Q11284655', 'Hakenkreuz', '')));
  assert.ok(isBanned(item('Q5000', 'Abzeichen', '', { claims: { P361: [{ mainsnak: { datavalue: { value: { id: 'Q44687' } } } }] } })));
  for (const t of ['Swastika', 'SS-Runen', 'Flag of Nazi Germany (1935–1945).svg', 'Wolfsangel']) assert.ok(isBanned(null, t), t);
  assert.ok(isBanned(item('Q69264', 'Schwarze Sonne', '')));
  for (const t of ['Triskele', 'Schwarze Sonne', 'Wappen von Hessen', 'Wappen, eingeführt 1935', 'Sonne', 'Schlüssel']) assert.ok(!isBanned(null, t), t);
});

test('logos are never used as a picture', () => {
  const logo = item('Q1', 'Firma', '', { claims: { P154: [{ mainsnak: { datavalue: { value: 'Logo.svg' } } }] } });
  assert.equal(pictureFile(logo), '');
});

test('people, places and works are no symbols', () => {
  assert.ok(looksLikeSymbol(item('Q2', 'Triskele', 'keltisches Symbol')));
  assert.ok(looksLikeSymbol(item('Q3', 'X', '', { classes: ['Q777'] }), new Set(['Q777'])));
  assert.ok(!looksLikeSymbol(item('Q4', 'Triskele', 'Film von 2001', { classes: ['Q80071'] })));
  assert.ok(isExactThing(item('Q5000', 'Spirale', 'Kurve'), 'spirale'));
  assert.ok(!isExactThing(item('Q5001', 'Anker', 'Mensch', { classes: ['Q5'] }), 'Anker'));
  assert.ok(!isExactThing(item('Q5002', 'Anker', 'Ortsteil', { claims: { P625: [{}] } }), 'Anker'));
  assert.ok(!isExactThing(item('Q5003', 'Ankerkette', 'Kette'), 'Anker'));
});

test('a hit never carries a picture of a banned sign', () => {
  const pics = new Map([['Flag.svg', { url: 'x' }]]);
  assert.equal(mapHit(item('Q45513', 'Swastika', 'Kreuz', { file: 'Flag.svg' }), pics).bild, null);
  assert.ok(mapHit(item('Q9', 'Fahne', 'Flagge', { file: 'Flag.svg' }), pics).bild);
});

test('search merges name and class hits and survives a dead SPARQL service', async () => {
  fakeSources({
    named: ['Q10', 'Q11'], classed: ['Q12', 'Q10'], more: true,
    entities: [
      item('Q10', 'Triskele', 'keltisches Symbol', { classes: ['Q80071'], file: 'Triskele.svg' }),
      item('Q11', 'Triskele', 'estnische Band', { classes: ['Q4438121'] }),
      item('Q12', 'Swastika', 'Kreuz', { classes: ['Q80071'], file: 'Swastika.svg' }),
    ],
    files: [filePage('Triskele.svg'), filePage('Swastika.svg')],
  });
  const res = await get('/api/symbole/suche?q=Triskele');
  assert.equal(res.status, 200);
  const body = await res.json();
  assert.deepEqual(body.treffer.map((t) => t.id), ['Q10', 'Q12']);
  assert.equal(body.treffer[0].bild.lizenz, 'CC BY-SA 4.0');
  assert.equal(body.treffer[1].verboten, true);
  assert.equal(body.treffer[1].bild, null);
  assert.equal(body.weiter, true);
});

test('detail gives text, culture and sources', async () => {
  fakeSources({
    entities: [
      item('Q20', 'anch', 'Hieroglyphe', { classes: ['Q193762'], file: 'Anch.svg', claims: { P2596: [{ mainsnak: { datavalue: { value: { id: 'Q21' } } } }] } }),
      item('Q21', 'Altes Ägypten', ''), item('Q193762', 'Hieroglyphe', ''),
    ],
    files: [filePage('Anch.svg')], extract: 'Das Anch ist ein Zeichen.',
  });
  const body = await (await get('/api/symbole/detail?id=Q20')).json();
  assert.equal(body.name, 'Anch');
  assert.deepEqual(body.kultur, ['Altes Ägypten']);
  assert.deepEqual(body.art, ['Hieroglyphe']);
  assert.equal(body.text, 'Das Anch ist ein Zeichen.');
  assert.deepEqual(body.quellen.map((q) => q.name), ['Wikipedia', 'Wikidata', 'Wikimedia Commons']);
});

test('detail of a banned sign has the legal note and no picture', async () => {
  fakeSources({ entities: [item('Q11284655', 'Hakenkreuz', 'Swastika der NSDAP', { file: 'Flag.svg' })], files: [filePage('Flag.svg')] });
  const body = await (await get('/api/symbole/detail?id=Q11284655')).json();
  assert.equal(body.bild, null);
  assert.match(body.hinweis, /§ 86a StGB/);
});

test('every failure is a 200 with a German message and no cache', async () => {
  globalThis.fetch = async () => new Response('down', { status: 503 });
  for (const path of ['/api/symbole/suche?q=Ausfall', '/api/symbole/detail?id=Q99999', '/api/symbole/suche?q=x', '/api/symbole/detail?id=abc']) {
    const res = await get(path);
    assert.equal(res.status, 200, path);
    assert.ok((await res.json()).error, path);
    assert.ok(!/max-age=[1-9]/.test(res.headers.get('cache-control') || ''), path);
  }
});

test('unknown paths and methods stay with the router', async () => {
  assert.equal((await get('/api/symbole/unbekannt')).status, 404);
});
