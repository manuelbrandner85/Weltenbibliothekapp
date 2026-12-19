// Records what became of an event prediction (admin only).
//
// prediction_outcomes is read-only for app users; the worker route
// /api/predictions/outcome checks the admin HMAC headers and writes it with
// the service role (workers/src/routes/predictions.js).

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../core/auth/admin_resolver.dart';
import 'admin_auth_service.dart';

/// The four states the table allows, with their German labels.
const Map<String, String> predictionOutcomeLabels = {
  'eingetreten': 'Eingetreten',
  'teilweise': 'Teilweise eingetreten',
  'nicht_eingetreten': 'Nicht eingetreten',
  'offen': 'Noch offen',
};

/// Only admins and root admins may decide outcomes (the worker checks the
/// same with needHighPrivilege).
bool canResolvePredictions(String role) =>
    role == 'admin' || role == 'root_admin' || role == 'root-admin';

class PredictionOutcomeService {
  PredictionOutcomeService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  Future<bool> currentUserCanResolve() async =>
      canResolvePredictions(await AdminResolver.resolveCurrentRole());

  /// Saves the verdict. Throws [PredictionOutcomeException] with a German
  /// message the screen can show as is.
  Future<void> save({
    required String predictionId,
    required String outcome,
    String evidenceText = '',
    String evidenceUrl = '',
  }) async {
    final admin = await AdminAuthService.instance.headers();
    if (admin.isEmpty) {
      throw const PredictionOutcomeException(
          'Nur Admins können den Ausgang eintragen.');
    }
    final http.Response res;
    try {
      res = await _client
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/predictions/outcome'),
            headers: {
              ...ApiConfig.publicHeaders,
              ...admin,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'predictionId': predictionId,
              'outcome': outcome,
              'evidenceText': evidenceText.trim(),
              'evidenceUrl': evidenceUrl.trim(),
            }),
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      throw const PredictionOutcomeException(
          'Keine Verbindung. Bitte später noch einmal versuchen.');
    }
    if (res.statusCode == 200) return;
    throw PredictionOutcomeException(
        outcomeErrorText(res.statusCode, res.body));
  }
}

/// German message for a failed save. 400 errors come from the worker in
/// plain German already.
String outcomeErrorText(int status, String body) {
  if (status == 403) return 'Nur Admins können den Ausgang eintragen.';
  if (status == 400) {
    try {
      final j = jsonDecode(body);
      if (j is Map && j['error'] is String) return j['error'] as String;
    } catch (_) {/* fall through */}
    return 'Die Angaben sind unvollständig.';
  }
  return 'Speichern hat nicht geklappt. Bitte später noch einmal versuchen.';
}

class PredictionOutcomeException implements Exception {
  const PredictionOutcomeException(this.message);
  final String message;

  @override
  String toString() => message;
}
