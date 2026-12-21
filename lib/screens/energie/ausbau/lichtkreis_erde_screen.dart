// The Earth at night as a globe that can be turned, with a small warm light
// for everything that was lit.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/energie/altar_bilder.dart';
import '../../../services/energie/lichtkreis.dart';

const _bild = 'pages:energie/lichtkreis/erde_nacht.webp';
const _bogen = math.pi / 180;

/// Seen from far away: turns places on the Earth into places in the picture.
class ErdBlick {
  const ErdBlick(this.breite, this.laenge, this.mitte, this.radius);

  /// Place on the Earth that faces the viewer.
  final double breite;
  final double laenge;
  final Offset mitte;
  final double radius;

  /// Place in the picture and nearness to the viewer: 1 in the middle, 0 at
  /// the edge, below 0 on the far side.
  (Offset, double) ort(double b, double l) {
    final dl = (l - laenge) * _bogen, p = b * _bogen, m = breite * _bogen;
    final x = math.cos(p) * math.sin(dl);
    final y =
        math.cos(m) * math.sin(p) - math.sin(m) * math.cos(p) * math.cos(dl);
    final z =
        math.sin(m) * math.sin(p) + math.cos(m) * math.cos(p) * math.cos(dl);
    return (mitte + Offset(x, -y) * radius, z);
  }
}

class LichtkreisErde extends StatefulWidget {
  const LichtkreisErde({
    super.key,
    required this.lichter,
    required this.breite,
    this.gewaehlt,
    this.onLicht,
    this.nah = 1,
    this.ziel = (38, 12),
    this.anstoss = 0,
  });

  final List<KreisLicht> lichter;

  /// Width and height of the picture.
  final double breite;
  final String? gewaehlt;
  final ValueChanged<KreisLicht>? onLicht;

  /// How large the globe is, 1 shows all of it.
  final double nah;

  /// Latitude and longitude to look at. The globe turns there whenever
  /// [anstoss] changes, also when the person has turned it away.
  final (double, double) ziel;
  final int anstoss;

  @override
  State<LichtkreisErde> createState() => _LichtkreisErdeState();
}

class _LichtkreisErdeState extends State<LichtkreisErde>
    with SingleTickerProviderStateMixin {
  late double _b = widget.ziel.$1;
  late double _l = widget.ziel.$2;
  late double _nah = widget.nah;
  double _vonB = 0;
  double _vonL = 0;
  double _vonNah = 1;
  double _zuB = 0;
  double _zuL = 0;
  late final AnimationController _dreh;

  @override
  void initState() {
    super.initState();
    _dreh = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..addListener(_schritt);
    unawaited(AltarBilder.hole(_bild).then((s) {
      if (s != null && mounted) setState(() {});
    }));
  }

  void _schritt() {
    final t = Curves.easeInOut.transform(_dreh.value);
    // The short way around.
    final dl = (_zuL - _vonL + 540) % 360 - 180;
    setState(() {
      _b = _vonB + (_zuB - _vonB) * t;
      _l = _vonL + dl * t;
      _nah = _vonNah + (widget.nah - _vonNah) * t;
    });
  }

  @override
  void didUpdateWidget(LichtkreisErde alt) {
    super.didUpdateWidget(alt);
    final dreht = alt.anstoss != widget.anstoss;
    if (!dreht && alt.nah == widget.nah) return;
    // Coming closer keeps the place the person turned to.
    _zuB = dreht ? widget.ziel.$1 : _b;
    _zuL = dreht ? widget.ziel.$2 : _l;
    if (MediaQuery.disableAnimationsOf(context)) {
      // Building follows anyway.
      _b = _zuB;
      _l = _zuL;
      _nah = widget.nah;
      return;
    }
    _vonB = _b;
    _vonL = _l;
    _vonNah = _nah;
    unawaited(_dreh.forward(from: 0));
  }

  @override
  void dispose() {
    _dreh.dispose();
    super.dispose();
  }

  ErdBlick get _blick => ErdBlick(_b, _l,
      Offset(widget.breite / 2, widget.breite / 2), widget.breite * .46 * _nah);

  void _tipp(Offset p) {
    KreisLicht? naechstes;
    var weit = 30.0;
    for (final l in widget.lichter) {
      final o = l.punkt;
      if (o == null) continue;
      final (ort, z) = _blick.ort(o.$1, o.$2);
      final d = (ort - p).distance;
      if (z > 0 && d < weit) {
        weit = d;
        naechstes = l;
      }
    }
    if (naechstes != null) widget.onLicht?.call(naechstes);
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Erde bei Nacht mit ${widget.lichter.length} Lichtern. Alle '
            'Lichter stehen auch in der Liste darunter.',
        image: true,
        child: GestureDetector(
          onTapUp: (d) => _tipp(d.localPosition),
          // Only sideways, so the page can still be scrolled.
          onHorizontalDragUpdate: (d) {
            _dreh.stop();
            setState(() => _l =
                (_l - d.delta.dx / _blick.radius / _bogen + 540) % 360 - 180);
          },
          child: ClipRect(
            child: CustomPaint(
              size: Size.square(widget.breite),
              painter: _Maler(_blick, widget.lichter, widget.gewaehlt,
                  AltarBilder.da(_bild)?.bild),
            ),
          ),
        ),
      );
}

class _Maler extends CustomPainter {
  const _Maler(this.blick, this.lichter, this.gewaehlt, this.erde);
  final ErdBlick blick;
  final List<KreisLicht> lichter;
  final String? gewaehlt;
  final ui.Image? erde;

  @override
  bool shouldRepaint(_Maler alt) => true;

  @override
  void paint(Canvas canvas, Size size) {
    final m = blick.mitte, r = blick.radius;
    // Thin air around the edge.
    canvas.drawCircle(
        m,
        r * 1.05,
        Paint()
          ..shader = ui.Gradient.radial(m, r * 1.05, const [
            Color(0x00325C9A),
            Color(0x66416FB4),
            Color(0x00325C9A),
          ], const [
            .92,
            .955,
            1
          ]));
    canvas.drawCircle(m, r, Paint()..color = const Color(0xFF070B16));
    final bild = erde;
    if (bild != null) _kugel(canvas, bild);
    // Darker towards the edge, as on every round thing.
    canvas.drawCircle(
        m,
        r,
        Paint()
          ..shader = ui.Gradient.radial(m, r, const [
            Color(0x00000000),
            Color(0x1A000000),
            Color(0x99000008),
          ], const [
            0,
            .7,
            1
          ]));
    for (final l in lichter) {
      _licht(canvas, l);
    }
  }

  void _kugel(Canvas canvas, ui.Image bild) {
    const spalten = 90, zeilen = 45;
    final orte = <Offset>[], texte = <Offset>[], ecken = <int>[];
    final vorn = <bool>[];
    for (var j = 0; j <= zeilen; j++) {
      for (var i = 0; i <= spalten; i++) {
        final (platz, z) =
            blick.ort(90 - 180.0 * j / zeilen, -180 + 360.0 * i / spalten);
        var o = platz;
        if (z < 0) {
          // Just behind the edge: pulled onto it, so the edge stays round.
          final w = o - blick.mitte;
          o = blick.mitte + w * (blick.radius / math.max(w.distance, 1e-6));
        }
        orte.add(o);
        vorn.add(z >= 0);
        texte.add(Offset(bild.width * i / spalten, bild.height * j / zeilen));
        if (i < spalten && j < zeilen) {
          final a = j * (spalten + 1) + i;
          ecken.addAll([
            a, a + 1, a + spalten + 1, //
            a + 1, a + spalten + 2, a + spalten + 1,
          ]);
        }
      }
    }
    final sichtbar = <int>[
      for (var k = 0; k < ecken.length; k += 3)
        if (vorn[ecken[k]] || vorn[ecken[k + 1]] || vorn[ecken[k + 2]])
          for (var n = 0; n < 3; n++) ecken[k + n],
    ];
    canvas.drawVertices(
        ui.Vertices(ui.VertexMode.triangles, orte,
            textureCoordinates: texte, indices: sichtbar),
        BlendMode.srcOver,
        Paint()
          ..shader = ui.ImageShader(
              bild, TileMode.clamp, TileMode.clamp, Matrix4.identity().storage,
              filterQuality: FilterQuality.medium));
  }

  void _licht(Canvas canvas, KreisLicht l) {
    final p = l.punkt;
    if (p == null) return;
    final (o, z) = blick.ort(p.$1, p.$2);
    if (z <= .02) return;
    final da = l.id == gewaehlt;
    final kraft = math.min(1.0, z * 4);
    // More people, a slightly wider glow.
    final double r = (da ? 22.0 : 13.0) + math.min(8.0, math.sqrt(l.mit));
    canvas
      ..drawCircle(
          o,
          r,
          Paint()
            ..blendMode = BlendMode.plus
            ..shader = ui.Gradient.radial(o, r, [
              const Color(0xFFFFB45C).withValues(alpha: .6 * kraft),
              const Color(0xFFFF9A3C).withValues(alpha: .16 * kraft),
              const Color(0x00FF9A3C),
            ], const [
              0,
              .4,
              1
            ]))
      ..drawCircle(
          o,
          da ? 3.4 : 2.2,
          Paint()
            ..color = const Color(0xFFFFF1D6).withValues(alpha: kraft)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .6));
  }
}
