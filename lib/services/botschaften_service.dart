// Votes on the cases in "Versteckte Botschaften" (workers/src/routes/
// botschaften.js). Sent: the case, the answer and either the session token or
// a random number made for this area only. Stored on the server: a keyed hash
// per case. Sums come back only after the own vote.

import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import 'upload_auth.dart';

/// Answer ids of the worker with the words on screen.
const botschaftAntworten = {
  'absicht': 'Absicht',
  'zufall': 'Zufall',
  'nichts': 'Ich sehe nichts',
  'unklar': 'Weiß nicht',
};

class BotschaftStimmen {
  const BotschaftStimmen(
      {this.eigene, this.summen = const {}, this.gesamt = 0});

  /// Null until this person has voted; then there are no sums either.
  final String? eigene;
  final Map<String, int> summen;
  final int gesamt;

  factory BotschaftStimmen.fromJson(Map<String, dynamic> j) {
    final eigene = j['eigene'];
    if (eigene is! String || !botschaftAntworten.containsKey(eigene)) {
      return const BotschaftStimmen();
    }
    final raw = j['summen'];
    final summen = <String, int>{};
    for (final id in botschaftAntworten.keys) {
      final v = raw is Map ? raw[id] : null;
      summen[id] = v is num && v > 0 ? v.toInt() : 0;
    }
    return BotschaftStimmen(
      eigene: eigene,
      summen: summen,
      gesamt: summen.values.fold(0, (a, b) => a + b),
    );
  }
}

/// A failure the reader can understand.
class BotschaftFehler implements Exception {
  const BotschaftFehler(this.message);
  final String message;
  @override
  String toString() => message;
}

class BotschaftenService {
  BotschaftenService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _prefsKey = 'wb.botschaften.gast';
  static const _path = '/api/botschaften/stimmen';

  static Future<String>? _guest;

  /// Random number for this area, not used anywhere else in the app.
  static Future<String> _guestId() => _guest ??= () async {
        try {
          final prefs = await SharedPreferences.getInstance();
          final old = prefs.getString(_prefsKey);
          if (old != null && RegExp(r'^[a-z0-9]{32}$').hasMatch(old)) {
            return old;
          }
          const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
          final random = Random.secure();
          final id = [
            for (var i = 0; i < 32; i++) chars[random.nextInt(chars.length)],
          ].join();
          await prefs.setString(_prefsKey, id);
          return id;
        } catch (_) {
          _guest = null;
          rethrow;
        }
      }();

  Future<BotschaftStimmen> laden(String fall) async {
    final uri = Uri.parse('${ApiConfig.workerUrl}$_path')
        .replace(queryParameters: {'fall': fall});
    return _read((headers) => _client.get(uri, headers: headers));
  }

  Future<BotschaftStimmen> abstimmen(String fall, String antwort) async {
    final uri = Uri.parse('${ApiConfig.workerUrl}$_path');
    final result = await _read((headers) => _client.post(
          uri,
          headers: {...headers, 'Content-Type': 'application/json'},
          body: jsonEncode({'fall': fall, 'antwort': antwort}),
        ));
    if (result.eigene == null) {
      throw const BotschaftFehler(
          'Deine Stimme wurde nicht gespeichert. Bitte versuch es noch einmal.');
    }
    return result;
  }

  Future<BotschaftStimmen> _read(
      Future<http.Response> Function(Map<String, String>) send) async {
    final http.Response res;
    try {
      final headers = {
        ...uploadAuthHeaders(),
        'X-Device-ID': await _guestId(),
      };
      res = await send(headers).timeout(const Duration(seconds: 15));
    } catch (_) {
      throw const BotschaftFehler(
          'Keine Verbindung. Lesen geht auch ohne Netz, zum Abstimmen brauchst '
          'du Internet.');
    }
    Object? body;
    try {
      body = jsonDecode(utf8.decode(res.bodyBytes));
    } catch (_) {
      body = null;
    }
    if (res.statusCode == 200 && body is Map) {
      return BotschaftStimmen.fromJson(Map<String, dynamic>.from(body));
    }
    final error = body is Map ? body['error'] : null;
    throw BotschaftFehler(error is String && error.isNotEmpty
        ? error
        : 'Die Abstimmung ist gerade nicht erreichbar. Bitte versuch es später '
            'noch einmal.');
  }
}
