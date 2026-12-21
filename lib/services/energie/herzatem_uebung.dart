// Rhythm of the breathing exercise and the history of "Atem und Herz".
// Everything stays on the phone.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Where the breath is right now.
class AtemStand {
  const AtemStand({
    required this.zug,
    required this.ein,
    required this.anteil,
  });

  /// Number of the breath, from 0.
  final int zug;
  final bool ein;

  /// How much of this phase is over, from 0 to 1.
  final double anteil;

  /// How full the lungs are, from 0 to 1.
  double get fuelle => ein ? anteil : 1 - anteil;
}

/// Where the breath is after [vergangen] with [proMinute] breaths a minute.
/// [einTeil] is the part of a breath that goes in, 0.5 means equal.
AtemStand atemStand(Duration vergangen, double proMinute, double einTeil) {
  final zugMs = 60000 / proMinute;
  final ms = vergangen.inMicroseconds / 1000;
  final zug = (ms / zugMs).floor();
  final imZug = ms - zug * zugMs;
  final einMs = zugMs * einTeil;
  final ein = imZug < einMs;
  final anteil = ein ? imZug / einMs : (imZug - einMs) / (zugMs - einMs);
  return AtemStand(zug: zug, ein: ein, anteil: anteil.clamp(0.0, 1.0));
}

/// Seconds as people read them: "5" or "4,3".
String sekundenText(double s) {
  final t = s.toStringAsFixed(1);
  return t.endsWith('.0')
      ? t.substring(0, t.length - 2)
      : t.replaceAll('.', ',');
}

/// How a pulse was taken.
enum PulsArt {
  brust('mit dem Handy auf der Brust gemessen'),
  tippen('mitgetippt'),
  eingabe('selbst eingetragen');

  const PulsArt(this.text);
  final String text;
}

class HerzatemEintrag {
  const HerzatemEintrag({
    required this.zeit,
    required this.minuten,
    required this.proMinute,
    this.vorher,
    this.nachher,
    this.artVorher,
    this.artNachher,
  });

  final DateTime zeit;
  final int minuten;
  final double proMinute;
  final int? vorher;
  final int? nachher;
  final PulsArt? artVorher;
  final PulsArt? artNachher;

  /// Change of the pulse, null without two values.
  int? get aenderung =>
      vorher == null || nachher == null ? null : nachher! - vorher!;

  Map<String, Object?> toJson() => {
        'zeit': zeit.toIso8601String(),
        'minuten': minuten,
        'proMinute': proMinute,
        'vorher': vorher,
        'nachher': nachher,
        'artVorher': artVorher?.name,
        'artNachher': artNachher?.name,
      };

  /// Null if the stored entry is damaged.
  static HerzatemEintrag? ausJson(Object? j) {
    if (j is! Map) return null;
    final zeit = DateTime.tryParse('${j['zeit']}');
    final minuten = j['minuten'];
    final pro = j['proMinute'];
    if (zeit == null || minuten is! num || pro is! num) return null;
    int? puls(Object? v) => v is num && v >= 25 && v <= 240 ? v.round() : null;
    PulsArt? art(Object? v) =>
        PulsArt.values.where((a) => a.name == v).firstOrNull;
    return HerzatemEintrag(
      zeit: zeit,
      minuten: minuten.round(),
      proMinute: pro.toDouble(),
      vorher: puls(j['vorher']),
      nachher: puls(j['nachher']),
      artVorher: art(j['artVorher']),
      artNachher: art(j['artNachher']),
    );
  }
}

/// What the numbers say, without promising anything.
String herzatemDeutung(HerzatemEintrag e) {
  final d = e.aenderung;
  if (d == null) {
    return 'Du hast ${e.minuten} Minuten langsam geatmet. Ohne Puls vorher und '
        'nachher gibt es keinen Vergleich, und das macht nichts. Spür nach: '
        'Ist dein Atem ruhiger als vorhin?';
  }
  if (d <= -3) {
    return 'Dein Puls ging von ${e.vorher} auf ${e.nachher} Schläge herunter. '
        'Langsames Atmen und ruhiges Sitzen wirken hier zusammen.';
  }
  if (d < 3) {
    return 'Dein Puls blieb fast gleich: vorher ${e.vorher}, nachher '
        '${e.nachher}. Das ist normal, vor allem wenn du schon ruhig '
        'angefangen hast.';
  }
  return 'Dein Puls war nachher etwas höher: vorher ${e.vorher}, nachher '
      '${e.nachher}. Das passiert leicht, wenn du dich bewegt oder dich beim '
      'Atmen angestrengt hast. Eine einzelne Messung sagt wenig.';
}

class HerzatemSpeicher {
  HerzatemSpeicher._();

  static const _schluessel = 'energie_herzatem_v1';
  static const _hoechstens = 200;

  /// Newest first.
  static Future<List<HerzatemEintrag>> laden() async {
    final p = await SharedPreferences.getInstance();
    return lesen(p.getString(_schluessel));
  }

  static List<HerzatemEintrag> lesen(String? roh) {
    if (roh == null || roh.isEmpty) return [];
    try {
      final liste = jsonDecode(roh);
      if (liste is! List) return [];
      return liste
          .map(HerzatemEintrag.ausJson)
          .whereType<HerzatemEintrag>()
          .toList()
        ..sort((a, b) => b.zeit.compareTo(a.zeit));
    } on FormatException {
      return [];
    }
  }

  static Future<List<HerzatemEintrag>> dazu(HerzatemEintrag e) async {
    final alle = [e, ...await laden()].take(_hoechstens).toList();
    await _schreiben(alle);
    return alle;
  }

  static Future<List<HerzatemEintrag>> weg(HerzatemEintrag e) async {
    final alle = [
      for (final a in await laden())
        if (a.zeit != e.zeit) a,
    ];
    await _schreiben(alle);
    return alle;
  }

  static Future<void> _schreiben(List<HerzatemEintrag> alle) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
        _schluessel, jsonEncode([for (final e in alle) e.toJson()]));
  }
}
