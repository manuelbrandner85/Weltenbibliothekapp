// Artenvielfalt – Daten und Abruf.
//
// Spricht mit dem Weltenbibliothek-Worker (Vertrag "Lebendiger Planet"):
//   GET /api/planet/species        → aktuelle Beobachtungen (iNaturalist)
//   GET /api/planet/species/taxon  → Steckbrief einer Art (iNaturalist + Wikipedia)
// Der Worker antwortet im Fehlerfall mit HTTP 200 und einem Feld "error".

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../config/api_config.dart';

/// Gruppen in der Reihenfolge, in der sie als Filter erscheinen.
const List<String> kArtenGruppen = [
  'Vögel',
  'Pflanzen',
  'Insekten',
  'Säugetiere',
  'Pilze',
  'Reptilien',
  'Amphibien',
  'Fische',
  'Weichtiere',
  'Spinnentiere',
  'Andere',
];

/// Radien für "In meiner Nähe" (km).
const List<int> kArtenRadien = [10, 50, 200];

String _s(Object? v) => v == null ? '' : v.toString().trim();

double? _d(Object? v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v.trim());
  return null;
}

int _i(Object? v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v.trim()) ?? 0;
  return 0;
}

/// Nur echte Web-Adressen werden geöffnet.
bool artIstWebLink(String url) {
  final uri = Uri.tryParse(url);
  return uri != null &&
      (uri.scheme == 'https' || uri.scheme == 'http') &&
      uri.host.isNotEmpty;
}

/// 'YYYY-MM-DD' → 'TT.MM.JJJJ'. Anderes bleibt, wie es ist.
String artDatum(String iso) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(iso);
  if (m == null) return iso;
  return '${m.group(3)}.${m.group(2)}.${m.group(1)}';
}

/// 12345 → '12.345'.
String artZahl(int n) {
  final s = n.abs().toString();
  final b = StringBuffer();
  for (var k = 0; k < s.length; k++) {
    if (k > 0 && (s.length - k) % 3 == 0) b.write('.');
    b.write(s[k]);
  }
  return n < 0 ? '-$b' : b.toString();
}

/// Eine Sichtung aus /api/planet/species.
class ArtBeobachtung {
  const ArtBeobachtung({
    required this.id,
    required this.taxonId,
    required this.name,
    required this.sciName,
    required this.group,
    required this.photo,
    required this.photoBig,
    required this.photoCredit,
    required this.place,
    required this.date,
    required this.lat,
    required this.lon,
    required this.url,
  });

  final String id;
  final int taxonId;
  final String name;
  final String sciName;
  final String group;
  final String photo;
  final String photoBig;
  final String photoCredit;
  final String place;
  final String date;
  final double? lat;
  final double? lon;
  final String url;

  factory ArtBeobachtung.fromJson(Map<String, dynamic> j) {
    final group = _s(j['group']);
    return ArtBeobachtung(
      id: _s(j['id']),
      taxonId: _i(j['taxonId']),
      name: _s(j['name']),
      sciName: _s(j['sciName']),
      group: group.isEmpty ? 'Andere' : group,
      photo: _s(j['photo']),
      photoBig: _s(j['photoBig']),
      photoCredit: _s(j['photoCredit']),
      place: _s(j['place']),
      date: _s(j['date']),
      lat: _d(j['lat']),
      lon: _d(j['lon']),
      url: _s(j['url']),
    );
  }

  /// Deutscher Name, sonst der lateinische.
  String get anzeigeName => name.isNotEmpty
      ? name
      : (sciName.isNotEmpty ? sciName : 'Unbekannte Art');

  /// Lateinischer Name nur, wenn er nicht schon als Titel dient.
  String get zweitName => name.isNotEmpty ? sciName : '';

  String get bild => photo.isNotEmpty ? photo : photoBig;
  String get grossBild => photoBig.isNotEmpty ? photoBig : photo;

  bool get hatOrt {
    final a = lat, o = lon;
    if (a == null || o == null) return false;
    if (a.isNaN || o.isNaN) return false;
    if (a == 0 && o == 0) return false;
    return a >= -90 && a <= 90 && o >= -180 && o <= 180;
  }
}

/// Eine Seite Beobachtungen.
class ArtSeite {
  const ArtSeite({
    required this.items,
    required this.count,
    required this.source,
    required this.sourceUrl,
  });

  final List<ArtBeobachtung> items;
  final int count;
  final String source;
  final String sourceUrl;
}

class ArtFoto {
  const ArtFoto(this.url, this.credit);
  final String url;
  final String credit;
}

class ArtVorfahr {
  const ArtVorfahr({
    required this.rank,
    required this.name,
    required this.sciName,
  });
  final String rank;
  final String name;
  final String sciName;
}

class ArtGefaehrdung {
  const ArtGefaehrdung({
    required this.status,
    required this.label,
    required this.authority,
  });
  final String status;
  final String label;
  final String authority;
}

/// Steckbrief aus /api/planet/species/taxon.
class ArtTaxon {
  const ArtTaxon({
    required this.taxonId,
    required this.name,
    required this.sciName,
    required this.rank,
    required this.group,
    required this.photos,
    required this.ancestors,
    required this.conservation,
    required this.observations,
    required this.summary,
    required this.wikiUrl,
    required this.source,
    required this.sourceUrl,
  });

  final int taxonId;
  final String name;
  final String sciName;
  final String rank;
  final String group;
  final List<ArtFoto> photos;
  final List<ArtVorfahr> ancestors;
  final ArtGefaehrdung? conservation;
  final int observations;
  final String summary;
  final String wikiUrl;
  final String source;
  final String sourceUrl;

  factory ArtTaxon.fromJson(Map<String, dynamic> j) {
    final photos = <ArtFoto>[];
    for (final p in (j['photos'] is List ? j['photos'] as List : const [])) {
      if (p is Map) {
        final url = _s(p['url']);
        if (url.isNotEmpty) photos.add(ArtFoto(url, _s(p['credit'])));
      }
    }
    final ancestors = <ArtVorfahr>[];
    for (final a
        in (j['ancestors'] is List ? j['ancestors'] as List : const [])) {
      if (a is Map) {
        final name = _s(a['name']);
        final sci = _s(a['sciName']);
        if (name.isEmpty && sci.isEmpty) continue;
        ancestors
            .add(ArtVorfahr(rank: _s(a['rank']), name: name, sciName: sci));
      }
    }
    ArtGefaehrdung? cons;
    final c = j['conservation'];
    if (c is Map) {
      cons = ArtGefaehrdung(
        status: _s(c['status']).toUpperCase(),
        label: _s(c['label']),
        authority: _s(c['authority']),
      );
    }
    return ArtTaxon(
      taxonId: _i(j['taxonId']),
      name: _s(j['name']),
      sciName: _s(j['sciName']),
      rank: _s(j['rank']),
      group: _s(j['group']),
      photos: photos,
      ancestors: ancestors,
      conservation: cons,
      observations: _i(j['observations']),
      summary: _s(j['summary']),
      wikiUrl: _s(j['wikiUrl']),
      source: _s(j['source']),
      sourceUrl: _s(j['sourceUrl']),
    );
  }
}

/// Fehler mit einer Meldung, die man so anzeigen kann.
class ArtenFehler implements Exception {
  const ArtenFehler(this.meldung);
  final String meldung;
  @override
  String toString() => meldung;
}

/// Abruf beim Worker. [client] und [baseUrl] nur für Tests.
class ArtenvielfaltApi {
  ArtenvielfaltApi({http.Client? client, String? baseUrl})
      : _client = client,
        _base = baseUrl ?? ApiConfig.workerUrl;

  final http.Client? _client;
  final String _base;

  static const Duration _timeout = Duration(seconds: 20);

  Uri speciesUri({
    String query = '',
    double? lat,
    double? lon,
    int radius = 50,
    int page = 1,
  }) {
    final q = <String, String>{'page': '${page < 1 ? 1 : page}'};
    if (query.trim().isNotEmpty) q['q'] = query.trim();
    if (lat != null && lon != null) {
      q['lat'] = lat.toStringAsFixed(4);
      q['lon'] = lon.toStringAsFixed(4);
      q['radius'] = '${radius.clamp(1, 200)}';
    }
    return Uri.parse('$_base/api/planet/species').replace(queryParameters: q);
  }

  Uri taxonUri(int id) => Uri.parse('$_base/api/planet/species/taxon')
      .replace(queryParameters: {'id': '$id'});

  Future<http.Response> _abrufen(Uri uri) async {
    try {
      final c = _client;
      return await (c != null ? c.get(uri) : http.get(uri)).timeout(_timeout);
    } on TimeoutException {
      throw const ArtenFehler(
          'Die Antwort dauert zu lange. Bitte später erneut versuchen.');
    } catch (_) {
      throw const ArtenFehler(
          'Keine Verbindung. Bitte Internet prüfen und erneut versuchen.');
    }
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final resp = await _abrufen(uri);
    if (resp.statusCode != 200) {
      throw ArtenFehler(
          'Der Dienst antwortet gerade nicht (Fehler ${resp.statusCode}).');
    }
    Object? data;
    try {
      data = jsonDecode(utf8.decode(resp.bodyBytes));
    } catch (_) {
      throw const ArtenFehler('Die Antwort war unvollständig.');
    }
    if (data is! Map) throw const ArtenFehler('Die Antwort war unvollständig.');
    return Map<String, dynamic>.from(data);
  }

  /// Beobachtungen. Wirft [ArtenFehler].
  Future<ArtSeite> beobachtungen({
    String query = '',
    double? lat,
    double? lon,
    int radius = 50,
    int page = 1,
  }) async {
    final data = await _getJson(speciesUri(
        query: query, lat: lat, lon: lon, radius: radius, page: page));
    final raw = data['items'] is List ? data['items'] as List : const [];
    final items = raw
        .whereType<Map>()
        .map((e) => ArtBeobachtung.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final err = _s(data['error']);
    if (items.isEmpty && err.isNotEmpty) throw ArtenFehler(err);
    return ArtSeite(
      items: items,
      count: _i(data['count']),
      source: _s(data['source']),
      sourceUrl: _s(data['sourceUrl']),
    );
  }

  /// Steckbrief einer Art. Wirft [ArtenFehler].
  Future<ArtTaxon> taxon(int id) async {
    if (id <= 0) {
      throw const ArtenFehler('Zu dieser Sichtung gibt es keinen Steckbrief.');
    }
    final data = await _getJson(taxonUri(id));
    final err = _s(data['error']);
    if (err.isNotEmpty && _i(data['taxonId']) == 0) throw ArtenFehler(err);
    return ArtTaxon.fromJson(data);
  }
}
