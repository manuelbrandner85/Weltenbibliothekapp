/// Opens checked onion pages right inside the app.
///
/// The native window (DoorActivity.kt) brings its own Tor and lets through
/// only the hosts handed over here. It exists since version 5.82.0; on older
/// versions [available] is false and the screen says so instead of showing a
/// dead button.
library;

import 'package:flutter/services.dart';

class DoorService {
  DoorService._();

  static const channel = MethodChannel('weltenbibliothek/door');

  /// A v3 onion address, the only kind that still works.
  static final _onion = RegExp(r'^[a-z2-7]{56}\.onion$');

  static bool isOnion(String host) => _onion.hasMatch(host.toLowerCase());

  static Future<bool> available() async {
    try {
      return await channel.invokeMethod<bool>('available') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// [moreHosts]: further onion hosts of the same operator, for example the
  /// one that serves the pictures. False when the window did not open.
  static Future<bool> open(
    String url,
    String title, {
    List<String> moreHosts = const [],
  }) async {
    final host = Uri.tryParse(url)?.host ?? '';
    final base = host.split('.').length > 2
        ? host.split('.').skip(host.split('.').length - 2).join('.')
        : host;
    if (!isOnion(base)) return false;
    try {
      return await channel.invokeMethod<bool>('open', {
            'url': url,
            'title': title,
            'hosts': [base, ...moreHosts.where(isOnion)],
          }) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
