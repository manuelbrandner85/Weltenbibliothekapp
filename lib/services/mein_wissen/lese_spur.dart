// The private reading trace and the feedback for recommendations.
//
// Both live only on this phone (SharedPreferences). Nothing is sent to a
// server. The screens show everything that is stored and have a button to
// delete it; recording can be paused.
//
//   LeseSpur.merke(...)      remember an opened page (lesson, book, article,
//                            entry of the search)
//   LeseSpur.alle()          newest first
//   Vorlieben.passt(...)     "Passt" / "Nicht für mich" on a recommendation

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'wissen_worte.dart';

class SpurEintrag {
  const SpurEintrag({
    required this.quelle,
    required this.id,
    required this.titel,
    required this.welt,
    required this.zeit,
    this.worte = '',
    this.ort,
  });

  /// Source of the search register, 'buch' for a book, 'ort' for a page of
  /// the library memory.
  final String quelle;
  final String id;
  final String titel;
  final String welt;
  final DateTime zeit;

  /// A few key words of the text, never the text itself.
  final String worte;

  /// Where a page of the library memory lives (WissenOrt as JSON).
  final Map<String, dynamic>? ort;

  String get schluessel => '$quelle|$id';

  Map<String, dynamic> toJson() => {
        'q': quelle,
        'i': id,
        't': titel,
        'w': welt,
        'z': zeit.toIso8601String(),
        if (worte.isNotEmpty) 'k': worte,
        if (ort != null) 'o': ort,
      };

  static SpurEintrag? fromJson(Object? j) {
    if (j is! Map) return null;
    final zeit = DateTime.tryParse('${j['z'] ?? ''}');
    final titel = '${j['t'] ?? ''}'.trim();
    if (zeit == null || titel.isEmpty) return null;
    final o = j['o'];
    return SpurEintrag(
      quelle: '${j['q'] ?? ''}',
      id: '${j['i'] ?? ''}',
      titel: titel,
      welt: '${j['w'] ?? ''}',
      zeit: zeit,
      worte: '${j['k'] ?? ''}',
      ort: o is Map ? Map<String, dynamic>.from(o) : null,
    );
  }
}

/// Key words to keep from a text: at most twelve, as one line.
String spurWorte(String text) =>
    wichtigeWorte(text, hoechstens: 12).map((w) => w.anzeige).join(' ');

class LeseSpur {
  LeseSpur._();

  static const _key = 'mein_wissen_spur_v1';
  static const _pauseKey = 'mein_wissen_spur_pause';
  static const hoechstens = 400;

  /// Opening the same page again within this time only moves it to the top.
  static const _gleich = Duration(minutes: 30);

  static Future<List<SpurEintrag>> alle() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw == null || raw.isEmpty) return const [];
      final list = jsonDecode(raw);
      if (list is! List) return const [];
      return [
        for (final j in list)
          if (SpurEintrag.fromJson(j) case final e?) e,
      ];
    } catch (_) {
      return const [];
    }
  }

  static Future<void> _speichern(List<SpurEintrag> e) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode([for (final x in e.take(hoechstens)) x.toJson()]));
  }

  static Future<bool> pausiert() async {
    try {
      return (await SharedPreferences.getInstance()).getBool(_pauseKey) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> setzePausiert(bool an) async =>
      (await SharedPreferences.getInstance()).setBool(_pauseKey, an);

  /// Remembers an opened page. Does nothing while recording is paused.
  /// Never throws: the trace must not disturb reading.
  static Future<void> merke({
    required String quelle,
    required String id,
    required String titel,
    required String welt,
    String text = '',
    Map<String, dynamic>? ort,
    DateTime? jetzt,
  }) async {
    try {
      if (titel.trim().isEmpty || await pausiert()) return;
      final now = jetzt ?? DateTime.now();
      final neu = SpurEintrag(
        quelle: quelle,
        id: id,
        titel: titel.trim(),
        welt: welt,
        zeit: now,
        worte: spurWorte(text),
        ort: ort,
      );
      final alt = await alle();
      final rest = <SpurEintrag>[];
      for (final e in alt) {
        final gleich = e.schluessel == neu.schluessel &&
            now.difference(e.zeit).abs() < _gleich;
        if (!gleich) rest.add(e);
      }
      await _speichern([neu, ...rest]);
    } catch (_) {
      // Reading goes on without the trace.
    }
  }

  /// Removes one theme word from every entry of the trace.
  static Future<void> vergissWort(String norm) async {
    try {
      final alt = await alle();
      await _speichern([
        for (final e in alt)
          SpurEintrag(
            quelle: e.quelle,
            id: e.id,
            titel: e.titel,
            welt: e.welt,
            zeit: e.zeit,
            worte: e.worte
                .split(' ')
                .where((w) => w.isNotEmpty && wortStamm(w) != norm)
                .join(' '),
            ort: e.ort,
          ),
      ]);
    } catch (_) {
      // Nothing stored.
    }
  }

  static Future<void> entferne(SpurEintrag e) async {
    final rest = [
      for (final x in await alle())
        if (!(x.schluessel == e.schluessel && x.zeit == e.zeit)) x,
    ];
    await _speichern(rest);
  }

  static Future<void> loeschen() async =>
      (await SharedPreferences.getInstance()).remove(_key);
}

/// What the person said about recommendations. Theme key -> factor, and
/// entries that should not come again.
class Vorlieben {
  Vorlieben._();

  static const _themenKey = 'mein_wissen_vorlieben_v1';
  static const _ablehnKey = 'mein_wissen_abgelehnt_v1';

  static Future<Map<String, double>> themen() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_themenKey);
      if (raw == null) return const {};
      final m = jsonDecode(raw);
      if (m is! Map) return const {};
      return {
        for (final e in m.entries)
          if (e.value is num) '${e.key}': (e.value as num).toDouble(),
      };
    } catch (_) {
      return const {};
    }
  }

  static Future<Set<String>> abgelehnt() async {
    try {
      return ((await SharedPreferences.getInstance())
                  .getStringList(_ablehnKey) ??
              const <String>[])
          .toSet();
    } catch (_) {
      return <String>{};
    }
  }

  /// "Passt": themes count more. "Nicht für mich": themes count less and
  /// the entry does not come again. Factors stay between 0.2 and 3.
  static Future<void> rueckmeldung(
      String schluessel, List<String> themenKeys, bool passt) async {
    final prefs = await SharedPreferences.getInstance();
    final m = Map<String, double>.from(await themen());
    for (final t in themenKeys) {
      final alt = m[t] ?? 1;
      m[t] = (passt ? alt * 1.5 : alt * 0.5).clamp(0.2, 3.0).toDouble();
    }
    await prefs.setString(_themenKey, jsonEncode(m));
    if (!passt) {
      final liste = {...await abgelehnt(), schluessel}.toList();
      await prefs.setStringList(_ablehnKey, liste);
    }
  }

  /// Forget a theme: factor 0 hides it from the profile and the
  /// suggestions until feedback counts it again. "Löschen" clears all.
  static Future<void> vergiss(String themaKey) async {
    final m = Map<String, double>.from(await themen())..[themaKey] = 0;
    await (await SharedPreferences.getInstance())
        .setString(_themenKey, jsonEncode(m));
  }

  static Future<void> loeschen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_themenKey);
    await prefs.remove(_ablehnKey);
  }
}
