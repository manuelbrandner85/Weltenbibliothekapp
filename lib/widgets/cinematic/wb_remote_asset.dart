// Loads bundled assets with an OTA-friendly network fallback.
//
// Shorebird patches ship Dart code only, not new asset files. New renders
// (3D turntables, backdrops, intro film) are therefore added under assets/
// AND published with the Flutter web build on Cloudflare Pages. Installed
// APKs that do not bundle a file yet fetch it once from Pages and keep it in
// the disk cache; the next native release bundles it and skips the network.

import 'dart:io' show File;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:video_player/video_player.dart';

class WBRemoteAsset {
  const WBRemoteAsset._();

  /// Cloudflare Pages deployment of the Flutter web build. Flutter serves
  /// bundled assets under `/assets/<asset path>`.
  static const String pagesBase = 'https://weltenbibliothek-web.pages.dev';

  /// Prefix of pictures that lie in pages_extra/ and are never bundled.
  static const String pagesPrefix = 'pages:';

  static String urlFor(String assetPath) => assetPath.startsWith(pagesPrefix)
      ? '$pagesBase/${assetPath.substring(pagesPrefix.length)}'
      : '$pagesBase/assets/$assetPath';

  /// Preview pictures and tests have no network: they put the bytes here.
  @visibleForTesting
  static void legeHin(String assetPath, Uint8List bytes) =>
      _bytes[assetPath] = Future.value(bytes);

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
      return (await _download(assetPath)).readAsBytes();
    }
  }

  /// Local file path for [assetPath] on native (for video players etc.).
  /// Returns null when the asset is bundled (use the asset path directly).
  static Future<String?> fileIfNotBundled(String assetPath) async {
    if (kIsWeb) return null;
    try {
      await rootBundle.load(assetPath);
      return null;
    } catch (_) {
      return (await _download(assetPath)).path;
    }
  }

  /// Pages answers unknown paths with the app's index.html and status 200
  /// (e.g. a patch that is live before the web deploy). Such a file must not
  /// stay in the cache as an image or video.
  static Future<File> _download(String assetPath) async {
    final url = urlFor(assetPath);
    final file = await DefaultCacheManager().getSingleFile(url);
    final head = await file.openRead(0, 1).first;
    if (head.first == 0x3C) {
      await DefaultCacheManager().removeFile(url);
      throw StateError('Not published yet: $assetPath');
    }
    return file;
  }

  /// The published copy of a text that was corrected after the app was
  /// installed. The bundle still holds the old one, so it is not asked here.
  /// [isNew] looks at the bytes: an older copy does not stay in the cache.
  static Future<Uint8List> corrected(
    String assetPath,
    int rev,
    bool Function(Uint8List bytes) isNew,
  ) async {
    final url = '${urlFor(assetPath)}?rev=$rev';
    final file = await DefaultCacheManager().getSingleFile(url);
    final bytes = await file.readAsBytes();
    if (!isNew(bytes)) {
      await DefaultCacheManager().removeFile(url);
      throw StateError('Not published yet: $assetPath');
    }
    return bytes;
  }

  /// Uninitialised controller for a video: bundle first, then the cached copy.
  static Future<VideoPlayerController> video(String assetPath) async {
    final path = await fileIfNotBundled(assetPath);
    return path == null
        ? VideoPlayerController.asset(assetPath)
        : VideoPlayerController.file(File(path));
  }

  /// Like [video], but never waits for the network: null if the file is
  /// neither bundled nor already in the disk cache.
  static Future<VideoPlayerController?> videoIfOnDevice(
      String assetPath) async {
    try {
      await rootBundle.load(assetPath);
      return VideoPlayerController.asset(assetPath,
          videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true));
    } catch (_) {
      if (kIsWeb) return null;
      final hit =
          await DefaultCacheManager().getFileFromCache(urlFor(assetPath));
      return hit == null
          ? null
          : VideoPlayerController.file(File(hit.file.path),
              videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true));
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
