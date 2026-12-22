// One rule for every card of the day (Tarot, Lenormand, Rune, Götter):
// drawn once a day, then fixed until midnight. Every day is kept with the
// question and a note, so the tool can show its history.
// Everything stays in the local preferences of this phone.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/spirit_practice.dart' show dayKey;
import '../utils/saved_entries.dart';

/// The tools that know a card of the day.
enum TageskartenArt {
  tarot('Tarot'),
  lenormand('Lenormand'),
  rune('Rune'),
  goetter('Götter');

  const TageskartenArt(this.titel);

  /// Shown to the user.
  final String titel;

  String get schluessel => 'tageskarte_${name}_v1';
}

/// One drawn card of one day.
class TageskartenZug {
  const TageskartenZug({
    required this.tag,
    required this.karte,
    required this.gezogen,
    this.umgekehrt = false,
    this.frage = '',
    this.notiz = '',
  });

  /// Day as in [dayKey], e.g. "2026-12-22".
  final String tag;

  /// Name of the card, rune or deity.
  final String karte;
  final DateTime gezogen;
  final bool umgekehrt;
  final String frage;
  final String notiz;

  TageskartenZug mit({String? frage, String? notiz}) => TageskartenZug(
        tag: tag,
        karte: karte,
        gezogen: gezogen,
        umgekehrt: umgekehrt,
        frage: frage ?? this.frage,
        notiz: notiz ?? this.notiz,
      );

  Map<String, dynamic> toJson() => {
        'tag': tag,
        'karte': karte,
        'gezogen': gezogen.toUtc().toIso8601String(),
        'umgekehrt': umgekehrt,
        'frage': frage,
        'notiz': notiz,
      };

  /// Throws if the entry is damaged.
  factory TageskartenZug.fromJson(Map<String, dynamic> m) {
    final karte = '${m['karte'] ?? ''}';
    final tag = '${m['tag'] ?? ''}';
    if (karte.isEmpty || tag.length != 10) {
      throw const FormatException('card of the day');
    }
    return TageskartenZug(
      tag: tag,
      karte: karte,
      gezogen: DateTime.parse(m['gezogen'] as String).toLocal(),
      umgekehrt: m['umgekehrt'] == true,
      frage: '${m['frage'] ?? ''}',
      notiz: '${m['notiz'] ?? ''}',
    );
  }
}

/// The rule itself, without storage, so it can be tested.
class TageskartenRegel {
  const TageskartenRegel._();

  /// How many days are kept.
  static const hoechstens = 400;

  /// The card of [jetzt]'s day in [liste], null if none was drawn yet.
  static TageskartenZug? vonHeute(
      List<TageskartenZug> liste, DateTime jetzt) {
    final tag = dayKey(jetzt);
    for (final z in liste) {
      if (z.tag == tag) return z;
    }
    return null;
  }

  /// Adds [neu] unless a card of that day already exists. Returns the list
  /// (newest first) and the card that counts for the day: the old one, if
  /// there was one. Drawing again on the same day never changes the card.
  static (List<TageskartenZug>, TageskartenZug) eintragen(
      List<TageskartenZug> liste, TageskartenZug neu) {
    for (final z in liste) {
      if (z.tag == neu.tag) return (liste, z);
    }
    final out = [neu, ...liste]..sort((a, b) => b.tag.compareTo(a.tag));
    return (out.take(hoechstens).toList(), neu);
  }

  /// Replaces question and note of the card of [tag].
  static List<TageskartenZug> aendere(List<TageskartenZug> liste, String tag,
          {String? frage, String? notiz}) =>
      [
        for (final z in liste)
          z.tag == tag ? z.mit(frage: frage, notiz: notiz) : z,
      ];
}

class Tageskarte {
  const Tageskarte._();

  /// All days of one tool, the newest first.
  static Future<List<TageskartenZug>> verlauf(TageskartenArt art) async =>
      savedEntries(await SharedPreferences.getInstance(), art.schluessel,
          TageskartenZug.fromJson)
        ..sort((a, b) => b.tag.compareTo(a.tag));

  static Future<bool> _schreibe(
          TageskartenArt art, List<TageskartenZug> l) async =>
      (await SharedPreferences.getInstance()).setString(
          art.schluessel, jsonEncode([for (final z in l) z.toJson()]));

  /// The card of today, null if none was drawn yet.
  static Future<TageskartenZug?> heute(TageskartenArt art,
          {DateTime? jetzt}) async =>
      TageskartenRegel.vonHeute(
          await verlauf(art), jetzt ?? DateTime.now());

  /// Keeps [karte] as the card of today. If one was drawn today already,
  /// that one is returned unchanged: one card per day.
  static Future<TageskartenZug> ziehe(
    TageskartenArt art, {
    required String karte,
    bool umgekehrt = false,
    String frage = '',
    DateTime? jetzt,
  }) async {
    final now = jetzt ?? DateTime.now();
    final neu = TageskartenZug(
      tag: dayKey(now),
      karte: karte,
      gezogen: now,
      umgekehrt: umgekehrt,
      frage: frage.trim(),
    );
    final (liste, zug) = TageskartenRegel.eintragen(await verlauf(art), neu);
    if (identical(zug, neu)) await _schreibe(art, liste);
    return zug;
  }

  /// Saves question and note of one day. False if the phone did not accept
  /// it.
  static Future<bool> notiere(TageskartenArt art, String tag,
          {String? frage, String? notiz}) async =>
      _schreibe(
          art,
          TageskartenRegel.aendere(await verlauf(art), tag,
              frage: frage?.trim(), notiz: notiz?.trim()));
}
