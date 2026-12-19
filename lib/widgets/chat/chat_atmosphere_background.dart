// Photo behind the live chat with the light of the room.
//
// The photo is the live room of the world (or the backdrop the person chose).
// Over it lies the light of the world: a lamp glow (Vorhang), an aura
// (Energie), a cool ceiling light (Materie) or morning mist (Ursprung). The
// light follows the time of day and gets a little stronger when many
// messages arrive. Floating motes move slowly unless the phone asks for less
// motion or the person turned it off.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../services/chat/chat_theme_service.dart';
import '../wb/wb_remote_picture.dart';
import 'chat_world_style.dart';

class ChatAtmosphereBackground extends StatefulWidget {
  const ChatAtmosphereBackground({
    super.key,
    required this.style,
    this.theme = const ChatPersonalTheme(),
    this.activity = 0,
    this.now,
  });

  final ChatWorldStyle style;
  final ChatPersonalTheme theme;

  /// Messages in the last minutes, 0 = quiet room.
  final int activity;

  /// Fixed time for tests; null = the clock.
  final DateTime? now;

  /// Extra darkness by time of day: deep night darker, morning lighter.
  static double timeShade(DateTime t) {
    final h = t.hour + t.minute / 60.0;
    if (h < 5 || h >= 22) return 0.08;
    if (h < 9) return -0.04;
    if (h >= 18) return 0.04;
    return 0.0;
  }

  /// Colour temperature of the light by time of day.
  static Color timeTint(DateTime t) {
    final h = t.hour;
    if (h >= 5 && h < 9) return const Color(0xFFFFB46B); // morning
    if (h >= 17 && h < 21) return const Color(0xFFFF8A5B); // evening
    if (h >= 21 || h < 5) return const Color(0xFF5B7BFF); // night
    return const Color(0xFFFFFFFF); // day
  }

  /// Strength of the glow, 0.18 (quiet) to 0.42 (busy).
  static double glowStrength(int activity) =>
      0.18 + 0.24 * (activity.clamp(0, 30) / 30.0);

  @override
  State<ChatAtmosphereBackground> createState() =>
      _ChatAtmosphereBackgroundState();
}

class _ChatAtmosphereBackgroundState extends State<ChatAtmosphereBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: const Duration(seconds: 24));

  bool _wantsMotion(BuildContext context) =>
      widget.theme.motion && !MediaQuery.of(context).disableAnimations;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(ChatAtmosphereBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncMotion();
  }

  void _syncMotion() {
    final on = _wantsMotion(context);
    if (on && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if (!on && _ctrl.isAnimating) {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.style;
    final now = widget.now ?? DateTime.now();
    final dim = (widget.theme.dim + ChatAtmosphereBackground.timeShade(now))
        .clamp(0.45, 0.92);
    // The light stays a hint, so the messages keep the eye.
    final glow = ChatAtmosphereBackground.glowStrength(widget.activity) * 0.7;
    final tint = ChatAtmosphereBackground.timeTint(now);
    final light = Color.lerp(s.glowColor, tint, 0.25)!;
    final asset = widget.theme.assetFor(s.roomAsset);

    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: s.pageTone),
          LayoutBuilder(
            builder: (_, box) => WBRemotePicture(
              asset,
              width: box.maxWidth,
              height: box.maxHeight,
              fit: BoxFit.cover,
              fallback: const SizedBox.shrink(),
            ),
          ),
          ColoredBox(color: Colors.black.withValues(alpha: dim)),
          // Light of the room.
          AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) {
              final breath = 0.85 + 0.15 * math.sin(_ctrl.value * 2 * math.pi);
              return DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: s.glowCenter,
                    radius: 1.15,
                    colors: [
                      light.withValues(alpha: glow * breath),
                      light.withValues(alpha: glow * 0.25 * breath),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              );
            },
          ),
          // Dark edges so the first and last messages stay readable.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  s.pageTone.withValues(alpha: 0.6),
                  s.pageTone.withValues(alpha: 0.12),
                  s.pageTone.withValues(alpha: 0.12),
                  s.pageTone.withValues(alpha: 0.85),
                ],
                stops: const [0.0, 0.2, 0.66, 1.0],
              ),
            ),
          ),
          if (_wantsMotion(context))
            RepaintBoundary(
              child: CustomPaint(
                painter: _MotesPainter(
                  _ctrl,
                  kind: s.motes,
                  color: light,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Slow floating particles: dust in a light beam, sparks of an aura,
/// embers of a lamp or drifting mist.
class _MotesPainter extends CustomPainter {
  _MotesPainter(this.t, {required this.kind, required this.color})
      : super(repaint: t);

  final Animation<double> t;
  final ChatMotes kind;
  final Color color;

  static final List<List<double>> _seeds = List.generate(28, (i) {
    final r = math.Random(i * 7919 + 13);
    return [r.nextDouble(), r.nextDouble(), r.nextDouble(), r.nextDouble()];
  });

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    final paint = Paint();
    final count = kind == ChatMotes.mist ? 9 : 28;
    for (var i = 0; i < count; i++) {
      final s = _seeds[i];
      double x;
      double y;
      double r;
      double a;
      switch (kind) {
        case ChatMotes.dust:
          // Falling slowly through a light from above.
          x = (s[0] + 0.03 * math.sin((v + s[2]) * 2 * math.pi)) * size.width;
          y = ((s[1] + v * (0.15 + 0.1 * s[3])) % 1.0) * size.height;
          r = 0.8 + 1.4 * s[2];
          a = 0.10 + 0.18 * s[3];
          break;
        case ChatMotes.sparks:
          // Rising around the middle like an aura.
          x = (0.5 +
                  (s[0] - 0.5) * 0.9 +
                  0.04 * math.sin((v * 2 + s[2]) * 2 * math.pi)) *
              size.width;
          y = ((s[1] - v * (0.2 + 0.15 * s[3])) % 1.0) * size.height;
          r = 1.0 + 1.8 * s[2];
          a = 0.12 +
              0.22 * (0.5 + 0.5 * math.sin((v * 3 + s[3]) * 2 * math.pi));
          break;
        case ChatMotes.embers:
          // Warm specks near the lamps on the walls.
          final side = i.isEven ? 0.08 : 0.92;
          x = (side + (s[0] - 0.5) * 0.3) * size.width;
          y = ((0.25 + s[1] * 0.4 - v * 0.08 * (1 + s[3])) % 1.0) * size.height;
          r = 0.7 + 1.2 * s[2];
          a = 0.10 +
              0.20 * (0.5 + 0.5 * math.sin((v * 4 + s[2]) * 2 * math.pi));
          break;
        case ChatMotes.mist:
          // Wide soft veils drifting sideways.
          x = ((s[0] + v * (0.05 + 0.05 * s[3])) % 1.2 - 0.1) * size.width;
          y = (0.35 + s[1] * 0.6) * size.height;
          r = size.width * (0.18 + 0.2 * s[2]);
          a = 0.035 + 0.035 * s[3];
          break;
      }
      paint
        ..color = color.withValues(alpha: a)
        ..maskFilter = MaskFilter.blur(
            BlurStyle.normal, kind == ChatMotes.mist ? r * 0.6 : r * 1.6);
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(_MotesPainter old) =>
      old.kind != kind || old.color != color;
}
