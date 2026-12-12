// Network part of the Manipulations-Detektor: AI second look and text from a
// screenshot, both through our worker (workers/src/routes/vorhang_detector.js).
// Only called when the reader taps the button; nothing is stored.

import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// A failure the reader can understand.
class DetectorNetError implements Exception {
  const DetectorNetError(this.message);
  final String message;
  @override
  String toString() => message;
}

class ManipulationAiService {
  ManipulationAiService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  /// Raw AI findings: a list of {id, quote, reason}.
  Future<List<dynamic>> secondLook(String text) async {
    final data = await _post('/api/vorhang/manipulation', {'text': text});
    final list = data['findings'];
    return list is List ? list : const [];
  }

  /// Text written in a screenshot. Empty when none could be read.
  Future<String> screenshotText(Uint8List bytes) async {
    final data = await _post(
        '/api/vorhang/screenshot-text', {'imageBase64': base64Encode(bytes)});
    return (data['text'] as String? ?? '').trim();
  }

  Future<Map<String, dynamic>> _post(
      String path, Map<String, dynamic> body) async {
    final http.Response res;
    try {
      res = await _client
          .post(
            Uri.parse('${ApiConfig.workerUrl}$path'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 60));
    } catch (_) {
      throw const DetectorNetError(
          'Keine Verbindung zum Server. Die Prüfung auf dem Handy '
          'funktioniert trotzdem.');
    }
    if (res.statusCode == 429) {
      throw const DetectorNetError(
          'Zu viele Prüfungen in kurzer Zeit. Bitte warte eine Minute.');
    }
    if (res.statusCode == 413) {
      throw const DetectorNetError('Das Bild ist zu groß.');
    }
    if (res.statusCode != 200) {
      throw const DetectorNetError(
          'Die KI ist gerade ausgelastet. Bitte versuch es gleich noch '
          'einmal.');
    }
    try {
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      if (data is Map<String, dynamic>) return data;
    } catch (_) {/* below */}
    throw const DetectorNetError('Die Antwort des Servers war unlesbar.');
  }
}
