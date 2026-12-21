// Finished sessions of a guided practice (Reiki, Qigong). They stay in the
// local preferences of this phone, nothing is sent anywhere.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../meditation_stats.dart';

class UebungsEintrag {
  const UebungsEintrag({
    required this.am,
    required this.art,
    required this.sekunden,
  });

  final DateTime am;

  /// What was practised, as shown to the user.
  final String art;
  final int sekunden;

  int get minuten => (sekunden / 60).round();

  Map<String, Object> toJson() =>
      {'am': am.toIso8601String(), 'art': art, 's': sekunden};

  static UebungsEintrag? fromJson(Object? json) {
    if (json is! Map) return null;
    final am = DateTime.tryParse('${json['am']}');
    final sekunden = json['s'];
    if (am == null || sekunden is! int || sekunden <= 0) return null;
    return UebungsEintrag(am: am, art: '${json['art']}', sekunden: sekunden);
  }
}

class UebungsProtokoll {
  const UebungsProtokoll(this.schluessel);

  static const reiki = UebungsProtokoll('energie_reiki_sitzungen');
  static const qigong = UebungsProtokoll('energie_qigong_sitzungen');

  /// Shorter visits are a look inside, not a session.
  static const mindestSekunden = 60;
  static const _hoechstens = 500;

  final String schluessel;

  /// The newest first. A damaged entry is left out, the others stay.
  Future<List<UebungsEintrag>> alle() async {
    final raw = (await SharedPreferences.getInstance()).getString(schluessel);
    if (raw == null) return [];
    try {
      final liste = jsonDecode(raw);
      if (liste is! List) return [];
      return [for (final e in liste) UebungsEintrag.fromJson(e)]
          .whereType<UebungsEintrag>()
          .toList()
        ..sort((a, b) => b.am.compareTo(a.am));
    } on FormatException {
      return [];
    }
  }

  /// Returns false if the session was too short or could not be stored.
  Future<bool> merke(String art, int sekunden, {DateTime? am}) async {
    if (sekunden < mindestSekunden) return false;
    final neu = UebungsEintrag(
        am: am ?? DateTime.now(), art: art, sekunden: sekunden);
    final liste = [neu, ...await alle()].take(_hoechstens);
    return (await SharedPreferences.getInstance()).setString(
        schluessel, jsonEncode([for (final e in liste) e.toJson()]));
  }
}

class UebungsBilanz {
  const UebungsBilanz(this.anzahl, this.minuten, this.tageAmStueck);

  factory UebungsBilanz.aus(List<UebungsEintrag> liste, DateTime jetzt) =>
      UebungsBilanz(
        liste.length,
        (liste.fold<int>(0, (s, e) => s + e.sekunden) / 60).round(),
        daysInARow([for (final e in liste) e.am], jetzt),
      );

  final int anzahl;
  final int minuten;
  final int tageAmStueck;

  /// Plain sentence for the page, null before the first session.
  String? get satz {
    if (anzahl == 0) return null;
    final mal = anzahl == 1 ? '1 Mal' : '$anzahl Mal';
    final min = minuten == 1 ? '1 Minute' : '$minuten Minuten';
    final reihe = switch (tageAmStueck) {
      0 => 'Heute ist ein guter Tag, um wieder anzufangen.',
      1 => 'Du bist seit 1 Tag dabei.',
      final n => 'Du bist $n Tage am Stück dabei.',
    };
    return 'Du hast $mal geübt, zusammen $min. $reihe';
  }
}
