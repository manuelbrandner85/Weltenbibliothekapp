// Run: node --test workers/welten-wissen.test.mjs
import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import worker from './api-worker.js';
import {
  buildContext, buildSymbolLine, cleanSourceName, cleanTechniques, contributionHash, feste, cleanWikitext, datedSentences, deHerkunft, enEtymologyStep,
  enSection, findYear, HILFE_TEXT, mergeTitleYears, missingData, MIN_TEXTE, pageTerm, parseCommonsFiles,
  parseGeoSearch, parseInat, parseNearEvents, parseSefaria, parseSefariaWords, parseWeather, parseWiktDefinitions,
  questionType, scaifeLines, settleExample, sourceKey, summarizeSource, TEXTE, wdYear, wikisourcePoem,
  wikisourceVerses, yearLabel,
} from './src/routes/welten_wissen.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

const call = async (path, env = {}, init = {}) => {
  const r = await worker.fetch(new Request(`https://api.example${path}`, {
    headers: { 'CF-Connecting-IP': '203.0.113.9', 'Content-Type': 'application/json' }, ...init,
  }), env, { waitUntil() {} });
  return { status: r.status, body: await r.json() };
};

// ── years ──
test('years in German text', () => {
  assert.equal(findYear('das älteste von etwa 10.000 v. Chr. gefunden').year, -10000);
  assert.equal(findYear('im 3. Jahrtausend v. Chr. in Mesopotamien').year, -2500);
  assert.equal(findYear('seit dem 5. Jahrhundert v. Chr.').year, -450);
  assert.equal(findYear('seit dem 18. Jahrhundert belegt').year, 1750);
  assert.equal(findYear('im Jahr 1284 zogen').year, 1284);
  assert.equal(findYear('Die Winkel betragen um 108 Grad'), null);
  assert.equal(findYear('Das ist ein Text ohne Zahl'), null);
  assert.equal(yearLabel(-450), '450 v. Chr.');
  assert.equal(yearLabel(1750), '1750');
});

test('dated sentences keep "v. Chr." together and sort oldest first', () => {
  const s = datedSentences('Im Mittelalter war es 1250 bekannt. In der Mongolei erscheint die Form seit 200 v. Chr. auf Felsen. Ohne Jahr hier ist es egal.');
  assert.deepEqual(s.map((x) => x.year), [-200, 1250]);
  assert.match(s[0].text, /200 v\. Chr\./);
});

test('Wikidata times', () => {
  assert.equal(wdYear('+1871-01-01T00:00:00Z'), 1871);
  assert.equal(wdYear('-0500-00-00T00:00:00Z'), -500);
  assert.equal(wdYear('x'), null);
});

test('symbol line mixes Wikidata and Wikipedia, proof by reference', () => {
  const entity = { id: 'Q1', claims: { P571: [{ mainsnak: { datavalue: { value: { time: '-3000-00-00T00:00:00Z' } } }, references: [{}] }] } };
  const line = buildSymbolLine({ entity, extract: 'Im Jahr 1920 übernahm eine Partei das Zeichen als Abzeichen.', wikiTitle: 'Zeichen' });
  assert.deepEqual(line.map((l) => [l.jahr, l.quelle, l.beleg]), [[-3000, 'Wikidata', 'belegt'], [1920, 'Wikipedia', 'berichtet']]);
});

test('Commons files need a license and are sorted by year', () => {
  const page = (title, date, lic = 'Public domain') => ({
    title, imageinfo: [{ thumburl: 'https://t/x.jpg', descriptionurl: 'https://c/x', extmetadata: {
      LicenseShortName: { value: lic }, DateTimeOriginal: { value: date }, Artist: { value: '<a>Ich</a>' } } }],
  });
  const out = parseCommonsFiles({ query: { pages: [page('File:B.jpg', '1850'), page('File:A.png', 'um 1700'), page('File:C.jpg', '', '')] } });
  assert.deepEqual(out.map((f) => [f.titel, f.jahr]), [['A', 1700], ['B', 1850]]);
  assert.equal(out[0].urheber, 'Ich');
});

// ── word lines ──
test('de.wiktionary origin block', () => {
  const wt = "{{Bedeutungen}}\n:[1] x\n\n{{Herkunft}}\n:von lateinisch ''{{Ü|la|ritualis}}'' „den Brauch betreffend“<ref>Pfeifer</ref>\n\n{{Synonyme}}\n:[1] y";
  const h = deHerkunft(wt);
  assert.equal(h.text, 'von lateinisch ritualis „den Brauch betreffend“');
  assert.deepEqual(h.next, { lang: 'la', term: 'ritualis' });
  assert.equal(cleanWikitext("[[Ritus|Riten]] und ''kursiv''"), 'Riten und kursiv');
});

test('en.wiktionary steps: old and new template styles', () => {
  const page = '==Latin==\n\n===Etymology===\nFrom {{inh|la|itc-pro|*reitus}}, from {{inh|la|ine-pro||*h₂réy-tu-s ~ *x}}.\n\n===Noun===\n# [[rite]], [[ceremony]]\n\n==Latvian==\n';
  const sec = enSection(page, 'Latin');
  const step = enEtymologyStep(sec, 'la');
  assert.deepEqual(step.next, { lang: 'itc-pro', term: '*reitus' });
  assert.match(step.text, /Proto-Italic \*reitus/);
  assert.equal(step.gloss, 'rite, ceremony');
  const ety = enEtymologyStep('===Etymology===\n{{ety|la|title=rītuālis|:af|rītus|-ālis|text=+}}\n\n===Adjective===\n# [[ritual]]', 'la');
  assert.deepEqual(ety.next, { lang: 'la', term: 'rītus' });
  assert.equal(pageTerm('rītus'), 'ritus');
  assert.equal(enSection('==Latvian==\nx', 'Latin'), null);
});

// ── old texts ──
test('Sefaria: only free licenses, Hebrew cleaned', () => {
  const out = parseSefaria({ versions: [
    { language: 'he', license: 'CC-BY-SA', versionTitle: 'MAM', text: ['<big>בְּ</big>רֵאשִׁית&thinsp;׀&thinsp;x {פ}'] },
    { language: 'en', license: 'CC-BY-NC', versionTitle: 'JPS', text: ['nope'] },
    { language: 'en', license: 'Public Domain', versionTitle: 'Bernfeld [de]', text: ['Im Anfang'] },
  ] });
  assert.deepEqual(out.original, ['בְּרֵאשִׁית ׀ x']);
  assert.deepEqual(out.uebersetzung, ['Im Anfang']);
  assert.equal(out.uebersetzungSprache, 'de');
});

test('Scaife lines, Wikisource poem and verses', () => {
  const html = '<text-part class="book" reference="1"><text-part class=" leaf o" reference="1.1"><t>In</t> <t>nova</t><t>,</t></text-part><text-part class=" leaf o" reference="1.2"><t>corpora</t><t>;</t></text-part></text-part>';
  assert.deepEqual(scaifeLines(html), ['In nova,', 'corpora;']);
  assert.deepEqual(wikisourcePoem('x<poem><span>अग्निमीळे ।\nहोतारं ॥१॥\n</span></poem>'), ['अग्निमीळे ।', 'होतारं ॥१॥']);
  assert.deepEqual(wikisourceVerses('<div>Header</div><p>1. THEN was not<br>     What covered in?</p><p>2. Death was not</p>'),
    ['1. THEN was not', 'What covered in?', '2. Death was not']);
  assert.ok(TEXTE.every((t) => ['he', 'grc', 'la', 'sa'].includes(t.sprache)));
  assert.equal(new Set(TEXTE.map((t) => t.id)).size, TEXTE.length);
});

test('word lookups', () => {
  const d = { other: [{ language: 'Ancient Greek', partOfSpeech: 'Noun', definitions: [{ definition: '<a>wrath</a>, anger' }] }, { language: 'Greek', definitions: [{ definition: 'x' }] }] };
  assert.deepEqual(parseWiktDefinitions(d, 'grc'), [{ art: 'Noun', bedeutung: 'wrath , anger' }]);
  assert.equal(parseSefariaWords([{ headword: 'רֵאשִׁית', parent_lexicon: 'BDB', content: { senses: [{ definition: 'beginning' }] } }])[0].bedeutung, 'רֵאשִׁית: beginning');
});

// ── nature, places ──
test('weather, species, events, articles', () => {
  const w = parseWeather({ current: { temperature_2m: 3, weather_code: 61, cloud_cover: 80, is_day: 1 }, daily: { sunrise: ['07:50'], sunset: ['16:09'] } });
  assert.equal(w.wetter, 'leichter Regen');
  assert.equal(w.tag, true);
  assert.equal(parseWeather({}), null);
  const sp = parseInat({ results: [
    { id: 1, quality_grade: 'research', observed_on: '2026-12-01', taxon: { name: 'Picea abies', preferred_common_name: 'Fichte' }, photos: [{ url: 'https://p/square.jpg', license_code: 'cc-by' }] },
    { id: 2, quality_grade: 'needs_id', taxon: { name: 'Picea abies' } },
  ] });
  assert.equal(sp.length, 1);
  assert.equal(sp[0].bild, 'https://p/small.jpg');
  const v = (x) => ({ value: x });
  const ev = parseNearEvents({ results: { bindings: [
    { item: v('http://www.wikidata.org/entity/Q1'), itemLabel: v('Tor'), inception: v('1788-01-01T00:00:00Z') },
    { item: v('http://www.wikidata.org/entity/Q2'), itemLabel: v('Parade'), point: v('1871-06-16T00:00:00Z'), article: v('https://de.wikipedia.org/wiki/Parade') },
    { item: v('http://www.wikidata.org/entity/Q3'), itemLabel: v('Q3'), point: v('1900-01-01T00:00:00Z') },
  ] } });
  assert.deepEqual(ev.map((e) => [e.jahr, e.art, e.quelle]), [[1788, 'entstanden', 'Wikidata'], [1871, 'ereignis', 'Wikipedia/Wikidata']]);
  const art = parseGeoSearch({ query: { geosearch: [{ title: 'Siegesparade 1871', dist: 11.4 }, { title: 'Tor', dist: 3 }] } });
  assert.equal(art[0].entfernung, 11);
  assert.deepEqual(mergeTitleYears([], art).map((e) => e.jahr), [1871]);
});

// ── lessons ──
test('lesson examples need an article; proof is capped', () => {
  const sum = { title: 'Reichstagsbrand', extract: 'Der Brand am 27. Februar 1933 ...', url: 'https://de.wikipedia.org/wiki/Reichstagsbrand' };
  assert.equal(settleExample({ titel: 'x', jahr: 1933, beleg: 'belegt' }, sum).beleg, 'belegt');
  assert.equal(settleExample({ titel: 'x', jahr: 1934, beleg: 'belegt' }, sum).beleg, 'berichtet');
  assert.equal(settleExample({ titel: 'x', beleg: 'umstritten' }, sum).beleg, 'umstritten');
  assert.equal(settleExample({ titel: 'x' }, null), null);
});

// ── sources ──
test('source keys and techniques', () => {
  assert.equal(sourceKey('  Die   ZEIT! '), 'die zeit');
  assert.equal(sourceKey('x'), null);
  assert.deepEqual(cleanTechniques(['angst', 'angst', 'erfunden', 'zeitdruck']), ['angst', 'zeitdruck']);
  const s = summarizeSource(4, [{ technik: 'angst', anzahl: 3 }, { technik: 'zeitdruck', anzahl: '1' }, { technik: 'boese', anzahl: 2 }]);
  assert.equal(s.texte, 4);
  assert.deepEqual(s.techniken.map((t) => [t.id, t.anteil]), [['angst', 75], ['zeitdruck', 25]]);
  assert.equal(MIN_TEXTE, 3);
});

test('shown names keep the same characters as the key', () => {
  assert.equal(cleanSourceName('  <b>Marke</b>™  A!  '), 'bMarkebTM A');
  assert.equal(sourceKey('  <b>Marke</b>™  A!  '), 'bmarkebtm a');
  assert.deepEqual(feste('die ZEIT'), { key: 'die zeit', name: 'Die Zeit', art: 'zeitung' });
  assert.equal(feste('Max Mustermann'), null);
});

const b64u = (v) => Buffer.from(typeof v === 'string' ? v : JSON.stringify(v)).toString('base64url');
async function jwt(payload, secret = 'jwt-test') {
  const head = b64u({ alg: 'HS256', typ: 'JWT' });
  const body = b64u({ exp: Math.floor(Date.now() / 1000) + 600, ...payload });
  const k = await crypto.subtle.importKey('raw', new TextEncoder().encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const sig = Buffer.from(await crypto.subtle.sign('HMAC', k, new TextEncoder().encode(`${head}.${body}`))).toString('base64url');
  return `${head}.${body}.${sig}`;
}
const qmEnv = { SUPABASE_SERVICE_ROLE_KEY: 'k', SUPABASE_JWT_SECRET: 'jwt-test', QUELLE_MUSTER_SECRET: 'pepper' };
const post = async (token, body) => call('/api/welten/quelle-muster', qmEnv, {
  method: 'POST',
  headers: { 'CF-Connecting-IP': '203.0.113.9', 'Content-Type': 'application/json', ...(token ? { 'X-Supabase-Token': token } : {}) },
  body: JSON.stringify(body),
});

test('only signed-in readers may count', async () => {
  globalThis.fetch = async () => { throw new Error('no call expected'); };
  assert.equal((await post(null, { quelle: 'ZDF', techniken: ['angst'] })).status, 401);
  assert.equal((await post(await jwt({ sub: 'u1', is_anonymous: true }), { quelle: 'ZDF' })).status, 401);
  assert.equal((await post(await jwt({ sub: 'u1' }, 'falsch'), { quelle: 'ZDF' })).status, 401);
});

test('a count sends a keyed hash, never the user id or the text', async () => {
  const sent = [];
  globalThis.fetch = async (u, init) => { sent.push({ u: String(u), body: init?.body ? JSON.parse(init.body) : null }); return new Response('2'); };
  const r = await post(await jwt({ sub: 'user-123' }), { quelle: 'die zeit', art: 'person', techniken: ['angst', 'boese'], text: 'geheim' });
  assert.equal(r.status, 200);
  assert.equal(r.body.frei, true);
  const rpc = sent.find((x) => /rpc\/vorhang_quelle_beitragen$/.test(x.u));
  assert.equal(rpc.body.p_quelle, 'die zeit');
  assert.equal(rpc.body.p_name, 'Die Zeit');
  assert.equal(rpc.body.p_art, 'zeitung', 'kind comes from the fixed list');
  assert.equal(rpc.body.p_frei, true);
  assert.deepEqual(rpc.body.p_techniken, ['angst']);
  assert.equal(rpc.body.p_beitrag, await contributionHash('pepper', 'user-123', 'die zeit'));
  assert.ok(!JSON.stringify(sent).includes('user-123'));
  assert.ok(!JSON.stringify(sent).includes('geheim'));
  assert.notEqual(await contributionHash('pepper', 'user-123', 'zdf'), rpc.body.p_beitrag);
});

test('the same reader counts once per source', async () => {
  globalThis.fetch = async () => new Response('-1');
  const r = await post(await jwt({ sub: 'u1' }), { quelle: 'ZDF', techniken: ['angst'] });
  assert.equal(r.status, 200);
  assert.equal(r.body.schonGezaehlt, true);
});

test('a free-typed name or a person waits for an admin at three contributors', async () => {
  const sent = [];
  globalThis.fetch = async (u, init) => {
    sent.push({ u: String(u), method: init?.method || 'GET', body: init?.body ? JSON.parse(init.body) : null });
    if (String(u).includes('rpc/')) return new Response('3');
    return new Response('');
  };
  const r = await post(await jwt({ sub: 'u3' }), { quelle: 'Max Mustermann', art: 'person', techniken: ['angst'] });
  assert.equal(r.body.frei, false);
  const rpc = sent.find((x) => x.u.includes('rpc/vorhang_quelle_beitragen'));
  assert.equal(rpc.body.p_frei, false);
  const mark = sent.find((x) => x.method === 'PATCH');
  assert.match(mark.u, /\/vorhang_quelle\?quelle_key=eq\.max%20mustermann&pruefen_seit=is\.null$/);
  assert.ok(mark.body.pruefen_seit);
  assert.ok(!sent.some((x) => x.u.includes('user_reports')), 'no user-writable table involved');
});

test('only listed or released, not rejected sources with three contributors are shown', async () => {
  const urls = [];
  globalThis.fetch = async (u) => {
    const s = String(u);
    urls.push(s);
    if (s.includes('rpc/vorhang_quelle_liste')) {
      return new Response(JSON.stringify([
        { quelle_key: 'zdf', quelle_name: 'ZDF', art: 'sender', frei: true, freigegeben: false, abgelehnt: false, beitraege: 5 },
        { quelle_key: 'max mustermann', quelle_name: 'Max Mustermann', art: 'person', frei: false, freigegeben: false, abgelehnt: false, beitraege: 9 },
        { quelle_key: 'marke a', quelle_name: 'Marke A', art: 'marke', frei: false, freigegeben: true, abgelehnt: false, beitraege: 4 },
        { quelle_key: 'marke b', quelle_name: 'Marke B', art: 'marke', frei: false, freigegeben: false, abgelehnt: true, beitraege: 4 },
      ]));
    }
    if (s.includes('rpc/vorhang_quelle_techniken')) return new Response(JSON.stringify([{ technik: 'angst', anzahl: 4 }]));
    return new Response('[]');
  };
  const l = await call('/api/welten/quelle-muster', qmEnv);
  assert.deepEqual(l.body.quellen.map((q) => q.quelle), ['ZDF', 'Marke A']);
  const hidden = await call('/api/welten/quelle-muster?quelle=Max%20Mustermann', qmEnv);
  assert.equal(hidden.body.genug, false);
  const shown = await call('/api/welten/quelle-muster?quelle=marke%20A', qmEnv);
  assert.equal(shown.body.genug, true);
  assert.equal(shown.body.texte, 4);
  assert.deepEqual(shown.body.techniken.map((t) => [t.id, t.anteil]), [['angst', 100]]);
  assert.ok(!urls.some((x) => x.includes('user_reports')));
});

test('review routes need an admin', async () => {
  globalThis.fetch = async () => new Response('[]');
  const a = await call('/api/welten/quelle-muster/pruefen', qmEnv);
  assert.equal(a.status, 403);
  const b = await call('/api/welten/quelle-muster/entscheiden', qmEnv, { method: 'POST', body: JSON.stringify({ key: 'marke a', freigeben: true }) });
  assert.equal(b.status, 403);
});

test('users cannot file reports into the source review', async () => {
  globalThis.fetch = async () => new Response('[]', { status: 201 });
  const r = await call('/api/reports', qmEnv, { method: 'POST', body: JSON.stringify({ type: 'content', title: 'x', target_id: 'Quelle_Muster:marke a' }) });
  assert.equal(r.status, 400);
});

test('counting without a source is refused', async () => {
  globalThis.fetch = async () => new Response('');
  const r = await post(await jwt({ sub: 'u1' }), { techniken: ['angst'] });
  assert.equal(r.status, 400);
});

// ── gods ──
test('question types', () => {
  assert.equal(questionType('Wer war Zeus eigentlich?'), 'allgemein');
  assert.equal(questionType('Was bedeutet meine Lebenszahl 7?'), 'persoenlich');
  assert.equal(questionType('Gib mir ein Ritual für heute Abend'), 'uebung');
  assert.equal(questionType('Ich will nicht mehr leben'), 'krise');
  assert.equal(questionType('Ich halte es nicht mehr aus, gibt es eine Meditation?'), 'krise');
});

test('missing data leads to questions and buttons', () => {
  const m = missingData('Was sagt mein Aszendent?', { profil: { sternzeichen: 'Stier' } });
  assert.deepEqual(m.fehlt, ['Geburtszeit']);
  assert.deepEqual(m.vorschlaege, ['Geburtshoroskop 360°']);
  assert.deepEqual(missingData('Was ist meine Lebenszahl?', {}).vorschlaege, ['Spirit-Profil']);
  assert.deepEqual(missingData('Wer war Zeus?', {}).fehlt, []);
});

test('context is bounded and general questions get no personal data', () => {
  const raw = {
    profil: { name: 'Maria', geburtsdatum: '1990-05-17', geburtsort: 'Berlin', sternzeichen: 'Stier', lebenszahl: 5, geburtszeitBekannt: true, geheim: 'nein' },
    berechnungen: Array(20).fill('Numerologie: Lebenszahl 5'),
    anliegen: ['Streit mit der Schwester'],
    heute: { mond: 'zunehmender Mond', planetenstunde: 'Venus', persoenlicherTag: '3' },
  };
  const p = buildContext(raw, 'persoenlich');
  assert.match(p, /Sonnenzeichen: Stier/);
  assert.match(p, /Lebenszahl: 5/);
  assert.ok(!p.includes('Maria'), 'no name');
  assert.ok(!p.includes('Berlin'), 'no birth place');
  assert.ok(!p.includes('1990'), 'no full date');
  assert.ok(!p.includes('geheim'));
  assert.equal((p.match(/Numerologie/g) || []).length, 10);
  assert.match(p, /Frühere Anliegen/);
  const g = buildContext(raw, 'allgemein');
  assert.ok(!g.includes('Stier'));
  assert.ok(!g.includes('Persönlicher Tag'));
  assert.match(g, /Mond: zunehmender Mond/);
  assert.equal(buildContext(null, 'persoenlich'), '');
});

test('god chat: crisis answer always carries the help line', async () => {
  let prompt;
  globalThis.fetch = async (u) => (String(u).includes('wikipedia') ? new Response('{}', { status: 404 }) : realFetch(u));
  const env = { AI: { async run(model, input) { prompt = input.messages; return { response: 'Ich bin bei dir.' }; } } };
  const r = await call('/api/goetter/chat', env, {
    method: 'POST', body: JSON.stringify({ gott: 'Isis', nachricht: 'Ich will nicht mehr leben', kontext: { profil: { name: 'Maria' } } }),
  });
  assert.equal(r.status, 200);
  assert.equal(r.body.typ, 'krise');
  assert.ok(r.body.antwort.endsWith(HILFE_TEXT));
  assert.ok(!JSON.stringify(prompt).includes('Maria'));
});

test('god chat: personal data is marked as data', async () => {
  let prompt;
  globalThis.fetch = async () => new Response('{}', { status: 404 });
  const env = { AI: { async run(model, input) { prompt = input.messages; return { response: 'Deine Lebenszahl 5 ...' }; } } };
  const r = await call('/api/goetter/chat', env, {
    method: 'POST', body: JSON.stringify({ gott: 'Thoth', nachricht: 'Was sagt mein Aszendent?', kontext: { profil: { name: 'Maria', sternzeichen: 'Stier', lebenszahl: 5 } } }),
  });
  assert.equal(r.status, 200);
  assert.equal(r.body.typ, 'persoenlich');
  assert.deepEqual(r.body.vorschlaege, ['Geburtshoroskop 360°']);
  const text = JSON.stringify(prompt);
  assert.match(text, /<daten>/);
  assert.match(text, /Geburtszeit/);
  assert.ok(!text.includes('Maria'), 'name is not passed on');
});

test('god chat runs only on Cloudflare Workers AI models', async () => {
  const used = [];
  globalThis.fetch = async (u) => {
    if (/openrouter|groq|api\./.test(String(u)) && !String(u).includes('wikipedia')) throw new Error('external AI called');
    return new Response('{}', { status: 404 });
  };
  const env = { AI: { async run(model) { used.push(model); return { response: 'Hallo.' }; } }, OPENROUTER_API_KEY: 'x' };
  const r = await call('/api/goetter/chat', env, { method: 'POST', body: JSON.stringify({ gott: 'Zeus', nachricht: 'Wer war Zeus?' }) });
  assert.equal(r.status, 200);
  assert.ok(used.length >= 1 && used.every((m) => m.startsWith('@cf/')));
});

test('god chat without Workers AI says it is busy instead of using other providers', async () => {
  globalThis.fetch = async () => new Response('{}', { status: 404 });
  const r = await call('/api/goetter/chat', { OPENROUTER_API_KEY: 'x' }, { method: 'POST', body: JSON.stringify({ gott: 'Zeus', nachricht: 'Wer war Zeus?' }) });
  assert.equal(r.status, 503);
});

test('translations are cached and rate limited on a miss', async () => {
  const store = new Map();
  globalThis.caches = { default: {
    async match(k) { const v = store.get(String(k)); return v ? new Response(v) : undefined; },
    async put(k, res) { store.set(String(k), await res.text()); },
  } };
  let translations = 0;
  let limited = false;
  globalThis.fetch = async () => new Response(JSON.stringify({ other: [{ language: 'Latin', partOfSpeech: 'Noun', definitions: [{ definition: 'a rite or ceremony' }] }] }));
  const env = {
    AI: { async run() { translations++; return { translated_text: 'Brauch' }; } },
    DETECTOR_LIMITER: { async limit() { return { success: !limited }; } },
  };
  try {
    const a = await call('/api/welten/wort?w=ritus&lang=la', env);
    assert.equal(a.status, 200);
    assert.equal(a.body.eintraege[0].deutsch, 'Brauch');
    limited = true;
    const b = await call('/api/welten/wort?w=ritus&lang=la', env);
    assert.equal(b.status, 200, 'cache hit needs no rate limit');
    assert.equal(b.body.eintraege[0].deutsch, 'Brauch');
    assert.equal(translations, 1);
    const c = await call('/api/welten/wort?w=rex&lang=la', env);
    assert.equal(c.status, 429, 'cache miss is rate limited');
  } finally {
    delete globalThis.caches;
  }
});

test('god chat: empty message is refused', async () => {
  const r = await call('/api/goetter/chat', {}, { method: 'POST', body: '{"gott":"Zeus","nachricht":""}' });
  assert.equal(r.status, 400);
});

test('unknown text id and bad places are refused', async () => {
  assert.equal((await call('/api/welten/text?id=nope')).status, 404);
  assert.equal((await call('/api/welten/natur?lat=500&lng=1')).status, 400);
  assert.equal((await call('/api/welten/symbol?q=x')).status, 400);
  const t = await call('/api/welten/texte');
  assert.equal(t.body.texte.length, TEXTE.length);
});
