import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/ursprung/planet/sternenhimmel_astro.dart';
import 'package:weltenbibliothek/screens/ursprung/planet/sternenhimmel_daten.dart';

// Referenzwerte (alle in UTC, damit der Test von der Zeitzone der
// CI-Maschine unabhängig ist):
// - Sonnen- und Mondzeiten Berlin: timeanddate.com (Berlin, Monatstabellen
//   Juni/Dezember 2024 und Mond Januar 2024), abgerufen 12.12.2026,
//   dort in MEZ/MESZ angegeben und hier nach UTC umgerechnet.
// - Mondphasen: veröffentlichte Lunationstabellen (USNO/timeanddate),
//   dieselben Werte nutzt test/calculations/moon_calculator_test.dart.

const double _berlinLat = 52.52;
const double _berlinLon = 13.405;

Matcher _within(DateTime expected, Duration tolerance) => predicate<DateTime?>(
      (t) => t != null && t.difference(expected).abs() <= tolerance,
      'innerhalb ${tolerance.inMinutes} min von $expected',
    );

void main() {
  group('Grundlagen', () {
    test('Julianisches Datum J2000', () {
      expect(julianDay(DateTime.utc(2000, 1, 1, 12)), 2451545.0);
    });

    test('Tage bis zum nächsten Jahrestermin', () {
      final today = DateTime(2026, 12, 12);
      expect(daysUntilAnnual(today, 12, 14), 2); // Geminiden
      expect(daysUntilAnnual(today, 1, 3), 22); // Quadrantiden 2027
      expect(daysUntilAnnual(today, 12, 12), 0);
      expect(daysUntilAnnual(today, 12, 11), 364);
    });
  });

  group('Sonnenauf- und -untergang Berlin (±3 min)', () {
    const tol = Duration(minutes: 3);

    test('21. Juni 2024: 04:43 / 21:33 MESZ', () {
      final r = riseSet(RiseBody.sun, DateTime.utc(2024, 6, 20, 22),
          _berlinLat, _berlinLon);
      expect(r.rise, _within(DateTime.utc(2024, 6, 21, 2, 43), tol));
      expect(r.set, _within(DateTime.utc(2024, 6, 21, 19, 33), tol));
      expect(r.alwaysUp, isFalse);
    });

    test('21. Dezember 2024: 08:15 / 15:54 MEZ', () {
      final r = riseSet(RiseBody.sun, DateTime.utc(2024, 12, 20, 23),
          _berlinLat, _berlinLon);
      expect(r.rise, _within(DateTime.utc(2024, 12, 21, 7, 15), tol));
      expect(r.set, _within(DateTime.utc(2024, 12, 21, 14, 54), tol));
    });
  });

  group('Polartag und Polarnacht (Tromsø)', () {
    test('Polarnacht am 21. Dezember: kein Auf- oder Untergang', () {
      final r = riseSet(
          RiseBody.sun, DateTime.utc(2024, 12, 20, 23), 69.65, 18.96);
      expect(r.rise, isNull);
      expect(r.set, isNull);
      expect(r.alwaysUp, isFalse);
    });

    test('Mitternachtssonne am 21. Juni: ganztags über dem Horizont', () {
      final r = riseSet(
          RiseBody.sun, DateTime.utc(2024, 6, 20, 22), 69.65, 18.96);
      expect(r.rise, isNull);
      expect(r.set, isNull);
      expect(r.alwaysUp, isTrue);
    });
  });

  group('Mondauf- und -untergang Berlin (±5 min)', () {
    const tol = Duration(minutes: 5);

    test('10. Januar 2024: Aufgang 08:02, Untergang 14:21 MEZ', () {
      final r = riseSet(RiseBody.moon, DateTime.utc(2024, 1, 9, 23),
          _berlinLat, _berlinLon);
      expect(r.rise, _within(DateTime.utc(2024, 1, 10, 7, 2), tol));
      expect(r.set, _within(DateTime.utc(2024, 1, 10, 13, 21), tol));
    });

    test('25. Januar 2024: Untergang 08:31, Aufgang 15:56 MEZ', () {
      final r = riseSet(RiseBody.moon, DateTime.utc(2024, 1, 24, 23),
          _berlinLat, _berlinLon);
      expect(r.set, _within(DateTime.utc(2024, 1, 25, 7, 31), tol));
      expect(r.rise, _within(DateTime.utc(2024, 1, 25, 14, 56), tol));
    });
  });

  group('Mondphasen (±10 min)', () {
    const tol = Duration(minutes: 10);

    test('Neumond 11. Januar 2024, 11:57 UTC', () {
      expect(nextMoonPhase(DateTime.utc(2024, 1, 1), 0),
          _within(DateTime.utc(2024, 1, 11, 11, 57), tol));
    });

    test('Erstes Viertel 18. Januar 2024, 03:52 UTC', () {
      expect(nextMoonPhase(DateTime.utc(2024, 1, 12), 90),
          _within(DateTime.utc(2024, 1, 18, 3, 52), tol));
    });

    test('Vollmond 25. Januar 2024, 17:54 UTC', () {
      expect(nextMoonPhase(DateTime.utc(2024, 1, 12), 180),
          _within(DateTime.utc(2024, 1, 25, 17, 54), tol));
    });

    test('Neumond der Sonnenfinsternis 8. April 2024, 18:21 UTC', () {
      expect(nextMoonPhase(DateTime.utc(2024, 3, 30), 0),
          _within(DateTime.utc(2024, 4, 8, 18, 21), tol));
    });
  });

  group('Beleuchtung und Phasenname', () {
    test('Vollmond fast ganz beleuchtet', () {
      final p = moonPhase(DateTime.utc(2024, 1, 25, 17, 54));
      expect(p.illumination, greaterThan(0.99));
      expect(p.name, 'Vollmond');
    });

    test('Neumond fast unbeleuchtet', () {
      final p = moonPhase(DateTime.utc(2024, 1, 11, 11, 57));
      expect(p.illumination, lessThan(0.01));
      expect(p.name, 'Neumond');
    });

    test('Erstes Viertel halb beleuchtet und zunehmend', () {
      final p = moonPhase(DateTime.utc(2024, 1, 18, 3, 52));
      expect(p.illumination, closeTo(0.5, 0.02));
      expect(p.waxing, isTrue);
      expect(p.name, 'Erstes Viertel');
    });

    test('Namen für alle Abschnitte', () {
      expect(moonPhaseName(0), 'Neumond');
      expect(moonPhaseName(355), 'Neumond');
      expect(moonPhaseName(45), 'Zunehmende Sichel');
      expect(moonPhaseName(90), 'Erstes Viertel');
      expect(moonPhaseName(135), 'Zunehmender Mond');
      expect(moonPhaseName(180), 'Vollmond');
      expect(moonPhaseName(225), 'Abnehmender Mond');
      expect(moonPhaseName(270), 'Letztes Viertel');
      expect(moonPhaseName(315), 'Abnehmende Sichel');
    });
  });

  group('Himmelsposition', () {
    test('Sonne am Mittag des 21. Juni 2024 in Berlin hoch im Süden', () {
      // Wahrer Mittag Berlin ≈ 11:08 UTC; Höhe ≈ 90 − 52,52 + 23,44.
      final h = sunHorizontal(DateTime.utc(2024, 6, 21, 11, 8), _berlinLat,
          _berlinLon);
      expect(h.altitude, closeTo(60.9, 0.5));
      expect(h.azimuth, closeTo(180, 3));
    });
  });

  group('Kuratierte Daten', () {
    test('Steckbriefe für alle Namen des Server-Vertrags', () {
      for (final n in const [
        'Merkur',
        'Venus',
        'Mars',
        'Jupiter',
        'Saturn',
        'Uranus',
        'Neptun',
        'Mond',
      ]) {
        expect(kPlanetProfiles.containsKey(n), isTrue, reason: n);
      }
    });

    test('Acht Sternschnuppenströme mit gültigem Datum', () {
      expect(kMeteorShowers, hasLength(8));
      for (final s in kMeteorShowers) {
        final d = DateTime.utc(2027, s.peakMonth, s.peakDay);
        expect(d.month, s.peakMonth, reason: s.name);
        expect(s.zhr, greaterThan(0));
      }
    });

    test('Finsternisse 2027–2029 chronologisch', () {
      expect(kEclipses, isNotEmpty);
      for (var i = 0; i < kEclipses.length; i++) {
        final y = kEclipses[i].maximumUtc.year;
        expect(y, inInclusiveRange(2027, 2029));
        if (i > 0) {
          expect(
              kEclipses[i].maximumUtc.isAfter(kEclipses[i - 1].maximumUtc),
              isTrue);
        }
      }
    });

    test('Finsternisse liegen auf Neu- bzw. Vollmond', () {
      for (final e in kEclipses) {
        final elong = moonElongation(e.maximumUtc);
        final target = e.kind == EclipseKind.solar ? 0.0 : 180.0;
        var diff = (elong - target).abs();
        if (diff > 180) diff = 360 - diff;
        expect(diff, lessThan(1.5), reason: '${e.maximumUtc}');
      }
    });
  });
}
