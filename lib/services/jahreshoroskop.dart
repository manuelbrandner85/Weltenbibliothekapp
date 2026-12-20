// Yearly horoscope (solar return): the sky at the moment when the sun comes
// back to its place at birth.

import 'moon_calculator.dart';
import 'natal_astrology_service.dart';
import 'sonnenlauf.dart';

/// UTC moment of the sun's return in the calendar year [year].
DateTime sonnenrueckkehr(DateTime birthUtc, int year) {
  final jd = julianDayFromUtc(birthUtc);
  final lon = sunEclipticLongitude(jd + deltaTDays(jd));
  // 29 February becomes 1 March here, which is near enough to start.
  return sonneBei(
      lon, DateTime.utc(year, birthUtc.month, birthUtc.day, birthUtc.hour));
}

/// Start of the year of life that runs at [now].
DateTime laufendeRueckkehr(DateTime birthUtc, DateTime now) {
  final n = now.toUtc();
  // Around New Year the return of the next year may already be over.
  for (final year in [n.year + 1, n.year, n.year - 1]) {
    final r = sonnenrueckkehr(birthUtc, year);
    if (!r.isAfter(n)) return r;
  }
  return sonnenrueckkehr(birthUtc, n.year - 2);
}

class Jahreshoroskop {
  const Jahreshoroskop({
    required this.moment,
    required this.aszendent,
    required this.aszendentAndere,
    required this.sonnenhaus,
    required this.mondzeichen,
    required this.mondhaus,
  });

  /// Return in UTC.
  final DateTime moment;

  /// Sign 0..11, null without birth time or place.
  final int? aszendent;

  /// The other sign that is possible because the moment is only good to about
  /// a quarter of an hour, if the ascendant stands near a border.
  final int? aszendentAndere;

  /// Houses 1..12, null without birth time or place.
  final int? sonnenhaus;
  final int? mondhaus;

  /// One sign, or two without a birth time.
  final List<int> mondzeichen;
}

Jahreshoroskop jahreshoroskop({
  required DateTime moment,
  required bool zeitBekannt,
  double? latitude,
  double? longitude,
}) {
  Map<String, dynamic>? housesAt(DateTime t) =>
      zeitBekannt && latitude != null && longitude != null
          ? NatalAstrology.calculateHouses(
              birthDateUtc: t, latitude: latitude, longitude: longitude)
          : null;
  int? rising(DateTime t) =>
      (housesAt(t)?['ascendant'] as PlanetPosition?)?.sign;
  final houses = housesAt(moment);
  final sign = rising(moment);
  int? other;
  for (final m in const [-10, 10]) {
    final s = rising(moment.add(Duration(minutes: m)));
    if (s != sign) other = s;
  }
  final inHouse = houses?['planetHouses'] as Map<String, int>?;
  int moon(DateTime t) => moonEclipticLongitude(julianDayFromUtc(t)) ~/ 30 % 12;
  return Jahreshoroskop(
    moment: moment,
    aszendent: sign,
    aszendentAndere: other,
    sonnenhaus: inHouse?['sun'],
    mondhaus: inHouse?['moon'],
    // Half a day of unknown birth time moves the return by half a day.
    mondzeichen: zeitBekannt
        ? [moon(moment)]
        : {
            moon(moment.subtract(const Duration(hours: 12))),
            moon(moment),
            moon(moment.add(const Duration(hours: 12))),
          }.toList(),
  );
}
