// Talks to the two Tresor helpers of the worker: German for the passages of
// an archive page, and answers from the files alone.

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../data/tresor/tresor_archiv.dart';
import 'tresor_service.dart';
import 'upload_auth.dart';

/// One file an answer rests on.
class TresorBelegstelle {
  const TresorBelegstelle(this.nr, this.id, this.titel);
  final int nr;
  final String id;
  final String titel;
}

class TresorAntwort {
  const TresorAntwort(this.text, this.quellen);
  final String text;
  final List<TresorBelegstelle> quellen;

  factory TresorAntwort.aus(Object? v) {
    final m = v is Map ? v : const {};
    final q = m['quellen'];
    return TresorAntwort('${m['antwort'] ?? ''}'.trim(), [
      if (q is List)
        for (final e in q.whereType<Map>())
          TresorBelegstelle(
              (e['nr'] as num?)?.toInt() ?? 0, '${e['id']}', '${e['titel']}'),
    ]);
  }
}

class TresorArchivService {
  TresorArchivService(
      {http.Client? client, Future<Map<String, String>> Function()? kopf})
      : _client = client ?? http.Client(),
        _kopf = kopf ?? identityHeaders;

  final http.Client _client;
  final Future<Map<String, String>> Function() _kopf;
  final _merk = <String, String>{};

  Future<Map> _post(String pfad, Map body, Duration frist) async {
    final http.Response res;
    final Object? antwort;
    try {
      res = await _client
          .post(Uri.parse('${ApiConfig.workerUrl}$pfad'),
              headers: {'Content-Type': 'application/json', ...await _kopf()},
              body: jsonEncode(body))
          .timeout(frist);
      antwort = jsonDecode(utf8.decode(res.bodyBytes));
    } catch (_) {
      throw const TresorFehler(
          'Keine Verbindung zum Tresor. Bitte prüfe dein Internet.');
    }
    if (res.statusCode == 200 && antwort is Map) return antwort;
    final text = antwort is Map ? '${antwort['error'] ?? ''}' : '';
    throw TresorFehler(
        text.isEmpty ? 'Das hat gerade nicht geklappt.' : text);
  }

  /// German for each passage, null where none could be made. Long passages
  /// are cut at sentence ends and put together again.
  Future<List<String?>> uebersetzen(List<String> texte) async {
    final teile = {for (final t in texte) t: tresorTeileText(t)};
    final offen = {
      for (final l in teile.values)
        for (final s in l)
          if (!_merk.containsKey(s)) s,
    }.toList();
    TresorFehler? fehler;
    for (final g in tresorGruppiere(offen)) {
      try {
        final m = await _post('/api/tresor/uebersetzen', {'texte': g},
            const Duration(seconds: 45));
        final de = m['deutsch'];
        if (de is! List) continue;
        for (var i = 0; i < g.length && i < de.length; i++) {
          final d = de[i];
          if (d is String && d.isNotEmpty) _merk[g[i]] = d;
        }
      } on TresorFehler catch (e) {
        fehler = e;
        break;
      }
    }
    final aus = [
      for (final t in texte)
        teile[t]!.isNotEmpty && teile[t]!.every(_merk.containsKey)
            ? teile[t]!.map((s) => _merk[s]!).join(' ')
            : null,
    ];
    if (fehler != null && aus.every((t) => t == null)) throw fehler;
    return aus;
  }

  /// An answer from the files of the Tresor alone.
  Future<TresorAntwort> fragen(String frage) async => TresorAntwort.aus(
      await _post('/api/tresor/frage', {'frage': frage.trim()},
          const Duration(seconds: 50)));

  void schliessen() => _client.close();
}
