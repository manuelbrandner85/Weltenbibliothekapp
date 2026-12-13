// Free mode of the negotiation simulator: an AI plays the other side through
// our worker (workers/src/routes/vorhang_verhandlung.js). Only called when the
// reader sends a sentence; nothing is stored.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../data/vorhang/verhandlungen.dart';

/// Longest sentence the reader can send.
const maxVerhandlungText = 400;

/// A failure the reader can understand.
class VerhandlungNetError implements Exception {
  const VerhandlungNetError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// One line in the free conversation.
class VerhandlungZeile {
  const VerhandlungZeile({required this.vonDir, required this.text});
  final bool vonDir;
  final String text;

  Map<String, dynamic> toJson() => {
        'von': vonDir ? 'du' : 'gegenueber',
        'text': text,
      };
}

/// Answer of the AI side.
class VerhandlungAntwort {
  const VerhandlungAntwort({
    required this.antwort,
    this.angebot,
    this.taktikErkannt,
  });

  final String antwort;
  final int? angebot;

  /// Move id (ZugArt name) the AI saw in your sentence, or null.
  final String? taktikErkannt;

  static VerhandlungAntwort? ausJson(Map<String, dynamic> data) {
    final text = (data['antwort'] as String? ?? '').trim();
    if (text.isEmpty) return null;
    final a = data['angebot'];
    final t = data['taktik_erkannt'];
    return VerhandlungAntwort(
      antwort: text,
      angebot: a is num && a.isFinite ? a.round() : null,
      taktikErkannt: t is String && t.isNotEmpty ? t : null,
    );
  }
}

class VerhandlungAiService {
  VerhandlungAiService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  Future<VerhandlungAntwort> antworte(
    Verhandlung v,
    int angebot,
    List<VerhandlungZeile> verlauf,
    String text,
  ) async {
    final body = {
      'szenario': {
        'titel': v.titel,
        'rolle': v.rolle,
        'gegenueber': v.gegenueber,
        'taktik': v.taktik,
        'einheit': v.einheit,
        'du_willst_mehr': v.duWillstMehr,
        'angebot': angebot,
        'grenze_gegenueber': v.gegenGrenze,
      },
      'verlauf': [
        for (final z in verlauf.length > 12
            ? verlauf.sublist(verlauf.length - 12)
            : verlauf)
          z.toJson(),
      ],
      'text': text.length > maxVerhandlungText
          ? text.substring(0, maxVerhandlungText)
          : text,
    };
    final http.Response res;
    try {
      res = await _client
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/vorhang/verhandlung'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 60));
    } catch (_) {
      throw const VerhandlungNetError(
        'Keine Verbindung zum Server. Die Übungen ohne KI funktionieren '
        'trotzdem.',
      );
    }
    if (res.statusCode == 429) {
      throw const VerhandlungNetError(
        'Zu viele Nachrichten in kurzer Zeit. Bitte warte eine Minute.',
      );
    }
    if (res.statusCode == 413 || res.statusCode == 400) {
      throw const VerhandlungNetError(
        'Die Nachricht ist zu lang oder leer. Bitte kürzer schreiben.',
      );
    }
    if (res.statusCode != 200) {
      throw const VerhandlungNetError(
        'Die KI ist gerade ausgelastet. Bitte versuch es gleich noch '
        'einmal.',
      );
    }
    try {
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      if (data is Map<String, dynamic>) {
        final a = VerhandlungAntwort.ausJson(data);
        if (a != null) return a;
      }
    } catch (_) {
      /* below */
    }
    throw const VerhandlungNetError('Die Antwort des Servers war unlesbar.');
  }
}
