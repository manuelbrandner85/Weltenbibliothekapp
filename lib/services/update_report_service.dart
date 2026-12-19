// UPDATE STATE + REPORTS (7.0, items 24-26).
//
// - Keeps the state of a running APK update on the device, so an update that
//   was interrupted (app closed, phone restarted) continues where it stopped.
// - After the new version starts, it confirms the update once.
// - Sends short anonymous reports (versions + outcome, no user id, no
//   device id) to update_reports, as statistics for the admin. They never
//   change the rollout by themselves: anonymous reports could be faked.
// - Item 26: when an update is offered, the worker records it for the
//   account (it checks the rollout stage itself). The result (installed or
//   failed) also goes to the worker once
//   with the token of the signed-in account (not for anonymous device
//   sign-ins). The worker checks the token; only such reports of accounts
//   older than 7 days can pause a rollout automatically.
// - Live view (item 25): a running download sends "download_started" and a
//   few progress steps (20/40/60/80 %). They carry a random run id that only
//   ties the steps of this one update together; it is made new for every
//   update and says nothing about the user or the phone.

import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/api_config.dart';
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
  static const _keyRun = 'update_engine_run';

  /// Progress steps that are reported while downloading.
  static const progressSteps = [20, 40, 60, 80];

  /// Last step already sent for the running run (0 = only "started").
  int _sentStep = -1;
  String? _sentRunVersion;

  /// Allowed outcomes, same list as the CHECK in the table.
  static const outcomes = {
    'installed',
    'download_failed',
    'verify_failed',
    'install_failed',
    'permission_missing',
    'manifest_invalid',
  };

  /// Outcomes that are also sent as a report of the signed-in account.
  static const verifiedOutcomes = {
    'installed',
    'download_failed',
    'verify_failed',
    'install_failed',
  };

  /// The next step to send for [percent], or null when nothing is new.
  /// [lastSent] is -1 before "started", 0 after it, then 20, 40, ...
  static int? nextStep(double percent, int lastSent) {
    if (lastSent < 0) return 0;
    int? out;
    for (final s in progressSteps) {
      if (percent >= s && s > lastSent) out = s;
    }
    return out;
  }

  /// Random version-4 UUID, made on the device.
  static String newRunId([Random? random]) {
    final r = random ?? Random.secure();
    final b = List<int>.generate(16, (_) => r.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
        '${h.substring(16, 20)}-${h.substring(20)}';
  }

  /// Run id of the update to [version]; the same one while it is resumed.
  Future<String?> runId(String version, {bool create = true}) async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_keyRun);
      if (raw != null) {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        if (m['v'] == version && m['id'] is String) return m['id'] as String;
      }
      if (!create) return null;
      final id = newRunId();
      await p.setString(_keyRun, jsonEncode({'v': version, 'id': id}));
      return id;
    } catch (_) {
      return null;
    }
  }

  /// Sends "started" and the progress steps of a running download.
  /// Cheap to call on every progress event: it only sends new steps.
  Future<void> progress(String version, double percent) async {
    if (_sentRunVersion != version) {
      _sentRunVersion = version;
      _sentStep = -1;
    }
    final step = nextStep(percent, _sentStep);
    if (step == null) return;
    _sentStep = step;
    final id = await runId(version);
    if (id == null) return;
    await _insert({
      'to_version': version,
      'outcome': step == 0 ? 'download_started' : 'download_progress',
      'progress': step,
      'run_id': id,
    });
  }

  Future<void> _insert(Map<String, dynamic> row) async {
    const from = UpdateService.currentAppVersion;
    if (from == '0.0.0') return;
    try {
      await Supabase.instance.client.from('update_reports').insert(
          {'from_version': from, ...row}).timeout(const Duration(seconds: 8));
    } catch (e) {
      if (kDebugMode) debugPrint('[UpdateReport] nicht gesendet: $e');
    }
  }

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

  Future<void> _clearRun() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.remove(_keyRun);
    } catch (_) {}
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
      await _clearRun();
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
      final run = await runId(toVersion, create: false);
      await Supabase.instance.client.from('update_reports').insert({
        'from_version': from,
        'to_version': toVersion,
        'outcome': outcome,
        if (reason != null && reason.isNotEmpty)
          'reason': reason.length > 120 ? reason.substring(0, 120) : reason,
        if (run != null) 'run_id': run,
      }).timeout(const Duration(seconds: 8));
      sent[key] = DateTime.now().toUtc().toIso8601String();
      // Keep the list small.
      if (sent.length > 30) sent.remove(sent.keys.first);
      await p.setString(_keySent, jsonEncode(sent));
    } catch (e) {
      if (kDebugMode) debugPrint('[UpdateReport] nicht gesendet: $e');
    }
    await _sendVerified(toVersion, outcome);
  }

  /// Tells the server that [version] is offered on this device. The server
  /// decides itself whether this account is in the rollout stage; only such
  /// accounts can count for the automatic pause later. Signed-in accounts
  /// only, once per version and app start.
  Future<void> offer(String version) async {
    if (_offered.contains(version)) return;
    const from = UpdateService.currentAppVersion;
    if (from == '0.0.0') return;
    _offered.add(version);
    await _postVerified('offer', {'from_version': from, 'to_version': version});
  }

  final Set<String> _offered = {};

  /// Sends the result bound to the signed-in account. Nothing is sent
  /// without a session or for an anonymous device sign-in. The server keeps
  /// one report per account and version.
  Future<void> _sendVerified(String toVersion, String outcome) async {
    if (!verifiedOutcomes.contains(outcome)) return;
    await _postVerified(
        'report', {'to_version': toVersion, 'outcome': outcome});
  }

  Future<void> _postVerified(String kind, Map<String, String> body) async {
    try {
      final auth = Supabase.instance.client.auth;
      final user = auth.currentUser;
      final token = auth.currentSession?.accessToken;
      if (user == null || user.isAnonymous || token == null) return;
      final res = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/updates/$kind'),
            headers: {
              'Content-Type': 'application/json',
              'X-Supabase-Token': token,
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 8));
      if (kDebugMode && res.statusCode != 200) {
        debugPrint('[UpdateReport] Konto-Meldung $kind: ${res.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[UpdateReport] Konto-Meldung nicht gesendet: $e');
      }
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
