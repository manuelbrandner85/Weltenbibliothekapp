import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;

/// Network state of the device: everything except "none" counts as online
/// (Wi-Fi, mobile, ethernet, VPN, Bluetooth, the browser's "other").
class ConnectivityHelper {
  ConnectivityHelper._();

  static final _connectivity = Connectivity();

  static bool _online(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  /// Falls back to true when the check itself fails.
  static Future<bool> isOnline() async {
    try {
      return _online(await _connectivity.checkConnectivity());
    } catch (e) {
      if (kDebugMode) debugPrint('ConnectivityHelper check failed: $e');
      return true;
    }
  }

  static Future<bool> isOffline() async => !await isOnline();

  /// Current state first, then every change.
  static Stream<bool> onlineChanges() async* {
    yield await isOnline();
    yield* _connectivity.onConnectivityChanged.map(_online);
  }
}
