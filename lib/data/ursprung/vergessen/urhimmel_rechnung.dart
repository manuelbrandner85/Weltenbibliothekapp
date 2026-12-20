// Sky over ten thousand years: precession of the axis and proper motion of
// the stars.
//
// Long-term precession after Vondrak, Capitaine, Wallace 2011 (Astronomy &
// Astrophysics 534, A22), valid for 200,000 years either side of J2000.
// Coefficients as in the ERFA library (BSD 3-Clause licence, routines ltpecl
// and ltpequ). Nutation, aberration, parallax and refraction of the stars are
// left out; they stay far below what a phone shows.

import 'dart:math' as math;

import 'urhimmel_sterne.dart';

const double _rad = math.pi / 180;
const double _sek = _rad / 3600;

/// Obliquity at J2000.
const double _eps0 = 84381.406 * _sek;

const List<List<double>> _eklPoly = [
  [5851.607687, -0.1189, -0.00028913, 1.01e-07],
  [-1600.8863, 1.1689818, -2e-07, -4.37e-07],
];
const List<List<double>> _eklPer = [
  [708.15, -5486.751211, -684.66156, 667.66673, -5523.863691],
  [2309.0, -17.127623, 2446.28388, -2354.886252, -549.74745],
  [1620.0, -617.517403, 399.671049, -428.152441, -310.998056],
  [492.2, 413.44294, -356.652376, 376.202861, 421.535876],
  [1183.0, 78.614193, -186.387003, 184.778874, -36.776172],
  [622.0, -180.732815, -316.80007, 335.321713, -145.278396],
  [882.0, -87.676083, 198.296701, -185.138669, -34.74445],
  [547.0, 46.140315, 101.135679, -120.97283, 22.885731],
];
const List<List<double>> _poPoly = [
  [5453.282155, 0.4252841, -0.00037173, -1.52e-07],
  [-73750.93035, -0.7675452, -0.00018725, 2.31e-07],
];
const List<List<double>> _poPer = [
  [256.75, -819.940624, 75004.344875, 81491.287984, 1558.515853],
  [708.15, -8444.676815, 624.033993, 787.163481, 7774.939698],
  [274.2, 2600.009459, 1251.136893, 1251.296102, -2219.534038],
  [241.45, 2755.17563, -1102.212834, -1257.950837, -2523.969396],
  [2309.0, -167.659835, -2660.66498, -2966.79973, 247.850422],
  [492.2, 871.855056, 699.291817, 639.744522, -846.485643],
  [396.1, 44.769698, 153.16722, 131.600209, -1393.124055],
  [288.9, -512.313065, -950.865637, -445.040117, 368.526116],
  [231.1, -819.415595, 499.754645, 584.522874, 749.045012],
  [1610.0, -538.071099, -145.18821, -89.756563, 444.704518],
  [620.0, -189.793622, 558.116553, 524.42963, 235.934465],
  [157.87, -402.922932, -23.923029, -13.549067, 374.049623],
  [220.3, 179.516345, -165.405086, -210.157124, -171.33018],
  [1200.0, -9.814756, 9.344131, -44.919798, -22.899655],
];

typedef Vektor = List<double>;

Vektor _reihe(List<List<double>> poly, List<List<double>> per, double t) {
  var a = 0.0, b = 0.0;
  for (final r in per) {
    final w = 2 * math.pi * t / r[0];
    final s = math.sin(w), c = math.cos(w);
    a += c * r[1] + s * r[3];
    b += c * r[2] + s * r[4];
  }
  var p = 1.0;
  for (var i = 0; i < 4; i++) {
    a += poly[0][i] * p;
    b += poly[1][i] * p;
    p *= t;
  }
  return [a * _sek, b * _sek];
}

double _punkt(Vektor a, Vektor b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];

Vektor _kreuz(Vektor a, Vektor b) => [
      a[1] * b[2] - a[2] * b[1],
      a[2] * b[0] - a[0] * b[2],
      a[0] * b[1] - a[1] * b[0],
    ];

Vektor _einheit(Vektor a) {
  final n = math.sqrt(_punkt(a, a));
  return [a[0] / n, a[1] / n, a[2] / n];
}

/// Pole of the ecliptic in [jahr] (astronomical count, 1 BC = 0), J2000 frame.
Vektor eklipticPol(double jahr) {
  final pq = _reihe(_eklPoly, _eklPer, (jahr - 2000) / 100);
  final w = math.sqrt(math.max(0, 1 - pq[0] * pq[0] - pq[1] * pq[1]));
  final s = math.sin(_eps0), c = math.cos(_eps0);
  return [pq[0], -pq[1] * c - w * s, -pq[1] * s + w * c];
}

/// Celestial pole in [jahr], J2000 frame.
Vektor himmelsPol(double jahr) {
  final xy = _reihe(_poPoly, _poPer, (jahr - 2000) / 100);
  return [
    xy[0],
    xy[1],
    math.sqrt(math.max(0, 1 - xy[0] * xy[0] - xy[1] * xy[1])),
  ];
}

/// Precession matrix J2000 to equator and equinox of [jahr], row by row.
List<Vektor> praezession(double jahr) {
  final pol = himmelsPol(jahr);
  final fruehling = _einheit(_kreuz(pol, eklipticPol(jahr)));
  return [fruehling, _kreuz(pol, fruehling), pol];
}

/// Tilt of the axis in degrees.
double achsneigung(double jahr) =>
    math.acos(_punkt(himmelsPol(jahr), eklipticPol(jahr)).clamp(-1.0, 1.0)) /
    _rad;

/// One star of the catalogue.
class UrStern {
  UrStern(this.nr, double ra, double de, this.groesse, double pmRa,
      double pmDe, this.farbe)
      : _ort = [
          math.cos(de * _rad) * math.cos(ra * _rad),
          math.cos(de * _rad) * math.sin(ra * _rad),
          math.sin(de * _rad),
        ],
        _weg = [
          _sek *
              (-pmRa * math.sin(ra * _rad) -
                  pmDe * math.sin(de * _rad) * math.cos(ra * _rad)),
          _sek *
              (pmRa * math.cos(ra * _rad) -
                  pmDe * math.sin(de * _rad) * math.sin(ra * _rad)),
          _sek * pmDe * math.cos(de * _rad),
        ];

  /// Number in the Yale Bright Star Catalogue.
  final int nr;
  final double groesse;

  /// Colour index B-V: negative bluish, above 1 reddish.
  final double farbe;
  final Vektor _ort;
  final Vektor _weg;

  /// Direction on the equator of [jahr]; [m] is [praezession] of that year.
  Vektor richtung(double jahr, List<Vektor> m) {
    final t = jahr - 2000;
    final v = _einheit([for (var i = 0; i < 3; i++) _ort[i] + t * _weg[i]]);
    return [_punkt(m[0], v), _punkt(m[1], v), _punkt(m[2], v)];
  }
}

/// Right ascension (0 to 360) and declination in degrees.
Vektor gradAus(Vektor v) => [
      (math.atan2(v[1], v[0]) / _rad) % 360,
      math.asin(v[2].clamp(-1.0, 1.0)) / _rad,
    ];

final List<UrStern> urhimmelSterne = [
  for (final z in urhimmelSterneRoh.split(';'))
    if (z.isNotEmpty) _stern(z.split(',')),
];

UrStern _stern(List<String> f) {
  double d(int i) => double.parse(f[i]);
  return UrStern(int.parse(f[0]), d(1), d(2), d(3), d(4), d(5), d(6));
}

final Map<int, UrStern> urhimmelNachNr = {
  for (final s in urhimmelSterne) s.nr: s,
};

/// Figures: short name to lines of star numbers.
final Map<String, List<List<int>>> urhimmelFiguren = {
  for (final z in urhimmelFigurenRoh.split(';'))
    if (z.contains(':'))
      z.split(':').first: [
        for (final l in z.split(':').last.split('/'))
          [for (final n in l.split('-')) int.parse(n)],
      ],
};

/// Height and azimuth (north 0, east 90) in degrees for a direction on the
/// equator, seen from [breite] when the sky stands at [sternzeit] degrees.
Vektor horizont(Vektor r, double breite, double sternzeit) {
  final s = math.sin(sternzeit * _rad), c = math.cos(sternzeit * _rad);
  // x to the south point of the equator, y to the east.
  final x = r[0] * c + r[1] * s;
  final y = -r[0] * s + r[1] * c;
  final sb = math.sin(breite * _rad), cb = math.cos(breite * _rad);
  final nord = r[2] * cb - x * sb;
  final oben = r[2] * sb + x * cb;
  return [
    math.asin(oben.clamp(-1.0, 1.0)) / _rad,
    (math.atan2(y, nord) / _rad) % 360,
  ];
}

/// Azimuth where something of declination [dekl] rises. The limb of the sun
/// shows at a height of -0.833 degrees. Null when it never rises or sets.
double? aufgang(double breite, double dekl, {double hoehe = -0.833}) {
  final b = breite * _rad, h = hoehe * _rad;
  final c = (math.sin(dekl * _rad) - math.sin(b) * math.sin(h)) /
      (math.cos(b) * math.cos(h));
  return c.abs() > 1 ? null : math.acos(c) / _rad;
}

/// Distance of a star from the celestial pole in degrees.
double polAbstand(int nr, double jahr) =>
    90 -
    gradAus(urhimmelNachNr[nr]!.richtung(jahr, praezession(jahr)))[1];

/// Star down to [bis] magnitude nearest to the pole in [jahr].
UrStern naechsterPolstern(double jahr, {double bis = 3.8}) {
  final m = praezession(jahr);
  return urhimmelSterne
      .where((s) => s.groesse <= bis)
      .reduce((a, b) =>
          a.richtung(jahr, m)[2] >= b.richtung(jahr, m)[2] ? a : b);
}

/// Astronomical year as people say it: 0 is 1 v. Chr.
String jahrText(num jahr) {
  final j = jahr.round();
  return j > 0 ? '$j n. Chr.' : '${1 - j} v. Chr.';
}
