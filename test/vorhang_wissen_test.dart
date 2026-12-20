// Data and logic of "Geheime Schriften", "Selbst durchschauen", the protocols
// and the originals of the secret societies.

import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/app_tricks.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/gemaelde.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/geheimbund_originale.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/geheimschriften.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/handbuecher.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/handschriften.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/original_eintrag.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/protokolle.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/schriften.dart';
import 'package:weltenbibliothek/services/vorhang/geheimschrift.dart';
import 'package:weltenbibliothek/services/vorhang/schwellentest.dart';

void _adresse(String url, String wo) {
  final u = Uri.tryParse(url);
  expect(u?.scheme, 'https', reason: '$wo: $url');
  expect(u!.host, contains('.'), reason: '$wo: $url');
  expect(url, isNot(contains(' ')), reason: '$wo: $url');
}

void _bild(String bild, String wo) {
  if (bild.startsWith('https://')) return _adresse(bild, wo);
  final f = File('pages_extra/$bild');
  expect(f.existsSync(), isTrue, reason: '$wo: $bild');
  expect(f.lengthSync(), lessThanOrEqualTo(200 * 1024), reason: bild);
}

void main() {
  final regale = <String, List<OriginalEintrag>>{
    'Schriften': schriften,
    'Handschriften': handschriften,
    'Handbücher': handbuecher,
    'Protokolle': protokolle,
    'Geheimbünde': geheimbundOriginale,
  };

  group('Originale', () {
    for (final r in regale.entries) {
      test(r.key, () {
        expect(r.value.map((e) => e.id).toSet(), hasLength(r.value.length));
        for (final e in r.value) {
          final wo = '${r.key}/${e.id}';
          expect(e.titel, isNotEmpty, reason: wo);
          expect(e.kurz.length, lessThan(90), reason: wo);
          expect(e.belegt.length, greaterThan(80), reason: wo);
          expect(e.quellen, isNotEmpty, reason: wo);
          // Still protected in Germany: explained and linked, not shown.
          if (e.id != 'bernays') expect(e.werke, isNotEmpty, reason: wo);
          expect(e.punkte.isEmpty, e.punkteTitel.isEmpty, reason: wo);
          _bild(e.bild, wo);
          for (final (name, url) in e.quellen) {
            expect(name, isNotEmpty, reason: wo);
            _adresse(url, wo);
          }
          for (final w in e.werke) {
            expect(w.herkunft, isNotEmpty, reason: wo);
            _adresse(w.url, wo);
            expect(w.manifest.isEmpty, w.seiten.isNotEmpty, reason: wo);
            if (w.manifest.isNotEmpty) _adresse(w.manifest, wo);
            for (final s in w.seiten) {
              _bild(
                  s.bild.replaceFirst(
                      'https://weltenbibliothek-web.pages.dev/', ''),
                  wo);
            }
            for (final k in w.erklaerungen.keys) {
              expect(k, greaterThanOrEqualTo(0), reason: wo);
              if (w.seiten.isNotEmpty) {
                expect(k, lessThan(w.seiten.length), reason: wo);
              }
              expect(w.erklaerungen[k]!.trim(), isNotEmpty, reason: wo);
            }
          }
        }
      });
    }

    test('Umfang wie geplant', () {
      expect(handschriften.length, greaterThanOrEqualTo(12));
      expect(
          handschriften.where((e) => e.werke.any((w) => w.manifest.isNotEmpty)),
          hasLength(greaterThanOrEqualTo(12)));
      expect(schriften.map((e) => e.id),
          containsAll(['voynich', 'linear_a', 'rongorongo', 'kryptos']));
      expect(handbuecher.every((e) => e.punkte.length >= 3), isTrue);
    });
  });

  test('Tricks in Apps: Auflösung, Abwehr und Recht mit Quelle', () {
    expect(appTricks.map((t) => t.id).toSet(),
        {'cookies', 'countdown', 'abmelden', 'schuldgefuehl', 'endlos'});
    for (final t in appTricks) {
      for (final text in [t.auftrag, t.trick, t.abwehr, t.recht]) {
        expect(text.length, greaterThan(20), reason: t.id);
      }
      expect(t.quellen, isNotEmpty, reason: t.id);
      for (final (_, url) in t.quellen) {
        _adresse(url, t.id);
      }
    }
    expect(endlosBeitraege.toSet(), hasLength(endlosBeitraege.length));
  });

  group('Gemälde', () {
    test('Bilder, Bereiche und Quellen', () {
      expect(gemaelde.length, greaterThanOrEqualTo(10));
      expect(gemaelde.map((g) => g.id).toSet(), hasLength(gemaelde.length));
      for (final g in gemaelde) {
        _bild(g.bild, g.id);
        _adresse(g.gross, g.id);
        _adresse(g.seite, g.id);
        expect(g.funde.length, greaterThanOrEqualTo(4), reason: g.id);
        expect(g.quellen, isNotEmpty, reason: g.id);
        for (final f in g.funde) {
          final wo = '${g.id}/${f.titel}';
          expect(f.links, inInclusiveRange(0, f.rechts), reason: wo);
          expect(f.oben, inInclusiveRange(0, f.unten), reason: wo);
          expect(f.rechts, lessThanOrEqualTo(1), reason: wo);
          expect(f.unten, lessThanOrEqualTo(1), reason: wo);
          expect(f.tipp, isNotEmpty, reason: wo);
          expect(f.text, isNotEmpty, reason: wo);
          expect(f.trifft((f.links + f.rechts) / 2, (f.oben + f.unten) / 2),
              isTrue,
              reason: wo);
        }
      }
    });

    test('daneben ist daneben', () {
      const f = GemaeldeFund('a', 'b', 'c', .2, .2, .4, .4);
      expect(f.trifft(.3, .3), isTrue);
      expect(f.trifft(.195, .3), isTrue, reason: 'etwas Spielraum');
      expect(f.trifft(.15, .3), isFalse);
      expect(f.trifft(.3, .5), isFalse);
    });
  });

  group('Geheimschriften', () {
    test('alle Verfahren sind beschrieben', () {
      expect(
          geheimschriften.map((g) => g.art).toSet(), Verfahren.values.toSet());
      for (final g in geheimschriften) {
        if (g.bild.isNotEmpty) {
          _bild(g.bild, g.titel);
          expect(g.bildHerkunft, isNotEmpty);
        }
        for (final (_, url) in g.quellen) {
          _adresse(url, g.titel);
        }
      }
    });

    test('Umlaute und Zeichen', () {
      expect(inGrossbuchstaben('Größe, Äpfel & Übel!'),
          'GROESSE, AEPFEL & UEBEL!');
      expect(inGrossbuchstaben('STRAẞE'), 'STRASSE');
      expect(nurBuchstaben('Café 12 ñandú'), 'CAFENANDU');
      expect(nurBuchstaben(''), '');
    });

    test('Cäsar hin und zurück', () {
      expect(caesar('Xyz abc', 3), 'ABC DEF');
      expect(caesar(caesar('Schöne Grüße', 7), -7), 'SCHOENE GRUESSE');
      expect(caesar('ABC', 26), 'ABC');
      const text = 'Wir treffen uns heute Abend an der alten Mühle am Fluss '
          'und bringen das Buch mit';
      for (final n in [1, 3, 13, 25]) {
        expect(errateCaesar(caesar(text, n)), n);
      }
      expect(errateCaesar(''), 0);
    });

    test('Vigenere hin und zurück', () {
      expect(vigenere('ATTACKATDAWN', 'LEMON'), 'LXFOPVEFRNHR');
      expect(vigenere('LXFOPVEFRNHR', 'LEMON', zurueck: true), 'ATTACKATDAWN');
      expect(
          vigenere(vigenere('Für Änne: süß!', 'schlüssel'), 'schlüssel',
              zurueck: true),
          'FUER AENNE: SUESS!');
      expect(vigenere('Text', '123'), 'TEXT', reason: 'ohne Schlüssel');
    });

    test('Kryptos Teil 1 geht auf', () {
      expect(schluesselAlphabet(kryptosAlphabet), 'KRYPTOSABCDEFGHIJLMNQUVWXZ');
      expect(
          vigenere(kryptos1, kryptosSchluessel,
              zurueck: true, reihe: schluesselAlphabet(kryptosAlphabet)),
          'BETWEENSUBTLESHADINGANDTHEABSENCEOFLIGHTLIESTHENUANCEOFIQLUSION');
      expect(kryptos4.length, 97);
      for (final (platz, wort) in kryptos4Hinweise) {
        expect(platz, greaterThan(0));
        expect(platz + wort.length - 1, lessThanOrEqualTo(97));
      }
    });

    test('Beale: die Zahlen führen über die Wörter zum Anfang', () {
      final woerter = bealeText.split(' ');
      expect(bealeZahlen, hasLength(bealeLoesung.length));
      var pruefbar = 0;
      for (var i = 0; i < bealeZahlen.length; i++) {
        // Only the beginning of the Declaration is in the app.
        if (bealeZahlen[i] > woerter.length) continue;
        pruefbar++;
        expect(woerter[bealeZahlen[i] - 1][0].toUpperCase(), bealeLoesung[i]);
      }
      expect(pruefbar, 23);
    });

    test('Skytale', () {
      expect(skytale('WIRSINDENTDECKT', 3), hasLength(15));
      for (final n in [2, 3, 5, 7, 10]) {
        final zurueck = skytaleZurueck(skytale('Hilfe für Köln', n), n);
        expect(zurueck, startsWith('HILFEFUERKOELN'));
        expect(zurueck.replaceFirst('HILFEFUERKOELN', ''), matches(r'^X*$'));
      }
      expect(skytale('', 4), '');
      expect(skytaleZurueck('ABC', 1), 'ABC');
    });

    test('Polybios', () {
      expect(polybios('H'), '23');
      expect(polybios('Ja gut'), '24 11 / 22 45 44');
      expect(polybiosZurueck(polybios('Schöne Grüße')), 'SCHOENE GRUESSE');
      expect(polybiosZurueck('99 x'), '');
    });

    test('Freimaurer-Zeichen sind alle verschieden', () {
      final zeichen = {
        for (final c in alphabet.split(''))
          '${freimaurerZeichen(c)!.feld}'
              '${freimaurerZeichen(c)!.kreuz}${freimaurerZeichen(c)!.punkt}',
      };
      expect(zeichen, hasLength(26));
      expect(freimaurerZeichen('3'), isNull);
    });

    test('Enigma rechnet wie das Original', () {
      expect(Enigma('AAA').schreibe('AAAAA'), 'BDZGO');
      const text = 'Grüße aus München';
      final geheim = Enigma('XQV').schreibe(text);
      expect(Enigma('XQV').schreibe(geheim), 'GRUESSEAUSMUENCHEN');
      // A letter never becomes itself.
      final lang = 'A' * 200;
      expect(Enigma('AAA').schreibe(lang), isNot(contains('A')));
      // The middle rotor takes the left one along (double step).
      final e = Enigma('ADU')..schreibe('AAA');
      expect(e.stellung, 'BFX');
      expect(Enigma('AAA').weg('A'), hasLength(8));
    });

    test('Zählen', () {
      expect(haeufigkeit('Anna'), [('A', 2), ('N', 2)]);
      expect(koinzidenz('AAAA'), 1);
      expect(koinzidenz('A'), 0);
    });
  });

  group('Schwellentest', () {
    test('Plan: zehn schwere und fünf leichte', () {
      for (var seed = 0; seed < 20; seed++) {
        final plan = schwellenPlan(Random(seed));
        expect(plan.where((v) => !v.leicht), hasLength(10));
        expect(plan.where((v) => v.leicht), hasLength(5));
        expect(plan.every((v) => v.loesung < schwellenAntworten), isTrue);
      }
      expect(schwellenWoerter, hasLength(schwellenAntworten));
      expect(schwellenFormen, hasLength(schwellenAntworten));
    });

    test('Zufall wird richtig gerechnet', () {
      expect(trefferDurchZufall(0, 10), 1);
      expect(trefferDurchZufall(11, 10), 0);
      expect(trefferDurchZufall(1, 1), closeTo(.25, 1e-12));
      // Binomial with n = 10 and p = 1/4.
      expect(trefferDurchZufall(6, 10), closeTo(.0197, 1e-4));
      expect(trefferDurchZufall(5, 10), closeTo(.0781, 1e-4));
    });

    test('Auswertung trennt bemerkt und unbemerkt', () {
      final plan = [
        for (var i = 0; i < 15; i++)
          SchwellenVersuch(loesung: 1, form: false, leicht: i >= 10)
            ..antwort = i.isEven ? 1 : 2
            ..bemerkt = i < 4
            ..gezeigt = const Duration(milliseconds: 17),
      ];
      final e = SchwellenErgebnis(plan);
      expect(e.schwer, hasLength(10));
      expect(e.trefferSchwer, 5);
      expect(e.unbemerkt, hasLength(6));
      expect(e.trefferUnbemerkt, 3);
      expect(e.trefferLeicht, 3);
      expect(e.brauchbar, isTrue);
      expect(e.mittlereDauer, closeTo(17, 1e-9));
      expect(SchwellenErgebnis(const []).brauchbar, isFalse);
    });
  });
}
