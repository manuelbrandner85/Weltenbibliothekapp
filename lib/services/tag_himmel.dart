// Sky of the day, computed on the phone: sunrise and sunset (NOAA solar
// calculator), the planetary hour of the Chaldean order, and the moon phase
// from moon_calculator.dart. No network needed.

import 'dart:math' as math;

import 'moon_calculator.dart';

const _rad = math.pi / 180.0;

/// Sunrise and sunset in UTC. Null where the sun does not rise or set.
class SonnenZeiten {
  const SonnenZeiten(this.aufgang, this.untergang);
  final DateTime aufgang;
  final DateTime untergang;
}

/// Sunrise and sunset on the UTC calendar day of [day] at [lat]/[lng].
/// Accuracy about one minute between the polar circles.
SonnenZeiten? sonnenZeiten(DateTime day, double lat, double lng) {
  final d = DateTime.utc(day.year, day.month, day.day);
  final rise = _sunEvent(d, lat, lng, true);
  final set = _sunEvent(d, lat, lng, false);
  if (rise == null || set == null) return null;
  return SonnenZeiten(rise, set);
}

DateTime? _sunEvent(DateTime dayUtc, double lat, double lng, bool rise) {
  // NOAA: fractional year, equation of time and declination at local noon.
  final doy = dayUtc.difference(DateTime.utc(dayUtc.year)).inDays + 1;
  final daysInYear = DateTime.utc(dayUtc.year, 12, 31)
          .difference(DateTime.utc(dayUtc.year))
          .inDays +
      1;
  var minutes = 720.0 - 4 * lng;
  for (var i = 0; i < 2; i++) {
    final g = 2 * math.pi / daysInYear * (doy - 1 + (minutes / 60 - 12) / 24);
    final eqTime = 229.18 *
        (0.000075 +
            0.001868 * math.cos(g) -
            0.032077 * math.sin(g) -
            0.014615 * math.cos(2 * g) -
            0.040849 * math.sin(2 * g));
    final decl = 0.006918 -
        0.399912 * math.cos(g) +
        0.070257 * math.sin(g) -
        0.006758 * math.cos(2 * g) +
        0.000907 * math.sin(2 * g) -
        0.002697 * math.cos(3 * g) +
        0.00148 * math.sin(3 * g);
    final cosH =
        math.cos(90.833 * _rad) / (math.cos(lat * _rad) * math.cos(decl)) -
            math.tan(lat * _rad) * math.tan(decl);
    if (cosH < -1 || cosH > 1) return null;
    final ha = math.acos(cosH) / _rad;
    minutes = 720 - 4 * (lng + (rise ? ha : -ha)) - eqTime;
  }
  return dayUtc.add(Duration(seconds: (minutes * 60).round()));
}

/// The seven classical planets in the Chaldean order.
const chaldaeisch = [
  'Saturn',
  'Jupiter',
  'Mars',
  'Sonne',
  'Venus',
  'Merkur',
  'Mond',
];

/// Ruler of the weekday ([DateTime.weekday], 1 = Monday).
String tagesHerrscher(int weekday) => const {
      1: 'Mond',
      2: 'Mars',
      3: 'Merkur',
      4: 'Jupiter',
      5: 'Venus',
      6: 'Saturn',
      7: 'Sonne',
    }[weekday]!;

class Planetenstunde {
  const Planetenstunde({
    required this.planet,
    required this.start,
    required this.ende,
    required this.nacht,
    required this.nummer,
    required this.tagesHerrscher,
  });
  final String planet;

  /// Local time.
  final DateTime start;
  final DateTime ende;
  final bool nacht;

  /// 1 to 12 within day or night.
  final int nummer;
  final String tagesHerrscher;
}

/// Planetary hour at [now] (local time) for the place [lat]/[lng].
/// Day hours split sunrise to sunset in twelve equal parts, night hours
/// sunset to the next sunrise. The first hour after sunrise belongs to the
/// ruler of the weekday; the order then follows [chaldaeisch].
Planetenstunde? planetenstunde(DateTime now, double lat, double lng) {
  final local = now.toLocal();
  final today = DateTime(local.year, local.month, local.day);
  SonnenZeiten? at(DateTime d) =>
      sonnenZeiten(DateTime.utc(d.year, d.month, d.day, 12), lat, lng);
  final t = at(today);
  if (t == null) return null;
  final rise = t.aufgang.toLocal();
  final set = t.untergang.toLocal();

  DateTime dayStart;
  DateTime from;
  DateTime to;
  bool night;
  if (local.isBefore(rise)) {
    final y = at(today.subtract(const Duration(days: 1)));
    if (y == null) return null;
    dayStart = today.subtract(const Duration(days: 1));
    from = y.untergang.toLocal();
    to = rise;
    night = true;
  } else if (local.isBefore(set)) {
    dayStart = today;
    from = rise;
    to = set;
    night = false;
  } else {
    final n = at(today.add(const Duration(days: 1)));
    if (n == null) return null;
    dayStart = today;
    from = set;
    to = n.aufgang.toLocal();
    night = true;
  }
  final span = to.difference(from).inMilliseconds / 12;
  if (span <= 0) return null;
  final idx =
      (local.difference(from).inMilliseconds / span).floor().clamp(0, 11);
  final ruler = tagesHerrscher(dayStart.weekday);
  final first = chaldaeisch.indexOf(ruler);
  final planet = chaldaeisch[(first + idx + (night ? 12 : 0)) % 7];
  final start = from.add(Duration(milliseconds: (span * idx).round()));
  return Planetenstunde(
    planet: planet,
    start: start,
    ende: start.add(Duration(milliseconds: span.round())),
    nacht: night,
    nummer: idx + 1,
    tagesHerrscher: ruler,
  );
}

/// All 24 planetary hours of the day that begins with the sunrise of [day]
/// (local date) at [lat]/[lng]: twelve of the day, then twelve of the night.
/// Empty where the sun does not rise or set.
List<Planetenstunde> planetenstundenAm(DateTime day, double lat, double lng) {
  SonnenZeiten? at(DateTime d) =>
      sonnenZeiten(DateTime.utc(d.year, d.month, d.day, 12), lat, lng);
  final today = at(day);
  final next = at(DateTime(day.year, day.month, day.day + 1));
  if (today == null || next == null) return const [];
  final ruler = tagesHerrscher(day.weekday);
  final first = chaldaeisch.indexOf(ruler);
  final out = <Planetenstunde>[];
  for (final night in const [false, true]) {
    final from = night ? today.untergang : today.aufgang;
    final to = night ? next.aufgang : today.untergang;
    final span = to.difference(from).inMilliseconds / 12;
    if (span <= 0) return const [];
    DateTime at12(int i) =>
        from.add(Duration(milliseconds: (span * i).round())).toLocal();
    for (var i = 0; i < 12; i++) {
      out.add(Planetenstunde(
        planet: chaldaeisch[(first + i + (night ? 12 : 0)) % 7],
        start: at12(i),
        ende: at12(i + 1),
        nacht: night,
        nummer: i + 1,
        tagesHerrscher: ruler,
      ));
    }
  }
  return out;
}

/// Moon phase in four groups for the exercises.
enum MondGruppe { neu, zunehmend, voll, abnehmend }

MondGruppe mondGruppe(String phaseKey) {
  switch (phaseKey) {
    case 'new_moon':
      return MondGruppe.neu;
    case 'full_moon':
      return MondGruppe.voll;
    case 'waxing_crescent':
    case 'first_quarter':
    case 'waxing_gibbous':
      return MondGruppe.zunehmend;
    default:
      return MondGruppe.abnehmend;
  }
}

/// What the sky gives for today.
class HeuteHimmel {
  const HeuteHimmel({
    required this.mond,
    required this.stunde,
    required this.ortGenau,
  });
  final MoonSnapshot mond;
  final Planetenstunde? stunde;

  /// False when the hour was computed for the middle of Germany.
  final bool ortGenau;

  String get mondText =>
      '${mond.phaseLabel}, ${mond.illuminationPercent} beleuchtet, '
      'Mond im ${mond.moonSignName}';

  String? get stundeText => stunde == null
      ? null
      : '${stunde!.planet}-Stunde (${stunde!.nacht ? 'Nacht' : 'Tag'}, '
          '${stunde!.nummer}. Stunde), Tag des ${stunde!.tagesHerrscher}';
}

/// Middle of Germany, used when the phone shares no place.
const double ersatzLat = 51.16;
const double ersatzLng = 10.45;

HeuteHimmel heuteHimmel(DateTime now, {double? lat, double? lng}) {
  final genau = lat != null && lng != null;
  return HeuteHimmel(
    mond: calculateMoonSnapshot(now.toUtc()),
    stunde: planetenstunde(now, lat ?? ersatzLat, lng ?? ersatzLng),
    ortGenau: genau,
  );
}
