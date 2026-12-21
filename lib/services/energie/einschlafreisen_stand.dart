// Remembers where each bedtime story stopped, and how long it may play.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

enum SchlafTimer {
  geschichte('Bis zum Ende', 0),
  m15('15 Min.', 15),
  m30('30 Min.', 30),
  m45('45 Min.', 45),
  m60('60 Min.', 60);

  const SchlafTimer(this.titel, this.minuten);
  final String titel;
  final int minuten;
}

/// Volume of the background: full, then silent over the last minute.
/// Without a timer [uebrig] is null.
double schlafAnteil(int? uebrig) =>
    uebrig == null ? 1 : (uebrig / 60).clamp(0.0, 1.0);

class EinschlafStand {
  const EinschlafStand({this.stellen = const {}, this.zuletzt});

  /// Story id and the paragraph to go on with.
  final Map<String, int> stellen;

  /// Story heard last, while it is not finished.
  final String? zuletzt;

  int stelle(String id) => stellen[id] ?? 0;

  /// Stopped at paragraph [absatz] of [anzahl]. At the start or at the end
  /// there is nothing to remember.
  EinschlafStand bei(String id, int absatz, int anzahl) {
    final neu = {...stellen}..remove(id);
    final mitten = absatz > 0 && absatz < anzahl;
    if (mitten) neu[id] = absatz;
    return EinschlafStand(
      stellen: neu,
      zuletzt: mitten ? id : (zuletzt == id ? null : zuletzt),
    );
  }

  static const _key = 'einschlafreisen_stand_v1';

  static Future<EinschlafStand> laden() async {
    final p = await SharedPreferences.getInstance();
    try {
      final j = jsonDecode(p.getString(_key) ?? '{}') as Map;
      return EinschlafStand(
        stellen: {
          for (final e in (j['stellen'] as Map? ?? const {}).entries)
            if (e.value is int) '${e.key}': e.value as int,
        },
        zuletzt: j['zuletzt'] as String?,
      );
    } catch (_) {
      return const EinschlafStand();
    }
  }

  Future<bool> speichern() async {
    final p = await SharedPreferences.getInstance();
    return p.setString(
        _key, jsonEncode({'stellen': stellen, 'zuletzt': zuletzt}));
  }
}
