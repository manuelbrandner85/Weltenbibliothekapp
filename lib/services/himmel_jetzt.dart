// What stands in the sky right now at one place, computed on the phone:
// Sun, Moon and planets from the app's ephemeris, plus the brightest fixed
// stars from their catalogue positions. Accurate to about a degree, enough
// to know where to look.

import 'dart:math' as math;

import 'natal_astrology_service.dart';

const _rad = math.pi / 180;

class HimmelsObjekt {
  const HimmelsObjekt(this.name, this.art, this.hoehe, this.richtung);

  final String name;

  /// 'sonne', 'mond', 'planet' or 'stern'.
  final String art;

  /// Height above the horizon in degrees.
  final double hoehe;

  /// Compass direction in degrees, 0 = north, 90 = east.
  final double richtung;

  String get himmelsrichtung => kompass(richtung);
}

const _planetNamen = {
  'sun': ('Sonne', 'sonne'),
  'moon': ('Mond', 'mond'),
  'mercury': ('Merkur', 'planet'),
  'venus': ('Venus', 'planet'),
  'mars': ('Mars', 'planet'),
  'jupiter': ('Jupiter', 'planet'),
  'saturn': ('Saturn', 'planet'),
};

/// Brightest stars, right ascension and declination J2000 in degrees
/// (Hipparcos catalogue).
const helleSterne = <(String, double, double)>[
  ('Sirius', 101.287, -16.716),
  ('Arktur', 213.915, 19.182),
  ('Wega', 279.234, 38.784),
  ('Kapella', 79.172, 45.998),
  ('Rigel', 78.634, -8.202),
  ('Prokyon', 114.825, 5.225),
  ('Beteigeuze', 88.793, 7.407),
  ('Altair', 297.696, 8.868),
  ('Aldebaran', 68.980, 16.509),
  ('Spica', 201.298, -11.161),
  ('Antares', 247.352, -26.432),
  ('Pollux', 116.329, 28.026),
  ('Deneb', 310.358, 45.280),
  ('Regulus', 152.093, 11.967),
  ('Polarstern', 37.955, 89.264),
];

String kompass(double az) {
  const namen = [
    'Norden',
    'Nordosten',
    'Osten',
    'Südosten',
    'Süden',
    'Südwesten',
    'Westen',
    'Nordwesten'
  ];
  return namen[(((az % 360) + 22.5) ~/ 45) % 8];
}

/// Greenwich mean sidereal time in degrees.
double sternzeitGreenwich(double jd) {
  final t = (jd - 2451545.0) / 36525;
  final g = 280.46061837 +
      360.98564736629 * (jd - 2451545.0) +
      0.000387933 * t * t -
      t * t * t / 38710000;
  return ((g % 360) + 360) % 360;
}

/// Right ascension and declination of a point on the ecliptic.
(double, double) ekliptikZuAequator(double lon, {double lat = 0}) {
  const eps = 23.4393 * _rad;
  final l = lon * _rad;
  final b = lat * _rad;
  final ra = math.atan2(
      math.sin(l) * math.cos(eps) - math.tan(b) * math.sin(eps), math.cos(l));
  final dec = math.asin(
      math.sin(b) * math.cos(eps) + math.cos(b) * math.sin(eps) * math.sin(l));
  return (((ra / _rad) % 360 + 360) % 360, dec / _rad);
}

/// Height and compass direction of a star at [ra]/[dec] seen from
/// [lat]/[lng] at Julian day [jd].
(double, double) hoeheRichtung(
    double ra, double dec, double lat, double lng, double jd) {
  final lst = sternzeitGreenwich(jd) + lng;
  final h = (lst - ra) * _rad;
  final d = dec * _rad;
  final p = lat * _rad;
  final alt = math.asin(
      math.sin(p) * math.sin(d) + math.cos(p) * math.cos(d) * math.cos(h));
  final az = math.atan2(-math.cos(d) * math.sin(h),
      math.sin(d) * math.cos(p) - math.cos(d) * math.sin(p) * math.cos(h));
  return (alt / _rad, ((az / _rad) % 360 + 360) % 360);
}

/// Everything above the horizon at [jetzt], highest first.
List<HimmelsObjekt> himmelJetzt(DateTime jetzt, double lat, double lng) {
  final jd = NatalAstrology.julianDayFromUtc(jetzt.toUtc());
  final lons = NatalAstrology.longitudesAtJd(jd);
  final out = <HimmelsObjekt>[];
  for (final e in _planetNamen.entries) {
    final lon = lons[e.key];
    if (lon == null) continue;
    final (ra, dec) = ekliptikZuAequator(lon);
    final (alt, az) = hoeheRichtung(ra, dec, lat, lng, jd);
    out.add(HimmelsObjekt(e.value.$1, e.value.$2, alt, az));
  }
  for (final s in helleSterne) {
    final (alt, az) = hoeheRichtung(s.$2, s.$3, lat, lng, jd);
    out.add(HimmelsObjekt(s.$1, 'stern', alt, az));
  }
  return out.where((o) => o.hoehe > 0).toList()
    ..sort((a, b) => b.hoehe.compareTo(a.hoehe));
}
