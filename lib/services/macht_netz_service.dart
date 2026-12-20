// Leadership, founders, owners and subsidiaries of one organisation, read
// live from Wikidata. Statements with an end date are left out.

import '../screens/materie/kaninchenbau/services/kb_result.dart';

/// What is shown, in this order: property -> label.
const _felder = {
  'P169': 'Geschäftsführung',
  'P488': 'Vorsitz',
  'P1037': 'Leitung',
  'P112': 'Gründung',
  'P127': 'Eigentümer und Anteilseigner',
  'P355': 'Gehört dazu',
};

/// More names per line would only be a wall of text.
const _hoechstens = 10;

class MachtDetail {
  const MachtDetail(this.titel, this.namen, [this.weitere = 0]);
  final String titel;
  final List<String> namen;

  /// Names left out.
  final int weitere;
}

/// Current statements of [id]: label -> ids. The preferred ones win.
Map<String, List<String>> parseMachtDetails(Object? data, String id) {
  final entities = data is Map ? data['entities'] : null;
  final entity = entities is Map ? entities[id] : null;
  final claims = entity is Map ? entity['claims'] : null;
  if (claims is! Map) return const {};
  final out = <String, List<String>>{};
  for (final f in _felder.entries) {
    final liste = claims[f.key];
    if (liste is! List) continue;
    final gut = [
      for (final c in liste.whereType<Map>())
        if (c['rank'] != 'deprecated' &&
            !((c['qualifiers'] as Map?)?.containsKey('P582') ?? false))
          c,
    ];
    final bevorzugt = gut.where((c) => c['rank'] == 'preferred').toList();
    final ids = <String>{
      for (final c in bevorzugt.isEmpty ? gut : bevorzugt)
        if (_ziel(c) case final String ziel) ziel,
    };
    if (ids.isNotEmpty) out[f.value] = ids.toList();
  }
  return out;
}

String? _ziel(Map claim) {
  final wert = (claim['mainsnak'] as Map?)?['datavalue'];
  final v = wert is Map ? wert['value'] : null;
  final id = v is Map ? v['id'] : null;
  return id is String ? id : null;
}

/// German name, else the international or English one.
Map<String, String> parseMachtNamen(Object? data) {
  final entities = data is Map ? data['entities'] : null;
  if (entities is! Map) return const {};
  final out = <String, String>{};
  for (final e in entities.entries) {
    final labels = e.value is Map ? (e.value as Map)['labels'] : null;
    if (labels is! Map) continue;
    for (final sprache in const ['de', 'mul', 'en']) {
      final name = kbText((labels[sprache] as Map?)?['value']);
      if (name.isEmpty) continue;
      out['${e.key}'] = name;
      break;
    }
  }
  return out;
}

class MachtNetzService {
  const MachtNetzService();

  static final _gemerkt = <String, List<MachtDetail>>{};

  static Uri _uri(Map<String, String> felder) =>
      Uri.https('www.wikidata.org', '/w/api.php', {
        'action': 'wbgetentities',
        'format': 'json',
        'origin': '*',
        ...felder,
      });

  /// Throws when Wikidata does not answer.
  Future<List<MachtDetail>> details(String id) async {
    final alt = _gemerkt[id];
    if (alt != null) return alt;
    final felder = parseMachtDetails(
        await kbGetJson(_uri({'ids': id, 'props': 'claims'})), id);
    final ids = {
      for (final l in felder.values) ...l.take(_hoechstens),
    }.toList();
    final namen = <String, String>{};
    for (var i = 0; i < ids.length; i += 50) {
      namen.addAll(parseMachtNamen(await kbGetJson(_uri({
        'ids': ids.skip(i).take(50).join('|'),
        'props': 'labels',
        'languages': 'de|mul|en',
      }))));
    }
    final out = [
      for (final f in felder.entries)
        MachtDetail(
          f.key,
          [
            for (final q in f.value.take(_hoechstens))
              if (namen[q] case final String name) name,
          ],
          f.value.length > _hoechstens ? f.value.length - _hoechstens : 0,
        ),
    ].where((d) => d.namen.isNotEmpty).toList();
    return _gemerkt[id] = out;
  }
}
