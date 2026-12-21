// Draws the living sky: air, Milky Way, stars in their real colours, moon,
// planets and the dark land in front of it.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../../data/ursprung/vergessen/urhimmel_orte.dart';
import '../../../data/ursprung/vergessen/urhimmel_rechnung.dart';
import '../../../services/energie/sternenhimmel_himmel.dart';
import '../../../services/energie/sternenhimmel_lage.dart';
import '../../../widgets/wb/wb_material.dart';
import '../../../widgets/wb/wb_pictures.dart';

const _gold = Color(0xFFEBBE3A);

/// Milky Way without its stars, made from "The Milky Way panorama",
/// ESO/S. Brunier, CC BY 4.0. Galactic coordinates, centre in the middle.
const milchstrassenBild = 'pages:energie/sternenhimmel/milchstrasse.webp';

String mondBild(double elongation) {
  final i = ((elongation % 360) / 12).round() % 30;
  return 'pages:ursprung/himmel/mond/${i.toString().padLeft(2, '0')}.webp';
}

double _stufe(double von, double bis, double x) {
  final t = ((x - von) / (bis - von)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

/// Colour of the air at [hoehe] degrees, [neben] degrees of azimuth beside
/// the sun, which stands at [sonne] degrees.
Color luftFarbe(double hoehe, double neben, double sonne) {
  final tag = _stufe(-13, 5, sonne);
  final h = (hoehe.clamp(0.0, 90.0)) / 90;
  final oben = math.pow(h, 0.45).toDouble();
  final nacht =
      Color.lerp(const Color(0xFF111A2B), const Color(0xFF04060D), oben)!;
  final hell =
      Color.lerp(const Color(0xFFB4CDE6), const Color(0xFF2E63B0), oben)!;
  final grund = Color.lerp(nacht, hell, math.pow(tag, 1.6).toDouble())!;
  // Dusk glows low in the sky on the side of the sun.
  final zeit = math.exp(-math.pow((sonne + 3) / 5.5, 2));
  final seite = math.pow(math.cos(neben * math.pi / 360).abs(), 5);
  final tief = math.exp(-math.max(hoehe, 0) / 11);
  final glut = (0.92 * zeit * seite * tief).clamp(0.0, 1.0);
  return Color.lerp(grund, const Color(0xFFE48A4C), glut)!;
}

class SternenMaler extends CustomPainter {
  SternenMaler({
    required this.himmel,
    required this.blick,
    required this.weite,
    required this.tageslicht,
    required this.linien,
    required this.mondElongation,
    this.auswahl,
    this.schrift,
    this.schriftSkala = 1,
  }) : super(repaint: Listenable.merge([blick, weite, WBPictures.changes]));

  final Himmel himmel;
  final ValueNotifier<Blick> blick;

  /// Degrees across the screen.
  final ValueNotifier<double> weite;

  /// Show the real light of the hour; otherwise it is always night.
  final bool tageslicht;

  /// Figures and names.
  final bool linien;
  final double mondElongation;
  final HimmelsTreffer? auswahl;
  final String? schrift;
  final double schriftSkala;

  final _belegt = <Rect>[];

  double get _sonne => tageslicht ? himmel.sonnenHoehe : -40;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rahmen = Offset.zero & size;
    canvas.clipRect(rahmen);
    _belegt.clear();
    final f = Bildflaeche(blick.value, size.width, size.height, weite.value);
    final dunkel = 1 - _stufe(-14, -3, _sonne);
    _luft(canvas, size, f);
    if (dunkel > 0.02) {
      _milch(canvas, f, dunkel);
      if (linien) _figuren(canvas, size, f, dunkel);
      _sterne(canvas, size, f, dunkel);
    }
    _koerper(canvas, size, f, dunkel);
    _land(canvas, size, f);
    _namen(canvas, size, f, dunkel);
  }

  Offset? _ort(Bildflaeche f, Richtung d) {
    final p = f.ort(d);
    return p == null ? null : Offset(p.$1, p.$2);
  }

  // --- Air ---

  static const _luftHoehen = [
    -4.0,
    0.0,
    3.0,
    7.0,
    13.0,
    22.0,
    36.0,
    55.0,
    90.0
  ];
  static const _luftSchritt = 10;

  void _luft(Canvas canvas, Size size, Bildflaeche f) {
    canvas.drawRect(
        Offset.zero & size, Paint()..color = luftFarbe(60, 180, _sonne));
    final sonnenAz = hoeheAzimut(himmel.koerperMit('sun').richtung).$2;
    _netz(
      canvas,
      f,
      spalten: 360 ~/ _luftSchritt,
      reihen: _luftHoehen.length,
      richtung: (s, r) =>
          richtungAus(_luftHoehen[r], (s * _luftSchritt).toDouble()),
      farbe: (s, r) {
        var neben = (s * _luftSchritt - sonnenAz).abs() % 360;
        if (neben > 180) neben = 360 - neben;
        return luftFarbe(_luftHoehen[r], neben, _sonne);
      },
    );
  }

  /// A grid over a part of the sphere, coloured at its corners and, with
  /// [bild], covered by a picture.
  void _netz(
    Canvas canvas,
    Bildflaeche f, {
    required int spalten,
    required int reihen,
    required Richtung Function(int s, int r) richtung,
    required Color Function(int s, int r) farbe,
    ui.Image? bild,
    Offset Function(int s, int r)? stelle,
  }) {
    final breit = spalten + 1;
    final punkte = List<Offset?>.filled(breit * reihen, null);
    final positionen = Float32List(breit * reihen * 2);
    final farben = Int32List(breit * reihen);
    final stellen = bild == null ? null : Float32List(breit * reihen * 2);
    for (var r = 0; r < reihen; r++) {
      for (var s = 0; s < breit; s++) {
        final i = r * breit + s;
        final p = _ort(f, richtung(s, r));
        punkte[i] = p;
        if (p == null) continue;
        positionen[2 * i] = p.dx;
        positionen[2 * i + 1] = p.dy;
        farben[i] = farbe(s, r).toARGB32();
        if (stellen != null) {
          final o = stelle!(s, r);
          stellen[2 * i] = o.dx;
          stellen[2 * i + 1] = o.dy;
        }
      }
    }
    final ecken = <int>[];
    for (var r = 0; r + 1 < reihen; r++) {
      for (var s = 0; s < spalten; s++) {
        final a = r * breit + s;
        final b = a + 1;
        final c = a + breit;
        final d = c + 1;
        if (punkte[a] == null ||
            punkte[b] == null ||
            punkte[c] == null ||
            punkte[d] == null) {
          continue;
        }
        ecken.addAll([a, b, c, b, d, c]);
      }
    }
    if (ecken.isEmpty) return;
    final paint = Paint();
    if (bild != null) {
      paint
        ..blendMode = BlendMode.plus
        ..shader = ui.ImageShader(
            bild, TileMode.clamp, TileMode.clamp, Matrix4.identity().storage,
            filterQuality: FilterQuality.medium);
    }
    canvas.drawVertices(
      ui.Vertices.raw(
        VertexMode.triangles,
        positionen,
        textureCoordinates: stellen,
        colors: farben,
        indices: Uint16List.fromList(ecken),
      ),
      bild == null ? BlendMode.dst : BlendMode.modulate,
      paint,
    );
  }

  // --- Milky Way ---

  static const _milchSpalten = 60; // 6 degrees each
  static const _milchReihen = 17; // 7.5 degrees each, from -60 to 60

  double _l(int s) => -180.0 + s * 6;
  double _b(int r) => -60.0 + r * 7.5;

  void _milch(Canvas canvas, Bildflaeche f, double dunkel) {
    final bild = WBPictures.get(milchstrassenBild);
    final w = bild?.width.toDouble() ?? 1;
    final h = bild?.height.toDouble() ?? 1;
    final netz = _milchNetz[himmel] ??= [
      for (var r = 0; r < _milchReihen; r++)
        for (var s = 0; s <= _milchSpalten; s++)
          himmel.milchstrasse(_l(s), _b(r)),
    ];
    Richtung d(int s, int r) => netz[r * (_milchSpalten + 1) + s];
    _netz(
      canvas,
      f,
      spalten: _milchSpalten,
      reihen: _milchReihen,
      richtung: d,
      bild: bild,
      stelle: (s, r) =>
          Offset(w / 2 - _l(s) / 360 * w, h / 2 - _b(r) / 180 * h),
      farbe: (s, r) {
        final hoehe = math.asin(d(s, r)[2].clamp(-1.0, 1.0)) * 180 / math.pi;
        var a = 0.9 * dunkel * luftDurchlass(hoehe);
        if (bild != null) return Colors.white.withValues(alpha: a);
        // Without the picture a soft band stands in.
        final band = math.exp(-math.pow(_b(r) / 9, 2));
        final mitte = 0.35 + 0.65 * math.exp(-math.pow(_l(s) / 60, 2));
        a *= 0.22 * band * mitte;
        return const Color(0xFFCBD3E6).withValues(alpha: a);
      },
    );
  }

  static final _milchNetz = Expando<List<Richtung>>();

  // --- Stars ---

  void _sterne(Canvas canvas, Size size, Bildflaeche f, double dunkel) {
    final feld = (Offset.zero & size).inflate(12);
    final voll = Paint();
    // Zooming in shows the stars larger, but not as discs.
    final zoom = math.sqrt(65 / weite.value).clamp(0.85, 1.6);
    for (final s in himmel.sterne) {
      if (s.richtung[2] < -0.02) continue;
      final p = _ort(f, s.richtung);
      if (p == null || !feld.contains(p)) continue;
      final hoehe = math.asin(s.richtung[2]) * 180 / math.pi;
      final luft = luftDurchlass(hoehe);
      final g = s.groesse - 2.5 * math.log(math.max(luft, 0.01)) / math.ln10;
      if (g > 6.5) continue;
      final farbe = Color.lerp(
          const Color(0xFFFFB27A), Color(s.farbe), 0.55 + 0.45 * luft)!;
      final r = (3.1 * math.pow(10, -0.13 * (g + 1.4)) + 0.25) * zoom;
      final a = (1.15 - 0.11 * g).clamp(0.25, 1.0) * dunkel;
      if (g < 2.2) {
        final hof = r * (g < 0.6 ? 5.5 : 3.6);
        canvas.drawCircle(
            p,
            hof,
            Paint()
              ..blendMode = BlendMode.plus
              ..shader = ui.Gradient.radial(p, hof, [
                farbe.withValues(alpha: 0.42 * a),
                farbe.withValues(alpha: 0.08 * a),
                farbe.withValues(alpha: 0),
              ], const [
                0,
                0.4,
                1,
              ]));
      }
      canvas.drawCircle(p, r, voll..color = farbe.withValues(alpha: a));
      if (g < 1.6) {
        // The core of a bright star is burnt out to white.
        canvas.drawCircle(
            p, r * 0.55, voll..color = Colors.white.withValues(alpha: 0.9 * a));
      }
    }
  }

  void _figuren(Canvas canvas, Size size, Bildflaeche f, double dunkel) {
    final strich = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.1;
    for (final kurz in urBildNamen.keys) {
      final gewaehlt = auswahl?.bild == kurz;
      strich
        ..color = gewaehlt
            ? _gold.withValues(alpha: 0.85)
            : const Color(0xFF9DB7E8).withValues(alpha: 0.30 * dunkel)
        ..strokeWidth = gewaehlt ? 1.8 : 1.1;
      for (final l in urhimmelFiguren[kurz] ?? const <List<int>>[]) {
        for (var i = 1; i < l.length; i++) {
          final sa = himmel.sternNr[l[i - 1]];
          final sb = himmel.sternNr[l[i]];
          if (sa == null || sb == null) continue;
          final a = _ort(f, sa.richtung);
          final b = _ort(f, sb.richtung);
          if (a == null || b == null) continue;
          final lang = (b - a).distance;
          if (lang < 12 || lang > size.longestSide * 1.5) continue;
          // The line stops before the star so that it keeps its light.
          final v = (b - a) / lang * 5;
          canvas.drawLine(a + v, b - v, strich);
        }
      }
    }
  }

  // --- Sun, moon and planets ---

  static const _planetFarben = {
    'mercury': Color(0xFFE8DCCB),
    'venus': Color(0xFFFFF6DC),
    'mars': Color(0xFFFF9F6B),
    'jupiter': Color(0xFFFFEBC8),
    'saturn': Color(0xFFFFE2A8),
  };

  static const _planetRadius = {
    'mercury': 2.3,
    'venus': 4.2,
    'mars': 2.6,
    'jupiter': 3.5,
    'saturn': 2.5,
  };

  void _koerper(Canvas canvas, Size size, Bildflaeche f, double dunkel) {
    for (final k in himmel.koerper) {
      if (k.hoehe < -2) continue;
      final p = _ort(f, k.richtung);
      if (p == null || !(Offset.zero & size).inflate(120).contains(p)) continue;
      if (k.schluessel == 'sun') {
        final weit = tageslicht ? 130.0 : 46.0;
        canvas.drawCircle(
            p,
            weit,
            Paint()
              ..blendMode = BlendMode.plus
              ..shader = ui.Gradient.radial(p, weit, [
                const Color(0xFFFFFBF0),
                const Color(0x99FFE7B0),
                const Color(0x22FFD080),
                const Color(0x00FFD080),
              ], const [
                0.08,
                0.16,
                0.45,
                1,
              ]));
      } else if (k.schluessel == 'moon') {
        _mond(canvas, f, k.richtung, p);
      } else {
        final farbe = _planetFarben[k.schluessel];
        if (farbe == null) continue;
        final luft = luftDurchlass(k.hoehe);
        // By day only Venus is bright enough.
        final a = luft * (k.schluessel == 'venus' ? 1.0 : dunkel);
        if (a < 0.05) continue;
        final r = _planetRadius[k.schluessel]!;
        canvas.drawCircle(
            p,
            r * 6,
            Paint()
              ..blendMode = BlendMode.plus
              ..shader = ui.Gradient.radial(p, r * 6, [
                farbe.withValues(alpha: 0.5 * a),
                farbe.withValues(alpha: 0.09 * a),
                farbe.withValues(alpha: 0),
              ], const [
                0,
                0.4,
                1,
              ]));
        canvas.drawCircle(p, r, Paint()..color = farbe.withValues(alpha: a));
      }
    }
  }

  /// The moon is drawn several times larger than it stands in the sky, so
  /// that its phase can be seen; its photo is turned like the real one.
  void _mond(Canvas canvas, Bildflaeche f, Richtung d, Offset p) {
    final r = math.max(16.0, 1.3 * f.jeGrad);
    canvas.drawCircle(
        p,
        r * 3.2,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(p, r * 3.2, const [
            Color(0x44DDE6F5),
            Color(0x11DDE6F5),
            Color(0x00DDE6F5),
          ], const [
            0.2,
            0.5,
            1,
          ]));
    final bild = WBPictures.get(mondBild(mondElongation));
    if (bild == null) {
      canvas.drawCircle(p, r * 0.9, Paint()..color = const Color(0xFFE9E6DC));
      return;
    }
    // North of the moon points to the pole of the sky.
    final pol = richtungAus(himmel.breite, 0);
    final nord = einheit([for (var i = 0; i < 3; i++) d[i] + 0.01 * pol[i]]);
    final q = nord == null ? null : _ort(f, nord);
    final winkel = q == null ? 0.0 : math.atan2(q.dx - p.dx, p.dy - q.dy);
    canvas
      ..save()
      ..translate(p.dx, p.dy)
      ..rotate(winkel)
      ..drawImageRect(
          bild,
          Offset.zero & Size(bild.width.toDouble(), bild.height.toDouble()),
          Rect.fromCircle(center: Offset.zero, radius: r),
          Paint()
            ..blendMode = BlendMode.plus
            ..filterQuality = FilterQuality.medium)
      ..restore();
  }

  // --- Land ---

  static const _landTiefen = [0.0, -5.0, -14.0, -30.0, -55.0, -89.9];

  /// Height of the hills at [az], the same shape on every day.
  double _huegel(double az) {
    final a = az * math.pi / 180;
    return 1.5 +
        0.9 * math.sin(3 * a + 1.1) +
        0.55 * math.sin(7 * a + 2.3) +
        0.25 * math.sin(17 * a + 0.4);
  }

  double _zufall(int i) {
    final x = math.sin(i * 127.1 + 311.7) * 43758.5453;
    return x - x.floorToDouble();
  }

  void _land(Canvas canvas, Size size, Bildflaeche f) {
    final hell = _stufe(-10, 12, _sonne);
    final fern =
        Color.lerp(const Color(0xFF080B0E), const Color(0xFF3B4A41), hell)!;
    final nah =
        Color.lerp(const Color(0xFF020303), const Color(0xFF1C2620), hell)!;
    _netz(
      canvas,
      f,
      spalten: 90,
      reihen: _landTiefen.length,
      richtung: (s, r) {
        final az = s * 4.0;
        return richtungAus(r == 0 ? _huegel(az) : _landTiefen[r], az);
      },
      farbe: (s, r) => Color.lerp(fern, nah, math.min(1, r / 3))!,
    );
    // A row of spruces on the ridge, only where the eye looks.
    final (hoehe, richtung) = hoeheAzimut(f.blick.vorn);
    if (hoehe.abs() > 65) return;
    final halb = math.min(175.0,
        weite.value * 0.9 / math.max(0.25, math.cos(hoehe * math.pi / 180)));
    const abstand = 0.55;
    final erster = ((richtung - halb) / abstand).floor();
    final letzter = ((richtung + halb) / abstand).ceil();
    const anzahl = 360 / abstand;
    final wald = Path();
    var offen = false;
    Offset? unten;
    for (var i = erster; i <= letzter; i++) {
      final nr = (i % anzahl).floor();
      final gross = 0.25 + 1.1 * _zufall(nr) * (0.4 + 0.6 * _zufall(nr ~/ 9));
      final mitte = i * abstand;
      final h = _huegel(mitte);
      final breit = 0.16 + 0.12 * _zufall(nr + 5000);
      for (final (da, dh) in [
        (-abstand / 2, -0.15),
        (-breit, 0.05 * gross),
        (-breit * 0.45, 0.45 * gross),
        (-breit * 0.6, 0.45 * gross),
        (0.0, gross),
        (breit * 0.6, 0.45 * gross),
        (breit * 0.45, 0.45 * gross),
        (breit, 0.05 * gross),
      ]) {
        final p = _ort(f, richtungAus(h + dh, mitte + da));
        if (p == null) continue;
        if (!offen) {
          final fuss = _ort(f, richtungAus(h - 1.5, mitte + da));
          if (fuss == null) continue;
          unten = fuss;
          wald.moveTo(fuss.dx, fuss.dy);
          offen = true;
        }
        wald.lineTo(p.dx, p.dy);
      }
    }
    if (unten == null) return;
    // Back below the ridge.
    for (var i = letzter; i >= erster; i -= 4) {
      final az = i * abstand;
      final p = _ort(f, richtungAus(_huegel(az) - 1.5, az));
      if (p != null) wald.lineTo(p.dx, p.dy);
    }
    wald.close();
    canvas.drawPath(wald, Paint()..color = fern);
  }

  // --- Names ---

  static const _richtungen = [
    'Norden',
    'Nordosten',
    'Osten',
    'Südosten',
    'Süden',
    'Südwesten',
    'Westen',
    'Nordwesten',
  ];

  void _namen(Canvas canvas, Size size, Bildflaeche f, double dunkel) {
    for (var i = 0; i < 8; i++) {
      final p = _ort(f, richtungAus(-1.2, i * 45.0));
      if (p != null) {
        _text(canvas, size, _richtungen[i], p + const Offset(0, 14), 14,
            i.isEven ? Colors.white : Colors.white70);
      }
    }
    final wahl = auswahl;
    for (final k in himmel.koerper) {
      if (k.hoehe < 0) continue;
      if (k.schluessel == 'uranus' || k.schluessel == 'neptune') continue;
      if (tageslicht &&
          dunkel < 0.3 &&
          !const {'sun', 'moon', 'venus'}.contains(k.schluessel)) {
        continue;
      }
      final p = _ort(f, k.richtung);
      if (p == null) continue;
      final weg =
          k.schluessel == 'moon' ? math.max(16.0, 1.3 * f.jeGrad) + 12 : 18.0;
      _text(canvas, size, k.name, p + Offset(0, weg), 14,
          const Color(0xFFFFE9B8));
      if (wahl?.koerper == k.schluessel) _ring(canvas, p, weg);
    }
    if (dunkel < 0.3) return;
    if (wahl?.nr case final int nr) {
      final s = himmel.sternNr[nr];
      final p = s == null ? null : _ort(f, s.richtung);
      if (p != null) _ring(canvas, p, 14);
    }
    if (!linien) return;
    for (final e in urSternNamen.entries) {
      final s = himmel.sternNr[e.key];
      if (s == null || s.richtung[2] < 0.03) continue;
      final p = _ort(f, s.richtung);
      if (p == null) continue;
      _text(canvas, size, e.value, p + const Offset(0, 14), 12, Colors.white);
    }
    for (final e in urBildNamen.entries) {
      final m = himmel.mitte(e.key);
      if (m == null || m[2] < 0.05) continue;
      final p = _ort(f, m);
      if (p == null) continue;
      _text(canvas, size, e.value, p, 13,
          wahl?.bild == e.key ? _gold : const Color(0xFFA9BDE8));
    }
  }

  void _ring(Canvas canvas, Offset p, double r) => canvas.drawCircle(
      p,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = _gold);

  void _text(Canvas canvas, Size size, String t, Offset mitte, double gross,
      Color farbe) {
    if (!(Offset.zero & size).contains(mitte)) return;
    final tp = TextPainter(
      text: TextSpan(
          text: t,
          style: TextStyle(
              fontFamily: schrift,
              color: farbe,
              fontSize: gross * schriftSkala,
              shadows: const [Shadow(color: Colors.black, blurRadius: 5)])),
      textDirection: TextDirection.ltr,
    )..layout();
    final o = mitte - Offset(tp.width / 2, tp.height / 2);
    final platz = (o & tp.size).inflate(2);
    // A word that would cover another one is left out.
    if (!_belegt.any(platz.overlaps)) {
      _belegt.add(platz);
      tp.paint(canvas, o);
    }
    tp.dispose();
  }

  @override
  bool shouldRepaint(SternenMaler alt) =>
      alt.himmel != himmel ||
      alt.tageslicht != tageslicht ||
      alt.linien != linien ||
      alt.auswahl != auswahl ||
      alt.schriftSkala != schriftSkala;
}
