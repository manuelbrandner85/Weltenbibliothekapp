import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/karten_modell.dart';
import 'package:weltenbibliothek/data/karten_touren.dart';
import 'package:weltenbibliothek/services/karten_besuche_service.dart';
import 'package:weltenbibliothek/services/karten_daten_service.dart';
import 'package:weltenbibliothek/widgets/karten/karten_logik.dart';
import 'package:weltenbibliothek/widgets/karten/karten_stile.dart';
import 'package:weltenbibliothek/widgets/karten/karten_welten.dart';

KartenOrt _o(String name, double lat, double lng,
        {int? jahr,
        String founded = '',
        List<String> stichworte = const [],
        List<KartenVerbindung> verbindungen = const []}) =>
    KartenOrt(
      name: name,
      badge: '',
      founded: founded,
      description: 'Text über $name.',
      category: 'x',
      land: '',
      lat: lat,
      lng: lng,
      jahr: jahr,
      stichworte: stichworte,
      verbindungen: verbindungen,
    );

void main() {
  group('Zeit', () {
    test('years are read from the start text', () {
      expect(jahrAusText('Gegründet 1971 in Genf'), 1971);
      expect(jahrAusText('um 2500 v. Chr.'), -2500);
      expect(jahrAusText('vor etwa 11.600 Jahren', heute: 2026), 2026 - 11600);
      expect(jahrAusText('im 12. Jahrhundert'), 1100);
      expect(jahrAusText('ohne Zahl'), isNull);
    });

    test('the time slider keeps only places of the chosen span', () {
      final orte = [
        _o('Alt', 0, 0, jahr: -9600),
        _o('Mitte', 0, 0, jahr: 1200),
        _o('Neu', 0, 0, jahr: 1989),
        _o('Ohne', 0, 0),
      ];
      expect(kartenImZeitraum(orte, 500, 1499).map((o) => o.name), ['Mitte']);
      expect(kartenImZeitraum(orte, -100000, 2100).length, 3);
      expect(
          kartenImZeitraum(orte, 1900, 1999, ohneJahr: true).map((o) => o.name),
          ['Neu', 'Ohne']);
      expect(kartenJahrText(-2500), '2500 v. Chr.');
    });

    test('epochs follow each other without gaps', () {
      for (var i = 1; i < kartenEpochen.length; i++) {
        expect(kartenEpochen[i].von, kartenEpochen[i - 1].bis + 1);
      }
    });
  });

  group('Nähe', () {
    test('distances are right and the nearest come first', () {
      final berlin = _o('Berlin', 52.52, 13.405);
      final paris = _o('Paris', 48.8566, 2.3522);
      final rom = _o('Rom', 41.9028, 12.4964);
      final km = kartenAbstandKm(52.52, 13.405, 48.8566, 2.3522);
      expect(km, closeTo(878, 10));
      final n = kartenNaechste([rom, paris, berlin], 52.0, 13.0, anzahl: 2);
      expect(n.map((x) => x.ort.name), ['Berlin', 'Paris']);
      expect(kartenKmText(0.42), '420 m');
      expect(kartenKmText(1240.2), '1.240 km');
    });
  });

  group('Touren', () {
    test('a tour drops missing places and finds old names', () {
      final orte = [
        const KartenOrt(
            name: 'Neu',
            badge: '',
            founded: '',
            description: '',
            category: '',
            land: '',
            lat: 0,
            lng: 0,
            alteNamen: ['Alt']),
        _o('B', 1, 1),
      ];
      expect(kartenTourOrte(orte, ['Alt', 'Fehlt', 'B']).map((o) => o.name),
          ['Neu', 'B']);
      expect(kartenTourText(orte[1], 2, 5), startsWith('Station 2 von 5: B.'));
    });

    test('every tour has five to eight places that exist on its map', () {
      final ids = <String>{};
      for (final t in kartenTouren) {
        expect(ids.add(t.id), isTrue, reason: t.id);
        final orte = kartenOrteDerWelt(t.welt);
        final gefunden = kartenTourOrte(orte, t.orte);
        expect(gefunden.length, t.orte.length,
            reason: '${t.id}: ${t.orte.where((n) => kartenTourOrte(orte, [
                      n
                    ]).isEmpty)}');
        expect(t.orte.length, inInclusiveRange(5, 8), reason: t.id);
      }
      for (final w in ['materie', 'energie', 'vorhang', 'ursprung']) {
        expect(kartenTouren.where((t) => t.welt == w).length,
            greaterThanOrEqualTo(3),
            reason: w);
      }
    });
  });

  group('Kartenführer', () {
    final orte = [
      _o('Bletchley Park', 51.99, -0.74, stichworte: ['Enigma', 'Abhören']),
      _o('Stonehenge', 51.18, -1.83, stichworte: ['Steinkreis']),
      _o('Avebury', 51.43, -1.85, stichworte: ['Steinkreis']),
    ];

    test('keywords find places without the network', () {
      final r = kartenStichwortSuche(orte, 'Wo gibt es Steinkreise?');
      expect(r.map((o) => o.name).toSet(), {'Stonehenge', 'Avebury'});
      expect(kartenStichwortSuche(orte, 'und oder'), isEmpty);
    });

    test('an AI answer becomes places and text; unknown names are dropped', () {
      final a = kartenFuehrerAuswerten(orte, 'Steinkreise',
          'ORTE: Avebury; Stonehenge; Atlantis\nTEXT: **Zwei** alte Kreise.');
      expect(a.vonKi, isTrue);
      expect(a.orte.map((o) => o.name), ['Avebury', 'Stonehenge']);
      expect(a.text, 'Zwei alte Kreise.');
    });

    test('without the AI the keyword search answers and says so', () {
      final a = kartenFuehrerAuswerten(orte, 'Enigma', null);
      expect(a.vonKi, isFalse);
      expect(a.orte.single.name, 'Bletchley Park');
      final leer = kartenFuehrerAuswerten(orte, 'Enigma', 'Ich weiß es nicht.');
      expect(leer.vonKi, isFalse);
    });

    test('the instruction lists the names and the Freemason rule', () {
      final t = kartenFuehrerAnweisung(orte, 'Freimaurer in London');
      expect(t, contains('Bletchley Park; Stonehenge; Avebury'));
      expect(t, contains('nichts Unbewiesenes als Tatsache'));
    });
  });

  group('Verbindungen', () {
    test('a connection named on both sides is drawn once', () {
      const v = KartenVerbindung('B', 'gleich', '1900', 'Q | https://a.org');
      const w = KartenVerbindung('A', 'gleich', '1900', 'Q | https://a.org');
      final a = _o('A', 0, 0, verbindungen: const [v]);
      final b = _o('B', 1, 1, verbindungen: const [w]);
      final c = _o('C', 2, 2,
          verbindungen: const [KartenVerbindung('Fehlt', '', '', '')]);
      expect(kartenLinien([a, b, c]).length, 1);
    });
  });

  group('Besuche und Punkte', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('only a few first visits per world and day earn points', () {
      expect(kartenPunkteFuerBesuch(0), kartenBesuchPunkte);
      expect(
          kartenPunkteFuerBesuch(kartenBesucheProTag - 1), kartenBesuchPunkte);
      expect(kartenPunkteFuerBesuch(kartenBesucheProTag), 0);
    });

    test('Weltreisender needs places on all four maps', () {
      expect(kartenReiseFortschritt({'materie': 40}), kartenReiseProWelt);
      expect(
          kartenReiseFortschritt(
              {'materie': 9, 'energie': 5, 'vorhang': 5, 'ursprung': 6}),
          4 * kartenReiseProWelt);
    });
  });

  group('Vorschläge und Videos', () {
    test('a suggestion needs name, text, https source and position', () {
      String? f(
              {String name = 'Kloster Maulbronn',
              String text = '',
              String q = 'https://de.wikipedia.org/wiki/Kloster_Maulbronn',
              double? lat = 49,
              double? lng = 8.8}) =>
          kartenVorschlagFehler(
              name: name,
              beschreibung: text.isEmpty ? 'x' * 50 : text,
              quelle: q,
              lat: lat,
              lng: lng);
      expect(f(), isNull);
      expect(f(name: 'A'), isNotNull);
      expect(f(text: 'zu kurz'), isNotNull);
      expect(f(q: 'http://unsicher.de'), contains('https://'));
      expect(f(lat: null), isNotNull);
      expect(f(lat: 95), isNotNull);
    });

    test('YouTube ids are read from links', () {
      expect(kartenVideoId('dQw4w9WgXcQ'), 'dQw4w9WgXcQ');
      expect(kartenVideoId('https://www.youtube.com/watch?v=dQw4w9WgXcQ&t=3'),
          'dQw4w9WgXcQ');
      expect(kartenVideoId('https://youtu.be/dQw4w9WgXcQ'), 'dQw4w9WgXcQ');
      expect(kartenVideoId('https://www.youtube.com/shorts/dQw4w9WgXcQ'),
          'dQw4w9WgXcQ');
      expect(kartenVideoId('https://example.org/watch?v=dQw4w9WgXcQ'), isNull);
      expect(kartenVideoId('kein Link'), isNull);
    });
  });

  test('map styles come from free sources and name them', () {
    expect(kartenStile.map((s) => s.id).toSet(),
        {'satellit', 'gelaende', 'nacht', 'strasse'});
    for (final s in kartenStile) {
      expect(s.nachweis, isNotEmpty, reason: s.id);
    }
    expect(kartenStil('unbekannt').id, 'satellit');
  });

  test('Materie and Energie use their own categories, all with places', () {
    for (final k in materieKategorien) {
      expect(materieOrte.any((o) => o.category == k.id), isTrue, reason: k.id);
    }
    for (final k in energieKategorien) {
      expect(energieOrte.any((o) => o.category == k.id), isTrue, reason: k.id);
    }
    expect(materieOrte.length, greaterThan(100));
    expect(energieOrte.length, greaterThan(100));
  });

  group('map data of all four worlds', () {
    const welten = ['vorhang', 'ursprung', 'materie', 'energie'];

    test('about a hundred places per world', () {
      for (final w in welten) {
        expect(kartenOrteDerWelt(w).length, greaterThanOrEqualTo(100),
            reason: w);
      }
    });

    test('names are unique, positions valid, sources and pictures present', () {
      for (final w in welten) {
        final orte = kartenOrteDerWelt(w);
        final namen = orte.map((o) => o.name).toList();
        expect(namen.toSet().length, namen.length, reason: w);
        for (final o in orte) {
          expect(o.lat, inInclusiveRange(-90, 90), reason: o.name);
          expect(o.lng, inInclusiveRange(-180, 180), reason: o.name);
          expect(o.quellen, isNotEmpty, reason: '$w ${o.name}');
          expect(o.imageUrl, isNotNull, reason: '$w ${o.name}');
        }
      }
    });

    test('every connection points to a place of the same world', () {
      for (final w in welten) {
        final orte = kartenOrteDerWelt(w);
        final namen = {for (final o in orte) o.name};
        for (final o in orte) {
          for (final v in o.verbindungen) {
            expect(namen.contains(v.ziel), isTrue,
                reason: '$w: ${o.name} -> ${v.ziel}');
            expect(v.ziel, isNot(o.name));
          }
        }
      }
    });

    test('lines exist in every world', () {
      for (final w in welten) {
        expect(kartenLinien(kartenOrteDerWelt(w)), isNotEmpty, reason: w);
      }
    });
  });
}
