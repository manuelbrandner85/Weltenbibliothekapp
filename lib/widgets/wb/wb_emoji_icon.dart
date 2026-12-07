// Photoreal replacement for emoji used as card / tool icons.
//
// Each emoji that appears as an icon is rendered once in Blender
// (tools/blender/icons.py) and mapped in wb_emoji_art_map.dart. This widget
// shows that render; emoji without a render, and any loading or offline
// situation, fall back to a one-colour glyph so nothing is ever blank.

import 'dart:async';

import 'package:flutter/material.dart';

import 'wb_emoji_art_map.dart';
import 'wb_remote_picture.dart';
import 'wb_text.dart' show kWBSymbolFamily, loadWBSymbols, wbGlyph;

class WBEmojiIcon extends StatelessWidget {
  const WBEmojiIcon(
    this.emoji, {
    super.key,
    this.size = 24,
    this.art,
    this.semanticLabel,
  });

  final String emoji;

  /// Visual size; renders are drawn ~1.25x the emoji font size because the
  /// objects fill their square edge to edge while emoji glyphs have padding.
  final double size;

  /// Render slug to use instead of the one mapped to [emoji].
  final String? art;
  final String? semanticLabel;

  /// Asset path of the render for [emoji], or null.
  static String? assetFor(String emoji) {
    final slug = kWBEmojiArt[_normalise(emoji)];
    return slug == null ? null : _path(slug);
  }

  static String _path(String slug) => 'assets/images/icons3d/$slug.webp';

  static String _normalise(String e) =>
      e.replaceAll('\uFE0F', '').replaceAll('\u200D', '').trim();

  @override
  Widget build(BuildContext context) {
    final glyph = wbGlyph(emoji);
    if (glyph != null) unawaited(loadWBSymbols());
    final fallback = Text(
      glyph ?? emoji,
      style: TextStyle(
        fontSize: size,
        height: 1.1,
        fontFamily: glyph == null ? null : kWBSymbolFamily,
      ),
    );
    final asset = art == null ? assetFor(emoji) : _path(art!);
    if (asset == null) {
      return semanticLabel == null
          ? fallback
          : Semantics(label: semanticLabel, child: fallback);
    }
    return WBRemotePicture(
      asset,
      width: size * 1.25,
      height: size * 1.25,
      fallback: fallback,
      semanticLabel: semanticLabel,
    );
  }
}
