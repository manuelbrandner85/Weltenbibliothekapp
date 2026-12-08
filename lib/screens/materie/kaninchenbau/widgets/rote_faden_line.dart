/// Vertikaler "Roter Faden" auf der linken Seite — verbindet alle Karten.
library;

import 'package:flutter/material.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';

class RoteFadenLine extends StatefulWidget {
  final ScrollController scroll;
  final double maxHeight;

  const RoteFadenLine({
    super.key,
    required this.scroll,
    required this.maxHeight,
  });

  @override
  State<RoteFadenLine> createState() => _RoteFadenLineState();
}

class _RoteFadenLineState extends State<RoteFadenLine> {
  double _scrollFraction = 0;

  @override
  void initState() {
    super.initState();
    widget.scroll.addListener(_onScroll);
  }

  void _onScroll() {
    if (!widget.scroll.hasClients) return;
    final max = widget.scroll.position.maxScrollExtent;
    final pos = widget.scroll.position.pixels;
    final f = max > 0 ? (pos / max).clamp(0.0, 1.0) : 0.0;
    if ((f - _scrollFraction).abs() > 0.01) {
      setState(() => _scrollFraction = f);
    }
  }

  @override
  void dispose() {
    widget.scroll.removeListener(_onScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 18,
        height: widget.maxHeight,
        child: CustomPaint(painter: _FadenPainter(_scrollFraction)),
      );
}

/// Red wool with a brass pin where the reader is.
class _FadenPainter extends CustomPainter {
  _FadenPainter(this.scrollFraction) : super(repaint: WBCraftParts.ready);

  final double scrollFraction;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    craftYarn(canvas, Offset(cx, 0), Offset(cx, size.height), 4);
    craftBall(
        canvas,
        Rect.fromCircle(
            center: Offset(cx, 7 + scrollFraction * (size.height - 14)),
            radius: 6),
        const Color(0xFFE0B45C));
  }

  @override
  bool shouldRepaint(_FadenPainter old) =>
      old.scrollFraction != scrollFraction;
}
