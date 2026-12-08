// Progress bars and rings made of metal, see wb_craft.dart.

import 'dart:math' as math;

import 'package:flutter/material.dart'
    hide CircularProgressIndicator, LinearProgressIndicator;
import 'package:flutter/material.dart' as m show LinearProgressIndicator;

import 'wb_craft.dart';

/// Progress bar: a coloured metal rod on an iron one. Same parameters as the
/// Material bar, which wb_material.dart replaces with this one.
class LinearProgressIndicator extends StatelessWidget {
  const LinearProgressIndicator({
    super.key,
    this.value,
    this.backgroundColor,
    this.color,
    this.valueColor,
    this.minHeight,
  });

  final double? value;
  final Color? backgroundColor;
  final Color? color;
  final Animation<Color?>? valueColor;
  final double? minHeight;

  @override
  Widget build(BuildContext context) {
    final done = value;
    if (done == null) {
      return m.LinearProgressIndicator(
        backgroundColor: backgroundColor,
        color: color,
        valueColor: valueColor,
        minHeight: minHeight,
      );
    }
    final theme = ProgressIndicatorTheme.of(context);
    final part = done.isNaN ? 0.0 : done.clamp(0.0, 1.0);
    return Semantics(
      value: '${(part * 100).round()} %',
      child: SizedBox(
        width: double.infinity,
        height: math.max(6, minHeight ?? theme.linearMinHeight ?? 6),
        child: WBCraftReady(
          child: CustomPaint(
            painter: _BarPainter(
              part,
              valueColor?.value ??
                  color ??
                  theme.color ??
                  Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter(this.part, this.color);

  final double part;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final h = math.min(size.height, 9.0);
    final y = size.height / 2;
    Path rod(double to) => Path()
      ..moveTo(h / 2, y)
      ..lineTo(h / 2 + (size.width - h) * to, y);
    craftRod(canvas, rod(1), h * 0.6, bright: false);
    if (part > 0) craftRod(canvas, rod(part), h * 0.9, tint: color);
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.part != part || old.color != color;
}

/// Progress ring of metal; without [value] a piece of ring that turns.
class CircularProgressIndicator extends StatefulWidget {
  const CircularProgressIndicator({
    super.key,
    this.value,
    this.backgroundColor,
    this.color,
    this.valueColor,
    this.strokeWidth,
  });

  final double? value;
  final Color? backgroundColor;
  final Color? color;
  final Animation<Color?>? valueColor;
  final double? strokeWidth;

  @override
  State<CircularProgressIndicator> createState() =>
      _CircularProgressIndicatorState();
}

class _CircularProgressIndicatorState extends State<CircularProgressIndicator>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1300));

  void _run() => widget.value == null ? _turn.repeat() : _turn.stop();

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void didUpdateWidget(CircularProgressIndicator old) {
    super.didUpdateWidget(old);
    if ((old.value == null) != (widget.value == null)) _run();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    return Semantics(
      label: value == null ? 'Wird geladen' : null,
      value: value == null || value.isNaN ? null : '${(value * 100).round()} %',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        child: CustomPaint(
          painter: _SpinPainter(
            _turn,
            value == null || value.isNaN ? null : value.clamp(0.0, 1.0),
            widget.valueColor?.value ??
                widget.color ??
                ProgressIndicatorTheme.of(context).color ??
                Theme.of(context).colorScheme.primary,
            widget.strokeWidth ?? 4,
          ),
        ),
      ),
    );
  }
}

class _SpinPainter extends CustomPainter {
  _SpinPainter(this.turn, this.value, this.color, this.width)
      : super(repaint: Listenable.merge([turn, WBCraftParts.ready]));

  final Animation<double> turn;
  final double? value;
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final done = value;
    final c = size.center(Offset.zero);
    final r = (size.shortestSide - width) / 2;
    if (done != null) return craftArc(canvas, c, r, width, done, color);
    if (r <= 0) return;
    craftRod(
      canvas,
      Path()
        ..addArc(Rect.fromCircle(center: c, radius: r),
            turn.value * 2 * math.pi, math.pi * 1.4),
      width,
      tint: color,
    );
  }

  @override
  bool shouldRepaint(_SpinPainter old) =>
      old.value != value || old.color != color || old.width != width;
}
