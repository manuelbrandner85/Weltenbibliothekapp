// Photoreal replacement for emoji used as card / tool icons.
//
// Each emoji that appears as an icon is rendered once in Blender
// (tools/blender/icons.py) and mapped in wb_emoji_art_map.dart. This widget
// shows that render; emoji without a render, and any loading or offline
// situation, fall back to the plain emoji so nothing is ever blank.

import 'package:flutter/material.dart';

import '../cinematic/wb_remote_asset.dart';
import 'wb_emoji_art_map.dart';

class WBEmojiIcon extends StatefulWidget {
  const WBEmojiIcon(
    this.emoji, {
    super.key,
    this.size = 24,
    this.semanticLabel,
  });

  final String emoji;

  /// Visual size; renders are drawn ~1.25x the emoji font size because the
  /// objects fill their square edge to edge while emoji glyphs have padding.
  final double size;
  final String? semanticLabel;

  /// Asset path of the render for [emoji], or null.
  static String? assetFor(String emoji) {
    final slug = kWBEmojiArt[_normalise(emoji)];
    return slug == null ? null : 'assets/images/icons3d/$slug.webp';
  }

  static String _normalise(String e) =>
      e.replaceAll('️', '').replaceAll('‍', '').trim();

  @override
  State<WBEmojiIcon> createState() => _WBEmojiIconState();
}

class _WBEmojiIconState extends State<WBEmojiIcon> {
  static final Map<String, MemoryImage> _providers = {};
  MemoryImage? _image;
  String? _asset;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(WBEmojiIcon old) {
    super.didUpdateWidget(old);
    if (old.emoji != widget.emoji) _resolve();
  }

  void _resolve() {
    final asset = WBEmojiIcon.assetFor(widget.emoji);
    _asset = asset;
    _image = asset == null ? null : _providers[asset];
    if (asset == null || _image != null) return;
    WBRemoteAsset.bytes(asset).then((b) {
      final p = _providers.putIfAbsent(asset, () => MemoryImage(b));
      if (mounted && _asset == asset) setState(() => _image = p);
    }).catchError((Object _) {
      // keep the emoji fallback
    });
  }

  @override
  Widget build(BuildContext context) {
    final fallback = Text(
      widget.emoji,
      style: TextStyle(fontSize: widget.size, height: 1.1),
    );
    final img = _image;
    if (img == null) {
      return widget.semanticLabel == null
          ? fallback
          : Semantics(label: widget.semanticLabel, child: fallback);
    }
    final px = widget.size * 1.25;
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2;
    return Semantics(
      image: true,
      label: widget.semanticLabel,
      child: SizedBox.square(
        dimension: px,
        child: Image(
          image: ResizeImage(img, width: (px * dpr).round()),
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
          gaplessPlayback: true,
          excludeFromSemantics: widget.semanticLabel == null,
          errorBuilder: (_, __, ___) => fallback,
        ),
      ),
    );
  }
}
