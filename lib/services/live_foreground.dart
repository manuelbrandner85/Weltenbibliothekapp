// Keeps a live call running in the background and allows screen sharing on
// Android (android/.../LiveCallService.kt).
//
// Older installations do not have that service yet: there the call keeps the
// earlier background service (flutter_background), and screen sharing says
// it needs the new version instead of letting Android end the app.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_background/flutter_background.dart'
    if (dart.library.html) '../stubs/flutter_background_stub.dart';

class LiveForeground {
  LiveForeground._();

  static const _channel = MethodChannel('weltenbibliothek/live_service');

  static bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool? _native;
  static bool _legacyRunning = false;

  /// Whether this installation has the service that can share the screen.
  static Future<bool> canShareScreen() async {
    if (!_android) return true;
    if (_native != null) return _native!;
    try {
      _native = await _channel.invokeMethod<bool>('available') ?? false;
    } on MissingPluginException {
      _native = false;
    } catch (_) {
      _native = false;
    }
    return _native!;
  }

  /// Keeps the call alive; with [screen] it may also capture the screen
  /// (only after the person allowed the capture). False if Android refused.
  static Future<bool> start({bool screen = false}) async {
    if (!_android) return true;
    if (await canShareScreen()) {
      try {
        return await _channel.invokeMethod<bool>('start', {'screen': screen}) ??
            false;
      } catch (e) {
        if (kDebugMode) debugPrint('LiveForeground.start: $e');
        return false;
      }
    }
    if (screen) return false;
    return _startLegacy();
  }

  static Future<void> stop() async {
    if (!_android) return;
    if (await canShareScreen()) {
      try {
        await _channel.invokeMethod<void>('stop');
      } catch (e) {
        if (kDebugMode) debugPrint('LiveForeground.stop: $e');
      }
    }
    if (_legacyRunning) {
      _legacyRunning = false;
      try {
        await FlutterBackground.disableBackgroundExecution();
      } catch (_) {/* already stopped */}
    }
  }

  static Future<bool> _startLegacy() async {
    try {
      await FlutterBackground.initialize(
        androidConfig: const FlutterBackgroundAndroidConfig(
          notificationTitle: 'Live läuft',
          notificationText:
              'Das Live läuft weiter, auch wenn die App minimiert ist.',
          notificationImportance: AndroidNotificationImportance.normal,
          enableWifiLock: true,
        ),
      );
      final ok = await FlutterBackground.enableBackgroundExecution();
      _legacyRunning = ok;
      return ok;
    } catch (e) {
      if (kDebugMode) debugPrint('LiveForeground legacy: $e');
      return false;
    }
  }
}
