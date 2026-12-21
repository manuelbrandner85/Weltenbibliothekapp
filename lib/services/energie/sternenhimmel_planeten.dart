// Places of the sun, moon and planets on the equator of the date.
//
// Longitudes come from the ephemeris of the birth chart (NatalAstrology), the
// moon and the sun of the live sky from sternenhimmel_astro.dart. The birth
// chart needs no ecliptic latitude, the sky and the lines on the world map
// do: it is worked out here from the same JPL orbital elements
// (https://ssd.jpl.nasa.gov/planets/approx_pos.html, table 1, 1800 to 2050).

import 'dart:math' as math;

import '../../screens/ursprung/planet/sternenhimmel_astro.dart';
import '../himmel_jetzt.dart';
import '../natal_astrology_service.dart';

const double _rad = math.pi / 180;

/// Semi-major axis, eccentricity, inclination, mean longitude, longitude of
/// perihelion and of the node at J2000, then the change in a century.
const Map<String, List<List<double>>> _elemente = {
  'earth': [
    [1.00000261, 0.01671123, -0.00001531, 100.46457166, 102.93768193, 0.0],
    [0.00000562, -0.00004392, -0.01294668, 35999.37244981, 0.32327364, 0.0],
  ],
  'mercury': [
    [
      0.38709927,
      0.20563593,
      7.00497902,
      252.25032350,
      77.45779628,
      48.33076593
    ],
    [
      0.00000037,
      0.00001906,
      -0.00594749,
      149472.67411175,
      0.16047689,
      -0.12534081
    ],
  ],
  'venus': [
    [
      0.72333566,
      0.00677672,
      3.39467605,
      181.97909950,
      131.60246718,
      76.67984255
    ],
    [
      0.00000390,
      -0.00004107,
      -0.00078890,
      58517.81538729,
      0.00268329,
      -0.27769418
    ],
  ],
  'mars': [
    [
      1.52371034,
      0.09339410,
      1.84969142,
      -4.55343205,
      -23.94362959,
      49.55953891
    ],
    [
      0.00001847,
      0.00007882,
      -0.00813131,
      19140.30268499,
      0.44441088,
      -0.29257343
    ],
  ],
  'jupiter': [
    [
      5.20288700,
      0.04838624,
      1.30439695,
      34.39644051,
      14.72847983,
      100.47390909
    ],
    [
      -0.00011607,
      -0.00013253,
      -0.00183714,
      3034.74612775,
      0.21252668,
      0.20469106
    ],
  ],
  'saturn': [
    [
      9.53667594,
      0.05386179,
      2.48599187,
      49.95424423,
      92.59887831,
      113.66242448
    ],
    [
      -0.00125060,
      -0.00050991,
      0.00193609,
      1222.49362201,
      -0.41897216,
      -0.28867794
    ],
  ],
  'uranus': [
    [
      19.18916464,
      0.04725744,
      0.77263783,
      313.23810451,
      170.95427630,
      74.01692503
    ],
    [
      -0.00196176,
      -0.00004397,
      -0.00242939,
      428.48202785,
      0.40805281,
      0.04240589
    ],
  ],
  'neptune': [
    [
      30.06992276,
      0.00859048,
      1.77004347,
      -55.12002969,
      44.96476227,
      131.78422574
    ],
    [
      0.00026291,
      0.00005105,
      0.00035372,
      218.45945325,
      -0.32241464,
      -0.00508664
    ],
  ],
  'pluto': [
    [
      39.48211675,
      0.24882730,
      17.14001206,
      238.92903833,
      224.06891629,
      110.30393684
    ],
    [
      -0.00031596,
      0.00005170,
      0.00004818,
      145.20780515,
      -0.04062942,
      -0.01183482
    ],
  ],
};

/// Bodies in the order the pages show them, with their German names.
const Map<String, String> himmelsKoerper = {
  'sun': 'Sonne',
  'moon': 'Mond',
  'mercury': 'Merkur',
  'venus': 'Venus',
  'mars': 'Mars',
  'jupiter': 'Jupiter',
  'saturn': 'Saturn',
  'uranus': 'Uranus',
  'neptune': 'Neptun',
  'pluto': 'Pluto',
};

List<double> _heliozentrisch(String planet, double t) {
  final el = _elemente[planet]!;
  final w = <double>[];
  for (var i = 0; i < 6; i++) {
    w.add(el[0][i] + el[1][i] * t);
  }
  final a = w[0];
  final ecc = w[1];
  final inc = w[2] * _rad;
  final node = w[5] * _rad;
  final arg = w[4] * _rad - node;
  final m = ((w[3] - w[4]) % 360) * _rad;
  var e = m;
  for (var i = 0; i < 12; i++) {
    e -= (e - ecc * math.sin(e) - m) / (1 - ecc * math.cos(e));
  }
  final xo = a * (math.cos(e) - ecc);
  final yo = a * math.sqrt(1 - ecc * ecc) * math.sin(e);
  final cw = math.cos(arg);
  final sw = math.sin(arg);
  final cn = math.cos(node);
  final sn = math.sin(node);
  final ci = math.cos(inc);
  final si = math.sin(inc);
  return [
    (cw * cn - sw * sn * ci) * xo + (-sw * cn - cw * sn * ci) * yo,
    (cw * sn + sw * cn * ci) * xo + (-sw * sn + cw * cn * ci) * yo,
    sw * si * xo + cw * si * yo,
  ];
}

/// Ecliptic latitude of a planet as seen from the earth, in degrees.
double ekliptikBreite(String planet, double jd) {
  final t = (jd - 2451545.0) / 36525;
  final p = _heliozentrisch(planet, t);
  final e = _heliozentrisch('earth', t);
  final x = p[0] - e[0];
  final y = p[1] - e[1];
  final z = p[2] - e[2];
  return math.asin(z / math.sqrt(x * x + y * y + z * z)) / _rad;
}

/// Right ascension and declination of [koerper] in degrees, equator and
/// equinox of the date.
(double, double) koerperOrt(String koerper, DateTime utc) {
  if (koerper == 'sun') {
    return ekliptikZuAequator(sunPosition(utc).longitude);
  }
  if (koerper == 'moon') {
    final m = moonPosition(utc);
    return ekliptikZuAequator(m.longitude, lat: m.latitude);
  }
  final jd = NatalAstrology.julianDayFromUtc(utc);
  return ekliptikZuAequator(NatalAstrology.longitudesAtJd(jd)[koerper]!,
      lat: ekliptikBreite(koerper, jd));
}

/// All bodies at once; the ephemeris is only asked once.
Map<String, (double, double)> alleOrte(DateTime utc) {
  final jd = NatalAstrology.julianDayFromUtc(utc);
  final laengen = NatalAstrology.longitudesAtJd(jd);
  return {
    for (final k in himmelsKoerper.keys)
      k: k == 'sun' || k == 'moon'
          ? koerperOrt(k, utc)
          : ekliptikZuAequator(laengen[k]!, lat: ekliptikBreite(k, jd)),
  };
}

/// Apparent brightness (magnitude) as people see it on average; good enough
/// to size the dot in the sky.
const Map<String, double> planetenHelligkeit = {
  'mercury': 0.2,
  'venus': -4.1,
  'mars': 0.7,
  'jupiter': -2.2,
  'saturn': 0.5,
  'uranus': 5.7,
  'neptune': 7.8,
};
