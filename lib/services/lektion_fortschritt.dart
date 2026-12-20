// Result of a lesson test: sent to the server, or kept on the phone and sent
// later when the server could not take it.

import 'dart:convert';

import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/api_config.dart';
import 'gamification_service.dart';
import 'upload_auth.dart';
import 'xp_retry_queue.dart';

class LektionSendung {
  const LektionSendung({required this.gespeichert, this.punkte = 0});

  /// The server has the result.
  final bool gespeichert;

  /// New points, 0 when the lesson was done before.
  final int punkte;
}

class LektionFortschritt {
  /// The parameters are only set in tests.
  LektionFortschritt({
    http.Client? client,
    Future<Map<String, String>> Function()? kopf,
    String Function()? nutzer,
  })  : _client = client ?? http.Client(),
        _kopf = kopf ?? identityHeaders,
        _nutzer = nutzer ?? _angemeldet;

  static final instance = LektionFortschritt();

  static const _schluessel = 'lektion_ergebnisse_offen_v1';

  /// Shown when a passed test could not be sent.
  static const hinweisOffen =
      'Bestanden, aber noch nicht gespeichert. Dein Ergebnis bleibt auf '
      'diesem Handy und wird beim nächsten Öffnen gesendet.';

  final http.Client _client;
  final Future<Map<String, String>> Function() _kopf;
  final String Function() _nutzer;
  bool _laeuft = false;

  static String _angemeldet() {
    try {
      return Supabase.instance.client.auth.currentUser?.id ?? '';
    } catch (_) {
      return '';
    }
  }

  /// Sends a result. A passed one that does not arrive is kept for
  /// [nachsenden].
  Future<LektionSendung> sende({
    required String welt,
    required String code,
    required int punktzahl,
    required bool bestanden,
  }) async {
    final eintrag = <String, dynamic>{
      'welt': welt,
      'code': code,
      'punktzahl': punktzahl,
      'bestanden': bestanden,
    };
    final antwort = await _post(eintrag);
    if (antwort != null && antwort.statusCode == 200) {
      return LektionSendung(
        gespeichert: true,
        punkte: bestanden ? await _gutschreiben(welt, code, antwort) : 0,
      );
    }
    if (bestanden) await _merke({...eintrag, 'nutzer': _nutzer()});
    return const LektionSendung(gespeichert: false);
  }

  /// Sends the kept results of this person. The server gives the points only
  /// once per lesson, so sending twice does no harm.
  Future<void> nachsenden() async {
    if (_laeuft) return;
    _laeuft = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final roh in [...?prefs.getStringList(_schluessel)]) {
        final e = jsonDecode(roh) as Map<String, dynamic>;
        final wem = '${e['nutzer'] ?? ''}';
        if (wem.isNotEmpty && wem != _nutzer()) continue;
        final antwort = await _post(e);
        if (antwort == null) break;
        // 400 and 404: the lesson does not exist any more.
        if (!const [200, 400, 404].contains(antwort.statusCode)) continue;
        await prefs.setStringList(
          _schluessel,
          [...?prefs.getStringList(_schluessel)]..remove(roh),
        );
        if (antwort.statusCode == 200) {
          await _gutschreiben('${e['welt']}', '${e['code']}', antwort);
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[LektionFortschritt] nachsenden: $e');
    } finally {
      _laeuft = false;
    }
  }

  /// Null when the server cannot be reached.
  Future<http.Response?> _post(Map<String, dynamic> e) async {
    try {
      final kopf = await _kopf();
      return await _client
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/${e['welt']}/progress'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              ...kopf,
            },
            body: jsonEncode({
              'user_id': _nutzer(),
              'module_code': e['code'],
              'test_score': e['punktzahl'],
              'test_passed': e['bestanden'],
              'completed': e['bestanden'],
            }),
          )
          .timeout(const Duration(seconds: 12));
    } catch (e) {
      if (kDebugMode) debugPrint('[LektionFortschritt] post: $e');
      return null;
    }
  }

  Future<void> _merke(Map<String, dynamic> eintrag) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final liste = [
        for (final roh in prefs.getStringList(_schluessel) ?? const <String>[])
          if (!_gleich(jsonDecode(roh) as Map<String, dynamic>, eintrag)) roh,
        jsonEncode(eintrag),
      ];
      await prefs.setStringList(_schluessel, liste);
    } catch (e) {
      if (kDebugMode) debugPrint('[LektionFortschritt] merke: $e');
    }
  }

  static bool _gleich(Map<String, dynamic> a, Map<String, dynamic> b) =>
      a['welt'] == b['welt'] &&
      a['code'] == b['code'] &&
      a['nutzer'] == b['nutzer'];

  /// Adds the points of the answer on the phone; the server has them already.
  Future<int> _gutschreiben(
      String welt, String code, http.Response antwort) async {
    var punkte = 0;
    try {
      final data = jsonDecode(antwort.body) as Map<String, dynamic>;
      if (data['already_completed'] == true) return 0;
      punkte = (data['xp_awarded'] as num?)?.toInt() ?? 0;
    } catch (_) {
      return 0;
    }
    if (punkte <= 0) return 0;
    final grund = '${welt}_module:$code';
    try {
      await GamificationService()
          .addXp(welt, punkte, reason: grund, syncServer: false);
    } catch (e) {
      if (kDebugMode) debugPrint('[LektionFortschritt] addXp: $e');
      await XpRetryQueue.enqueue(world: welt, xp: punkte, reason: grund);
    }
    return punkte;
  }
}
