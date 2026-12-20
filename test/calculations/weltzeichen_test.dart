import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/weltzeichen_texte.dart';
import 'package:weltenbibliothek/services/chinesischer_kalender.dart';
import 'package:weltenbibliothek/services/feng_shui.dart';
import 'package:weltenbibliothek/services/maya_kalender.dart';
import 'package:weltenbibliothek/services/sonnenlauf.dart';
import 'package:weltenbibliothek/services/vedisch.dart';

void main() {
  DateTime day(int y, int m, int d) => DateTime.utc(y, m, d);

  group('Chinese calendar', () {
    test('New Year follows the new moon', () {
      // Published dates (Hong Kong Observatory).
      for (final d in [
        day(1985, 2, 20),
        day(1990, 1, 27),
        day(2000, 2, 5),
        day(2024, 2, 10),
        day(2025, 1, 29),
        day(2026, 2, 17),
        day(2034, 2, 19), // leap month in the winter before
      ]) {
        final n = chinesischesNeujahr(d.year);
        expect([n.year, n.month, n.day], [d.year, d.month, d.day]);
      }
    });

    test('New Year stays between 20 January and 21 February', () {
      for (var y = 1900; y <= 2100; y++) {
        final n = chinesischesNeujahr(y);
        final code = n.month * 100 + n.day;
        expect(code, inInclusiveRange(120, 221), reason: '$y');
      }
    });

    test('the animal changes with the New Year, not on 1 January', () {
      expect(tierjahr(day(1990, 1, 26)).saeule.deutsch, 'Erde-Schlange');
      expect(tierjahr(day(1990, 1, 27)).saeule.deutsch, 'Metall-Pferd');
      expect(tierjahr(day(2024, 2, 9)).saeule.deutsch, 'Wasser-Hase');
      expect(tierjahr(day(2024, 2, 10)).saeule.deutsch, 'Holz-Drache');
      final t = tierjahr(day(1990, 6, 15));
      expect([t.beginn.month, t.beginn.day], [1, 27]);
      expect([t.ende.year, t.ende.month, t.ende.day], [1991, 2, 14]);
    });

    test('day pillars', () {
      expect(tagessaeule(day(2000, 1, 1)).name, 'Wu-Wu');
      expect(tagessaeule(day(2024, 2, 10)).name, 'Jia-Chen');
      // The cycle repeats after sixty days.
      expect(tagessaeule(day(2000, 3, 1)).name, 'Wu-Wu');
    });

    List<String> pillars(DateTime local, int offset) => vierSaeulen(
          local: local,
          utc: local.subtract(Duration(hours: offset)),
          zeitBekannt: true,
        ).alle.map((s) => s.name).toList();

    test('four pillars', () {
      expect(pillars(DateTime.utc(1990, 6, 15, 12, 30), 2),
          ['Geng-Wu', 'Ren-Wu', 'Xin-Hai', 'Jia-Wu']);
      expect(pillars(DateTime.utc(2000, 1, 1, 12), 1),
          ['Ji-Mao', 'Bing-Zi', 'Wu-Wu', 'Wu-Wu']);
      expect(pillars(DateTime.utc(2024, 2, 10, 12), 1),
          ['Jia-Chen', 'Bing-Yin', 'Jia-Chen', 'Geng-Wu']);
      // From 23:00 the hour counts with the next day.
      expect(pillars(DateTime.utc(1985, 3, 10, 23, 30), 1),
          ['Yi-Chou', 'Ji-Mao', 'Wu-Shen', 'Jia-Zi']);
    });

    test('the year of the pillars turns at Lichun', () {
      // Lichun 2024: 4 February, 08:27 UTC.
      expect(pillars(DateTime.utc(2024, 2, 4, 9), 1).take(2),
          ['Gui-Mao', 'Yi-Chou']);
      expect(pillars(DateTime.utc(2024, 2, 4, 10, 30), 1).take(2),
          ['Jia-Chen', 'Bing-Yin']);
      final lichun = sonneBei(315, day(2024, 2, 4));
      expect(
          lichun
              .difference(DateTime.utc(2024, 2, 4, 8, 27))
              .inMinutes
              .abs(),
          lessThan(15));
    });

    test('without a birth time there are three pillars', () {
      final noon = DateTime.utc(1990, 6, 15, 12);
      final s = vierSaeulen(
          local: noon,
          utc: noon.subtract(const Duration(hours: 2)),
          zeitBekannt: false);
      expect(s.stunde, isNull);
      expect(s.alle, hasLength(3));
      expect(s.elemente.keys.toSet(), fuenfElemente.toSet());
      expect(s.elemente.values.reduce((a, b) => a + b), 6);
      expect(s.jahrAndere, isNull);

      final border = DateTime.utc(2024, 2, 4, 12);
      final b = vierSaeulen(
          local: border,
          utc: border.subtract(const Duration(hours: 1)),
          zeitBekannt: false);
      expect({b.jahr.name, b.jahrAndere?.name}, {'Gui-Mao', 'Jia-Chen'});
    });
  });

  group('Nine Star Ki and Kua', () {
    test('year and month star', () {
      expect(jahresstern(2000), 9);
      expect(jahresstern(2024), 3);
      expect(jahresstern(1990), 1);
      for (var y = 1900; y < 2100; y++) {
        expect(jahresstern(y), inInclusiveRange(1, 9));
        for (var m = 0; m < 12; m++) {
          expect(monatsstern(jahresstern(y), m), inInclusiveRange(1, 9));
        }
      }
      final s = neunSterne(DateTime.utc(1990, 6, 15, 10), zeitBekannt: true);
      expect([s.jahr, s.monat, s.unsicher], [1, 4, false]);
      expect(
          neunSterne(DateTime.utc(2024, 2, 4, 11), zeitBekannt: false).unsicher,
          isTrue);
    });

    test('Kua numbers', () {
      expect(kuaZahl(1990, frau: false), 1);
      expect(kuaZahl(1990, frau: true), 8);
      expect(kuaZahl(2000, frau: false), 9);
      expect(kuaZahl(2000, frau: true), 6);
      for (var y = 1900; y < 2100; y++) {
        for (final f in [true, false]) {
          expect(kuaRichtungen, contains(kuaZahl(y, frau: f)));
        }
      }
    });

    test('directions follow from the trigrams', () {
      // Lines from bottom to top, with the later-heaven direction.
      const trigram = {
        1: ['010', 'N'],
        2: ['000', 'SW'],
        3: ['100', 'O'],
        4: ['011', 'SO'],
        6: ['111', 'NW'],
        7: ['110', 'W'],
        8: ['001', 'NO'],
        9: ['101', 'S'],
      };
      String flip(String t, String mask) => [
            for (var i = 0; i < 3; i++) t[i] == mask[i] ? '0' : '1',
          ].join();
      trigram.forEach((kua, t) {
        final want = [
          for (final mask in ['001', '110', '111', '000'])
            trigram.values.firstWhere((v) => v[0] == flip(t[0], mask))[1],
        ];
        expect(kuaRichtungen[kua], want, reason: '$kua');
        for (final r in want) {
          expect(himmelsrichtungen, contains(r));
        }
      });
    });
  });

  group('Maya', () {
    test('known days', () {
      final end = mayaTag(day(2012, 12, 21));
      expect(end.name, '4 Ahau');
      expect(end.langeZaehlung, '13.0.0.0.0');
      expect(mayaTag(day(2000, 1, 1)).name, '11 Ik');
      expect(mayaTag(day(2000, 1, 1)).langeZaehlung, '12.19.6.15.2');
      expect(mayaTag(day(1990, 6, 15)).langeZaehlung, '12.18.17.2.15');
    });

    test('the day returns every 260 days', () {
      final birth = day(1990, 6, 15);
      final next = naechsterMayaTag(birth, DateTime(2026, 12, 20, 15));
      expect(mayaTag(next).name, mayaTag(birth).name);
      final away = julianischerTag(next) - julianischerTag(day(2026, 12, 20));
      expect(away, inInclusiveRange(0, 260));
    });
  });

  group('India', () {
    test('Lahiri ayanamsa', () {
      expect(lahiriAyanamsa(2451545.0), closeTo(23.85, 0.02));
    });

    test('moon house', () {
      // JPL Horizons moon minus ayanamsa.
      expect(siderischerMond(DateTime.utc(2000, 1, 1, 12)),
          closeTo(199.47, 0.06));
      expect(nakshatra(199.47), 14);
      expect(nakshatraTexte[14].name, 'Svati');
      final utc = DateTime.utc(1990, 6, 15, 10, 30);
      expect(moeglicheNakshatras(utc, zeitBekannt: true).first, 24);
      expect(moeglicheNakshatras(utc, zeitBekannt: false), contains(24));
    });

    test('nine phases of 120 years', () {
      final birth = DateTime.utc(1990, 6, 15, 10, 30);
      final p = lebensphasen(birth);
      expect(p.map((e) => e.name).toSet(), dashaHerrscher.toSet());
      expect(p.first.name, 'Jupiter');
      expect(p.first.bis.year, 2005);
      for (var i = 1; i < p.length; i++) {
        expect(p[i].von, p[i - 1].bis);
      }
      final now = DateTime.utc(2026, 12, 20);
      final run = p.firstWhere((e) => e.enthaelt(now));
      expect(run.name, 'Merkur');
      final parts = teilphasen(run);
      expect(parts, hasLength(9));
      expect(parts.where((e) => e.enthaelt(now)), hasLength(1));
      expect(moeglicheHerrscher(birth, now), contains('Merkur'));
    });
  });

  group('texts', () {
    test('every sign has its text', () {
      expect(tierTexte, hasLength(tierzeichen.length));
      expect(elementTexte.keys.toSet(), fuenfElemente.toSet());
      expect(mayaTexte, hasLength(mayaTage.length));
      expect(nakshatraTexte, hasLength(27));
      expect(phasenTexte.keys.toSet(), dashaHerrscher.toSet());
      expect(sternTexte, hasLength(9));
      expect(sternNamen, hasLength(9));
      expect(richtungTexte, hasLength(4));
      for (final t in [...tierTexte, ...phasenTexte.values, ...sternTexte]) {
        expect(t.sinn, endsWith('.'));
        expect(t.heute, matches(RegExp(r'[.?]$')));
      }
    });

    test('the tree circle covers every day exactly once', () {
      for (var d = day(2000, 1, 1);
          d.year == 2000;
          d = d.add(const Duration(days: 1))) {
        final code = d.month * 100 + d.day;
        final hits = baumkreis.where((b) => b.tage.any((t) => t[0] <= t[1]
            ? code >= t[0] && code <= t[1]
            : code >= t[0] || code <= t[1]));
        expect(hits, hasLength(1), reason: '$d');
        expect(baumFuer(d), hits.first);
      }
      expect(baumFuer(day(1990, 12, 25)).name, 'Apfelbaum');
      expect(baumFuer(day(1990, 3, 21)).name, 'Eiche');
    });
  });
}
