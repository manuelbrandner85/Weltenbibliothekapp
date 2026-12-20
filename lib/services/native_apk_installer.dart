// NATIVE APK INSTALLER (Weltenbibliothek 7.0, items 22-24).
//
// Bridge to ApkInstaller.kt (channel weltenbibliothek/apk_installer):
//   - install: PackageInstaller session instead of opening the file with an
//     intent; the result (success, cancelled, signature conflict, no space,
//     ...) comes back as a status.
//   - inspect: package name, version and signer of the APK before install.
//   - deviceInfo: manufacturer, Android version, free storage for hints.
// Older APKs do not have the channel yet. Every call then answers "not
// available" and the caller keeps using the intent install (open_filex).

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Status codes of android.content.pm.PackageInstaller.
class InstallStatus {
  static const pendingUserAction = -1;
  static const success = 0;
  static const failure = 1;
  static const blocked = 2;
  static const aborted = 3;
  static const invalid = 4;
  static const conflict = 5;
  static const storage = 6;
  static const incompatible = 7;
  static const timeout = 8;
}

/// A status sent by the Android installer.
class NativeInstallStatus {
  final int status;
  final String? message;
  const NativeInstallStatus(this.status, this.message);

  bool get isPending => status == InstallStatus.pendingUserAction;
  bool get isSuccess => status == InstallStatus.success;
  bool get isFailure => !isPending && !isSuccess;

  /// The installer said the signature does not fit the installed app.
  bool get isSignatureConflict => status == InstallStatus.conflict;

  /// The user closed the confirmation.
  bool get isCancelled => status == InstallStatus.aborted;

  /// Short technical reason for the anonymous report.
  String get reason => 'status $status';

  /// Text for the user, in simple German.
  String get userMessage => NativeApkInstaller.messageFor(status);
}

/// Result of reading the APK file before installing it.
class ApkInspection {
  final bool readable;
  final String? packageName;
  final String? versionName;
  final int? versionCode;
  final String? ownPackage;
  final int? ownVersionCode;
  final bool signerKnown;
  final bool sameSigner;

  const ApkInspection({
    required this.readable,
    this.packageName,
    this.versionName,
    this.versionCode,
    this.ownPackage,
    this.ownVersionCode,
    this.signerKnown = false,
    this.sameSigner = false,
  });

  factory ApkInspection.fromMap(Map<dynamic, dynamic> m) => ApkInspection(
        readable: m['readable'] == true,
        packageName: m['packageName'] as String?,
        versionName: m['versionName'] as String?,
        versionCode: (m['versionCode'] as num?)?.toInt(),
        ownPackage: m['ownPackage'] as String?,
        ownVersionCode: (m['ownVersionCode'] as num?)?.toInt(),
        signerKnown: m['signerKnown'] == true,
        sameSigner: m['sameSigner'] == true,
      );
}

/// Why an inspected APK must not be installed.
class InspectionProblem {
  /// Short technical reason for the anonymous report.
  final String reason;

  /// Text for the user.
  final String message;

  /// True when only uninstalling the old app helps (other signing key).
  final bool needsUninstall;
  const InspectionProblem(this.reason, this.message,
      {this.needsUninstall = false});
}

/// Device facts for the hints on the update screen. Stays on the device.
class UpdateDeviceInfo {
  final String manufacturer;
  final int sdk;

  /// Free bytes where the APK is stored; null when unknown.
  final int? freeBytes;
  final bool canInstall;
  const UpdateDeviceInfo({
    required this.manufacturer,
    required this.sdk,
    this.freeBytes,
    this.canInstall = true,
  });

  factory UpdateDeviceInfo.fromMap(Map<dynamic, dynamic> m) {
    final free = (m['freeBytes'] as num?)?.toInt();
    return UpdateDeviceInfo(
      manufacturer: '${m['manufacturer'] ?? ''}',
      sdk: (m['sdk'] as num?)?.toInt() ?? 0,
      freeBytes: free != null && free >= 0 ? free : null,
      canInstall: m['canInstall'] != false,
    );
  }
}

/// How the installation was started.
enum InstallStart {
  /// Session committed, the result comes as a [NativeInstallStatus].
  nativeStarted,

  /// This app version has no native installer: use the intent install.
  unavailable,

  /// The session could not be written; see [NativeApkInstaller.lastError].
  failed,
}

class NativeApkInstaller {
  NativeApkInstaller._();
  static final instance = NativeApkInstaller._();

  static const channel = MethodChannel('weltenbibliothek/apk_installer');

  final _statuses = StreamController<NativeInstallStatus>.broadcast();
  bool _listening = false;

  /// Short reason of the last failed [install] call ("no_space", "io", ...).
  String? lastError;

  /// Statuses from the Android installer.
  Stream<NativeInstallStatus> get statuses {
    _listen();
    return _statuses.stream;
  }

  void _listen() {
    if (_listening || kIsWeb) return;
    _listening = true;
    channel.setMethodCallHandler((call) async {
      if (call.method == 'onStatus' && call.arguments is Map) {
        final m = call.arguments as Map;
        _statuses.add(NativeInstallStatus(
            (m['status'] as num?)?.toInt() ?? InstallStatus.failure,
            m['message'] as String?));
      }
      return null;
    });
  }

  Future<T?> _call<T>(String method, [Map<String, dynamic>? args]) async {
    if (kIsWeb) return null;
    try {
      return await channel.invokeMethod<T>(method, args);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      if (kDebugMode) debugPrint('[NativeApkInstaller] $method: ${e.code}');
      return null;
    }
  }

  /// True when this APK already has the native installer.
  Future<bool> available() async => await _call<bool>('available') == true;

  Future<UpdateDeviceInfo?> deviceInfo() async {
    final m = await _call<Map<dynamic, dynamic>>('deviceInfo');
    return m == null ? null : UpdateDeviceInfo.fromMap(m);
  }

  /// Reads the APK file; null when not possible on this app version.
  Future<ApkInspection?> inspect(String path) async {
    final m = await _call<Map<dynamic, dynamic>>('inspect', {'path': path});
    return m == null ? null : ApkInspection.fromMap(m);
  }

  Future<InstallStart> install(String path) async {
    _listen();
    lastError = null;
    final m = await _call<Map<dynamic, dynamic>>('install', {'path': path});
    if (m == null) return InstallStart.unavailable;
    if (m['started'] == true) return InstallStart.nativeStarted;
    lastError = '${m['error'] ?? 'error'}';
    return InstallStart.failed;
  }

  /// Opens a confirmation that Android could not show while the app was in
  /// the background. Returns true when it was opened.
  Future<bool> confirmPending() async =>
      await _call<bool>('confirmPending') == true;

  /// German text for a PackageInstaller status.
  static String messageFor(int status) {
    switch (status) {
      case InstallStatus.pendingUserAction:
        return 'Bitte im Android-Fenster auf „Installieren“ bzw. '
            '„Aktualisieren“ tippen.';
      case InstallStatus.success:
        return 'Das Update ist installiert. Die App startet neu.';
      case InstallStatus.aborted:
        return 'Die Installation wurde abgebrochen. '
            'Tippe auf „Installer erneut öffnen“, die Datei ist schon geladen.';
      case InstallStatus.conflict:
        return 'Das Update passt nicht zur installierten App '
            '(anderer Signatur-Schlüssel).\n\n'
            'Lösung: App deinstallieren und die neue Version installieren. '
            'Merke dir vorher deinen Benutzernamen: Gib ihn danach wieder ein '
            'und tippe auf „Das ist mein Konto“, dann verbindet das Team dein '
            'Konto wieder. Was nur auf dem Handy liegt, geht verloren.';
      case InstallStatus.storage:
        return 'Zu wenig freier Speicher für die Installation.\n'
            'Bitte etwas Platz schaffen und erneut versuchen.';
      case InstallStatus.blocked:
        return 'Android hat die Installation blockiert '
            '(zum Beispiel durch eine Geräte-Richtlinie oder einen Virenschutz). '
            'Bitte die Meldung von Android prüfen.';
      case InstallStatus.invalid:
        return 'Die Update-Datei ist beschädigt. '
            'Sie wird gelöscht und beim nächsten Versuch neu geladen.';
      case InstallStatus.incompatible:
        return 'Dieses Update passt nicht zu deinem Gerät.';
      case InstallStatus.timeout:
        return 'Die Installation hat zu lange gedauert. Bitte erneut versuchen.';
      default:
        return 'Die Installation ist fehlgeschlagen. Bitte erneut versuchen.';
    }
  }

  /// Checks an inspected APK against the expected update. Returns null when
  /// it may be installed. Unknown facts (older Android) never block.
  static InspectionProblem? check(ApkInspection i,
      {required String expectedVersion}) {
    if (!i.readable) {
      return const InspectionProblem(
          'apk_unreadable',
          'Android kann die geladene Datei nicht lesen. '
              'Sie wird gelöscht und beim nächsten Versuch neu geladen.');
    }
    final own = i.ownPackage;
    if (own != null && i.packageName != null && i.packageName != own) {
      return const InspectionProblem(
          'package_mismatch',
          'Die geladene Datei gehört nicht zur Weltenbibliothek. '
              'Sie wurde nicht installiert.');
    }
    final want = expectedVersion.split('+').first.trim();
    final have = (i.versionName ?? '').split('+').first.trim();
    if (want.isNotEmpty && have.isNotEmpty && have != want) {
      return InspectionProblem(
          'version_mismatch',
          'Die geladene Datei hat Version $have statt $want. '
              'Sie wurde nicht installiert.');
    }
    final code = i.versionCode, ownCode = i.ownVersionCode;
    if (code != null && ownCode != null && ownCode > 0 && code < ownCode) {
      return const InspectionProblem(
          'version_older',
          'Die geladene Datei ist älter als die installierte App. '
              'Sie wurde nicht installiert.');
    }
    if (i.signerKnown && !i.sameSigner) {
      return InspectionProblem(
          'signer_mismatch', messageFor(InstallStatus.conflict),
          needsUninstall: true);
    }
    return null;
  }
}
