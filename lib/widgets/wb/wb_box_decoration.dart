// The app-wide material look.
//
// [WBBoxDecoration] is a drop-in [BoxDecoration]: dark cards and labels are
// painted as one calm slab of honed stone in the tone of their world, with a
// soft edge of light instead of a frame. Only a strong line (a selected card)
// keeps its colour. Strong fills are raised keys. Everything else (light
// theme, circles, scrims, bright fills with dark text) is painted as before.

import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/wb_cinematic_tokens.dart';
import '../cinematic/wb_remote_asset.dart';
import 'wb_wide.dart';

export '../../theme/wb_cinematic_tokens.dart' show WBWorld, WBCinematicContext;

/// Tones of a world. The pages are one plain colour, so that a photo at the top
/// can fade into them without a seam.
const _pageTones = {
  WBWorld.materie: Color(0xFF0D0F12),
  WBWorld.energie: Color(0xFF0F0C15),
  WBWorld.vorhang: Color(0xFF110E0C),
  WBWorld.ursprung: Color(0xFF0A100E),
  WBWorld.neutral: Color(0xFF0E0E10),
};

const _slabTones = {
  WBWorld.materie: Color(0xFF1C2026),
  WBWorld.energie: Color(0xFF211B2C),
  WBWorld.vorhang: Color(0xFF241E1A),
  WBWorld.ursprung: Color(0xFF18221F),
  WBWorld.neutral: Color(0xFF1F1F23),
};

Color wbPageTone(WBWorld? world) =>
    _pageTones[world ?? WBMaterialImages.current]!;

/// The fine grain of the stone, shared by all painters.
class WBMaterialImages {
  WBMaterialImages._();

  /// World of shared screens (profile, settings, chat ...).
  static WBWorld current = WBWorld.neutral;

  /// Set from the app theme; the light theme keeps the plain look.
  static bool enabled = true;

  static ui.Image? _grain;
  static DateTime? _tried;
  static final Set<VoidCallback> _waiting = {};

  static ui.Image? grain(VoidCallback? onLoaded) {
    if (_grain != null) return _grain;
    if (onLoaded != null) _waiting.add(onLoaded);
    final last = _tried;
    if (last == null ||
        DateTime.now().difference(last) > const Duration(seconds: 30)) {
      _tried = DateTime.now();
      _load();
    }
    return null;
  }

  static void forget(VoidCallback? onLoaded) => _waiting.remove(onLoaded);

  static Future<void> _load() async {
    try {
      final bytes =
          await WBRemoteAsset.bytes('assets/images/materials/grain.webp');
      final codec = await ui.instantiateImageCodec(bytes);
      _grain = (await codec.getNextFrame()).image;
      codec.dispose();
    } catch (_) {
      return; // the slab stays smooth
    }
    for (final cb in _waiting.toList()) {
      cb();
    }
    _waiting.clear();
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
    if (_isWall) return _WallPainter(this, plain);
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
      gradient: d.gradient!.scale(0.12),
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

/// Edge of a slab: a hairline that catches light from above.
void _paintEdge(Canvas canvas, RRect shape) {
  canvas.drawRRect(
    shape.deflate(0.5),
    Paint()
      ..style = PaintingStyle.stroke
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x2BFFFFFF), Color(0x0FFFFFFF)],
      ).createShader(shape.outerRect),
  );
}

class _SlabPainter extends BoxPainter {
  _SlabPainter(this.d, this.plain, super.onChanged);

  final WBBoxDecoration d;
  final BoxPainter plain;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size!;
    // Progress bars and dots stay plain.
    if (!WBMaterialImages.enabled ||
        size.shortestSide < 20 ||
        size.width < 36) {
      plain.paint(canvas, offset, configuration);
      return;
    }
    final rect = offset & size;
    final radius = d._radius;
    // All cards have the same corners; pills and small labels keep theirs.
    final rr = radius != null &&
            radius >= 10 &&
            radius <= 28 &&
            size.width >= 140 &&
            size.height >= 64
        ? RRect.fromRectAndRadius(rect, const Radius.circular(16))
        : (d.borderRadius! as BorderRadius).toRRect(rect).scaleRadii();

    if ((d.boxShadow?.isNotEmpty ?? false) && size.shortestSide >= 40) {
      canvas.drawRRect(
        rr.shift(const Offset(0, 5)),
        Paint()
          ..color = const Color(0x59000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      );
    }

    final line = d.border?.top;
    final selected = line != null &&
        line.style != BorderStyle.none &&
        line.color.a > 0.45 &&
        HSVColor.fromColor(line.color).saturation > 0.3 &&
        HSVColor.fromColor(line.color).value > 0.4;

    canvas.drawRRect(
        rr, Paint()..color = _slabTones[d.world ?? WBMaterialImages.current]!);
    // A trace of the card colour; more of it on a selected card.
    final fill = d._fill!;
    if (fill.computeLuminance() > 0.015) {
      canvas.drawRRect(
        rr,
        Paint()
          ..color = fill.withValues(
              alpha: math.min(selected ? 0.22 : 0.07, fill.a * 0.5)),
      );
    }
    final grain = WBMaterialImages.grain(onChanged);
    if (grain != null) {
      final m = Matrix4.translationValues(rect.left, rect.top, 0)
        ..scaleByDouble(0.5, 0.5, 1, 1);
      canvas.drawRRect(
        rr,
        Paint()
          ..blendMode = BlendMode.softLight
          ..shader = ui.ImageShader(
              grain, TileMode.repeated, TileMode.repeated, m.storage,
              filterQuality: FilterQuality.medium),
      );
    }
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x0DFFFFFF), Color(0x00FFFFFF), Color(0x1A000000)],
        ).createShader(rect),
    );

    final edge = d._edge;
    if (edge != null) {
      canvas
        ..save()
        ..clipRRect(rr)
        ..drawRect(
          Rect.fromLTWH(
              rect.left, rect.top, math.min(edge.width, 3), rect.height),
          Paint()..color = edge.color.withValues(alpha: edge.color.a * 0.7),
        )
        ..restore();
    }
    if (selected && edge == null) {
      canvas.drawRRect(
        rr.deflate(0.75),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = line.color,
      );
    } else {
      _paintEdge(canvas, rr);
    }
  }

  @override
  void dispose() {
    WBMaterialImages.forget(onChanged);
    plain.dispose();
    super.dispose();
  }
}

/// Takes the neon out of a coloured key. Bright keys stay bright enough for
/// dark text.
void _paintKeyFinish(Canvas canvas, RRect shape) => canvas.drawRRect(
      shape,
      Paint()
        ..blendMode = BlendMode.saturation
        ..color = const Color(0x80808080),
    );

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
        canvas, RRect.fromRectXY(offset & configuration.size!, 0, 0));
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
      _paintKeyFinish(canvas, shape);
    }
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x1FFFFFFF),
            Color(0x00FFFFFF),
            Color(0x00000000),
            Color(0x26000000),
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
  _WallPainter(this.d, this.plain);

  final WBBoxDecoration d;
  final BoxPainter plain;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size!;
    if (!WBMaterialImages.enabled || size.width < 300 || size.height < 100) {
      plain.paint(canvas, offset, configuration);
      return;
    }
    canvas.drawRect(offset & size, Paint()..color = wbPageTone(d.world));
  }

  @override
  void dispose() {
    plain.dispose();
    super.dispose();
  }
}

/// Edge of light around a photo, with an optional [shade] on it.
class WBFrameDecoration extends Decoration {
  const WBFrameDecoration({required this.radius, this.shade});

  final double radius;
  final Gradient? shade;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _FramePainter(this);

  @override
  bool operator ==(Object other) =>
      other is WBFrameDecoration &&
      other.radius == radius &&
      other.shade == shade;

  @override
  int get hashCode => Object.hash(radius, shade);
}

class _FramePainter extends BoxPainter {
  _FramePainter(this.d);

  final WBFrameDecoration d;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final rect = offset & configuration.size!;
    final shape = RRect.fromRectAndRadius(rect, Radius.circular(d.radius));
    final shade = d.shade;
    if (shade != null) {
      canvas.drawRRect(shape, Paint()..shader = shade.createShader(rect));
    }
    _paintEdge(canvas, shape);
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
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _PagePainter(world);

  @override
  bool operator ==(Object other) =>
      other is WBPageDecoration && other.world == world;

  @override
  int get hashCode => world.hashCode;
}

class _PagePainter extends BoxPainter {
  _PagePainter(this.world);

  final WBWorld? world;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    if (!WBMaterialImages.enabled) return;
    canvas.drawRect(
        offset & configuration.size!, Paint()..color = wbPageTone(world));
  }
}

/// A [Scaffold] on the page colour of its world.
class WBScaffold extends Scaffold {
  WBScaffold({
    super.key,
    WBWorld? world,

    /// The body uses the whole width of a PC window.
    bool fullWidth = false,
    PreferredSizeWidget? appBar,
    Widget? body,
    Widget? floatingActionButton,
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
    bool extendBodyBehindAppBar = false,
  }) : super(
          extendBodyBehindAppBar: extendBodyBehindAppBar,
          appBar: appBar == null || fullWidth
              ? appBar
              : WbColumnBar(
                  bar: appBar,
                  wall: extendBodyBehindAppBar ||
                          backgroundColor == Colors.transparent
                      ? null
                      : WBPageDecoration(world),
                ),
          floatingActionButton: floatingActionButton == null || world == null
              ? floatingActionButton
              : _WorldColors(world, floatingActionButton),
          body: body == null
              ? null
              : backgroundColor == Colors.transparent
                  ? WbColumn(fullWidth: fullWidth, child: body)
                  : SizedBox.expand(
                      child: DecoratedBox(
                        decoration: WBPageDecoration(world),
                        child: WbColumn(
                          fullWidth: fullWidth,
                          child:
                              world == null ? body : _WorldColors(world, body),
                        ),
                      ),
                    ),
        );
}

/// Rounded shape of dialogs, sheets, cards and buttons with a soft
/// edge of light.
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
    if (!WBMaterialImages.enabled) {
      super.paint(canvas, rect, textDirection: textDirection);
      return;
    }
    _paintEdge(
        canvas, borderRadius.resolve(textDirection).toRRect(rect).scaleRadii());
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
    craftPlate(
      context.canvas,
      Path()..addOval(Rect.fromCircle(center: center, radius: 12)),
      'plate_round',
      sliderTheme.thumbColor ?? Colors.white,
    );
  }
}

/// Coloured metal rod on an iron one.
class WBRodTrackShape extends SliderTrackShape with BaseSliderTrackShape {
  const WBRodTrackShape();

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    Path rod(double to) => Path()
      ..moveTo(rect.left, rect.center.dy)
      ..lineTo(to, rect.center.dy);
    craftRod(context.canvas, rod(rect.right), 4, bright: false);
    if (thumbCenter.dx > rect.left + 1) {
      craftRod(context.canvas, rod(thumbCenter.dx), 6,
          tint: sliderTheme.activeTrackColor ?? Colors.white);
    }
  }
}

/// Buttons, switches and progress bars of a page take the world's colour.
class _WorldColors extends StatelessWidget {
  const _WorldColors(this.world, this.child);

  final WBWorld world;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.extension<WBCinematic>()?.palette(world).primary;
    if (color == null) return child;
    final onColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
            ? Colors.white
            : Colors.black;
    return Theme(
      data: theme.copyWith(
        colorScheme:
            theme.colorScheme.copyWith(primary: color, onPrimary: onColor),
        floatingActionButtonTheme: theme.floatingActionButtonTheme
            .copyWith(backgroundColor: color, foregroundColor: onColor),
      ),
      child: child,
    );
  }
}
