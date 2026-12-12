// Turning a sheet of paper: the page folds over along a slightly slanted
// line that wanders from the outer edge to the spine. Behind the line lies the
// next page, on it the back of the sheet with the light of its curve.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

class Umblaettern extends StatelessWidget {
  const Umblaettern({
    super.key,
    required this.fortschritt,
    required this.oben,
    required this.unten,
    required this.rueckseite,
  });

  /// 0 = [oben] lies flat, 1 = it is turned over completely.
  final Animation<double> fortschritt;
  final Widget oben;
  final Widget unten;

  /// Colour of the back of the sheet.
  final Color rueckseite;

  @override
  Widget build(BuildContext context) {
    final obereSeite = RepaintBoundary(child: oben);
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(child: unten),
        IgnorePointer(
          child: CustomPaint(painter: _SchattenUnten(fortschritt)),
        ),
        ClipPath(clipper: _Flach(fortschritt), child: obereSeite),
        IgnorePointer(
          child: CustomPaint(painter: _Rueckseite(fortschritt, rueckseite)),
        ),
      ],
    );
  }
}

/// The line the sheet is folded along.
class Falz {
  Falz(this.t, this.seite)
      : winkel = 0.16 * math.sin(math.pi * t),
        fuss = Offset(seite.width * (1 - t), seite.height);

  final double t;
  final Size seite;
  final double winkel;

  /// Where the line meets the lower edge.
  final Offset fuss;

  Offset get _laengs => Offset(math.sin(winkel), -math.cos(winkel));

  /// Across the line, towards the outer edge.
  Offset get quer => Offset(math.cos(winkel), math.sin(winkel));

  double get _weit => seite.width + seite.height * 2;

  Path _haelfte(double richtung) {
    final a = fuss + _laengs * _weit;
    final b = fuss - _laengs * _weit;
    final raus = quer * (_weit * richtung);
    return Path()
      ..addPolygon([a, b, b + raus, a + raus], true);
  }

  /// What still lies flat.
  Path get flach => _haelfte(-1);

  /// What is lifted, in its old place.
  Path get gehoben => Path.combine(
        PathOperation.intersect,
        _haelfte(1),
        Path()..addRect(Offset.zero & seite),
      );

  /// Mirrors at the line.
  Float64List get spiegelung {
    final d = _laengs;
    final xx = 2 * d.dx * d.dx - 1;
    final xy = 2 * d.dx * d.dy;
    final yy = 2 * d.dy * d.dy - 1;
    return Float64List.fromList([
      xx, xy, 0, 0, //
      xy, yy, 0, 0, //
      0, 0, 1, 0, //
      fuss.dx - xx * fuss.dx - xy * fuss.dy,
      fuss.dy - xy * fuss.dx - yy * fuss.dy,
      0,
      1,
    ]);
  }
}

class _Flach extends CustomClipper<Path> {
  _Flach(this.t) : super(reclip: t);

  final Animation<double> t;

  @override
  Path getClip(Size size) => t.value <= 0
      ? (Path()..addRect(Offset.zero & size))
      : Falz(t.value, size).flach;

  @override
  bool shouldReclip(_Flach old) => old.t != t;
}

/// The lifted sheet takes the light from the page below it.
class _SchattenUnten extends CustomPainter {
  _SchattenUnten(this.t) : super(repaint: t);

  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t.value <= 0 || t.value >= 1) return;
    final falz = Falz(t.value, size);
    final hub = math.sin(math.pi * t.value);
    canvas
      ..clipRect(Offset.zero & size)
      ..drawPath(
        falz.gehoben,
        Paint()
          ..shader = ui.Gradient.linear(
            falz.fuss,
            falz.fuss + falz.quer * (12 + size.width * 0.18 * hub),
            [
              Color.fromRGBO(20, 12, 4, 0.20 + 0.28 * hub),
              const Color(0x00140C04),
            ],
          ),
      );
  }

  @override
  bool shouldRepaint(_SchattenUnten old) => old.t != t;
}

/// Back of the sheet with the round of the fold, and its shadow on the part
/// that still lies flat.
class _Rueckseite extends CustomPainter {
  _Rueckseite(this.t, this.farbe) : super(repaint: t);

  final Animation<double> t;
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    if (t.value <= 0 || t.value >= 1) return;
    final falz = Falz(t.value, size);
    final hub = math.sin(math.pi * t.value);
    final blatt = falz.gehoben;
    const dunkel = Color(0xFF140C04);
    canvas
      ..clipRect(Offset.zero & size)
      ..transform(falz.spiegelung)
      ..drawPath(
        blatt,
        Paint()
          ..color = dunkel.withValues(alpha: 0.22 + 0.16 * hub)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5 + 9 * hub),
      )
      ..drawPath(blatt, Paint()..color = farbe)
      ..drawPath(
        blatt,
        Paint()
          ..shader = ui.Gradient.linear(
            falz.fuss,
            falz.fuss + falz.quer * (size.width * 0.5),
            [
              dunkel.withValues(alpha: 0.34),
              dunkel.withValues(alpha: 0.10),
              const Color(0x1FFFFFFF),
              dunkel.withValues(alpha: 0.02),
              dunkel.withValues(alpha: 0.10),
            ],
            const [0, 0.07, 0.17, 0.4, 1],
          ),
      );
  }

  @override
  bool shouldRepaint(_Rueckseite old) => old.t != t || old.farbe != farbe;
}
