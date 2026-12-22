// Every finished practice of the Spirit tools in one list: which tool, how
// long, and the mood before and after. "Deine Praxis" reads it.
// Stays on this phone (SharedPreferences), works without login.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/spirit_practice.dart' show dayKey, practiceStreak;

class PraxisEintrag {
  const PraxisEintrag({
    required this.werkzeug,
    required this.wann,
    required this.minuten,
    this.vorher,
    this.nachher,
  });

  final String werkzeug;
  final DateTime wann;
  final int minuten;

  /// Mood 1 (sehr schwer) to 5 (sehr gut), null when skipped.
  final int? vorher;
  final int? nachher;

  /// Change of the mood, null without both values.
  int? get aenderung {
    final v = vorher, n = nachher;
    return v == null || n == null ? null : n - v;
  }

  Map<String, dynamic> toJson() => {
        'w': werkzeug,
        't': wann.toIso8601String(),
        'm': minuten,
        if (vorher != null) 'v': vorher,
        if (nachher != null) 'n': nachher,
      };

  static PraxisEintrag? fromJson(Object? j) {
    if (j is! Map) return null;
    final werkzeug = j['w'];
    final wann = DateTime.tryParse('${j['t']}');
    if (werkzeug is! String || werkzeug.isEmpty || wann == null) return null;
    int? stimmung(Object? x) => x is int && x >= 1 && x <= 5 ? x : null;
    final m = j['m'];
    return PraxisEintrag(
      werkzeug: werkzeug,
      wann: wann,
      minuten: m is int && m > 0 ? m : 0,
      vorher: stimmung(j['v']),
      nachher: stimmung(j['n']),
    );
  }
}

class SpiritPraxis {
  SpiritPraxis._();

  /// SharedPreferences key of the list. Never rename it.
  static const schluessel = 'spirit_praxis_v1';

  /// Oldest entries go first when the list grows past this.
  static const hoechstens = 3000;

  static Future<void> eintragen({
    required String werkzeug,
    required int minuten,
    int? stimmungVorher,
    int? stimmungNachher,
  }) async {
    int? stimmung(int? x) => x != null && x >= 1 && x <= 5 ? x : null;
    final neu = PraxisEintrag(
      werkzeug: werkzeug.trim().isEmpty ? 'Übung' : werkzeug.trim(),
      wann: DateTime.now(),
      minuten: minuten.clamp(0, 24 * 60),
      vorher: stimmung(stimmungVorher),
      nachher: stimmung(stimmungNachher),
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      final liste = _lesen(prefs)..add(neu);
      final rest = liste.length > hoechstens
          ? liste.sublist(liste.length - hoechstens)
          : liste;
      await prefs.setString(
          schluessel, jsonEncode([for (final e in rest) e.toJson()]));
    } catch (e) {
      // The practice itself worked; only the note in the list is missing.
      debugPrint('SpiritPraxis: $e');
    }
  }

  /// All entries, oldest first.
  static Future<List<PraxisEintrag>> alle() async {
    try {
      return _lesen(await SharedPreferences.getInstance());
    } catch (e) {
      debugPrint('SpiritPraxis: $e');
      return [];
    }
  }

  static List<PraxisEintrag> _lesen(SharedPreferences prefs) {
    final roh = prefs.getString(schluessel);
    if (roh == null || roh.isEmpty) return [];
    try {
      final j = jsonDecode(roh);
      if (j is! List) return [];
      return [
        for (final x in j)
          if (PraxisEintrag.fromJson(x) case final e?) e,
      ]..sort((a, b) => a.wann.compareTo(b.wann));
    } catch (_) {
      return [];
    }
  }
}

/// Name in "Deine Praxis" to the title of the Spirit tool that opens it.
/// Names missing here open nothing, so a renamed tool never breaks the list.
const praxisWerkzeugKachel = {
  'Meditation': 'Meditation',
  'Wim-Hof-Atmung': 'Meditation',
  'Geführte Meditation': 'Audio-Meditation',
  'Körperreise': 'Körperreise',
  'Atemmeister': 'Atemmeister',
  'Atem anhalten': 'Atem anhalten',
  'Atem und Herz': 'Atem und Herz',
  'Erdung': 'Erdung',
  'Mudras': 'Mudras',
  'Mantra-Praxis': 'Mantra-Praxis',
  'Galdr-Meditation': 'Galdr-Meditation',
  'Frequenzen': 'Frequenzen',
  'Frequenz-Generator': 'Frequenz-Generator',
  'Affirmationen': 'Affirmationen',
  'Trommel-Timer': 'Trommel-Timer',
  'Qigong und Tai Chi': 'Qigong und Tai Chi',
  'Reiki und Handauflegen': 'Reiki und Handauflegen',
  'Meridiane und Druckpunkte': 'Meridiane und Druckpunkte',
  'Lichtkreis': 'Lichtkreis',
  'Einschlafreisen': 'Einschlafreisen',
};

// ── Reine Auswertung, ohne Speicher (getestet) ─────────────────────────────

/// Days in a row with at least one practice, up to today (or up to
/// yesterday while today is still open).
int praxisSerie(List<PraxisEintrag> eintraege, DateTime jetzt) =>
    practiceStreak(eintraege.map((e) => dayKey(e.wann)), jetzt);

/// Monday 0:00 of the week of [d].
DateTime wochenBeginn(DateTime d) =>
    DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));

/// Minutes of the last [wochen] calendar weeks (Monday to Sunday), oldest
/// first, the running week last.
List<PraxisWoche> minutenJeWoche(
    List<PraxisEintrag> eintraege, DateTime jetzt,
    {int wochen = 4}) {
  final dieseWoche = wochenBeginn(jetzt);
  final starts = [
    for (var i = wochen - 1; i >= 0; i--)
      DateTime(dieseWoche.year, dieseWoche.month, dieseWoche.day - 7 * i),
  ];
  final summen = List<int>.filled(wochen, 0);
  for (final e in eintraege) {
    final w = wochenBeginn(e.wann);
    for (var i = 0; i < wochen; i++) {
      if (w.year == starts[i].year &&
          w.month == starts[i].month &&
          w.day == starts[i].day) {
        summen[i] += e.minuten;
      }
    }
  }
  return [
    for (var i = 0; i < wochen; i++) PraxisWoche(beginn: starts[i], minuten: summen[i]),
  ];
}

/// Tools you used most, most first; same count by name.
List<LieblingsUebung> lieblingsUebungen(
    List<PraxisEintrag> eintraege,
    {int hoechstens = 5}) {
  final anzahl = <String, int>{};
  final minuten = <String, int>{};
  for (final e in eintraege) {
    anzahl[e.werkzeug] = (anzahl[e.werkzeug] ?? 0) + 1;
    minuten[e.werkzeug] = (minuten[e.werkzeug] ?? 0) + e.minuten;
  }
  final namen = anzahl.keys.toList()
    ..sort((a, b) {
      final d = anzahl[b]! - anzahl[a]!;
      return d != 0 ? d : a.compareTo(b);
    });
  return [
    for (final n in namen.take(hoechstens))
      LieblingsUebung(werkzeug: n, anzahl: anzahl[n]!, minuten: minuten[n]!),
  ];
}

/// Least entries with mood before and after for an average.
const stimmungMindestens = 3;

class StimmungsWirkung {
  const StimmungsWirkung(this.werkzeug, this.anzahl, this.schnitt);

  final String werkzeug;

  /// Entries with mood before and after.
  final int anzahl;

  /// Average of after minus before, null below [stimmungMindestens].
  final double? schnitt;
}

/// Mood change per tool, only tools with at least one complete pair.
/// Tools with an average come first, best effect first.
List<StimmungsWirkung> stimmungsWirkung(List<PraxisEintrag> eintraege) {
  final werte = <String, List<int>>{};
  for (final e in eintraege) {
    final d = e.aenderung;
    if (d != null) (werte[e.werkzeug] ??= []).add(d);
  }
  final liste = [
    for (final MapEntry(key: name, value: d) in werte.entries)
      StimmungsWirkung(
        name,
        d.length,
        d.length < stimmungMindestens
            ? null
            : d.reduce((a, b) => a + b) / d.length,
      ),
  ];
  liste.sort((a, b) {
    final sa = a.schnitt, sb = b.schnitt;
    if (sa != null && sb != null) {
      final c = sb.compareTo(sa);
      return c != 0 ? c : a.werkzeug.compareTo(b.werkzeug);
    }
    if (sa != null) return -1;
    if (sb != null) return 1;
    final c = b.anzahl - a.anzahl;
    return c != 0 ? c : a.werkzeug.compareTo(b.werkzeug);
  });
  return liste;
}

/// "um 0,7 Stufen besser" – plain words for an average change.
String stimmungsText(double schnitt) {
  final betrag = schnitt.abs();
  final zahl = betrag.toStringAsFixed(1).replaceAll('.', ',');
  if (betrag < 0.05) return 'gleich geblieben';
  final stufe = zahl == '1,0' ? 'Stufe' : 'Stufen';
  return schnitt > 0 ? 'um $zahl $stufe besser' : 'um $zahl $stufe schwerer';
}

/// Minutes as "1 Minute", "25 Minuten", "2 Std. 5 Min.".
String minutenText(int m) {
  if (m == 1) return '1 Minute';
  if (m < 60) return '$m Minuten';
  final h = m ~/ 60, r = m % 60;
  return r == 0 ? '$h Std.' : '$h Std. $r Min.';
}

/// Minutes of practice in one week.
class PraxisWoche {
  const PraxisWoche({required this.beginn, required this.minuten});
  final DateTime beginn;
  final int minuten;
}

/// An exercise done often.
class LieblingsUebung {
  const LieblingsUebung(
      {required this.werkzeug, required this.anzahl, required this.minuten});
  final String werkzeug;
  final int anzahl;
  final int minuten;
}
