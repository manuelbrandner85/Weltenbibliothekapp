// Still image from WBRemoteAsset (bundle first, then the cached Pages copy).
//
// Shows [fallback] while loading, offline or on a decode error, so a screen
// is never blank. Decoded at display size to keep memory low.

import 'package:flutter/material.dart';

import '../cinematic/wb_remote_asset.dart';

class WBRemotePicture extends StatefulWidget {
  const WBRemotePicture(
    this.asset, {
    super.key,
    required this.width,
    required this.height,
    required this.fallback,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.semanticLabel,
  });

  final String asset;
  final double width;
  final double height;
  final Widget fallback;
  final BoxFit fit;
  final Alignment alignment;
  final String? semanticLabel;

  @override
  State<WBRemotePicture> createState() => _WBRemotePictureState();
}

class _WBRemotePictureState extends State<WBRemotePicture> {
  static final Map<String, MemoryImage> _providers = {};
  MemoryImage? _image;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(WBRemotePicture old) {
    super.didUpdateWidget(old);
    if (old.asset != widget.asset) _resolve();
  }

  void _resolve() {
    final asset = widget.asset;
    _image = _providers[asset];
    if (_image != null) return;
    WBRemoteAsset.bytes(asset).then((b) {
      final p = _providers.putIfAbsent(asset, () => MemoryImage(b));
      if (mounted && widget.asset == asset) setState(() => _image = p);
    }).catchError((Object _) {
      // keep the fallback
    });
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.semanticLabel;
    final img = _image;
    if (img == null) {
      return label == null
          ? widget.fallback
          : Semantics(label: label, child: widget.fallback);
    }
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2;
    // Rounded up to steps of 64 px: animated sizes must not decode per frame.
    // Full-screen pictures (infinite width) are decoded at source size.
    final ImageProvider provider = widget.width.isFinite
        ? ResizeImage(img,
            width: (widget.width * dpr / 64).ceil().clamp(1, 64) * 64)
        : img;
    return Semantics(
      image: true,
      label: label,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: Image(
          image: provider,
          fit: widget.fit,
          alignment: widget.alignment,
          filterQuality: FilterQuality.medium,
          gaplessPlayback: true,
          excludeFromSemantics: label == null,
          errorBuilder: (_, __, ___) => widget.fallback,
        ),
      ),
    );
  }
}
