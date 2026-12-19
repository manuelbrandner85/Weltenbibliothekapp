// DEVICE HINTS FOR THE UPDATE (Weltenbibliothek 7.0, item 23).
//
// Turns manufacturer and free storage (from NativeApkInstaller.deviceInfo,
// they never leave the device) into simple German hints: where the
// "install unknown apps" switch is on this phone, and whether there is
// enough room for download plus installation.

class UpdateDeviceHints {
  UpdateDeviceHints._();

  static const _mb = 1024 * 1024;

  /// Room the update needs: the APK file, the copy Android makes while it
  /// installs, and a margin for unpacking.
  static int neededBytes(int apkSize) => apkSize * 2 + 150 * _mb;

  /// Path to the "install unknown apps" switch, as precise as the
  /// manufacturer allows. [manufacturer] may be empty (old app version).
  static String permissionPath(String? manufacturer) {
    final m = (manufacturer ?? '').toLowerCase().trim();
    if (m.contains('samsung')) {
      return 'Einstellungen › Apps › Weltenbibliothek › '
          'Unbekannte Apps installieren › Zulassen';
    }
    if (m.contains('xiaomi') || m.contains('redmi') || m.contains('poco')) {
      return 'Einstellungen › Apps › Berechtigungen › '
          'Unbekannte Apps installieren › Weltenbibliothek › Zulassen';
    }
    if (m.contains('huawei') || m.contains('honor')) {
      return 'Einstellungen › Apps › Spezieller Zugriff › '
          'Installation unbekannter Apps › Weltenbibliothek › Zulassen';
    }
    // Google, Motorola, Nokia, Sony, Oppo, OnePlus, Realme and others.
    return 'Einstellungen › Apps › Spezieller App-Zugriff › '
        'Unbekannte Apps installieren › Weltenbibliothek › Zulassen';
  }

  /// Extra sentence for phones that are known to ask twice.
  static String? manufacturerNote(String? manufacturer) {
    final m = (manufacturer ?? '').toLowerCase();
    if (m.contains('xiaomi') || m.contains('redmi') || m.contains('poco')) {
      return 'Auf Xiaomi-Geräten prüft das Handy die Datei oft noch einmal. '
          'Das dauert ein paar Sekunden, danach erscheint „Installieren“.';
    }
    if (m.contains('huawei') || m.contains('honor')) {
      return 'Auf Huawei- und Honor-Geräten kann eine Sicherheitsmeldung '
          'erscheinen. Das Update stammt aus der Weltenbibliothek selbst.';
    }
    return null;
  }

  /// Warning when the phone has too little room, otherwise null.
  /// Without known values there is no warning.
  static String? storageWarning({int? freeBytes, int? apkSize}) {
    if (freeBytes == null || apkSize == null || apkSize <= 0) return null;
    final need = neededBytes(apkSize);
    if (freeBytes >= need) return null;
    return 'Auf dem Handy sind nur ${_size(freeBytes)} frei. '
        'Für das Update werden etwa ${_size(need)} gebraucht. '
        'Bitte vorher Fotos, Videos oder alte Apps löschen.';
  }

  static String _size(int bytes) {
    if (bytes >= 1024 * _mb) {
      return '${(bytes / (1024 * _mb)).toStringAsFixed(1).replaceAll('.', ',')} GB';
    }
    return '${(bytes / _mb).round()} MB';
  }
}
