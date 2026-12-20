// Symbol-Lexikon: live look-up through our worker
// (workers/src/routes/symbole.js) and the reader's own saved symbols, which
// stay on the phone.

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import 'mitnahme/mitnahme_signal.dart';
import 'welten_wissen_service.dart' show QuelleInfo, WissenNetError;

String _s(Object? v) => v == null ? '' : '$v';
List<String> _texte(Object? v) => [
      if (v is List)
        for (final e in v)
          if (_s(e).isNotEmpty) _s(e),
    ];

/// Free picture with author and licence.
class LiveBild {
  const LiveBild({
    required this.url,
    required this.seite,
    required this.urheber,
    required this.lizenz,
  });
  final String url;
  final String seite;
  final String urheber;
  final String lizenz;

  /// Drawings come as PNG, photos as JPEG.
  bool get foto => RegExp(r'\.jpe?g$', caseSensitive: false).hasMatch(url);

  static LiveBild? fromJson(Object? j) {
    if (j is! Map || _s(j['url']).isEmpty) return null;
    return LiveBild(
      url: _s(j['url']),
      seite: _s(j['seite']),
      urheber: _s(j['urheber']),
      lizenz: _s(j['lizenz']),
    );
  }
}

/// One hit of the live search.
class SymbolTreffer {
  const SymbolTreffer({
    required this.id,
    required this.name,
    this.kurz = '',
    this.verboten = false,
    this.bild,
  });

  /// Wikidata number, for example Q183534.
  final String id;
  final String name;
  final String kurz;

  /// Sign of a banned organisation, always without a picture.
  final bool verboten;
  final LiveBild? bild;

  static SymbolTreffer? fromJson(Object? j) {
    if (j is! Map || _s(j['id']).isEmpty || _s(j['name']).isEmpty) return null;
    return SymbolTreffer(
      id: _s(j['id']),
      name: _s(j['name']),
      kurz: _s(j['kurz']),
      verboten: j['verboten'] == true,
      bild: j['verboten'] == true ? null : LiveBild.fromJson(j['bild']),
    );
  }
}

class SymbolTrefferSeite {
  const SymbolTrefferSeite(this.treffer, {this.weiter = false});
  final List<SymbolTreffer> treffer;
  final bool weiter;
}

class SymbolLiveDetail {
  const SymbolLiveDetail({
    required this.id,
    required this.name,
    this.kurz = '',
    this.hinweis = '',
    this.text = '',
    this.weitere = const [],
    this.art = const [],
    this.kultur = const [],
    this.bedeutet = const [],
    this.teil = const [],
    this.bild,
    this.quellen = const [],
  });

  final String id;
  final String name;
  final String kurz;

  /// Legal note for banned signs, otherwise empty.
  final String hinweis;

  /// First paragraph of the German Wikipedia.
  final String text;
  final List<String> weitere;
  final List<String> art;
  final List<String> kultur;
  final List<String> bedeutet;
  final List<String> teil;
  final LiveBild? bild;
  final List<QuelleInfo> quellen;

  factory SymbolLiveDetail.fromJson(Map<String, dynamic> j) {
    final quellen = j['quellen'];
    return SymbolLiveDetail(
      id: _s(j['id']),
      name: _s(j['name']),
      kurz: _s(j['kurz']),
      hinweis: _s(j['hinweis']),
      text: _s(j['text']),
      weitere: _texte(j['weitere']),
      art: _texte(j['art']),
      kultur: _texte(j['kultur']),
      bedeutet: _texte(j['bedeutet']),
      teil: _texte(j['teil']),
      bild: j['verboten'] == true ? null : LiveBild.fromJson(j['bild']),
      quellen: [
        if (quellen is List)
          for (final q in quellen)
            if (QuelleInfo.fromJson(q) case final info?) info,
      ],
    );
  }
}

class SymboleService {
  SymboleService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  void dispose() => _client.close();

  Future<Map<String, dynamic>> _get(String path, Map<String, String> q) async {
    final http.Response res;
    try {
      res = await _client
          .get(Uri.parse('${ApiConfig.workerUrl}$path')
              .replace(queryParameters: q))
          .timeout(const Duration(seconds: 25));
    } catch (_) {
      throw const WissenNetError(
          'Keine Verbindung. Bitte prüf dein Internet und versuch es noch '
          'einmal.');
    }
    Object? data;
    try {
      data = jsonDecode(utf8.decode(res.bodyBytes));
    } catch (_) {
      data = null;
    }
    if (data is Map<String, dynamic>) {
      final error = data['error'];
      if (error is String && error.isNotEmpty) throw WissenNetError(error);
      if (res.statusCode == 200) return data;
    }
    throw const WissenNetError(
        'Die freie Quelle antwortet gerade nicht. Bitte versuch es gleich '
        'noch einmal.');
  }

  Future<SymbolTrefferSeite> suche(String q, {int seite = 1}) async {
    final d = await _get('/api/symbole/suche', {'q': q, 'seite': '$seite'});
    final list = d['treffer'];
    return SymbolTrefferSeite(
      [
        if (list is List)
          for (final t in list)
            if (SymbolTreffer.fromJson(t) case final hit?) hit,
      ],
      weiter: d['weiter'] == true,
    );
  }

  Future<SymbolLiveDetail> detail(String id) async =>
      SymbolLiveDetail.fromJson(await _get('/api/symbole/detail', {'id': id}));
}

/// Saved symbols. Own symbols are kept by id, live ones as "Q123|Name".
class SymbolMerkliste {
  static const key = 'symbole_gemerkt';

  static Future<List<String>> laden() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(key) ?? const [];
    } catch (_) {
      return const [];
    }
  }

  static String _id(String eintrag) => eintrag.split('|').first;

  static Future<bool> istGemerkt(String id) async =>
      (await laden()).any((e) => _id(e) == id);

  /// Saves or removes [id]; returns whether it is saved now.
  static Future<bool> umschalten(String id, {String name = ''}) async {
    final prefs = await SharedPreferences.getInstance();
    final list = [...prefs.getStringList(key) ?? const <String>[]];
    final war = list.length;
    list.removeWhere((e) => _id(e) == id);
    final neu = list.length == war;
    if (neu) {
      list.insert(0, name.isEmpty ? id : '$id|${name.replaceAll('|', ' ')}');
    }
    await prefs.setStringList(key, list);
    MitnahmeSignal.melde();
    return neu;
  }
}
