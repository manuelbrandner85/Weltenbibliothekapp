/// Looks a subject up in archives and databases that search engines hardly
/// list: reading rooms, court files, national archives, reports.
library;

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class VerborgenerFund {
  const VerborgenerFund({
    required this.titel,
    required this.datum,
    required this.auszug,
    required this.url,
    required this.archiv,
  });

  final String titel;
  final String datum;
  final String auszug;
  final String url;
  final String archiv;

  static VerborgenerFund? aus(Object? e) {
    if (e is! Map) return null;
    final url = '${e['url'] ?? ''}';
    final titel = '${e['title'] ?? ''}'.trim();
    if (titel.isEmpty || Uri.tryParse(url)?.scheme != 'https') return null;
    return VerborgenerFund(
      titel: titel,
      datum: '${e['date'] ?? ''}'.trim(),
      auszug: '${e['snippet'] ?? ''}'.trim(),
      url: url,
      archiv: '${e['source'] ?? ''}'.trim(),
    );
  }
}

class VerborgeneSeite {
  const VerborgeneSeite(
      {required this.funde, required this.mehr, required this.ausgefallen});
  final List<VerborgenerFund> funde;
  final bool mehr;

  /// Archives that did not answer this time.
  final List<String> ausgefallen;
}

/// Thrown when no archive answered.
class ArchiveStumm implements Exception {
  const ArchiveStumm();
}

class VerborgeneRecherche {
  const VerborgeneRecherche({this.client});
  final http.Client? client;

  Future<VerborgeneSeite> suche(String thema, {int seite = 1}) async {
    final uri = Uri.parse('${ApiConfig.workerUrl}/api/kaninchenbau/verborgen')
        .replace(queryParameters: {
      'topic': thema,
      'page': '$seite',
      'limit': '20',
    });
    final r = await (client?.get(uri) ?? http.get(uri))
        .timeout(const Duration(seconds: 40));
    if (r.statusCode != 200) throw const ArchiveStumm();
    final j = jsonDecode(utf8.decode(r.bodyBytes));
    if (j is! Map || j['unavailable'] == true || j['items'] is! List) {
      throw const ArchiveStumm();
    }
    return VerborgeneSeite(
      funde: [
        for (final e in j['items'] as List)
          if (VerborgenerFund.aus(e) case final f?) f,
      ],
      mehr: j['hasMore'] == true,
      ausgefallen: [
        for (final n in (j['failedSources'] as List? ?? const [])) '$n',
      ],
    );
  }
}
