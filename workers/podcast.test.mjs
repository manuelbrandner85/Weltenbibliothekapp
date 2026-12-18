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
  assert.match(baueSkriptAnfrage({ ...basis, folge: 1 })[1].content, /typischen Podcast-Intro/);
  const zwei = baueSkriptAnfrage({ ...basis, folge: 2, vorher: { titel: 'Poveglia', zusammenfassung: 'Die Insel.' } })[1].content;
  assert.match(zwei, /Rückblick auf die letzte Folge \("Poveglia"/);
  assert.match(zwei, /etwa 1300 Wörter/);
});

test('speakers: only known names, two to four, fallback to two', () => {
  assert.deepEqual(waehleSprecher(['Paul', 'Lena', 'Paul', 'Xaver']), ['Paul', 'Lena']);
  assert.deepEqual(waehleSprecher(['Mira']), ['Lena', 'Jonas']);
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
