// Small picture from pages_extra, for lists and grids. The large one with
// author and licence is AktenBildKarte.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../cinematic/wb_remote_asset.dart';

class WBBildKachel extends StatelessWidget {
  const WBBildKachel(
    this.datei, {
    super.key,
    required this.breite,
    required this.hoehe,
    this.fallback,
    this.radius = 10,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.label,
  });

  /// Path below pages_extra/.
  final String datei;
  final double breite;
  final double hoehe;

  /// Shown while loading and without internet.
  final Widget? fallback;
  final double radius;
  final BoxFit fit;
  final Alignment alignment;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final leer = Center(
      child: fallback ??
          const Icon(Icons.image_outlined, color: Colors.white38, size: 22),
    );
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2;
    return Semantics(
      image: label != null,
      label: label,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          width: breite,
          height: hoehe,
          child: CachedNetworkImage(
            imageUrl: '${WBRemoteAsset.pagesBase}/$datei',
            fit: fit,
            alignment: alignment,
            // Wide pictures are cropped, so leave some reserve.
            memCacheWidth: (breite * dpr * 1.5).ceil(),
            placeholder: (_, __) => leer,
            errorWidget: (_, __, ___) => leer,
          ),
        ),
      ),
    );
  }
}
