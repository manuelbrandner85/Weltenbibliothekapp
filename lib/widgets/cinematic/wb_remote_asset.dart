// Loads bundled assets with an OTA-friendly network fallback.
//
// Shorebird patches ship Dart code only, not new asset files. New renders
// (3D turntables, backdrops, intro film) are therefore added under assets/
// AND published with the Flutter web build on Cloudflare Pages. Installed
// APKs that do not bundle a file yet fetch it once from Pages and keep it in
// the disk cache; the next native release bundles it and skips the network.

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class WBRemoteAsset {
  const WBRemoteAsset._();

  /// Cloudflare Pages deployment of the Flutter web build. Flutter serves
  /// bundled assets under `/assets/<asset path>`.
  static const String pagesBase = 'https://weltenbibliothek-web.pages.dev';

  static String urlFor(String assetPath) => '$pagesBase/assets/$assetPath';

  static final Map<String, Future<Uint8List>> _bytes = {};

  /// Bytes of [assetPath]: bundle first, then the cached Pages copy.
  static Future<Uint8List> bytes(String assetPath) =>
      _bytes.putIfAbsent(assetPath, () async {
        try {
          return await _loadBytes(assetPath);
        } catch (_) {
          // Allow a retry on the next call (e.g. offline right now).
          _bytes.remove(assetPath)?.ignore();
          rethrow;
        }
      });

  static Future<Uint8List> _loadBytes(String assetPath) async {
    try {
      final data = await rootBundle.load(assetPath);
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } catch (_) {
      if (kIsWeb) rethrow;
      final file = await DefaultCacheManager().getSingleFile(urlFor(assetPath));
      return file.readAsBytes();
    }
  }

  /// Local file path for [assetPath] on native (for video players etc.).
  /// Returns null when the asset is bundled (use the asset path directly).
  static Future<String?> fileIfNotBundled(String assetPath) async {
    try {
      await rootBundle.load(assetPath);
      return null;
    } catch (_) {
      if (kIsWeb) return null;
      final file = await DefaultCacheManager().getSingleFile(urlFor(assetPath));
      return file.path;
    }
  }

  /// Decodes [assetPath]. Not cached: the caller owns the image and must
  /// dispose it (large atlases would otherwise pile up in memory). The
  /// compressed bytes stay cached, so re-decoding is cheap.
  static Future<ui.Image> image(String assetPath) async {
    final b = await bytes(assetPath);
    final codec = await ui.instantiateImageCodec(b);
    final frame = await codec.getNextFrame();
    codec.dispose();
    return frame.image;
  }
}
