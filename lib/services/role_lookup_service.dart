// Role of a person for the badge next to their name (chat, live, calls).
//
// The role is never taken from a chat message or LiveKit metadata the
// sender wrote. It is read from profiles.role, which only the server may
// change (trigger keep_managed_profile_columns, v145). The key is a proven
// sign-in id: chat_messages.user_id (set by the worker from the caller's
// token, direct inserts only as oneself -- v205) or the LiveKit identity the
// worker signed into the token. Older profiles are bound to that id through
// the private column profiles.auth_uid, so the lookup goes through the
// function badge_roles() (v207), which answers only team roles.
//
// Lookups are batched (one query per frame for all new ids) and cached for
// ten minutes, so a long chat costs a handful of small queries.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Loads profiles.role for [ids]. Missing ids mean "no role".
typedef RoleFetcher = Future<Map<String, String>> Function(List<String> ids);

class RoleLookupService extends ChangeNotifier {
  RoleLookupService({
    RoleFetcher? fetcher,
    DateTime Function()? clock,
    this.ttl = const Duration(minutes: 10),
    this.retryAfter = const Duration(minutes: 1),
  })  : _fetcher = fetcher ?? _profilesFetcher,
        _clock = clock ?? DateTime.now;

  static final RoleLookupService instance = RoleLookupService();

  final RoleFetcher _fetcher;
  final DateTime Function() _clock;

  /// How long a known role is kept.
  final Duration ttl;

  /// Pause after a failed lookup before the same ids are asked again.
  final Duration retryAfter;

  /// Ids per query; keeps the URL of the in-filter short.
  static const int batchSize = 80;

  final Map<String, _Entry> _cache = {};
  final Map<String, DateTime> _failedAt = {};
  final Set<String> _pending = {};
  final Set<String> _inFlight = {};
  bool _scheduled = false;

  static final RegExp _uuid =
      RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');

  /// Profile id behind a chat user id or LiveKit identity, or null when it
  /// cannot be mapped (guests, anonymous accounts, legacy device ids, names).
  /// Guests and anonymous accounts are untrusted in the worker as well
  /// (workers/src/lib/live_lead.js isGuestIdentity), so they get no badge.
  static String? profileIdOf(String? identity) {
    final id = (identity ?? '').trim().toLowerCase();
    if (id.isEmpty) return null;
    if (id.startsWith('guest-') || id.startsWith('anon-')) return null;
    return _uuid.hasMatch(id) ? id : null;
  }

  /// Cached role for [identity]; null while unknown or for "no role".
  /// Starts a lookup when the cache has nothing fresh. Never notifies
  /// synchronously, so it is safe to call from build().
  String? roleOf(String? identity) {
    final id = profileIdOf(identity);
    if (id == null) return null;
    final hit = _cache[id];
    final now = _clock();
    if (hit != null && now.difference(hit.at) < ttl) return hit.role;
    _request(id, now);
    return hit?.role; // stale value until the fresh one arrives
  }

  /// Puts known roles into the cache (previews, tests, data already loaded
  /// from profiles elsewhere). Keys must be profile ids.
  void seed(Map<String, String?> roles) {
    final now = _clock();
    var changed = false;
    roles.forEach((k, v) {
      final id = profileIdOf(k);
      if (id == null) return;
      final role = (v == null || v.trim().isEmpty) ? null : v.trim();
      if (_cache[id]?.role != role) changed = true;
      _cache[id] = _Entry(role, now);
    });
    if (changed) notifyListeners();
  }

  /// Forgets everything (sign-out, tests).
  void clear() {
    _cache.clear();
    _failedAt.clear();
    _pending.clear();
  }

  void _request(String id, DateTime now) {
    if (_inFlight.contains(id) || _pending.contains(id)) return;
    final failed = _failedAt[id];
    if (failed != null && now.difference(failed) < retryAfter) return;
    _pending.add(id);
    if (_scheduled) return;
    _scheduled = true;
    // A microtask, not a timer: all ids of one build land in one batch and
    // widget tests have no pending timer left behind.
    scheduleMicrotask(_flush);
  }

  /// Runs the queued lookups now. Public for tests.
  Future<void> flush() => _flush();

  Future<void> _flush() async {
    _scheduled = false;
    if (_pending.isEmpty) return;
    final ids = _pending.toList();
    _pending.clear();
    _inFlight.addAll(ids);
    var changed = false;
    try {
      for (var i = 0; i < ids.length; i += batchSize) {
        final part = ids.sublist(
            i, i + batchSize > ids.length ? ids.length : i + batchSize);
        Map<String, String> got;
        try {
          got = await _fetcher(part);
        } catch (e) {
          if (kDebugMode) debugPrint('[RoleLookup] lookup failed: $e');
          final at = _clock();
          for (final id in part) {
            _failedAt[id] = at;
          }
          continue;
        }
        final at = _clock();
        final lower = <String, String>{
          for (final e in got.entries) e.key.toLowerCase(): e.value,
        };
        for (final id in part) {
          final role = lower[id];
          final value = (role == null || role.trim().isEmpty) ? null : role;
          if (_cache[id]?.role != value || !_cache.containsKey(id)) {
            changed = true;
          }
          _cache[id] = _Entry(value, at);
          _failedAt.remove(id);
        }
      }
    } finally {
      _inFlight.removeAll(ids);
    }
    if (changed) notifyListeners();
  }

  static Future<Map<String, String>> _profilesFetcher(List<String> ids) async {
    SupabaseClient client;
    try {
      client = Supabase.instance.client;
    } catch (_) {
      // Supabase is not initialised (unit tests): nobody gets a badge.
      return const {};
    }
    List<dynamic> rows;
    try {
      // Team roles by profile id or bound sign-in (auth_uid is private).
      rows = await client.rpc('badge_roles', params: {'p_ids': ids}).timeout(
          const Duration(seconds: 8)) as List<dynamic>;
    } on PostgrestException catch (e) {
      // Before migration v207: profile ids only.
      if (kDebugMode) debugPrint('[RoleLookup] badge_roles: ${e.message}');
      rows = await client
          .from('profiles')
          .select('id,role')
          .inFilter('id', ids)
          .timeout(const Duration(seconds: 8));
    }
    final out = <String, String>{};
    for (final r in rows) {
      if (r is! Map) continue;
      final id = r['id']?.toString();
      final role = r['role']?.toString();
      if (id != null && role != null) out[id] = role;
    }
    return out;
  }
}

class _Entry {
  const _Entry(this.role, this.at);
  final String? role;
  final DateTime at;
}
