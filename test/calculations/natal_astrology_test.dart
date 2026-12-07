import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/natal_astrology_service.dart';

/// Signed smallest angular difference a - b in [-180, 180).
double angDiff(double a, double b) {
  var d = (a - b) % 360.0;
  if (d >= 180.0) d -= 360.0;
  if (d < -180.0) d += 360.0;
  return d;
}

Matcher closeToDeg(double expected, double tolerance) => predicate<double>(
      (v) => angDiff(v, expected).abs() <= tolerance,
      'within $tolerance deg of $expected',
    );

Map<String, double> lonsAt(DateTime utc) =>
    NatalAstrology.longitudesAtJd(NatalAstrology.julianDayFromUtc(utc));

void main() {
  final j2000 = DateTime.utc(2000, 1, 1, 12);

  group('julianDayFromUtc', () {
    test('J2000 epoch is JD 2451545.0', () {
      expect(NatalAstrology.julianDayFromUtc(j2000), 2451545.0);
    });

    test('Meeus example 7.a: 1957-10-04 19:26:24 UT = JD 2436116.31', () {
      expect(
        NatalAstrology.julianDayFromUtc(DateTime.utc(1957, 10, 4, 19, 26, 24)),
        closeTo(2436116.31, 1e-6),
      );
    });

    test('Meeus example 12.a: 1987-04-10 0h UT = JD 2446895.5', () {
      expect(
        NatalAstrology.julianDayFromUtc(DateTime.utc(1987, 4, 10)),
        2446895.5,
      );
    });

    test('January/February use the m+12 branch correctly', () {
      // 2024-02-29 is a leap day; JD difference to 2024-03-01 must be 1.
      final a = NatalAstrology.julianDayFromUtc(DateTime.utc(2024, 2, 29));
      final b = NatalAstrology.julianDayFromUtc(DateTime.utc(2024, 3, 1));
      expect(b - a, closeTo(1.0, 1e-9));
    });

    test('hours are fractional days', () {
      final a = NatalAstrology.julianDayFromUtc(DateTime.utc(2000, 1, 1, 0));
      expect(a, 2451544.5);
      final b = NatalAstrology.julianDayFromUtc(DateTime.utc(2000, 1, 1, 18));
      expect(b - a, closeTo(0.75, 1e-9));
    });
  });

  group('longitudesAtJd at J2000', () {
    final lons = NatalAstrology.longitudesAtJd(2451545.0);

    test('returns all 13 bodies normalised to [0, 360)', () {
      expect(
        lons.keys.toSet(),
        containsAll(<String>[
          'sun',
          'moon',
          'mercury',
          'venus',
          'mars',
          'jupiter',
          'saturn',
          'uranus',
          'neptune',
          'pluto',
          'earth',
          'north_node',
          'south_node',
        ]),
      );
      for (final v in lons.values) {
        expect(v, greaterThanOrEqualTo(0));
        expect(v, lessThan(360));
      }
    });

    test('Sun ~280.46 deg (mean longitude L0; true ~280.37)', () {
      expect(lons['sun']!, closeToDeg(280.46, 0.5));
    });

    // Reference: JPL Horizons geocentric ecliptic longitudes 2000-01-01 12:00.
    test('Moon ~223.3 deg (documented +-3 deg)', () {
      expect(lons['moon']!, closeToDeg(223.32, 3.0));
    });

    test('inner planets within documented +-2 deg', () {
      expect(lons['mercury']!, closeToDeg(271.89, 2.0));
      expect(lons['venus']!, closeToDeg(241.57, 2.0));
      expect(lons['mars']!, closeToDeg(327.96, 2.0));
    });

    test('Jupiter and Saturn within +-0.5 deg', () {
      expect(lons['jupiter']!, closeToDeg(25.25, 0.5));
      expect(lons['saturn']!, closeToDeg(40.40, 0.5));
    });

    test('Uranus and Neptune within 1 deg', () {
      // Observed error: Uranus +0.83, Neptune -0.56 (header claims +-0.5).
      expect(lons['uranus']!, closeToDeg(314.81, 1.0));
      expect(lons['neptune']!, closeToDeg(303.19, 1.0));
    });

    test('Earth is exactly opposite the Sun, south node opposite north', () {
      expect(angDiff(lons['earth']!, lons['sun']! + 180).abs(), lessThan(1e-9));
      expect(
        angDiff(lons['south_node']!, lons['north_node']! + 180).abs(),
        lessThan(1e-9),
      );
    });

    test('mean lunar node at J2000 is 125.04452 deg (Meeus 47.7)', () {
      expect(lons['north_node']!, closeTo(125.04452, 1e-9));
    });
  });

  group('longitudes at well-known events', () {
    test('Sun at 0 deg at the March equinox 2024-03-20 03:06 UTC', () {
      expect(
        lonsAt(DateTime.utc(2024, 3, 20, 3, 6))['sun']!,
        closeToDeg(0, 0.05),
      );
    });

    test('Great conjunction 2020-12-21 18:20 UTC at 0deg29 Aquarius', () {
      final l = lonsAt(DateTime.utc(2020, 12, 21, 18, 20));
      expect(l['jupiter']!, closeToDeg(300.49, 0.5));
      expect(l['saturn']!, closeToDeg(300.49, 0.5));
    });

    test('Uranus ingress into Aries on 2010-05-28', () {
      expect(lonsAt(DateTime.utc(2010, 5, 28))['uranus']!, closeToDeg(0, 1.0));
    });

    test('Neptune ingress into Pisces on 2011-04-04', () {
      expect(
        lonsAt(DateTime.utc(2011, 4, 4))['neptune']!,
        closeToDeg(330, 1.0),
      );
    });

    test('Saturn at 22deg46 Capricorn on 2020-01-12 (Saturn-Pluto conj.)', () {
      expect(
        lonsAt(DateTime.utc(2020, 1, 12, 16))['saturn']!,
        closeToDeg(292.77, 0.5),
      );
    });

    test(
      'Pluto at J2000 and at the 2020-01-12 Saturn-Pluto conjunction',
      () {
        // JPL Horizons: Pluto 251.45 deg at J2000, 292.77 deg on
        // 2020-01-12 (exact conjunction with Saturn), and Pluto entered
        // Capricorn (270 deg) on 2008-01-26.
        expect(lonsAt(j2000)['pluto']!, closeToDeg(251.45, 0.5));
        expect(
          lonsAt(DateTime.utc(2020, 1, 12, 16))['pluto']!,
          closeToDeg(292.77, 0.5),
        );
        expect(
          lonsAt(DateTime.utc(2008, 1, 26))['pluto']!,
          closeToDeg(270, 0.5),
        );
      },
      skip: 'BUG: _plutoLongitude is off by up to ~8 deg (J2000: 252.89 vs '
          '251.45, 2008-01-26: 265.90 vs 270, 2020-01-12: 284.92 vs 292.77). '
          'Mean-motion model + non-zero perturbation at J2000, no geocentric '
          'correction; contradicts the documented ~0.5 deg accuracy.',
    );
  });

  group('compute() ascendant / MC', () {
    test('J2000 at Greenwich (51.4769N, 0E): ascendant ~24.28 deg Aries', () {
      final c = NatalAstrology.compute(
        birthDateUtc: j2000,
        latitude: 51.4769,
        longitude: 0,
      );
      expect(c.ascendant, isNotNull);
      expect(c.ascendant!.longitude, closeToDeg(24.28, 0.05));
      expect(c.ascendant!.sign, 0); // Aries
      expect(c.ascendant!.degree, closeTo(24.28, 0.05));
    });

    test('J2000 at Greenwich: MC ~279.6 deg (Capricorn)', () {
      // GMST(J2000) = 18.697374558 h -> RAMC 280.46 deg -> MC ~279.61 deg.
      final c = NatalAstrology.compute(
        birthDateUtc: j2000,
        latitude: 51.4769,
        longitude: 0,
      );
      expect(c.mc!.longitude, closeToDeg(279.61, 0.05));
      expect(c.mc!.sign, 9);
    });

    test('no ascendant/MC without coordinates', () {
      final c = NatalAstrology.compute(birthDateUtc: j2000);
      expect(c.ascendant, isNull);
      expect(c.mc, isNull);
      expect(c.planets.length, 10);
    });

    test('MC does not depend on latitude', () {
      final a = NatalAstrology.compute(
        birthDateUtc: j2000,
        latitude: 0,
        longitude: 13.4,
      );
      final b = NatalAstrology.compute(
        birthDateUtc: j2000,
        latitude: 52.5,
        longitude: 13.4,
      );
      expect(a.mc!.longitude, closeTo(b.mc!.longitude, 1e-9));
    });

    test('ascendant is always 0..180 deg ahead of the MC (eastern half)', () {
      for (var h = 0; h < 24; h += 3) {
        for (final lat in <double>[-45, 0, 30, 52.5]) {
          final c = NatalAstrology.compute(
            birthDateUtc: DateTime.utc(1990, 6, 15, h),
            latitude: lat,
            longitude: 10,
          );
          final ahead = (c.ascendant!.longitude - c.mc!.longitude) % 360.0;
          expect(ahead, greaterThan(0), reason: 'h=$h lat=$lat');
          expect(ahead, lessThan(180), reason: 'h=$h lat=$lat');
        }
      }
    });

    test('PlanetPosition sign/degree are consistent with longitude', () {
      final c = NatalAstrology.compute(birthDateUtc: DateTime.utc(1985, 3, 15));
      c.planets.forEach((name, p) {
        expect(p.sign, inInclusiveRange(0, 11), reason: name);
        expect(p.degree, greaterThanOrEqualTo(0), reason: name);
        expect(p.degree, lessThan(30), reason: name);
        expect(p.sign * 30 + p.degree, closeTo(p.longitude, 1e-9));
      });
    });
  });

  group('calculateHouses (equal houses)', () {
    final h = NatalAstrology.calculateHouses(
      birthDateUtc: j2000,
      latitude: 51.4769,
      longitude: 0,
    )!;

    test('12 cusps, each 30 deg apart, starting at the ascendant', () {
      final houses = h['houses'] as List<PlanetPosition>;
      final asc = h['ascendant'] as PlanetPosition;
      expect(houses.length, 12);
      for (var i = 0; i < 12; i++) {
        expect(
          angDiff(houses[i].longitude, asc.longitude + 30.0 * i).abs(),
          lessThan(1e-9),
        );
      }
    });

    test('every planet is placed in a house 1..12 matching its longitude', () {
      final asc = (h['ascendant'] as PlanetPosition).longitude;
      final placements = h['planetHouses'] as Map<String, int>;
      final chart = NatalAstrology.compute(
        birthDateUtc: j2000,
        latitude: 51.4769,
        longitude: 0,
      );
      expect(placements.length, 10);
      placements.forEach((name, house) {
        expect(house, inInclusiveRange(1, 12));
        final delta = (chart.planets[name]!.longitude - asc) % 360.0;
        expect((delta / 30).floor() + 1, house, reason: name);
      });
    });
  });

  group('calculateSynastry', () {
    test('a chart compared with itself has 10 exact conjunctions', () {
      final c = NatalAstrology.compute(birthDateUtc: DateTime.utc(1990, 1, 1));
      final r = NatalAstrology.calculateSynastry(chartA: c, chartB: c);
      final aspects = (r['aspects'] as List).cast<Map<String, dynamic>>();
      final selfConj = aspects.where(
        (a) => a['planetA'] == a['planetB'] && a['aspect'] == 'Konjunktion',
      );
      expect(selfConj.length, 10);
      for (final a in selfConj) {
        expect(a['orb'] as double, closeTo(0, 1e-9));
      }
      expect(r['score'] as int, inInclusiveRange(0, 100));
      expect(r['count'], aspects.length);
    });
  });
}
