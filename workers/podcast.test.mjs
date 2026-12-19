import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import {
  SPRECHER, baueSkriptAnfrage, bereinigeQuellen, htmlZuText, leseSkript, mitMarke, pruefeSkript, waehleSprecher,
} from './src/lib/podcast.js';

const ANTWORT = [
  'TITEL: **Das Rätsel von Nazca**',
  'ZUSAMMENFASSUNG: Lena und Jonas sprechen über die Linien von Nazca.',
  'SKRIPT:',
  'Lena: Willkommen beim Podcast der Weltenbibliothek, Welt Ursprung.',
  'Jonas: Hallo zusammen. [lacht] Heute geht es um Nazca.',
  'Lena: Was weiß man sicher?',
  'Jonas: Die Linien sind rund zweitausend Jahre alt.',
  'Sie wurden in den Boden gescharrt.',
  'Lena: Und wozu?',
  'Jonas: Dazu gibt es mehrere Erklärungen.',
  'Lena: Das war ein Podcast der Weltenbibliothek. Bis bald.',
].join('\n');

test('speaker list matches the voices the workflow builds', () => {
  const datei = JSON.parse(readFileSync(new URL('../tools/podcast/sprecher.json', import.meta.url), 'utf8'));
  assert.deepEqual(datei.map((s) => s.name), SPRECHER);
});

test('reads title, summary and lines, joins wrapped lines, drops stage directions', () => {
  const s = leseSkript(ANTWORT, ['Lena', 'Jonas']);
  assert.equal(s.titel, 'Das Rätsel von Nazca');
  assert.equal(s.zeilen.length, 7);
  assert.equal(s.zeilen[1].text, 'Hallo zusammen. Heute geht es um Nazca.');
  assert.equal(s.zeilen[3].text, 'Die Linien sind rund zweitausend Jahre alt. Sie wurden in den Boden gescharrt.');
});

test('rejects answers without a usable script', () => {
  assert.equal(leseSkript('Ich kann dabei leider nicht helfen.', ['Lena', 'Jonas']), null);
});

test('every episode names the Weltenbibliothek at start and end', () => {
  const z = mitMarke([{ sprecher: 'Jonas', text: 'Heute: Nazca.' }, { sprecher: 'Lena', text: 'Tschüss.' }], 'ursprung', ['Lena', 'Jonas']);
  assert.match(z[0].text, /Weltenbibliothek, Welt Ursprung/);
  assert.match(z[z.length - 1].text, /Podcast der Weltenbibliothek/);
  const schon = leseSkript(ANTWORT, ['Lena', 'Jonas']).zeilen;
  assert.equal(mitMarke(schon, 'ursprung', ['Lena', 'Jonas']).length, schon.length);
});

test('first episode asks for an intro, later ones for a look back', () => {
  const basis = { welt: 'vorhang', thema: 'Spukorte', format: 'gespraech', minuten: 10, ton: 'ruhig', sprecher: ['Lena', 'Jonas'] };
  const eins = baueSkriptAnfrage({ ...basis, folge: 1 })[1].content;
  assert.match(eins, /Intro wie bei einem typischen Podcast/);
  assert.match(eins, /Aufhänger/);
  assert.match(eins, /nie „weitere Folge“/);
  const zwei = baueSkriptAnfrage({ ...basis, folge: 2, vorher: { titel: 'Poveglia', zusammenfassung: 'Die Insel.' } })[1].content;
  assert.match(zwei, /Willkommen zurück/);
  assert.match(zwei, /Rückblick auf die letzte Folge in zwei bis drei Sätzen \("Poveglia"/);
  assert.match(zwei, /etwa 1300 Wörter/);
});

test('speakers: only known names, two to four, fallback to two', () => {
  assert.deepEqual(waehleSprecher(['Paul', 'Lena', 'Paul', 'Xaver']), ['Paul', 'Lena']);
  assert.deepEqual(waehleSprecher(['Mira']), ['Mira']);
  assert.deepEqual(waehleSprecher([]), ['Lena', 'Jonas']);
  assert.equal(waehleSprecher(SPRECHER.concat('Lena')).length, 4);
});

test('sources keep http links and texts only', () => {
  const q = bereinigeQuellen([{ art: 'link', wert: 'javascript:alert(1)' }, { art: 'link', wert: 'https://de.wikipedia.org/wiki/Nazca' },
    { art: 'text', wert: 'Erste Zeile\nmehr' }, { art: 'link', wert: '' }]);
  assert.equal(q.length, 2);
  assert.equal(q[1].titel, 'Erste Zeile');
});

test('edited scripts need known speakers and text', () => {
  assert.equal(pruefeSkript([{ sprecher: 'Lena', text: 'a' }, { sprecher: 'Fremd', text: 'b' }], ['Lena', 'Jonas']), null);
  assert.equal(pruefeSkript([{ sprecher: 'Lena', text: 'a' }, { sprecher: 'Jonas', text: 'b' }], ['Lena', 'Jonas']).length, 2);
});

test('html to text drops scripts and tags', () => {
  assert.equal(htmlZuText('<p>Hallo <b>Welt</b></p><script>x()</script>'), 'Hallo Welt');
});

import { leseMp3, speicherPfad } from './src/routes/admin/podcast.js';

test('mp3 upload is checked', () => {
  const id3 = new Uint8Array(3000); id3.set([0x49, 0x44, 0x33]);
  const b64 = (u) => Buffer.from(u).toString('base64');
  assert.equal(leseMp3(b64(id3)).bytes.length, 3000);
  const frame = new Uint8Array(3000); frame.set([0xff, 0xfb]);
  assert.ok(leseMp3(b64(frame)).bytes);
  assert.ok(leseMp3(b64(new Uint8Array(3000))).fehler);
  assert.ok(leseMp3('kurz').fehler);
  assert.ok(leseMp3(undefined).fehler);
});

test('only own storage files are deleted', () => {
  const id = '0f8fad5b-d9cb-469f-a165-70867728950e';
  assert.equal(speicherPfad(`https://x.supabase.co/storage/v1/object/public/podcast/${id}-1734567.mp3`), `${id}-1734567.mp3`);
  assert.equal(speicherPfad('https://github.com/o/r/releases/download/podcast/a.mp3'), null);
  assert.equal(speicherPfad('https://x.supabase.co/storage/v1/object/public/podcast/../avatars/x.mp3'), null);
});

import { bildAnfrage, lesePruefung, leseSzene, szenenAnfrage } from './src/routes/admin/podcast.js';

test('cover prompt never carries the episode title, forbids any writing', () => {
  const ep = { world: 'vorhang', topic: 'Poveglia', title: 'Die verfluchte Insel', summary: 'Spuk' };
  const ohne = bildAnfrage(ep);
  assert.match(ohne, /Poveglia/);
  assert.ok(!ohne.includes('Die verfluchte Insel'));
  assert.match(ohne, /no letters/);
  assert.match(ohne, /dark cinematic/);
  const mit = bildAnfrage(ep, 'An abandoned island hospital at dusk seen from a small boat, fog over the lagoon.');
  assert.match(mit, /abandoned island hospital/);
  assert.match(szenenAnfrage(ep)[1].content, /Die verfluchte Insel/);
});

test('scene answer loses sentences that ask for writing', () => {
  const s = leseSzene('"An old stone tower on a cliff above a stormy sea, seen from below at dusk, wet rocks. ' +
    'A sign with the title of the episode hangs on the door."');
  assert.match(s, /stone tower/);
  assert.ok(!/sign|title/i.test(s));
  assert.equal(leseSzene('Too short.'), null);
});

test('picture check answer is read strictly', () => {
  assert.deepEqual(lesePruefung('Sure: {"text": false, "fits": true}'), { schrift: false, passt: true });
  assert.deepEqual(lesePruefung('{"text": true, "fits": true}'), { schrift: true, passt: true });
  assert.equal(lesePruefung('yes'), null);
  assert.equal(lesePruefung('{"text": "no"}'), null);
});

import { EIGENE_STIMMEN, passendesFormat } from './src/lib/podcast.js';

test('every voice may speak alone or with others', () => {
  assert.deepEqual(waehleSprecher(['Manuel']), ['Manuel']);
  assert.deepEqual(waehleSprecher(['Trendonix']), ['Trendonix']);
  assert.deepEqual(waehleSprecher(['Lena']), ['Lena']);
  assert.deepEqual(waehleSprecher(['Sophie', 'Felix']), ['Sophie', 'Felix']);
  // Same voice under two names: never both in one episode.
  assert.deepEqual(waehleSprecher(['Manuel', 'Trendonix']), ['Manuel']);
  assert.deepEqual(waehleSprecher(['Trendonix', 'Lena', 'Manuel']), ['Trendonix', 'Lena']);
  assert.deepEqual(waehleSprecher(['Manuel', 'Jonas', 'Mira']), ['Manuel', 'Jonas', 'Mira']);
  for (const n of EIGENE_STIMMEN) assert.ok(SPRECHER.includes(n));
});

test('one speaker always tells, two never use the telling format', () => {
  assert.equal(passendesFormat('interview', ['Manuel']), 'erzaehlung');
  assert.equal(passendesFormat('erzaehlung', ['Manuel', 'Lena']), 'gespraech');
  assert.equal(passendesFormat('pro_contra', ['Trendonix', 'Paul']), 'pro_contra');
});

test('script request for one speaker has no empty second name', () => {
  const [, user] = baueSkriptAnfrage({ welt: 'vorhang', thema: 'Test', folge: 1, format: 'erzaehlung', minuten: 5, sprecher: ['Manuel'] });
  assert.ok(!user.content.includes('undefined'));
  assert.match(user.content, /stellt sich mit Namen vor/);
  const text = ['TITEL: T', 'SKRIPT:', 'Manuel: Eins.', 'Manuel: Zwei.', 'Manuel: Drei.'].join('\n');
  assert.equal(leseSkript(text, ['Manuel']).zeilen.length, 3);
});

test('probe files in storage can be removed too', () => {
  const u = 'https://x.supabase.co/storage/v1/object/public/podcast/0b7c1f8e-1111-2222-3333-444455556666-p123.mp3';
  assert.equal(speicherPfad(u), '0b7c1f8e-1111-2222-3333-444455556666-p123.mp3');
});

import { englischeBegriffe, gefuehl, leseAussprache, mitAussprache } from './src/lib/podcast.js';

test('script lines carry a mood, unknown moods become neutral', () => {
  const text = ['SKRIPT:', 'Lena [lachend]: Haha, ja genau!', 'Jonas (überrascht): Oh, wirklich?', 'Lena: Ja.',
    'Jonas [wütend]: Hm.', 'Lena [ernst]: Das ist schwierig.', 'Jonas [ruhig]: Gut.'].join('\n');
  const z = leseSkript(text, ['Lena', 'Jonas']).zeilen;
  assert.deepEqual(z.map((x) => x.gefuehl), ['lachend', 'ueberrascht', 'neutral', 'neutral', 'ernst', 'ruhig']);
  assert.equal(z[0].text, 'Haha, ja genau!');
  assert.equal(gefuehl('Schmunzelnd'), 'schmunzelnd');
});

test('English terms get their spoken form, German words stay untouched', () => {
  const zeilen = [{ sprecher: 'Lena', text: 'Der «Deep State» und «Area 51» – und Mut.' }, { sprecher: 'Jonas', text: 'Ja.' }];
  assert.deepEqual(englischeBegriffe(zeilen), ['Deep State', 'Area 51']);
  const karte = leseAussprache('{"Deep State": "Diep Steit", "Area 51": "Äria fifti-wan", "Mut": "x"}', ['Deep State', 'Area 51']);
  assert.deepEqual(karte, { 'Deep State': 'Diep Steit', 'Area 51': 'Äria fifti-wan' });
  const neu = mitAussprache(zeilen, karte);
  assert.deepEqual(neu[0].aussprache, karte);
  assert.equal(neu[1].aussprache, undefined);
  assert.equal(leseAussprache('{"Deep State": "<script>"}', ['Deep State']), null);
});
