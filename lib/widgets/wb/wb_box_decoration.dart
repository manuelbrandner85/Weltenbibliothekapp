// The app-wide material look.
//
// [WBBoxDecoration] is a drop-in [BoxDecoration]: cards with a rim are painted
// as a real slab (stone, velvet, wood, leather) in a metal frame. The colours
// of the plain card stay as a faint light on the material, so a selected card
// still looks selected. Everything else (light theme, circles, small badges,
// see-through layers, bright fills with dark text) is painted as before, and
// so is every card until its pictures are loaded.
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

  /// Whether this card can be shown as a slab at all.
  bool get isSlab {
    if (shape != BoxShape.rectangle ||
        image != null ||
        backgroundBlendMode != null ||
        border is! Border ||
        !border!.isUniform ||
        border!.top.style == BorderStyle.none ||
        _radius == null) {
      return false;
    }
    final fill = _fill;
    if (fill == null) return false;
    // Bright fills carry dark text.
    return fill.computeLuminance() * fill.a < 0.3;
  }

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) {
    final plain = super.createBoxPainter(onChanged);
    return isSlab ? _SlabPainter(this, plain, onChanged) : plain;
  }
}

class _SlabPainter extends BoxPainter {
  _SlabPainter(this.d, this.plain, super.onChanged);

  final WBBoxDecoration d;
  final BoxPainter plain;

  static const _minSide = 40.0;
  static const _corner = 63.0; // px in the frame picture

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size!;
    final world = d.world ?? WBMaterialImages.current;
    if (!WBMaterialImages.enabled || size.shortestSide < _minSide) {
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
    final radius = math.min(d._radius!, size.shortestSide / 2);
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final fill = d._fill!;

    if (d.boxShadow?.isNotEmpty ?? false) {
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
    final body = rr.deflate(1);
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
        Paint()..color = fill.withValues(alpha: math.min(0.30, fill.a * 0.4)),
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

    // Groove inside the rim, in the accent colour of the card if it has one.
    final line = d.border!.top;
    final hsv = HSVColor.fromColor(line.color);
    if (line.color.a > 0.3 && hsv.saturation > 0.3 && hsv.value > 0.4) {
      canvas.drawRRect(
        rr.deflate(3),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = line.width
          ..color = line.color.withValues(alpha: line.color.a * 0.45),
      );
    }

    // Metal rim: only its straight parts are stretched.
    final k =
        math.min(radius / 20, size.shortestSide * 3 / (2 * _corner + 4)) / 3;
    canvas
      ..save()
      ..translate(rect.left, rect.top)
      ..scale(k)
      ..drawImageNine(
        frame,
        Rect.fromLTRB(
            _corner, _corner, frame.width - _corner, frame.height - _corner),
        Rect.fromLTWH(0, 0, size.width / k, size.height / k),
        Paint()..filterQuality = FilterQuality.medium,
      )
      ..restore();
  }

  @override
  void dispose() {
    WBMaterialImages.forget(onChanged);
    plain.dispose();
    super.dispose();
  }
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
