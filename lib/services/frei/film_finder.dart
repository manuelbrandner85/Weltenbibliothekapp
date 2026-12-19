// "Where can I watch it?" without JustWatch (Weltenbibliothek 7.0, item 5).
//
// JustWatch has no free official interface. Instead:
// - Wikidata lists the catalogue numbers a film or series has (or had) at
//   streaming services; those become direct links. Whether it is in the
//   catalogue of your country today, only the service itself shows.
// - MediathekViewWeb searches the public broadcasters' own media libraries
//   (ARD, ZDF, arte, 3sat, ...), free and legal.
// - The Internet Archive keeps films that are in the public domain.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'frei_links.dart';
import 'frei_quellen.dart';

class Anbieter {
  const Anbieter(this.eigenschaft, this.name, this.muster);

  /// Wikidata property with the catalogue number.
  final String eigenschaft;
  final String name;

  /// Link pattern, $1 is the number (formatter URL from Wikidata P1630,
  /// checked 19.12.2026).
  final String muster;

  String link(String nummer) => muster.replaceAll(
      r'$1', Uri.encodeComponent(nummer).replaceAll('%2F', '/'));
}

const kAnbieter = <Anbieter>[
  Anbieter('P1874', 'Netflix', r'https://www.netflix.com/title/$1'),
  Anbieter(
      'P8055', 'Prime Video', r'https://www.amazon.com/gp/video/detail/$1'),
  Anbieter('P7595', 'Disney+', r'https://www.disneyplus.com/movies/wd/$1'),
  Anbieter('P7596', 'Disney+', r'https://www.disneyplus.com/series/wp/$1'),
  Anbieter('P9586', 'Apple TV', r'https://tv.apple.com/movie/$1'),
  Anbieter('P9751', 'Apple TV', r'https://tv.apple.com/show/$1'),
  Anbieter('P8298', 'HBO Max', r'https://www.hbomax.com/$1'),
  Anbieter(
      'P13147', 'Paramount+', r'https://www.paramountplus.com/shows/video/$1/'),
  Anbieter('P7299', 'MUBI', r'https://mubi.com/films/$1'),
  Anbieter('P6466', 'Hulu', r'https://www.hulu.com/movie/$1'),
  Anbieter('P6067', 'ARD Mediathek', r'https://www.ardmediathek.de/video/$1'),
];

class FilmTitel {
  const FilmTitel(this.id, this.name, this.beschreibung);
  final String id;
  final String name;
  final String beschreibung;
}

class StreamLink {
  const StreamLink(this.anbieter, this.url);
  final String anbieter;
  final String url;
}

class MediathekSendung {
  const MediathekSendung({
    required this.sender,
    required this.thema,
    required this.titel,
    required this.url,
    this.minuten,
    this.datum,
  });
  final String sender;
  final String thema;
  final String titel;
  final String url;
  final int? minuten;
  final DateTime? datum;
}

final _filmWort = RegExp(
    r'film|serie|series|movie|anime|dokumentar|fernseh|miniserie|sitcom',
    caseSensitive: false);

/// Wikidata search answer -> only films and series.
List<FilmTitel> parseWikidataSuche(String body) {
  final data = jsonDecode(body);
  if (data is! Map || data['search'] is! List) {
    throw const FreiQuelleFehler('Wikidata');
  }
  return [
    for (final s in data['search'] as List)
      if (s is Map &&
          s['id'] is String &&
          _filmWort.hasMatch('${s['description'] ?? ''}'))
        FilmTitel(s['id'] as String, '${s['label'] ?? s['id']}',
            '${s['description'] ?? ''}'),
  ];
}

/// Wikidata entity answer -> streaming links of [id].
List<StreamLink> parseStreamLinks(String body, String id) {
  final data = jsonDecode(body);
  final e = data is Map && data['entities'] is Map
      ? (data['entities'] as Map)[id]
      : null;
  if (e is! Map) throw const FreiQuelleFehler('Wikidata');
  final claims = e['claims'];
  if (claims is! Map) return const [];
  final out = <StreamLink>[];
  final schon = <String>{};
  for (final a in kAnbieter) {
    final liste = claims[a.eigenschaft];
    if (liste is! List) continue;
    for (final c in liste) {
      final snak = c is Map ? c['mainsnak'] : null;
      final daten = snak is Map ? snak['datavalue'] : null;
      final wert = daten is Map ? daten['value'] : null;
      if (wert is! String || wert.isEmpty) continue;
      final url = sichereUrl(a.link(wert));
      if (url == null || !url.startsWith(a.muster.split(r'$1').first)) break;
      if (schon.add(url)) out.add(StreamLink(a.name, url));
      break;
    }
  }
  return out;
}

/// MediathekViewWeb answer -> programmes in the public media libraries.
List<MediathekSendung> parseMediathek(String body) {
  final data = jsonDecode(body);
  final res = data is Map && data['result'] is Map
      ? (data['result'] as Map)['results']
      : null;
  if (res is! List) throw const FreiQuelleFehler('MediathekViewWeb');
  return [
    for (final r in res)
      if (r is Map && sichereUrl('${r['url_website'] ?? ''}') != null)
        MediathekSendung(
          sender: '${r['channel'] ?? ''}',
          thema: '${r['topic'] ?? ''}',
          titel: '${r['title'] ?? ''}',
          url: sichereUrl('${r['url_website']}')!,
          minuten: r['duration'] is num
              ? ((r['duration'] as num) / 60).round()
              : null,
          datum: r['timestamp'] is num
              ? DateTime.fromMillisecondsSinceEpoch(
                  (r['timestamp'] as num).toInt() * 1000)
              : null,
        ),
  ];
}

class FilmFinder {
  FilmFinder({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _agent =
      'Weltenbibliothek/7.0 (film search; app@weltenbibliothek.de)';
  static const _timeout = Duration(seconds: 20);

  Future<String> _hol(String quelle, Future<http.Response> anfrage) async {
    try {
      final r = await anfrage.timeout(_timeout);
      if (r.statusCode != 200) throw FreiQuelleFehler(quelle);
      return utf8.decode(r.bodyBytes, allowMalformed: true);
    } on FreiQuelleFehler {
      rethrow;
    } catch (e) {
      debugPrint('$quelle: ${e.runtimeType}');
      throw FreiQuelleFehler(quelle);
    }
  }

  Future<List<FilmTitel>> titel(String q) async =>
      parseWikidataSuche(await _hol(
          'Wikidata',
          _client.get(
              Uri.https('www.wikidata.org', '/w/api.php', {
                'action': 'wbsearchentities',
                'search': q,
                'language': 'de',
                'uselang': 'de',
                'type': 'item',
                'limit': '15',
                'format': 'json',
              }),
              headers: {'User-Agent': _agent})));

  Future<List<StreamLink>> links(String id) async => parseStreamLinks(
      await _hol(
          'Wikidata',
          _client.get(
              Uri.https('www.wikidata.org', '/w/api.php', {
                'action': 'wbgetentities',
                'ids': id,
                'props': 'claims',
                'format': 'json',
              }),
              headers: {'User-Agent': _agent})),
      id);

  Future<List<MediathekSendung>> mediathek(String q) async =>
      parseMediathek(await _hol(
          'MediathekViewWeb',
          _client.post(Uri.https('mediathekviewweb.de', '/api/query'),
              headers: {'Content-Type': 'text/plain', 'User-Agent': _agent},
              body: jsonEncode({
                'queries': [
                  {
                    'fields': ['title', 'topic'],
                    'query': q,
                  },
                ],
                'sortBy': 'timestamp',
                'sortOrder': 'desc',
                'future': false,
                'size': 25,
              }))));
}
