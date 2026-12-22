// The wax seal on the cover of a sealed file, whole or broken: a photo of
// real red wax with its shadow. The drawn seal only stands in until the
// photo is loaded (or when there is no network).

import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../widgets/wb/wb_remote_picture.dart';

/// Photos of the seal (generated pictures of wax, cut free with their shadow).
String siegelBild(bool gebrochen) => gebrochen
    ? 'pages:versiegelt/siegel_gebrochen.webp'
    : 'pages:versiegelt/siegel_ganz.webp';

class WachsSiegel extends StatelessWidget {
  const WachsSiegel({super.key, required this.gebrochen});
  final bool gebrochen;

  @override
  Widget build(BuildContext context) => Semantics(
        label: gebrochen ? 'Das Siegel ist gebrochen' : 'Versiegelt',
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          child: WBRemotePicture(
            siegelBild(gebrochen),
            key: ValueKey(gebrochen),
            width: 68,
            height: 68,
            fit: BoxFit.contain,
            fallback: CustomPaint(
              size: const Size(68, 68),
              painter: _SiegelMaler(gebrochen),
            ),
          ),
        ),
      );
}

class _SiegelMaler extends CustomPainter {
  const _SiegelMaler(this.gebrochen);
  final bool gebrochen;

  /// Wax runs out unevenly, so the rim is a sum of slow waves.
  Path _rand(Offset m, double r) {
    final p = Path();
    for (var i = 0; i <= 72; i++) {
      final w = i / 72 * 2 * math.pi;
      final d = r *
          (1 +
              0.035 * math.sin(3 * w + 0.6) +
              0.03 * math.sin(5 * w + 2) +
              0.015 * math.sin(9 * w));
      final o = m + Offset(math.cos(w), math.sin(w)) * d;
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    return p..close();
  }

  void _wachs(Canvas canvas, Size size) {
    final m = size.center(Offset.zero);
    final r = size.width * 0.44;
    final rand = _rand(m, r);
    canvas.drawShadow(rand, Colors.black, 4, false);
    canvas.drawPath(
      rand,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.4, -0.5),
          radius: 1.1,
          colors: [Color(0xFFC8423A), Color(0xFF8E1D1C), Color(0xFF4F0D10)],
          stops: [0, 0.55, 1],
        ).createShader(Rect.fromCircle(center: m, radius: r)),
    );
    // The pressed field: dark edge towards the light, bright edge opposite.
    final feld = Rect.fromCircle(center: m, radius: r * 0.7);
    canvas.drawCircle(m, r * 0.7, Paint()..color = const Color(0x33000000));
    final strich = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawArc(feld, math.pi * 0.85, math.pi * 0.9, false,
        strich..color = const Color(0x99300508));
    canvas.drawArc(feld, -math.pi * 0.15, math.pi * 0.9, false,
        strich..color = const Color(0x88F09A8C));
    // A keyhole as emblem.
    final loch = Path()
      ..addOval(
          Rect.fromCircle(center: m - Offset(0, r * 0.16), radius: r * 0.2))
      ..moveTo(m.dx - r * 0.1, m.dy)
      ..lineTo(m.dx + r * 0.1, m.dy)
      ..lineTo(m.dx + r * 0.18, m.dy + r * 0.4)
      ..lineTo(m.dx - r * 0.18, m.dy + r * 0.4)
      ..close();
    canvas.drawPath(loch.shift(const Offset(0.8, 0.8)),
        Paint()..color = const Color(0x88F09A8C));
    canvas.drawPath(loch, Paint()..color = const Color(0xFF3A080B));
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (!gebrochen) {
      _wachs(canvas, size);
      return;
    }
    final w = size.width;
    final h = size.height;
    // One jagged crack from top to bottom; both halves drift apart.
    final riss = [
      Offset(w * 0.56, 0),
      Offset(w * 0.46, h * 0.28),
      Offset(w * 0.58, h * 0.46),
      Offset(w * 0.45, h * 0.68),
      Offset(w * 0.52, h),
    ];
    for (final links in [true, false]) {
      final aussen = links ? -w : w * 2;
      final haelfte = Path()..moveTo(aussen, 0);
      for (final p in riss) {
        haelfte.lineTo(p.dx, p.dy);
      }
      haelfte
        ..lineTo(aussen, h)
        ..close();
      canvas
        ..save()
        ..translate(w / 2, h / 2)
        ..translate(links ? -3 : 3, links ? 0 : 2)
        ..rotate(links ? -0.05 : 0.06)
        ..translate(-w / 2, -h / 2)
        ..clipPath(haelfte);
      _wachs(canvas, size);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SiegelMaler old) => old.gebrochen != gebrochen;
}
