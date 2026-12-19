// Real original pictures with their credits (Weltenbibliothek 7.0, items 33
// and 34).
//
//   bildZuArtikel(titel)  the title picture of a German Wikipedia article
//                         with author, licence, date and its Commons page
//   gemeinfreieBilder(q)  pictures on Wikimedia Commons marked as public
//                         domain (structured data P6216 = Q19652)
//
// Only free sources, no key. Everything shown carries its credit; nothing is
// generated.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class OriginalBild {
  const OriginalBild({
    required this.datei,
    required this.bild,
    required this.seite,
    this.titel = '',
    this.urheber = '',
    this.lizenz = '',
    this.datum = '',
  });

  /// File name on Commons, without "File:".
  final String datei;

  /// Picture to show (a scaled copy).
  final String bild;

  /// Commons page with all details.
  final String seite;
  final String titel;
  final String urheber;
  final String lizenz;
  final String datum;

  bool get gemeinfrei {
    final l = lizenz.toLowerCase();
    return l.contains('public domain') || l.startsWith('pd') || l == 'cc0';
  }

  /// One line for under the picture.
  String get nachweis => [
        if (urheber.isNotEmpty) 'Bild: $urheber',
        if (datum.isNotEmpty) datum,
        'Lizenz: ${lizenz.isEmpty ? 'siehe Commons' : lizenz}',
        'Wikimedia Commons',
      ].join(' · ');
}

const _kopf = {'User-Agent': 'Weltenbibliothek-App/7 (Bildungs-App)'};

/// Plain text of a Commons metadata value (they come as HTML).
@visibleForTesting
String ohneHtml(String s) {
  var t = s
      .replaceAll(
          RegExp(r'<span style="display: ?none;?">.*?</span>', dotAll: true),
          '')
      .replaceAll(
          RegExp(r'<div style="display: ?none;?">.*?</div>', dotAll: true), '')
      .replaceAll(RegExp(r'<[^>]+>'), ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&#039;', "'")
      .replaceAll('&nbsp;', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (t.length > 120) t = '${t.substring(0, 119).trim()}…';
  return t;
}

/// File name from an upload.wikimedia.org address, plain or scaled.
@visibleForTesting
String? dateiAusUrl(String url) {
  final u = Uri.tryParse(url);
  if (u == null || !u.host.endsWith('wikimedia.org')) return null;
  final teile = u.pathSegments;
  final daumen = teile.indexOf('thumb');
  String? name;
  if (daumen >= 0 && teile.length > daumen + 3) {
    name = teile[daumen + 3];
  } else if (teile.isNotEmpty) {
    name = teile.last;
  }
  // pathSegments are already decoded.
  if (name == null || name.isEmpty || !name.contains('.')) return null;
  return name;
}

/// Pictures from a Commons imageinfo answer.
@visibleForTesting
List<OriginalBild> bilderAusAntwort(Object? json) {
  if (json is! Map) return const [];
  final seiten = (json['query'] as Map?)?['pages'];
  if (seiten is! Map) return const [];
  final liste = seiten.values.whereType<Map>().toList()
    ..sort((a, b) =>
        ((a['index'] as num?) ?? 0).compareTo((b['index'] as num?) ?? 0));
  final out = <OriginalBild>[];
  for (final p in liste) {
    final info = (p['imageinfo'] as List?)?.whereType<Map>().firstOrNull;
    if (info == null) continue;
    final bild = '${info['thumburl'] ?? info['url'] ?? ''}';
    if (!bild.startsWith('https://')) continue;
    final meta =
        info['extmetadata'] is Map ? info['extmetadata'] as Map : const {};
    String wert(String k) =>
        ohneHtml('${(meta[k] is Map ? (meta[k] as Map)['value'] : '') ?? ''}');
    final datei =
        '${p['title'] ?? ''}'.replaceFirst(RegExp('^(File|Datei):'), '');
    out.add(OriginalBild(
      datei: datei,
      bild: bild,
      seite:
          '${info['descriptionurl'] ?? 'https://commons.wikimedia.org/wiki/File:${Uri.encodeComponent(datei)}'}',
      titel: wert('ObjectName').isEmpty
          ? datei.replaceAll(RegExp(r'\.[a-zA-Z]+$'), '').replaceAll('_', ' ')
          : wert('ObjectName'),
      urheber: wert('Artist'),
      lizenz: wert('LicenseShortName'),
      datum: wert('DateTimeOriginal'),
    ));
  }
  return out;
}

const _metaFelder = 'Artist|LicenseShortName|ObjectName|DateTimeOriginal';

class OriginalBildService {
  OriginalBildService._({http.Client? client})
      : _client = client ?? http.Client();
  static final instance = OriginalBildService._();

  @visibleForTesting
  factory OriginalBildService.mit(http.Client client) =>
      OriginalBildService._(client: client);

  final http.Client _client;
  final _artikel = <String, Future<OriginalBild?>>{};
  final _suchen = <String, Future<List<OriginalBild>>>{};

  Future<Object?> _json(Uri u) async {
    final r = await _client
        .get(u, headers: _kopf)
        .timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
    return jsonDecode(utf8.decode(r.bodyBytes));
  }

  Future<List<OriginalBild>> _info(String titelListe) async {
    final j = await _json(Uri.https('commons.wikimedia.org', '/w/api.php', {
      'action': 'query',
      'titles': titelListe,
      'prop': 'imageinfo',
      'iiprop': 'url|extmetadata',
      'iiextmetadatafilter': _metaFelder,
      'iiurlwidth': '900',
      'format': 'json',
    }));
    return bilderAusAntwort(j);
  }

  /// Title picture of a German Wikipedia article; null without one.
  Future<OriginalBild?> bildZuArtikel(String artikel) =>
      _artikel.putIfAbsent(artikel, () async {
        try {
          final j = await _json(Uri.https('de.wikipedia.org',
              '/api/rest_v1/page/summary/${artikel.replaceAll(' ', '_')}'));
          if (j is! Map) return null;
          final quelle = (j['originalimage'] as Map?)?['source'] ??
              (j['thumbnail'] as Map?)?['source'];
          final datei = quelle == null ? null : dateiAusUrl('$quelle');
          if (datei == null) return null;
          final b = await _info('File:$datei');
          return b.isEmpty ? null : b.first;
        } catch (e) {
          debugPrint('bildZuArtikel: ${e.runtimeType}');
          _artikel.remove(artikel);
          return null;
        }
      });

  /// Public-domain pictures on Commons for an English search.
  Future<List<OriginalBild>> gemeinfreieBilder(String suche,
          {int anzahl = 12}) =>
      _suchen.putIfAbsent('$suche|$anzahl', () async {
        try {
          final j =
              await _json(Uri.https('commons.wikimedia.org', '/w/api.php', {
            'action': 'query',
            'generator': 'search',
            'gsrsearch': '$suche haswbstatement:P6216=Q19652',
            'gsrnamespace': '6',
            'gsrlimit': '$anzahl',
            'prop': 'imageinfo',
            'iiprop': 'url|extmetadata',
            'iiextmetadatafilter': _metaFelder,
            'iiurlwidth': '640',
            'format': 'json',
          }));
          return bilderAusAntwort(j);
        } catch (e) {
          _suchen.remove('$suche|$anzahl');
          rethrow;
        }
      });
}
