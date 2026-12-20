// Tells the server which update runs on this device, for the list
// "Update-Stand" in the admin area: version, build time, active patch and a
// downloaded patch that waits for a restart. Bound to the signed-in account
// (device sign-ins too); named in the privacy text (lib/data/datenschutz.dart).
// Sent when something changed, otherwise at most twice a day.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/api_config.dart';
import 'update_service.dart';
import 'upload_auth.dart';

class UpdateStatusService {
  UpdateStatusService._();
  static final instance = UpdateStatusService._();

  static const _keyLast = 'update_status_last';
  static const _repeatAfter = Duration(hours: 12);

  bool _busy = false;

  /// What is sent for [result].
  static Map<String, dynamic> bodyOf(PatchCheckResult result) => {
        'version': UpdateService.currentAppVersion,
        'stamp': UpdateService.buildStamp,
        'patch': result.currentPatchNumber,
        'pending': result.patchReady ? result.nextPatchNumber : null,
      };

  /// True when [key] is new or the last report is old. [last] is the stored
  /// "time|key".
  static bool isDue(String? last, String key, DateTime now) {
    if (last == null) return true;
    final cut = last.indexOf('|');
    if (cut < 0 || last.substring(cut + 1) != key) return true;
    final at = DateTime.tryParse(last.substring(0, cut));
    return at == null || now.difference(at).abs() >= _repeatAfter;
  }

  Future<void> send(PatchCheckResult result) async {
    if (kIsWeb || _busy || UpdateService.currentAppVersion == '0.0.0') return;
    _busy = true;
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return; // the next check tries again
      final body = jsonEncode(bodyOf(result));
      final key = '${user.id}$body';
      final prefs = await SharedPreferences.getInstance();
      if (!isDue(prefs.getString(_keyLast), key, DateTime.now())) return;
      final headers = await identityHeaders();
      if (headers.isEmpty) return;
      final res = await http
          .post(Uri.parse('${ApiConfig.workerUrl}/api/updates/state'),
              headers: {'Content-Type': 'application/json', ...headers},
              body: body)
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        await prefs.setString(
            _keyLast, '${DateTime.now().toIso8601String()}|$key');
      } else if (kDebugMode) {
        debugPrint('[UpdateStatus] nicht gespeichert: ${res.statusCode}');
      }
    } catch (e) {
      // No network: the next check tries again.
      if (kDebugMode) debugPrint('[UpdateStatus] nicht gesendet: $e');
    } finally {
      _busy = false;
    }
  }
}
