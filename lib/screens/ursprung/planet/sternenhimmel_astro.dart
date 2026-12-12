// Sternenhimmel heute – reine Dart-Berechnungen (keine Flutter-Abhängigkeit).
//
// Sonne:  Jean Meeus, "Astronomical Algorithms" (2. Aufl.), Kap. 25
//         (Genauigkeit etwa 0,01 Grad).
// Mond:   Meeus Kap. 47, Reihen 47.A/47.B auf die größten Glieder gekürzt
//         (Genauigkeit wenige Hundertstel Grad).
// Auf-/Untergang: Höhe über die lokale Tageszeit in 10-Minuten-Schritten
//         abtasten und Nulldurchgänge per Bisektion auf Sekunden genau
//         bestimmen. Schwellen nach Meeus Kap. 15: Sonne −0,833 Grad,
//         Mond 0,7275·Parallaxe − 0,5667 Grad.
// Mondphasen: Elongation Mond−Sonne (0 = Neumond, 180 = Vollmond).
//
// Alle Zeiten werden als UTC-[DateTime] geliefert; die Oberfläche zeigt sie
// in der lokalen Zeit des Geräts an.

import 'dart:math' as math;

const double _rad = math.pi / 180.0;

/// TT − UT in Sekunden (gemessener Wert um 2024–2026, ändert sich kaum).
const double _deltaTSeconds = 69.2;

double _norm360(double x) {
  final y = x % 360.0;
  return y < 0 ? y + 360.0 : y;
}

double _wrap180(double x) {
  final y = _norm360(x);
  return y > 180.0 ? y - 360.0 : y;
}

/// Julianisches Datum (UT) eines Zeitpunkts.
double julianDay(DateTime t) =>
    t.toUtc().millisecondsSinceEpoch / 86400000.0 + 2440587.5;

DateTime _fromMs(double ms) =>
    DateTime.fromMillisecondsSinceEpoch(ms.round(), isUtc: true);

double _centuriesTT(double jd) =>
    (jd + _deltaTSeconds / 86400.0 - 2451545.0) / 36525.0;

/// Ekliptikale Position (scheinbar, Äquinoktium des Datums).
class EclipticPosition {
  const EclipticPosition(this.longitude, this.latitude, this.distanceKm);

  /// Grad, 0..360.
  final double longitude;

  /// Grad.
  final double latitude;
  final double distanceKm;
}

/// Position am Himmel eines Beobachters.
class HorizontalPosition {
  const HorizontalPosition(this.altitude, this.azimuth);

  /// Höhe über dem Horizont in Grad (ohne Refraktion).
  final double altitude;

  /// Azimut in Grad, 0 = Nord, 90 = Ost.
  final double azimuth;
}

double _nutationLongitude(double t) {
  final omega = 125.04452 - 1934.136261 * t;
  return -0.00478 * math.sin(omega * _rad);
}

double _obliquity(double t) {
  final omega = 125.04452 - 1934.136261 * t;
  return 23.439291 - 0.0130042 * t + 0.00256 * math.cos(omega * _rad);
}

/// Sonne nach Meeus Kap. 25.
EclipticPosition sunPosition(DateTime time) {
  final t = _centuriesTT(julianDay(time));
  final l0 = 280.46646 + 36000.76983 * t + 0.0003032 * t * t;
  final m = 357.52911 + 35999.05029 * t - 0.0001537 * t * t;
  final c = (1.914602 - 0.004817 * t - 0.000014 * t * t) * math.sin(m * _rad) +
      (0.019993 - 0.000101 * t) * math.sin(2 * m * _rad) +
      0.000289 * math.sin(3 * m * _rad);
  final e = 0.016708634 - 0.000042037 * t;
  final v = m + c;
  final rAu = 1.000001018 * (1 - e * e) / (1 + e * math.cos(v * _rad));
  final lambda = _norm360(l0 + c - 0.00569 + _nutationLongitude(t));
  return EclipticPosition(lambda, 0, rAu * 149597870.7);
}

// Meeus Tabelle 47.A: D, M, M', F, Σl (1e-6 Grad), Σr (1e-3 km).
const List<List<int>> _moonLr = [
  [0, 0, 1, 0, 6288774, -20905355],
  [2, 0, -1, 0, 1274027, -3699111],
  [2, 0, 0, 0, 658314, -2955968],
  [0, 0, 2, 0, 213618, -569925],
  [0, 1, 0, 0, -185116, 48888],
  [0, 0, 0, 2, -114332, -3149],
  [2, 0, -2, 0, 58793, 246158],
  [2, -1, -1, 0, 57066, -152138],
  [2, 0, 1, 0, 53322, -170733],
  [2, -1, 0, 0, 45758, -204586],
  [0, 1, -1, 0, -40923, -129620],
  [1, 0, 0, 0, -34720, 108743],
  [0, 1, 1, 0, -30383, 104755],
  [2, 0, 0, -2, 15327, 10321],
  [0, 0, 1, 2, -12528, 0],
  [0, 0, 1, -2, 10980, 79661],
  [4, 0, -1, 0, 10675, -34782],
  [0, 0, 3, 0, 10034, -23210],
  [4, 0, -2, 0, 8548, -21636],
  [2, 1, -1, 0, -7888, 24208],
  [2, 1, 0, 0, -6766, 30824],
  [1, 0, -1, 0, -5163, -8379],
  [1, 1, 0, 0, 4987, -16675],
  [2, -1, 1, 0, 4036, -12831],
  [2, 0, 2, 0, 3994, -10445],
  [4, 0, 0, 0, 3861, -11650],
  [2, 0, -3, 0, 3665, 14403],
  [0, 1, -2, 0, -2689, -7003],
  [2, 0, -1, 2, -2602, 0],
  [2, -1, -2, 0, 2390, 10056],
  [1, 0, 1, 0, -2348, 6322],
  [2, -2, 0, 0, 2236, -9884],
  [0, 1, 2, 0, -2120, 5751],
  [0, 2, 0, 0, -2069, 0],
];

// Meeus Tabelle 47.B: D, M, M', F, Σb (1e-6 Grad).
const List<List<int>> _moonB = [
  [0, 0, 0, 1, 5128122],
  [0, 0, 1, 1, 280602],
  [0, 0, 1, -1, 277693],
  [2, 0, 0, -1, 173237],
  [2, 0, -1, 1, 55413],
  [2, 0, -1, -1, 46271],
  [2, 0, 0, 1, 32573],
  [0, 0, 2, 1, 17198],
  [2, 0, 1, -1, 9266],
  [0, 0, 2, -1, 8822],
  [2, -1, 0, -1, 8216],
  [2, 0, -2, -1, 4324],
  [2, 0, 1, 1, 4200],
  [2, 1, 0, -1, -3359],
  [2, -1, -1, 1, 2463],
  [2, -1, 0, 1, 2211],
  [2, -1, -1, -1, 2065],
  [0, 1, -1, -1, -1870],
  [4, 0, -1, -1, 1828],
  [0, 1, 0, 1, -1794],
  [0, 0, 0, 3, -1749],
  [0, 1, -1, 1, -1565],
  [1, 0, 0, 1, -1491],
  [0, 1, 1, 1, -1475],
  [0, 1, 1, -1, -1410],
  [0, 1, 0, -1, -1344],
  [1, 0, 0, -1, -1335],
  [0, 0, 3, 1, 1107],
  [4, 0, 0, -1, 1021],
  [4, 0, -1, 1, 833],
];

/// Mond nach Meeus Kap. 47 (gekürzt).
EclipticPosition moonPosition(DateTime time) {
  final t = _centuriesTT(julianDay(time));
  final lp = _norm360(218.3164477 + 481267.88123421 * t - 0.0015786 * t * t);
  final d = _norm360(297.8501921 + 445267.1114034 * t - 0.0018819 * t * t);
  final m = _norm360(357.5291092 + 35999.0502909 * t - 0.0001536 * t * t);
  final mp = _norm360(134.9633964 + 477198.8675055 * t + 0.0087414 * t * t);
  final f = _norm360(93.2720950 + 483202.0175233 * t - 0.0036539 * t * t);
  final a1 = _norm360(119.75 + 131.849 * t);
  final a2 = _norm360(53.09 + 479264.290 * t);
  final a3 = _norm360(313.45 + 481266.484 * t);
  final e = 1 - 0.002516 * t - 0.0000074 * t * t;

  double ecc(int mCoef) {
    final a = mCoef.abs();
    if (a == 1) return e;
    if (a == 2) return e * e;
    return 1;
  }

  var sl = 0.0;
  var sr = 0.0;
  for (final row in _moonLr) {
    final arg = (row[0] * d + row[1] * m + row[2] * mp + row[3] * f) * _rad;
    final k = ecc(row[1]);
    sl += row[4] * k * math.sin(arg);
    sr += row[5] * k * math.cos(arg);
  }
  var sb = 0.0;
  for (final row in _moonB) {
    final arg = (row[0] * d + row[1] * m + row[2] * mp + row[3] * f) * _rad;
    sb += row[4] * ecc(row[1]) * math.sin(arg);
  }
  sl += 3958 * math.sin(a1 * _rad) +
      1962 * math.sin((lp - f) * _rad) +
      318 * math.sin(a2 * _rad);
  sb += -2235 * math.sin(lp * _rad) +
      382 * math.sin(a3 * _rad) +
      175 * math.sin((a1 - f) * _rad) +
      175 * math.sin((a1 + f) * _rad) +
      127 * math.sin((lp - mp) * _rad) -
      115 * math.sin((lp + mp) * _rad);

  final lambda = _norm360(lp + sl / 1e6 + _nutationLongitude(t));
  return EclipticPosition(lambda, sb / 1e6, 385000.56 + sr / 1000.0);
}

double _gmstDegrees(double jd) {
  final t = (jd - 2451545.0) / 36525.0;
  return _norm360(280.46061837 +
      360.98564736629 * (jd - 2451545.0) +
      0.000387933 * t * t -
      t * t * t / 38710000.0);
}

/// Umrechnung ekliptikal → Horizont für einen Beobachter.
HorizontalPosition horizontalPosition(
    EclipticPosition p, DateTime time, double lat, double lon) {
  final jd = julianDay(time);
  final eps = _obliquity(_centuriesTT(jd)) * _rad;
  final l = p.longitude * _rad;
  final b = p.latitude * _rad;
  final ra = math.atan2(
      math.sin(l) * math.cos(eps) - math.tan(b) * math.sin(eps), math.cos(l));
  final dec = math.asin(math.sin(b) * math.cos(eps) +
      math.cos(b) * math.sin(eps) * math.sin(l));
  final h = (_gmstDegrees(jd) + lon) * _rad - ra;
  final phi = lat * _rad;
  final alt = math.asin(math.sin(phi) * math.sin(dec) +
      math.cos(phi) * math.cos(dec) * math.cos(h));
  final az = math.atan2(
      math.sin(h), math.cos(h) * math.sin(phi) - math.tan(dec) * math.cos(phi));
  return HorizontalPosition(alt / _rad, _norm360(az / _rad + 180.0));
}

HorizontalPosition sunHorizontal(DateTime time, double lat, double lon) =>
    horizontalPosition(sunPosition(time), time, lat, lon);

HorizontalPosition moonHorizontal(DateTime time, double lat, double lon) =>
    horizontalPosition(moonPosition(time), time, lat, lon);

/// Himmelskörper für Auf- und Untergang.
enum RiseBody { sun, moon }

/// Auf- und Untergang innerhalb eines 24-Stunden-Fensters.
class RiseSet {
  const RiseSet({this.rise, this.set, this.alwaysUp = false});

  /// UTC; null = kein Aufgang im Fenster.
  final DateTime? rise;

  /// UTC; null = kein Untergang im Fenster.
  final DateTime? set;

  /// true, wenn der Körper das ganze Fenster über dem Horizont steht.
  final bool alwaysUp;
}

double _riseFunction(RiseBody body, DateTime t, double lat, double lon) {
  if (body == RiseBody.sun) {
    return sunHorizontal(t, lat, lon).altitude + 0.833;
  }
  final pos = moonPosition(t);
  final parallax = math.asin(6378.14 / pos.distanceKm) / _rad;
  final h0 = 0.7275 * parallax - 0.5667;
  return horizontalPosition(pos, t, lat, lon).altitude - h0;
}

/// Sucht Auf- und Untergang zwischen [startUtc] und [startUtc] + 24 h.
/// Für „heute" übergibt die Oberfläche die lokale Mitternacht.
RiseSet riseSet(RiseBody body, DateTime startUtc, double lat, double lon) {
  const stepMs = 10 * 60 * 1000;
  final start = startUtc.toUtc().millisecondsSinceEpoch.toDouble();
  double f(double ms) => _riseFunction(body, _fromMs(ms), lat, lon);

  DateTime? rise;
  DateTime? set;
  var a = start;
  var fa = f(a);
  final firstAbove = fa >= 0;
  for (var k = 0; k < 144; k++) {
    final b = a + stepMs;
    final fb = f(b);
    if ((fa < 0) != (fb < 0)) {
      var lo = a;
      var hi = b;
      var flo = fa;
      for (var i = 0; i < 30; i++) {
        final mid = (lo + hi) / 2;
        final fm = f(mid);
        if ((fm < 0) == (flo < 0)) {
          lo = mid;
          flo = fm;
        } else {
          hi = mid;
        }
      }
      final when = _fromMs((lo + hi) / 2);
      if (fa < 0) {
        rise ??= when;
      } else {
        set ??= when;
      }
    }
    a = b;
    fa = fb;
  }
  return RiseSet(
    rise: rise,
    set: set,
    alwaysUp: rise == null && set == null && firstAbove,
  );
}

/// Elongation Mond − Sonne in Grad (0..360). 0 = Neumond, 180 = Vollmond.
double moonElongation(DateTime time) =>
    _norm360(moonPosition(time).longitude - sunPosition(time).longitude);

/// Beleuchteter Anteil der Mondscheibe (0..1), Meeus Kap. 48.
double moonIlluminatedFraction(DateTime time) {
  final s = sunPosition(time);
  final m = moonPosition(time);
  final psi = math.acos(math.cos(m.latitude * _rad) *
      math.cos((m.longitude - s.longitude) * _rad));
  final i = math.atan2(s.distanceKm * math.sin(psi),
      m.distanceKm - s.distanceKm * math.cos(psi));
  return (1 + math.cos(i)) / 2;
}

/// Nächster Zeitpunkt nach [fromUtc], an dem die Elongation [targetDegrees]
/// erreicht (0 Neumond, 90 erstes Viertel, 180 Vollmond, 270 letztes Viertel).
DateTime? nextMoonPhase(DateTime fromUtc, double targetDegrees) {
  double g(double ms) =>
      _wrap180(moonElongation(_fromMs(ms)) - targetDegrees);
  const stepMs = 6 * 3600 * 1000;
  var a = fromUtc.toUtc().millisecondsSinceEpoch.toDouble();
  var ga = g(a);
  for (var k = 0; k < 160; k++) {
    final b = a + stepMs;
    final gb = g(b);
    // Vorzeichenwechsel von − nach + (kein Sprung über ±180).
    if (ga < 0 && gb >= 0 && gb - ga < 90) {
      var lo = a;
      var hi = b;
      for (var i = 0; i < 40; i++) {
        final mid = (lo + hi) / 2;
        if (g(mid) < 0) {
          lo = mid;
        } else {
          hi = mid;
        }
      }
      return _fromMs((lo + hi) / 2);
    }
    a = b;
    ga = gb;
  }
  return null;
}

/// Zusammengefasster Mondzustand.
class MoonPhaseInfo {
  const MoonPhaseInfo({
    required this.elongation,
    required this.illumination,
    required this.waxing,
    required this.name,
  });

  final double elongation;

  /// 0..1
  final double illumination;
  final bool waxing;

  /// Deutscher Phasenname.
  final String name;

  int get illuminationPercent => (illumination * 100).round();
}

/// Deutscher Name der Mondphase. Die vier Hauptphasen gelten etwa einen Tag
/// vor und nach dem exakten Zeitpunkt (±12 Grad Elongation).
String moonPhaseName(double elongation) {
  final e = _norm360(elongation);
  const window = 12.0;
  if (e < window || e > 360 - window) return 'Neumond';
  if ((e - 90).abs() <= window) return 'Erstes Viertel';
  if ((e - 180).abs() <= window) return 'Vollmond';
  if ((e - 270).abs() <= window) return 'Letztes Viertel';
  if (e < 90) return 'Zunehmende Sichel';
  if (e < 180) return 'Zunehmender Mond';
  if (e < 270) return 'Abnehmender Mond';
  return 'Abnehmende Sichel';
}

MoonPhaseInfo moonPhase(DateTime time) {
  final e = moonElongation(time);
  return MoonPhaseInfo(
    elongation: e,
    illumination: moonIlluminatedFraction(time),
    waxing: e < 180,
    name: moonPhaseName(e),
  );
}

/// Ganze Kalendertage von [today] bis zum nächsten Termin [month]/[day]
/// (0 = heute). Liegt der Termin dieses Jahr schon zurück, zählt das
/// nächste Jahr.
int daysUntilAnnual(DateTime today, int month, int day) {
  final t = DateTime.utc(today.year, today.month, today.day);
  var target = DateTime.utc(today.year, month, day);
  if (target.isBefore(t)) target = DateTime.utc(today.year + 1, month, day);
  return target.difference(t).inDays;
}
