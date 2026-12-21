// Pictures for the altar, decoded once, with the part that shows something.
// So a thing stands on the table with its real foot, however much empty edge
// its picture has.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../widgets/cinematic/wb_remote_asset.dart';

class AltarSprite {
  const AltarSprite(this.bild, this.teil);
  final ui.Image bild;

  /// The visible part in picture points.
  final ui.Rect teil;

  double get verhaeltnis => teil.width / teil.height;
}

class AltarBilder {
  const AltarBilder._();

  static final _da = <String, AltarSprite>{};
  static final _unterwegs = <String, Future<AltarSprite?>>{};

  /// The picture if it is already here.
  static AltarSprite? da(String name) => _da[name];

  /// [name] is a page picture ("pages:…") or a file on this phone. Null when
  /// it cannot be had; the next call tries again.
  static Future<AltarSprite?> hole(String name,
      {int? breite, bool leuchtet = false}) {
    final da = _da[name];
    if (da != null) return Future.value(da);
    return _unterwegs[name] ??= _lade(name, breite, leuchtet).whenComplete(() {
      unawaited(_unterwegs.remove(name));
    });
  }

  static Future<AltarSprite?> _lade(
      String name, int? breite, bool leuchtet) async {
    try {
      final bytes = name.startsWith('pages:')
          ? await WBRemoteAsset.bytes(name)
          : await XFile(name).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: breite);
      final bild = (await codec.getNextFrame()).image;
      codec.dispose();
      final punkte = await bild.toByteData();
      final teil = punkte == null
          ? null
          : sichtbar(punkte.buffer.asUint8List(), bild.width, bild.height,
              leuchtet: leuchtet);
      return _da[name] = AltarSprite(
          bild,
          teil ??
              ui.Rect.fromLTWH(
                  0, 0, bild.width.toDouble(), bild.height.toDouble()));
    } catch (e) {
      debugPrint('Altar: $e');
      return null;
    }
  }

  /// Edges of what shows in raw red, green, blue, alpha points: not
  /// transparent, or for a light on black ([leuchtet]) not black.
  @visibleForTesting
  static ui.Rect? sichtbar(Uint8List p, int b, int h, {bool leuchtet = false}) {
    var links = b, oben = h, rechts = -1, unten = -1;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < b; x++) {
        final i = (y * b + x) * 4;
        final da = leuchtet
            ? math.max(p[i], math.max(p[i + 1], p[i + 2])) > 60
            : p[i + 3] > 40;
        if (!da) continue;
        links = math.min(links, x);
        rechts = math.max(rechts, x);
        oben = math.min(oben, y);
        unten = math.max(unten, y);
      }
    }
    return rechts < 0
        ? null
        : ui.Rect.fromLTRB(
            links.toDouble(), oben.toDouble(), rechts + 1.0, unten + 1.0);
  }
}
