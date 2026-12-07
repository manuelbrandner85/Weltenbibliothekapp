// Interactive 3D turntable from a pre-rendered sprite atlas.
//
// Blender renders an object from [frames] angles (tools/blender/*.py) and
// packs them into one WebP atlas. This widget shows the frame for the current
// angle and cross-fades to the next one, so rotation looks continuous at a
// fraction of the cost of real-time 3D: the object looks like a Cycles render
// and runs smoothly on low-end phones and on web.
//
// Drag horizontally to spin (with inertia). Auto-rotation pauses while
// reduce-motion is enabled; dragging still works.

import 'dart:ui' as ui;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/scheduler.dart';

import '../../theme/wb_theme_polish.dart' show WBHaptics;
import 'wb_remote_asset.dart';

class WBTurntable extends StatefulWidget {
  const WBTurntable({
    super.key,
    required this.atlas,
    required this.semanticLabel,
    this.frames = 48,
    this.columns = 8,
    this.size = 120,
    this.secondsPerTurn = 22,
    this.interactive = true,
    this.initialTurn = 0,
    this.placeholder,
  });

  /// Asset path of the atlas, e.g. 'assets/models/turntables/orb_materie.webp'.
  final String atlas;
  final String semanticLabel;
  final int frames;
  final int columns;
  final double size;

  /// Auto-rotation speed; 0 disables auto-rotation.
  final double secondsPerTurn;
  final bool interactive;

  /// Start angle as a fraction of a full turn (lets several orbs differ).
  final double initialTurn;

  /// Shown until the atlas is available (or if it cannot be loaded).
  final Widget? placeholder;

  @override
  State<WBTurntable> createState() => _WBTurntableState();
}

class _WBTurntableState extends State<WBTurntable>
    with SingleTickerProviderStateMixin {
  ui.Image? _image;
  late final Ticker _ticker;
  final ValueNotifier<double> _turn = ValueNotifier(0);
  Duration _last = Duration.zero;
  double _velocity = 0; // turns per second from flings
  bool _dragging = false;
  int _lastHapticFrame = -1;

  @override
  void initState() {
    super.initState();
    _turn.value = widget.initialTurn;
    _ticker = createTicker(_onTick);
    WBRemoteAsset.image(widget.atlas).then((img) {
      if (!mounted) {
        img.dispose();
        return;
      }
      setState(() => _image = img);
      _ticker.start();
    }).catchError((Object _) {
      // Offline and not bundled: keep the placeholder.
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _turn.dispose();
    _image?.dispose();
    super.dispose();
  }

  bool get _reduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (_dragging || dt <= 0 || dt > 0.5) return;
    var delta = 0.0;
    if (_velocity.abs() > 0.005) {
      delta += _velocity * dt;
      _velocity *= 0.94; // friction
    } else {
      _velocity = 0;
      if (!_reduceMotion && widget.secondsPerTurn > 0) {
        delta += dt / widget.secondsPerTurn;
      }
    }
    if (delta != 0) _turn.value = (_turn.value + delta) % 1.0;
  }

  void _onDragUpdate(DragUpdateDetails d) {
    // One widget width of drag = half a turn.
    _turn.value = (_turn.value - d.delta.dx / (widget.size * 2)) % 1.0;
    final frame = (_turn.value * widget.frames).floor();
    if (frame % 6 == 0 && frame != _lastHapticFrame) {
      _lastHapticFrame = frame;
      WBHaptics.tap();
    }
  }

  @override
  Widget build(BuildContext context) {
    final img = _image;
    Widget child;
    if (img == null) {
      child = widget.placeholder ?? const SizedBox.shrink();
    } else {
      child = RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _AtlasPainter(
            image: img,
            turn: _turn,
            frames: widget.frames,
            columns: widget.columns,
          ),
        ),
      );
      if (widget.interactive) {
        child = GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (_) => _dragging = true,
          onHorizontalDragUpdate: _onDragUpdate,
          onHorizontalDragEnd: (d) {
            _dragging = false;
            _velocity = -(d.primaryVelocity ?? 0) / (widget.size * 2) * 0.9;
          },
          onHorizontalDragCancel: () => _dragging = false,
          child: child,
        );
      }
    }
    return Semantics(
      image: true,
      label: widget.semanticLabel,
      hint: widget.interactive ? 'Zum Drehen wischen' : null,
      child: SizedBox.square(dimension: widget.size, child: child),
    );
  }
}

class _AtlasPainter extends CustomPainter {
  _AtlasPainter({
    required this.image,
    required this.turn,
    required this.frames,
    required this.columns,
  }) : super(repaint: turn);

  final ui.Image image;
  final ValueNotifier<double> turn;
  final int frames;
  final int columns;

  Rect _src(int i) {
    final cell = image.width / columns;
    return Rect.fromLTWH(
      (i % columns) * cell,
      (i ~/ columns) * cell,
      cell,
      cell,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final pos = turn.value * frames;
    final a = pos.floor() % frames;
    final b = (a + 1) % frames;
    final t = pos - pos.floor();
    final dst = Offset.zero & size;
    final paint = Paint()
      ..filterQuality = FilterQuality.medium
      ..isAntiAlias = true;
    canvas.drawImageRect(image, _src(a), dst, paint);
    if (t > 0.02) {
      paint.color = Color.fromRGBO(0, 0, 0, t);
      canvas.drawImageRect(image, _src(b), dst, paint);
    }
  }

  @override
  bool shouldRepaint(_AtlasPainter old) =>
      old.image != image || old.frames != frames || old.columns != columns;
}

/// Full-screen stage for a large turntable: fills the available space and
/// shows a small "wipe to rotate" hint below.
class WBTurntableStage extends StatelessWidget {
  const WBTurntableStage({
    super.key,
    required this.atlas,
    required this.semanticLabel,
    this.frames = 36,
    this.columns = 6,
    this.accent = const Color(0xFFC084FC),
  });

  final String atlas;
  final String semanticLabel;
  final int frames;
  final int columns;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (_, c) => Center(
              child: WBTurntable(
                key: ValueKey(atlas),
                atlas: atlas,
                frames: frames,
                columns: columns,
                size: (c.maxWidth < c.maxHeight ? c.maxWidth : c.maxHeight) *
                    0.94,
                secondsPerTurn: 30,
                semanticLabel: semanticLabel,
                placeholder: Center(
                  child: CircularProgressIndicator(color: accent),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            'Zum Drehen wischen',
            style: TextStyle(
              fontSize: 14,
              letterSpacing: 0,
              color: Colors.white.withValues(alpha: 0.45),
            ),
          ),
        ),
      ],
    );
  }
}
