/// 🆔 USERNAME-AVAILABILITY-SERVICE
///
/// Prüft Benutzernamen-Eindeutigkeit gegen die Supabase `profiles`-Tabelle.
/// Username ist case-insensitive eindeutig (UNIQUE INDEX auf `username`).
///
/// Verwendung:
///   final svc = UsernameAvailabilityService.instance;
///   final result = await svc.check('Manuel');
///   switch (result.status) {
///     case UsernameStatus.available: ...
///     case UsernameStatus.taken: ...
///     case UsernameStatus.invalidFormat: ...
///     case UsernameStatus.checkFailed: ...
///   }
///
/// Validierungs-Regeln (lokal, ohne Server):
///   - mindestens 3 Zeichen, max 20
///   - nur Buchstaben, Ziffern, Unterstrich, Bindestrich, Punkt
///   - keine führenden/abschließenden Sonderzeichen
library;

import 'package:flutter/foundation.dart'
    show kDebugMode, debugPrint, visibleForTesting;
import 'package:supabase_flutter/supabase_flutter.dart';

enum UsernameStatus {
  /// Username ist frei — kann verwendet werden.
  available,

  /// Username ist bereits vergeben.
  taken,

  /// Username verletzt Regeln (Länge, Zeichen).
  invalidFormat,

  /// Server nicht erreichbar — Caller darf trotzdem speichern aber
  /// muss bei Insert mit Conflict-Error rechnen.
  checkFailed,
}

class UsernameCheckResult {
  final UsernameStatus status;

  /// User-friendly Message (deutsch). Auch bei `available` gesetzt
  /// für positive Bestätigung.
  final String message;

  /// Vorschläge wenn `taken` — z.B. ["manuel1", "manuel_x"]
  final List<String> suggestions;

  const UsernameCheckResult({
    required this.status,
    required this.message,
    this.suggestions = const [],
  });

  bool get isAvailable => status == UsernameStatus.available;
}

class UsernameAvailabilityService {
  UsernameAvailabilityService._();
  static final instance = UsernameAvailabilityService._();

  /// Usernames that look like [name] (a pattern search, so it is compared
  /// again below). Replaced in tests.
  @visibleForTesting
  Future<List<String>> Function(String name) findNames = (name) async {
    // "_" stands for any letter in a pattern: without the backslash "max_1"
    // counted as taken as soon as there was a "maxa1".
    final rows = await Supabase.instance.client
        .from('profiles')
        .select('username')
        .ilike('username', name.replaceAll('_', r'\_'))
        .limit(5)
        .timeout(const Duration(seconds: 5));
    return [for (final r in rows) '${r['username'] ?? ''}'];
  };

  /// The name of the account this device is signed in to; null without a
  /// sign-in. Replaced in tests.
  @visibleForTesting
  Future<String?> Function() ownName = () async {
    if (Supabase.instance.client.auth.currentUser == null) return null;
    final row = await Supabase.instance.client
        .rpc('my_profile')
        .timeout(const Duration(seconds: 5));
    return row is Map ? (row['username'] as String? ?? '') : '';
  };

  static bool _same(String a, String b) =>
      a.trim().toLowerCase() == b.trim().toLowerCase();

  /// The name of the own account if somebody chose one, else null.
  Future<String?> ownChosenName() async {
    try {
      final own = await ownName();
      if (own == null || own.isEmpty) return null;
      return RegExp(r'^user_[0-9a-f_]{8,}$', caseSensitive: false).hasMatch(own)
          ? null
          : own;
    } catch (_) {
      return null;
    }
  }

  /// True only when [name] surely belongs to another account than the one
  /// this device is signed in to. Unknown counts as false.
  Future<bool> belongsToSomebodyElse(String name) async {
    try {
      final own = await ownName();
      if (own == null || _same(own, name)) return false;
      return (await findNames(name)).any((n) => _same(n, name));
    } catch (_) {
      return false;
    }
  }

  /// Cache für Performance — gleicher Username innerhalb 30s nicht erneut
  /// gegen Supabase prüfen (z.B. bei Live-Check während Typing).
  final Map<String, _CachedResult> _cache = {};
  static const _cacheTtl = Duration(seconds: 30);

  /// Validiert Format LOKAL (ohne Netzwerk-Aufruf).
  bool _hasValidFormat(String name) {
    if (name.length < 3 || name.length > 20) return false;
    // Erlaubte Zeichen: a-z A-Z 0-9 _ - .
    if (!RegExp(r'^[a-zA-Z0-9._-]+$').hasMatch(name)) return false;
    // Darf nicht mit Sonderzeichen anfangen oder enden
    if (RegExp(r'^[._-]').hasMatch(name)) return false;
    if (RegExp(r'[._-]$').hasMatch(name)) return false;
    return true;
  }

  /// Prüft Verfügbarkeit gegen Supabase. Kombiniert lokales Format-Check +
  /// Server-Lookup in `profiles`-Tabelle (case-insensitive).
  ///
  /// [currentUsername]: Wenn gesetzt + matched (case-insensitive) den
  ///   `rawUsername`, wird `available` zurückgegeben ohne Server-Check.
  ///   So kann ein angemeldeter User seine eigenen Profil-Daten ändern,
  ///   ohne dass der Server seinen eigenen Namen als "taken" meldet.
  Future<UsernameCheckResult> check(String rawUsername,
      {String? currentUsername}) async {
    final username = rawUsername.trim();

    // 1. Lokal: Format-Check
    if (username.isEmpty) {
      return const UsernameCheckResult(
        status: UsernameStatus.invalidFormat,
        message: 'Bitte einen Benutzernamen eingeben.',
      );
    }
    if (!_hasValidFormat(username)) {
      return const UsernameCheckResult(
        status: UsernameStatus.invalidFormat,
        message: '3–20 Zeichen, nur Buchstaben, Ziffern, '
            'Punkt, Bindestrich oder Unterstrich.',
      );
    }

    // 2. Eigener Username — keine Kollision mit sich selbst.
    if (currentUsername != null &&
        currentUsername.trim().toLowerCase() == username.toLowerCase()) {
      return const UsernameCheckResult(
        status: UsernameStatus.available,
        message: 'Dein eigener Username — frei zum Speichern.',
      );
    }

    // 3. Root-Admin- oder Content-Editor-Username: NIE als "taken" melden.
    // Die Eindeutigkeit + Sicherheit wird über das Passwort beim Speichern
    // server-seitig im Worker erzwungen (kein anderer User kann den Namen
    // ohne korrektes Root-/Editor-Passwort übernehmen).
    final lower = username.toLowerCase();
    if (lower == 'weltenbibliothek' || lower == 'weltenbibliothekedit') {
      return const UsernameCheckResult(
        status: UsernameStatus.available,
        message: 'Root-Admin-Username — Passwort erforderlich beim Speichern.',
      );
    }

    // 4. Cache-Lookup (case-insensitive)
    final cacheKey = username.toLowerCase();
    final cached = _cache[cacheKey];
    if (cached != null && DateTime.now().difference(cached.at) < _cacheTtl) {
      return cached.result;
    }

    // 3. Supabase-Query
    try {
      final taken = (await findNames(username)).any((n) => _same(n, username));
      // The own name is not "taken", even if this phone has not stored the
      // profile yet (a save that was cut off).
      if (taken) {
        final own = await ownChosenName();
        if (own != null && _same(own, username)) {
          return const UsernameCheckResult(
            status: UsernameStatus.available,
            message: 'Das ist dein eigener Name.',
          );
        }
      }
      final result = taken
          ? UsernameCheckResult(
              status: UsernameStatus.taken,
              message: '"$username" ist bereits vergeben.',
              suggestions: _generateSuggestions(username),
            )
          : UsernameCheckResult(
              status: UsernameStatus.available,
              message: '"$username" ist frei.',
            );
      _cache[cacheKey] = _CachedResult(result, DateTime.now());
      return result;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ UsernameAvailability: check failed — $e');
      }
      return const UsernameCheckResult(
        status: UsernameStatus.checkFailed,
        message: 'Konnte nicht prüfen — bitte später nochmal versuchen.',
      );
    }
  }

  /// Generiert 3 Vorschläge basierend auf dem gewünschten Namen.
  List<String> _generateSuggestions(String base) {
    final clean = base.replaceAll(RegExp(r'[._-]+$'), '');
    final ts = DateTime.now().millisecondsSinceEpoch.toString();
    final shortTs = ts.substring(ts.length - 4);
    return <String>[
      '${clean}1',
      '${clean}_neu',
      '${clean}_$shortTs',
    ].where((s) => s.length >= 3 && s.length <= 20).toList();
  }

  /// Invalidiert den Cache — z.B. nach erfolgreichem Profil-Save.
  void invalidate(String username) {
    _cache.remove(username.toLowerCase());
  }
}

class _CachedResult {
  final UsernameCheckResult result;
  final DateTime at;
  _CachedResult(this.result, this.at);
}
