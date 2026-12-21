// What the reader thinks about the cases. Stays on this phone.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../data/energie/heilmethoden_modell.dart';

enum HeilUrteil {
  dran('Da ist etwas dran'),
  offen('Ich lasse es offen'),
  nein('Überzeugt mich nicht');

  const HeilUrteil(this.label);
  final String label;
}

/// Own answers to the five questions and the verdict on one case.
class HeilStand {
  const HeilStand({this.antworten = const {}, this.urteil});

  factory HeilStand.fromJson(Map<String, dynamic> j) {
    final antworten = <int, HeilAntwort>{};
    final roh = j['antworten'];
    if (roh is Map) {
      for (final e in roh.entries) {
        final nr = int.tryParse('${e.key}');
        final a = HeilAntwort.values.asNameMap()['${e.value}'];
        if (nr != null && nr >= 0 && nr < heilFragen.length && a != null) {
          antworten[nr] = a;
        }
      }
    }
    return HeilStand(
      antworten: antworten,
      urteil: HeilUrteil.values.asNameMap()['${j['urteil']}'],
    );
  }

  final Map<int, HeilAntwort> antworten;
  final HeilUrteil? urteil;

  bool get fertig => antworten.length == heilFragen.length;

  HeilStand mitAntwort(int nr, HeilAntwort a) =>
      HeilStand(antworten: {...antworten, nr: a}, urteil: urteil);

  HeilStand mitUrteil(HeilUrteil u) =>
      HeilStand(antworten: antworten, urteil: u);

  /// How many answers agree with what the sources say.
  int treffer(HeilFall fall) => [
        for (final e in antworten.entries)
          if (fall.befunde[e.key].antwort == e.value) e,
      ].length;

  Map<String, dynamic> toJson() => {
        'antworten': {
          for (final e in antworten.entries) '${e.key}': e.value.name,
        },
        if (urteil != null) 'urteil': urteil!.name,
      };
}

class HeilSpeicher {
  static const key = 'energie_heilmethoden_stand';

  static Future<Map<String, HeilStand>> lade() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(key);
    if (text == null) return {};
    try {
      final j = jsonDecode(text);
      if (j is! Map) return {};
      return {
        for (final e in j.entries)
          if (e.value is Map)
            '${e.key}':
                HeilStand.fromJson(Map<String, dynamic>.from(e.value as Map)),
      };
    } on FormatException {
      return {};
    }
  }

  static Future<bool> sichere(String fall, HeilStand stand) async {
    final alle = await lade();
    alle[fall] = stand;
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(
        key, jsonEncode({for (final e in alle.entries) e.key: e.value.toJson()}));
  }

  /// Starts the five questions of a case again and forgets the verdict.
  static Future<bool> vergiss(String fall) => sichere(fall, const HeilStand());
}
