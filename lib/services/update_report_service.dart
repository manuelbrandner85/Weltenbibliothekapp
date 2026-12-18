// UPDATE STATE + REPORTS (7.0, items 24-26).
//
// - Keeps the state of a running APK update on the device, so an update that
//   was interrupted (app closed, phone restarted) continues where it stopped.
// - After the new version starts, it confirms the update once.
// - Sends short anonymous reports (versions + outcome, no user id, no
//   device id) to update_reports, as statistics for the admin. They never
//   change the rollout by themselves: anonymous reports could be faked.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'update_service.dart';

/// States of the APK update, stored on the device.
enum UpdateState {
  idle,
  downloading,
  downloadPaused,
  verifying,
  readyToInstall,
  permissionRequired,
  installing,
  error,
}

class StoredUpdate {
  final UpdateState state;
  final String version;
  final DateTime at;
  const StoredUpdate(this.state, this.version, this.at);
}

class UpdateReportService {
  UpdateReportService._();
  static final instance = UpdateReportService._();

  static const _keyState = 'update_engine_state';
  static const _keySent = 'update_engine_sent';

  /// Allowed outcomes, same list as the CHECK in the table.
  static const outcomes = {
    'installed',
    'download_failed',
    'verify_failed',
    'install_failed',
    'permission_missing',
    'manifest_invalid',
  };

  Future<void> save(UpdateState state, String version) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(
          _keyState,
          jsonEncode({
            's': state.name,
            'v': version,
            't': DateTime.now().toUtc().toIso8601String(),
          }));
    } catch (_) {}
  }

  Future<StoredUpdate?> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_keyState);
      if (raw == null) return null;
      final m = jsonDecode(raw) as Map<String, dynamic>;
      final s = UpdateState.values.where((e) => e.name == m['s']);
      if (s.isEmpty) return null;
      return StoredUpdate(s.first, m['v'] as String? ?? '',
          DateTime.tryParse(m['t'] as String? ?? '') ?? DateTime.now());
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.remove(_keyState);
    } catch (_) {}
  }

  /// Called once after start: if the stored update targeted the version
  /// that is now running, the installation really happened.
  Future<bool> confirmAfterStart() async {
    final s = await load();
    if (s == null) return false;
    const current = UpdateService.currentAppVersion;
    if (current == '0.0.0') return false;
    if (s.version == current) {
      await clear();
      await report(toVersion: current, outcome: 'installed');
      return true;
    }
    // Stored update is older than what runs now: nothing left to do.
    if (_older(s.version, current)) await clear();
    return false;
  }

  /// True when an interrupted update for [version] should go on by itself.
  Future<bool> shouldResume(String version) async {
    final s = await load();
    if (s == null || s.version != version) return false;
    return s.state != UpdateState.idle && s.state != UpdateState.error;
  }

  /// Anonymous report; at most once per version and outcome per day.
  Future<void> report({
    required String toVersion,
    required String outcome,
    String? reason,
  }) async {
    if (!outcomes.contains(outcome)) return;
    const from = UpdateService.currentAppVersion;
    if (from == '0.0.0') return;
    try {
      final p = await SharedPreferences.getInstance();
      final key = '$toVersion|$outcome';
      final sent = Map<String, dynamic>.from(
          jsonDecode(p.getString(_keySent) ?? '{}') as Map);
      final last = DateTime.tryParse(sent[key] as String? ?? '');
      if (last != null &&
          DateTime.now().toUtc().difference(last) < const Duration(days: 1)) {
        return;
      }
      await Supabase.instance.client.from('update_reports').insert({
        'from_version': from,
        'to_version': toVersion,
        'outcome': outcome,
        if (reason != null && reason.isNotEmpty)
          'reason': reason.length > 120 ? reason.substring(0, 120) : reason,
      }).timeout(const Duration(seconds: 8));
      sent[key] = DateTime.now().toUtc().toIso8601String();
      // Keep the list small.
      if (sent.length > 30) sent.remove(sent.keys.first);
      await p.setString(_keySent, jsonEncode(sent));
    } catch (e) {
      if (kDebugMode) debugPrint('[UpdateReport] nicht gesendet: $e');
    }
  }

  static bool _older(String a, String b) {
    List<int> p(String v) => v
        .split('+')
        .first
        .split('.')
        .map((x) => int.tryParse(x) ?? 0)
        .followedBy(const [0, 0, 0])
        .take(3)
        .toList();
    final x = p(a), y = p(b);
    for (var i = 0; i < 3; i++) {
      if (x[i] != y[i]) return x[i] < y[i];
    }
    return false;
  }
}
