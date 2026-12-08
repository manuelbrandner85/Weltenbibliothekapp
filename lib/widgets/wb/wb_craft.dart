// Graphics made of real materials: photographed paper, slate, brass and
// stones, with rods and plates cut from photographed metal on top.

import 'dart:async';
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

  /// Screen of an old measuring device, for moving curves.
  const WBBoard.scope({super.key, this.child})
      : asset = 'assets/craft/scope.webp',
        _base = const Color(0xFF0C1A14);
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
              if (child != null) WBCraftReady(child: child!),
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
          child: WBCraftReady(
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

/// Metal of a [craftRod]; the order is the order of rows in rods.webp.
enum WBMetal { messing, eisen, silber, kupfer }

/// The photographed parts: metal seen from every side, enamel plates.
class WBCraftParts {
  const WBCraftParts._();

  static const _names = [
    'rods',
    'plate_round',
    'plate_wide',
    'plate_diamond',
    'plate_up',
    'plate_down',
    'ball',
    'yarn',
  ];

  static final Map<String, ui.Image> _images = {};
  static bool _loading = false;

  /// True once the parts are here, or cannot be loaded right now.
  static final ValueNotifier<bool> ready = ValueNotifier(false);

  static ui.Image? get(String name) {
    load();
    return _images[name];
  }

  static Future<void> load() async {
    if (_loading || _images.length == _names.length) return;
    _loading = true;
    try {
      for (final name in _names) {
        if (_images.containsKey(name)) continue;
        final bytes = await WBRemoteAsset.bytes('assets/craft/$name.webp');
        final codec = await ui.instantiateImageCodec(bytes);
        _images[name] = (await codec.getNextFrame()).image;
      }
      _loading = false;
    } catch (_) {
      // Plain metal colour until the next try in a minute.
      Timer(const Duration(minutes: 1), () => _loading = false);
    }
    ready.value = true;
  }
}

/// Keeps [child] back until the photographed parts are loaded.
class WBCraftReady extends StatelessWidget {
  const WBCraftReady({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    WBCraftParts.load();
    return ValueListenableBuilder<bool>(
      valueListenable: WBCraftParts.ready,
      builder: (_, ready, child) => Opacity(
        opacity: ready ? 1 : 0,
        alwaysIncludeSemantics: true,
        child: child,
      ),
      child: child,
    );
  }
}

/// Round metal rod that follows [path]. The metal is a photographed ring:
/// each piece of the path shows the part of the ring that points the same
/// way, so the light is right everywhere. [tint] colours the metal like
/// anodised aluminium. Straight lines may take longer pieces: [step].
void craftRod(Canvas canvas, Path path, double width,
    {bool bright = true, WBMetal? metal, Color? tint, double step = 4}) {
  final kind = tint != null
      ? WBMetal.silber
      : metal ?? (bright ? WBMetal.messing : WBMetal.eisen);
  canvas.drawPath(
    path.shift(_shadow),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width * 1.2
      ..color = const Color(0xB3000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6),
  );
  final photo = WBCraftParts.get('rods');
  if (photo == null) {
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width
        ..color = tint ??
            const [
              Color(0xFF8A6C38),
              Color(0xFF3A3836),
              Color(0xFF9A9894),
              Color(0xFF7E4630),
            ][kind.index],
    );
    return;
  }
  final row = photo.height / WBMetal.values.length;
  final top = row * kind.index + 1;
  final bottom = row * (kind.index + 1) - 1;
  final points = <Offset>[];
  final parts = <Offset>[];
  for (final line in path.computeMetrics()) {
    final steps = math.max(1, (line.length / step).ceil());
    ui.Tangent? last;
    var lastTurn = 0.0;
    for (var i = 0; i <= steps; i++) {
      final at = line.length * i / steps;
      final here = line.getTangentForOffset(at);
      if (here == null) continue;
      final dir = math.atan2(here.vector.dy, here.vector.dx);
      var turn = dir;
      if (last != null) {
        turn = lastTurn +
            math.atan2(math.sin(dir - lastTurn), math.cos(dir - lastTurn));
        // Corner: both rods run on a little and cross.
        final corner = (turn - lastTurn).abs() > 0.5;
        final from = last.position;
        var to = here.position;
        var side = here.vector;
        if (corner) {
          side = last.vector;
          to = from + side * ((to - from).distance + width * 0.3);
        }
        Offset out(Offset v) => Offset(v.dy, -v.dx) * (width / 2);
        // A straight rod is never quite even: the reflection wanders.
        double column(double t, double s) =>
            (t - math.pi / 2 + 0.1 * math.sin(s / 19)) /
            (2 * math.pi) *
            photo.width;
        final a = from + out(last.vector), b = from - out(last.vector);
        final c = to + out(side), d = to - out(side);
        final u0 = column(lastTurn, at - line.length / steps);
        final u1 = column(corner ? lastTurn : turn, at);
        points.addAll([a, b, c, b, d, c]);
        parts.addAll([
          Offset(u0, top), Offset(u0, bottom), Offset(u1, top), //
          Offset(u0, bottom), Offset(u1, bottom), Offset(u1, top),
        ]);
      }
      last = here;
      lastTurn = turn;
    }
  }
  if (points.isEmpty) return;
  canvas.drawVertices(
    ui.Vertices(VertexMode.triangles, points, textureCoordinates: parts),
    BlendMode.srcOver,
    Paint()
      ..colorFilter = tint == null
          ? null
          : ColorFilter.mode(tint.withValues(alpha: 1), BlendMode.modulate)
      ..shader = ImageShader(
          photo, TileMode.repeated, TileMode.clamp, Matrix4.identity().storage,
          filterQuality: FilterQuality.medium),
  );
}

/// Photographed enamel plate with a brass frame, laid into [box].
/// [enamel] is the baked colour.
void craftPlate(Canvas canvas, Path path, String part, Color enamel) {
  final box = path.getBounds();
  canvas.drawPath(
    path.shift(_shadow * 1.4),
    Paint()
      ..color = const Color(0xB3000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
  );
  final photo = WBCraftParts.get(part);
  final solid = enamel.withValues(alpha: 1);
  if (photo == null) {
    canvas.drawPath(
        path, Paint()..color = Color.lerp(solid, Colors.black, 0.4)!);
    return;
  }
  canvas.drawImageRect(
    photo,
    Rect.fromLTWH(0, 0, photo.width.toDouble(), photo.height.toDouble()),
    box,
    Paint()..filterQuality = FilterQuality.medium,
  );
  // The colour lies inside the frame, highlights stay white.
  final c = box.center;
  final inside = path
      .shift(-c)
      .transform(Matrix4.diagonal3Values(0.86, 0.86, 1).storage)
      .shift(c);
  canvas.drawPath(
    inside,
    Paint()
      ..blendMode = BlendMode.multiply
      ..color = Color.lerp(Colors.black, solid, 0.85)!,
  );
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
    if (onChanged != null && !WBCraftParts.ready.value && !_waits) {
      _waits = true;
      WBCraftParts.ready.addListener(onChanged!);
    }
    craftPlate(canvas, Path()..addOval(box), 'plate_round', color);
  }

  bool _waits = false;

  @override
  void dispose() {
    if (_waits) WBCraftParts.ready.removeListener(onChanged!);
    super.dispose();
  }
}

/// Progress as a coloured metal ring on an iron one. Angles in radians.
void craftArc(Canvas canvas, Offset center, double radius, double width,
    double progress, Color color,
    {double start = -math.pi / 2, double sweep = 2 * math.pi}) {
  if (radius <= 0) return;
  final box = Rect.fromCircle(center: center, radius: radius);
  Path arc(double part) => sweep * part >= 2 * math.pi - 0.001
      ? (Path()..addOval(box))
      : (Path()..addArc(box, start, sweep * part));
  craftRod(canvas, arc(1), width * 0.7, bright: false);
  if (progress > 0) {
    craftRod(canvas, arc(math.min(1, progress)), width, tint: color);
  }
}

/// Glowing trace on a [WBBoard.scope].
void craftTrace(Canvas canvas, Path path, Color color) {
  Paint line(double alpha, double width, double blur) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width
    ..blendMode = BlendMode.plus
    ..color = color.withValues(alpha: alpha)
    ..maskFilter = blur == 0 ? null : MaskFilter.blur(BlurStyle.normal, blur);
  canvas
    ..drawPath(path, line(0.35, 7, 5))
    ..drawPath(path, line(0.6, 2.6, 1.2))
    ..drawPath(
        path, line(0.9, 1, 0)..color = Color.lerp(color, Colors.white, 0.6)!);
}

/// Twisted red wool from [a] to [b].
void craftYarn(Canvas canvas, Offset a, Offset b, double width,
    {bool shadow = true}) {
  final length = (b - a).distance;
  if (length < 1) return;
  if (shadow) {
    canvas.drawLine(
      a + const Offset(2, 4),
      b + const Offset(2, 4),
      Paint()
        ..color = const Color(0x80000000)
        ..strokeWidth = width
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
    );
  }
  final photo = WBCraftParts.get('yarn');
  if (photo == null) {
    canvas.drawLine(
        a,
        b,
        Paint()
          ..color = const Color(0xFFA3201B)
          ..strokeWidth = width * 0.7);
    return;
  }
  // Loose fibres stand out, the thread itself fills three quarters.
  final scale = width / 0.75 / photo.height;
  canvas
    ..save()
    ..translate(a.dx, a.dy)
    ..rotate((b - a).direction)
    ..scale(scale)
    ..translate(0, -photo.height / 2)
    ..drawRect(
      Rect.fromLTWH(0, 0, length / scale, photo.height.toDouble()),
      Paint()
        ..shader = ImageShader(photo, TileMode.repeated, TileMode.clamp,
            Matrix4.identity().storage,
            filterQuality: FilterQuality.medium),
    )
    ..restore();
}

/// Ball of coloured stone inside [box]. [light] 0 is dark, 1 is full light.
void craftBall(Canvas canvas, Rect box, Color color, {double light = 1}) {
  final solid = Color.lerp(Colors.black, color.withValues(alpha: 1), light)!;
  final photo = WBCraftParts.get('ball');
  if (photo == null) {
    canvas.drawOval(
        box, Paint()..color = Color.lerp(solid, Colors.black, 0.5)!);
    return;
  }
  canvas.drawImageRect(
    photo,
    Rect.fromLTWH(0, 0, photo.width.toDouble(), photo.height.toDouble()),
    box,
    Paint()
      ..filterQuality = FilterQuality.medium
      ..colorFilter = ColorFilter.mode(
          Color.lerp(solid,
              Color.lerp(Colors.black, const Color(0xFF8A8A8A), light)!, 0.3)!,
          BlendMode.modulate),
  );
}

/// Polished ball of coloured stone, for breathing and counting.
class WBStoneBall extends StatelessWidget {
  const WBStoneBall(
      {super.key, required this.color, required this.size, this.child});

  final Color color;
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: WBCraftReady(
          child: CustomPaint(
            painter: _BallPainter(color),
            child: child == null ? null : Center(child: child),
          ),
        ),
      );
}

class _BallPainter extends CustomPainter {
  const _BallPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    // Contact shadow of a ball that lies on the page.
    canvas.drawOval(
      Rect.fromCircle(
          center: box.center + Offset(size.width * 0.04, size.width * 0.07),
          radius: size.width * 0.49),
      Paint()
        ..color = const Color(0xCC000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * 0.06),
    );
    craftBall(canvas, box, color);
  }

  @override
  bool shouldRepaint(_BallPainter old) => old.color != color;
}
