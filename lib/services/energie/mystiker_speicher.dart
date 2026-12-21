// Quiz scoring and what stays on this phone: the last quiz result and the
// practices that were done.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../data/energie/mystiker.dart';
import '../../data/energie/mystiker_quiz.dart';
import '../../data/spirit_practice.dart';
import '../../utils/saved_entries.dart';

/// Share of the possible points for every voice, best first.
class MystikErgebnis {
  const MystikErgebnis(this.reihe, this.anteil);

  final List<String> reihe;

  /// 0 to 1 by id.
  final Map<String, double> anteil;

  String get erste => reihe.first;
  int prozent(String id) => ((anteil[id] ?? 0) * 100).round();
}

int _punkte(MystikAntwort a, String id) =>
    (a.erste == id ? 3 : 0) + (a.zweite == id ? 2 : 0);

/// [wahl] holds the chosen answer of every question. The points are measured
/// against the most a voice can get, so nobody wins by being asked for more
/// often. Same share: more points win, then the older voice.
MystikErgebnis mystikAuswertung(List<int> wahl) {
  assert(wahl.length == mystikFragen.length);
  final punkte = <String, int>{};
  final anteil = <String, double>{};
  for (final m in mystiker) {
    var hat = 0;
    var kann = 0;
    for (var i = 0; i < mystikFragen.length; i++) {
      final antworten = mystikFragen[i].antworten;
      hat += _punkte(antworten[wahl[i]], m.id);
      kann += antworten
          .map((a) => _punkte(a, m.id))
          .reduce((a, b) => a > b ? a : b);
    }
    punkte[m.id] = hat;
    anteil[m.id] = kann == 0 ? 0 : hat / kann;
  }
  final reihe = [for (final m in mystiker) m.id];
  final platz = {for (var i = 0; i < reihe.length; i++) reihe[i]: i};
  reihe.sort((a, b) {
    final nachAnteil = anteil[b]!.compareTo(anteil[a]!);
    if (nachAnteil != 0) return nachAnteil;
    final nachPunkten = punkte[b]!.compareTo(punkte[a]!);
    return nachPunkten != 0 ? nachPunkten : platz[a]!.compareTo(platz[b]!);
  });
  return MystikErgebnis(reihe, anteil);
}

/// A practice that was really done.
class MystikUebungsTag {
  const MystikUebungsTag(this.id, this.wann, this.sekunden);

  factory MystikUebungsTag.fromJson(Map<String, dynamic> j) => MystikUebungsTag(
      j['id'] as String,
      DateTime.parse(j['wann'] as String),
      j['sekunden'] as int);

  final String id;
  final DateTime wann;
  final int sekunden;

  Map<String, dynamic> toJson() =>
      {'id': id, 'wann': wann.toIso8601String(), 'sekunden': sekunden};
}

class MystikerSpeicher {
  static const quizKey = 'energie_mystiker_quiz';
  static const uebungKey = 'energie_mystiker_uebungen';

  /// The answers of the last quiz, null without one.
  static Future<List<int>?> quiz() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getStringList(quizKey);
    if (text == null || text.length != mystikFragen.length) return null;
    final wahl = <int>[];
    for (var i = 0; i < text.length; i++) {
      final n = int.tryParse(text[i]);
      if (n == null || n < 0 || n >= mystikFragen[i].antworten.length) {
        return null;
      }
      wahl.add(n);
    }
    return wahl;
  }

  static Future<bool> sichereQuiz(List<int> wahl) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setStringList(quizKey, [for (final n in wahl) '$n']);
  }

  /// Newest first.
  static Future<List<MystikUebungsTag>> uebungen() async {
    final prefs = await SharedPreferences.getInstance();
    return savedEntries(prefs, uebungKey, MystikUebungsTag.fromJson)
      ..sort((a, b) => b.wann.compareTo(a.wann));
  }

  /// Less than half a minute is a look inside, not a practice.
  static Future<bool> merkeUebung(String id, int sekunden,
      {DateTime? jetzt}) async {
    if (sekunden < 30) return false;
    final alle = await uebungen();
    final prefs = await SharedPreferences.getInstance();
    final neu = [
      MystikUebungsTag(id, jetzt ?? DateTime.now(), sekunden),
      ...alle,
    ].take(400);
    return prefs.setString(
        uebungKey, jsonEncode([for (final u in neu) u.toJson()]));
  }

  static int tageInFolge(List<MystikUebungsTag> alle, DateTime jetzt) =>
      practiceStreak([for (final u in alle) dayKey(u.wann)], jetzt);
}
