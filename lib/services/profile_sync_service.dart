import '../config/api_config.dart';
import 'package:flutter/foundation.dart'
    show ValueNotifier, kDebugMode, debugPrint, visibleForTesting;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';
import '../models/materie_profile.dart';
import '../models/energie_profile.dart';
import '../core/network/http_helper.dart';
import '../core/storage/unified_storage_service.dart';
import 'invisible_auth_service.dart';
import 'supabase_service.dart' show ensureAnonymousSession;
import 'upload_auth.dart';

/// Cloudflare Profile Service
/// Synchronisiert Profile-Daten mit Cloudflare D1 Backend
///
/// ✅ PUBLIC ENDPOINTS (Keine Auth-Headers erforderlich):
/// - POST /api/profile/materie - Profil erstellen/aktualisieren
/// - POST /api/profile/energie - Profil erstellen/aktualisieren
/// - GET /api/profile/:world/:username - Profil abrufen
///
/// 🔐 PROTECTED ENDPOINTS (Auth-Headers erforderlich):
/// - Siehe WorldAdminService für Admin-Endpoints
///
/// ⚠️  WICHTIG: Profile Sync ist absichtlich public, da:
/// - Jeder User muss sein erstes Profil erstellen können
/// - Root-Admin Passwort wird backend-seitig validiert
/// - Admin Endpoints sind separat geschützt (WorldAdminService)
///
/// 🆕 NEUE METHODEN (FIX 2):
/// - saveMaterieProfileAndGetUpdated() - Save + Get in einem (mit Backend-Rollen)
/// - saveEnergieProfileAndGetUpdated() - Save + Get in einem (mit Backend-Rollen)
class ProfileSyncService {
  // Cloudflare Worker URL (v2 - World-Based Multi-Profile System)
  static const String _baseUrl = ApiConfig.workerUrl;

  // ════════════════════════════════════════════════════════════
  // MATERIE PROFILE
  // ════════════════════════════════════════════════════════════

  /// Shown when an older profile row must first be linked by the team.
  static const linkRequiredText =
      'Dein altes Profil muss einmalig verknüpft werden. '
      'Das Team wurde benachrichtigt.';

  /// Notice from the last save, for the screen to show (null when none).
  static String? lastSyncNotice;

  /// Why the server refused the last save (`name_taken`, `name_not_allowed`,
  /// `identity_blocked`), or null.
  static String? lastSaveCode;

  /// The server's German text for [lastSaveCode].
  static String? lastSaveText;

  /// Whether the last save arrived at the server (also when reading the
  /// profile back failed afterwards).
  static bool lastSaveReached = false;

  /// The name of the account this phone asked the team for ("that is my
  /// account"), as long as no profile came of it.
  static const _claimKey = 'wb_open_account_claim';

  static Future<String?> openClaim() async {
    try {
      return (await SharedPreferences.getInstance()).getString(_claimKey);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearClaim() async {
    try {
      await (await SharedPreferences.getInstance()).remove(_claimKey);
    } catch (_) {/* only a reminder */}
  }

  static Future<void> _rememberClaim(String username) async {
    try {
      await (await SharedPreferences.getInstance())
          .setString(_claimKey, username);
    } catch (_) {/* only a reminder */}
  }

  /// Set while fields emptied in the editor have not reached the server: the
  /// sync at the next start empties them there as well.
  static const _clearKey = 'wb_profile_clear_pending';

  static Future<bool> _clearPending() async {
    try {
      return (await SharedPreferences.getInstance()).getBool(_clearKey) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _setClearPending(bool value) async {
    try {
      await (await SharedPreferences.getInstance()).setBool(_clearKey, value);
    } catch (_) {/* the save itself is not affected */}
    await _setzeWartet(value ? '' : null);
  }

  /// The profile saved last is only on this phone: '' while it waits for the
  /// internet, the German reason when the server refused it later, otherwise
  /// null.
  static final ValueNotifier<String?> wartet = ValueNotifier(null);
  static const _grundKey = 'wb_profile_refused_text';

  static Future<void> _setzeWartet(String? v) async {
    wartet.value = v;
    try {
      final p = await SharedPreferences.getInstance();
      if (v == null || v.isEmpty) {
        await p.remove(_grundKey);
      } else {
        await p.setString(_grundKey, v);
      }
    } catch (_) {/* only a hint */}
  }

  /// The same for a profile saved in Materie, which has no empty fields to
  /// remember.
  static const _materieKey = 'wb_profile_materie_pending';

  static Future<void> merkeMaterieWartet() async {
    try {
      await (await SharedPreferences.getInstance()).setBool(_materieKey, true);
    } catch (_) {/* only a hint */}
    await _setzeWartet('');
  }

  static Future<bool> _materieWartet() async {
    try {
      return (await SharedPreferences.getInstance()).getBool(_materieKey) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _materieAngekommen() async {
    if (!await _materieWartet()) return;
    await (await SharedPreferences.getInstance()).remove(_materieKey);
    if (!await _clearPending()) await _setzeWartet(null);
  }

  /// Reads [wartet] again after the start of the app.
  static Future<void> ladeWartet() async {
    if (!await _clearPending() && !await _materieWartet()) return;
    try {
      wartet.value =
          (await SharedPreferences.getInstance()).getString(_grundKey) ?? '';
    } catch (_) {
      wartet.value = '';
    }
  }

  /// The name the account really has after the last save.
  String? _savedName;

  static void _noteSaveError(Object e) {
    final text = e.toString();
    if (e is HttpFailure) {
      lastSaveCode = e.code;
      lastSaveText = e.message;
    }
    lastSyncNotice =
        text.contains('einmalig verknüpft') || text.contains('link_required')
            ? linkRequiredText
            : null;
  }

  /// The old client-made device id (`user_<ts>_<rand>`), or null.
  String? _legacyId() {
    try {
      final id = InvisibleAuthService().legacyUserId;
      return id != null && id.startsWith('user_') ? id : null;
    } catch (_) {
      return null;
    }
  }

  /// "That is my account": asks the team to connect the older account
  /// [username] with this device. Nothing changes before the team agrees.
  Future<ClaimAnswer> claimAccount({
    required String username,
    String? fullName,
    String? birthDate,
    String? birthPlace,
  }) async {
    try {
      final text = await HttpHelper.post<String>(
        uri: Uri.parse('$_baseUrl/api/profile/claim'),
        headers: {
          'Content-Type': 'application/json',
          ...await identityHeaders(),
        },
        enableRetry: false,
        body: {
          'username': username,
          'full_name': fullName,
          'birth_date': birthDate,
          'birth_place': birthPlace,
          if (_legacyId() != null) 'legacy_user_id': _legacyId(),
        },
        parseResponse: (body) =>
            (jsonDecode(body) as Map<String, dynamic>)['message']?.toString() ??
            'Deine Anfrage ist beim Team.',
      );
      await _rememberClaim(username);
      return ClaimAnswer(true, text);
    } on HttpFailure catch (e) {
      return ClaimAnswer(
          false,
          e.code != null
              ? e.message
              : 'Keine Verbindung. Bitte gleich noch einmal versuchen.');
    } catch (_) {
      return const ClaimAnswer(
          false, 'Keine Verbindung. Bitte gleich noch einmal versuchen.');
    }
  }

  /// Save Materie Profile to Cloud
  ///
  /// ✅ FAIL-SAFE: Optional password parameter for Root Admin validation
  /// - password: Optional, only required for username "Weltenbibliothek"
  /// - Rückwärtskompatibel: Bestehende Aufrufe funktionieren weiter
  Future<bool> saveMaterieProfile(MaterieProfile profile,
      {String? password} // ✅ NEU: Optional Root-Admin Passwort
      ) async {
    try {
      lastSaveReached = false;
      lastSyncNotice = null;
      lastSaveCode = null;
      lastSaveText = null;
      _savedName = null;
      final url = Uri.parse('$_baseUrl/api/profile/materie');

      // v5.44.3: legacy_user_id mitschicken damit Worker InvisibleAuth-IDs
      // in profiles.legacy_user_id schreiben kann (siehe Migration v91).
      final invisibleId = await UnifiedStorageService().getCurrentUserId();

      // ✅ Build request body (additiv)
      // v118: 'display_name' (echte profiles-Spalte) statt 'name' -- 'name'
      // existiert in profiles NICHT und liess den INSERT mit 42703 scheitern,
      // wodurch Materie-Profile nie persistierten.
      final body = <String, dynamic>{
        'username': profile.username,
        'display_name': profile.name,
        'avatar_url': profile.avatarUrl,
        'avatar_emoji': profile.avatarEmoji,
        'bio': profile.bio,
        if (invisibleId != null && invisibleId.isNotEmpty)
          'userId': invisibleId,
        // The old device id names an older profile row; the server binds
        // it to this sign-in once.
        if (_legacyId() != null) 'legacy_user_id': _legacyId(),
      };

      // ✅ NEU: Passwort nur hinzufügen wenn vorhanden
      if (password != null && password.isNotEmpty) {
        body['password'] = password;
        if (kDebugMode) {
          debugPrint('🔐 Root-Admin Passwort wird gesendet');
        }
      }

      final saved = await HttpHelper.post<bool>(
        uri: url,
        headers: {
          'Content-Type': 'application/json',
          ...await identityHeaders(),
        },
        body: body,
        parseResponse: (responseBody) {
          final data = jsonDecode(responseBody) as Map<String, dynamic>;
          final row = data['profile'];
          if (row is Map) _savedName = row['username'] as String?;
          lastSaveReached = true;

          if (kDebugMode) {
            debugPrint('✅ Materie-Profil gespeichert: ${profile.username}');
            if (data['userId'] != null) {
              debugPrint('   User ID: ${data['userId']}');
            }
            if (data['role'] != null) {
              debugPrint('   Rolle: ${data['role']}');
            }
            if (data['isAdmin'] == true) {
              debugPrint('   ⭐ Admin-Status erkannt');
            }
            if (data['isRootAdmin'] == true) {
              debugPrint('   👑 Root-Admin-Status erkannt');
            }
          }
          return true;
        },
      );
      await _materieAngekommen();
      return saved;
    } catch (e) {
      _noteSaveError(e);
      if (e is HttpFailure &&
          e.code != null &&
          lastSyncNotice == null &&
          await _materieWartet()) {
        await _setzeWartet(e.message);
      }
      if (kDebugMode) {
        debugPrint('❌ Netzwerk-Fehler beim Speichern: $e');
      }
      return false;
    }
  }

  /// Save Materie Profile to Cloud und return aktualisiertes Profil mit Backend-Daten
  ///
  /// ✅ NEUE METHODE (FIX 2): Kombiniert Save + Get für kompletten Flow
  /// Returns: Updated MaterieProfile mit userId und role vom Backend
  Future<MaterieProfile?> saveMaterieProfileAndGetUpdated(
      MaterieProfile profile,
      {String? password}) async {
    // 1. Speichern
    final success = await saveMaterieProfile(profile, password: password);

    if (!success) {
      return null;
    }

    // 2. Aktualisiertes Profil vom Backend holen
    final updatedProfile =
        await getMaterieProfile(_savedName ?? profile.username);

    return updatedProfile;
  }

  /// Get Materie Profile from Cloud
  Future<MaterieProfile?> getMaterieProfile(String username) async {
    try {
      final url = Uri.parse('$_baseUrl/api/profile/materie/$username');

      return await HttpHelper.get<MaterieProfile?>(
        uri: url,
        // With the sign-in the own profile comes back in full.
        headers: await identityHeaders(),
        parseResponse: (body) {
          // v118: Der Worker proxied roh zu Supabase -> Antwort ist ein ARRAY
          // [{...}] (nicht {success, profile}). Beide Formen tolerieren.
          final decoded = jsonDecode(body);
          Map<String, dynamic>? profileData;
          if (decoded is List && decoded.isNotEmpty) {
            profileData = decoded.first as Map<String, dynamic>;
          } else if (decoded is Map && decoded['profile'] != null) {
            profileData = decoded['profile'] as Map<String, dynamic>;
          } else if (decoded is Map && decoded['username'] != null) {
            profileData = decoded.cast<String, dynamic>();
          }
          if (profileData == null) return null;

          return MaterieProfile(
            username: profileData['username'] as String,
            // Backend userId: profiles.id (UUID).
            userId: (profileData['id'] ?? profileData['user_id']) as String?,
            role: profileData['role'] as String?,
            // Spalte heisst display_name (frueher faelschlich 'name').
            name:
                (profileData['display_name'] ?? profileData['name']) as String?,
            avatarUrl: profileData['avatar_url'] as String?,
            avatarEmoji: profileData['avatar_emoji'] as String?,
            bio: profileData['bio'] as String?,
          );
        },
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Fehler beim Laden: $e');
      }
      return null;
    }
  }

  /// Get All Materie Profiles
  Future<List<MaterieProfile>> getAllMaterieProfiles() async {
    try {
      final url = Uri.parse('$_baseUrl/api/profiles/materie');

      return await HttpHelper.get<List<MaterieProfile>>(
        uri: url,
        // With the sign-in the own profile comes back in full.
        headers: await identityHeaders(),
        parseResponse: (body) {
          final data = jsonDecode(body);
          if (data['success'] == true && data['profiles'] != null) {
            final profilesList = data['profiles'] as List<dynamic>;

            return profilesList
                .map((p) => MaterieProfile(
                      username: p['username'] as String,
                      name: p['name'] as String?,
                      avatarUrl: p['avatar_url'] as String?,
                      avatarEmoji: p['avatar_emoji'] as String?,
                      bio: p['bio'] as String?,
                    ))
                .toList();
          }
          return [];
        },
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Fehler beim Laden aller Profile: $e');
      }
      return [];
    }
  }

  // ════════════════════════════════════════════════════════════
  // ENERGIE PROFILE
  // ════════════════════════════════════════════════════════════

  /// Save Energie Profile to Cloud
  ///
  /// ✅ FAIL-SAFE: Optional password parameter for Root Admin validation
  /// - password: Optional, only required for username "Weltenbibliothek"
  /// - Rückwärtskompatibel: Bestehende Aufrufe funktionieren weiter
  /// - clearEmpty: the person saved the form, so an emptied field is emptied
  ///   on the server too. Without it empty fields are left alone there.
  Future<bool> saveEnergieProfile(EnergieProfile profile,
      {String? password, // ✅ NEU: Optional Root-Admin Passwort
      bool clearEmpty = false}) async {
    try {
      final clear = clearEmpty || await _clearPending();
      lastSaveReached = false;
      lastSyncNotice = null;
      lastSaveCode = null;
      lastSaveText = null;
      _savedName = null;
      final url = Uri.parse('$_baseUrl/api/profile/energie');

      // v5.44.3: legacy_user_id mitschicken (siehe Materie)
      final invisibleId = await UnifiedStorageService().getCurrentUserId();

      // ✅ Build request body - SNAKE_CASE matching profiles-Spalten
      final body = <String, dynamic>{
        ...energieFields(profile, clearEmpty: clear),
        if (invisibleId != null && invisibleId.isNotEmpty)
          'userId': invisibleId,
        // The old device id names an older profile row; the server binds
        // it to this sign-in once.
        if (_legacyId() != null) 'legacy_user_id': _legacyId(),
      };

      // ✅ NEU: Passwort nur hinzufügen wenn vorhanden
      if (password != null && password.isNotEmpty) {
        body['password'] = password;
        if (kDebugMode) {
          debugPrint('🔐 Root-Admin Passwort wird gesendet');
        }
      }

      final saved = await HttpHelper.post<bool>(
        uri: url,
        headers: {
          'Content-Type': 'application/json',
          ...await identityHeaders(),
        },
        body: body,
        parseResponse: (responseBody) {
          final data = jsonDecode(responseBody) as Map<String, dynamic>;
          final row = data['profile'];
          if (row is Map) _savedName = row['username'] as String?;
          lastSaveReached = true;

          if (kDebugMode) {
            debugPrint('✅ Energie-Profil gespeichert: ${profile.username}');
            if (data['userId'] != null) {
              debugPrint('   User ID: ${data['userId']}');
            }
            if (data['role'] != null) {
              debugPrint('   Rolle: ${data['role']}');
            }
            if (data['isAdmin'] == true) {
              debugPrint('   ⭐ Admin-Status erkannt');
            }
            if (data['isRootAdmin'] == true) {
              debugPrint('   👑 Root-Admin-Status erkannt');
            }
          }
          return true;
        },
      );
      if (clear) await _setClearPending(false);
      return saved;
    } catch (e) {
      _noteSaveError(e);
      // Not refused, only not arrived: the phone keeps the new data.
      if (clearEmpty && (lastSaveCode == null || lastSyncNotice != null)) {
        await _setClearPending(true);
        // Waits for the team, not for the internet.
        if (lastSyncNotice != null) await _setzeWartet(lastSyncNotice);
      } else if (!clearEmpty &&
          e is HttpFailure &&
          e.code != null &&
          lastSyncNotice == null &&
          await _clearPending()) {
        // Saved without internet and refused now, for example because the
        // name was taken meanwhile.
        await _setzeWartet(e.message);
      }
      if (kDebugMode) {
        debugPrint('❌ Netzwerk-Fehler beim Speichern: $e');
      }
      return false;
    }
  }

  /// The columns of the server's profile row for [profile]. A missing birth
  /// date is never sent, its value is only a placeholder then.
  @visibleForTesting
  static Map<String, dynamic> energieFields(EnergieProfile profile,
      {bool clearEmpty = false}) {
    String? text(String? v) => v == null || v.trim().isEmpty ? null : v.trim();
    final time = text(profile.birthTime);
    final optional = <String, dynamic>{
      'full_name': text(profile.fullName),
      'birth_place': text(profile.birthPlace),
      // HH:mm -> HH:mm:ss
      'birth_time': time != null && time.length == 5 ? '$time:00' : time,
      'birth_latitude': profile.birthLatitude,
      'birth_longitude': profile.birthLongitude,
      'timezone_offset_hours': profile.timezoneOffsetHours,
      'gender': profile.gender,
      'birth_first_name': text(profile.birthFirstName),
      'birth_middle_names': text(profile.birthMiddleNames),
      'birth_last_name': text(profile.birthLastName),
    };
    final date = profile.birthDate;
    return {
      'username': profile.username,
      'avatar_url': profile.avatarUrl,
      'avatar_emoji': profile.avatarEmoji,
      'bio': profile.bio,
      'birth_time_unknown': profile.birthTimeUnknown,
      if (profile.birthDateKnown)
        'birth_date': '${date.year.toString().padLeft(4, '0')}-'
            '${date.month.toString().padLeft(2, '0')}-'
            '${date.day.toString().padLeft(2, '0')}',
      for (final e in optional.entries)
        if (clearEmpty || e.value != null) e.key: e.value,
    };
  }

  /// The profile from a row of the server.
  @visibleForTesting
  static EnergieProfile energieFromRow(Map<String, dynamic> p) {
    // v93: full_name aufsplitten in first/last (Convention: erstes Wort = first)
    final fullName = (p['full_name'] as String?) ?? '';
    final nameParts = fullName.split(' ');
    final birthDate = DateTime.tryParse(p['birth_date'] as String? ?? '');
    return EnergieProfile(
      username: p['username'] as String,
      userId: (p['user_id'] ?? p['id']) as String?,
      role: p['role'] as String?,
      firstName: (p['first_name'] as String?) ??
          (nameParts.isNotEmpty ? nameParts.first : ''),
      lastName: (p['last_name'] as String?) ??
          (nameParts.length > 1 ? nameParts.skip(1).join(' ') : ''),
      birthDate: birthDate ?? DateTime.now(),
      birthDateKnown: birthDate != null,
      birthPlace: (p['birth_place'] as String?) ?? '',
      birthTime: p['birth_time'] as String?,
      avatarUrl: p['avatar_url'] as String?,
      avatarEmoji: p['avatar_emoji'] as String?,
      bio: p['bio'] as String?,
      // ✨ v93 Spirit-Tools-Extras
      birthLatitude: (p['birth_latitude'] as num?)?.toDouble(),
      birthLongitude: (p['birth_longitude'] as num?)?.toDouble(),
      timezoneOffsetHours: (p['timezone_offset_hours'] as num?)?.toDouble(),
      birthTimeUnknown: p['birth_time_unknown'] == true,
      gender: p['gender'] as String?,
      birthFirstName: p['birth_first_name'] as String?,
      birthMiddleNames: p['birth_middle_names'] as String?,
      birthLastName: p['birth_last_name'] as String?,
    );
  }

  /// Save Energie Profile to Cloud und return aktualisiertes Profil mit Backend-Daten
  ///
  /// ✅ NEUE METHODE (FIX 2): Kombiniert Save + Get für kompletten Flow
  /// Returns: Updated EnergieProfile mit userId und role vom Backend
  Future<EnergieProfile?> saveEnergieProfileAndGetUpdated(
      EnergieProfile profile,
      {String? password,
      bool clearEmpty = false}) async {
    // 1. Speichern
    final success = await saveEnergieProfile(profile,
        password: password, clearEmpty: clearEmpty);

    if (!success) {
      return null;
    }

    // 2. Aktualisiertes Profil vom Backend holen
    final updatedProfile =
        await getEnergieProfile(_savedName ?? profile.username);

    return updatedProfile;
  }

  /// Get Energie Profile from Cloud
  Future<EnergieProfile?> getEnergieProfile(String username) async {
    try {
      final url = Uri.parse('$_baseUrl/api/profile/energie/$username');

      return await HttpHelper.get<EnergieProfile?>(
        uri: url,
        // With the sign-in the own profile comes back in full.
        headers: await identityHeaders(),
        parseResponse: (body) {
          // v118: Worker proxied roh zu Supabase -> Antwort ist ein ARRAY.
          final decoded = jsonDecode(body);
          Map<String, dynamic>? p;
          if (decoded is List && decoded.isNotEmpty) {
            p = decoded.first as Map<String, dynamic>;
          } else if (decoded is Map && decoded['profile'] != null) {
            p = (decoded['profile'] as Map).cast<String, dynamic>();
          } else if (decoded is Map && decoded['username'] != null) {
            p = decoded.cast<String, dynamic>();
          }
          return p == null ? null : energieFromRow(p);
        },
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Fehler beim Laden: $e');
      }
      return null;
    }
  }

  /// Get All Energie Profiles
  Future<List<EnergieProfile>> getAllEnergieProfiles() async {
    try {
      final url = Uri.parse('$_baseUrl/api/profiles/energie');

      return await HttpHelper.get<List<EnergieProfile>>(
        uri: url,
        // With the sign-in the own profile comes back in full.
        headers: await identityHeaders(),
        parseResponse: (body) {
          final data = jsonDecode(body);
          if (data['success'] == true && data['profiles'] != null) {
            final profilesList = data['profiles'] as List<dynamic>;

            return profilesList
                .map((p) => energieFromRow(Map<String, dynamic>.from(p as Map)))
                .toList();
          }
          return [];
        },
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Fehler beim Laden aller Profile: $e');
      }
      return [];
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════
// SUPABASE-DIRECT PROFILE SYNC (v99)
// ═══════════════════════════════════════════════════════════════════════
// Direkter Push lokaler Profile in die eigene Zeile der profiles-Tabelle.
//
// Wird vom StorageService nach jedem saveMaterie/EnergieProfile als
// unawaited Best-Effort aufgerufen. Fehler werden geloggt, nicht
// propagiert -- der lokale Save bleibt die Source of Truth.

/// Answer to "that is my account", ready to show.
class ClaimAnswer {
  final bool ok;
  final String text;
  const ClaimAnswer(this.ok, this.text);
}

class SupabaseProfileSync {
  SupabaseProfileSync._();
  static final instance = SupabaseProfileSync._();

  Future<bool> syncMaterieProfile(MaterieProfile p) async {
    return _sync(
      username: p.username,
      displayName: p.displayName,
      avatarEmoji: p.avatarEmoji,
      avatarUrl: null,
    );
  }

  Future<bool> syncEnergieProfile(EnergieProfile p) async {
    return _sync(
      username: p.username,
      displayName: p.displayName,
      avatarEmoji: null,
      avatarUrl: null,
    );
  }

  Future<bool> _sync({
    required String username,
    required String displayName,
    required String? avatarEmoji,
    required String? avatarUrl,
  }) async {
    if (username.trim().isEmpty) return false;
    try {
      final supa = Supabase.instance.client;
      // Without a sign-in nothing is written: such a row belonged to nobody
      // and blocked the name for its own person later on.
      if (!await ensureAnonymousSession(maxAttempts: 1)) return false;
      final auth = supa.auth.currentUser;
      if (auth == null) return false;
      final row = <String, dynamic>{
        'id': auth.id,
        'username': username,
        'display_name':
            displayName.trim().isEmpty ? username : displayName.trim(),
        if (avatarEmoji != null && avatarEmoji.isNotEmpty)
          'avatar_emoji': avatarEmoji,
        if (avatarUrl != null && avatarUrl.isNotEmpty) 'avatar_url': avatarUrl,
        'last_seen_at': DateTime.now().toUtc().toIso8601String(),
      };
      try {
        await supa.from('profiles').upsert(row, onConflict: 'id');
      } on PostgrestException catch (e) {
        row
          ..remove('username')
          ..remove('id');
        // The name belongs to another account: showing it here as well would
        // list the person twice.
        if (e.code == '23505') row.remove('display_name');
        await supa.from('profiles').update(row).eq('id', auth.id);
      }
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('SupabaseProfileSync: $e');
      return false;
    }
  }
}
