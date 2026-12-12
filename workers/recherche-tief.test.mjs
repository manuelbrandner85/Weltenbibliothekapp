// Run: node --test workers/recherche-tief.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import worker from './api-worker.js';
import { newItems, runResearchWatches, watchMessage } from './src/cron/watch.js';
import {
  claimKeywords, cueOf, descriptionChapters, diffSentences, diffSummary, extractFigures, extractUrls,
  findNumberConflicts, frequentNames, pageText, parseGermanNumber, parseTranscript, primaryFirst, quoteFound,
  sharedSources, splitSentences, strengthOf, verifiedPairs,
} from './src/lib/tief.js';
import {
  collectEvidence, counterSide, evidenceCacheKey, fetchTextBounded, findContradictions, limiterState,
  liveSummary, newestFor, nextLeads, ownershipChain, parseDecisions, TooLarge, parseEuropePmcCore, parseLegislation, parseOwnership, unglue, videoOutline,
} from './src/routes/recherche_tief.js';

const noAi = async () => { throw new Error('KI aus'); };
const lit = (value) => ({ value });

test('evidence strength by kind', () => {
  assert.equal(strengthOf('gesetz'), 'belegt');
  assert.equal(strengthOf('urteil'), 'belegt');
  assert.equal(strengthOf('bericht'), 'berichtet');
  assert.equal(strengthOf('lexikon'), 'berichtet');
  assert.equal(strengthOf('ki'), 'offen');
  const ordered = primaryFirst([{ kind: 'bericht', n: 1 }, { kind: 'studie', n: 2 }, { kind: 'lexikon', n: 3 }, { kind: 'gesetz', n: 4 }]);
  assert.deepEqual(ordered.map((x) => x.n), [2, 4, 1, 3]);
});

test('sentences keep abbreviations and dates together', () => {
  const s = splitSentences('Der Wert stieg z.B. am 3. März 2020 deutlich an. Danach fiel er wieder um 4 Prozent. Kurz.');
  assert.deepEqual(s, ['Der Wert stieg z.B. am 3. März 2020 deutlich an.', 'Danach fiel er wieder um 4 Prozent.']);
});

test('German numbers and figures', () => {
  assert.equal(parseGermanNumber('1.234,5'), 1234.5);
  assert.equal(parseGermanNumber('3,2', 'Millionen'), 3.2e6);
  assert.equal(parseGermanNumber('12'), 12);
  const f = extractFigures('Bei dem Unglück starben 3.000 Menschen, gegründet 1998, Anteil 12 %.');
  assert.deepEqual(f.map((x) => [x.value, x.unit]), [[3000, 'menschen'], [1998, 'jahr:gegrundet'], [12, '%']]);
  // Paragraph numbers and parts of dates are no figures.
  assert.deepEqual(extractFigures('Nach § 5 Abs. 2 gilt das am 3. Mai.'), []);
  // Numbers inside names and years without an event are no figures to compare.
  assert.deepEqual(extractFigures('Die Münz5EuroBek gilt seit Januar 2026 für 20EuroBek.'), []);
  assert.deepEqual(extractFigures('Ab 1. Januar 2026 gilt das.'), []);
});

test('number conflicts need the same thing in both sentences', () => {
  const out = findNumberConflicts([
    { id: 'q1', source: 'A', url: 'https://a', kind: 'bericht', text: 'Bei dem Erdbeben in der Region starben 3.000 Menschen.' },
    { id: 'q2', source: 'B', url: 'https://b', kind: 'studie', text: 'Das Erdbeben in der Region forderte 4.500 Menschen als Opfer.' },
    { id: 'q3', source: 'C', url: 'https://c', kind: 'bericht', text: 'Der Verein hat 4.500 Menschen als Mitglieder.' },
  ]);
  assert.equal(out.length, 1);
  assert.equal(out[0].a.source, 'A');
  assert.equal(out[0].b.source, 'B');
  assert.equal(out[0].b.strength, 'belegt');
  // Two documents of the same register are no contradiction.
  assert.deepEqual(findNumberConflicts([
    { id: 'q1', source: 'Portal', url: 'https://a', kind: 'gesetz', text: 'Die Gedenkmünze im Nennwert von 5 Euro zeigt einen Adler.' },
    { id: 'q2', source: 'Portal', url: 'https://b', kind: 'gesetz', text: 'Die Gedenkmünze im Nennwert von 20 Euro zeigt einen Specht.' },
  ]), []);
  // Different years: a change over time is no contradiction.
  assert.deepEqual(findNumberConflicts([
    { id: 'q1', source: 'A', url: 'https://a', kind: 'gesetz', text: 'Der Mindestlohn beträgt ab 2022 brutto 12 Euro je Stunde.' },
    { id: 'q2', source: 'B', url: 'https://b', kind: 'gesetz', text: 'Der Mindestlohn beträgt ab 2026 brutto 13,90 Euro je Stunde.' },
  ]), []);
});

test('machine quotes count only when they stand in the source', () => {
  const snippets = [
    { id: 'q1', source: 'A', url: 'https://a', kind: 'bericht', text: 'Die Firma wurde 1998 in Berlin gegründet und hat 200 Mitarbeiter.' },
    { id: 'q2', source: 'B', url: 'https://b', kind: 'archiv', text: 'Laut Handelsregister entstand die Firma erst 2001 in Hamburg.' },
  ];
  assert.ok(quoteFound('wurde 1998 in Berlin gegründet', snippets[0].text));
  assert.ok(!quoteFound('wurde 1997 in Berlin gegründet', snippets[0].text));
  const out = verifiedPairs([
    { about: 'Gründung', a: { id: 'q1', quote: 'Die Firma wurde 1998 in Berlin gegründet' }, b: { id: 'q2', quote: 'entstand die Firma erst 2001 in Hamburg' } },
    { about: 'erfunden', a: { id: 'q1', quote: 'Die Firma ist pleite gegangen' }, b: { id: 'q2', quote: 'entstand die Firma erst 2001 in Hamburg' } },
    { about: 'gleiche Quelle', a: { id: 'q1', quote: 'wurde 1998 in Berlin gegründet' }, b: { id: 'q1', quote: 'hat 200 Mitarbeiter' } },
  ], snippets);
  assert.equal(out.length, 1);
  assert.equal(out[0].about, 'Gründung');
  assert.equal(out[0].b.strength, 'belegt');
});

test('claim keywords prefer names and nouns', () => {
  assert.deepEqual(claimKeywords('Stimmt es, dass Bill Gates die WHO zu 80 Prozent finanziert?'), ['Bill', 'Gates', 'WHO', 'Prozent']);
  assert.deepEqual(claimKeywords('und oder aber'), []);
});

test('names that several sources mention become leads', () => {
  const out = frequentNames([
    { source: 'A', text: 'Der Vertrag wurde von Hans Meier unterschrieben. Hans Meier war Berater.' },
    { source: 'B', text: 'Später sagte Hans Meier vor dem Ausschuss aus. Die Firma schwieg.' },
    { source: 'C', text: 'Nur hier steht Erika Muster.' },
  ], ['Vertrag']);
  assert.deepEqual(out.map((x) => [x.name, x.sources.length]), [['Hans Meier', 2]]);
});

test('page text drops scripts and frames', () => {
  const t = pageText('<html><head><style>x{}</style><script>var a=1</script></head><body><nav>Menü</nav><p>Erster Absatz &amp; mehr.</p><p>Zweiter</p><footer>Impressum</footer></body></html>');
  assert.equal(t, 'Erster Absatz & mehr.\nZweiter');
});

test('sentence diff finds removed, added and reworded sentences', () => {
  const before = ['Die Firma hat 200 Mitarbeiter in Berlin.', 'Der Gründer ist Hans Meier aus Hamburg.', 'Wir lieben unsere Kunden sehr.'];
  const after = ['Die Firma hat 350 Mitarbeiter in Berlin.', 'Wir lieben unsere Kunden sehr.', 'Neu: Wir sind jetzt Teil der Beispiel AG.'];
  const ops = diffSentences(before, after);
  assert.deepEqual(ops.map((o) => o.op), ['geaendert', 'entfernt', 'gleich', 'neu']);
  assert.equal(ops[0].old, before[0]);
  assert.equal(ops[0].new, after[0]);
  assert.deepEqual(diffSummary(ops), { gleich: 1, entfernt: 1, neu: 1, geaendert: 1 });
});

test('transcripts: WebVTT, SRT and copied text', () => {
  const vtt = 'WEBVTT\n\n00:00:01.000 --> 00:00:04.000\nHallo und <b>willkommen</b>.\n\n00:01:05.500 --> 00:01:08.000\nDas Werk wurde 1912 gebaut.\n';
  assert.deepEqual(parseTranscript(vtt), [{ start: 1, text: 'Hallo und willkommen .' }, { start: 65, text: 'Das Werk wurde 1912 gebaut.' }]);
  const srt = '1\n00:00:02,000 --> 00:00:03,000\nErste Zeile\n\n2\n01:02:03,000 --> 01:02:05,000\nZweite Zeile\n';
  assert.deepEqual(parseTranscript(srt).map((c) => c.start), [2, 3723]);
  const copied = '0:00\nWillkommen zum Video\n1:15\nHier geht es um den Bau\nder Brücke\n12:03 Am Ende das Fazit';
  assert.deepEqual(parseTranscript(copied), [
    { start: 0, text: 'Willkommen zum Video' },
    { start: 75, text: 'Hier geht es um den Bau der Brücke' },
    { start: 723, text: 'Am Ende das Fazit' },
  ]);
});

test('description chapters start at zero and count three or more', () => {
  const desc = 'Mein Video\n00:00 Einleitung\n02:30 - Die Geschichte\n1:05:10 Fazit\nmehr Text';
  assert.deepEqual(descriptionChapters(desc), [
    { start: 0, title: 'Einleitung' }, { start: 150, title: 'Die Geschichte' }, { start: 3910, title: 'Fazit' },
  ]);
  assert.deepEqual(descriptionChapters('02:30 Nur eins\n03:00 zwei\n04:00 drei'), []);
});

test('a quote finds its cue across cue borders', () => {
  const cues = [{ start: 0, text: 'Wir sprechen heute über den' }, { start: 4, text: 'Bau der großen Brücke im Jahr 1912.' }, { start: 9, text: 'Danach kam der Krieg.' }];
  assert.equal(cueOf('den Bau der großen Brücke', cues).start, 0);
  assert.equal(cueOf('Danach kam der Krieg', cues).start, 9);
  assert.equal(cueOf('etwas ganz anderes steht hier', cues), null);
});

test('video outline keeps only claims found in the subtitles', async () => {
  const cues = parseTranscript('0:00 Willkommen\n0:30 Die Brücke wurde 1912 gebaut und kostete 3 Millionen Mark.\n2:10 Heute fahren täglich 40.000 Autos darüber.');
  const out = await videoOutline({ cues, chapters: [], title: 'Brücke' }, {}, async () => ({
    chapters: [{ start: '0:00', title: 'Anfang', points: ['Begrüßung'] }, { start: '0:30', title: 'Bau', points: ['Gebaut 1912'] }, { start: '99:00', title: 'zu spät' }],
    claims: [
      { quote: 'Die Brücke wurde 1912 gebaut', claim: 'Die Brücke wurde 1912 gebaut.' },
      { quote: 'Die Brücke ist aus Gold', claim: 'erfunden' },
    ],
  }));
  assert.deepEqual(out.chapters.map((c) => [c.clock, c.title]), [['0:00', 'Anfang'], ['0:30', 'Bau']]);
  assert.equal(out.claims.length, 1);
  assert.equal(out.claims[0].start, 30);
  // Without subtitles only the description chapters remain.
  const plain = await videoOutline({ cues: [], chapters: [{ start: 0, title: 'A' }], title: '' }, {}, noAi);
  assert.equal(plain.origin, 'beschreibung');
  assert.equal(plain.claims.length, 0);
});

test('live summary: shared links once, never without enough chat', async () => {
  const messages = [
    { name: 'Anna', text: 'Schaut mal https://example.org/a?x=1 und https://example.org/a?x=1', time: '20:01' },
    { name: 'Ben', text: 'Gute Quelle: https://www.bundestag.de/presse.', time: '20:03' },
    { name: 'Cem', text: 'Was ist mit den Zahlen von 2020?', time: '20:05' },
  ];
  assert.deepEqual(sharedSources(messages).map((s) => [s.host, s.by]), [['example.org', 'Anna'], ['bundestag.de', 'Ben']]);
  assert.deepEqual(extractUrls('siehe https://a.de/x.'), ['https://a.de/x']);
  const short = await liveSummary({ world: 'materie', topic: 'X', messages: messages.slice(0, 2) }, {}, noAi);
  assert.equal(short.summary, '');
  assert.ok(short.note);
  const full = await liveSummary({ world: 'materie', topic: 'X', messages }, {}, async () => ({ summary: 'Es ging um Quellen.', themes: ['Quellen'], questions: ['Zahlen 2020?'] }));
  assert.equal(full.summary, 'Es ging um Quellen.');
  assert.equal(full.sources.length, 2);
  const down = await liveSummary({ world: 'materie', topic: 'X', messages }, {}, noAi);
  assert.equal(down.summary, '');
  assert.equal(down.sources.length, 2);
});

test('list items the legal portal glued together get their spaces back', () => {
  assert.equal(unglue('beträgt 1.ab 1. Januar 202613,90 Euro je Stunde,2.ab 1. Januar 202714,60 Euro.'),
    'beträgt 1. ab 1. Januar 2026: 13,90 Euro je Stunde, 2. ab 1. Januar 2027: 14,60 Euro.');
  assert.equal(unglue('Am 3. Mai 2020 galt § 5.'), 'Am 3. Mai 2020 galt § 5.');
});

test('law, ruling and study answers become primary sources with excerpts', () => {
  const laws = parseLegislation({ member: [{ item: { name: 'Gesetz zur Regelung eines allgemeinen Mindestlohns', abbreviation: 'MiLoG', legislationLegalForce: 'InForce', exampleOfWork: { legislationDate: '2014-08-11' }, encoding: [{ encodingFormat: 'text/html', contentUrl: '/v1/legislation/eli/x.html' }] }, textMatches: [{ name: '§ 1 <mark>Mindestlohn</mark>', text: 'Jede Arbeitnehmerin hat Anspruch auf den <mark>Mindestlohn</mark>.' }, { name: 'name', text: 'x' }] }] });
  assert.equal(laws[0].title, 'MiLoG – Gesetz zur Regelung eines allgemeinen Mindestlohns');
  assert.equal(laws[0].excerpt, '§ 1 Mindestlohn: Jede Arbeitnehmerin hat Anspruch auf den Mindestlohn.');
  assert.equal(laws[0].url, 'https://testphase.rechtsinformationen.bund.de/v1/legislation/eli/x.html');
  const rulings = parseDecisions({ member: [{ item: { headline: 'BAG, Urteil vom 18. April 2012', titleLine: '(Anrechnung)', decisionDate: '2012-04-18', courtName: 'BAG', encoding: [{ encodingFormat: 'text/html', contentUrl: '/v1/rechtsprechung/K.html' }] }, textMatches: [{ name: 'caseFacts', text: 'Tatbestand' }, { name: 'guidingPrinciple', text: 'Leitsatz' }] }] });
  assert.equal(rulings[0].excerpt, 'Leitsatz Tatbestand');
  assert.equal(rulings[0].source, 'BAG (Rechtsinformationsportal)');
  const studies = parseEuropePmcCore({ resultList: { result: [{ pmid: '1', title: 'A study', abstractText: '<title>Abstract</title><p>We found X.</p>', pubYear: '2020', source: 'MED', journalInfo: { journal: { title: 'J' } } }] } });
  assert.equal(studies[0].excerpt, 'We found X.');
  assert.equal(studies[0].url, 'https://europepmc.org/article/MED/1');
});

const fakeParts = {
  Gesetze: async () => [{ kind: 'gesetz', title: 'Beispielgesetz', excerpt: 'Der Höchstwert liegt bei 50 Milligramm je Liter Wasser.', url: 'https://g', source: 'Portal' }],
  Nachrichten: async () => [
    { kind: 'bericht', title: 'Bericht', excerpt: 'Der Höchstwert liegt laut Ministerium bei 80 Milligramm je Liter Wasser. Hans Meier kritisiert das.', url: 'https://n', source: 'Zeitung' },
    { kind: 'bericht', title: 'Zweiter Bericht', excerpt: 'Hans Meier forderte eine Prüfung. Allerdings ist kein Beleg für Schäden bekannt.', url: 'https://m', source: 'Sender' },
  ],
  Studien: async () => { throw new Error('HTTP 503'); },
};

test('evidence: primary first, numbered, failing sources named', async () => {
  const ev = await collectEvidence('Grenzwert Nitrat', {}, fakeParts);
  assert.deepEqual(ev.items.map((x) => [x.id, x.kind, x.strength]), [['q1', 'gesetz', 'belegt'], ['q2', 'bericht', 'berichtet'], ['q3', 'bericht', 'berichtet']]);
  assert.deepEqual(ev.sources.find((s) => s.name === 'Studien'), { name: 'Studien', ok: false, count: 0 });
  const conflicts = await findContradictions(ev, {}, noAi);
  assert.equal(conflicts.length, 1);
  assert.equal(conflicts[0].strength, 'umstritten');
  assert.deepEqual([conflicts[0].a.url, conflicts[0].b.url], ['https://g', 'https://n']);
  const counter = await counterSide(ev, 'Nitrat ist harmlos', {}, noAi);
  assert.equal(counter.method, 'textsuche');
  assert.ok(counter.points.some((p) => p.quote.includes('Allerdings')));
  const leads = await nextLeads(ev, 'Nitrat', [], {}, noAi);
  assert.equal(leads.leads[0].label, 'Hans Meier');
  assert.equal(leads.leads.length, 2);
  // A model answer that points nowhere is dropped, a good one is kept.
  const byModel = await nextLeads(ev, 'Nitrat', [], {}, async () => ({ leads: [{ label: 'Ministerium', query: 'Ministerium Nitrat', why: 'nennt 80 mg', ids: ['q2'] }, { label: 'Nichts', ids: ['q99'] }] }));
  assert.deepEqual(byModel.leads.map((l) => l.label), ['Ministerium']);
  assert.equal(byModel.leads[0].sources[0].url, 'https://n');
});

test('ownership: three levels, share, end and proof', async () => {
  const rows = (level) => ({
    1: [{ item: lit('http://www.wikidata.org/entity/Q1'), prop: lit('http://www.wikidata.org/prop/P127'), other: lit('http://www.wikidata.org/entity/Q2'), otherLabel: lit('Holding'), share: lit('0.314'), ref: lit('https://www.beispiel.de/bericht') }],
    2: [{ item: lit('http://www.wikidata.org/entity/Q2'), prop: lit('http://www.wikidata.org/prop/P749'), other: lit('http://www.wikidata.org/entity/Q3'), otherLabel: lit('Familie'), end: lit('2010-01-01T00:00:00Z') },
      { item: lit('http://www.wikidata.org/entity/Q2'), prop: lit('http://www.wikidata.org/prop/P127'), other: lit('http://www.wikidata.org/entity/Q9'), otherLabel: lit('Q9') }],
    3: [{ item: lit('http://www.wikidata.org/entity/Q3'), prop: lit('http://www.wikidata.org/prop/P8324'), other: lit('http://www.wikidata.org/entity/Q4'), otherLabel: lit('Stiftung') }],
  }[level] || []);
  let call = 0;
  const out = await ownershipChain('Beispiel AG', 3, {
    resolveEntity: async () => 'Q1',
    wikidataQuery: async (q) => {
      if (q.includes('rdfs:label')) return { results: { bindings: [{ l: lit('Beispiel AG') }] } };
      call++;
      return { results: { bindings: rows(call) } };
    },
  });
  assert.equal(out.levels, 3);
  assert.deepEqual(out.edges.map((e) => [e.level, e.from, e.relation, e.to]), [
    [1, 'Holding', 'gehört zu', 'Beispiel AG'],
    [2, 'Familie', 'Teil von', 'Holding'],
    [3, 'Stiftung', 'finanziert von', 'Familie'],
  ]);
  assert.equal(out.edges[0].share, 31.4);
  assert.deepEqual(out.edges[0].proof, { name: 'beispiel.de', url: 'https://www.beispiel.de/bericht', web: true });
  assert.equal(out.edges[1].ended, '2010');
  assert.equal(out.edges[2].proof.url, 'https://www.wikidata.org/wiki/Q3#P8324');
  const none = parseOwnership({ results: { bindings: [] } }, 1, new Map());
  assert.deepEqual(none, []);
});

test('newest items: votes only for persons, failing parts named', async () => {
  const parts = {
    artikel: async () => [{ key: 'art:1', kind: 'artikel', title: 'A', url: 'https://a' }],
    abstimmung: async () => [{ key: 'vote:1', kind: 'abstimmung', title: 'V', url: 'https://v' }],
    urteil: async () => { throw new Error('down'); },
  };
  const t = await newestFor('Thema', 'thema', parts);
  assert.deepEqual(t.items.map((x) => x.key), ['art:1']);
  assert.equal(t.sources.find((s) => s.name === 'urteil').ok, false);
  const p = await newestFor('Person', 'person', parts);
  assert.deepEqual(p.items.map((x) => x.key), ['art:1', 'vote:1']);
});

test('watch: first check learns, later checks push only what is new', async () => {
  assert.deepEqual(newItems([{ key: 'a' }, { key: 'b' }, { key: 'b' }], ['a']).map((x) => x.key), ['b']);
  assert.deepEqual(watchMessage('Thema', [{ kind: 'urteil', title: 'U1' }, { kind: 'urteil', title: 'U2' }, { kind: 'artikel', title: 'A' }]), {
    title: 'Neu zu „Thema“', body: '2 Urteile, 1 Artikel neu. U1',
  });
  const calls = [];
  const pushes = [];
  const rows = [
    { id: 1, user_id: 'u1', topic: 'Thema', kind: 'thema', seen: [], last_checked_at: null },
    { id: 2, user_id: 'u2', topic: 'thema', kind: 'thema', seen: ['art:1'], last_checked_at: '2026-01-01T00:00:00Z' },
  ];
  let loads = 0;
  const res = await runResearchWatches({}, { apikey: 'k' }, {
    now: Date.parse('2026-12-12T10:00:00Z'),
    load: async () => { loads++; return { items: [{ key: 'art:1', kind: 'artikel', title: 'Alt', url: 'https://a' }, { key: 'art:2', kind: 'artikel', title: 'Neu', url: 'https://b' }] }; },
    push: async (...a) => { pushes.push(a); },
    http: async (u, init = {}) => {
      calls.push([init.method || 'GET', u, init.body]);
      return { ok: true, json: async () => rows };
    },
  });
  assert.deepEqual(res, { checked: 2, sent: 1 });
  assert.equal(loads, 1, 'same topic is loaded once per tick');
  assert.equal(pushes.length, 1);
  assert.equal(pushes[0][1], 'u2');
  assert.equal(pushes[0][3], 'Neu zu „thema“');
  assert.deepEqual(pushes[0][5], { type: 'research_watch', topic: 'thema', kind: 'thema', url: 'https://b' });
  const seenPatch = calls.filter(([m, , b]) => m === 'PATCH' && b.includes('seen'));
  assert.deepEqual(JSON.parse(seenPatch[0][2]).seen, ['art:1', 'art:2']);
  assert.deepEqual(JSON.parse(seenPatch[1][2]).seen, ['art:2', 'art:1']);
});

const SECRET = 'nur-fuer-tests';
const b64url = (v) => Buffer.from(v).toString('base64url');
async function token(sub = '00000000-0000-4000-8000-000000000001') {
  const head = b64url(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
  const body = b64url(JSON.stringify({ sub, role: 'authenticated', exp: Math.floor(Date.now() / 1000) + 600 }));
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode(SECRET), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const sig = Buffer.from(await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(`${head}.${body}`))).toString('base64url');
  return `${head}.${body}.${sig}`;
}
const over = { limit: async () => ({ success: false }) };

const call = async (path, init = {}, env = {}) => {
  const res = await worker.fetch(new Request(`https://w.test${path}`, init), { SUPABASE_JWT_SECRET: SECRET, ...env }, {});
  return [res.status, await res.json()];
};
const post = async (path, body, env = {}, headers = {}) => call(path, {
  method: 'POST', body: typeof body === 'string' ? body : JSON.stringify(body),
  headers: { 'X-Supabase-Token': await token(), 'CF-Connecting-IP': '203.0.113.9', ...headers },
}, env);

test('routes check their input before asking anybody', async () => {
  assert.equal((await call('/api/recherche-tief/belege?q=ab'))[0], 400);
  assert.equal((await call('/api/recherche-tief/vergleich?url=keine-adresse&von=20200101&bis=20210101'))[0], 400);
  assert.equal((await call('/api/recherche-tief/vergleich?url=bundestag.de&von=x&bis=20210101'))[0], 400);
  assert.equal((await post('/api/recherche-tief/live-rueckblick', { world: 'mars' }))[0], 400);
  assert.equal((await call('/api/recherche-tief/geldgeber?topic=a'))[0], 400);
  assert.equal((await call('/api/recherche-tief/unbekannt'))[0], 404);
});

test('the comparison only reads the archive, never the address itself', async () => {
  const [status] = await call('/api/recherche-tief/vergleich?url=bundestag.de&von=20200101000000&bis=live');
  assert.equal(status, 400);
});

test('POST routes need a signed-in member', async () => {
  const body = JSON.stringify({ world: 'materie', messages: [] });
  assert.equal((await call('/api/recherche-tief/live-rueckblick', { method: 'POST', body }))[0], 401);
  assert.equal((await call('/api/recherche-tief/widersprueche', { method: 'POST', body: '{"topic":"Mindestlohn"}',
    headers: { 'X-Supabase-Token': 'a.b.c' } }))[0], 401);
  assert.equal((await post('/api/recherche-tief/live-rueckblick', { world: 'materie', messages: [] }))[0], 200);
});

test('bodies are read only up to their limit', async () => {
  const [status] = await post('/api/recherche-tief/naechste', { topic: 'x'.repeat(20000) });
  assert.equal(status, 413);
  assert.equal((await post('/api/recherche-tief/video', 'kein json'))[0], 413);
});

test('limiter: missing or failing means no AI, above the limit outside calls are refused', async () => {
  assert.equal(await limiterState({}, '1.2.3.4'), 'none');
  assert.equal(await limiterState({ RECHERCHE_TIEF_LIMITER: over }, '1.2.3.4'), 'over');
  assert.equal(await limiterState({ RECHERCHE_TIEF_LIMITER: { limit: async () => { throw new Error('x'); } } }, '1'), 'none');
  assert.equal(await limiterState({ RECHERCHE_TIEF_LIMITER: { limit: async ({ key }) => ({ success: key === '1' }) } }, '1'), 'ok');
  const env = { RECHERCHE_TIEF_LIMITER: over };
  for (const path of ['belege?q=Mindestlohn', 'neu?topic=Mindestlohn', 'geldgeber?topic=Volkswagen',
    'vergleich?url=bundestag.de&von=20200101000000&bis=20210101000000']) {
    assert.equal((await call(`/api/recherche-tief/${path}`, {}, env))[0], 429, path);
  }
  assert.equal((await post('/api/recherche-tief/widersprueche', { topic: 'Mindestlohn' }, env))[0], 429);
  // The AI is never asked above the limit; the chat links still come back.
  let asked = 0;
  const ai = { run: async () => { asked += 1; return {}; } };
  const messages = ['Hallo', 'Quelle: https://www.bundestag.de/a', 'Danke', 'Noch eine https://www.bundestag.de/b']
    .map((text) => ({ name: 'A', text }));
  const [status, body] = await post('/api/recherche-tief/live-rueckblick', { world: 'materie', messages }, { ...env, AI: ai });
  assert.equal(status, 200);
  assert.equal(asked, 0);
  assert.equal(body.summary, '');
  assert.equal(body.sources.length, 2);
  const [vs, vb] = await post('/api/recherche-tief/video', { transcript: '0:00 Hallo\n0:10 Brücken\n1:00 Ende' }, { ...env, AI: ai });
  assert.equal(vs, 200);
  assert.equal(asked, 0);
  assert.match(vb.note, /gerade nicht möglich/);
});

test('cached evidence belongs to one caller, keyed by SHA-256', async () => {
  const a = await evidenceCacheKey('u:1', 'Mindestlohn');
  const b = await evidenceCacheKey('u:2', 'Mindestlohn');
  assert.notEqual(a, b);
  assert.match(a, /^https:\/\/cache\.invalid\/tief2\/[0-9a-f]{64}$/);
  assert.ok(!a.includes('Mindestlohn'));
});

test('archived pages are read up to a byte limit', async () => {
  const stream = (chunks) => new ReadableStream({ pull(c) { const n = chunks.shift(); if (n) c.enqueue(new TextEncoder().encode(n)); else c.close(); } });
  const ok = await fetchTextBounded('https://x', { limit: 20, fetcher: async () => new Response(stream(['Hallo ', 'Welt'])) });
  assert.equal(ok, 'Hallo Welt');
  await assert.rejects(fetchTextBounded('https://x', { limit: 10,
    fetcher: async () => new Response('x', { headers: { 'Content-Length': '999999' } }) }), TooLarge);
  let pulled = 0;
  const endless = new ReadableStream({ pull(c) { pulled += 1; c.enqueue(new Uint8Array(1000)); } });
  await assert.rejects(fetchTextBounded('https://x', { limit: 5000, fetcher: async () => new Response(endless) }), TooLarge);
  assert.ok(pulled < 10);
  await assert.rejects(fetchTextBounded('https://x', { limit: 10, fetcher: async () => new Response('', { status: 404 }) }), /HTTP 404/);
});

test('page text: one pass, also on hostile HTML', () => {
  assert.equal(pageText('<p title="a>b">Text</p><sup>[3]</sup> weiter'), 'Text\nweiter');
  assert.equal(pageText('1 < 2 und <b>fett</b>'), '1 < 2 und fett');
  assert.equal(pageText('<!-- x --><nav>Menü</nav><main><p>Inhalt</p></main><footer>Fuß</footer>'), 'Inhalt');
  for (const evil of ['<nav>'.repeat(200000), '<a '.repeat(300000), '<a href="'.repeat(200000),
    '<script>'.repeat(200000), '<!--'.repeat(200000), 'Nr. '.repeat(200000), '<p>'.repeat(300000)]) {
    const t0 = Date.now();
    splitSentences(pageText(evil));
    assert.ok(Date.now() - t0 < 3000, evil.slice(0, 10));
  }
});
test('video route works from a pasted transcript without any network', async () => {
  const [status, body] = await post('/api/recherche-tief/video',
    { transcript: '0:00 Hallo\n0:10 Heute geht es um Brücken\n1:00 Ende', title: 'T' });
  assert.equal(status, 200);
  assert.equal(body.from, 'eingefuegt');
  assert.equal(body.cues, 3);
  assert.ok(Array.isArray(body.chapters));
});
