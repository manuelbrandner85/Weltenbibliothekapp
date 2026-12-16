// CompactIconButton -- the one small control of the live area.
//
// Visible body: 36 px circle with a 1 px rim. Touch target: 44 x 44 px
// (the extra space is transparent padding), so the controls look lighter
// without getting harder to hit. Every button carries a short German hint
// (tooltip after 500 ms hover/long press, visible for 4 s) tinted in the
// colour of its world, and the same text is read out by screen readers.

import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../config/wb_design.dart';
import 'live_text.dart';

/// Shared sizes of the compact live controls.
class LiveControlSizes {
  const LiveControlSizes._();

  /// Visible height/width of a control.
  static const double visual = 36;

  /// Minimum touch target (accessibility).
  static const double touch = 44;

  /// Rim width of outlined controls.
  static const double border = 1;

  /// Glyph size inside a control. Kept below 20 px on purpose: from 20 px
  /// on wb_icon swaps some glyphs for photo art, so 18 px keeps every live
  /// control one flat, uniform icon family.
  static const double icon = 18;

  /// Hover/long-press delay before a hint shows.
  static const Duration tooltipWait = Duration(milliseconds: 500);

  /// How long a hint stays visible.
  static const Duration tooltipShow = Duration(seconds: 4);
}

/// Relative luminance after WCAG 2.1.
double wcagLuminance(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

/// Contrast ratio (1..21) between two opaque colours.
double wcagContrast(Color a, Color b) {
  final la = wcagLuminance(a);
  final lb = wcagLuminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

/// Returns [fg] if it already reaches [min] contrast against [bg];
/// otherwise the closest mix towards white or black that does (whichever
/// direction gets there first). Falls back to plain white/black.
Color ensureContrast(Color fg, Color bg, {double min = 4.5}) {
  final solidFg = Color.alphaBlend(fg, bg);
  if (wcagContrast(solidFg, bg) >= min) return fg;
  for (var step = 1; step <= 20; step++) {
    final t = step / 20;
    for (final target in [Colors.white, Colors.black]) {
      final c = Color.lerp(solidFg, target, t)!;
      if (wcagContrast(c, bg) >= min) return c;
    }
  }
  return wcagContrast(Colors.white, bg) >= wcagContrast(Colors.black, bg)
      ? Colors.white
      : Colors.black;
}

/// Hint bubble colours of a world: dark tinted body, world-coloured rim.
BoxDecoration liveTooltipDecoration(String world) {
  final accent = WbDesign.accent(world);
  return BoxDecoration(
    color: Color.alphaBlend(
      accent.withValues(alpha: 0.30),
      const Color(0xFF0B0908),
    ),
    borderRadius: BorderRadius.circular(8),
    border: Border.all(color: accent, width: LiveControlSizes.border),
  );
}

/// Tooltip with the live timings and the colours of [world].
class LiveTooltip extends StatelessWidget {
  const LiveTooltip({
    super.key,
    required this.message,
    required this.world,
    required this.child,
    this.excludeFromSemantics = false,
  });

  final String message;
  final String world;
  final Widget child;
  final bool excludeFromSemantics;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: message,
      waitDuration: LiveControlSizes.tooltipWait,
      showDuration: LiveControlSizes.tooltipShow,
      excludeFromSemantics: excludeFromSemantics,
      decoration: liveTooltipDecoration(world),
      textStyle: const TextStyle(color: Colors.white, fontSize: kLiveTextSize),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: child,
    );
  }
}

/// Small round icon control of the live area (see file header).
class CompactIconButton extends StatelessWidget {
  const CompactIconButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.icon,
    this.child,
    this.world = 'materie',
    this.color,
    this.iconColor,
    this.filled = false,
    this.outlined = true,
    this.background,
    this.onLongPress,
  }) : assert(icon != null || child != null);

  /// Short German hint; also the screen-reader label.
  final String tooltip;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final IconData? icon;

  /// Custom content instead of [icon] (e.g. a progress spinner).
  final Widget? child;

  /// 'materie' | 'energie' | 'vorhang' | 'ursprung'.
  final String world;

  /// Accent of the control; defaults to the world accent.
  final Color? color;

  /// Glyph colour; defaults to white on filled, accent otherwise.
  final Color? iconColor;

  /// Solid accent body instead of a light tint.
  final bool filled;

  /// Draw the 1 px rim.
  final bool outlined;

  /// Explicit body colour (overrides [filled]/tint).
  final Color? background;

  /// Surface the control sits on, used for the contrast check.
  static const Color _ground = Color(0xFF0B0908);

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final accent = color ?? WbDesign.accent(world);
    final body = background ??
        (filled
            ? Color.lerp(accent, Colors.black, 0.25)!
            : accent.withValues(alpha: 0.14));
    final solidBody = Color.alphaBlend(body, _ground);
    final glyph = ensureContrast(
      iconColor ?? (filled ? Colors.white : accent),
      solidBody,
    );

    final visual = Container(
      width: LiveControlSizes.visual,
      height: LiveControlSizes.visual,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: body,
        shape: BoxShape.circle,
        border: outlined
            ? Border.all(
                color: accent.withValues(alpha: 0.45),
                width: LiveControlSizes.border,
              )
            : null,
      ),
      child: child ?? Icon(icon, size: LiveControlSizes.icon, color: glyph),
    );

    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: tooltip,
      child: LiveTooltip(
        message: tooltip,
        world: world,
        excludeFromSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            onLongPress: onLongPress,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: LiveControlSizes.touch,
              height: LiveControlSizes.touch,
              child: Center(
                child: Opacity(opacity: enabled ? 1 : 0.45, child: visual),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Builds [child] only after the first frame of the screen is on glass, so
/// heavy, non-essential parts (polls, pin banners, thumbnails) do not slow
/// down the first paint. Until then [placeholder] (default: nothing) shows.
class LiveDeferred extends StatefulWidget {
  const LiveDeferred({
    super.key,
    required this.child,
    this.placeholder = const SizedBox.shrink(),
  });

  final Widget child;
  final Widget placeholder;

  @override
  State<LiveDeferred> createState() => _LiveDeferredState();
}

class _LiveDeferredState extends State<LiveDeferred> {
  late final Future<void> _ready;

  @override
  void initState() {
    super.initState();
    _ready = WidgetsBinding.instance.endOfFrame;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snap) => snap.connectionState == ConnectionState.done
          ? widget.child
          : widget.placeholder,
    );
  }
}
