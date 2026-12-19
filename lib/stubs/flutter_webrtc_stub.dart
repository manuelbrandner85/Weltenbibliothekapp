// Web-Stub für flutter_webrtc (kein Web-Support in v1.x).
// Kamera-Enumeration ist auf Web nicht über flutter_webrtc verfügbar.

class _MediaDeviceInfo {
  final String kind;
  final String deviceId;
  const _MediaDeviceInfo({required this.kind, required this.deviceId});
}

class _MediaDevices {
  Future<List<_MediaDeviceInfo>> enumerateDevices() async => [];
}

class _Navigator {
  final mediaDevices = _MediaDevices();
}

final navigator = _Navigator();

/// Screen capture permission is an Android thing; the web asks in getDisplayMedia.
class Helper {
  static Future<bool> requestCapturePermission() async => true;

  /// The web build is only checked, never shipped: volume stays as it is.
  static Future<void> setVolume(double volume, Object? track) async {}

  /// No camera zoom in the web check build.
  static Future<void> setZoom(Object? track, double zoom) async {}
}
