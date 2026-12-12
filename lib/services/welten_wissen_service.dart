// Knowledge of the four worlds from free, open sources, through our worker
// (workers/src/routes/welten_wissen.js). Every item carries its origin and a
// proof level. Nothing personal is sent except where a screen says so.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// How well something is backed.
enum Beleg { belegt, berichtet, umstritten, offen }

Beleg belegAus(Object? v) {
  switch ('$v') {
    case 'belegt':
      return Beleg.belegt;
    case 'umstritten':
      return Beleg.umstritten;
    case 'offen':
      return Beleg.offen;
    default:
      return Beleg.berichtet;
  }
}

/// A failure the reader can understand.
class WissenNetError implements Exception {
  const WissenNetError(this.message);
  final String message;
  @override
  String toString() => message;
}

String _s(Object? v) => v == null ? '' : '$v';
int? _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
List<Map<String, dynamic>> _list(Object? v) => [
      if (v is List)
        for (final e in v)
          if (e is Map) Map<String, dynamic>.from(e),
    ];

/// Year with "v. Chr." for negative years.
String jahrText(int y) => y < 0 ? '${-y} v. Chr.' : '$y';

class QuelleInfo {
  const QuelleInfo(this.name, this.url, {this.lizenz = ''});
  final String name;
  final String url;
  final String lizenz;

  static QuelleInfo? fromJson(Object? j) {
    if (j is! Map) return null;
    return QuelleInfo(_s(j['name']), _s(j['url']), lizenz: _s(j['lizenz']));
  }
}

/// One dated point on a line of origin.
class LinienPunkt {
  const LinienPunkt({
    required this.jahr,
    required this.text,
    required this.quelle,
    required this.url,
    this.beleg = Beleg.berichtet,
  });
  final int jahr;
  final String text;
  final String quelle;
  final String url;
  final Beleg beleg;

  String get label => jahrText(jahr);

  factory LinienPunkt.fromJson(Map<String, dynamic> j) => LinienPunkt(
        jahr: _i(j['jahr']) ?? 0,
        text: _s(j['text']),
        quelle: _s(j['quelle']),
        url: _s(j['url']),
        beleg: belegAus(j['beleg']),
      );
}

class WissenBild {
  const WissenBild({
    required this.titel,
    required this.bild,
    required this.url,
    required this.lizenz,
    this.urheber = '',
    this.beschreibung = '',
    this.jahr,
  });
  final String titel;
  final String bild;
  final String url;
  final String lizenz;
  final String urheber;
  final String beschreibung;
  final int? jahr;

  factory WissenBild.fromJson(Map<String, dynamic> j) => WissenBild(
        titel: _s(j['titel']),
        bild: _s(j['bild']),
        url: _s(j['url']),
        lizenz: _s(j['lizenz']),
        urheber: _s(j['urheber']),
        beschreibung: _s(j['beschreibung']),
        jahr: _i(j['jahr']),
      );
}

class SymbolUrsprung {
  const SymbolUrsprung({
    required this.name,
    required this.gefunden,
    this.beschreibung = '',
    this.kurz = '',
    this.wikidata,
    this.wikipedia,
    this.linie = const [],
    this.bilder = const [],
  });
  final String name;
  final bool gefunden;
  final String beschreibung;
  final String kurz;
  final String? wikidata;
  final String? wikipedia;
  final List<LinienPunkt> linie;
  final List<WissenBild> bilder;

  factory SymbolUrsprung.fromJson(Map<String, dynamic> j) => SymbolUrsprung(
        name: _s(j['name']),
        gefunden: j['gefunden'] == true,
        beschreibung: _s(j['beschreibung']),
        kurz: _s(j['kurz']),
        wikidata: j['wikidata'] as String?,
        wikipedia: j['wikipedia'] as String?,
        linie: _list(j['linie']).map(LinienPunkt.fromJson).toList(),
        bilder: _list(j['bilder']).map(WissenBild.fromJson).toList(),
      );
}

/// One step back in the history of a word.
class WortSchritt {
  const WortSchritt({
    required this.sprache,
    required this.wort,
    this.erklaerung = '',
    this.bedeutung = '',
    this.quelle = '',
    this.url = '',
    this.beleg = Beleg.berichtet,
  });
  final String sprache;
  final String wort;
  final String erklaerung;
  final String bedeutung;
  final String quelle;
  final String url;
  final Beleg beleg;

  factory WortSchritt.fromJson(Map<String, dynamic> j) => WortSchritt(
        sprache: _s(j['sprache']),
        wort: _s(j['wort']),
        erklaerung: _s(j['erklaerung']),
        bedeutung: _s(j['bedeutung']),
        quelle: _s(j['quelle']),
        url: _s(j['url']),
        beleg: belegAus(j['beleg']),
      );
}

class WortLinie {
  const WortLinie({
    required this.wort,
    required this.gefunden,
    this.linie = const [],
    this.wasIstDas,
    this.wasIstDasUrl,
    this.aeltester,
  });
  final String wort;
  final bool gefunden;
  final List<WortSchritt> linie;
  final String? wasIstDas;
  final String? wasIstDasUrl;
  final LinienPunkt? aeltester;

  factory WortLinie.fromJson(Map<String, dynamic> j) {
    final w = j['wasIstDas'];
    final a = j['aeltesterBeleg'];
    return WortLinie(
      wort: _s(j['wort']),
      gefunden: j['gefunden'] == true,
      linie: _list(j['linie']).map(WortSchritt.fromJson).toList(),
      wasIstDas: w is Map ? _s(w['text']) : null,
      wasIstDasUrl: w is Map ? _s(w['url']) : null,
      aeltester:
          a is Map ? LinienPunkt.fromJson(Map<String, dynamic>.from(a)) : null,
    );
  }
}

class AltTextInfo {
  const AltTextInfo({
    required this.id,
    required this.titel,
    required this.stelle,
    required this.sprache,
    required this.sprachName,
    required this.kultur,
  });
  final String id;
  final String titel;
  final String stelle;

  /// he, grc, la or sa.
  final String sprache;
  final String sprachName;
  final String kultur;

  bool get rechtsNachLinks => sprache == 'he';

  factory AltTextInfo.fromJson(Map<String, dynamic> j) => AltTextInfo(
        id: _s(j['id']),
        titel: _s(j['titel']),
        stelle: _s(j['stelle']),
        sprache: _s(j['sprache']),
        sprachName: _s(j['sprachName']),
        kultur: _s(j['kultur']),
      );
}

class AltText {
  const AltText({
    required this.info,
    required this.original,
    required this.uebersetzung,
    required this.uebersetzungSprache,
    this.deutschMaschinell,
    this.quelleOriginal,
    this.quelleUebersetzung,
  });
  final AltTextInfo info;
  final List<String> original;
  final List<String> uebersetzung;

  /// de or en.
  final String uebersetzungSprache;
  final String? deutschMaschinell;
  final QuelleInfo? quelleOriginal;
  final QuelleInfo? quelleUebersetzung;

  factory AltText.fromJson(Map<String, dynamic> j) => AltText(
        info: AltTextInfo.fromJson(j),
        original: [for (final l in (j['original'] as List? ?? const [])) '$l'],
        uebersetzung: [
          for (final l in (j['uebersetzung'] as List? ?? const [])) '$l'
        ],
        uebersetzungSprache: _s(j['uebersetzungSprache']),
        deutschMaschinell: j['deutschMaschinell'] as String?,
        quelleOriginal: QuelleInfo.fromJson(j['quelleOriginal']),
        quelleUebersetzung: QuelleInfo.fromJson(j['quelleUebersetzung']),
      );
}

class WortEintrag {
  const WortEintrag(this.art, this.bedeutung, {this.deutsch});
  final String art;
  final String bedeutung;
  final String? deutsch;
}

class WortErklaerung {
  const WortErklaerung({
    required this.wort,
    required this.eintraege,
    required this.quelle,
    required this.url,
  });
  final String wort;
  final List<WortEintrag> eintraege;
  final String quelle;
  final String url;

  factory WortErklaerung.fromJson(Map<String, dynamic> j) => WortErklaerung(
        wort: _s(j['wort']),
        eintraege: [
          for (final e in _list(j['eintraege']))
            WortEintrag(_s(e['art']), _s(e['bedeutung']),
                deutsch: e['deutsch'] as String?),
        ],
        quelle: _s(j['quelle']),
        url: _s(j['url']),
      );
}

class NaturWetter {
  const NaturWetter({
    required this.wetter,
    this.temperatur,
    this.wolken,
    this.wind,
    this.feuchte,
    this.tag = true,
    this.aufgang,
    this.untergang,
  });
  final String wetter;
  final double? temperatur;
  final int? wolken;
  final double? wind;
  final int? feuchte;
  final bool tag;
  final String? aufgang;
  final String? untergang;

  static NaturWetter? fromJson(Object? j) {
    if (j is! Map) return null;
    double? d(Object? v) => v is num ? v.toDouble() : null;
    return NaturWetter(
      wetter: _s(j['wetter']),
      temperatur: d(j['temperatur']),
      wolken: _i(j['wolken']),
      wind: d(j['wind']),
      feuchte: _i(j['feuchte']),
      tag: j['tag'] == true,
      aufgang: j['aufgang'] as String?,
      untergang: j['untergang'] as String?,
    );
  }
}

class ArtFund {
  const ArtFund({
    required this.name,
    required this.wiss,
    required this.datum,
    required this.url,
    this.bild,
    this.bildLizenz,
    this.beleg = Beleg.belegt,
  });
  final String name;
  final String wiss;
  final String datum;
  final String url;
  final String? bild;
  final String? bildLizenz;
  final Beleg beleg;

  factory ArtFund.fromJson(Map<String, dynamic> j) => ArtFund(
        name: _s(j['name']),
        wiss: _s(j['wiss']),
        datum: _s(j['datum']),
        url: _s(j['url']),
        bild: j['bild'] as String?,
        bildLizenz: j['bildLizenz'] as String?,
        beleg: belegAus(j['beleg']),
      );
}

class NaturLive {
  const NaturLive({
    this.wetter,
    this.arten = const [],
    this.gbifFunde,
    this.gbifArten,
    this.gbifUrl,
    this.fehler = false,
  });
  final NaturWetter? wetter;
  final List<ArtFund> arten;
  final int? gbifFunde;
  final int? gbifArten;
  final String? gbifUrl;
  final bool fehler;

  factory NaturLive.fromJson(Map<String, dynamic> j) {
    final g = j['gbif'];
    return NaturLive(
      wetter: NaturWetter.fromJson(j['wetter']),
      arten: _list(j['arten']).map(ArtFund.fromJson).toList(),
      gbifFunde: g is Map ? _i(g['funde']) : null,
      gbifArten: g is Map ? _i(g['arten']) : null,
      gbifUrl: g is Map ? g['url'] as String? : null,
      fehler: j['fehler'] == true,
    );
  }
}

class OrtArtikel {
  const OrtArtikel(this.titel, this.entfernung, this.url);
  final String titel;
  final int entfernung;
  final String url;
}

class OrtEreignis {
  const OrtEreignis({
    required this.jahr,
    required this.titel,
    required this.url,
    this.beschreibung = '',
    this.entstanden = false,
    this.quelle = '',
  });
  final int jahr;
  final String titel;
  final String beschreibung;

  /// Founded or built then, not something that happened.
  final bool entstanden;
  final String url;
  final String quelle;

  factory OrtEreignis.fromJson(Map<String, dynamic> j) => OrtEreignis(
        jahr: _i(j['jahr']) ?? 0,
        titel: _s(j['titel']),
        beschreibung: _s(j['beschreibung']),
        entstanden: j['art'] == 'entstanden',
        url: _s(j['url']),
        quelle: _s(j['quelle']),
      );
}

class OrtWissen {
  const OrtWissen({
    this.artikel = const [],
    this.ereignisse = const [],
    this.fehler = false,
  });
  final List<OrtArtikel> artikel;
  final List<OrtEreignis> ereignisse;
  final bool fehler;

  factory OrtWissen.fromJson(Map<String, dynamic> j) => OrtWissen(
        artikel: [
          for (final a in _list(j['artikel']))
            OrtArtikel(_s(a['titel']), _i(a['entfernung']) ?? 0, _s(a['url'])),
        ],
        ereignisse: _list(j['ereignisse']).map(OrtEreignis.fromJson).toList(),
        fehler: j['fehler'] == true,
      );
}

class LehreBeispiel {
  const LehreBeispiel({
    required this.titel,
    required this.was,
    required this.bezug,
    required this.quelle,
    required this.url,
    this.jahr,
    this.gegenwart = false,
    this.beleg = Beleg.berichtet,
  });
  final String titel;
  final int? jahr;
  final bool gegenwart;
  final String was;
  final String bezug;
  final String quelle;
  final String url;
  final Beleg beleg;

  factory LehreBeispiel.fromJson(Map<String, dynamic> j) => LehreBeispiel(
        titel: _s(j['titel']),
        jahr: _i(j['jahr']),
        gegenwart: j['zeit'] == 'Gegenwart',
        was: _s(j['was']),
        bezug: _s(j['bezug']),
        quelle: _s(j['quelle']),
        url: _s(j['url']),
        beleg: belegAus(j['beleg']),
      );
}

class QuelleTechnik {
  const QuelleTechnik(this.id, this.name, this.anzahl, this.anteil);
  final String id;
  final String name;
  final int anzahl;

  /// Share of the checked texts, 0 to 100.
  final int anteil;
}

class QuellenMuster {
  const QuellenMuster({
    required this.quelle,
    required this.genug,
    required this.texte,
    this.mindestens = 3,
    this.art = 'sonstiges',
    this.techniken = const [],
  });
  final String quelle;
  final bool genug;
  final int texte;
  final int mindestens;
  final String art;
  final List<QuelleTechnik> techniken;

  factory QuellenMuster.fromJson(Map<String, dynamic> j) => QuellenMuster(
        quelle: _s(j['quelle']),
        genug: j['genug'] == true,
        texte: _i(j['texte']) ?? 0,
        mindestens: _i(j['mindestens']) ?? 3,
        art: _s(j['art']).isEmpty ? 'sonstiges' : _s(j['art']),
        techniken: [
          for (final t in _list(j['techniken']))
            QuelleTechnik(_s(t['id']), _s(t['name']), _i(t['anzahl']) ?? 0,
                _i(t['anteil']) ?? 0),
        ],
      );
}

class QuelleGezaehlt {
  const QuelleGezaehlt(
      {required this.name, required this.schonGezaehlt, required this.frei});
  final String name;

  /// This reader had already counted for the source.
  final bool schonGezaehlt;

  /// On the fixed list of media and parties; others wait for an admin.
  final bool frei;
}

class QuelleKurz {
  const QuelleKurz(this.quelle, this.art, this.texte, {this.key = ''});
  final String quelle;
  final String art;
  final int texte;

  /// Source key, only in the admin review list.
  final String key;
}

class GoetterAntwort {
  const GoetterAntwort({
    required this.antwort,
    required this.typ,
    this.vorschlaege = const [],
    this.quelleName,
    this.quelleUrl,
  });
  final String antwort;

  /// allgemein, persoenlich, uebung or krise.
  final String typ;

  /// Spirit tools the reader can open to fill missing data.
  final List<String> vorschlaege;
  final String? quelleName;
  final String? quelleUrl;

  factory GoetterAntwort.fromJson(Map<String, dynamic> j) {
    final q = j['quelle'];
    return GoetterAntwort(
      antwort: _s(j['antwort']),
      typ: _s(j['typ']),
      vorschlaege: [
        for (final v in (j['vorschlaege'] as List? ?? const [])) '$v'
      ],
      quelleName: q is Map ? _s(q['name']) : null,
      quelleUrl: q is Map ? _s(q['url']) : null,
    );
  }
}

class WeltenWissenService {
  WeltenWissenService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  Uri _uri(String path, [Map<String, String>? q]) =>
      Uri.parse('${ApiConfig.workerUrl}$path').replace(queryParameters: q);

  Map<String, dynamic> _decode(http.Response res) {
    if (res.statusCode == 429) {
      throw const WissenNetError(
          'Zu viele Anfragen in kurzer Zeit. Bitte warte eine Minute.');
    }
    Object? data;
    try {
      data = jsonDecode(utf8.decode(res.bodyBytes));
    } catch (_) {
      data = null;
    }
    if (res.statusCode != 200) {
      final msg = data is Map ? data['error'] : null;
      throw WissenNetError(msg is String && msg.isNotEmpty
          ? msg
          : 'Die freie Quelle antwortet gerade nicht. Bitte versuch es '
              'gleich noch einmal.');
    }
    if (data is Map<String, dynamic>) return data;
    throw const WissenNetError('Die Antwort des Servers war unlesbar.');
  }

  Future<Map<String, dynamic>> _get(String path, Map<String, String> q,
      {int seconds = 40}) async {
    final http.Response res;
    try {
      res =
          await _client.get(_uri(path, q)).timeout(Duration(seconds: seconds));
    } catch (_) {
      throw const WissenNetError(
          'Keine Verbindung. Bitte prüf dein Internet und versuch es noch '
          'einmal.');
    }
    return _decode(res);
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body,
      {Map<String, String> headers = const {}}) async {
    final http.Response res;
    try {
      res = await _client
          .post(_uri(path),
              headers: {'Content-Type': 'application/json', ...headers},
              body: jsonEncode(body))
          .timeout(const Duration(seconds: 45));
    } catch (_) {
      throw const WissenNetError(
          'Keine Verbindung. Bitte prüf dein Internet und versuch es noch '
          'einmal.');
    }
    return _decode(res);
  }

  Future<SymbolUrsprung> symbol(String q) async =>
      SymbolUrsprung.fromJson(await _get('/api/welten/symbol', {'q': q}));

  Future<WortLinie> wortLinie(String q) async =>
      WortLinie.fromJson(await _get('/api/welten/wortlinie', {'q': q}));

  Future<List<AltTextInfo>> texte() async {
    final d = await _get('/api/welten/texte', const {});
    return _list(d['texte']).map(AltTextInfo.fromJson).toList();
  }

  Future<AltText> text(String id) async =>
      AltText.fromJson(await _get('/api/welten/text', {'id': id}, seconds: 60));

  Future<WortErklaerung> wort(String w, String sprache) async =>
      WortErklaerung.fromJson(
          await _get('/api/welten/wort', {'w': w, 'lang': sprache}));

  Future<NaturLive> natur(double lat, double lng) async =>
      // Rounded to about a kilometre: enough for weather and sightings.
      NaturLive.fromJson(await _get('/api/welten/natur', {
        'lat': lat.toStringAsFixed(2),
        'lng': lng.toStringAsFixed(2),
      }));

  Future<OrtWissen> ort(double lat, double lng, {int km = 8}) async =>
      OrtWissen.fromJson(await _get('/api/welten/ort', {
        'lat': lat.toStringAsFixed(4),
        'lng': lng.toStringAsFixed(4),
        'km': '$km',
      }));

  Future<List<WissenBild>> alteKarten(String name) async {
    final d = await _get('/api/welten/karten', {'name': name});
    return _list(d['karten']).map(WissenBild.fromJson).toList();
  }

  Future<List<LehreBeispiel>> lehreBeispiele(String titel, String kern) async {
    final d = await _get(
        '/api/welten/lehre-beispiele', {'titel': titel, 'kern': kern},
        seconds: 60);
    return _list(d['beispiele']).map(LehreBeispiel.fromJson).toList();
  }

  Future<QuellenMuster> quellenMuster(String quelle) async =>
      QuellenMuster.fromJson(
          await _get('/api/welten/quelle-muster', {'quelle': quelle}));

  Future<List<QuelleKurz>> quellen() async {
    final d = await _get('/api/welten/quelle-muster', const {});
    return [
      for (final q in _list(d['quellen']))
        QuelleKurz(_s(q['quelle']), _s(q['art']), _i(q['texte']) ?? 0),
    ];
  }

  /// Counts one checked text for [quelle]: only the name, its kind and the
  /// ids of the techniques leave the phone.
  /// Counts a checked text for a source, once per signed-in reader.
  /// [authHeaders] carries the reader's session token.
  Future<QuelleGezaehlt> quelleZaehlen(
      String quelle, String art, List<String> techniken,
      {required Map<String, String> authHeaders}) async {
    final j = await _post('/api/welten/quelle-muster',
        {'quelle': quelle, 'art': art, 'techniken': techniken},
        headers: authHeaders);
    return QuelleGezaehlt(
      name: _s(j['quelle']).isEmpty ? quelle : _s(j['quelle']),
      schonGezaehlt: j['schonGezaehlt'] == true,
      frei: j['frei'] == true,
    );
  }

  /// Admin: sources waiting for review. [adminHeaders] from
  /// AdminAuthService.
  Future<List<QuelleKurz>> quellenPruefen(
      Map<String, String> adminHeaders) async {
    final http.Response res;
    try {
      res = await _client
          .get(_uri('/api/welten/quelle-muster/pruefen'),
              headers: adminHeaders)
          .timeout(const Duration(seconds: 30));
    } catch (_) {
      throw const WissenNetError(
          'Keine Verbindung. Bitte prüf dein Internet und versuch es noch '
          'einmal.');
    }
    final j = _decode(res);
    return [
      for (final q in _list(j['quellen']))
        QuelleKurz(_s(q['quelle']), _s(q['art']), 0, key: _s(q['key'])),
    ];
  }

  /// Admin: release or reject one source.
  Future<void> quelleEntscheiden(
          String key, bool freigeben, Map<String, String> adminHeaders) =>
      _post('/api/welten/quelle-muster/entscheiden',
          {'key': key, 'freigeben': freigeben},
          headers: adminHeaders);

  Future<GoetterAntwort> goetterChat(Map<String, dynamic> body) async =>
      GoetterAntwort.fromJson(await _post('/api/goetter/chat', body));
}
