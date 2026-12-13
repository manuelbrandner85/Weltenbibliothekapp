// Run: node --test workers/planet.test.mjs
import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import worker from './api-worker.js';
import {
  decodeEntities, deWikiTitle, endangermentDe, eventTitleDe, htmlToText, mapApod, mapConservation, mapEonetEvent,
  mapIss, mapLanguoid, mapObservation, mapPlanets, mapQuake, mapTaxon, mapWikiSummary, parseApodRss, parseCoord,
  parseValuesetValue, parseVolcanoRss, photoCredit, photoSize, placeDe, polygonCenter, shorten, speciesGroup,
  apodDeutsch, cleanApod, speciesUrl, splitForTranslation, thinTrack, translateEnDe, validateGlottocode, validateId, validateQuakeQuery,
  validateSpeciesQuery, validateWikiTitle,
} from './src/routes/planet.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

const params = (q) => new URLSearchParams(q);
const call = async (path, env = {}) => {
  const r = await worker.fetch(new Request(`https://worker.test${path}`), env, { waitUntil() {} });
  return { status: r.status, body: await r.json() };
};

// ── Fixtures (trimmed real answers) ─────────────────────────────────────────

const OBSERVATION = {
  id: 419903443,
  observed_on: '2026-12-13',
  place_guess: 'Parrs Cross Rd, Auckland, NZ',
  location: '-36.9059923037,174.6226168641',
  geojson: { type: 'Point', coordinates: [174.6226168641, -36.9059923037] },
  uri: 'https://www.inaturalist.org/observations/419903443',
  photos: [{
    id: 773933594, license_code: 'cc-by-nc',
    url: 'https://inaturalist-open-data.s3.amazonaws.com/photos/773933594/square.jpg',
    attribution: '(c) Jono R, some rights reserved (CC BY-NC)',
  }],
  taxon: { id: 12716, name: 'Turdus merula', preferred_common_name: 'Amsel', iconic_taxon_name: 'Aves' },
};

const TAXON = {
  id: 41967, name: 'Panthera tigris', rank: 'species', preferred_common_name: 'Tiger', iconic_taxon_name: 'Mammalia',
  observations_count: 9574, wikipedia_url: 'https://de.wikipedia.org/wiki/Tiger',
  conservation_status: { status: 'EN', authority: 'IUCN Red List', iucn: 40, place: null },
  conservation_statuses: [{ status: 'S2', authority: 'NatureServe', iucn: 40, place: { id: 7590 } }],
  ancestors: [
    { rank: 'kingdom', name: 'Animalia', preferred_common_name: 'Tiere' },
    { rank: 'phylum', name: 'Chordata', preferred_common_name: 'Chordatiere' },
    { rank: 'subphylum', name: 'Vertebrata', preferred_common_name: 'Wirbeltiere' },
    { rank: 'class', name: 'Mammalia', preferred_common_name: 'Säugetiere' },
    { rank: 'genus', name: 'Panthera', preferred_common_name: 'Eigentliche Großkatzen' },
  ],
  taxon_photos: Array.from({ length: 8 }, (_, i) => ({
    photo: {
      id: i, license_code: i === 0 ? null : 'cc-by', attribution: `(c) Person ${i}, some rights reserved (CC BY)`,
      attribution_name: `Person ${i}`,
      url: `https://inaturalist-open-data.s3.amazonaws.com/photos/${i}/square.jpg`,
      medium_url: `https://inaturalist-open-data.s3.amazonaws.com/photos/${i}/medium.jpg`,
      large_url: `https://inaturalist-open-data.s3.amazonaws.com/photos/${i}/large.jpg`,
    },
  })),
};

const STORM = {
  id: 'EONET_26968', title: 'Tropical Cyclone Kaani',
  categories: [{ id: 'severeStorms', title: 'Severe Storms' }],
  sources: [{ id: 'JTWC', url: 'https://www.metoc.navy.mil/jtwc/products/io0626.tcw' }],
  geometry: [
    { magnitudeValue: 35, magnitudeUnit: 'kts', date: '2026-12-08T06:00:00Z', type: 'Point', coordinates: [80.8, 3.6] },
    { magnitudeValue: 40, magnitudeUnit: 'kts', date: '2026-12-09T12:00:00Z', type: 'Point', coordinates: [80.1, 3.4] },
  ],
};

const FLOOD = {
  id: 'EONET_26834', title: 'Flood in Indonesia 1104310',
  categories: [{ id: 'floods', title: 'Floods' }],
  sources: [{ id: 'GDACS', url: 'https://www.gdacs.org/report.aspx?eventtype=FL&eventid=1104310' }],
  geometry: [{
    magnitudeValue: null, magnitudeUnit: null, date: '2026-12-06T20:00:00Z', type: 'Polygon',
    coordinates: [[[104, -5], [106, -5], [106, -3], [104, -3], [104, -5]]],
  }],
};

const QUAKE = {
  type: 'Feature', id: 'us7000u5wj',
  properties: {
    mag: 4.9, place: '41 km WSW of Panguna, Papua New Guinea', time: 1797107874448, felt: null, alert: null,
    tsunami: 0, url: 'https://earthquake.usgs.gov/earthquakes/eventpage/us7000u5wj',
  },
  geometry: { type: 'Point', coordinates: [155.1248, -6.4178, 124.717] },
};

const VOLCANO_RSS = `<?xml version="1.0" encoding="ISO-8859-1"?>
<rss version="2.0" xmlns:georss="http://www.georss.org/georss"><channel>
<title>Smithsonian / USGS Weekly Volcanic Activity Report</title>
<item>
<title>Pelorus Reef (Tonga) - Report for 26 November-2 December 2026 - New Eruptive Activity</title>
<description>
&lt;p&gt;The Tonga Geological Services (TGS) reported that submarine eruptive activity at Pelorus Reef was identified in satellite data.&lt;/p&gt;
&lt;p&gt;Source: Tonga Geological Services &lt;/p&gt;
</description>
<link>https://volcano.si.edu/reports_weekly.cfm</link>
<guid isPermaLink="true">https://volcano.si.edu/reports_weekly.cfm#vn_243018</guid>
<pubDate>Wed, 02 Dec 2026 04:08:07 -0400</pubDate>
<georss:point>-22.8460 -176.4300</georss:point>
</item>
<item>
<title>Aira (Japan) - Report for 26 November-2 December 2026 - Continuing Eruptive Activity</title>
<description>&lt;p&gt;Activity at Aira Caldera?s Sakurajima volcano continued.&lt;/p&gt;</description>
<guid isPermaLink="true">https://volcano.si.edu/reports_weekly.cfm#vn_282080</guid>
<pubDate>Wed, 02 Dec 2026 04:08:07 -0400</pubDate>
</item>
</channel></rss>`;

const APOD_RSS = `<rss><channel><title>APOD Basic</title>
<item>
<title>Phaethon&#039;s Brood</title>
<link>https://science.nasa.gov/image-article/apod-2026-december-12-phaethons-brood/</link>
<pubDate>Sat, 12 Dec 2026 05:05:00 +0000</pubDate>
<apod:hdurl>https://assets.science.nasa.gov/apod/2026/december/MSato.jpg</apod:hdurl>
<apod:copyright><![CDATA[<a href="mailto:x">Mikiya Sato</a> ( <a href="http://www.nms.gr.jp/en/">Nippon Meteor Society</a> )]]></apod:copyright>
<apod:explanation><![CDATA[<strong>Explanation:</strong> Based on its orbit, <a href="x">3200 Phaethon</a> is the source of the <a href="y">Geminid Meteor Shower</a>.<br><br><strong>Tomorrow's picture: </strong>meteor MAGIC]]></apod:explanation>
</item></channel></rss>`;

// ── Validation ──────────────────────────────────────────────────────────────

test('species query is validated strictly', () => {
  assert.deepEqual(validateSpeciesQuery(params('')), { q: '', lat: null, lon: null, radius: 50, page: 1 });
  assert.deepEqual(validateSpeciesQuery(params('q=Amsel&lat=52.5&lon=13.4&radius=200&page=3')),
    { q: 'Amsel', lat: 52.5, lon: 13.4, radius: 200, page: 3 });
  assert.ok(validateSpeciesQuery(params(`q=${'a'.repeat(81)}`)).error);
  assert.ok(validateSpeciesQuery(params('q=<b>')).error);
  assert.ok(validateSpeciesQuery(params('lat=91&lon=0')).error);
  assert.ok(validateSpeciesQuery(params('lat=0&lon=-181')).error);
  assert.ok(validateSpeciesQuery(params('lat=10')).error, 'lat without lon');
  assert.ok(validateSpeciesQuery(params('lat=1e2&lon=0')).error);
  assert.ok(validateSpeciesQuery(params('lat=0&lon=0&radius=201')).error);
  assert.ok(validateSpeciesQuery(params('lat=0&lon=0&radius=0')).error);
  assert.ok(validateSpeciesQuery(params('page=0')).error);
  assert.ok(validateSpeciesQuery(params('page=abc')).error);
});

test('coordinates, ids, glottocodes and wiki titles', () => {
  assert.deepEqual(parseCoord('', -90, 90), { value: null });
  assert.deepEqual(parseCoord('-12.5', -90, 90), { value: -12.5 });
  assert.equal(parseCoord('90.1', -90, 90).error, true);
  assert.equal(parseCoord('NaN', -90, 90).error, true);
  assert.equal(validateId('41967'), '41967');
  assert.equal(validateId('12a'), null);
  assert.equal(validateId('0'), null);
  assert.equal(validateId('-5'), null);
  assert.equal(validateGlottocode('stan1293'), 'stan1293');
  assert.equal(validateGlottocode('STAN1293'), null);
  assert.equal(validateGlottocode('stan129'), null);
  assert.equal(validateGlottocode('../x1234'), null);
  assert.equal(validateWikiTitle(''), '');
  assert.equal(validateWikiTitle('Navajo (Volk)'), 'Navajo (Volk)');
  assert.equal(validateWikiTitle('Diné'), 'Diné');
  assert.equal(validateWikiTitle('a/../b'), null);
  assert.equal(validateWikiTitle('x'.repeat(121)), null);
  assert.deepEqual(validateQuakeQuery(params('')), { min: '2.5', period: 'day' });
  assert.deepEqual(validateQuakeQuery(params('min=4.5&period=week')), { min: '4.5', period: 'week' });
  assert.ok(validateQuakeQuery(params('min=3')).error);
  assert.ok(validateQuakeQuery(params('period=month')).error);
});

// ── iNaturalist ─────────────────────────────────────────────────────────────

test('observation maps to the contract item', () => {
  assert.deepEqual(mapObservation(OBSERVATION), {
    id: 419903443, taxonId: 12716, name: 'Amsel', sciName: 'Turdus merula', group: 'Vögel',
    photo: 'https://inaturalist-open-data.s3.amazonaws.com/photos/773933594/medium.jpg',
    photoBig: 'https://inaturalist-open-data.s3.amazonaws.com/photos/773933594/large.jpg',
    photoCredit: '© Jono R, CC BY-NC', place: 'Parrs Cross Rd, Auckland, NZ', date: '2026-12-13',
    lat: -36.90599, lon: 174.62262, url: 'https://www.inaturalist.org/observations/419903443',
  });
  assert.equal(mapObservation({ ...OBSERVATION, photos: [{ ...OBSERVATION.photos[0], license_code: null }] }), null);
  assert.equal(mapObservation({ ...OBSERVATION, taxon: null }), null);
});

test('photo helpers', () => {
  assert.equal(photoSize('https://x/photos/1/square.jpeg', 'large'), 'https://x/photos/1/large.jpeg');
  assert.equal(photoSize(null, 'medium'), '');
  assert.equal(photoCredit({ license_code: 'cc0', attribution: '(c) Ann, no rights reserved' }), 'Ann, CC0');
  assert.equal(photoCredit({ license_code: 'cc-by-nc-sa', attribution_name: 'Kevin' }), '© Kevin, CC BY-NC-SA');
  assert.equal(speciesGroup('Actinopterygii'), 'Fische');
  assert.equal(speciesGroup('Protozoa'), 'Andere');
  assert.equal(speciesGroup(undefined), 'Andere');
});

test('species URL: worldwide research grade, nearby with radius', () => {
  const world = new URL(speciesUrl({ q: '', lat: null, lon: null, radius: 50, page: 1 }));
  assert.equal(world.searchParams.get('quality_grade'), 'research');
  assert.equal(world.searchParams.get('locale'), 'de');
  assert.equal(world.searchParams.get('order_by'), 'observed_on');
  assert.equal(world.searchParams.get('lat'), null);
  const near = new URL(speciesUrl({ q: 'Amsel', lat: 52.5, lon: 13.4, radius: 30, page: 2 }));
  assert.equal(near.searchParams.get('taxon_name'), 'Amsel');
  assert.equal(near.searchParams.get('lng'), '13.4');
  assert.equal(near.searchParams.get('radius'), '30');
  assert.equal(near.searchParams.get('page'), '2');
});

test('taxon maps photos, ancestors and global IUCN status', () => {
  const t = mapTaxon(TAXON);
  assert.equal(t.photos.length, 6, 'max six licensed photos');
  assert.equal(t.photos[0].credit, '© Person 1, CC BY');
  assert.deepEqual(t.ancestors.map((a) => a.rank), ['Reich', 'Stamm', 'Klasse', 'Gattung', 'Art']);
  assert.deepEqual(t.ancestors.at(-1), { rank: 'Art', name: 'Tiger', sciName: 'Panthera tigris' });
  assert.deepEqual(t.conservation, { status: 'EN', label: 'stark gefährdet', authority: 'IUCN Red List' });
  assert.equal(t.group, 'Säugetiere');
  assert.equal(t.rank, 'Art');
  assert.equal(t.observations, 9574);
  // Only regional statuses -> null.
  assert.equal(mapConservation({ conservation_statuses: [{ status: 'S2', iucn: 40, place: { id: 1 } }] }), null);
  assert.equal(mapConservation({ conservation_status: { status: 'lc', place: null } }).label, 'nicht gefährdet');
});

test('wikipedia helpers', () => {
  assert.equal(deWikiTitle('https://de.wikipedia.org/wiki/Navajo_(Volk)'), 'Navajo (Volk)');
  assert.equal(deWikiTitle('http://en.wikipedia.org/wiki/Tiger'), '');
  assert.deepEqual(mapWikiSummary({ type: 'disambiguation', extract: 'Navajo steht für' }), { summary: '', wikiUrl: '' });
  const w = mapWikiSummary({
    type: 'standard', title: 'Tiger', extract: `Der Tiger ist eine Großkatze. ${'Satz. '.repeat(300)}`,
    content_urls: { desktop: { page: 'https://de.wikipedia.org/wiki/Tiger' } },
  });
  assert.ok(w.summary.length <= 900);
  assert.ok(w.summary.endsWith('.'));
  assert.equal(w.wikiUrl, 'https://de.wikipedia.org/wiki/Tiger');
});

// ── Sky ─────────────────────────────────────────────────────────────────────

test('planets and ISS', () => {
  const planets = mapPlanets({
    data: [
      { name: 'Neptune', constellation: 'Pisces', altitude: 21.9286, azimuth: 238.81, magnitude: 7.8688, nakedEyeObject: false },
      { name: 'Sun', constellation: 'Sagittarius', altitude: -40, azimuth: 0, magnitude: -26 },
      { name: 'Moon', constellation: 'Unknownia', altitude: 10, azimuth: 90, magnitude: -10, nakedEyeObject: true },
    ],
  });
  assert.deepEqual(planets, [
    { name: 'Neptun', constellation: 'Fische', altitude: 21.9, azimuth: 238.8, magnitude: 7.87, nakedEye: false },
    { name: 'Mond', constellation: 'Unknownia', altitude: 10, azimuth: 90, magnitude: -10, nakedEye: true },
  ]);
  assert.deepEqual(mapIss({
    latitude: 33.587133649295, longitude: -120.01931039041, altitude: 414.52958612694, velocity: 27610.20030087,
    visibility: 'eclipsed', timestamp: 1797111008,
  }), { lat: 33.5871, lon: -120.0193, altitudeKm: 414.5, velocityKmh: 27610, visibility: 'eclipsed', timestamp: 1797111008 });
  assert.equal(mapIss({}), null);
});

// ── APOD ────────────────────────────────────────────────────────────────────

test('APOD API answer and RSS fallback', () => {
  const a = mapApod({
    date: '2026-12-12', title: 'Phaethon', explanation: 'Text.', media_type: 'video',
    url: 'https://www.youtube.com/embed/x', thumbnail_url: 'https://img.youtube.com/x.jpg', copyright: '\nAnn\n',
  });
  assert.deepEqual(a, {
    date: '2026-12-12', title: 'Phaethon', explanation: 'Text.', mediaType: 'video',
    url: 'https://www.youtube.com/embed/x', hdUrl: '', thumbnailUrl: 'https://img.youtube.com/x.jpg', copyright: 'Ann',
  });
  const r = parseApodRss(APOD_RSS);
  assert.equal(r.date, '2026-12-12');
  assert.equal(r.title, "Phaethon's Brood");
  assert.equal(r.explanation, 'Based on its orbit, 3200 Phaethon is the source of the Geminid Meteor Shower.');
  assert.equal(r.mediaType, 'image');
  assert.equal(r.hdUrl, 'https://assets.science.nasa.gov/apod/2026/december/MSato.jpg');
  assert.equal(r.copyright, 'Mikiya Sato (Nippon Meteor Society)');
  assert.equal(parseApodRss('<rss></rss>'), null);
});

test('APOD text loses pronunciation hints and keeps names', async () => {
  assert.equal(cleanApod('Near Rho Ophiuchi (oh-fee-yu-kee) stars form (in the dark). Jigsaw Challenge: Puzzle'),
    'Near Rho Ophiuchi stars form (in the dark).');
  assert.equal(cleanApod('Sadr [pronounced "SAH-der"] shines.'), 'Sadr shines.');
  const llm = { AI: { run: async () => ({ response: 'Der Horsehead Nebula' }) } };
  assert.deepEqual(await apodDeutsch('The Horsehead Nebula', llm), { text: 'Der Horsehead Nebula', translated: true });
  const english = { AI: { run: async (m) => (m.includes('llama') ? { response: 'x'.repeat(200) } : { translated_text: 'Hallo' }) } };
  assert.deepEqual(await apodDeutsch('Long English text. '.repeat(10), english), { text: 'Hallo', translated: true });
});

test('translation splits long text and reports failures', async () => {
  const long = 'First sentence here. '.repeat(100);
  const parts = splitForTranslation(long, 900);
  assert.ok(parts.length >= 3);
  assert.ok(parts.every((p) => p.length <= 900));
  const calls = [];
  const env = { AI: { run: async (model, input) => { calls.push(model); return { translated_text: `DE(${input.text.length})` }; } } };
  const ok = await translateEnDe(long, env);
  assert.equal(ok.translated, true);
  assert.equal(calls.length, parts.length);
  assert.ok(calls.every((m) => m === '@cf/meta/m2m100-1.2b'));
  assert.deepEqual(await translateEnDe('Hello world.', {}), { text: 'Hello world.', translated: false });
  const broken = { AI: { run: async () => { throw new Error('quota'); } } };
  assert.deepEqual(await translateEnDe('Hello world.', broken), { text: 'Hello world.', translated: false });
});

// ── EONET ───────────────────────────────────────────────────────────────────

test('EONET point and polygon events', () => {
  const s = mapEonetEvent(STORM);
  assert.equal(s.titleDe, 'Tropischer Wirbelsturm Kaani');
  assert.equal(s.categoryDe, 'Schwere Stürme');
  assert.equal(s.start, '2026-12-08');
  assert.equal(s.last, '2026-12-09');
  assert.deepEqual([s.lat, s.lon, s.magnitude, s.unit], [3.4, 80.1, 40, 'kts']);
  assert.deepEqual(s.links, [{ name: 'Joint Typhoon Warning Center', url: 'https://www.metoc.navy.mil/jtwc/products/io0626.tcw' }]);
  const f = mapEonetEvent(FLOOD);
  assert.deepEqual([f.lat, f.lon], [-4, 105]);
  assert.equal(f.titleDe, 'Überschwemmung in Indonesien 1104310');
  assert.equal(f.magnitude, null);
  assert.equal(mapEonetEvent({ ...STORM, categories: [{ id: 'wildfires' }] }), null);
  assert.equal(mapEonetEvent({ ...STORM, geometry: [] }), null);
});

test('track thinning keeps first and last point', () => {
  const pts = Array.from({ length: 200 }, (_, i) => i);
  const t = thinTrack(pts, 60);
  assert.equal(t.length, 60);
  assert.equal(t[0], 0);
  assert.equal(t.at(-1), 199);
  assert.deepEqual(thinTrack([1, 2, 3], 60), [1, 2, 3]);
  assert.deepEqual(polygonCenter([[[0, 0], [2, 0], [2, 2], [0, 2], [0, 0]]]), [1, 1]);
  assert.equal(polygonCenter([]), null);
});

test('event titles in German', () => {
  assert.equal(eventTitleDe('Karangtang Volcano, Indonesia'), 'Vulkan Karangtang, Indonesien');
  assert.equal(eventTitleDe('Iceberg B22K'), 'Eisberg B22K');
  assert.equal(eventTitleDe('Hurricane Erin'), 'Hurrikan Erin');
  assert.equal(eventTitleDe('Something else'), 'Something else');
});

// ── USGS ────────────────────────────────────────────────────────────────────

test('USGS quake maps to the contract item', () => {
  assert.deepEqual(mapQuake(QUAKE), {
    id: 'us7000u5wj', mag: 4.9, place: '41 km WSW of Panguna, Papua New Guinea',
    placeDe: '41 km WSW von Panguna, Papua-Neuguinea', time: new Date(1797107874448).toISOString(),
    depthKm: 124.7, lat: -6.4178, lon: 155.1248, tsunami: false, felt: null, alert: null,
    url: 'https://earthquake.usgs.gov/earthquakes/eventpage/us7000u5wj',
  });
  assert.equal(placeDe('5 km ENE of Ridgecrest, CA'), '5 km ONO von Ridgecrest, CA');
  assert.equal(placeDe('South Sandwich Islands region'), 'South Sandwich Islands region');
  assert.equal(mapQuake({ ...QUAKE, properties: { ...QUAKE.properties, tsunami: 1, felt: 12, alert: 'orange' } }).alert, 'orange');
  assert.equal(mapQuake({ id: 'x', properties: {}, geometry: null }), null);
});

// ── Volcanoes ───────────────────────────────────────────────────────────────

test('volcano RSS is parsed with regex', () => {
  const v = parseVolcanoRss(VOLCANO_RSS);
  assert.equal(v.length, 2);
  assert.deepEqual(v[0], {
    name: 'Pelorus Reef', country: 'Tonga', lat: -22.846, lon: -176.43,
    summary: 'The Tonga Geological Services (TGS) reported that submarine eruptive activity at Pelorus Reef was identified in satellite data.',
    date: '2026-12-02', period: '26 November-2 December 2026', activity: 'Neue Ausbruchsaktivität',
    url: 'https://volcano.si.edu/volcano.cfm?vn=243018',
  });
  assert.equal(v[1].lat, null, 'no georss point');
  assert.equal(v[1].country, 'Japan');
  assert.equal(v[1].summary, "Activity at Aira Caldera's Sakurajima volcano continued.");
  assert.deepEqual(parseVolcanoRss('garbage'), []);
});

// ── Glottolog ───────────────────────────────────────────────────────────────

test('Glottolog languoid, AES status and macroarea', () => {
  const html = '<ul></ul>\n<h4>\n  <img height="20" src="data:image/svg+xml;base64,AA" width="20" />\n  nearly extinct\n\n</h4>';
  assert.equal(parseValuesetValue(html), 'nearly extinct');
  assert.equal(parseValuesetValue('<p>nothing</p>'), '');
  assert.equal(endangermentDe('not endangered'), 'nicht bedroht');
  assert.equal(endangermentDe('Shifting'), 'stark bedroht');
  assert.equal(endangermentDe('unknown'), '');
  const lang = mapLanguoid({
    id: 'nava1243', name: 'Navajo', latitude: 36.33, longitude: -109.38,
    classification: [{ name: 'Athabaskan-Eyak-Tlingit' }, { name: 'Athabaskan-Eyak' }, { name: 'Apachean' }],
  }, { aes: 'not endangered', macroarea: 'North America' });
  assert.deepEqual(lang, {
    glottocode: 'nava1243', name: 'Navajo', family: 'Athabaskan-Eyak-Tlingit',
    classification: ['Athabaskan-Eyak-Tlingit', 'Athabaskan-Eyak', 'Apachean'], lat: 36.33, lon: -109.38,
    endangerment: 'nicht bedroht', macroarea: 'Nordamerika',
    glottologUrl: 'https://glottolog.org/resource/languoid/id/nava1243', summary: '', wikiUrl: '',
  });
  // Isolates have no classification; the language is its own family.
  assert.equal(mapLanguoid({ id: 'yuch1247', name: 'Yuchi', classification: [] }).family, 'Yuchi');
});

test('text helpers', () => {
  assert.equal(decodeEntities('A &amp; B &#039;x&#039; &#x41;'), "A & B 'x' A");
  assert.equal(htmlToText('the <a href="x">Shower</a>.<br>Next'), 'the Shower. Next');
  assert.equal(shorten('One. Two. Three.', 100), 'One. Two. Three.');
  assert.equal(shorten('One sentence here. Two sentence here.', 25), 'One sentence here.');
});

// ── Routes (network stubbed) ────────────────────────────────────────────────

test('species route answers items with source and never throws', async () => {
  const seen = [];
  globalThis.fetch = async (target) => {
    seen.push(String(target));
    return new Response(JSON.stringify({ total_results: 1, results: [OBSERVATION] }), { status: 200 });
  };
  const { status, body } = await call('/api/planet/species?lat=52.5&lon=13.4');
  assert.equal(status, 200);
  assert.equal(body.count, 1);
  assert.equal(body.source, 'iNaturalist');
  assert.equal(body.sourceUrl, 'https://www.inaturalist.org');
  assert.ok(seen[0].startsWith('https://api.inaturalist.org/v1/observations?'));

  globalThis.fetch = async () => new Response('down', { status: 503 });
  const down = await call('/api/planet/species');
  assert.equal(down.status, 200);
  assert.deepEqual(down.body.items, []);
  assert.match(down.body.error, /nicht erreichbar/);
  assert.doesNotMatch(JSON.stringify(down.body), /at .*\.js/);

  const bad = await call('/api/planet/species?radius=500&lat=1&lon=1');
  assert.equal(bad.status, 200);
  assert.match(bad.body.error, /Umkreis/);
});

test('APOD route falls back to RSS and keeps English when translation fails', async () => {
  globalThis.fetch = async (target) => (String(target).startsWith('https://api.nasa.gov')
    ? new Response('upstream', { status: 503 })
    : new Response(APOD_RSS, { status: 200 }));
  const { body } = await call('/api/planet/apod');
  assert.equal(body.translated, false);
  assert.equal(body.title, "Phaethon's Brood");
  assert.equal(body.explanationDe, 'Based on its orbit, 3200 Phaethon is the source of the Geminid Meteor Shower.');
  assert.equal(body.source, 'NASA APOD');
  assert.equal(body.sourceUrl, 'https://apod.nasa.gov');

  const env = { AI: { run: async (_m, input) => ({ translated_text: `[de] ${input.text}` }) } };
  const translated = await call('/api/planet/apod', env);
  assert.equal(translated.body.translated, true);
  assert.match(translated.body.explanationDe, /^\[de\]/);
  assert.match(translated.body.titleDe, /^\[de\]/);
});

test('unknown planet paths fall through to the 404 of the worker', async () => {
  const { status } = await call('/api/planet/nope');
  assert.equal(status, 404);
});
