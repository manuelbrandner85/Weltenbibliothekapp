// Test questions of the lessons and of the final tests.
//
// Two spellings exist in the database: lessons store `question` and
// `correct_index`, the module workshop wrote `answer_index` and the final
// tests store `q` and `correct`. This file reads all of them. A question
// without a valid solution is left out instead of scoring a wrong answer.

import 'dart:convert';
import 'dart:math';

class LektionsFrage {
  const LektionsFrage({
    required this.frage,
    required this.antworten,
    required this.richtig,
    this.erklaerung = '',
    this.abschnitt = '',
  });

  final String frage;
  final List<String> antworten;

  /// Index of the right answer in [antworten].
  final int richtig;
  final String erklaerung;

  /// Heading of the section that holds the answer.
  final String abschnitt;

  String get loesung => antworten[richtig];

  static LektionsFrage? lies(Map<dynamic, dynamic> j) {
    final frage = '${j['question'] ?? j['q'] ?? ''}'.trim();
    final antworten = [
      for (final a in (j['options'] is List ? j['options'] as List : const []))
        '$a'.trim(),
    ];
    final richtig =
        _index(j['correct_index'] ?? j['answer_index'] ?? j['correct']);
    if (frage.isEmpty ||
        antworten.length < 2 ||
        antworten.any((a) => a.isEmpty) ||
        richtig == null ||
        richtig < 0 ||
        richtig >= antworten.length) {
      return null;
    }
    return LektionsFrage(
      frage: frage,
      antworten: antworten,
      richtig: richtig,
      erklaerung: '${j['explanation'] ?? ''}'.trim(),
      abschnitt: '${j['section'] ?? ''}'.trim(),
    );
  }

  static int? _index(Object? v) => switch (v) {
        num n when n == n.roundToDouble() => n.toInt(),
        String s => int.tryParse(s.trim()),
        _ => null,
      };

  /// Same question with the answers in a new order. Answers such as
  /// "Alle genannten" keep the last place.
  LektionsFrage gemischt(Random zufall) {
    final frei = <int>[];
    final fest = <int>[];
    for (var i = 0; i < antworten.length; i++) {
      (_sammelAntwort.hasMatch(antworten[i]) ? fest : frei).add(i);
    }
    final folge = [...frei..shuffle(zufall), ...fest];
    return LektionsFrage(
      frage: frage,
      antworten: [for (final i in folge) antworten[i]],
      richtig: folge.indexOf(richtig),
      erklaerung: erklaerung,
      abschnitt: abschnitt,
    );
  }

  static final _sammelAntwort = RegExp(
      r'^(alle(s| drei| vier)?( der)? (davon|genannten?|oben|antworten)|'
      r'keine?s? (davon|der genannten|von beiden)|beides|nichts davon)',
      caseSensitive: false);
}

/// Reads a question list that comes as JSON list or as JSON text.
List<LektionsFrage> leseFragen(Object? roh) {
  var liste = roh;
  if (liste is String) {
    try {
      liste = jsonDecode(liste);
    } on FormatException {
      return const [];
    }
  }
  if (liste is! List) return const [];
  return <LektionsFrage?>[
    for (final e in liste)
      if (e is Map) LektionsFrage.lies(e),
  ].whereType<LektionsFrage>().toList();
}

List<LektionsFrage> mischeFragen(List<LektionsFrage> fragen, Random zufall) =>
    [for (final f in fragen) f.gemischt(zufall)];

/// Heading of the section of [theorie] that fits question, answer and
/// explanation best. Words that occur in few sections count more. Empty when
/// nothing fits clearly, so the hint never points to a random paragraph.
String abschnittZurFrage(String theorie, LektionsFrage frage) {
  if (frage.abschnitt.isNotEmpty) return frage.abschnitt;
  final abschnitte = <MapEntry<String, Set<String>>>[];
  var titel = '';
  var woerter = <String>{};
  void merke() {
    if (titel.isNotEmpty && woerter.isNotEmpty) {
      abschnitte.add(MapEntry(titel, woerter));
    }
  }

  for (final zeile in theorie.split('\n')) {
    final kopf = RegExp(r'^#{1,3} +(.+)$').firstMatch(zeile.trimRight());
    if (kopf != null) {
      merke();
      titel = kopf.group(1)!.replaceAll('*', '').trim();
      woerter = _woerter(titel);
    } else {
      woerter.addAll(_woerter(zeile));
    }
  }
  merke();
  if (abschnitte.length < 2) return '';

  final gesucht = _woerter('${frage.frage} ${frage.loesung} '
      '${frage.erklaerung}');
  var bester = '';
  var hoch = 0.0;
  for (final a in abschnitte) {
    var punkte = 0.0;
    for (final w in gesucht) {
      if (!a.value.contains(w)) continue;
      punkte += 1 / abschnitte.where((b) => b.value.contains(w)).length;
    }
    if (punkte > hoch) {
      hoch = punkte;
      bester = a.key;
    }
  }
  return hoch >= 1.5 ? bester : '';
}

Set<String> _woerter(String text) => {
      for (final m
          in RegExp('[a-zäöüß0-9]{4,}').allMatches(text.toLowerCase()))
        m.group(0)!,
    };
