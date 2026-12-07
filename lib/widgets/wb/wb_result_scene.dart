// Real surfaces under the results of the Spirit tools.

import 'package:flutter/material.dart';

import 'wb_box_decoration.dart';
import 'wb_emoji_art_map.dart';
import 'wb_emoji_icon.dart';
import 'wb_remote_picture.dart';

/// A result lying on a photographed surface: 'wood' or 'leather'.
class WBResultScene extends StatelessWidget {
  const WBResultScene({
    super.key,
    required this.surface,
    required this.child,
    this.padding = const EdgeInsets.symmetric(vertical: 22),
  });

  final String surface;
  final EdgeInsets padding;
  final Widget child;

  static const _radius = 20.0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_radius - 1),
            child: LayoutBuilder(
              builder: (_, box) => WBRemotePicture(
                'assets/images/spirit/scene_$surface.webp',
                width: box.maxWidth,
                height: box.maxHeight,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                fallback: const ColoredBox(color: Color(0xFF1C100A)),
              ),
            ),
          ),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: WBFrameDecoration(radius: _radius),
          ),
        ),
        Padding(
          padding: padding,
          child: SizedBox(width: double.infinity, child: Center(child: child)),
        ),
      ],
    );
  }
}

/// A pebble with a carved rune (tools/video/rune_stones.py).
class WBRuneStone extends StatelessWidget {
  const WBRuneStone(
    this.glyph, {
    super.key,
    required this.height,
    this.reversed = false,
    this.selected = false,
    this.semanticLabel,
  });

  final String glyph;
  final double height;
  final bool reversed;
  final bool selected;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final name = kWBEmojiArt[glyph]?.replaceFirst('futhark_', '');
    final width = height * 360 / 460;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.all(Radius.elliptical(width / 2, height / 2)),
        border: selected
            ? Border.all(
                color: const Color(0xFFD9B36A),
                width: 2,
                strokeAlign: BorderSide.strokeAlignOutside,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: const Color(0xCC000000),
            blurRadius: height * 0.07,
            offset: Offset(height * 0.025, height * 0.045),
          ),
        ],
      ),
      child: RotatedBox(
        quarterTurns: reversed ? 2 : 0,
        child: WBRemotePicture(
          'assets/images/spirit/rune_$name.webp',
          width: width,
          height: height,
          semanticLabel: semanticLabel,
          fallback: Center(child: WBEmojiIcon(glyph, size: height * 0.6)),
        ),
      ),
    );
  }
}
