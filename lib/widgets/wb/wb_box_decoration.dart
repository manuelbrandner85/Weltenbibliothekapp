// The app-wide material look.
//
// [WBBoxDecoration] is a drop-in [BoxDecoration]: cards with a rim are painted
// as a real slab (stone, velvet, wood, leather) in a metal frame, small labels
// as a slab without frame, strong colours as a raised key. The colours of the
// plain card stay as a faint light on the material, so a selected card still
// looks selected. Everything else (light theme, circles, scrims, bright fills
// with dark text) is painted as before, and so is every card until its
// pictures are loaded.
//
// Pictures: assets/images/materials/<world>_{tile,frame,page}.webp, 3 px = 1 dp
// (tools/blender/ui_surfaces.py).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/wb_cinematic_tokens.dart';
import '../cinematic/wb_remote_asset.dart';

export '../../theme/wb_cinematic_tokens.dart' show WBWorld;

/// Decoded material pictures, shared by all painters.
class WBMaterialImages {
  WBMaterialImages._();

  /// World of shared screens (profile, settings, chat ...).
  static WBWorld current = WBWorld.neutral;

  /// Set from the app theme; the light theme keeps the plain look.
  static bool enabled = true;

  static final Map<String, ui.Image> _images = {};
  static final Map<String, DateTime> _tried = {};
  static final Set<VoidCallback> _waiting = {};

  static ui.Image? get(WBWorld world, String part, VoidCallback? onLoaded) {
    final file = '${world.name}_$part';
    final image = _images[file];
    if (image != null) return image;
    if (onLoaded != null) _waiting.add(onLoaded);
    final last = _tried[file];
    if (last == null ||
        DateTime.now().difference(last) > const Duration(seconds: 30)) {
      _tried[file] = DateTime.now();
      _load(file);
    }
    return null;
  }

  static void forget(VoidCallback? onLoaded) => _waiting.remove(onLoaded);

  static Future<void> _load(String file) async {
    try {
      final Uint8List bytes =
          await WBRemoteAsset.bytes('assets/images/materials/$file.webp');
      final codec = await ui.instantiateImageCodec(bytes);
      _images[file] = (await codec.getNextFrame()).image;
      codec.dispose();
    } catch (_) {
      return; // keeps the plain look
    }
    for (final cb in _waiting.toList()) {
      cb();
    }
  }
}

class WBBoxDecoration extends BoxDecoration {
  const WBBoxDecoration({
    super.color,
    super.image,
    super.border,
    super.borderRadius,
    super.boxShadow,
    super.gradient,
    super.backgroundBlendMode,
    super.shape,
    this.world,
  });

  WBBoxDecoration._of(BoxDecoration d, this.world)
      : super(
          color: d.color,
          image: d.image,
          border: d.border,
          borderRadius: d.borderRadius,
          boxShadow: d.boxShadow,
          gradient: d.gradient,
          backgroundBlendMode: d.backgroundBlendMode,
          shape: d.shape,
        );

  /// Null: the world the user is in.
  final WBWorld? world;

  @override
  BoxDecoration copyWith({
    Color? color,
    DecorationImage? image,
    BoxBorder? border,
    BorderRadiusGeometry? borderRadius,
    List<BoxShadow>? boxShadow,
    Gradient? gradient,
    BlendMode? backgroundBlendMode,
    BoxShape? shape,
  }) =>
      WBBoxDecoration._of(
        super.copyWith(
          color: color,
          image: image,
          border: border,
          borderRadius: borderRadius,
          boxShadow: boxShadow,
          gradient: gradient,
          backgroundBlendMode: backgroundBlendMode,
          shape: shape,
        ),
        world,
      );

  @override
  BoxDecoration? lerpFrom(Decoration? a, double t) =>
      _wrap(super.lerpFrom(a, t));

  @override
  BoxDecoration? lerpTo(Decoration? b, double t) => _wrap(super.lerpTo(b, t));

  BoxDecoration? _wrap(BoxDecoration? d) =>
      d == null ? null : WBBoxDecoration._of(d, world);

  /// Average fill colour, or null when the card has no real fill.
  Color? get _fill {
    final colors = gradient?.colors ?? [if (color != null) color!];
    if (colors.isEmpty) return null;
    var a = 0.0, r = 0.0, g = 0.0, b = 0.0;
    for (final c in colors) {
      a += c.a;
      r += c.r * c.a;
      g += c.g * c.a;
      b += c.b * c.a;
    }
    if (a < 0.005) return null;
    return Color.from(
        alpha: a / colors.length, red: r / a, green: g / a, blue: b / a);
  }

  double? get _radius {
    final radius = borderRadius;
    if (radius is! BorderRadius) return null;
    final r = radius.topLeft;
    if (r.x != r.y || r.x < 8 || radius != BorderRadius.all(r)) return null;
    return r.x;
  }

  bool get _plainShape =>
      shape == BoxShape.rectangle &&
      image == null &&
      backgroundBlendMode == null &&
      (border == null || border is Border);

  /// Coloured left edge of a card whose other sides have no line.
  BorderSide? get _edge {
    final b = border;
    return b is Border && !b.isUniform && b.left.width > 0 ? b.left : null;
  }

  /// Fades from see-through to dark: a scrim over a picture.
  bool get _isScrim {
    final alphas = gradient?.colors.map((c) => c.a) ?? const <double>[];
    return border == null &&
        alphas.any((a) => a < 0.02) &&
        alphas.any((a) => a > 0.3);
  }

  bool get _hasMaterial {
    if (!_plainShape || borderRadius is! BorderRadius || _isScrim) return false;
    final fill = _fill;
    // Bright fills carry dark text.
    return fill != null && fill.computeLuminance() * fill.a < 0.3;
  }

  /// Strongly coloured card with light text.
  bool get _hasMaterialBanner =>
      _plainShape &&
      !_isScrim &&
      _radius != null &&
      _fill!.computeLuminance() < 0.5;

  /// Card in a metal frame.
  bool get isSlab => _hasMaterial && _radius != null;

  /// Sheet that comes up from the lower edge of the screen.
  bool get _isSheet {
    final r = borderRadius;
    return _hasMaterial &&
        r is BorderRadius &&
        r.topLeft.x >= 10 &&
        r.topLeft == r.topRight &&
        r.bottomLeft == Radius.zero &&
        r.bottomRight == Radius.zero;
  }

  /// Strong colour: a button or a selected item. It keeps its colour and is
  /// raised like a key.
  bool get _isKey {
    if (!_plainShape || borderRadius is! BorderRadius || _isScrim) return false;
    final fill = _fill;
    if (fill == null || fill.a < 0.7) return false;
    final hsv = HSVColor.fromColor(fill);
    return hsv.saturation > 0.45 && hsv.value > 0.45 || hsv.value > 0.75;
  }

  /// Opaque dark colour gradient without rim: the background of a page or of
  /// a header. See-through scrims stay as they are.
  bool get _isWall =>
      gradient != null &&
      shape == BoxShape.rectangle &&
      border == null &&
      borderRadius == null &&
      image == null &&
      backgroundBlendMode == null &&
      gradient!.colors.every((c) => c.a > 0.95 && c.computeLuminance() < 0.22);

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) {
    final plain = super.createBoxPainter(onChanged);
    if (_isKey) return _KeyPainter(this, plain, onChanged);
    if (_hasMaterial) return _SlabPainter(this, plain, onChanged);
    if (_isWall) return _WallPainter(this, plain, onChanged);
    return _isWash ? _WashPainter(this, plain) : plain;
  }

  /// Coloured light without rim: an orb or a colour wash behind a page.
  /// Black scrims stay as they are.
  bool get _isWash =>
      gradient != null &&
      border == null &&
      borderRadius == null &&
      image == null &&
      boxShadow == null &&
      backgroundBlendMode == null &&
      gradient!.colors
          .any((c) => c.a > 0.02 && math.max(c.r, math.max(c.g, c.b)) > 0.22);
}

/// Large colour washes become a faint light on the wall behind them; small
/// ones (icons, discs) stay as they are.
class _WashPainter extends BoxPainter {
  _WashPainter(this.d, this.plain);

  final WBBoxDecoration d;
  final BoxPainter plain;
  BoxPainter? _faint;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size!;
    final large = d.shape == BoxShape.circle
        ? size.shortestSide >= 150 && d.gradient!.colors.last.a < 0.05
        : size.width >= 300 && size.height >= 300;
    if (!WBMaterialImages.enabled || !large) {
      plain.paint(canvas, offset, configuration);
      return;
    }
    (_faint ??= BoxDecoration(
      gradient: d.gradient!.scale(0.35),
      shape: d.shape,
    ).createBoxPainter())
        .paint(canvas, offset, configuration);
  }

  @override
  void dispose() {
    _faint?.dispose();
    plain.dispose();
    super.dispose();
  }
}

/// Metal rim: only its straight parts are stretched.
void _paintFrame(Canvas canvas, Rect rect, double radius, ui.Image frame) {
  const corner = 63.0; // px in the frame picture
  final k = math.min(radius / 20, rect.shortestSide * 3 / (2 * corner + 4)) / 3;
  canvas
    ..save()
    ..translate(rect.left, rect.top)
    ..scale(k)
    ..drawImageNine(
      frame,
      Rect.fromLTRB(
          corner, corner, frame.width - corner, frame.height - corner),
      Rect.fromLTWH(0, 0, rect.width / k, rect.height / k),
      Paint()..filterQuality = FilterQuality.medium,
    )
    ..restore();
}

class _SlabPainter extends BoxPainter {
  _SlabPainter(this.d, this.plain, super.onChanged);

  final WBBoxDecoration d;
  final BoxPainter plain;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size!;
    final world = d.world ?? WBMaterialImages.current;
    final line = d.border?.top;
    final sheet = d._isSheet;
    // Progress bars and dots stay plain; small labels get no frame.
    final framed = sheet ||
        d._radius != null &&
            size.shortestSide >= 40 &&
            (line != null || size.width >= 100);
    if (!WBMaterialImages.enabled ||
        size.shortestSide < 20 ||
        size.width < 36) {
      plain.paint(canvas, offset, configuration);
      return;
    }
    final tile = WBMaterialImages.get(world, 'tile', onChanged);
    final frame = WBMaterialImages.get(world, 'frame', onChanged);
    if (tile == null || frame == null) {
      plain.paint(canvas, offset, configuration);
      return;
    }

    final rect = offset & size;
    final radius =
        math.min(framed ? (d._radius ?? 18) : 0.0, size.shortestSide / 2);
    final rr = (d.borderRadius! as BorderRadius).toRRect(rect).scaleRadii();
    final fill = d._fill!;

    if (framed && (d.boxShadow?.isNotEmpty ?? false)) {
      canvas.drawRRect(
        rr.shift(const Offset(0, 4)),
        Paint()
          ..color = const Color(0x73000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }

    // Slab at its natural size; the cut differs from card to card.
    final cut = (size.width * 7 + size.height * 13) % 300;
    final m = Matrix4.translationValues(rect.left - cut, rect.top - cut / 2, 0)
      ..scaleByDouble(0.5, 0.5, 1, 1);
    final body = framed ? rr.deflate(1) : rr;
    canvas.drawRRect(
      body,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..shader = ui.ImageShader(
            tile, TileMode.mirror, TileMode.mirror, m.storage,
            filterQuality: FilterQuality.medium),
    );

    // The card colour as light on the material.
    if (fill.computeLuminance() > 0.015) {
      canvas.drawRRect(
        body,
        Paint()
          ..color = fill.withValues(
              alpha: math.min(framed ? 0.30 : 0.42, fill.a * 0.5)),
      );
    }
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x14FFFFFF), Color(0x00FFFFFF), Color(0x2E000000)],
        ).createShader(rect),
    );

    if (!framed) {
      final accent = line == null || line.style == BorderStyle.none
          ? const Color(0x00000000)
          : line.color;
      canvas.drawRRect(
        rr.deflate(0.6),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(accent, const Color(0x59FFFFFF)),
              Color.alphaBlend(accent, const Color(0x73000000)),
            ],
          ).createShader(rect),
      );
      return;
    }

    if (sheet) {
      // Only the upper rail; the rest of the frame lies outside the screen.
      canvas
        ..save()
        ..clipRect(rect);
      _paintFrame(
          canvas,
          Rect.fromLTRB(
              rect.left - 3, rect.top, rect.right + 3, rect.bottom + 40),
          math.min(d.borderRadius!.resolve(null).topLeft.x, 28),
          frame);
      canvas.restore();
      return;
    }

    final edge = d._edge;
    if (edge != null) {
      canvas
        ..save()
        ..clipRRect(rr.deflate(2))
        ..drawRect(
          Rect.fromLTWH(rect.left, rect.top, edge.width + 2, rect.height),
          Paint()..color = edge.color.withValues(alpha: edge.color.a * 0.8),
        )
        ..restore();
    }

    // Groove inside the rim, in the accent colour of the card if it has one.
    if (line != null && line.style != BorderStyle.none) {
      final hsv = HSVColor.fromColor(line.color);
      if (line.color.a > 0.3 && hsv.saturation > 0.3 && hsv.value > 0.4) {
        canvas.drawRRect(
          rr.deflate(3),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = line.width
            // A strong line marks a selected card.
            ..color = line.color.withValues(
                alpha: line.color.a * (line.color.a > 0.6 ? 0.95 : 0.45)),
        );
      }
    }
    _paintFrame(canvas, rect, radius, frame);
  }

  @override
  void dispose() {
    WBMaterialImages.forget(onChanged);
    plain.dispose();
    super.dispose();
  }
}

/// Takes the neon out of a coloured key: less saturation and the grain of the
/// material of the world. Bright keys stay bright enough for dark text.
void _paintKeyFinish(
    Canvas canvas, RRect shape, WBWorld world, VoidCallback? onChanged) {
  canvas.drawRRect(
    shape,
    Paint()
      ..blendMode = BlendMode.saturation
      ..color = const Color(0x66808080),
  );
  final tile = WBMaterialImages.get(world, 'tile', onChanged);
  if (tile == null) return;
  final m = Matrix4.translationValues(shape.left, shape.top, 0)
    ..scaleByDouble(0.5, 0.5, 1, 1);
  canvas.drawRRect(
    shape,
    Paint()
      ..blendMode = BlendMode.softLight
      ..shader = ui.ImageShader(
          tile, TileMode.mirror, TileMode.mirror, m.storage,
          filterQuality: FilterQuality.medium),
  );
}

/// The same finish for the theme's buttons.
class WBKeyFinish extends Decoration {
  const WBKeyFinish();

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _KeyFinishPainter(onChanged);
}

class _KeyFinishPainter extends BoxPainter {
  _KeyFinishPainter(super.onChanged);

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    if (!WBMaterialImages.enabled) return;
    _paintKeyFinish(
        canvas,
        RRect.fromRectXY(offset & configuration.size!, 0, 0),
        WBMaterialImages.current,
        onChanged);
  }

  @override
  void dispose() {
    WBMaterialImages.forget(onChanged);
    super.dispose();
  }
}

/// Accent colour light enough to be read as text on the dark materials.
Color wbReadable(Color c) {
  final solid = c.withValues(alpha: 1);
  for (var k = 0.0; k < 0.8; k += 0.08) {
    final l = Color.lerp(solid, const Color(0xFFFFFFFF), k)!;
    if (l.computeLuminance() >= 0.26) return l.withValues(alpha: c.a);
  }
  return const Color(0xFFD8D4E0).withValues(alpha: c.a);
}

class _KeyPainter extends BoxPainter {
  _KeyPainter(this.d, this.plain, super.onChanged);

  final WBBoxDecoration d;
  final BoxPainter plain;
  _SlabPainter? _slab;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size!;
    // A banner is a card, not a key.
    if (d._hasMaterialBanner && size.height >= 76 && size.width >= 220) {
      (_slab ??= _SlabPainter(d, plain, onChanged))
          .paint(canvas, offset, configuration);
      return;
    }
    plain.paint(canvas, offset, configuration);
    if (!WBMaterialImages.enabled || size.shortestSide < 6) return;
    final rect = offset & size;
    final shape = (d.borderRadius! as BorderRadius).toRRect(rect).scaleRadii();
    if (size.shortestSide >= 24) {
      _paintKeyFinish(
          canvas, shape, d.world ?? WBMaterialImages.current, onChanged);
    }
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x40FFFFFF),
            Color(0x00FFFFFF),
            Color(0x00000000),
            Color(0x57000000),
          ],
          stops: [0, 0.24, 0.6, 1],
        ).createShader(rect),
    );
  }

  @override
  void dispose() {
    WBMaterialImages.forget(onChanged);
    plain.dispose();
    super.dispose();
  }
}

class _WallPainter extends BoxPainter {
  _WallPainter(this.d, this.plain, super.onChanged);

  final WBBoxDecoration d;
  final BoxPainter plain;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size!;
    plain.paint(canvas, offset, configuration);
    if (!WBMaterialImages.enabled || size.width < 300 || size.height < 100) {
      return;
    }
    final image = WBMaterialImages.get(
        d.world ?? WBMaterialImages.current, 'page', onChanged);
    if (image == null) return;
    final rect = offset & size;
    paintImage(
      canvas: canvas,
      rect: rect,
      image: image,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      filterQuality: FilterQuality.medium,
    );
    // The page colour as a faint light on the wall.
    canvas.drawRect(
      rect,
      Paint()..color = d._fill!.withValues(alpha: 0.16),
    );
  }

  @override
  void dispose() {
    WBMaterialImages.forget(onChanged);
    plain.dispose();
    super.dispose();
  }
}

/// Metal frame of a world around a photo, with an optional [shade] inside.
class WBFrameDecoration extends Decoration {
  const WBFrameDecoration(this.world, {required this.radius, this.shade});

  final WBWorld? world;
  final double radius;
  final Gradient? shade;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _FramePainter(this, onChanged);

  @override
  bool operator ==(Object other) =>
      other is WBFrameDecoration &&
      other.world == world &&
      other.radius == radius &&
      other.shade == shade;

  @override
  int get hashCode => Object.hash(world, radius, shade);
}

class _FramePainter extends BoxPainter {
  _FramePainter(this.d, super.onChanged);

  final WBFrameDecoration d;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final rect = offset & configuration.size!;
    final shade = d.shade;
    if (shade != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(1), Radius.circular(d.radius)),
        Paint()..shader = shade.createShader(rect),
      );
    }
    final frame = WBMaterialImages.get(
        d.world ?? WBMaterialImages.current, 'frame', onChanged);
    if (frame != null) _paintFrame(canvas, rect, d.radius, frame);
  }

  @override
  void dispose() {
    WBMaterialImages.forget(onChanged);
    super.dispose();
  }
}

/// The wall behind an [AppBar] (flexibleSpace).
class WBAppBarWall extends StatelessWidget {
  const WBAppBarWall({super.key, this.world});

  final WBWorld? world;

  @override
  Widget build(BuildContext context) => SizedBox.expand(
        child: DecoratedBox(decoration: WBPageDecoration(world)),
      );
}

/// The wall behind a whole page.
class WBPageDecoration extends Decoration {
  const WBPageDecoration(this.world);

  final WBWorld? world;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _PagePainter(world, onChanged);

  @override
  bool operator ==(Object other) =>
      other is WBPageDecoration && other.world == world;

  @override
  int get hashCode => world.hashCode;
}

class _PagePainter extends BoxPainter {
  _PagePainter(this.world, super.onChanged);

  final WBWorld? world;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    if (!WBMaterialImages.enabled) return;
    final image = WBMaterialImages.get(
        world ?? WBMaterialImages.current, 'page', onChanged);
    if (image == null) return;
    paintImage(
      canvas: canvas,
      rect: offset & configuration.size!,
      image: image,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      filterQuality: FilterQuality.medium,
    );
  }

  @override
  void dispose() {
    WBMaterialImages.forget(onChanged);
    super.dispose();
  }
}

/// A [Scaffold] whose body stands in front of the material wall.
class WBScaffold extends Scaffold {
  WBScaffold({
    super.key,
    WBWorld? world,
    super.appBar,
    Widget? body,
    super.floatingActionButton,
    super.floatingActionButtonLocation,
    super.floatingActionButtonAnimator,
    super.persistentFooterButtons,
    super.drawer,
    super.onDrawerChanged,
    super.endDrawer,
    super.onEndDrawerChanged,
    super.drawerScrimColor,
    super.backgroundColor,
    super.bottomNavigationBar,
    super.bottomSheet,
    super.resizeToAvoidBottomInset,
    super.primary,
    super.drawerDragStartBehavior,
    super.extendBody,
    super.drawerEnableOpenDragGesture,
    super.endDrawerEnableOpenDragGesture,
    super.extendBodyBehindAppBar,
  }) : super(
          body: body == null || backgroundColor == Colors.transparent
              ? body
              : SizedBox.expand(
                  child: DecoratedBox(
                    decoration: WBPageDecoration(world),
                    child: Align(alignment: Alignment.topLeft, child: body),
                  ),
                ),
        );
}

/// Rounded shape of dialogs, sheets, cards and buttons with the metal frame
/// of the current world.
class WBSlabShape extends RoundedRectangleBorder {
  const WBSlabShape({super.side, super.borderRadius});

  @override
  WBSlabShape copyWith(
          {BorderSide? side, BorderRadiusGeometry? borderRadius}) =>
      WBSlabShape(
        side: side ?? this.side,
        borderRadius: borderRadius ?? this.borderRadius,
      );

  @override
  ShapeBorder scale(double t) =>
      WBSlabShape(side: side.scale(t), borderRadius: borderRadius * t);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final r = borderRadius.resolve(textDirection);
    final sheet = r.topLeft.x >= 10 && r.bottomLeft == Radius.zero;
    final frame = WBMaterialImages.enabled &&
            rect.shortestSide >= 38 &&
            (sheet || r.topLeft.x >= 6 && r == BorderRadius.all(r.topLeft))
        ? WBMaterialImages.get(WBMaterialImages.current, 'frame', null)
        : null;
    if (frame == null) {
      super.paint(canvas, rect, textDirection: textDirection);
      return;
    }
    if (!sheet) {
      _paintFrame(
          canvas, rect, math.min(r.topLeft.x, rect.shortestSide / 2), frame);
      return;
    }
    canvas
      ..save()
      ..clipRect(rect);
    _paintFrame(
        canvas,
        Rect.fromLTRB(
            rect.left - 3, rect.top, rect.right + 3, rect.bottom + 40),
        math.min(r.topLeft.x, 28),
        frame);
    canvas.restore();
  }
}

/// Input field that is sunk into the surface.
class WBInsetBorder extends OutlineInputBorder {
  const WBInsetBorder({super.borderSide, super.borderRadius, super.gapPadding});

  @override
  WBInsetBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) =>
      WBInsetBorder(
        borderSide: borderSide ?? this.borderSide,
        borderRadius: borderRadius ?? this.borderRadius,
        gapPadding: gapPadding ?? this.gapPadding,
      );

  @override
  WBInsetBorder scale(double t) => WBInsetBorder(
        borderSide: borderSide.scale(t),
        borderRadius: borderRadius * t,
        gapPadding: gapPadding * t,
      );

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    super.paint(
      canvas,
      rect,
      gapStart: gapStart,
      gapExtent: gapExtent,
      gapPercentage: gapPercentage,
      textDirection: textDirection,
    );
    if (!WBMaterialImages.enabled) return;
    final rr = borderRadius.toRRect(rect);
    canvas
      ..save()
      ..clipRRect(rr)
      ..drawRRect(
        rr.inflate(2).shift(const Offset(0, 1.5)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..color = const Color(0x8C000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      )
      ..drawRRect(
        rr.deflate(0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x66000000), Color(0x00FFFFFF), Color(0x40FFFFFF)],
          ).createShader(rect),
      )
      ..restore();
  }
}

/// [AlertDialog] cut from the material of the current world.
class WBAlertDialog extends AlertDialog {
  const WBAlertDialog({
    super.key,
    super.icon,
    super.iconPadding,
    super.iconColor,
    super.title,
    super.titlePadding,
    super.titleTextStyle,
    super.content,
    super.contentPadding,
    super.contentTextStyle,
    super.actions,
    super.actionsPadding,
    super.actionsAlignment,
    super.actionsOverflowAlignment,
    super.actionsOverflowDirection,
    super.actionsOverflowButtonSpacing,
    super.buttonPadding,
    super.backgroundColor,
    super.elevation,
    super.shadowColor,
    super.surfaceTintColor,
    super.semanticLabel,
    super.insetPadding,
    super.clipBehavior,
    super.shape,
    super.alignment,
    super.scrollable,
  });

  @override
  Widget build(BuildContext context) {
    final dialog = super.build(context);
    if (dialog is! Dialog || !WBMaterialImages.enabled) return dialog;
    final color = backgroundColor ?? const Color(0xFF14141A);
    if (color.computeLuminance() * color.a > 0.3) return dialog;
    return Dialog(
      backgroundColor: Colors.transparent,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: insetPadding,
      alignment: alignment,
      child: DecoratedBox(
        decoration: WBBoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow()],
        ),
        child: dialog.child,
      ),
    );
  }
}

/// Metal knob of a slider.
class WBKnobShape extends SliderComponentShape {
  const WBKnobShape();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.fromRadius(11);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final rect = Rect.fromCircle(center: center, radius: 11);
    context.canvas
      ..drawCircle(
        center + const Offset(0, 2),
        11,
        Paint()
          ..color = const Color(0x99000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      )
      ..drawCircle(
        center,
        11,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF1EFEA), Color(0xFF77746F), Color(0xFFB9B6B0)],
          ).createShader(rect),
      )
      ..drawCircle(
        center,
        7.5,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6B6964), Color(0xFFD9D6D0)],
          ).createShader(rect),
      )
      ..drawCircle(
          center, 2.5, Paint()..color = sliderTheme.thumbColor ?? Colors.white);
  }
}
