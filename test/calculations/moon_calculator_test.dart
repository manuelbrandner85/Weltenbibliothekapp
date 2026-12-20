import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/moon_calculator.dart';

/// Real assertions for the lunar engine. The older
/// test/moon_calculator_smoketest.dart only prints values.
void main() {
  group('julianDayFromUtc / utcFromJulianDay', () {
    test('J2000 epoch', () {
      expect(julianDayFromUtc(DateTime.utc(2000, 1, 1, 12)), 2451545.0);
    });

    test('round trip is millisecond-exact', () {
      final t = DateTime.utc(2024, 4, 8, 18, 21, 7, 123);
      expect(utcFromJulianDay(julianDayFromUtc(t)), t);
    });
  });

  group('calculateMoonSnapshot at known lunations (UTC)', () {
    // Source: published lunation tables (e.g. timeanddate.com / USNO).
    test('new moon 2024-01-11 11:57', () {
      final s = calculateMoonSnapshot(DateTime.utc(2024, 1, 11, 11, 57));
      expect(s.phaseKey, 'new_moon');
      expect(s.illumination, lessThan(0.01));
    });

    test('full moon 2024-01-25 17:54', () {
      final s = calculateMoonSnapshot(DateTime.utc(2024, 1, 25, 17, 54));
      expect(s.phaseKey, 'full_moon');
      expect(s.illumination, greaterThan(0.99));
      expect(s.phaseAngle, closeTo(180, 1.0));
    });

    test('new moon / total solar eclipse 2024-04-08 18:21', () {
      final s = calculateMoonSnapshot(DateTime.utc(2024, 4, 8, 18, 21));
      expect(s.phaseKey, 'new_moon');
      expect(s.illumination, lessThan(0.01));
    });

    test('first quarter 2024-01-18 03:52 is ~50% lit and waxing', () {
      final s = calculateMoonSnapshot(DateTime.utc(2024, 1, 18, 3, 52));
      expect(s.phaseKey, 'first_quarter');
      expect(s.isWaxing, isTrue);
      expect(s.illumination, closeTo(0.5, 0.03));
    });

    test('derived fields are consistent', () {
      final s = calculateMoonSnapshot(DateTime.utc(2026, 4, 18, 12));
      expect(s.moonSignIndex, inInclusiveRange(0, 11));
      expect(s.moonSignDegree, inInclusiveRange(0.0, 30.0));
      expect(
        s.phaseAngle,
        closeTo((s.moonLongitude - s.sunLongitude) % 360.0, 1e-9),
      );
      expect(s.isWaxing, s.phaseAngle <= 180);
    });
  });

  group('nextMoonPhase (Meeus ch. 49)', () {
    void expectWithinMinutes(DateTime got, DateTime expected, int minutes) {
      final diff = got.difference(expected).inSeconds.abs() / 60.0;
      expect(
        diff,
        lessThanOrEqualTo(minutes),
        reason: 'got $got, expected $expected',
      );
    }

    test('next new moon after 2024-01-01 is 2024-01-11 11:57', () {
      expectWithinMinutes(
        nextMoonPhase(DateTime.utc(2024, 1, 1), 0),
        DateTime.utc(2024, 1, 11, 11, 57),
        5,
      );
    });

    test('next full moon after 2024-01-15 is 2024-01-25 17:54', () {
      expectWithinMinutes(
        nextMoonPhase(DateTime.utc(2024, 1, 15), 180),
        DateTime.utc(2024, 1, 25, 17, 54),
        5,
      );
    });

    test('next new moon after 2024-04-01 is 2024-04-08 18:21', () {
      expectWithinMinutes(
        nextMoonPhase(DateTime.utc(2024, 4, 1), 0),
        DateTime.utc(2024, 4, 8, 18, 21),
        5,
      );
    });

    test('next first quarter after 2024-01-12 is 2024-01-18 03:52', () {
      expectWithinMinutes(
        nextMoonPhase(DateTime.utc(2024, 1, 12), 90),
        DateTime.utc(2024, 1, 18, 3, 52),
        5,
      );
    });

    test('nextFourMoonPhases are all in the future and < 30 days ahead', () {
      final from = DateTime.utc(2025, 6, 1);
      final m = nextFourMoonPhases(from);
      expect(m.keys.toSet(), {
        'new_moon',
        'first_quarter',
        'full_moon',
        'last_quarter',
      });
      for (final t in m.values) {
        expect(t.isAfter(from), isTrue);
        expect(t.difference(from).inDays, lessThan(30));
      }
    });
  });

  group('nextMoonSignChange', () {
    test('the sign actually changes across the returned instant', () {
      final from = DateTime.utc(2026, 4, 18, 12);
      final change = nextMoonSignChange(from);
      expect(change.isAfter(from), isTrue);
      expect(change.difference(from).inHours, lessThan(24 * 3));
      final before = calculateMoonSnapshot(
        change.subtract(const Duration(minutes: 1)),
      );
      final after = calculateMoonSnapshot(
        change.add(const Duration(minutes: 1)),
      );
      expect(after.moonSignIndex, (before.moonSignIndex + 1) % 12);
    });
  });

  test('moonPhaseIndex follows the real moon', () {
    expect(moonPhaseIndex(DateTime.utc(2026, 12, 9, 1)), 0); // new moon
    expect(moonPhaseIndex(DateTime.utc(2026, 12, 17, 6)), 2); // first quarter
    expect(moonPhaseIndex(DateTime.utc(2026, 12, 24, 2)), 4); // full moon
    expect(moonPhaseIndex(DateTime.utc(2026, 12, 30, 19)), 6); // last quarter
  });

  test('a main phase counts only on the day of its exact moment', () {
    String keyOf(DateTime day, int hour) => calculateMoonSnapshot(
            DateTime(day.year, day.month, day.day, hour).toUtc())
        .phaseKey;
    const angles = {
      'new_moon': 0.0,
      'first_quarter': 90.0,
      'full_moon': 180.0,
      'last_quarter': 270.0,
    };
    // Lunar months of 2026. The two formulas differ by a few minutes, so
    // moments right at midnight are left out.
    for (final e in angles.entries) {
      var from = DateTime.utc(2026);
      while (from.year == 2026) {
        final moment = nextMoonPhase(from, e.value).toLocal();
        from = moment.toUtc().add(const Duration(days: 20));
        final minutes = moment.hour * 60 + moment.minute;
        if (minutes < 15 || minutes > 1425) continue;
        final reason = '${e.key} $moment';
        expect(keyOf(moment, 1), e.key, reason: reason);
        expect(keyOf(moment, 23), e.key, reason: reason);
        for (final step in [-1, 1]) {
          final near = DateTime(moment.year, moment.month, moment.day + step);
          expect(angles, isNot(contains(keyOf(near, 12))), reason: reason);
        }
      }
    }
  });

  test('between the main phases the moon waxes and wanes in order', () {
    final start = nextMoonPhase(DateTime.utc(2026, 12), 0).toLocal();
    final keys = <String>[];
    for (var i = 0; i < 28; i++) {
      final day = DateTime(start.year, start.month, start.day + i, 12);
      final key = calculateMoonSnapshot(day.toUtc()).phaseKey;
      if (keys.isEmpty || keys.last != key) keys.add(key);
    }
    expect(keys, moonPhaseKeys);
  });
}
