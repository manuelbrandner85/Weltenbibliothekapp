// Moments when the sun reaches a given ecliptic longitude, and the small
// difference between dynamical and civil time. Shared by the Chinese
// calendar and the yearly horoscope.

import 'moon_calculator.dart';

/// Difference TT minus UT in seconds (observed until 2020, then the usual
/// estimate), every ten years from 1900 to 2100.
const _deltaT = [
  -3, 10, 21, 24, 24, 29, 33, 40, 51, 57, 64, //
  66, 69, 74, 83, 93, 105, 120, 140, 165, 203,
];

double deltaTDays(double jd) {
  final year = 2000 + (jd - 2451545.0) / 365.25;
  final at = ((year - 1900) / 10).clamp(0.0, 20.0);
  final i = at.floor().clamp(0, 19);
  return (_deltaT[i] + (_deltaT[i + 1] - _deltaT[i]) * (at - i)) / 86400.0;
}

/// UTC moment nearest to [nearUtc] when the sun stands at [longitude]
/// degrees. The solar longitude is good to about 0.01 degrees, so the moment
/// is good to about 15 minutes.
DateTime sonneBei(double longitude, DateTime nearUtc) {
  var jd = julianDayFromUtc(nearUtc);
  for (var i = 0; i < 12; i++) {
    final diff = (longitude - sunEclipticLongitude(jd) + 540.0) % 360.0 - 180.0;
    jd += diff * 365.2422 / 360.0;
    if (diff.abs() < 1e-7) break;
  }
  return utcFromJulianDay(jd - deltaTDays(jd));
}

/// Chronological Julian day number of a calendar date (2000-01-01 is
/// 2451545). Only year, month and day of [date] count.
int julianischerTag(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
        86400000 +
    2440588;

DateTime datumVonTag(int jdn) =>
    DateTime.utc(1970).add(Duration(days: jdn - 2440588));
