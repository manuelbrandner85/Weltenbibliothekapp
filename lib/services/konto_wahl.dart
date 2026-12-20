// "Neu hier" or "Ich habe schon ein Konto": asked once before the first
// profile is created on a phone, so that nobody ends up with two accounts.
// The answer opens nothing by itself: an existing account only comes back
// when the team recognised the person.

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'profile_sync_service.dart';
import 'storage_service.dart';
import 'username_availability_service.dart';

class KontoWahl {
  KontoWahl._();

  static const key = 'konto_wahl_v1';
  static const neu = 'neu';
  static const konto = 'konto';

  /// Looks around first. Asked again before a profile is created.
  static const spaeter = 'spaeter';

  /// [amStart]: at the start of the app, otherwise right before a profile is
  /// created.
  static bool mussFragen({
    required bool hatProfil,
    required bool warSchonDa,
    required bool hatKonto,
    required bool wartetAufTeam,
    required String? wahl,
    required bool amStart,
  }) {
    if (hatProfil || warSchonDa || hatKonto || wartetAufTeam) return false;
    return wahl == null || (!amStart && wahl == spaeter);
  }

  static Future<bool> offen({required bool amStart}) async {
    if (kIsWeb) return false;
    try {
      final p = await SharedPreferences.getInstance();
      final wahl = p.getString(key);
      if (wahl == neu || wahl == konto || (amStart && wahl == spaeter)) {
        return false;
      }
      final s = StorageService();
      final hatProfil = s.getProfile() != null ||
          await s.loadProfile() != null ||
          s.getMaterieProfile() != null;
      // The name of an earlier profile: its return is under way.
      final warSchonDa = [
        'wb_last_materie_username',
        'wb_last_energie_username',
      ].any((k) => (p.getString(k) ?? '').isNotEmpty);
      if (hatProfil || warSchonDa) return false;
      final wartet = await ProfileSyncService.openClaim() != null;
      final hatKonto =
          await UsernameAvailabilityService.instance.ownChosenName() != null;
      return mussFragen(
        // Asked once more: the profile may have come back meanwhile.
        hatProfil: s.getProfile() != null,
        warSchonDa: warSchonDa,
        hatKonto: hatKonto,
        wartetAufTeam: wartet,
        wahl: wahl,
        amStart: amStart,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('konto wahl: $e');
      return false;
    }
  }

  static Future<void> merke(String wahl) async {
    try {
      await (await SharedPreferences.getInstance()).setString(key, wahl);
    } catch (_) {/* asked again next time */}
  }
}
