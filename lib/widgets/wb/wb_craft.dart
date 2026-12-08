// Graphics made of real materials: photographed paper, slate, brass and
// stones, with lines drawn as brass rods or ink on top.

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../cinematic/wb_remote_asset.dart';
import 'wb_remote_picture.dart';

/// Light comes from the upper left everywhere.
const _shadow = Offset(1.2, 2.2);

/// Dark brown ink for writing on [WBBoard.paper].
const wbInk = Color(0xFF33261A);

class WBBoard extends StatelessWidget {
  const WBBoard.slate({super.key, this.child})
      : asset = 'assets/craft/slate.webp',
        _base = const Color(0xFF24252A);
  const WBBoard.paper({super.key, this.child})
      : asset = 'assets/craft/paper.webp',
        _base = const Color(0xFFC4AC84);

  final String asset;
  final Color _base;
  final Widget? child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          boxShadow: const [
            BoxShadow(
                color: Color(0xB3000000), blurRadius: 14, offset: Offset(3, 7)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (_, box) => WBRemotePicture(
                    asset,
                    width: box.maxWidth,
                    height: box.maxHeight,
                    fit: BoxFit.cover,
                    fallback: ColoredBox(color: _base),
                  ),
                ),
              ),
              // Cut edge: lit on top, dark below.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0x33FFFFFF)),
                    gradient: const RadialGradient(
                      center: Alignment(-0.4, -0.5),
                      radius: 1.3,
                      colors: [Color(0x00000000), Color(0x59000000)],
                      stops: [0.45, 1],
                    ),
                  ),
                ),
              ),
              if (child != null) child!,
            ],
          ),
        ),
      );
}

/// Brass wheel that turns on a slate wall, for the top of a page.
class WBBrassWheel extends StatelessWidget {
  const WBBrassWheel({
    super.key,
    required this.turn,
    required this.centre,
    this.petals = false,
    this.padding = EdgeInsets.zero,
  });

  /// One full turn from 0 to 1.
  final Animation<double> turn;
  final Widget centre;

  /// Twelve petals, otherwise the flower of life.
  final bool petals;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (r) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Colors.white, Colors.transparent],
            stops: [0, 0.7, 1],
          ).createShader(r),
          child: LayoutBuilder(
            builder: (_, box) => WBRemotePicture(
              'assets/craft/slate.webp',
              width: box.maxWidth,
              height: box.maxHeight,
              fit: BoxFit.cover,
              fallback: const ColoredBox(color: Color(0xFF1C1D21)),
            ),
          ),
        ),
        Padding(
          padding: padding,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: turn,
              builder: (_, child) => CustomPaint(
                painter: _WheelPainter(still ? 0 : turn.value, petals),
                child: child,
              ),
              child: Center(child: centre),
            ),
          ),
        ),
      ],
    );
  }
}

class _WheelPainter extends CustomPainter {
  const _WheelPainter(this.turn, this.petals);

  final double turn;
  final bool petals;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2 - 6;
    if (r <= 0) return;
    final c = size.center(Offset.zero);
    Path placed(Path p, double angle) =>
        p.transform(Matrix4.rotationZ(angle + turn * 2 * math.pi).storage);
    final inner = Path();
    for (var i = 0; i < (petals ? 12 : 6); i++) {
      final one = Path()
        ..addOval(petals
            ? Rect.fromCenter(
                center: Offset(0, -r * 0.62), width: r * 0.34, height: r * 0.76)
            : Rect.fromCircle(center: Offset(0, -r / 2), radius: r / 2));
      inner.addPath(placed(one, i * math.pi / (petals ? 6 : 3)), Offset.zero);
    }
    if (!petals) {
      inner.addOval(Rect.fromCircle(center: Offset.zero, radius: r / 2));
    }
    // The path turns, not the canvas: the light stays where it is.
    craftRod(canvas, inner.shift(c), 3);
    craftRod(canvas, Path()..addOval(Rect.fromCircle(center: c, radius: r)), 6);
  }

  @override
  bool shouldRepaint(_WheelPainter old) =>
      old.turn != turn || old.petals != petals;
}

enum WBStone {
  weiss,
  grau,
  schwarz,
  blau,
  rot,
  gelb,
  gruen,
  orange,
  lila,
  braun,
  tuerkis;

  /// Stone of a chakra, 1 (root) to 7 (crown).
  static WBStone chakra(int index) =>
      const [rot, orange, gelb, gruen, tuerkis, blau, lila][index - 1];

  /// Same by German name, such as Herz-Chakra.
  static WBStone chakraNamed(String name) {
    const order = [
      'Wurzel', 'Sakral', 'Solar', 'Herz', 'Hals', 'Stirn', 'Krone', //
    ];
    final i = order.indexWhere(name.startsWith);
    return i < 0 ? weiss : chakra(i + 1);
  }
}

/// Polished stone in a brass setting.
class WBGem extends StatelessWidget {
  const WBGem(this.stone, {super.key, required this.size});

  final WBStone stone;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xCC000000),
              blurRadius: size * 0.16,
              offset: Offset(size * 0.05, size * 0.1),
            ),
          ],
        ),
        child: WBRemotePicture(
          'assets/craft/gem_${stone.name}.webp',
          width: size,
          height: size,
          fallback: SizedBox.square(
            dimension: size,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                  shape: BoxShape.circle, color: Color(0xFF6E5B36)),
            ),
          ),
        ),
      );
}

/// Round brass rod that follows [path].
void craftRod(Canvas canvas, Path path, double width, {bool bright = true}) {
  Paint line(Color color, double w) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = w
    ..color = color;
  canvas.drawPath(
    path.shift(_shadow),
    line(const Color(0xB3000000), width * 1.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6),
  );
  canvas.drawPath(path,
      line(bright ? const Color(0xFF5C431B) : const Color(0xFF2B2A2C), width));
  canvas.drawPath(
      path,
      line(bright ? const Color(0xFFB8924E) : const Color(0xFF55534F),
          width * 0.66));
  canvas.drawPath(
    path.shift(Offset(-width * 0.12, -width * 0.14)),
    line(bright ? const Color(0xCCF6E2B0) : const Color(0x668E8B84),
        width * 0.2),
  );
}

/// Brass plate in the form of [path]; [enamel] fills it with baked colour,
/// without it the plate is an open frame.
void craftPlate(Canvas canvas, Path path, Color? enamel) {
  final box = path.getBounds();
  if (enamel != null) {
    canvas.drawPath(
      path.shift(_shadow * 1.4),
      Paint()
        ..color = const Color(0xB3000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.5),
          radius: 1.1,
          colors: [
            Color.lerp(enamel, Colors.white, 0.12)!,
            Color.lerp(enamel, Colors.black, 0.3)!,
            Color.lerp(enamel, Colors.black, 0.62)!,
          ],
          stops: const [0, 0.5, 1],
        ).createShader(box),
    );
    // Window light on the glassy surface.
    canvas.save();
    canvas.clipPath(path);
    canvas.drawOval(
      Rect.fromLTWH(box.left - box.width * 0.1, box.top - box.height * 0.5,
          box.width * 0.95, box.height * 0.95),
      Paint()
        ..color = const Color(0x2EFFFFFF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.restore();
  }
  craftRod(canvas, path, 4);
}

/// Ink line on paper: soaks in, so it is a little uneven and see-through.
void craftInk(Canvas canvas, Path path, Color color, double width) {
  final dark = Color.lerp(color, Colors.black, 0.35)!;
  Paint line(double alpha, double w) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = w
    ..blendMode = BlendMode.multiply
    ..color = dark.withValues(alpha: alpha);
  canvas.drawPath(
    path,
    line(0.28, width * 1.7)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8),
  );
  canvas.drawPath(path, line(0.85, width));
}

/// Centred writing at [at].
void craftText(Canvas canvas, String text, Offset at,
    {double size = 12, Color color = wbInk, bool shadow = false}) {
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        color: color,
        fontSize: size,
        fontWeight: FontWeight.w600,
        shadows: shadow
            ? const [
                Shadow(
                    color: Colors.black, blurRadius: 3, offset: Offset(0.5, 1)),
              ]
            : null,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
}

/// Brass coin with a baked coloured centre, for the round signs in lists.
class WBCoinDecoration extends Decoration {
  const WBCoinDecoration(this.color);

  final Color color;

  /// Colour for the sign on the coin.
  static const ink = Color(0xFFF8EFDC);

  static ui.Image? _disc;
  static bool _loading = false;
  static final Set<VoidCallback> _waiting = {};

  static void _load() {
    if (_disc != null || _loading) return;
    _loading = true;
    WBRemoteAsset.bytes('assets/craft/disc.webp')
        .then(ui.instantiateImageCodec)
        .then((codec) => codec.getNextFrame())
        .then((frame) {
      _disc = frame.image;
      for (final repaint in _waiting.toList()) {
        repaint();
      }
      _waiting.clear();
    }).catchError((Object _) {
      // The drawn coin stays; the next page tries again.
      _loading = false;
    });
  }

  @override
  bool hitTest(Size size, Offset position, {TextDirection? textDirection}) =>
      (position - size.center(Offset.zero)).distance <= size.shortestSide / 2;

  @override
  Path getClipPath(Rect rect, TextDirection textDirection) => Path()
    ..addOval(
        Rect.fromCircle(center: rect.center, radius: rect.shortestSide / 2));

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _CoinPainter(color, onChanged);

  @override
  bool operator ==(Object other) =>
      other is WBCoinDecoration && other.color == color;

  @override
  int get hashCode => color.hashCode;
}

class _CoinPainter extends BoxPainter {
  _CoinPainter(this.color, super.onChanged);

  final Color color;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size ?? Size.zero;
    final r = size.shortestSide / 2;
    if (r <= 0) return;
    final c = offset + size.center(Offset.zero);
    final box = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c + Offset(r * 0.06, r * 0.13),
      r * 0.97,
      Paint()
        ..color = const Color(0xB3000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.12),
    );
    final disc = WBCoinDecoration._disc;
    if (disc != null) {
      canvas.drawImageRect(
        disc,
        Rect.fromLTWH(0, 0, disc.width.toDouble(), disc.height.toDouble()),
        box,
        Paint()..filterQuality = FilterQuality.medium,
      );
    } else {
      if (onChanged != null) WBCoinDecoration._waiting.add(onChanged!);
      WBCoinDecoration._load();
      canvas.drawCircle(c, r, Paint()..color = const Color(0xFF7D6738));
    }
    final solid = color.withValues(alpha: 1);
    canvas.drawCircle(
      c,
      r * 0.85,
      Paint()
        ..blendMode = BlendMode.multiply
        ..color = Color.lerp(Colors.black, solid, 0.72)!,
    );
    canvas.drawCircle(
        c, r * 0.85, Paint()..color = solid.withValues(alpha: 0.14));
    canvas.drawCircle(
      c,
      r * 0.85,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.05
        ..color = const Color(0x80000000),
    );
    // Window light on the glassy colour.
    canvas.drawCircle(
      c,
      r * 0.82,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.45, -0.6),
          radius: 0.75,
          colors: [Color(0x52FFFFFF), Color(0x00FFFFFF)],
        ).createShader(box),
    );
  }

  @override
  void dispose() {
    WBCoinDecoration._waiting.remove(onChanged);
    super.dispose();
  }
}
