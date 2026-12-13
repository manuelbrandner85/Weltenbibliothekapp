// Pictures for painters: planets, pendulum and other photographed or rendered
// objects that are placed at computed positions.

import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../cinematic/wb_remote_asset.dart';

/// Decoded pictures, shared by all painters. Pass [changes] as `repaint` so
/// that a painter shows a picture as soon as it is there.
class WBPictures {
  const WBPictures._();

  static final Map<String, ui.Image> _images = {};
  static final Map<String, DateTime> _tried = {};

  /// Counts up with every loaded picture.
  static final ValueNotifier<int> changes = ValueNotifier(0);

  /// The picture, or null while it is loading or cannot be loaded.
  static ui.Image? get(String asset) {
    final image = _images[asset];
    if (image == null) unawaited(_load(asset));
    return image;
  }

  static Future<void> _load(String asset) async {
    // One try a minute, a painter may ask in every frame.
    final last = _tried[asset];
    final now = DateTime.now();
    if (last != null && now.difference(last).inSeconds < 60) return;
    _tried[asset] = now;
    try {
      _images[asset] = await WBRemoteAsset.image(asset);
      changes.value++;
    } catch (_) {
      // The painter keeps its stand-in.
    }
  }
}

/// Draws [image] into [box].
void craftPicture(Canvas canvas, ui.Image image, Rect box,
    {double opacity = 1, ColorFilter? filter}) {
  canvas.drawImageRect(
    image,
    Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
    box,
    Paint()
      ..filterQuality = FilterQuality.medium
      ..colorFilter = filter
      ..color = Color.fromRGBO(0, 0, 0, opacity),
  );
}

const _planets = {
  'sun': 'sun',
  'moon': 'moon_full',
  'mercury': 'planet_mercury',
  'venus': 'planet_venus',
  'mars': 'planet_mars',
  'jupiter': 'planet_jupiter',
  'saturn': 'saturn',
  'uranus': 'planet_uranus',
  'neptune': 'planet_neptune',
  'pluto': 'planet_pluto',
  // German names, as the live sky sends them.
  'sonne': 'sun',
  'mond': 'moon_full',
  'merkur': 'planet_mercury',
  'neptun': 'planet_neptune',
};

/// Picture of a planet by its English or German name, null without one.
String? wbPlanetAsset(String name) {
  final slug = _planets[name.toLowerCase()];
  return slug == null ? null : 'assets/images/icons3d/$slug.webp';
}

/// Planet [name] at [at], with a soft shadow on the ground below. Saturn's
/// picture holds its rings, so it is drawn larger. False while the picture is
/// missing; nothing is drawn then.
bool craftPlanet(Canvas canvas, String name, Offset at, double radius,
    {double opacity = 1}) {
  final asset = wbPlanetAsset(name);
  final image = asset == null ? null : WBPictures.get(asset);
  if (image == null) return false;
  canvas.drawCircle(
    at + Offset(radius * 0.12, radius * 0.22),
    radius,
    Paint()
      ..color = Color.fromRGBO(0, 0, 0, 0.6 * opacity)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.25),
  );
  final r = name.toLowerCase() == 'saturn' ? radius * 1.7 : radius;
  craftPicture(canvas, image, Rect.fromCircle(center: at, radius: r),
      opacity: opacity);
  return true;
}
