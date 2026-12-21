// Where the phone points in the sky: attitude from gravity and the magnetic
// field, difference between magnetic and true north, and the picture of the
// sky on the screen.
//
// Directions are given in the frame of the place: x to the east, y to true
// north, z up.

import 'dart:math' as math;

typedef Richtung = List<double>;

const double _rad = math.pi / 180;

/// World Magnetic Model 2025 to 2030, NOAA NCEI and British Geological
/// Survey, public domain, https://www.ncei.noaa.gov/products/world-magnetic-model
/// Rows of n, m, g, h and their change in a year, in nanotesla.
const List<double> _wmm = [
  1,
  0,
  -29351.8,
  0,
  12,
  0,
  1,
  1,
  -1410.8,
  4545.4,
  9.7,
  -21.5,
  2,
  0,
  -2556.6,
  0,
  -11.6,
  0,
  2,
  1,
  2951.1,
  -3133.6,
  -5.2,
  -27.7,
  2,
  2,
  1649.3,
  -815.1,
  -8,
  -12.1,
  3,
  0,
  1361,
  0,
  -1.3,
  0,
  3,
  1,
  -2404.1,
  -56.6,
  -4.2,
  4,
  3,
  2,
  1243.8,
  237.5,
  0.4,
  -0.3,
  3,
  3,
  453.6,
  -549.5,
  -15.6,
  -4.1,
  4,
  0,
  895,
  0,
  -1.6,
  0,
  4,
  1,
  799.5,
  278.6,
  -2.4,
  -1.1,
  4,
  2,
  55.7,
  -133.9,
  -6,
  4.1,
  4,
  3,
  -281.1,
  212,
  5.6,
  1.6,
  4,
  4,
  12.1,
  -375.6,
  -7,
  -4.4,
  5,
  0,
  -233.2,
  0,
  0.6,
  0,
  5,
  1,
  368.9,
  45.4,
  1.4,
  -0.5,
  5,
  2,
  187.2,
  220.2,
  0,
  2.2,
  5,
  3,
  -138.7,
  -122.9,
  0.6,
  0.4,
  5,
  4,
  -142,
  43,
  2.2,
  1.7,
  5,
  5,
  20.9,
  106.1,
  0.9,
  1.9,
  6,
  0,
  64.4,
  0,
  -0.2,
  0,
  6,
  1,
  63.8,
  -18.4,
  -0.4,
  0.3,
  6,
  2,
  76.9,
  16.8,
  0.9,
  -1.6,
  6,
  3,
  -115.7,
  48.8,
  1.2,
  -0.4,
  6,
  4,
  -40.9,
  -59.8,
  -0.9,
  0.9,
  6,
  5,
  14.9,
  10.9,
  0.3,
  0.7,
  6,
  6,
  -60.7,
  72.7,
  0.9,
  0.9,
  7,
  0,
  79.5,
  0,
  -0,
  0,
  7,
  1,
  -77,
  -48.9,
  -0.1,
  0.6,
  7,
  2,
  -8.8,
  -14.4,
  -0.1,
  0.5,
  7,
  3,
  59.3,
  -1,
  0.5,
  -0.8,
  7,
  4,
  15.8,
  23.4,
  -0.1,
  0,
  7,
  5,
  2.5,
  -7.4,
  -0.8,
  -1,
  7,
  6,
  -11.1,
  -25.1,
  -0.8,
  0.6,
  7,
  7,
  14.2,
  -2.3,
  0.8,
  -0.2,
  8,
  0,
  23.2,
  0,
  -0.1,
  0,
  8,
  1,
  10.8,
  7.1,
  0.2,
  -0.2,
  8,
  2,
  -17.5,
  -12.6,
  0,
  0.5,
  8,
  3,
  2,
  11.4,
  0.5,
  -0.4,
  8,
  4,
  -21.7,
  -9.7,
  -0.1,
  0.4,
  8,
  5,
  16.9,
  12.7,
  0.3,
  -0.5,
  8,
  6,
  15,
  0.7,
  0.2,
  -0.6,
  8,
  7,
  -16.8,
  -5.2,
  -0,
  0.3,
  8,
  8,
  0.9,
  3.9,
  0.2,
  0.2,
  9,
  0,
  4.6,
  0,
  -0,
  0,
  9,
  1,
  7.8,
  -24.8,
  -0.1,
  -0.3,
  9,
  2,
  3,
  12.2,
  0.1,
  0.3,
  9,
  3,
  -0.2,
  8.3,
  0.3,
  -0.3,
  9,
  4,
  -2.5,
  -3.3,
  -0.3,
  0.3,
  9,
  5,
  -13.1,
  -5.2,
  0,
  0.2,
  9,
  6,
  2.4,
  7.2,
  0.3,
  -0.1,
  9,
  7,
  8.6,
  -0.6,
  -0.1,
  -0.2,
  9,
  8,
  -8.7,
  0.8,
  0.1,
  0.4,
  9,
  9,
  -12.9,
  10,
  -0.1,
  0.1,
  10,
  0,
  -1.3,
  0,
  0.1,
  0,
  10,
  1,
  -6.4,
  3.3,
  0,
  0,
  10,
  2,
  0.2,
  0,
  0.1,
  -0,
  10,
  3,
  2,
  2.4,
  0.1,
  -0.2,
  10,
  4,
  -1,
  5.3,
  -0,
  0.1,
  10,
  5,
  -0.6,
  -9.1,
  -0.3,
  -0.1,
  10,
  6,
  -0.9,
  0.4,
  0,
  0.1,
  10,
  7,
  1.5,
  -4.2,
  -0.1,
  0,
  10,
  8,
  0.9,
  -3.8,
  -0.1,
  -0.1,
  10,
  9,
  -2.7,
  0.9,
  -0,
  0.2,
  10,
  10,
  -3.9,
  -9.1,
  -0,
  -0,
  11,
  0,
  2.9,
  0,
  0,
  0,
  11,
  1,
  -1.5,
  0,
  -0,
  -0,
  11,
  2,
  -2.5,
  2.9,
  0,
  0.1,
  11,
  3,
  2.4,
  -0.6,
  0,
  -0,
  11,
  4,
  -0.6,
  0.2,
  0,
  0.1,
  11,
  5,
  -0.1,
  0.5,
  -0.1,
  -0,
  11,
  6,
  -0.6,
  -0.3,
  0,
  -0,
  11,
  7,
  -0.1,
  -1.2,
  -0,
  0.1,
  11,
  8,
  1.1,
  -1.7,
  -0.1,
  -0,
  11,
  9,
  -1,
  -2.9,
  -0.1,
  0,
  11,
  10,
  -0.2,
  -1.8,
  -0.1,
  0,
  11,
  11,
  2.6,
  -2.3,
  -0.1,
  0,
  12,
  0,
  -2,
  0,
  0,
  0,
  12,
  1,
  -0.2,
  -1.3,
  0,
  -0,
  12,
  2,
  0.3,
  0.7,
  -0,
  0,
  12,
  3,
  1.2,
  1,
  -0,
  -0.1,
  12,
  4,
  -1.3,
  -1.4,
  -0,
  0.1,
  12,
  5,
  0.6,
  -0,
  -0,
  -0,
  12,
  6,
  0.6,
  0.6,
  0.1,
  -0,
  12,
  7,
  0.5,
  -0.1,
  -0,
  -0,
  12,
  8,
  -0.1,
  0.8,
  0,
  0,
  12,
  9,
  -0.4,
  0.1,
  0,
  -0,
  12,
  10,
  -0.2,
  -1,
  -0.1,
  -0,
  12,
  11,
  -1.3,
  0.1,
  -0,
  0,
  12,
  12,
  -0.7,
  0.2,
  -0.1,
  -0.1,
];

/// How far the compass needle points to the east of true north, in degrees.
/// Good to about half a degree away from the poles.
double missweisung(double breite, double laenge, double jahr) {
  const nMax = 12;
  const erde = 6371.2;
  final dt = (jahr - 2025).clamp(0.0, 5.0);
  // Geodetic to geocentric on the WGS84 ellipsoid, height zero.
  const a2 = 6378.137 * 6378.137;
  const b2 = 6356.7523142 * 6356.7523142;
  final phi = breite.clamp(-89.99, 89.99) * _rad;
  final sinP = math.sin(phi);
  final cosP = math.cos(phi);
  final n = math.sqrt(a2 * cosP * cosP + b2 * sinP * sinP);
  final px = a2 / n * cosP;
  final pz = b2 / n * sinP;
  final r = math.sqrt(px * px + pz * pz);
  final st = px / r; // sine of the colatitude
  final ct = pz / r;
  // Schmidt semi-normalised Legendre functions and their derivatives.
  final p = List.generate(nMax + 1, (_) => List.filled(nMax + 1, 0.0));
  final dp = List.generate(nMax + 1, (_) => List.filled(nMax + 1, 0.0));
  p[0][0] = 1;
  for (var k = 1; k <= nMax; k++) {
    for (var m = 0; m <= k; m++) {
      if (k == m) {
        final f = k == 1 ? 1.0 : math.sqrt((2 * k - 1) / (2 * k));
        p[k][m] = f * st * p[k - 1][m - 1];
        dp[k][m] = f * (st * dp[k - 1][m - 1] + ct * p[k - 1][m - 1]);
      } else {
        final w = math.sqrt((k * k - m * m).toDouble());
        final e =
            k - 1 > m ? math.sqrt(((k - 1) * (k - 1) - m * m).toDouble()) : 0.0;
        final vor = k >= 2 ? p[k - 2][m] : 0.0;
        final dvor = k >= 2 ? dp[k - 2][m] : 0.0;
        p[k][m] = ((2 * k - 1) * ct * p[k - 1][m] - e * vor) / w;
        dp[k][m] =
            ((2 * k - 1) * (ct * dp[k - 1][m] - st * p[k - 1][m]) - e * dvor) /
                w;
      }
    }
  }
  var nord = 0.0;
  var ost = 0.0;
  var unten = 0.0;
  for (var i = 0; i < _wmm.length; i += 6) {
    final k = _wmm[i].toInt();
    final m = _wmm[i + 1].toInt();
    final g = _wmm[i + 2] + dt * _wmm[i + 4];
    final h = _wmm[i + 3] + dt * _wmm[i + 5];
    final f = math.pow(erde / r, k + 2).toDouble();
    final c = math.cos(m * laenge * _rad);
    final s = math.sin(m * laenge * _rad);
    nord += f * (g * c + h * s) * dp[k][m];
    ost += f * m * (g * s - h * c) * p[k][m] / st;
    unten -= f * (k + 1) * (g * c + h * s) * p[k][m];
  }
  // Back from geocentric to geodetic; the east part stays.
  final psi = math.atan2(ct, st) - phi;
  final nordG = nord * math.cos(psi) - unten * math.sin(psi);
  return math.atan2(ost, nordG) / _rad;
}

double punkt(Richtung a, Richtung b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];

Richtung kreuz(Richtung a, Richtung b) => [
      a[1] * b[2] - a[2] * b[1],
      a[2] * b[0] - a[0] * b[2],
      a[0] * b[1] - a[1] * b[0],
    ];

Richtung? einheit(Richtung a) {
  final n = math.sqrt(punkt(a, a));
  return n < 1e-9 ? null : [a[0] / n, a[1] / n, a[2] / n];
}

/// Direction from height and azimuth in degrees.
Richtung richtungAus(double hoehe, double azimut) {
  final h = hoehe * _rad;
  final a = azimut * _rad;
  return [
    math.cos(h) * math.sin(a),
    math.cos(h) * math.cos(a),
    math.sin(h),
  ];
}

/// Height and azimuth in degrees, north 0, east 90.
(double, double) hoeheAzimut(Richtung d) => (
      math.asin(d[2].clamp(-1.0, 1.0)) / _rad,
      (math.atan2(d[0], d[1]) / _rad) % 360,
    );

/// Where the eye looks: right and upper edge of the screen and the line of
/// sight, as directions at the place.
class Blick {
  const Blick(this.rechts, this.oben, this.vorn);

  /// Upright view to [hoehe] and [azimut].
  factory Blick.nach(double hoehe, double azimut) {
    final h = hoehe.clamp(-89.5, 89.5);
    final a = azimut * _rad;
    final rechts = [math.cos(a), -math.sin(a), 0.0];
    final vorn = richtungAus(h, azimut);
    return Blick(rechts, kreuz(rechts, vorn), vorn);
  }

  final Richtung rechts;
  final Richtung oben;
  final Richtung vorn;

  /// Turned about the vertical by [grad] to the east.
  Blick gedreht(double grad) {
    final c = math.cos(grad * _rad);
    final s = math.sin(grad * _rad);
    Richtung d(Richtung v) => [v[0] * c + v[1] * s, v[1] * c - v[0] * s, v[2]];
    return Blick(d(rechts), d(oben), d(vorn));
  }
}

/// Attitude of the phone from the accelerometer and the magnetometer, both in
/// the axes of the phone: x to the right, y to the top, z out of the screen.
/// The eye looks through the back of the phone. Null while the phone falls
/// or the field runs straight along gravity.
Blick? blickAusSensoren(Richtung beschleunigung, Richtung magnet) {
  // At rest the accelerometer shows the push of the ground: straight up.
  final oben = einheit(beschleunigung);
  if (oben == null) return null;
  final ost = einheit(kreuz(magnet, oben));
  if (ost == null) return null;
  final nord = kreuz(oben, ost);
  Richtung achse(int i) => [ost[i], nord[i], oben[i]];
  final z = achse(2);
  return Blick(achse(0), achse(1), [-z[0], -z[1], -z[2]]);
}

/// Calms the trembling hand: small movements are smoothed strongly, a real
/// turn follows at once.
class Glaetter {
  Richtung? _wert;

  Richtung dazu(Richtung neu) {
    final alt = _wert;
    if (alt == null) return _wert = neu;
    final a = einheit(alt);
    final b = einheit(neu);
    if (a == null || b == null) return _wert = neu;
    final winkel = math.acos(punkt(a, b).clamp(-1.0, 1.0)) / _rad;
    final k = (0.06 + winkel / 25).clamp(0.06, 0.6);
    return _wert = [
      for (var i = 0; i < 3; i++) alt[i] + (neu[i] - alt[i]) * k,
    ];
  }
}

/// Stereographic picture of the sky: figures keep their shape also at the
/// edge.
class Bildflaeche {
  Bildflaeche(this.blick, this.breite, this.hoehe, double weite)
      : _k = breite / (4 * math.tan(weite * _rad / 4));

  final Blick blick;
  final double breite;
  final double hoehe;
  final double _k;

  /// Pixels a degree in the middle of the picture.
  double get jeGrad => _k * _rad;

  /// Cosine of the angle to the line of sight.
  double vorne(Richtung d) => punkt(d, blick.vorn);

  /// Place on the screen; null for what lies far behind the eye.
  (double, double)? ort(Richtung d) {
    final f = punkt(d, blick.vorn);
    if (f < -0.55) return null;
    final m = 2 * _k / (1 + f);
    return (
      breite / 2 + m * punkt(d, blick.rechts),
      hoehe / 2 - m * punkt(d, blick.oben),
    );
  }

  /// Direction behind the point [x], [y] of the screen.
  Richtung richtung(double x, double y) {
    final a = (x - breite / 2) / (2 * _k);
    final b = (hoehe / 2 - y) / (2 * _k);
    final q = a * a + b * b;
    final f = (1 - q) / (1 + q);
    return [
      for (var i = 0; i < 3; i++)
        (1 + f) * (a * blick.rechts[i] + b * blick.oben[i]) + f * blick.vorn[i],
    ];
  }
}

/// Colour of a star from its colour index B-V: temperature after Ballesteros
/// 2012, then the colour of a glowing body of that temperature. ARGB.
int sternFarbe(double bv) {
  final b = bv.clamp(-0.4, 2.0);
  final kelvin = 4600 * (1 / (0.92 * b + 1.7) + 1 / (0.92 * b + 0.62));
  final t = kelvin / 100;
  double r;
  double g;
  double bl;
  if (t <= 66) {
    r = 255;
    g = 99.4708025861 * math.log(t) - 161.1195681661;
    bl = t <= 19 ? 0 : 138.5177312231 * math.log(t - 10) - 305.0447927307;
  } else {
    r = 329.698727446 * math.pow(t - 60, -0.1332047592);
    g = 288.1221695283 * math.pow(t - 60, -0.0755148492);
    bl = 255;
  }
  int k(double v) => v.clamp(0, 255).round();
  return 0xFF000000 | k(r) << 16 | k(g) << 8 | k(bl);
}

/// From galactic length and width to right ascension and declination J2000,
/// as a unit vector on the equator.
Richtung galaktisch(double l, double b) {
  final cb = math.cos(b * _rad);
  final g = [
    cb * math.cos(l * _rad),
    cb * math.sin(l * _rad),
    math.sin(b * _rad),
  ];
  const m = [
    [-0.0548755604, -0.8734370902, -0.4838350155],
    [0.4941094279, -0.4448296300, 0.7469822445],
    [-0.8676661490, -0.1980763734, 0.4559837762],
  ];
  return [
    for (var i = 0; i < 3; i++)
      m[0][i] * g[0] + m[1][i] * g[1] + m[2][i] * g[2],
  ];
}

/// How much light is left near the horizon, from 0 to 1: air swallows about
/// 0.2 magnitudes per air mass (Kasten and Young 1989).
double luftDurchlass(double hoehe) {
  if (hoehe <= -1) return 0;
  final h = math.max(hoehe, 0.0);
  final masse =
      1 / (math.sin(h * _rad) + 0.50572 * math.pow(h + 6.07995, -1.6364));
  return math.pow(10, -0.4 * 0.2 * (masse - 1)).toDouble().clamp(0.0, 1.0);
}
