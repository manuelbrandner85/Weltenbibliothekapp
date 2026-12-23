import test from 'node:test';
import assert from 'node:assert/strict';

import { kanalSeite, lies, listenSeite, seiteFuer, startSeite, startZiel, themaSeite } from './src/routes/telegram_stoebern.js';

const R = (kanal, msg_id, titel, themen, art) => ({ kanal, msg_id, titel, themen, art });
const ROWS = [
  R('weltenbibliothek', 1, 'Zeta Reticuli', ['Kosmos'], 'video'),
  R('weltenbibliothek', 2, 'Atlantis <neu>', ['Hochkulturen', 'Kosmos'], 'pdf'),
  R('weltenbibliothek', 3, 'Ägypten', ['Hochkulturen'], 'video'),
  R('weltenbibliothek', 4, 'Ohne alles', [], 'text'),
  R('weltenbibliothekpdf', 5, 'Mondbuch', ['Kosmos'], 'pdf'),
  ...Array.from({ length: 25 }, (_, i) => R('ArchivWeltenBibliothek', 100 + i, `Film ${String(i).padStart(2, '0')}`, ['Macht'], 'video')),
];
const alleKnoepfe = (s) => s.keyboard.flat();

test('callback data is parsed strictly', () => {
  assert.deepEqual(lies('s'), { art: 's' });
  assert.deepEqual(lies('k:9'), { art: 'k', ki: 9 });
  assert.deepEqual(lies('t:0:12'), { art: 't', ki: 0, ti: 12 });
  assert.deepEqual(lies('a:0:7:9:3'), { art: 'a', ki: 0, ti: 7, ai: 9, seite: 3 });
  for (const bad of ['', 'k:7', 'k:42', 't:0:14', 'a:0:0:5:0', 'x:1', 'k:1; drop', 'a:0:0:0']) assert.equal(lies(bad), null, bad);
});

test('every button carries valid, short callback data', () => {
  const seiten = [startSeite(), kanalSeite(ROWS, 0), kanalSeite(ROWS, 9), themaSeite(ROWS, 0, 3), listenSeite(ROWS, 1, 10, 9, 0)];
  for (const s of seiten) {
    for (const b of alleKnoepfe(s)) {
      assert.ok(Buffer.byteLength(b.callback_data) <= 64);
      assert.notEqual(lies(b.callback_data), null, b.callback_data);
    }
  }
});

test('a channel page counts its topics and offers posts without a topic', () => {
  const s = kanalSeite(ROWS, 0);
  const t = alleKnoepfe(s).map((b) => b.text);
  assert.ok(t.includes('🔱 Hochkulturen · 2'));
  assert.ok(t.includes('🟢 Kosmos · 2'));
  assert.ok(t.includes('📚 Ohne Thema · 1'));
  assert.ok(!t.some((x) => x.includes('Macht')));
});

test('a topic page splits by kind, a single kind goes straight to the list', () => {
  const s = themaSeite(ROWS, 0, 3); // Hochkulturen: one video, one pdf
  const t = alleKnoepfe(s).map((b) => b.text);
  assert.ok(t.includes('🎥 Videos · 1') && t.includes('📕 Bücher · 1'));
  assert.match(themaSeite(ROWS, 1, 10).text, /Seite 1 von 3/);
});

test('lists are A–Z, escaped, linked and paged by ten', () => {
  const s = listenSeite(ROWS, 0, 13, 9, 0);
  const order = [...s.text.matchAll(/>([^<]+)<\/a>/g)].map((m) => m[1]);
  assert.deepEqual(order, ['Ägypten', 'Atlantis &lt;neu&gt;', 'Ohne alles', 'Zeta Reticuli']);
  assert.match(s.text, /href="https:\/\/t\.me\/weltenbibliothek\/3"/);
  const p3 = listenSeite(ROWS, 1, 10, 0, 2);
  assert.equal([...p3.text.matchAll(/<a /g)].length, 5);
  assert.match(p3.text, /Seite 3 von 3/);
  assert.match(listenSeite(ROWS, 1, 10, 0, 99).text, /Seite 3 von 3/);
});

test('all channels together name the channel of every hit', () => {
  assert.match(listenSeite(ROWS, 9, 8, 9, 0).text, /Mondbuch<\/a> · <i>📕 PDF-Bücher<\/i>/);
});

test('start payloads open a channel, anything else the start page', () => {
  assert.deepEqual(startZiel('k2'), { art: 'k', ki: 2 });
  assert.deepEqual(startZiel('k8'), { art: 's' });
  assert.deepEqual(startZiel('menu'), { art: 's' });
  assert.match(seiteFuer({ art: 's' }, ROWS).text, /Stöbern/);
});
