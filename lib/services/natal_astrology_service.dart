// Astrologie-Service für Geburtshoroskop (Tool 1).
//
// Berechnet geozentrische ekliptikale Längen für Sonne, Mond und 8 Planeten
// Sonne, Mond und Pluto nach Meeus (Astronomical Algorithms, 2. Aufl.),
// Merkur bis Neptun aus den JPL-Bahnelementen (gültig 1800-2050).
// Gegen JPL Horizons geprüft (1950-2026, test/calculations/
// planet_reference_test.dart): Sonne ±0.01°, Mond ±0.1°, Merkur bis Jupiter
// ±0.1°, Saturn ±0.2°, Uranus und Neptun ±0.05°.
//
// Aszendent + MC werden mit Greenwich-Siderzeit berechnet, wenn
// Geburtszeit + Längen-/Breiten-Grad gegeben sind.

import 'dart:math' as math;

/// Ergebnis einer Natal-Chart-Berechnung.
class NatalChartResult {
  /// Zeichen (0=Widder ... 11=Fische) und Grad (0–30) im Zeichen
  final Map<String, PlanetPosition> planets;
  final PlanetPosition? ascendant;
  final PlanetPosition? mc;
  final Map<String, dynamic> computation;

  NatalChartResult({
    required this.planets,
    required this.ascendant,
    required this.mc,
    required this.computation,
  });
}

class PlanetPosition {
  final int sign; // 0..11
  final double degree; // 0..30 innerhalb des Zeichens
  final double longitude; // 0..360 absolut
  const PlanetPosition(this.sign, this.degree, this.longitude);

  Map<String, dynamic> toJson() => {
        'sign': sign,
        'degree': degree,
        'longitude': longitude,
      };
}

class NatalAstrology {
  /// Haupt-API. birthDate + optionale Zeit (UTC!) + Lat/Lng/TZ-Offset.
  static NatalChartResult compute({
    required DateTime birthDateUtc,
    double? latitude,
    double? longitude,
  }) {
    final jd = _julianDay(birthDateUtc);
    final t = (jd - 2451545.0) / 36525.0; // julian centuries from J2000

    final sunLon = _normalizeDeg(_sunLongitude(t));
    final moonLon = _normalizeDeg(_moonLongitude(t));
    final mercuryLon = _normalizeDeg(_planetLongitude('mercury', t));
    final venusLon = _normalizeDeg(_planetLongitude('venus', t));
    final marsLon = _normalizeDeg(_planetLongitude('mars', t));
    final jupiterLon = _normalizeDeg(_planetLongitude('jupiter', t));
    final saturnLon = _normalizeDeg(_planetLongitude('saturn', t));
    final uranusLon = _normalizeDeg(_planetLongitude('uranus', t));
    final neptuneLon = _normalizeDeg(_planetLongitude('neptune', t));
    final plutoLon = _normalizeDeg(_plutoLongitude(t));

    PlanetPosition? asc;
    PlanetPosition? mc;
    if (latitude != null && longitude != null) {
      final gmst = _greenwichSiderealTime(jd); // hours
      final lst = (gmst + longitude / 15.0) * 15.0; // degrees east
      final ascLon = _ascendantLongitude(lst, latitude);
      final mcLon = _mcLongitude(lst);
      asc = _toPos(_normalizeDeg(ascLon));
      mc = _toPos(_normalizeDeg(mcLon));
    }

    return NatalChartResult(
      planets: {
        'sun': _toPos(sunLon),
        'moon': _toPos(moonLon),
        'mercury': _toPos(mercuryLon),
        'venus': _toPos(venusLon),
        'mars': _toPos(marsLon),
        'jupiter': _toPos(jupiterLon),
        'saturn': _toPos(saturnLon),
        'uranus': _toPos(uranusLon),
        'neptune': _toPos(neptuneLon),
        'pluto': _toPos(plutoLon),
      },
      ascendant: asc,
      mc: mc,
      computation: {
        'birth_utc': birthDateUtc.toIso8601String(),
        'julian_day': jd,
        't_centuries': t,
        'longitudes': {
          'sun': sunLon,
          'moon': moonLon,
          'mercury': mercuryLon,
          'venus': venusLon,
          'mars': marsLon,
          'jupiter': jupiterLon,
          'saturn': saturnLon,
          'uranus': uranusLon,
          'neptune': neptuneLon,
          'pluto': plutoLon,
          if (asc != null) 'ascendant': asc.longitude,
          if (mc != null) 'mc': mc.longitude,
        },
      },
    );
  }

  /// Roh-Längen aller Planeten zu einem beliebigen Julian Day.
  /// Wird von Human Design für Personality (JD) + Design (JD − 88° Sonnenbogen)
  /// genutzt. Keys: sun, moon, mercury, venus, mars, jupiter, saturn,
  /// uranus, neptune, pluto, earth, north_node, south_node (mittlere Knoten)
  /// und true_north_node (wahrer Knoten, für Human Design).
  static Map<String, double> longitudesAtJd(double jd) {
    final t = (jd - 2451545.0) / 36525.0;
    final sunLon = _normalizeDeg(_sunLongitude(t));
    // Mond-Knoten Ω (mittlerer aufsteigender Knoten, Meeus 47)
    final omegaNode = _normalizeDeg(
      125.04452 - 1934.136261 * t + 0.0020708 * t * t + t * t * t / 450000.0,
    );
    return {
      'sun': sunLon,
      'moon': _normalizeDeg(_moonLongitude(t)),
      'mercury': _normalizeDeg(_planetLongitude('mercury', t)),
      'venus': _normalizeDeg(_planetLongitude('venus', t)),
      'mars': _normalizeDeg(_planetLongitude('mars', t)),
      'jupiter': _normalizeDeg(_planetLongitude('jupiter', t)),
      'saturn': _normalizeDeg(_planetLongitude('saturn', t)),
      'uranus': _normalizeDeg(_planetLongitude('uranus', t)),
      'neptune': _normalizeDeg(_planetLongitude('neptune', t)),
      'pluto': _normalizeDeg(_plutoLongitude(t)),
      'earth': _normalizeDeg(sunLon + 180.0),
      // Nord-Knoten = Ω, Süd-Knoten = Ω + 180°
      'north_node': omegaNode,
      'south_node': _normalizeDeg(omegaNode + 180.0),
      'true_north_node': _normalizeDeg(omegaNode + _trueNodeCorrection(t)),
    };
  }

  /// Abstand des wahren vom mittleren Mondknoten (Meeus Kap. 47, Grad).
  static double _trueNodeCorrection(double t) {
    final d = _rad(297.8501921 + 445267.1114034 * t);
    final m = _rad(357.5291092 + 35999.0502909 * t);
    final mp = _rad(134.9633964 + 477198.8675055 * t);
    final f = _rad(93.2720950 + 483202.0175233 * t);
    return -1.4979 * math.sin(2 * (d - f)) -
        0.1500 * math.sin(m) -
        0.1226 * math.sin(2 * d) +
        0.1176 * math.sin(2 * f) -
        0.0801 * math.sin(2 * (mp - f));
  }

  /// Julian Day aus UTC-DateTime (public helper).
  static double julianDayFromUtc(DateTime utc) => _julianDay(utc);

  // ── helpers ─────────────────────────────────────────────────────

  static PlanetPosition _toPos(double lon) {
    final sign = (lon ~/ 30) % 12;
    final deg = lon - sign * 30;
    return PlanetPosition(sign, deg, lon);
  }

  static double _normalizeDeg(double d) {
    var r = d % 360.0;
    if (r < 0) r += 360.0;
    return r;
  }

  static double _rad(double deg) => deg * math.pi / 180.0;
  static double _deg(double rad) => rad * 180.0 / math.pi;

  /// Julian Day aus UTC-DateTime.
  static double _julianDay(DateTime utc) {
    int y = utc.year;
    int m = utc.month;
    final d =
        utc.day + (utc.hour + utc.minute / 60.0 + utc.second / 3600.0) / 24.0;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        d +
        b -
        1524.5;
  }

  /// Sonnen-Länge (Meeus 25.2).
  static double _sunLongitude(double t) {
    final l0 = 280.46646 + 36000.76983 * t + 0.0003032 * t * t;
    final m = 357.52911 + 35999.05029 * t - 0.0001537 * t * t;
    final mrad = _rad(m);
    final c = (1.914602 - 0.004817 * t - 0.000014 * t * t) * math.sin(mrad) +
        (0.019993 - 0.000101 * t) * math.sin(2 * mrad) +
        0.000289 * math.sin(3 * mrad);
    // Scheinbare Länge: Aberration und Nutation.
    return l0 + c - 0.00569 + _nutation(t);
  }

  /// Mond-Länge (vereinfachte Meeus 47.1, erste 6 Terme).
  static double _moonLongitude(double t) {
    final lp = 218.3164477 +
        481267.88123421 * t -
        0.0015786 * t * t +
        t * t * t / 538841.0;
    final d = _rad(
      297.8501921 +
          445267.1114034 * t -
          0.0018819 * t * t +
          t * t * t / 545868.0,
    );
    final mp = _rad(
      134.9633964 +
          477198.8675055 * t +
          0.0087414 * t * t +
          t * t * t / 69699.0,
    );
    final m = _rad(
      357.5291092 +
          35999.0502909 * t -
          0.0001536 * t * t +
          t * t * t / 24490000.0,
    );
    final f = _rad(
      93.2720950 +
          483202.0175233 * t -
          0.0036539 * t * t -
          t * t * t / 3526000.0,
    );
    // Hauptterme aus Table 47.A (Meeus) – in Grad-Einheiten der Störung
    double perturb = 6.288774 * math.sin(mp);
    perturb += 1.274027 * math.sin(2 * d - mp);
    perturb += 0.658314 * math.sin(2 * d);
    perturb += 0.213618 * math.sin(2 * mp);
    perturb -= 0.185116 * math.sin(m);
    perturb -= 0.114332 * math.sin(2 * f);
    perturb += 0.058793 * math.sin(2 * d - 2 * mp);
    perturb += 0.057066 * math.sin(2 * d - m - mp);
    perturb += 0.053322 * math.sin(2 * d + mp);
    perturb += 0.045758 * math.sin(2 * d - m);
    return lp + perturb;
  }

  /// Geozentrische ekliptikale Länge eines Planeten (Ekliptik des Datums).
  ///
  /// Heliozentrische J2000-Koordinaten aus den JPL-Bahnelementen, mit
  /// Lichtlaufzeit, danach Präzession und Nutation zum Datum.
  static double _planetLongitude(String planet, double t) {
    final now = _heliocentric(planet, t);
    final earthNow = _heliocentric('earth', t);
    final dx = now[0] - earthNow[0];
    final dy = now[1] - earthNow[1];
    final dz = now[2] - earthNow[2];
    final dist = math.sqrt(dx * dx + dy * dy + dz * dz);
    // 0.0057755183 Tage Lichtlaufzeit je AE. Planet und Erde um dieselbe Zeit
    // zurückgesetzt deckt auch die Aberration ab (Meeus Kap. 33).
    final tr = t - dist * 0.0057755183 / 36525.0;
    final p = _heliocentric(planet, tr);
    final e = _heliocentric('earth', tr);
    return _deg(math.atan2(p[1] - e[1], p[0] - e[0])) +
        _precession(t) +
        _nutation(t);
  }

  /// Geocentric tropical longitude of a body whose heliocentric J2000 ecliptic
  /// position (au) at a Julian day comes from [heliocentric]. Same light time
  /// and precession as for the planets.
  static double geocentricLongitude(
      double jd, List<double> Function(double jd) heliocentric) {
    double t(double day) => (day - 2451545.0) / 36525.0;
    final now = heliocentric(jd);
    final earthNow = _heliocentric('earth', t(jd));
    final dx = now[0] - earthNow[0];
    final dy = now[1] - earthNow[1];
    final dz = now[2] - earthNow[2];
    final back = jd - math.sqrt(dx * dx + dy * dy + dz * dz) * 0.0057755183;
    final p = heliocentric(back);
    final e = _heliocentric('earth', t(back));
    return _normalizeDeg(_deg(math.atan2(p[1] - e[1], p[0] - e[0])) +
        _precession(t(jd)) +
        _nutation(t(jd)));
  }

  /// Allgemeine Präzession in Länge seit J2000 (Grad).
  static double _precession(double t) => 1.3969713 * t + 0.0003086 * t * t;

  /// Hauptterm der Nutation in Länge (Grad).
  static double _nutation(double t) =>
      -0.00478 * math.sin(_rad(125.04 - 1934.136 * t));

  /// Pluto - Meeus, Astronomical Algorithms, ch. 37 (43 periodic terms,
  /// valid 1885-2099, ~0.01 deg heliocentric). Heliocentric J2000 ecliptic
  /// coordinates are converted to geocentric via the Earth orbit and then
  /// precessed to the ecliptic of date (tropical zodiac).
  static double _plutoLongitude(double t) {
    final j = 34.35 + 3034.9057 * t;
    final sArg = 50.08 + 1222.1138 * t;
    final p = 238.96 + 144.9600 * t;
    var l = 238.958116 + 144.96 * t;
    var b = -3.908239;
    var r = 40.7241346;
    for (final k in _plutoTerms) {
      final alpha = _rad(k[0] * j + k[1] * sArg + k[2] * p);
      final sa = math.sin(alpha);
      final ca = math.cos(alpha);
      l += (k[3] * sa + k[4] * ca) / 1e6;
      b += (k[5] * sa + k[6] * ca) / 1e6;
      r += (k[7] * sa + k[8] * ca) / 1e7;
    }
    final earth = _heliocentric('earth', t);
    final x = r * math.cos(_rad(b)) * math.cos(_rad(l)) - earth[0];
    final y = r * math.cos(_rad(b)) * math.sin(_rad(l)) - earth[1];
    return _deg(math.atan2(y, x)) + _precession(t) + _nutation(t);
  }

  // [i, j, k, lonA, lonB, latA, latB, radA, radB] - Meeus table 37.A.
  static const List<List<int>> _plutoTerms = [
    [0, 0, 1, -19799805, 19850055, -5452852, -14974862, 66865439, 68951812],
    [0, 0, 2, 897144, -4954829, 3527812, 1672790, -11827535, -332538],
    [0, 0, 3, 611149, 1211027, -1050748, 327647, 1593179, -1438890],
    [0, 0, 4, -341243, -189585, 178690, -292153, -18444, 483220],
    [0, 0, 5, 129287, -34992, 18650, 100340, -65977, -85431],
    [0, 0, 6, -38164, 30893, -30697, -25823, 31174, -6032],
    [0, 1, -1, 20442, -9987, 4878, 11248, -5794, 22161],
    [0, 1, 0, -4063, -5071, 226, -64, 4601, 4032],
    [0, 1, 1, -6016, -3336, 2030, -836, -1729, 234],
    [0, 1, 2, -3956, 3039, 69, -604, -415, 702],
    [0, 1, 3, -667, 3572, -247, -567, 239, 723],
    [0, 2, -2, 1276, 501, -57, 1, 67, -67],
    [0, 2, -1, 1152, -917, -122, 175, 1034, -451],
    [0, 2, 0, 630, -1277, -49, -164, -129, 504],
    [1, -1, 0, 2571, -459, -197, 199, 480, -231],
    [1, -1, 1, 899, -1449, -25, 217, 2, -441],
    [1, 0, -3, -1016, 1043, 589, -248, -3359, 265],
    [1, 0, -2, -2343, -1012, -269, 711, 7856, -7832],
    [1, 0, -1, 7042, 788, 185, 193, 36, 45763],
    [1, 0, 0, 1199, -338, 315, 807, 8663, 8547],
    [1, 0, 1, 418, -67, -130, -43, -809, -769],
    [1, 0, 2, 120, -274, 5, 3, 263, -144],
    [1, 0, 3, -60, -159, 2, 17, -126, 32],
    [1, 0, 4, -82, -29, 2, 5, -35, -16],
    [1, 1, -3, -36, -29, 2, 3, -19, -4],
    [1, 1, -2, -40, 7, 3, 1, -15, 8],
    [1, 1, -1, -14, 22, 2, -1, -4, 12],
    [1, 1, 0, 4, 13, 1, -1, 5, 6],
    [1, 1, 1, 5, 2, 0, -1, 3, 1],
    [1, 1, 3, -1, 0, 0, 0, 6, -2],
    [2, 0, -6, 2, 0, 0, -2, 2, 2],
    [2, 0, -5, -4, 5, 2, 2, -2, -2],
    [2, 0, -4, 4, -7, -7, 0, 14, 13],
    [2, 0, -3, 14, 24, 10, -8, -63, 13],
    [2, 0, -2, -49, -34, -3, 20, 136, -236],
    [2, 0, -1, 163, -48, 6, 5, 273, 1065],
    [2, 0, 0, 9, -24, 14, 17, 251, 149],
    [2, 0, 1, -4, 1, -2, 0, -25, -9],
    [2, 0, 2, -3, 1, 0, 0, 9, -2],
    [2, 0, 3, 1, 3, 0, 0, -8, 7],
    [3, 0, -2, -3, -1, 0, 1, 2, -10],
    [3, 0, -1, 5, -3, 0, 0, 19, 35],
    [3, 0, 0, 0, 0, 1, 0, 10, 3],
  ];

  /// JPL "Approximate Positions of the Planets", Tabelle 1 (gültig 1800-2050):
  /// https://ssd.jpl.nasa.gov/planets/approx_pos.html
  /// Je Planet Wert bei J2000 und Änderung pro Jahrhundert für
  /// [a, e, I, L, Länge des Perihels, Länge des Knotens] (AE, Grad).
  static const Map<String, List<List<double>>> _jplElements = {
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
  };

  /// Heliozentrische Koordinaten [x, y, z] in AE (Ekliptik J2000).
  static List<double> _heliocentric(String planet, double t) {
    final el = _jplElements[planet];
    if (el == null) throw ArgumentError('Unbekannter Planet: $planet');
    double at(int i) => el[0][i] + el[1][i] * t;
    final a = at(0);
    final ecc = at(1);
    final inc = _rad(at(2));
    final peri = at(4);
    final node = _rad(at(5));
    final arg = _rad(peri) - node;
    final m = _rad(_normalizeDeg(at(3) - peri));
    // Kepler-Gleichung (Newton).
    var e = m;
    for (var i = 0; i < 10; i++) {
      e -= (e - ecc * math.sin(e) - m) / (1 - ecc * math.cos(e));
    }
    final xo = a * (math.cos(e) - ecc);
    final yo = a * math.sqrt(1 - ecc * ecc) * math.sin(e);
    final cw = math.cos(arg), sw = math.sin(arg);
    final cn = math.cos(node), sn = math.sin(node);
    final ci = math.cos(inc), si = math.sin(inc);
    return [
      (cw * cn - sw * sn * ci) * xo + (-sw * cn - cw * sn * ci) * yo,
      (cw * sn + sw * cn * ci) * xo + (-sw * sn + cw * cn * ci) * yo,
      sw * si * xo + cw * si * yo,
    ];
  }

  /// Greenwich Mean Sidereal Time in Stunden (Meeus 12.4).
  static double _greenwichSiderealTime(double jd) {
    final t = (jd - 2451545.0) / 36525.0;
    final gmstSec = 67310.54841 +
        (876600 * 3600 + 8640184.812866) * t +
        0.093104 * t * t -
        6.2e-6 * t * t * t;
    var hours = (gmstSec / 3600.0) % 24.0;
    if (hours < 0) hours += 24.0;
    return hours;
  }

  /// Aszendent = Ekliptik ↔ Horizont-Schnittpunkt (Meeus 13.4, ε=23.4393°).
  static double _ascendantLongitude(double lst, double latitude) {
    const eps = 23.4393;
    final tanRad = math.tan(_rad(latitude));
    final lstRad = _rad(lst);
    final cosL = math.cos(lstRad);
    final sinL = math.sin(lstRad);
    final cosE = math.cos(_rad(eps));
    final sinE = math.sin(_rad(eps));
    // Meeus 14.2: ASC = atan2(cos RAMC, -(sin RAMC cos eps + tan phi sin eps)).
    // The previous sign choice returned the descendant (off by 180 deg).
    final y = cosL;
    final x = -(sinE * tanRad + cosE * sinL);
    var asc = _deg(math.atan2(y, x));
    if (asc < 0) asc += 360;
    return asc;
  }

  /// MC = Ekliptik ↔ Meridian.
  static double _mcLongitude(double lst) {
    const eps = 23.4393;
    final lstRad = _rad(lst);
    final mc = _deg(
      math.atan2(math.sin(lstRad), math.cos(lstRad) * math.cos(_rad(eps))),
    );
    return mc < 0 ? mc + 360 : mc;
  }

  // ══════════════════════════════════════════════════════════════════
  // 🏠 HÄUSER-SYSTEM (Bereich B1)
  // ══════════════════════════════════════════════════════════════════

  /// Equal-House-System: 12 Häuser zu je 30°, beginnend am Aszendenten.
  /// Vereinfachung gegenüber Placidus, aber didaktisch klar und ohne
  /// transzendente Gleichung-Loesung. Erfordert Geburts-Lat+Long+UTC-Zeit.
  ///
  /// Liefert: Map mit:
  ///   - 'ascendant': {sign, degree, longitude}
  ///   - 'midheaven': {sign, degree, longitude}
  ///   - 'houses': List<PlanetPosition> mit 12 Cusp-Positionen
  ///   - 'planetHouses': Map<planet, int> -> in welchem Haus 1..12
  static Map<String, dynamic>? calculateHouses({
    required DateTime birthDateUtc,
    required double latitude,
    required double longitude,
  }) {
    final jd = _julianDay(birthDateUtc);
    final gmst = _greenwichSiderealTime(jd);
    final lst = (gmst + longitude / 15.0) * 15.0;
    final ascLon = _normalizeDeg(_ascendantLongitude(lst, latitude));
    final mcLon = _normalizeDeg(_mcLongitude(lst));

    // Equal House: House N = ASC + (N-1) * 30°
    final houses = <PlanetPosition>[];
    for (int i = 0; i < 12; i++) {
      final cusp = _normalizeDeg(ascLon + 30.0 * i);
      houses.add(_toPos(cusp));
    }

    // Compute current chart and assign planets to houses.
    final chart = compute(
      birthDateUtc: birthDateUtc,
      latitude: latitude,
      longitude: longitude,
    );
    final planetHouses = <String, int>{};
    chart.planets.forEach((name, pos) {
      planetHouses[name] = _houseForLongitude(pos.longitude, ascLon);
    });

    return {
      'ascendant': _toPos(ascLon),
      'midheaven': _toPos(mcLon),
      'houses': houses,
      'planetHouses': planetHouses,
    };
  }

  /// Berechnet das Haus (1..12) fuer eine ekliptische Laenge,
  /// gegeben den Aszendenten als Haus-1-Cusp.
  static int _houseForLongitude(double lon, double ascLon) {
    final delta = _normalizeDeg(lon - ascLon);
    return (delta / 30.0).floor() + 1;
  }

  // ══════════════════════════════════════════════════════════════════
  // 💞 SYNASTRIE-ASPEKTE (Bereich B2 -- Engine-Anteil)
  // ══════════════════════════════════════════════════════════════════

  /// Berechnet alle Synastrie-Aspekte zwischen Person A (chartA) und
  /// Person B (chartB). Beruecksichtigt 5 Major-Aspekte:
  ///   - Konjunktion 0° ±8°
  ///   - Sextil 60° ±6°
  ///   - Quadrat 90° ±7°
  ///   - Trigon 120° ±8°
  ///   - Opposition 180° ±8°
  ///
  /// Liefert: Liste von Aspekt-Maps und Gesamt-Score (0..100).
  static Map<String, dynamic> calculateSynastry({
    required NatalChartResult chartA,
    required NatalChartResult chartB,
  }) {
    const aspects = <(String name, double angle, double orb, int weight)>[
      ('Konjunktion', 0, 8, 0), // neutral / kontextabhaengig
      ('Sextil', 60, 6, 6), // harmonisch
      ('Quadrat', 90, 7, -8), // Spannung
      ('Trigon', 120, 8, 10), // harmonisch
      ('Opposition', 180, 8, -6), // Spannung
    ];

    final hits = <Map<String, dynamic>>[];
    int totalScore = 0;
    int count = 0;

    chartA.planets.forEach((nameA, posA) {
      chartB.planets.forEach((nameB, posB) {
        final delta = _aspectAngle(posA.longitude, posB.longitude);
        for (final asp in aspects) {
          final diff = (delta - asp.$2).abs();
          if (diff <= asp.$3) {
            hits.add({
              'planetA': nameA,
              'planetB': nameB,
              'aspect': asp.$1,
              'exact': asp.$2,
              'orb': diff,
              'weight': asp.$4,
            });
            totalScore += asp.$4;
            count++;
            break;
          }
        }
      });
    });

    final normScore =
        count > 0 ? (50 + (totalScore / count) * 5).clamp(0, 100).toInt() : 50;

    return {'aspects': hits, 'score': normScore, 'count': count};
  }

  static double _aspectAngle(double lonA, double lonB) {
    var d = (lonA - lonB).abs();
    if (d > 180) d = 360 - d;
    return d;
  }
}

/// Zeichen-Namen für UI (0=Widder, 11=Fische).
const List<String> kZodiacSigns = [
  'Widder',
  'Stier',
  'Zwillinge',
  'Krebs',
  'Löwe',
  'Jungfrau',
  'Waage',
  'Skorpion',
  'Schütze',
  'Steinbock',
  'Wassermann',
  'Fische',
];

const List<String> kZodiacGlyphs = [
  '♈',
  '♉',
  '♊',
  '♋',
  '♌',
  '♍',
  '♎',
  '♏',
  '♐',
  '♑',
  '♒',
  '♓',
];

const List<String> kPlanetNames = [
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
];

const Map<String, String> kPlanetLabels = {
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

const Map<String, String> kPlanetGlyphs = {
  'sun': '☉',
  'moon': '☽',
  'mercury': '☿',
  'venus': '♀',
  'mars': '♂',
  'jupiter': '♃',
  'saturn': '♄',
  'uranus': '♅',
  'neptune': '♆',
  'pluto': '♇',
};
