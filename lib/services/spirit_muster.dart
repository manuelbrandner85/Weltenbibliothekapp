// "Deine Muster": every result a Spirit tool shows is noted here, only on
// this phone. Recurring themes across tools are then put side by side.
// Stored only on the device; it can be deleted one by one or all. The
// Götter-Dialog sends the latest results only with the reader's consent.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class MusterEintrag {
  const MusterEintrag({
    required this.tool,
    required this.label,
    required this.wert,
    required this.thema,
    required this.am,
  });

  /// Spirit tool, e.g. "Numerologie".
  final String tool;

  /// What was computed, e.g. "Lebenszahl".
  final String label;
  final String wert;

  /// Theme the tradition links to the value, e.g. "Freiheit". Empty if none.
  final String thema;
  final DateTime am;

  String get schluessel => '$tool|$label';

  Map<String, dynamic> toJson() => {
        'tool': tool,
        'label': label,
        'wert': wert,
        'thema': thema,
        'am': am.toIso8601String(),
      };

  static MusterEintrag? fromJson(Object? j) {
    if (j is! Map) return null;
    final am = DateTime.tryParse('${j['am']}');
    final tool = '${j['tool'] ?? ''}';
    if (am == null || tool.isEmpty) return null;
    return MusterEintrag(
      tool: tool,
      label: '${j['label'] ?? ''}',
      wert: '${j['wert'] ?? ''}',
      thema: '${j['thema'] ?? ''}',
      am: am,
    );
  }
}

/// Themes traditions link to numbers (Pythagorean numerology).
const zahlThemen = {
  1: 'Neubeginn',
  2: 'Verbindung',
  3: 'Ausdruck',
  4: 'Ordnung',
  5: 'Freiheit',
  6: 'Fürsorge',
  7: 'Innenschau',
  8: 'Kraft',
  9: 'Abschluss',
  11: 'Eingebung',
  22: 'Aufbau',
  33: 'Hingabe',
};

/// Themes of the twelve signs, from their element and mode.
const zeichenThemen = {
  'Widder': 'Neubeginn',
  'Stier': 'Ordnung',
  'Zwillinge': 'Ausdruck',
  'Krebs': 'Fürsorge',
  'Löwe': 'Ausdruck',
  'Jungfrau': 'Ordnung',
  'Waage': 'Verbindung',
  'Skorpion': 'Wandel',
  'Schütze': 'Freiheit',
  'Steinbock': 'Kraft',
  'Wassermann': 'Freiheit',
  'Fische': 'Eingebung',
};

const chakraThemen = {
  'Wurzel': 'Ordnung',
  'Sakral': 'Verbindung',
  'Solarplexus': 'Kraft',
  'Herz': 'Fürsorge',
  'Hals': 'Ausdruck',
  'Stirn': 'Eingebung',
  'Krone': 'Hingabe',
};

/// Theme for a value shown by a tool, or empty.
String themaFuer(String wert) {
  final v = wert.trim();
  final n = int.tryParse(v);
  if (n != null) return zahlThemen[n] ?? '';
  final leading = RegExp(r'^(\d{1,2})\b').firstMatch(v);
  if (leading != null) {
    return zahlThemen[int.parse(leading.group(1)!)] ?? '';
  }
  for (final e in zeichenThemen.entries) {
    if (v.contains(e.key)) return e.value;
  }
  for (final e in chakraThemen.entries) {
    if (v.contains(e.key)) return e.value;
  }
  return '';
}

/// One theme that comes up in several results.
class MusterThema {
  const MusterThema(this.thema, this.eintraege);
  final String thema;
  final List<MusterEintrag> eintraege;

  int get anzahl => eintraege.length;
  Set<String> get tools => {for (final e in eintraege) e.tool};

  /// Recurring: at least twice, from at least two tools.
  bool get wiederkehrend => anzahl >= 2 && tools.length >= 2;
}

/// Latest result per tool and label, grouped by theme; strongest first.
List<MusterThema> musterAuswerten(List<MusterEintrag> alle) {
  final latest = <String, MusterEintrag>{};
  for (final e in alle) {
    final had = latest[e.schluessel];
    if (had == null || e.am.isAfter(had.am)) latest[e.schluessel] = e;
  }
  final byTheme = <String, List<MusterEintrag>>{};
  for (final e in latest.values) {
    if (e.thema.isEmpty) continue;
    byTheme.putIfAbsent(e.thema, () => []).add(e);
  }
  final out = [
    for (final e in byTheme.entries) MusterThema(e.key, e.value),
  ];
  out.sort((a, b) {
    final c = b.tools.length.compareTo(a.tools.length);
    return c != 0 ? c : b.anzahl.compareTo(a.anzahl);
  });
  return out;
}

class SpiritMusterLog {
  SpiritMusterLog._();

  static const key = 'spirit_muster_v1';
  static const max = 300;

  static Future<List<MusterEintrag>> laden() async {
    final raw = (await SharedPreferences.getInstance()).getString(key);
    if (raw == null) return [];
    try {
      final out = <MusterEintrag>[];
      for (final j in jsonDecode(raw) as List) {
        final e = MusterEintrag.fromJson(j);
        if (e != null) out.add(e);
      }
      return out;
    } catch (_) {
      return [];
    }
  }

  static Future<void> _speichern(List<MusterEintrag> list) async {
    final from = list.length > max ? list.length - max : 0;
    await (await SharedPreferences.getInstance()).setString(
        key, jsonEncode([for (final e in list.skip(from)) e.toJson()]));
  }

  /// Notes a result. The same tool, label and value on the same day is
  /// noted once.
  static Future<void> merken(String tool, String label, String wert,
      {String? thema, DateTime? am}) async {
    if (tool.isEmpty || wert.trim().isEmpty) return;
    final when = am ?? DateTime.now();
    final list = await laden();
    list.removeWhere((e) =>
        e.tool == tool &&
        e.label == label &&
        e.wert == wert &&
        e.am.year == when.year &&
        e.am.month == when.month &&
        e.am.day == when.day);
    list.add(MusterEintrag(
      tool: tool,
      label: label,
      wert: wert,
      thema: thema ?? themaFuer(wert),
      am: when,
    ));
    await _speichern(list);
  }

  static Future<void> entfernen(MusterEintrag e) async {
    final list = await laden();
    list.removeWhere((x) =>
        x.tool == e.tool &&
        x.label == e.label &&
        x.wert == e.wert &&
        x.am == e.am);
    await _speichern(list);
  }

  static Future<void> alleLoeschen() async =>
      (await SharedPreferences.getInstance()).remove(key);
}
