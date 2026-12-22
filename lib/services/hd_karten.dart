// Saved Human Design charts from both places they are kept: the table
// "human_design_charts" (the old second calculator, and the body graph from
// now on) and "spirit_readings" with tool "human_design" (the body graph up
// to now; it still writes a reading there for points and the reading
// history). Old entries are only read, never moved or changed.

import 'spirit_store.dart';

/// Where a saved chart lives; needed to delete it in the right place.
const hdQuelleKarten = 'human_design_charts';
const hdQuelleDeutungen = 'spirit_readings';

/// A reading of the body graph in the format of a chart row. Null if the
/// row is no Human Design reading or has no type.
Map<String, dynamic>? hdKarteAusDeutung(Map<String, dynamic> reading) {
  if (reading['tool'] != 'human_design') return null;
  final raw = reading['result'];
  if (raw is! Map) return null;
  final r = Map<String, dynamic>.from(raw);
  if (r['type'] == null) return null;
  final birth = DateTime.tryParse('${r['birth_date'] ?? ''}');
  final summary = '${reading['summary'] ?? ''}';
  return {
    'id': reading['id'],
    'label': '${r['label'] ?? ''}'.trim().isNotEmpty
        ? '${r['label']}'
        : 'Karte vom Körpergraph',
    'birth_date': birth?.toIso8601String().substring(0, 10),
    // The body graph used noon for an unknown time; that is no real time.
    'birth_time': birth == null || r['birth_time_unknown'] == true
        ? null
        : '${birth.hour.toString().padLeft(2, '0')}:'
            '${birth.minute.toString().padLeft(2, '0')}:00',
    'birth_place': r['birth_place'],
    'type': r['type'],
    'authority': r['authority'],
    'strategy': r['strategy'],
    'profile': r['profile'],
    'defined_centers': r['defined_centers'] ?? const [],
    'defined_gates': r['defined_gates'] ?? const [],
    'computed_at': reading['created_at'],
    'created_at': reading['created_at'],
    if (summary.isNotEmpty) 'summary': summary,
    '_quelle': hdQuelleDeutungen,
  };
}

String _schluessel(Map<String, dynamic> r) =>
    '${r['birth_date']}|${r['type']}|${r['profile']}|${r['authority']}';

/// Both lists together, newest first. A reading that shows the same chart as
/// a row of the table (same day, type, profile and authority) is left out,
/// so nothing appears twice.
List<Map<String, dynamic>> hdKartenZusammen(
  List<Map<String, dynamic>> karten,
  List<Map<String, dynamic>> deutungen,
) {
  final out = <Map<String, dynamic>>[
    for (final k in karten) {...k, '_quelle': hdQuelleKarten},
  ];
  final schon = {for (final k in out) _schluessel(k)};
  for (final d in deutungen) {
    final k = hdKarteAusDeutung(d);
    if (k == null || !schon.add(_schluessel(k))) continue;
    out.add(k);
  }
  DateTime at(Map<String, dynamic> r) =>
      DateTime.tryParse('${r['computed_at'] ?? r['created_at'] ?? ''}') ??
      DateTime(1970);
  out.sort((a, b) => at(b).compareTo(at(a)));
  return out;
}

/// Loads both stores. If one cannot be read, the other is still shown.
Future<List<Map<String, dynamic>>> hdKartenLaden() async {
  var karten = const <Map<String, dynamic>>[];
  var deutungen = const <Map<String, dynamic>>[];
  Object? fehler;
  try {
    karten = await SpiritStore.of(hdQuelleKarten).rows();
  } catch (e) {
    fehler = e;
  }
  try {
    deutungen = await SpiritStore.of(hdQuelleDeutungen).rows();
  } catch (e) {
    fehler ??= e;
  }
  if (fehler != null && karten.isEmpty && deutungen.isEmpty) {
    throw StateError('Gespeicherte Karten nicht lesbar: $fehler');
  }
  return hdKartenZusammen(karten, deutungen);
}

/// Deletes a chart where it is kept. Since the body graph saves a chart in
/// both places (the reading also counts for points and the reading
/// history), every copy of the same chart goes, or it would come back.
Future<void> hdKarteLoeschen(Map<String, dynamic> karte) async {
  final key = _schluessel(karte);
  if (karte['_quelle'] != hdQuelleDeutungen) {
    await SpiritStore.of(hdQuelleKarten).delete('${karte['id']}');
  }
  final deutungen = SpiritStore.of(hdQuelleDeutungen);
  for (final d in await deutungen.rows()) {
    final k = hdKarteAusDeutung(d);
    if (k != null && _schluessel(k) == key) {
      await deutungen.delete('${d['id']}');
    }
  }
}
