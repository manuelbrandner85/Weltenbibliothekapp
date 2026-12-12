import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/ursprung/planet/voelker_daten.dart';

void main() {
  group('Grundstock der Völker', () {
    test('mindestens 40 Völker', () {
      expect(kVoelker.length, greaterThanOrEqualTo(40));
    });

    test('alle Glottocodes im Glottolog-Format', () {
      final muster = RegExp(r'^[a-z]{4}\d{4}$');
      for (final v in kVoelker) {
        if (v.glottocode.isEmpty) continue;
        expect(muster.hasMatch(v.glottocode), isTrue,
            reason: '${v.name}: ${v.glottocode}');
        expect(istGlottocode(v.glottocode), isTrue, reason: v.name);
      }
    });

    test('Koordinaten gültig', () {
      for (final v in kVoelker) {
        expect(v.lat, inInclusiveRange(-90, 90), reason: v.name);
        expect(v.lon, inInclusiveRange(-180, 180), reason: v.name);
        expect(v.lat == 0 && v.lon == 0, isFalse, reason: v.name);
      }
    });

    test('keine doppelten Namen, IDs oder Glottocodes', () {
      final namen = kVoelker.map((v) => v.name).toList();
      final ids = kVoelker.map((v) => v.id).toList();
      final codes = kVoelker
          .map((v) => v.glottocode)
          .where((c) => c.isNotEmpty)
          .toList();
      expect(namen.toSet().length, namen.length);
      expect(ids.toSet().length, ids.length);
      expect(codes.toSet().length, codes.length);
    });

    test('Pflichtfelder nicht leer', () {
      for (final v in kVoelker) {
        final felder = {
          'id': v.id,
          'name': v.name,
          'eigenbezeichnung': v.eigenbezeichnung,
          'region': v.region,
          'laender': v.laender,
          'sprache': v.sprache,
          'sprachfamilie': v.sprachfamilie,
          'sprecher': v.sprecher,
          'lebensweise': v.lebensweise,
          'weltbild': v.weltbild,
          'naturwissen': v.naturwissen,
          'quellen': v.quellen,
          'wikiTitel': v.wikiTitel,
        };
        felder.forEach((feld, wert) {
          expect(wert.trim(), isNotEmpty, reason: '${v.name}: $feld');
        });
      }
    });

    test('Sprecherzahl nennt ein Jahr oder ist unbekannt', () {
      final jahr = RegExp(r'\b(19|20)\d\d\b');
      for (final v in kVoelker) {
        expect(v.sprecher == 'unbekannt' || jahr.hasMatch(v.sprecher), isTrue,
            reason: '${v.name}: ${v.sprecher}');
      }
    });

    test('Wörter: wenn vorhanden, 3 bis 6 und vollständig', () {
      for (final v in kVoelker) {
        if (v.woerter.isNotEmpty) {
          expect(v.woerter.length, inInclusiveRange(3, 6), reason: v.name);
        }
        for (final w in [if (v.gruss != null) v.gruss!, ...v.woerter]) {
          expect(w.wort.trim(), isNotEmpty, reason: v.name);
          expect(w.bedeutung.trim(), isNotEmpty, reason: v.name);
          expect(w.aussprache.trim(), isNotEmpty, reason: v.name);
        }
      }
    });

    test('alle Kontinente vertreten', () {
      final da = kVoelker.map((v) => v.kontinent).toSet();
      expect(da, containsAll(VolkKontinent.values));
    });

    test('die zehn Völker der alten Fassung bleiben erhalten', () {
      final ids = kVoelker.map((v) => v.id).toSet();
      expect(
          ids,
          containsAll(const [
            'sentinelesen',
            'san',
            'yanomami',
            'samen',
            'yolngu',
            'inuit',
            'maori',
            'quechua',
            'ainu',
            'piraha',
          ]));
    });

    test('Wikipedia-Titel passen zur Server-Prüfung', () {
      final erlaubt =
          RegExp(r"^[\p{L}\p{M}\p{N} _.,'()\-–]+$", unicode: true);
      for (final v in kVoelker) {
        expect(v.wikiTitel.length, lessThanOrEqualTo(120), reason: v.name);
        expect(erlaubt.hasMatch(v.wikiTitel), isTrue, reason: v.wikiTitel);
      }
    });

    test('Links sind echte Web-Adressen', () {
      for (final v in kVoelker) {
        expect(volkIstWebLink(v.glottologUrl), isTrue, reason: v.name);
        expect(volkIstWebLink(v.wikiUrl), isTrue, reason: v.name);
      }
      expect(volkIstWebLink('javascript:alert(1)'), isFalse);
      expect(volkIstWebLink(''), isFalse);
    });
  });

  group('Suche und Filter', () {
    test('ohne Filter alle', () {
      expect(voelkerFiltern(kVoelker).length, kVoelker.length);
    });

    test('Suche findet Volk, Sprache und Land', () {
      expect(voelkerFiltern(kVoelker, suche: 'māori').map((v) => v.id),
          contains('maori'));
      expect(voelkerFiltern(kVoelker, suche: 'Mapudungun').map((v) => v.id),
          contains('mapuche'));
      expect(voelkerFiltern(kVoelker, suche: 'Namibia').map((v) => v.id),
          containsAll(['san', 'himba']));
      expect(voelkerFiltern(kVoelker, suche: 'xyzxyz'), isEmpty);
    });

    test('Kontinent und Gefährdung kombinieren', () {
      final r = voelkerFiltern(kVoelker,
          kontinent: VolkKontinent.afrika,
          gefaehrdung: VolkGefaehrdung.nichtBedroht);
      expect(r, isNotEmpty);
      for (final v in r) {
        expect(v.kontinent, VolkKontinent.afrika);
        expect(v.gefaehrdung, VolkGefaehrdung.nichtBedroht);
      }
    });
  });

  group('Live-Antwort /api/planet/language', () {
    test('liest den Vertrag', () {
      final l = SprachLive.fromJson({
        'glottocode': 'nort2671',
        'name': 'North Saami',
        'family': 'Uralic',
        'classification': ['Uralic', 'Saamic', 'Western Saamic'],
        'lat': 68.725,
        'lon': 22.1113,
        'endangerment': 'stark bedroht',
        'macroarea': 'Eurasia',
        'glottologUrl': 'https://glottolog.org/resource/languoid/id/nort2671',
        'summary': 'Die Samen sind ein indigenes Volk.',
        'wikiUrl': 'https://de.wikipedia.org/wiki/Samen_(Volk)',
        'source': 'Glottolog · Wikipedia',
        'sourceUrl': 'https://glottolog.org',
      });
      expect(l.name, 'North Saami');
      expect(l.classification, ['Uralic', 'Saamic', 'Western Saamic']);
      expect(l.lat, closeTo(68.725, 1e-9));
      expect(l.leer, isFalse);
      expect(l.error, isEmpty);
    });

    test('Fehlerantwort und fehlende Felder stürzen nicht ab', () {
      final l = SprachLive.fromJson({'error': 'Glottolog nicht erreichbar'});
      expect(l.leer, isTrue);
      expect(l.error, 'Glottolog nicht erreichbar');
      expect(l.classification, isEmpty);
      expect(l.lat, isNull);
    });

    test('Klassifikation auch als Liste von Objekten', () {
      final l = SprachLive.fromJson({
        'name': 'X',
        'classification': [
          {'name': 'A', 'id': 'aaaa1234'},
          {'name': 'B'},
          null,
        ],
        'lat': '12.5',
      });
      expect(l.classification, ['A', 'B']);
      expect(l.lat, 12.5);
    });
  });
}
