// One history for the chakras. Before, three lists stood side by side: the
// scans ("chakra_scans_v1"), the daily values of the calculator and the
// journal entries with stars. All three are still written and read as before;
// this only puts them into one list, newest first. Nothing is converted or
// deleted.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'spirit_calculations/chakra_engine.dart';
import 'spirit_self.dart';
import 'storage_service.dart';

enum ChakraQuelle {
  scan('Chakra-Scan'),
  tageswert('Tageswert'),
  tagebuch('Tagebuch');

  const ChakraQuelle(this.label);
  final String label;
}

class ChakraVerlaufEintrag {
  const ChakraVerlaufEintrag({
    required this.am,
    required this.quelle,
    required this.werte,
    this.notiz = '',
  });

  final DateTime am;
  final ChakraQuelle quelle;

  /// Chakra 1 to 7 and its points, 0 to 100. Can be empty for a note only.
  final Map<int, int> werte;
  final String notiz;

  ChakraGleichmass? get gleichmass => ChakraEngine.gleichmass(werte);
}

Map<int, int> _werte(Object? raw) {
  final out = <int, int>{};
  if (raw is! Map) return out;
  raw.forEach((k, v) {
    final n = int.tryParse('$k');
    if (n != null && n >= 1 && n <= 7 && v is num) {
      out[n] = v.round().clamp(0, 100);
    }
  });
  return out;
}

DateTime? _zeit(Object? raw) =>
    raw is DateTime ? raw : DateTime.tryParse('${raw ?? ''}');

/// Puts the three sources together. Pure, so it can be tested.
List<ChakraVerlaufEintrag> chakraVerlaufAus({
  List<String> scans = const [],
  List<Map<String, dynamic>> tageswerte = const [],
  List<Map<String, dynamic>> tagebuch = const [],
}) {
  final out = <ChakraVerlaufEintrag>[];
  for (final raw in scans) {
    final scan = parseChakraScan(raw);
    final at = scan?.at;
    if (scan == null || at == null) continue;
    out.add(ChakraVerlaufEintrag(
        am: at, quelle: ChakraQuelle.scan, werte: scan.scores));
  }
  for (final e in tageswerte) {
    final at = _zeit(e['timestamp']) ?? _zeit(e['date']);
    if (at == null) continue;
    out.add(ChakraVerlaufEintrag(
        am: at, quelle: ChakraQuelle.tageswert, werte: _werte(e['scores'])));
  }
  for (final e in tagebuch) {
    final at = _zeit(e['date']);
    if (at == null) continue;
    final notiz = '${e['note'] ?? ''}'.trim();
    final werte = _werte(e['chakraScores']);
    if (werte.isEmpty && notiz.isEmpty) continue;
    out.add(ChakraVerlaufEintrag(
        am: at, quelle: ChakraQuelle.tagebuch, werte: werte, notiz: notiz));
  }
  out.sort((a, b) => b.am.compareTo(a.am));
  return out;
}

/// Reads everything that is on this phone. A source that cannot be read is
/// left out; the others are still shown.
Future<List<ChakraVerlaufEintrag>> chakraVerlaufLaden() async {
  var scans = const <String>[];
  var tageswerte = const <Map<String, dynamic>>[];
  var tagebuch = const <Map<String, dynamic>>[];
  try {
    scans = (await SharedPreferences.getInstance())
            .getStringList('chakra_scans_v1') ??
        const [];
  } catch (_) {
    // Not readable: the other sources are still shown.
  }
  try {
    tageswerte = StorageService().getChakraHistory(3650);
  } catch (_) {
    // Not readable: the other sources are still shown.
  }
  try {
    tagebuch = await StorageService().getChakraJournalEntries();
  } catch (_) {
    // Not readable: the other sources are still shown.
  }
  return chakraVerlaufAus(
      scans: scans, tageswerte: tageswerte, tagebuch: tagebuch);
}

/// For tests: a scan as the scan screen stores it.
String chakraScanRoh(List<double> scores, DateTime at) => jsonEncode({
      'scores': {for (var i = 0; i < scores.length; i++) '${i + 1}': scores[i]},
      'ts': at.toIso8601String(),
    });
