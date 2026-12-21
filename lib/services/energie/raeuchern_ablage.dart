// What somebody has at home and the mixtures they kept. Both stay in the
// local preferences of this phone.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../data/energie/raeuchern_daten.dart';

class GemerkteMischung {
  const GemerkteMischung(this.am, this.absicht, this.teile);
  final DateTime am;
  final Absicht absicht;
  final List<MischungsTeil> teile;
}

class RaeuchernAblage {
  const RaeuchernAblage._();

  static const _kVorrat = 'energie_raeuchern_vorrat';
  static const _kMischungen = 'energie_raeuchern_mischungen';
  static const _hoechstens = 50;

  static Future<Set<String>> vorrat() async {
    final ids =
        (await SharedPreferences.getInstance()).getStringList(_kVorrat) ?? [];
    return {
      for (final s in raeucherStoffe)
        if (ids.contains(s.id)) s.id,
    };
  }

  static Future<bool> setVorrat(Set<String> ids) async =>
      (await SharedPreferences.getInstance())
          .setStringList(_kVorrat, ids.toList()..sort());

  /// The newest first. A damaged entry is left out, the others stay.
  static Future<List<GemerkteMischung>> mischungen() async {
    final roh =
        (await SharedPreferences.getInstance()).getString(_kMischungen);
    if (roh == null) return [];
    final Object? liste;
    try {
      liste = jsonDecode(roh);
    } on FormatException {
      return [];
    }
    if (liste is! List) return [];
    final aus = <GemerkteMischung>[];
    for (final e in liste) {
      if (e is! Map) continue;
      final am = DateTime.tryParse('${e['am']}');
      final absicht = Absicht.values.asNameMap()['${e['absicht']}'];
      final teile = e['teile'];
      if (am == null || absicht == null || teile is! Map) continue;
      final gelesen = [
        for (final s in raeucherStoffe)
          if (teile[s.id] case final int n) MischungsTeil(s, n),
      ];
      if (gelesen.isNotEmpty) {
        aus.add(GemerkteMischung(am, absicht, gelesen));
      }
    }
    return aus..sort((a, b) => b.am.compareTo(a.am));
  }

  static Future<bool> _schreibe(Iterable<GemerkteMischung> liste) async =>
      (await SharedPreferences.getInstance()).setString(
          _kMischungen,
          jsonEncode([
            for (final m in liste.take(_hoechstens))
              {
                'am': m.am.toIso8601String(),
                'absicht': m.absicht.name,
                'teile': {for (final t in m.teile) t.stoff.id: t.teile},
              },
          ]));

  static Future<bool> merke(GemerkteMischung neu) async =>
      _schreibe([neu, ...await mischungen()]);

  static Future<bool> loesche(GemerkteMischung weg) async => _schreibe([
        for (final m in await mischungen())
          if (m.am != weg.am) m,
      ]);
}
