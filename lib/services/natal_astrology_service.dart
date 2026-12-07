// Astrologie-Service für Geburtshoroskop (Tool 1).
//
// Berechnet geozentrische ekliptikale Längen für Sonne, Mond und 8 Planeten
// mittels vereinfachter Meeus-Formeln (Astronomical Algorithms, 2. Aufl.).
// Genauigkeit: Sonne ±0.5°, Mond ±3°, innere Planeten ±1–2°, äußere Planeten
// ±0.5° im Zeitraum 1800–2100. Ausreichend für Natal-Interpretation;
// keine Profi-Ephemeride.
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
  /// uranus, neptune, pluto, earth, north_node, south_node.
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
    };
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
    return l0 + c;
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

  /// Planeten-Länge via mittlere Bahnelemente + Bahnstörung (Meeus 32.A).
  /// Approximative heliozentrische Länge → geozentrisch über Erd-Bahn.
  static double _planetLongitude(String planet, double t) {
    // Mittlere Bahnelemente (Meeus Tab 31.A, 2000.0-Äquator):
    // L = mittlere Länge, a = große Halbachse, e = Exzentrizität,
    // i = Inklination, omega = Länge des aufsteigenden Knotens,
    // pi = Länge des Perihels
    final orb = _orbital(planet, t);
    final earth = _orbital('earth', t);

    final lambdaP = _heliocentricLongitude(orb);
    final rP = _heliocentricRadius(orb);
    final lambdaE = _heliocentricLongitude(earth);
    final rE = _heliocentricRadius(earth);

    // Vereinfacht: geozentrische ekliptikale Länge
    final xP = rP * math.cos(_rad(lambdaP));
    final yP = rP * math.sin(_rad(lambdaP));
    final xE = rE * math.cos(_rad(lambdaE));
    final yE = rE * math.sin(_rad(lambdaE));

    final x = xP - xE;
    final y = yP - yE;
    return _deg(math.atan2(y, x));
  }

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
    final earth = _orbital('earth', t);
    final lE = _rad(_heliocentricLongitude(earth));
    final rE = _heliocentricRadius(earth);
    final x = r * math.cos(_rad(b)) * math.cos(_rad(l)) - rE * math.cos(lE);
    final y = r * math.cos(_rad(b)) * math.sin(_rad(l)) - rE * math.sin(lE);
    // General precession in longitude J2000 -> date (~1.397 deg/century).
    return _deg(math.atan2(y, x)) + 1.3969713 * t;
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

  static _Orbital _orbital(String planet, double t) {
    // Werte bei J2000.0 (Epoche) + centennial rates.
    // Quelle: Meeus Tab 31.A (vereinfacht).
    switch (planet) {
      case 'earth':
        return _Orbital(
          L: 100.466457 + 35999.3728565 * t,
          a: 1.000001018,
          e: 0.01670863 - 0.00004204 * t,
          i: 0.0,
          omega: 0.0,
          pi: 102.937348 + 0.3225654 * t,
        );
      case 'mercury':
        return _Orbital(
          L: 252.250906 + 149474.0722491 * t,
          a: 0.387098310,
          e: 0.20563175 + 0.000020406 * t,
          i: 7.004986 - 0.0059516 * t,
          omega: 48.330893 - 0.1254227 * t,
          pi: 77.456119 + 0.1588643 * t,
        );
      case 'venus':
        return _Orbital(
          L: 181.979801 + 58519.2130302 * t,
          a: 0.723329820,
          e: 0.00677188 - 0.00004777 * t,
          i: 3.394662 - 0.0008568 * t,
          omega: 76.679920 - 0.2780080 * t,
          pi: 131.563707 + 0.0048646 * t,
        );
      case 'mars':
        return _Orbital(
          L: 355.433275 + 19141.6964746 * t,
          a: 1.523679342,
          e: 0.09340062 + 0.000090483 * t,
          i: 1.849726 - 0.0081479 * t,
          omega: 49.558093 - 0.2949846 * t,
          pi: 336.060234 + 0.4438898 * t,
        );
      case 'jupiter':
        return _Orbital(
          L: 34.351484 + 3036.3027889 * t,
          a: 5.202603191,
          e: 0.04849485 + 0.000163244 * t,
          i: 1.303270 - 0.0019872 * t,
          omega: 100.464441 + 0.1766828 * t,
          pi: 14.331309 + 0.2155525 * t,
        );
      case 'saturn':
        return _Orbital(
          L: 50.077471 + 1223.5110141 * t,
          a: 9.554909596,
          e: 0.05550862 - 0.000346818 * t,
          i: 2.488878 + 0.0025515 * t,
          omega: 113.665524 - 0.2566649 * t,
          pi: 93.056787 + 0.5665496 * t,
        );
      case 'uranus':
        return _Orbital(
          L: 314.055005 + 429.8640561 * t,
          a: 19.218446062,
          e: 0.04629590 - 0.000027337 * t,
          i: 0.773196 - 0.0016869 * t,
          omega: 74.005947 + 0.0741461 * t,
          pi: 173.005159 + 0.0893206 * t,
        );
      case 'neptune':
        return _Orbital(
          L: 304.348665 + 219.8833092 * t,
          a: 30.110386869,
          e: 0.00898809 + 0.000006408 * t,
          i: 1.769952 + 0.0002257 * t,
          omega: 131.784057 - 0.0061651 * t,
          pi: 48.123691 + 0.0291587 * t,
        );
    }
    throw ArgumentError('Unbekannter Planet: $planet');
  }

  /// Heliozentrische ekliptikale Länge aus Bahnelementen (stark vereinfacht).
  static double _heliocentricLongitude(_Orbital o) {
    final m = _normalizeDeg(o.L - o.pi); // mittlere Anomalie
    final mRad = _rad(m);
    // Kepler-Gleichung iterativ lösen
    double e = mRad;
    for (int i = 0; i < 8; i++) {
      e = e - (e - o.e * math.sin(e) - mRad) / (1 - o.e * math.cos(e));
    }
    // wahre Anomalie
    final v = 2 *
        math.atan2(
          math.sqrt(1 + o.e) * math.sin(e / 2),
          math.sqrt(1 - o.e) * math.cos(e / 2),
        );
    return _normalizeDeg(_deg(v) + o.pi);
  }

  static double _heliocentricRadius(_Orbital o) {
    final m = _normalizeDeg(o.L - o.pi);
    final mRad = _rad(m);
    double e = mRad;
    for (int i = 0; i < 8; i++) {
      e = e - (e - o.e * math.sin(e) - mRad) / (1 - o.e * math.cos(e));
    }
    return o.a * (1 - o.e * math.cos(e));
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

class _Orbital {
  final double L, a, e, i, omega, pi;
  const _Orbital({
    required this.L,
    required this.a,
    required this.e,
    required this.i,
    required this.omega,
    required this.pi,
  });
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
