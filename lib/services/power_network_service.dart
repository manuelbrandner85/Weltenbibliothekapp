// Sucht eine Person oder Firma in der UN-Sanktionsliste, in den ICIJ Offshore
// Leaks und bei LittleSis. Alle drei Quellen laufen über den eigenen Server.

import '../screens/materie/kaninchenbau/services/kb_result.dart';

class PowerNetworkHit {
  final String id;
  final String source; // 'sanctions' | 'offshore' | 'relations'
  final String name;
  final List<String> tags;
  final String? country;
  final String? schema; // Art des Eintrags
  final Map<String, String> details;
  final String? sourceUrl;

  const PowerNetworkHit({
    required this.id,
    required this.source,
    required this.name,
    this.tags = const [],
    this.country,
    this.schema,
    this.details = const {},
    this.sourceUrl,
  });

  String get sourceLabel => PowerNetworkService.labels[source] ?? source;
}

class PowerNetworkService {
  static const Map<String, String> labels = {
    'sanctions': 'UN-Sanktionsliste',
    'offshore': 'ICIJ Offshore Leaks',
    'relations': 'LittleSis',
  };

  /// Ergebnis je Quelle. Ein Ausfall steht als ausgefallenes Ergebnis darin.
  Future<Map<String, KbResult<PowerNetworkHit>>> search(String query) async {
    final results = await Future.wait([
      loadKb('opensanctions', query, sanctionHit, list: 'results'),
      loadKb('offshore', query, offshoreHit, list: 'entities'),
      loadKb('relations', query, relationHit),
    ]);
    return {
      'sanctions': results[0],
      'offshore': results[1],
      'relations': results[2],
    };
  }

  static Map<String, String> _details(Map<String, Object?> values) => {
        for (final e in values.entries)
          if (kbText(e.value).isNotEmpty) e.key: kbText(e.value),
      };

  static String _key(Map<String, dynamic> m) => kbText(m['url']).isEmpty
      ? kbText(m['name'])
      : '${m['url']}#${m['name']}';

  static PowerNetworkHit sanctionHit(Map<String, dynamic> m) {
    final countries = kbTexts(m['countries']).join(', ');
    return PowerNetworkHit(
      id: 'un:${_key(m)}',
      source: 'sanctions',
      name: kbText(m['name']),
      tags: const ['Sanktionsliste'],
      country: kbTextOrNull(countries),
      schema: kbTextOrNull(m['schema']),
      details: _details({'Länder': countries, 'Angaben': m['notes']}),
      sourceUrl: kbTextOrNull(m['url']),
    );
  }

  static PowerNetworkHit offshoreHit(Map<String, dynamic> m) => PowerNetworkHit(
        id: 'icij:${_key(m)}',
        source: 'offshore',
        name: kbText(m['name']),
        tags: [if (kbText(m['leakType']).isNotEmpty) kbText(m['leakType'])],
        country: kbTextOrNull(m['country']),
        schema: kbTextOrNull(m['type']),
        details: _details({
          'Rechtsraum': m['jurisdiction'],
          'Land': m['country'],
          'Status': m['status'],
          'Datensatz': m['leakType'],
        }),
        sourceUrl: kbTextOrNull(m['url']),
      );

  static PowerNetworkHit relationHit(Map<String, dynamic> m) {
    final amount = m['amount'];
    return PowerNetworkHit(
      id: 'ls:${m['id']}',
      source: 'relations',
      name: '${m['entity1']} → ${m['entity2']}',
      tags: [kbText(m['relationType'])],
      schema: kbTextOrNull(m['role']),
      details: _details({
        'Beschreibung': m['description'],
        'Betrag': amount is num && amount > 0
            ? kbMoney(amount, kbText(m['currency']))
            : null,
        'Beginn': m['startDate'],
        'Ende': m['endDate'],
      }),
      sourceUrl: kbTextOrNull(m['url']),
    );
  }
}
