// The AI archivist: explains a scanned page in plain German.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class ArchivarAntwort {
  const ArchivarAntwort(this.text, {this.fehler = false});
  final String text;
  final bool fehler;
}

class ArchivarService {
  ArchivarService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  static const _busy =
      'Der Archivar ist gerade nicht erreichbar. Versuche es gleich noch einmal.';

  /// Explains the page at [bild] of the work [titel].
  Future<ArchivarAntwort> seite({
    required String bild,
    required String titel,
    required int seite,
    String frage = '',
  }) async {
    try {
      final res = await _client
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/archivar/seite'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'bild': bild,
              'titel': titel,
              'seite': seite,
              if (frage.isNotEmpty) 'frage': frage,
            }),
          )
          .timeout(const Duration(seconds: 60));
      final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map;
      final text = '${data['text'] ?? ''}'.trim();
      if (text.isNotEmpty) return ArchivarAntwort(text);
      final error = '${data['error'] ?? ''}'.trim();
      return ArchivarAntwort(error.isEmpty ? _busy : error, fehler: true);
    } catch (_) {
      return const ArchivarAntwort(_busy, fehler: true);
    }
  }
}
