// Weltenbibliothek 7.0, items 28-30 and 32-37: the logic of the knowledge
// rooms (index, trail tree, mentor memory, symbol ages, picture credits,
// publisher lookup) and the integrity of their data.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/buecher/buch_katalog.dart';
import 'package:weltenbibliothek/data/symbole/symbol_lexikon.dart';
import 'package:weltenbibliothek/data/symbole/symbol_modell.dart';
import 'package:weltenbibliothek/data/ursprung/alte_texte.dart';
import 'package:weltenbibliothek/data/wissensraum/epochen.dart';
import 'package:weltenbibliothek/data/wissensraum/weltbibliothek_spirituell.dart';
import 'package:weltenbibliothek/screens/wissensraum/geschichtsbuch_screen.dart';
import 'package:weltenbibliothek/screens/wissensraum/wr_raeume.dart';
import 'package:weltenbibliothek/services/app_suche/app_suche.dart';
import 'package:weltenbibliothek/services/wissensraum/kb_spurbaum.dart';
import 'package:weltenbibliothek/services/wissensraum/mentor_weg.dart';
import 'package:weltenbibliothek/services/wissensraum/original_bild.dart';
import 'package:weltenbibliothek/services/wissensraum/symbol_dna.dart';
import 'package:weltenbibliothek/services/wissensraum/wahrheitslabor.dart';
import 'package:weltenbibliothek/services/wissensraum/welten_index.dart';
import 'package:weltenbibliothek/services/wissensraum/wissensraum_suche.dart';

SuchTreffer _t(String id, String titel, String welt, [String worte = '']) =>
    SuchTreffer(
      id: id,
      titel: titel,
      untertitel: '',
      welt: welt,
      worte: worte,
      oeffnen: (_) {},
    );

AppSuche _suche() => AppSuche([
      LokaleQuelle(
        id: 'test',
        name: 'Test',
        icon: Icons.search,
        eintraege: () => [
          _t('a', 'Pyramiden von Gizeh', 'materie',
              'Grabmal Pharao Cheops Kalkstein'),
          _t('b', 'Pyramidentexte', 'ursprung',
              'Sprueche Pharao Unas Grabkammer Kalkstein'),
          _t('c', 'Energie der Pyramiden', 'energie',
              'Pyramidenform Meditation Cheops'),
          _t('d', 'Freimaurer und Pyramide', 'vorhang',
              'Dollarschein Auge Pyramide Cheops'),
          _t('e', 'Meditation im Alltag', 'energie', 'Atmung Ruhe Achtsamkeit'),
          _t('f', 'Mondlandung', 'materie', 'Apollo Raumfahrt Armstrong'),
          _t('g', 'Ohne Welt', '', 'Pyramiden Cheops'),
        ],
      ),
    ]);

const _verifiziertGutenberg = {
  3283, 2526, 2388, 15474, 2017, 35185, 216, 59709, 3330, 10056, 14368, //
  1653, 2800, 7440, 16955, 61724, 45159, 18947, 69566, 11000, 56550, 46038,
  14209, 12894,
};

void main() {
  group('Vier Welten und Universum (28, 29)', () {
    final index = WeltenIndex.aus(_suche());

    test('only entries of the four worlds are indexed', () {
      expect(index.eintraege.map((e) => e.treffer.id), isNot(contains('g')));
      expect(index.eintraege, hasLength(6));
      expect(index.eintrag('test/a')?.treffer.titel, 'Pyramiden von Gizeh');
    });

    test('neighbours reach into other worlds and name shared words', () {
      final a = index.eintrag('test/a')!;
      final n = index.nachbarn(a);
      expect(n, isNotEmpty);
      expect(n.map((x) => x.eintrag.treffer.id), containsAll(['b', 'c']));
      // One shared word outside the title is not enough for a link.
      expect(n.map((x) => x.eintrag.treffer.id), isNot(contains('d')));
      expect(n.every((x) => x.eintrag.treffer.id != 'a'), isTrue);
      expect(n.every((x) => x.gemeinsam.isNotEmpty), isTrue);
      // Unrelated entries are not linked.
      expect(n.map((x) => x.eintrag.treffer.id), isNot(contains('f')));
    });

    test('a topic splits into worlds with bridges between them', () {
      final welten = index.nachWelten('Pyramiden');
      expect(welten.keys, ['materie', 'energie', 'vorhang', 'ursprung']);
      expect(welten['materie']!.map((e) => e.treffer.id), contains('a'));
      final b = index.bruecken(welten, thema: 'Pyramiden');
      expect(b.map((x) => x.wort), contains('cheops'));
      expect(b.firstWhere((x) => x.wort == 'cheops').welten.length,
          greaterThanOrEqualTo(2));
      expect(index.anzeige('cheops'), 'Cheops');
    });

    test('unknown topics find nothing', () {
      expect(index.zuThema('Quantenschaum'), isEmpty);
    });
  });

  group('Kaninchenbau-Spurbaum (30)', () {
    test('going back and digging elsewhere keeps both branches', () {
      final s = KbSpur.neu('BlackRock', jetzt: DateTime(2026, 12, 19));
      s.oeffne('Larry Fink', grund: 'KI-Pfad: Person');
      s.oeffne('Davos');
      s.zurueck();
      s.zurueck();
      s.oeffne('Vanguard', grund: 'Verwandtes Thema');
      expect(s.knoten, hasLength(4));
      expect(s.aeste, 2);
      expect(s.pfad(s.aktiv).map((k) => k.thema), ['BlackRock', 'Vanguard']);
      // A topic on the way back is reached again, not added.
      s.oeffne('blackrock');
      expect(s.knoten, hasLength(4));
      expect(s.aktuell.thema, 'BlackRock');
      // Opening a branch tried before goes there again.
      s.oeffne('Larry Fink');
      expect(s.knoten, hasLength(4));
      expect(
          s.kinder(s.start.id).map((k) => k.thema), ['Larry Fink', 'Vanguard']);
    });

    test('sources: web pages only, no duplicates, limited', () {
      final q = quellenListe([
        const SpurQuelle('A', 'https://a.example/1'),
        const SpurQuelle('A doppelt', 'https://a.example/1'),
        const SpurQuelle('Skript', 'javascript:alert(1)'),
        const SpurQuelle('', 'http://b.example/x'),
        for (var i = 0; i < 20; i++) SpurQuelle('n$i', 'https://c.example/$i'),
      ]);
      expect(q.first.url, 'https://a.example/1');
      expect(q.where((x) => x.url == 'https://a.example/1'), hasLength(1));
      expect(q.any((x) => x.url.startsWith('javascript')), isFalse);
      expect(q[1].titel, 'b.example');
      expect(q, hasLength(12));
    });

    test('a trail survives saving and loading, notes and sources included',
        () async {
      SharedPreferences.setMockInitialValues({});
      final s = KbSpur.neu('MK Ultra');
      final k = s.oeffne('CIA', grund: 'Aus dem Netzwerk');
      k.quellen = [
        const SpurQuelle('Akte', 'https://www.cia.gov/readingroom/')
      ];
      k.notiz = 'Freigegebene Akten von 1977';
      expect(await KbSpurSpeicher.sichern(s), isTrue);
      final alle = await KbSpurSpeicher.alle();
      expect(alle, hasLength(1));
      final l = alle.first;
      expect(l.titel, 'MK Ultra');
      expect(l.aktuell.thema, 'CIA');
      expect(l.aktuell.quellen.single.url, 'https://www.cia.gov/readingroom/');
      expect(l.aktuell.notiz, 'Freigegebene Akten von 1977');
      expect(l.alsText(),
          contains('Quelle: Akte https://www.cia.gov/readingroom/'));
      await KbSpurSpeicher.loeschen(l.id);
      expect(await KbSpurSpeicher.alle(), isEmpty);
    });

    test('a single step is not worth a trail', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await KbSpurSpeicher.sichern(KbSpur.neu('Nur eins')), isFalse);
    });

    test('broken stored data is ignored', () {
      expect(KbSpur.fromJson({'knoten': 'kaputt'}), isNull);
      expect(
          SpurQuelle.fromJson({'t': 'x', 'u': 'file:///etc/passwd'}), isNull);
    });
  });

  group('Mentor-Gedaechtnis (32)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      MentorWeg.zuruecksetzen();
    });

    test('remembers newest first without doubles and with a limit', () async {
      for (var i = 0; i < MentorWeg.grenze + 5; i++) {
        await MentorWeg.merken(welt: 'materie', titel: 'Seite $i');
      }
      await MentorWeg.merken(
          welt: 'ursprung', titel: 'Seite 3', art: 'gefragt');
      final l = MentorWeg.schritte.value;
      expect(l, hasLength(MentorWeg.grenze));
      expect(l.first.titel, 'Seite 3');
      expect(l.first.art, 'gefragt');
      expect(l.where((s) => s.titel == 'Seite 3'), hasLength(1));
      expect(MentorWeg.fuerMentor(), hasLength(8));
    });

    test('steps can be deleted and the memory switched off', () async {
      await MentorWeg.merken(welt: 'vorhang', titel: 'Symbol-Lexikon: Auge');
      await MentorWeg.merken(welt: 'mars', titel: 'Unbekannte Welt');
      expect(MentorWeg.schritte.value.first.welt, '');
      await MentorWeg.entfernen(MentorWeg.schritte.value.first);
      expect(MentorWeg.schritte.value.map((s) => s.titel),
          ['Symbol-Lexikon: Auge']);
      await MentorWeg.setzeAn(false);
      expect(MentorWeg.schritte.value, isEmpty);
      await MentorWeg.merken(welt: 'vorhang', titel: 'Wird nicht gemerkt');
      expect(MentorWeg.schritte.value, isEmpty);
      expect(MentorWeg.fuerMentor(), isEmpty);
    });

    test('texts are cleaned and shortened', () {
      expect(wegText('  Zwei\nZeilen\t '), 'Zwei Zeilen');
      expect(wegText('x' * 200).length, 80);
    });
  });

  group('Geschichtsbuch und Archiv (33, 34)', () {
    test('the ages follow each other without gaps', () {
      for (var i = 1; i < epochen.length; i++) {
        expect(epochen[i].von, epochen[i - 1].bis, reason: epochen[i].id);
      }
      expect(epochen.map((e) => e.id).toSet(), hasLength(epochen.length));
    });

    test('every station lies in its age and names an article', () {
      for (final e in epochen) {
        for (final s in e.stationen) {
          expect(e.enthaelt(s.jahr.toDouble()), isTrue, reason: s.titel);
          expect(s.artikel.trim(), isNotEmpty);
          expect(s.text.length, greaterThan(40), reason: s.titel);
        }
        expect(kapitelZeilen(e), isNotEmpty, reason: e.id);
      }
    });

    test('chapters are in time order and reuse the Ursprung timeline', () {
      final z = kapitelZeilen(epocheMitId('jungsteinzeit')!);
      expect(z.any((x) => x.eintrag?.id == 'goebekli-tepe'), isTrue);
      for (var i = 1; i < z.length; i++) {
        expect(z[i].jahr, greaterThanOrEqualTo(z[i - 1].jahr));
      }
      final alle = [for (final e in epochen) ...zeitleisteIn(e)];
      expect(alle.every((x) => x.jahr < 9000), isTrue);
      expect(epocheFuer(-44).id, 'antike');
      expect(epocheFuer(1989).id, 'gegenwart');
    });

    test('file names come from plain and scaled Commons addresses', () {
      expect(
          dateiAusUrl('https://upload.wikimedia.org/wikipedia/commons/9/9f/'
              'Codex_Manesse_127r.jpg?utm_source=x'),
          'Codex_Manesse_127r.jpg');
      expect(
          dateiAusUrl('https://upload.wikimedia.org/wikipedia/commons/thumb/'
              '9/9f/Caf%C3%A9.jpg/330px-Caf%C3%A9.jpg'),
          'Café.jpg');
      expect(dateiAusUrl('https://example.com/a.jpg'), isNull);
    });

    test('credits are plain text and public domain is recognised', () {
      expect(
          ohneHtml('<div class="fn value">\nGodescalc</div>'
              '<span style="display: none;">Q123</span>'),
          'Godescalc');
      final b = bilderAusAntwort({
        'query': {
          'pages': {
            '2': {
              'index': 2,
              'title': 'File:Zwei.jpg',
              'imageinfo': [
                {
                  'thumburl': 'https://upload.wikimedia.org/zwei.jpg',
                  'descriptionurl':
                      'https://commons.wikimedia.org/wiki/File:Zwei.jpg',
                  'extmetadata': {
                    'Artist': {'value': '<a href="x">Unbekannt</a>'},
                    'LicenseShortName': {'value': 'CC BY-SA 4.0'},
                  },
                }
              ],
            },
            '1': {
              'index': 1,
              'title': 'File:Eins.jpg',
              'imageinfo': [
                {
                  'thumburl': 'https://upload.wikimedia.org/eins.jpg',
                  'extmetadata': {
                    'LicenseShortName': {'value': 'Public domain'},
                    'DateTimeOriginal': {'value': 'circa 1440'},
                  },
                }
              ],
            },
            '3': {'index': 3, 'title': 'File:Ohne.jpg'},
          },
        },
      });
      expect(b.map((x) => x.datei), ['Eins.jpg', 'Zwei.jpg']);
      expect(b.first.gemeinfrei, isTrue);
      expect(b.first.titel, 'Eins');
      expect(b.first.nachweis, contains('circa 1440'));
      expect(b.last.gemeinfrei, isFalse);
      expect(b.last.urheber, 'Unbekannt');
      expect(bilderAusAntwort('kaputt'), isEmpty);
    });
  });

  group('Symbol-DNA (35)', () {
    test('ages are read from the origin texts', () {
      int? j(String s) => alterAus(s)?.jahr;
      expect(j('Altes Ägypten, seit etwa 3000 v. Chr.'), -3000);
      expect(
          j('Ägypten, Große Sphinx von Gizeh, 26. Jahrhundert v. Chr.'), -2550);
      expect(j('Westeuropa, 12. Jahrhundert'), 1150);
      expect(j('Kongo, etwa 20.000 Jahre alt'), -18000);
      expect(j('Mesopotamien, 3. Jahrtausend v. Chr.'), -2500);
      expect(
          j('Altes Ägypten, Amulette seit dem späten 3. Jahrtausend v. Chr.'),
          -2200);
      expect(j('Japan, Shogune der Edo-Zeit, 1603 bis 1868'), 1603);
      expect(j('Griechische Planetenzeichen der Spätantike'), 400);
      expect(alterAus('Griechische Planetenzeichen der Spätantike')!.genau,
          isFalse);
      expect(j('Ghana, Akan'), isNull);
      expect(const SymbolAlter(-3000, true).text, 'um 3000 v. Chr.');
      expect(const SymbolAlter(-18000, true).text, 'um 18.000 v. Chr.');
    });

    test('a family follows links both ways, oldest member is the root', () {
      const a = Symbolzeichen(
          id: 'a',
          name: 'Kreuz',
          gruppe: 'g',
          kultur: SymbolKultur.christentum,
          herkunft: 'Christentum, seit dem 4. Jahrhundert',
          bedeutung: 'Glaube',
          aehnlich: ['b']);
      const b = Symbolzeichen(
          id: 'b',
          name: 'Anch',
          gruppe: 'g',
          kultur: SymbolKultur.aegypten,
          herkunft: 'Altes Ägypten, seit etwa 3000 v. Chr.',
          bedeutung: 'Leben');
      const c = Symbolzeichen(
          id: 'c',
          name: 'Sonnenrad',
          gruppe: 'g',
          kultur: SymbolKultur.nordeuropa,
          herkunft: 'Bronzezeit',
          bedeutung: 'Sonne',
          aehnlich: ['a']);
      const d = Symbolzeichen(
          id: 'd',
          name: 'Fremd',
          gruppe: 'g',
          kultur: SymbolKultur.china,
          herkunft: 'China',
          bedeutung: 'x');
      final dna = SymbolDna.von(b, lexikon: const [a, b, c, d]);
      expect(dna.glieder.map((g) => g.symbol.id), ['b', 'a', 'c']);
      expect(dna.glieder[2].ueber?.id, 'a');
      expect(dna.wurzel?.symbol.id, 'b');
      expect(dna.zeitlinie.map((g) => g.symbol.id), ['b', 'c', 'a']);
      expect(dna.kulturen.keys.first, SymbolKultur.aegypten);
    });

    test('works on the real lexicon', () {
      final mit = alleSymbole.firstWhere((s) =>
          s.aehnlich.any((id) => id != s.id && symbolNachId(id) != null));
      final dna = SymbolDna.von(mit);
      expect(dna.glieder.first.symbol.id, mit.id);
      expect(dna.glieder.length, greaterThan(1));
      expect(dna.glieder.length, lessThanOrEqualTo(24));
    });
  });

  group('Wahrheitslabor (36)', () {
    test('hosts are recognised and cleaned', () {
      expect(hostAus('https://www.Spiegel.de/politik/a-1.html'), 'spiegel.de');
      expect(hostAus('tagesschau.de/inland'), 'tagesschau.de');
      expect(hostAus('Der Spiegel'), isNull);
      expect(hostAus('ftp://x.example'), isNull);
      expect(hostAus('javascript:alert(1)'), isNull);
    });

    test('the query only contains the cleaned host', () {
      final q = sparqlFuerHost('https://www.spiegel.de/x');
      expect(q, contains('<https://www.spiegel.de/>'));
      expect(q, contains('<http://spiegel.de>'));
      expect(q, contains('wdt:P856'));
      expect(() => sparqlFuerHost('a> } DELETE {'), throwsArgumentError);
    });

    test('rows of one publisher are merged with all owners', () {
      Map<String, Object> zeile(String owner) => {
            'item': {'value': 'http://www.wikidata.org/entity/Q1'},
            'itemLabel': {'value': 'Beispiel-Zeitung'},
            'itemDescription': {'value': 'Tageszeitung'},
            'countryLabel': {'value': 'Deutschland'},
            'inception': {'value': '1947-01-01T00:00:00Z'},
            'ownerLabel': {'value': owner},
          };
      final h = herausgeberAusSparql({
        'results': {
          'bindings': [zeile('Verlag A'), zeile('Verlag B'), zeile('Q999')],
        },
      });
      expect(h, hasLength(1));
      expect(h.single.eigentuemer, ['Verlag A', 'Verlag B']);
      expect(h.single.gegruendet, '1947');
      expect(h.single.seite, 'https://www.wikidata.org/wiki/Q1');
      expect(
          herausgeberAusSuche({
            'search': [
              {'id': 'Q2', 'label': 'Name', 'description': 'Person'},
              {'id': 'kaputt'},
            ],
          }).map((x) => x.id),
          ['Q2']);
      expect(herausgeberAusSparql(null), isEmpty);
    });
  });

  group('Spirituelle Weltbibliothek (37)', () {
    test('every work points to exactly one real copy', () {
      final ids = <String>{};
      for (final t in spirituelleTraditionen) {
        expect(ids.add(t.id), isTrue, reason: t.id);
        expect(t.werke, isNotEmpty);
        expect(t.einfuehrung.length, greaterThan(60));
        expect(t.achtung, isNotEmpty);
        for (final w in t.werke) {
          final ziele = [w.buch, w.alt, w.nr, w.url].where((x) => x != null);
          expect(ziele, hasLength(1), reason: w.titel);
          if (w.buch != null)
            expect(buchMitId(w.buch!), isNotNull, reason: w.buch);
          if (w.alt != null)
            expect(altesWerk(w.alt!), isNotNull, reason: w.alt);
          if (w.nr != null) {
            expect(_verifiziertGutenberg, contains(w.nr), reason: w.titel);
            expect(w.sprache, isNotEmpty);
          }
          if (w.url != null) expect(w.url, startsWith('https://'));
        }
      }
      expect(traditionMitId('islam')?.achtung, contains('arabische'));
      expect(traditionMitId('hermetik')?.achtung, contains('1908'));
    });
  });

  group('Raeume in der Suche', () {
    test('all rooms and their pages can be found, ids are unique', () {
      final t = wissensraumTreffer();
      final ids = t.map((x) => x.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
      expect(ids.where((i) => i.startsWith('raum/')),
          hasLength(wissensRaeume.length));
      expect(ids, contains('kapitel/antike'));
      expect(ids, contains('tradition/buddhismus'));
      expect(raeumeFuer('energie').first.welten, contains('energie'));
    });
  });
}
