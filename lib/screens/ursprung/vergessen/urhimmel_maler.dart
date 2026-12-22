// Draws the old sky: the whole dome with the path of the pole, or a view to
// the horizon with the places where the sun rises and sets.

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/ursprung/vergessen/urhimmel_orte.dart';
import '../../../data/ursprung/vergessen/urhimmel_rechnung.dart';

const _pol = Color(0xFFEBBE3A);

/// Where the sun stands: ecliptic longitude 90 in summer, 270 in winter.
/// Returns right ascension and declination in degrees.
List<double>? sonnenOrt(UrSonne s, double jahr) {
  if (s == UrSonne.keine) return null;
  final sommer = s == UrSonne.sommerAufgang || s == UrSonne.sommerUntergang;
  final e = achsneigung(jahr);
  return sommer ? [90, e] : [270, -e];
}

/// Turn of the sky at which the sun of [s] stands on the horizon.
double? sternzeitFuer(UrSonne s, double jahr, double breite) {
  final o = sonnenOrt(s, jahr);
  if (o == null) return null;
  const r = math.pi / 180;
  final b = breite * r, d = o[1] * r;
  final c = (math.sin(-0.833 * r) - math.sin(b) * math.sin(d)) /
      (math.cos(b) * math.cos(d));
  if (c.abs() > 1) return null;
  final h = math.acos(c) / r;
  final auf = s == UrSonne.sommerAufgang || s == UrSonne.winterAufgang;
  return (o[0] + (auf ? -h : h)) % 360;
}

class UrhimmelMaler extends CustomPainter {
  UrhimmelMaler({
    required this.jahr,
    required this.breite,
    required this.sternzeit,
    required this.kuppel,
    required this.blick,
    required this.sonne,
    required this.bilder,
    required this.akzent,
    this.schrift,
    this.land,
  });

  /// Photographed ground at dusk for the view to the horizon; a plain dark
  /// ground until it is loaded. The tile repeats seamlessly to the sides.
  final ui.Image? land;

  final double jahr;
  final double breite;
  final double sternzeit;
  final bool kuppel;
  final double blick;
  final UrSonne sonne;

  /// Draw figures and names.
  final bool bilder;
  final Color akzent;
  final String? schrift;

  /// Space already taken by words in this picture.
  final _belegt = <Rect>[];

  /// Width of the horizon view in degrees.
  static const weite = 80.0;

  Offset? _ort(List<double> ha, Size g) {
    if (kuppel) {
      if (ha[0] < 0) return null;
      final r = (90 - ha[0]) / 90 * (g.shortestSide / 2 - 22);
      final w = ha[1] * math.pi / 180;
      // Looking up, east is on the left.
      return Offset(
          g.width / 2 - r * math.sin(w), g.height / 2 - r * math.cos(w));
    }
    var d = (ha[1] - blick) % 360;
    if (d > 180) d -= 360;
    if (d.abs() > weite / 2 + 12) return null;
    final k = g.width / weite;
    return Offset(g.width / 2 + d * k, _boden(g) - ha[0] * k);
  }

  double _boden(Size g) => g.height - 34;

  @override
  void paint(Canvas canvas, Size size) {
    final rahmen = Offset.zero & size;
    canvas.clipRect(rahmen);
    _belegt.clear();
    final daemmerung = sonne != UrSonne.keine;
    if (kuppel) {
      canvas.drawRect(rahmen, Paint()..color = const Color(0xFF0B0C10));
      canvas.drawCircle(
          rahmen.center,
          size.shortestSide / 2 - 22,
          Paint()
            ..shader = const RadialGradient(
                    colors: [Color(0xFF0A1020), Color(0xFF14203A)])
                .createShader(rahmen));
    } else {
      canvas.drawRect(
          rahmen,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: daemmerung
                  ? const [
                      Color(0xFF0D1730),
                      Color(0xFF3A3550),
                      Color(0xFFB8714A),
                    ]
                  : const [Color(0xFF070B16), Color(0xFF16233F)],
            ).createShader(rahmen));
    }

    final m = praezession(jahr);
    final orte = <int, Offset>{};
    final hoehen = <int, double>{};
    for (final s in urhimmelSterne) {
      final ha = horizont(s.richtung(jahr, m), breite, sternzeit);
      if (ha[0] < (kuppel ? 0 : -8)) continue;
      final p = _ort(ha, size);
      if (p != null) {
        orte[s.nr] = p;
        hoehen[s.nr] = ha[0];
      }
    }
    final namen =
        bilder ? _figuren(canvas, size, orte) : const <(String, Offset)>[];
    for (final s in urhimmelSterne) {
      final p = orte[s.nr];
      if (p == null || hoehen[s.nr]! < 0) continue;
      final r = math.max(0.7, 3.4 - 0.55 * s.groesse);
      canvas.drawCircle(p, r, Paint()..color = _farbe(s.farbe));
    }
    if (kuppel) {
      _polweg(canvas, size, m);
      _rand(canvas, size);
    } else {
      _erde(canvas, size);
    }
    _polzeichen(canvas, size);
    final o = sonnenOrt(sonne, jahr);
    if (o != null) {
      final p = _ort(horizont(_vektor(o), breite, sternzeit), size);
      if (p != null) {
        canvas.drawCircle(
            p,
            26,
            Paint()
              ..color = const Color(0x55FFD08A)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
        canvas.drawCircle(p, 8, Paint()..color = const Color(0xFFFFE9B8));
      }
    }
    if (bilder) {
      for (final e in urSternNamen.entries) {
        final p = orte[e.key];
        if (p == null || hoehen[e.key]! < 1) continue;
        if (!(Offset.zero & size).contains(p)) continue;
        _text(canvas, size, e.value, p + const Offset(6, -8), 12, Colors.white);
      }
      for (final (name, p) in namen) {
        if (!kuppel && p.dy > _boden(size) - 10) continue;
        _text(canvas, size, name, p, 11, const Color(0xCC9DB4E0), mittig: true);
      }
    }
  }

  List<double> _vektor(List<double> raDe) {
    const r = math.pi / 180;
    return [
      math.cos(raDe[1] * r) * math.cos(raDe[0] * r),
      math.cos(raDe[1] * r) * math.sin(raDe[0] * r),
      math.sin(raDe[1] * r),
    ];
  }

  Color _farbe(double bv) => bv < 0
      ? const Color(0xFFCFE0FF)
      : bv < 0.6
          ? Colors.white
          : bv < 1.2
              ? const Color(0xFFFFE9C4)
              : const Color(0xFFFFC99A);

  /// Draws the lines and returns the names with their places.
  List<(String, Offset)> _figuren(
      Canvas canvas, Size size, Map<int, Offset> orte) {
    final namen = <(String, Offset)>[];
    final strich = Paint()
      ..color = const Color(0x5588A4D8)
      ..strokeWidth = 1;
    urhimmelFiguren.forEach((kurz, linien) {
      final punkte = <Offset>[];
      for (final l in linien) {
        for (var i = 0; i < l.length; i++) {
          final b = orte[l[i]];
          if (b == null) continue;
          punkte.add(b);
          final a = i == 0 ? null : orte[l[i - 1]];
          if (a != null && (a - b).distance < size.width * 0.6) {
            canvas.drawLine(a, b, strich);
          }
        }
      }
      final name = urBildNamen[kurz];
      if (name == null || punkte.length < 4) return;
      final mitte = punkte.reduce((a, b) => a + b) / punkte.length.toDouble();
      if (!(Offset.zero & size).deflate(14).contains(mitte)) return;
      namen.add((name, mitte));
    });
    return namen;
  }

  /// Line the pole draws among the stars from 10,000 BC to today.
  void _polweg(Canvas canvas, Size size, List<List<double>> m) {
    final weg = Path();
    var erster = true;
    for (var j = -9999; j <= 2026; j += 100) {
      final p = himmelsPol(j.toDouble());
      double d(List<double> z) => z[0] * p[0] + z[1] * p[1] + z[2] * p[2];
      final ort =
          _ort(horizont([d(m[0]), d(m[1]), d(m[2])], breite, sternzeit), size);
      if (ort == null) {
        erster = true;
        continue;
      }
      erster ? weg.moveTo(ort.dx, ort.dy) : weg.lineTo(ort.dx, ort.dy);
      erster = false;
    }
    canvas.drawPath(
        weg,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = _pol.withValues(alpha: 0.55));
  }

  void _polzeichen(Canvas canvas, Size size) {
    final p = _ort([breite, 0], size);
    if (p == null || !(Offset.zero & size).contains(p)) return;
    final strich = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = _pol;
    canvas.drawCircle(p, 8, strich);
    canvas.drawLine(p - const Offset(13, 0), p + const Offset(13, 0), strich);
    canvas.drawLine(p - const Offset(0, 13), p + const Offset(0, 13), strich);
    _text(canvas, size, 'Himmelspol', p + const Offset(14, 4), 12, _pol);
  }

  void _rand(Canvas canvas, Size size) {
    final r = size.shortestSide / 2 - 22;
    canvas.drawCircle(
        size.center(Offset.zero),
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Colors.white38);
    const namen = ['N', 'O', 'S', 'W'];
    for (var i = 0; i < 4; i++) {
      final w = i * math.pi / 2;
      final p = size.center(Offset.zero) +
          Offset(-math.sin(w), -math.cos(w)) * (r + 11);
      _text(canvas, size, namen[i], p, 14, Colors.white, mittig: true);
    }
  }

  void _erde(Canvas canvas, Size size) {
    final y = _boden(size);
    final grund = Rect.fromLTRB(0, y, size.width, size.height);
    canvas.drawRect(grund, Paint()..color = const Color(0xFF12100E));
    final bild = land;
    if (bild != null) {
      // The ground turns with the view: one tile spans 90 degrees.
      final f = grund.height / bild.height;
      final kachel = bild.width * f;
      final k = size.width / weite;
      final schub = -(blick * k) % kachel;
      canvas.drawRect(
          grund,
          Paint()
            ..filterQuality = FilterQuality.medium
            ..shader = ui.ImageShader(
                bild,
                TileMode.repeated,
                TileMode.clamp,
                (Matrix4.diagonal3Values(f, f, 1)
                      ..setTranslationRaw(schub, y, 0))
                    .storage));
    }
    canvas.drawLine(
        Offset(0, y), Offset(size.width, y), Paint()..color = Colors.white38);
    const namen = {
      0: 'Nord',
      45: 'Nordost',
      90: 'Ost',
      135: 'Südost',
      180: 'Süd',
      225: 'Südwest',
      270: 'West',
      315: 'Nordwest',
    };
    namen.forEach((w, name) {
      final p = _ort([0, w.toDouble()], size);
      if (p == null) return;
      canvas.drawLine(p, p + const Offset(0, 7), Paint()..color = Colors.white);
      _text(canvas, size, name, p + const Offset(0, 18), 13, Colors.white,
          mittig: true);
    });
    final e = achsneigung(jahr);
    for (final (dekl, text) in [
      (e, 'Sommersonne'),
      (0.0, 'Tagundnachtgleiche'),
      (-e, 'Wintersonne'),
    ]) {
      final auf = aufgang(breite, dekl);
      if (auf == null) continue;
      for (final w in [auf, 360 - auf]) {
        final p = _ort([0, w], size);
        if (p == null) continue;
        canvas.drawLine(
            p,
            p - const Offset(0, 22),
            Paint()
              ..strokeWidth = 2
              ..color = akzent);
        _text(canvas, size, text, p - const Offset(0, 32), 12, akzent,
            mittig: true);
      }
    }
  }

  void _text(Canvas canvas, Size size, String t, Offset p, double gr, Color c,
      {bool mittig = false}) {
    final tp = TextPainter(
      text: TextSpan(
          text: t,
          style: TextStyle(
              fontFamily: schrift,
              color: c,
              fontSize: gr,
              shadows: const [
                Shadow(color: Colors.black, blurRadius: 4),
              ])),
      textDirection: TextDirection.ltr,
    )..layout();
    var o = mittig ? p - Offset(tp.width / 2, tp.height / 2) : p;
    final rest = size.width - tp.width - 2;
    if (rest > 2) o = Offset(o.dx.clamp(2, rest), o.dy);
    // A word that would cover another one is left out.
    final platz = (o & tp.size).inflate(1);
    if (_belegt.any(platz.overlaps)) return;
    _belegt.add(platz);
    tp.paint(canvas, o);
  }

  @override
  bool shouldRepaint(UrhimmelMaler alt) =>
      alt.jahr != jahr ||
      alt.breite != breite ||
      alt.sternzeit != sternzeit ||
      alt.kuppel != kuppel ||
      alt.blick != blick ||
      alt.sonne != sonne ||
      alt.bilder != bilder ||
      alt.land != land;
}
