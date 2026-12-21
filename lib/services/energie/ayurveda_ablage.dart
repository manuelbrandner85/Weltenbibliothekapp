// Finished questionnaires and the one that was started. Everything stays in
// the local preferences of this phone.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../data/energie/ayurveda_fragen.dart';

class AyurvedaEintrag {
  const AyurvedaEintrag(this.am, this.antworten);
  final DateTime am;
  final Map<String, Dosha> antworten;

  DoshaErgebnis get ergebnis => DoshaErgebnis.aus(antworten);
}

class AyurvedaAblage {
  const AyurvedaAblage._();

  static const _kFertig = 'energie_ayurveda_ergebnisse';
  static const _kOffen = 'energie_ayurveda_offen';
  static const _hoechstens = 60;

  static Map<String, String> _alsJson(Map<String, Dosha> a) =>
      {for (final e in a.entries) e.key: e.value.name};

  /// Only answers to questions that still exist.
  static Map<String, Dosha> _ausJson(Object? json) {
    if (json is! Map) return {};
    final namen = Dosha.values.asNameMap();
    return {
      for (final f in doshaFragen)
        if (namen['${json[f.id]}'] case final d?) f.id: d,
    };
  }

  static Object? _lies(String? roh) {
    if (roh == null) return null;
    try {
      return jsonDecode(roh);
    } on FormatException {
      return null;
    }
  }

  /// The newest first. A damaged entry is left out, the others stay.
  static Future<List<AyurvedaEintrag>> alle() async {
    final roh = (await SharedPreferences.getInstance()).getString(_kFertig);
    final liste = _lies(roh);
    if (liste is! List) return [];
    final aus = <AyurvedaEintrag>[];
    for (final e in liste) {
      if (e is! Map) continue;
      final am = DateTime.tryParse('${e['am']}');
      final antworten = _ausJson(e['antworten']);
      if (am != null && antworten.isNotEmpty) {
        aus.add(AyurvedaEintrag(am, antworten));
      }
    }
    return aus..sort((a, b) => b.am.compareTo(a.am));
  }

  static Future<bool> _schreibe(Iterable<AyurvedaEintrag> liste) async =>
      (await SharedPreferences.getInstance()).setString(
          _kFertig,
          jsonEncode([
            for (final e in liste.take(_hoechstens))
              {
                'am': e.am.toIso8601String(),
                'antworten': _alsJson(e.antworten),
              },
          ]));

  /// Keeps the result and clears the started questionnaire.
  static Future<bool> merke(AyurvedaEintrag neu) async {
    final ok = await _schreibe([neu, ...await alle()]);
    if (ok) await setOffen({});
    return ok;
  }

  static Future<bool> loesche(AyurvedaEintrag weg) async =>
      _schreibe([
        for (final e in await alle())
          if (e.am != weg.am) e,
      ]);

  /// Answers of a questionnaire that was not finished.
  static Future<Map<String, Dosha>> offen() async => _ausJson(
      _lies((await SharedPreferences.getInstance()).getString(_kOffen)));

  static Future<bool> setOffen(Map<String, Dosha> antworten) async {
    final prefs = await SharedPreferences.getInstance();
    return antworten.isEmpty
        ? prefs.remove(_kOffen)
        : prefs.setString(_kOffen, jsonEncode(_alsJson(antworten)));
  }
}
