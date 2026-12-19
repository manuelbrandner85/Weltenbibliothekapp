// Weltenbibliothek 7.0, item 36 "Medien-Wahrheitslabor": who is behind a
// source.
//
// A web address is looked up on Wikidata by its official website (P856):
// name, short description, owner (P127), country (P17) and founding date
// (P571). A name is looked up with the Wikidata search. Free, no key. The
// other steps of the lab reuse what the app already has: fact checks
// (claim_check.dart), manipulation patterns (manipulation_detector.dart),
// open research (FreiQuellenService), the library memory and the archive
// copy (Wayback Machine).

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class Herausgeber {
  const Herausgeber({
    required this.id,
    required this.name,
    this.beschreibung = '',
    this.eigentuemer = const [],
    this.land = '',
    this.gegruendet = '',
  });

  /// Wikidata item, e.g. Q131478.
  final String id;
  final String name;
  final String beschreibung;
  final List<String> eigentuemer;
  final String land;
  final String gegruendet;

  String get seite => 'https://www.wikidata.org/wiki/$id';
}

/// The host of a web address, lower case and without "www."; null when the
/// text is no web address.
String? hostAus(String text) {
  var t = text.trim();
  if (t.isEmpty || t.contains(' ')) return null;
  if (!t.contains('://')) {
    if (!RegExp(r'^[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)+(/.*)?$').hasMatch(t)) {
      return null;
    }
    t = 'https://$t';
  }
  final u = Uri.tryParse(t);
  if (u == null || (u.scheme != 'https' && u.scheme != 'http')) return null;
  final h = u.host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
  // Only plain host names go into the query.
  if (!RegExp(r'^[a-z0-9-]+(\.[a-z0-9-]+)+$').hasMatch(h)) return null;
  return h;
}

/// SPARQL for the item whose official website is on [host].
@visibleForTesting
String sparqlFuerHost(String host) {
  final h = hostAus(host);
  if (h == null) throw ArgumentError('kein Host');
  final seiten = [
    for (final s in ['https', 'http'])
      for (final w in ['www.', ''])
        for (final ende in ['/', '']) '<$s://$w$h$ende>',
  ].join(' ');
  return 'SELECT ?item ?itemLabel ?itemDescription ?ownerLabel ?countryLabel '
      '?inception WHERE { VALUES ?site { $seiten } ?item wdt:P856 ?site . '
      'OPTIONAL { ?item wdt:P127 ?owner } OPTIONAL { ?item wdt:P17 ?country } '
      'OPTIONAL { ?item wdt:P571 ?inception } '
      'SERVICE wikibase:label { bd:serviceParam wikibase:language "de,en". } } '
      'LIMIT 12';
}

String _jahr(String iso) {
  final m = RegExp(r'^([+-]?\d{1,4})-').firstMatch(iso);
  if (m == null) return '';
  final j = int.parse(m.group(1)!);
  return j < 0 ? '${-j} v. Chr.' : '$j';
}

/// Items of a SPARQL answer, rows of the same item merged (several owners).
@visibleForTesting
List<Herausgeber> herausgeberAusSparql(Object? json) {
  if (json is! Map) return const [];
  final rows = (json['results'] as Map?)?['bindings'];
  if (rows is! List) return const [];
  final reihenfolge = <String>[];
  final daten = <String, Map<String, Object>>{};
  String wert(Map r, String k) => '${(r[k] as Map?)?['value'] ?? ''}'.trim();
  for (final r in rows.whereType<Map>()) {
    final id = wert(r, 'item').split('/').last;
    if (!RegExp(r'^Q\d+$').hasMatch(id)) continue;
    final d = daten.putIfAbsent(id, () {
      reihenfolge.add(id);
      return {
        'name': wert(r, 'itemLabel'),
        'beschreibung': wert(r, 'itemDescription'),
        'land': wert(r, 'countryLabel'),
        'gegruendet': _jahr(wert(r, 'inception')),
        'eigentuemer': <String>[],
      };
    });
    final o = wert(r, 'ownerLabel');
    final liste = d['eigentuemer'] as List<String>;
    // Labels that are only an id mean the owner has no name yet.
    if (o.isNotEmpty && !RegExp(r'^Q\d+$').hasMatch(o) && !liste.contains(o)) {
      liste.add(o);
    }
  }
  return [
    for (final id in reihenfolge)
      Herausgeber(
        id: id,
        name: '${daten[id]!['name']}'.isEmpty ? id : '${daten[id]!['name']}',
        beschreibung: '${daten[id]!['beschreibung']}',
        eigentuemer:
            List.unmodifiable(daten[id]!['eigentuemer'] as List<String>),
        land: '${daten[id]!['land']}',
        gegruendet: '${daten[id]!['gegruendet']}',
      ),
  ];
}

/// Items of a wbsearchentities answer.
@visibleForTesting
List<Herausgeber> herausgeberAusSuche(Object? json) {
  if (json is! Map || json['search'] is! List) return const [];
  return [
    for (final s in (json['search'] as List).whereType<Map>())
      if (RegExp(r'^Q\d+$').hasMatch('${s['id']}'))
        Herausgeber(
          id: '${s['id']}',
          name: '${s['label'] ?? s['id']}',
          beschreibung: '${s['description'] ?? ''}',
        ),
  ];
}

class WahrheitslaborService {
  WahrheitslaborService({http.Client? client})
      : _client = client ?? http.Client();
  static final instance = WahrheitslaborService();

  final http.Client _client;
  static const _kopf = {
    'User-Agent': 'Weltenbibliothek-App/7 (Bildungs-App)',
    'Accept': 'application/sparql-results+json',
  };

  Future<Object?> _json(Uri u) async {
    final r = await _client
        .get(u, headers: _kopf)
        .timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
    return jsonDecode(utf8.decode(r.bodyBytes));
  }

  /// Who is behind [quelle]: a web address or a name. Throws when
  /// Wikidata does not answer.
  Future<List<Herausgeber>> werSagtEs(String quelle) async {
    final q = quelle.trim();
    if (q.isEmpty) return const [];
    final host = hostAus(q);
    if (host != null) {
      final treffer = herausgeberAusSparql(await _json(Uri.https(
          'query.wikidata.org', '/sparql', {'query': sparqlFuerHost(host)})));
      if (treffer.isNotEmpty) return treffer.take(3).toList();
      // Not every site is on Wikidata: try the name part of the host.
      final name = host.split('.').reversed.skip(1).first;
      return _suche(name);
    }
    return _suche(q);
  }

  Future<List<Herausgeber>> _suche(String name) async => herausgeberAusSuche(
              await _json(Uri.https('www.wikidata.org', '/w/api.php', {
        'action': 'wbsearchentities',
        'search': name,
        'language': 'de',
        'uselang': 'de',
        'limit': '3',
        'format': 'json',
      })))
          .toList();
}
