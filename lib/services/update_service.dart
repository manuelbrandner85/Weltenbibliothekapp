// 🟢 UPDATE SERVICE – Steuert In-App-Update-Meldungen
//
// Zwei Modi:
//   1. Release-Update: Neue APK verfügbar (App-Version < latest in Supabase)
//      → Fullscreen-Screen mit Download-/Installer-Flow
//   2. Patch-Ready: Shorebird-OTA-Patch wurde heruntergeladen, Restart nötig
//      → Prominenter Fullscreen-Dialog "App jetzt schließen"
//
// Die aktuelle App-Version kommt via --dart-define=APP_VERSION=... beim Build.
// Fallback: String.fromEnvironment → '0.0.0' (Debug-Build). Bei '0.0.0' wird
// der Release-Check KOMPLETT übersprungen, damit lokale Debug-Builds nicht
// fälschlich einen Force-Update-Screen zeigen.

import 'dart:async';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart'
    if (dart.library.html) '../stubs/shorebird_stub.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'update_manifest.dart';
import 'update_report_service.dart';

/// Ergebnis des Release-Update-Checks (Supabase app_config vs. APP_VERSION).
class UpdateCheckResult {
  final bool releaseUpdateAvailable;
  final bool isForced;
  final String? latestVersion;
  final String? currentVersion;
  final String? apkDownloadUrl;
  final String? changelog;
  final String? releaseNotesUrl;

  /// SHA-256 of the APK (hex), set by the release workflow.
  final String? apkSha256;

  /// Exact size of the APK in bytes.
  final int? apkSize;

  const UpdateCheckResult({
    this.releaseUpdateAvailable = false,
    this.isForced = false,
    this.latestVersion,
    this.currentVersion,
    this.apkDownloadUrl,
    this.changelog,
    this.releaseNotesUrl,
    this.apkSha256,
    this.apkSize,
  });

  static const empty = UpdateCheckResult();
}

/// Fortschritts-Status beim Shorebird-Patch-Download.
/// Wird über [UpdateService.onPatchDownloadStatus] gestreamt.
enum PatchDownloadPhase { checking, downloading, done, error }

class PatchDownloadStatus {
  final PatchDownloadPhase phase;
  const PatchDownloadStatus(this.phase);
}

/// Ergebnis des Patch-Checks (Shorebird).
/// [patchReady] = true ⇢ beim nächsten App-Start wird ein neuer Patch aktiv.
class PatchCheckResult {
  final bool patchReady;
  final int? currentPatchNumber;
  final int? nextPatchNumber;

  const PatchCheckResult({
    this.patchReady = false,
    this.currentPatchNumber,
    this.nextPatchNumber,
  });

  static const empty = PatchCheckResult();
}

class UpdateService {
  UpdateService._();
  static final instance = UpdateService._();

  /// Aktuelle App-Version (Semver ohne Build-Nummer), gesetzt via dart-define.
  /// Beim Build: --dart-define=APP_VERSION=5.35.0
  static const String currentAppVersion =
      String.fromEnvironment('APP_VERSION', defaultValue: '0.0.0');

  /// Build time of the running code in UTC seconds (0 = unknown), set by the
  /// release workflows. The newest update carries the same number on the
  /// server, so it is certain whether this device already runs it.
  static const int buildStamp = int.fromEnvironment('BUILD_STAMP');

  /// true wenn APP_VERSION nicht gesetzt wurde (lokaler Debug-Build).
  /// In diesem Fall werden Release-Checks übersprungen, damit nicht
  /// fälschlich ein Force-Update-Screen erscheint.
  bool get isVersionUnknown => currentAppVersion == '0.0.0';

  final ShorebirdUpdater _shorebird = ShorebirdUpdater();

  /// Broadcast-Stream: feuert wenn ein Patch heruntergeladen und installiert
  /// wurde und beim nächsten Start aktiv wird. Das UpdateGate hört hier zu
  /// und zeigt dann den prominenten [PatchReadyDialog].
  final StreamController<PatchCheckResult> _patchReadyController =
      StreamController<PatchCheckResult>.broadcast();

  Stream<PatchCheckResult> get onPatchReady => _patchReadyController.stream;

  /// Broadcast-Stream: feuert Fortschrittszustände während des Patch-Downloads.
  /// UpdateGate zeigt daraus einen dezenten Indikator-Overlay.
  final StreamController<PatchDownloadStatus> _patchDownloadController =
      StreamController<PatchDownloadStatus>.broadcast();

  Stream<PatchDownloadStatus> get onPatchDownloadStatus =>
      _patchDownloadController.stream;

  /// Schneller Offline-Check bevor wir Supabase/Shorebird kontaktieren.
  /// Ohne Netz bekäme der User einen 5-10s Timeout und die App fühlt sich
  /// hängend an — das verhindern wir hier.
  /// Im Zweifel (Exception) geben wir `true` zurück, damit echte Calls
  /// versucht werden.
  Future<bool> _hasConnectivity() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  /// Prüft Supabase `app_config` für Android und vergleicht mit [currentAppVersion].
  /// Bei Debug-Builds (APP_VERSION='0.0.0') wird sofort empty zurückgegeben.
  Future<UpdateCheckResult> checkReleaseUpdate() async {
    // Debug-Build-Schutz: nie Force-Update in lokalen Builds zeigen.
    if (isVersionUnknown) {
      if (kDebugMode) {
        debugPrint(
            'ℹ️  [UpdateService] APP_VERSION=0.0.0 → Release-Check übersprungen');
      }
      return UpdateCheckResult.empty;
    }

    // Offline-Schutz: kein Timeout-Hänger wenn kein Netz vorhanden.
    if (!await _hasConnectivity()) {
      if (kDebugMode) {
        debugPrint(
            'ℹ️  [UpdateService] Kein Netz → Release-Check übersprungen');
      }
      return UpdateCheckResult.empty;
    }

    try {
      final row = await Supabase.instance.client
          .from('app_config')
          .select()
          .eq('platform', 'android')
          .maybeSingle()
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () => null,
          );

      if (row == null) return UpdateCheckResult.empty;

      final latest = (row['latest_version'] as String?)?.trim();
      final minV = (row['min_version'] as String?)?.trim();
      final url = (row['apk_download_url'] as String?)?.trim();
      final changelog = row['changelog'] as String?;
      final notesUrl = row['release_notes_url'] as String?;
      final sha = (row['apk_sha256'] as String?)?.trim().toLowerCase();
      final size = (row['apk_size'] as num?)?.toInt();

      if (latest == null || latest.isEmpty || url == null || url.isEmpty) {
        return UpdateCheckResult.empty;
      }

      final newer = _compareSemver(currentAppVersion, latest) < 0;
      if (!newer) return UpdateCheckResult.empty;

      final forced = minV != null &&
          minV.isNotEmpty &&
          // A minimum above the newest version would lock everybody out.
          _compareSemver(minV, latest) <= 0 &&
          _compareSemver(currentAppVersion, minV) < 0;

      // Signed manifest: in builds with a pinned key nothing is offered
      // unless the signature and the content match.
      var apkUrl = url;
      var apkSha =
          sha != null && RegExp(r'^[0-9a-f]{64}$').hasMatch(sha) ? sha : null;
      var apkSize = size != null && size > 0 ? size : null;
      DateTime? releasedAt;
      if (UpdateManifest.enforced) {
        final m = UpdateManifest.verify(
          row['update_manifest'] as String?,
          row['update_signature'] as String?,
        );
        if (m == null ||
            m.package != UpdateManifest.expectedPackage ||
            m.version != latest) {
          // A missing manifest is normal for a moment while a release is
          // published; only a present but wrong one is reported.
          if (row['update_manifest'] != null) {
            UpdateReportService.instance
                .report(toVersion: latest, outcome: 'manifest_invalid');
          }
          return UpdateCheckResult.empty;
        }
        apkUrl = m.url;
        apkSha = m.sha256;
        apkSize = m.size;
        releasedAt = m.releasedAt;
      }

      final allowed = UpdateRollout.allowed(
        bucket: await _rolloutBucket(),
        releasedAt: releasedAt,
        now: DateTime.now().toUtc(),
        maxPercent: (row['rollout_percent'] as num?)?.toInt() ?? 100,
        paused: row['rollout_paused'] == true,
        forced: forced,
        immediate: row['rollout_immediate'] == true,
      );
      if (!allowed) return UpdateCheckResult.empty;

      // Signed-in accounts: the server records the offer (item 26).
      unawaited(UpdateReportService.instance.offer(latest));

      return UpdateCheckResult(
        releaseUpdateAvailable: true,
        isForced: forced,
        latestVersion: latest,
        currentVersion: currentAppVersion,
        apkDownloadUrl: apkUrl,
        changelog: changelog,
        releaseNotesUrl: notesUrl,
        apkSha256: apkSha,
        apkSize: apkSize,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️  [UpdateService] Release-Check fehlgeschlagen: $e');
      }
      return UpdateCheckResult.empty;
    }
  }

  /// Stable random number 0..99 of this device for the staged rollout.
  /// Not linked to the user, stays on the device.
  static Future<int> _rolloutBucket() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      var b = prefs.getInt('update_rollout_bucket');
      if (b == null || b < 0 || b > 99) {
        b = Random.secure().nextInt(100);
        await prefs.setInt('update_rollout_bucket', b);
      }
      return b;
    } catch (_) {
      return 0;
    }
  }

  /// Fragt Shorebird, ob ein Patch bereitliegt, der beim nächsten App-Start
  /// aktiv wird. Gibt ein [PatchCheckResult] zurück (mit Patch-Nummern),
  /// damit das UI Details anzeigen kann.
  Future<PatchCheckResult> checkPatchReady() async {
    try {
      if (!_shorebird.isAvailable) return PatchCheckResult.empty;
      final current = await _shorebird.readCurrentPatch();
      final next = await _shorebird.readNextPatch();
      // Patch wartet, wenn es einen `next` gibt, der nicht dem aktuellen entspricht.
      if (next == null) {
        return PatchCheckResult(currentPatchNumber: current?.number);
      }
      final ready = current == null || next.number != current.number;
      return PatchCheckResult(
        patchReady: ready,
        currentPatchNumber: current?.number,
        nextPatchNumber: next.number,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️  [UpdateService] Patch-Status-Check fehlgeschlagen: $e');
      }
      return PatchCheckResult.empty;
    }
  }

  /// Liest die aktuell installierte Shorebird-Patch-Nummer.
  /// Gibt null zurück wenn Shorebird nicht verfügbar oder kein Patch installiert.
  Future<int?> getCurrentPatchNumber() async {
    try {
      if (!_shorebird.isAvailable) return null;
      final current = await _shorebird.readCurrentPatch();
      return current?.number;
    } catch (_) {
      return null;
    }
  }

  /// Fragt Shorebird-Server aktiv nach neuem Patch (blockierend bis Download).
  /// Wird idR. vom Auto-Updater erledigt; hier nur als Trigger wenn die App
  /// länger offen ist. Nach erfolgreichem Download wird der Stream befeuert.
  Future<void> checkAndDownloadPatch() async {
    void emit(PatchDownloadPhase phase) {
      if (!_patchDownloadController.isClosed) {
        _patchDownloadController.add(PatchDownloadStatus(phase));
      }
    }

    try {
      if (!_shorebird.isAvailable) return;
      // Offline-Schutz: ohne Netz kein Patch-Check.
      if (!await _hasConnectivity()) {
        if (kDebugMode) {
          debugPrint(
              'ℹ️  [UpdateService] Kein Netz → Patch-Check übersprungen');
        }
        return;
      }
      emit(PatchDownloadPhase.checking);
      final status = await _shorebird.checkForUpdate();
      if (status == UpdateStatus.outdated) {
        emit(PatchDownloadPhase.downloading);
        await _shorebird.update();
        emit(PatchDownloadPhase.done);
        // Nach erfolgreichem Download: Patch-Status prüfen und Listener benachrichtigen.
        final result = await checkPatchReady();
        if (result.patchReady && !_patchReadyController.isClosed) {
          _patchReadyController.add(result);
        }
      } else {
        emit(PatchDownloadPhase.done);
      }
    } catch (e) {
      emit(PatchDownloadPhase.error);
      if (kDebugMode) {
        debugPrint('⚠️  [UpdateService] Patch-Download fehlgeschlagen: $e');
      }
    }
  }

  /// Liest `patch_changelog` aus Supabase `app_config` (android).
  /// Gibt null zurück bei Offline, Fehler oder leerem Wert.
  Future<String?> fetchPatchChangelog() async {
    try {
      if (!await _hasConnectivity()) return null;
      final row = await Supabase.instance.client
          .from('app_config')
          .select('patch_changelog')
          .eq('platform', 'android')
          .maybeSingle()
          .timeout(const Duration(seconds: 5), onTimeout: () => null);
      final cl = (row?['patch_changelog'] as String?)?.trim();
      return (cl == null || cl.isEmpty) ? null : cl;
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
            '⚠️  [UpdateService] patch_changelog fetch fehlgeschlagen: $e');
      }
      return null;
    }
  }

  /// Schließt den Stream. Wird idR. nicht aufgerufen (Singleton), steht aber
  /// für Tests zur Verfügung.
  void dispose() {
    _patchReadyController.close();
    _patchDownloadController.close();
  }

  // ---------------------------------------------------------------------------
  // Semver-Vergleich (ohne Build-Nummer / Prerelease)
  // ---------------------------------------------------------------------------

  /// Gibt negativ zurück wenn [a] < [b], 0 bei Gleichheit, positiv wenn [a] > [b].
  static int _compareSemver(String a, String b) {
    final pa = _parseSemver(a);
    final pb = _parseSemver(b);
    for (var i = 0; i < 3; i++) {
      final d = pa[i] - pb[i];
      if (d != 0) return d;
    }
    return 0;
  }

  static List<int> _parseSemver(String v) {
    final clean = v.split('+').first.split('-').first;
    final parts = clean.split('.');
    return [
      if (parts.isNotEmpty) int.tryParse(parts[0]) ?? 0 else 0,
      if (parts.length > 1) int.tryParse(parts[1]) ?? 0 else 0,
      if (parts.length > 2) int.tryParse(parts[2]) ?? 0 else 0,
    ];
  }
}
