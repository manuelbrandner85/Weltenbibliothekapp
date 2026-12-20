import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/geburt_extra_texte.dart';
import 'package:weltenbibliothek/services/guter_tag.dart';
import 'package:weltenbibliothek/services/jahreshoroskop.dart';
import 'package:weltenbibliothek/services/lilith_chiron.dart';
import 'package:weltenbibliothek/services/lo_shu.dart';
import 'package:weltenbibliothek/services/moon_calculator.dart';
import 'package:weltenbibliothek/services/tag_himmel.dart';

void main() {
  final birth = DateTime.utc(1990, 6, 15, 10, 30);

  group('solar return', () {
    test('moment as in JPL Horizons', () {
      expect(
          sonnenrueckkehr(birth, 2026)
              .difference(DateTime.utc(2026, 6, 15, 3, 24))
              .inMinutes
              .abs(),
          lessThan(12));
      expect(sonnenrueckkehr(birth, 1990).difference(birth).inMinutes.abs(),
          lessThan(2));
    });

    test('the running year', () {
      expect(laufendeRueckkehr(birth, DateTime.utc(2026, 12, 20)).year, 2026);
      expect(laufendeRueckkehr(birth, DateTime.utc(2026, 5, 1)).year, 2025);
      // Birthdays around New Year and on 29 February.
      for (final b in [
        DateTime.utc(1988, 1, 1, 2),
        DateTime.utc(1988, 12, 31, 22),
        DateTime.utc(1988, 2, 29, 12),
      ]) {
        for (var i = 0; i < 800; i += 7) {
          final now = DateTime.utc(2025, 12, 1).add(Duration(days: i));
          final age = now.difference(laufendeRueckkehr(b, now));
          expect(age.isNegative, isFalse, reason: '$b $now');
          expect(age.inDays, lessThanOrEqualTo(366), reason: '$b $now');
        }
      }
    });

    test('ascendant and houses need time and place', () {
      final at = sonnenrueckkehr(birth, 2026);
      final h = jahreshoroskop(
          moment: at, zeitBekannt: true, latitude: 52.52, longitude: 13.405);
      expect(h.aszendent, 3);
      // Near the border, so both signs are named.
      expect(h.aszendentAndere, 2);
      expect(h.sonnenhaus, 12);
      expect(h.mondzeichen, [2]);
      final no = jahreshoroskop(
          moment: at, zeitBekannt: false, latitude: 52.52, longitude: 13.405);
      expect(no.aszendent, isNull);
      expect(no.aszendentAndere, isNull);
      expect(no.sonnenhaus, isNull);
      expect(no.mondzeichen, contains(2));
    });
  });

  group('Lilith and Chiron', () {
    test('Chiron as in JPL Horizons', () {
      expect(chironLaenge(DateTime.utc(2000, 1, 1, 12)), closeTo(251.62, 0.05));
      expect(chironLaenge(birth), closeTo(106.054, 0.05));
      expect(chironLaenge(DateTime.utc(1850)), isNull);
      expect(chironLaenge(DateTime.utc(2100)), isNull);
    });

    test('mean Lilith', () {
      expect(lilithLaenge(DateTime.utc(2000, 1, 1, 12)), closeTo(263.35, 0.1));
      // One round in about 3232 days.
      final a = lilithLaenge(birth);
      final b = lilithLaenge(birth.add(const Duration(days: 3232)));
      expect((b - a + 180) % 360 - 180, closeTo(0, 0.5));
    });

    test('one sign with a birth time, at most two without', () {
      for (var y = 1930; y < 2030; y++) {
        final t = DateTime.utc(y, 5, 3, 12);
        for (final f in <double? Function(DateTime)>[
          lilithLaenge,
          chironLaenge,
        ]) {
          expect(moeglicheZeichen(t, f, zeitBekannt: true), hasLength(1));
          expect(moeglicheZeichen(t, f, zeitBekannt: false).length,
              inInclusiveRange(1, 2));
        }
      }
      expect(lilithText([0]), contains('Nein'));
      expect(chironText([2, 3]), contains(', oder '));
    });
  });

  group('Lo Shu', () {
    test('digits and lines', () {
      final z = loShuZahlen(DateTime(1990, 6, 15));
      expect(z, {1: 2, 2: 0, 3: 0, 4: 0, 5: 1, 6: 1, 7: 0, 8: 0, 9: 2});
      expect(volleLinien(z).map((i) => loShuLinien[i]), [
        [9, 5, 1]
      ]);
      expect(leereLinien(z).map((i) => loShuLinien[i]), [
        [4, 3, 8]
      ]);
      expect(leereLinien(loShuZahlen(DateTime(2000, 2, 20))), isNotEmpty);
    });

    test('every line adds up to 15 and has its texts', () {
      for (final l in loShuLinien) {
        expect(l.reduce((a, b) => a + b), 15);
      }
      expect(loShu.toSet(), {1, 2, 3, 4, 5, 6, 7, 8, 9});
      expect(loShuStaerken, hasLength(loShuLinien.length));
      expect(loShuUebungen, hasLength(loShuLinien.length));
      expect(loShuThemen, hasLength(9));
    });
  });

  test('texts are complete', () {
    expect(geburtsmondTexte.keys.toSet(), moonPhaseLabels.keys.toSet());
    for (final l in [jahrAszendent, jahrSonnenhaus, jahrSchritt, jahrMond]) {
      expect(l, hasLength(12));
    }
    expect(namensKlang, hasLength(9));
    expect(namensSchritt, hasLength(9));
  });

  group('planetary hours', () {
    test('24 hours without a gap, the same as the single hour', () {
      for (final day in [DateTime(2026, 6, 21), DateTime(2026, 12, 20)]) {
        final h = planetenstundenAm(day, 51.16, 10.45);
        expect(h, hasLength(24));
        expect(h.first.planet, tagesHerrscher(day.weekday));
        for (var i = 1; i < 24; i++) {
          final gap = h[i].start.difference(h[i - 1].ende);
          expect(gap.inSeconds.abs(), lessThan(2));
        }
        for (final s in h) {
          final mid = s.start.add(s.ende.difference(s.start) ~/ 2);
          final one = planetenstunde(mid, 51.16, 10.45)!;
          expect([one.planet, one.nummer, one.nacht],
              [s.planet, s.nummer, s.nacht]);
        }
        final next =
            planetenstundenAm(day.add(const Duration(days: 1)), 51.16, 10.45);
        expect(next.first.start.difference(h.last.ende).inMinutes.abs(),
            lessThan(2));
      }
    });

    test('no hours where the sun does not set', () {
      expect(planetenstundenAm(DateTime(2026, 6, 21), 78.2, 15.6), isEmpty);
    });
  });

  group('good day', () {
    test('the best days come first', () {
      final from = DateTime(2026, 12, 20);
      for (final v in vorhaben) {
        expect(v.planeten.every(herrscherDativ.containsKey), isTrue);
        expect(herrscherGenitiv.keys.toSet(), herrscherDativ.keys.toSet());
        final best = guteTage(v, from);
        expect(best, hasLength(3));
        final all = guteTage(v, from, anzahl: 30);
        expect(all, hasLength(30));
        expect(all.map((t) => t.tag).toSet(), hasLength(30));
        for (var i = 1; i < all.length; i++) {
          expect(all[i].punkte, lessThanOrEqualTo(all[i - 1].punkte));
        }
        // Three days always have something to say.
        for (final t in best) {
          expect(t.gruende, isNotEmpty);
          expect(t.punkte, greaterThanOrEqualTo(3));
        }
      }
    });

    test('points follow the rules', () {
      // 24 December 2026 is a Thursday with a full moon in Krebs.
      final v = vorhaben.firstWhere((e) => e.name == 'Ein Treffen mit Herz');
      final t = bewerteTag(v, DateTime(2026, 12, 24));
      expect(t.mond.phaseKey, 'full_moon');
      expect(t.mond.moonSignName, 'Krebs');
      expect(t.punkte, 5);
      expect(t.gruende, hasLength(2));
    });
  });
}
