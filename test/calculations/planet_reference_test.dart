import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/natal_astrology_service.dart';

// Reference: JPL Horizons, geocentric apparent ecliptic longitude of date
// (observer table, quantity 31), fetched 2026-12-07.
final _reference = <DateTime, Map<String, double>>{
  DateTime.utc(1950, 3, 15, 0): {
    'sun': 353.840,
    'moon': 311.981,
    'mercury': 342.006,
    'venus': 311.361,
    'mars': 185.147,
    'jupiter': 323.564,
    'saturn': 165.432,
    'uranus': 90.950,
    'neptune': 196.587,
    'pluto': 136.196,
  },
  DateTime.utc(1965, 8, 2, 12): {
    'sun': 129.969,
    'moon': 198.638,
    'mercury': 150.073,
    'venus': 159.522,
    'mars': 198.954,
    'jupiter': 82.741,
    'saturn': 346.233,
    'uranus': 163.023,
    'neptune': 227.236,
    'pluto': 164.832,
  },
  DateTime.utc(1978, 11, 20, 6): {
    'sun': 237.556,
    'moon': 118.940,
    'mercury': 259.428,
    'venus': 218.754,
    'mars': 253.223,
    'jupiter': 129.008,
    'saturn': 162.856,
    'uranus': 227.390,
    'neptune': 257.282,
    'pluto': 198.123,
  },
  DateTime.utc(1990, 1, 15, 7): {
    'sun': 294.866,
    'moon': 164.892,
    'mercury': 281.498,
    'venus': 300.809,
    'mars': 259.761,
    'jupiter': 93.391,
    'saturn': 287.290,
    'uranus': 276.601,
    'neptune': 282.558,
    'pluto': 227.424,
  },
  DateTime.utc(2005, 6, 30, 18): {
    'sun': 99.028,
    'moon': 33.376,
    'mercury': 123.604,
    'venus': 123.042,
    'mars': 12.721,
    'jupiter': 189.878,
    'saturn': 117.995,
    'uranus': 340.666,
    'neptune': 317.165,
    'pluto': 262.748,
  },
  DateTime.utc(2026, 12, 7, 0): {
    'sun': 254.878,
    'moon': 232.337,
    'mercury': 240.974,
    'venus': 211.765,
    'mars': 154.051,
    'jupiter': 146.965,
    'saturn': 7.946,
    'uranus': 63.215,
    'neptune': 1.623,
    'pluto': 303.689,
  },
};

// Osculating lunar node, ecliptic J2000 (Horizons elements table).
const _nodesJ2000 = <double>[8.166, 72.455, 174.695, 316.718, 19.380, 322.857];

const _tolerance = <String, double>{
  'sun': 0.02,
  'moon': 0.1,
  'mercury': 0.02,
  'venus': 0.03,
  'mars': 0.04,
  'jupiter': 0.1,
  'saturn': 0.2,
  'uranus': 0.05,
  'neptune': 0.03,
  'pluto': 0.1,
};

double _diff(double a, double b) {
  final d = (a - b) % 360.0;
  return d > 180 ? 360 - d : d;
}

void main() {
  test('all bodies match JPL Horizons from 1950 to 2026', () {
    _reference.forEach((date, expected) {
      final lons = NatalAstrology.longitudesAtJd(
        NatalAstrology.julianDayFromUtc(date),
      );
      expected.forEach((body, lon) {
        expect(
          _diff(lons[body]!, lon),
          lessThan(_tolerance[body]!),
          reason: '$body $date',
        );
      });
    });
  });

  test('true lunar node matches the osculating node', () {
    var i = 0;
    for (final date in _reference.keys) {
      final jd = NatalAstrology.julianDayFromUtc(date);
      final t = (jd - 2451545.0) / 36525.0;
      final ofDate = _nodesJ2000[i++] + 1.3969713 * t;
      expect(
        _diff(NatalAstrology.longitudesAtJd(jd)['true_north_node']!, ofDate),
        lessThan(0.2),
        reason: '$date',
      );
    }
  });
}
