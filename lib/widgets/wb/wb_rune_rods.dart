// Bind rune laid out of metal rods: every rune hangs on one shared stave.

import 'package:flutter/material.dart';

import 'wb_craft.dart';

/// Strokes of the 24 runes beside the shared stave. x: stave = 0, rune height
/// = 1; y: top = 0. Each inner list is one line of x, y pairs.
const wbRuneStrokes = <String, List<List<double>>>{
  'ᚠ': [
    [0, 0.42, 0.4, 0.06],
    [0, 0.68, 0.4, 0.32],
  ],
  'ᚢ': [
    [0, 0, 0.42, 0.3, 0.42, 1],
  ],
  'ᚦ': [
    [0, 0.24, 0.32, 0.5, 0, 0.76],
  ],
  'ᚨ': [
    [0, 0, 0.36, 0.26],
    [0, 0.28, 0.36, 0.54],
  ],
  'ᚱ': [
    [0, 0, 0.34, 0.24, 0, 0.48, 0.38, 1],
  ],
  'ᚲ': [
    [0.34, 0.16, 0, 0.5, 0.34, 0.84],
  ],
  'ᚷ': [
    [-0.36, 0.12, 0.36, 0.88],
    [0.36, 0.12, -0.36, 0.88],
  ],
  'ᚹ': [
    [0, 0, 0.34, 0.24, 0, 0.48],
  ],
  'ᚺ': [
    [0.46, 0, 0.46, 1],
    [0, 0.36, 0.46, 0.64],
  ],
  'ᚾ': [
    [-0.28, 0.36, 0.28, 0.64],
  ],
  'ᛁ': [],
  'ᛃ': [
    [0, 0.06, -0.28, 0.3, 0, 0.54],
    [0, 0.46, 0.28, 0.7, 0, 0.94],
  ],
  'ᛇ': [
    [0, 0, 0.3, 0.24],
    [0, 1, -0.3, 0.76],
  ],
  'ᛈ': [
    [0, 0, 0.22, 0.22, 0.42, 0],
    [0, 1, 0.22, 0.78, 0.42, 1],
  ],
  'ᛉ': [
    [0, 0.46, -0.36, 0.06],
    [0, 0.46, 0.36, 0.06],
  ],
  'ᛊ': [
    [0.22, 0.04, -0.22, 0.34, 0.22, 0.64, -0.22, 0.96],
  ],
  'ᛏ': [
    [-0.34, 0.28, 0, 0, 0.34, 0.28],
  ],
  'ᛒ': [
    [0, 0, 0.34, 0.25, 0, 0.5, 0.34, 0.75, 0, 1],
  ],
  'ᛖ': [
    [0, 0, 0.25, 0.26, 0.5, 0, 0.5, 1],
  ],
  'ᛗ': [
    [0, 0, 0.5, 0.46],
    [0, 0.46, 0.5, 0, 0.5, 1],
  ],
  'ᛚ': [
    [0, 0, 0.36, 0.28],
  ],
  'ᛜ': [
    [0, 0.22, 0.28, 0.5, 0, 0.78, -0.28, 0.5, 0, 0.22],
  ],
  'ᛞ': [
    [0, 0.06, 0.52, 0.94, 0.52, 0.06, 0, 0.94],
  ],
  'ᛟ': [
    [-0.32, 1, 0.28, 0.34, 0, 0.02, -0.28, 0.34, 0.32, 1],
  ],
};

/// Path of the branches of [glyph], [height] high, the stave from the origin
/// down. Empty for a sign that is no rune.
Path wbRunePath(String glyph, double height) {
  final path = Path();
  for (final line in wbRuneStrokes[glyph] ?? const <List<double>>[]) {
    path.moveTo(line[0] * height, line[1] * height);
    for (var i = 2; i < line.length; i += 2) {
      path.lineTo(line[i] * height, line[i + 1] * height);
    }
  }
  return path;
}

/// The bind rune of [glyphs]. Each rune has its own metal, so that it can
/// still be made out in the whole.
class WBBindRune extends StatelessWidget {
  const WBBindRune({super.key, required this.glyphs, required this.height});

  final List<String> glyphs;
  final double height;

  @override
  Widget build(BuildContext context) => WBCraftReady(
        child: CustomPaint(
          size: Size(height, height),
          painter: _BindRunePainter(glyphs.join(), height),
        ),
      );
}

class _BindRunePainter extends CustomPainter {
  _BindRunePainter(this.glyphs, this.height);

  final String glyphs;
  final double height;

  static const _metals = [WBMetal.messing, WBMetal.silber, WBMetal.kupfer];

  @override
  void paint(Canvas canvas, Size size) {
    final h = height * 0.9;
    final runes = [
      for (final rune in glyphs.runes) wbRunePath(String.fromCharCode(rune), h),
    ];
    final stave = Path()..lineTo(0, h);
    var box = stave.getBounds();
    for (final rune in runes) {
      final b = rune.getBounds();
      if (!b.isEmpty) box = box.expandToInclude(b);
    }
    canvas
      ..save()
      ..translate(
          size.width / 2 - box.center.dx, size.height / 2 - box.center.dy);
    final width = height * 0.05;
    for (var i = runes.length - 1; i >= 0; i--) {
      craftRod(canvas, runes[i], width * 0.85,
          metal: _metals[i % _metals.length]);
    }
    craftRod(canvas, stave, width);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BindRunePainter old) =>
      old.glyphs != glyphs || old.height != height;
}
