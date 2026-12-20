// Areas the admin closed for the person using this phone. The server and the
// database refuse closed areas on their own; this keeps the app in step, so
// closed areas show a lock instead of failing.
//
// The state is read at the start, when the app comes back to the front, every
// 90 seconds while it is open and as soon as the notice arrives. The last
// known state is kept on the phone: without a connection nothing opens again.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'account_service.dart';
import 'unified_profile_service.dart';

/// One closed area with the reason the admin wrote.
class RestrictionInfo {
  const RestrictionInfo({required this.scope, this.reason = '', this.until});

  final String scope;
  final String reason;

  /// null means: no end date.
  final DateTime? until;

  bool isOver(DateTime now) => until != null && !until!.isAfter(now);
}

/// Area of a live room: private calls count as direct messages.
String liveArea(String? room) =>
    (room ?? '').startsWith('call_') ? 'direct_messages' : 'livestream';

/// Reads the answer of the server. Areas without an own row (set through the
/// profile) have neither reason nor end date.
Map<String, RestrictionInfo> parseRestrictions(Map<String, dynamic> data) {
  final out = <String, RestrictionInfo>{};
  final rows = data['restrictions'];
  if (rows is List) {
    for (final r in rows) {
      if (r is! Map || r['scope'] == null) continue;
      final scope = r['scope'].toString();
      out[scope] = RestrictionInfo(
        scope: scope,
        reason: r['reason']?.toString() ?? '',
        until: r['is_permanent'] == true
            ? null
            : DateTime.tryParse(r['expires_at']?.toString() ?? ''),
      );
    }
  }
  final scopes = data['scopes'];
  if (scopes is List) {
    for (final s in scopes) {
      out.putIfAbsent(s.toString(), () => RestrictionInfo(scope: s.toString()));
    }
  }
  return out;
}

class RestrictionGuard extends ChangeNotifier {
  RestrictionGuard._();
  static final RestrictionGuard instance = RestrictionGuard._();

  static const _key = 'wb_restrictions_v1';

  Map<String, RestrictionInfo> _infos = const {};
  Future<void>? _inflight;
  Timer? _timer;
  DateTime? _lastLoad;
  StreamSubscription<Object?>? _profile;

  /// Areas closed right now.
  Set<String> get scopes {
    final now = DateTime.now();
    return {
      for (final i in _infos.values)
        if (!i.isOver(now)) i.scope,
    };
  }

  /// True when the area is closed. 'all' closes every area.
  bool isRestricted(String scope) => infoFor(scope) != null;

  /// Why and how long; the full block comes first.
  RestrictionInfo? infoFor(String scope) {
    final now = DateTime.now();
    for (final s in {'all', scope}) {
      final i = _infos[s];
      if (i != null && !i.isOver(now)) return i;
    }
    return null;
  }

  /// Called once by the app; widgets only listen.
  Future<void> start() async {
    await _restore();
    _profile ??= UnifiedProfileService.instance.stream.listen((_) {
      unawaited(refresh());
    });
    resume();
  }

  void resume() {
    _timer ??= Timer.periodic(
        const Duration(seconds: 90), (_) => unawaited(refresh()));
    final last = _lastLoad;
    if (last == null ||
        DateTime.now().difference(last) > const Duration(seconds: 10)) {
      unawaited(refresh());
    }
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> refresh() =>
      _inflight ??= _load().whenComplete(() => _inflight = null);

  static String? _person() {
    final p = UnifiedProfileService.instance;
    final id = '${p.userId ?? ''}|${p.username ?? ''}';
    return id == '|' ? null : id;
  }

  Future<void> _load() async {
    final p = UnifiedProfileService.instance;
    final person = _person();
    if (person == null) return;
    final data = await AccountService.instance
        .getMyRestrictions(userId: p.userId, username: p.username);
    // No answer: the last known state stays.
    if (data == null || person != _person()) return;
    _lastLoad = DateTime.now();
    apply(parseRestrictions(data));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode({'person': person, 'data': data}));
    } catch (e) {
      if (kDebugMode) debugPrint('RestrictionGuard save: $e');
    }
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return;
      final saved = jsonDecode(raw) as Map<String, dynamic>;
      final person = _person();
      if (person != null && saved['person'] != person) return;
      apply(parseRestrictions(saved['data'] as Map<String, dynamic>));
    } catch (e) {
      if (kDebugMode) debugPrint('RestrictionGuard restore: $e');
    }
  }

  @visibleForTesting
  void apply(Map<String, RestrictionInfo> infos) {
    _infos = infos;
    notifyListeners();
  }
}
