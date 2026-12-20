import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'cloudflare_api_service.dart';
import 'upload_auth.dart';

/// A chat message the server sends later.
class GeplanteNachricht {
  const GeplanteNachricht(this.id, this.text, this.um);

  factory GeplanteNachricht.fromJson(Map<String, dynamic> j) =>
      GeplanteNachricht(
        '${j['id']}',
        '${j['message'] ?? ''}',
        DateTime.tryParse('${j['send_at']}')?.toLocal() ?? DateTime.now(),
      );

  final String id;
  final String text;
  final DateTime um;
}

/// Plans chat messages on the server, so they go out even when the app is
/// closed. Every method throws a [ChatSendRefused] with a German reason.
class GeplanteNachrichten {
  GeplanteNachrichten._();

  static Uri _url(String rest) =>
      Uri.parse('${ApiConfig.workerUrl}/api/chat/$rest');

  static Future<Map<String, dynamic>> _frage(
      Future<http.Response> Function(Map<String, String>) ruf) async {
    const weg = 'Der Chat ist gerade nicht erreichbar. Versuche es gleich '
        'noch einmal.';
    final http.Response r;
    try {
      r = await ruf({
        'Content-Type': 'application/json',
        ...await identityHeaders(),
      }).timeout(const Duration(seconds: 15));
    } catch (_) {
      throw const ChatSendRefused(weg, 0);
    }
    Object? d;
    try {
      d = jsonDecode(utf8.decode(r.bodyBytes));
    } catch (_) {}
    final m = d is Map<String, dynamic> ? d : const <String, dynamic>{};
    if (r.statusCode != 200) {
      throw ChatSendRefused(
          m['error'] is String ? m['error'] as String : weg, r.statusCode);
    }
    return m;
  }

  static Future<List<GeplanteNachricht>> liste(String raum) async {
    final d = await _frage((h) => http.get(
        _url('scheduled?roomId=${Uri.encodeQueryComponent(raum)}'),
        headers: h));
    return [
      for (final j in (d['planned'] as List? ?? const []))
        if (j is Map<String, dynamic>) GeplanteNachricht.fromJson(j),
    ];
  }

  static Future<void> plane({
    required String raum,
    required String welt,
    required String name,
    required String text,
    required DateTime um,
    String? avatarEmoji,
    String? avatarUrl,
  }) =>
      _frage((h) => http.post(_url('messages'),
          headers: h,
          body: jsonEncode({
            'roomId': raum,
            'realm': welt,
            'username': name,
            'message': text,
            'sendAt': um.toUtc().toIso8601String(),
            if (avatarEmoji != null) 'avatarEmoji': avatarEmoji,
            if (avatarUrl != null) 'avatarUrl': avatarUrl,
          })));

  static Future<void> loesche(String id) =>
      _frage((h) => http.delete(_url('scheduled/$id'), headers: h));
}
