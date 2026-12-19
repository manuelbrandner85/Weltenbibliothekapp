// Reading companion for complete books: one page in simple words with the
// hard words explained (worker route POST /api/lesen/stelle, AI, limited per
// IP). Nothing of it is stored on the server.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/api_config.dart';

class SchweresWort {
  const SchweresWort(this.wort, this.bedeutung);
  final String wort;
  final String bedeutung;
}

class StelleErklaert {
  const StelleErklaert(this.einfach, this.worte);
  final String einfach;
  final List<SchweresWort> worte;

  static StelleErklaert? aus(Object? j) {
    if (j is! Map) return null;
    final einfach = '${j['einfach'] ?? ''}'.trim();
    if (einfach.isEmpty) return null;
    return StelleErklaert(einfach, [
      for (final w in (j['worte'] as List? ?? const []).whereType<Map>())
        if ('${w['wort'] ?? ''}'.trim().isNotEmpty)
          SchweresWort('${w['wort']}'.trim(), '${w['bedeutung'] ?? ''}'.trim()),
    ]);
  }
}

class LeseHilfeFehler implements Exception {
  const LeseHilfeFehler(this.text);
  final String text;
  @override
  String toString() => text;
}

/// The part of a page that goes to the AI: whole sentences, at most [max]
/// characters.
String stelleFuerKi(String text, {int max = 2800}) {
  final t = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (t.length <= max) return t;
  final cut = t.substring(0, max);
  final ende = cut.lastIndexOf(RegExp(r'[.!?]\s'));
  return ende > max ~/ 2 ? cut.substring(0, ende + 1) : cut;
}

class LeseHilfe {
  LeseHilfe({http.Client? client, String? basis})
      : _client = client ?? http.Client(),
        _basis = basis ?? ApiConfig.workerUrl;

  static final LeseHilfe instance = LeseHilfe();

  final http.Client _client;
  final String _basis;

  Future<StelleErklaert> erklaere(String text, {String titel = ''}) async {
    final stelle = stelleFuerKi(text);
    if (stelle.length < 40) {
      throw const LeseHilfeFehler(
          'Auf dieser Seite steht zu wenig zum Erklären.');
    }
    http.Response res;
    try {
      res = await _client
          .post(Uri.parse('$_basis/api/lesen/stelle'),
              headers: const {'Content-Type': 'application/json'},
              body: jsonEncode({'titel': titel, 'text': stelle}))
          .timeout(const Duration(seconds: 45));
    } catch (_) {
      throw const LeseHilfeFehler(
          'Keine Verbindung. Bitte prüfe dein Internet und versuche es noch einmal.');
    }
    Object? j;
    try {
      j = jsonDecode(utf8.decode(res.bodyBytes));
    } catch (_) {
      j = null;
    }
    if (res.statusCode == 429) {
      throw const LeseHilfeFehler(
          'Gerade zu viele Anfragen. Bitte warte eine Minute.');
    }
    if (res.statusCode != 200) {
      final msg = j is Map ? '${j['error'] ?? ''}' : '';
      throw LeseHilfeFehler(msg.isNotEmpty
          ? msg
          : 'Die Erklärung klappt gerade nicht. Bitte gleich noch einmal versuchen.');
    }
    final e = StelleErklaert.aus(j);
    if (e == null) {
      throw const LeseHilfeFehler(
          'Die Erklärung klappt gerade nicht. Bitte gleich noch einmal versuchen.');
    }
    return e;
  }
}
