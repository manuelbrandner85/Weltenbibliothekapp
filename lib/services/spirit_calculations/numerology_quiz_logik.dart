// Logic of the numerology quiz: shuffled answers, plausible wrong numbers
// that are not grouped around the solution, questions about the user's own
// numbers, and questions answered wrong coming back later.

import 'dart:math';

import 'numerology_engine.dart';

class QuizFrage {
  const QuizFrage({
    required this.id,
    required this.frage,
    required this.antworten,
    required this.richtig,
    required this.erklaerung,
  });

  /// Stays the same between rounds, so a wrong answer can be remembered.
  final String id;
  final String frage;
  final List<String> antworten;
  final int richtig;
  final String erklaerung;

  /// Same question with the answers in random order.
  QuizFrage gemischt(Random zufall) {
    final reihe = List<int>.generate(antworten.length, (i) => i)
      ..shuffle(zufall);
    return QuizFrage(
      id: id,
      frage: frage,
      antworten: [for (final i in reihe) antworten[i]],
      richtig: reihe.indexOf(richtig),
      erklaerung: erklaerung,
    );
  }
}

/// Results that numbers taken from a name or a birth date can have.
const zahlenMitMeister = [1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 22, 33];

/// Results that are always cut down to one digit.
const einstelligeZahlen = [1, 2, 3, 4, 5, 6, 7, 8, 9];

/// Three wrong numbers. At most one is a typical mistake (for example a master
/// number cut down to its base), the others are drawn at random from all
/// possible results, so the solution is not the middle of its neighbours.
List<int> ablenker(
  int richtig,
  Random zufall, {
  List<int> vorrat = zahlenMitMeister,
  List<int> typischeFehler = const [],
}) {
  final raus = <int>[];
  for (final f in typischeFehler) {
    if (f != richtig && vorrat.contains(f)) {
      raus.add(f);
      break;
    }
  }
  final rest = [
    for (final n in vorrat)
      if (n != richtig && !raus.contains(n)) n,
  ]..shuffle(zufall);
  raus.addAll(rest.take(3 - raus.length));
  return raus;
}

/// A question whose answer is a number, answers already shuffled.
QuizFrage zahlenFrage({
  required String id,
  required String frage,
  required int richtig,
  required String erklaerung,
  required Random zufall,
  List<int> vorrat = zahlenMitMeister,
  List<int> typischeFehler = const [],
}) {
  final falsch =
      ablenker(richtig, zufall, vorrat: vorrat, typischeFehler: typischeFehler);
  return QuizFrage(
    id: id,
    frage: frage,
    antworten: ['$richtig', for (final f in falsch) '$f'],
    richtig: 0,
    erklaerung: erklaerung,
  ).gemischt(zufall);
}

/// Questions about the user's own numbers. Empty without a birth date; the
/// name questions need a name with letters.
List<QuizFrage> eigeneFragen({
  required DateTime geburt,
  required String vorname,
  required String nachname,
  required DateTime heute,
  required Random zufall,
}) {
  final lebenszahl = NumerologyEngine.calculateLifePath(geburt);
  final jahr = NumerologyEngine.calculatePersonalYear(geburt, heute);
  final monat = NumerologyEngine.calculatePersonalMonth(geburt, heute);
  final datum = '${geburt.day}.${geburt.month}.${geburt.year}';
  final fragen = <QuizFrage>[
    zahlenFrage(
      id: 'eigen_lebenszahl',
      frage: 'Wie lautet deine Lebenszahl? Du bist am $datum geboren.',
      richtig: lebenszahl,
      typischeFehler: [NumerologyEngine.reduceMaster(lebenszahl)],
      erklaerung: NumerologyEngine.explainLifePath(geburt),
      zufall: zufall,
    ),
    zahlenFrage(
      id: 'eigen_jahr',
      frage: 'Welches persönliche Jahr hast du ${heute.year}?',
      richtig: jahr,
      vorrat: einstelligeZahlen,
      erklaerung: 'Geburtstag ${geburt.day} und Geburtsmonat ${geburt.month} '
          'plus das Jahr ${heute.year}, jedes für sich auf eine Ziffer '
          'gekürzt, dann zusammengezählt und noch einmal gekürzt: $jahr.',
      zufall: zufall,
    ),
    zahlenFrage(
      id: 'eigen_monat',
      frage: 'Welcher persönliche Monat ist für dich gerade?',
      richtig: monat,
      vorrat: einstelligeZahlen,
      erklaerung: 'Dein persönliches Jahr $jahr plus der Monat ${heute.month}, '
          'gekürzt auf eine Ziffer: $monat.',
      zufall: zufall,
    ),
  ];
  final name = '$vorname $nachname'.trim();
  if (NumerologyEngine.calculateExpressionNumber(vorname, nachname) > 0) {
    final ausdruck =
        NumerologyEngine.calculateExpressionNumber(vorname, nachname);
    fragen.add(zahlenFrage(
      id: 'eigen_ausdruck',
      frage: 'Wie lautet die Ausdruckszahl von „$name“?',
      richtig: ausdruck,
      typischeFehler: [NumerologyEngine.reduceMaster(ausdruck)],
      erklaerung: NumerologyEngine.explainNameNumber(vorname, nachname,
          label: 'Ausdruckszahl'),
      zufall: zufall,
    ));
    final seele = NumerologyEngine.calculateSoulNumber(vorname, nachname);
    if (seele > 0) {
      fragen.add(zahlenFrage(
        id: 'eigen_seele',
        frage: 'Und deine Seelenzahl, nur aus den Vokalen?',
        richtig: seele,
        typischeFehler: [ausdruck],
        erklaerung: NumerologyEngine.explainNameNumber(vorname, nachname,
            vowelsOnly: true, label: 'Seelenzahl'),
        zufall: zufall,
      ));
    }
    final aussen =
        NumerologyEngine.calculatePersonalityNumber(vorname, nachname);
    if (aussen > 0) {
      fragen.add(zahlenFrage(
        id: 'eigen_persoenlichkeit',
        frage: 'Und deine Persönlichkeitszahl, nur aus den Mitlauten?',
        richtig: aussen,
        typischeFehler: [seele],
        erklaerung: NumerologyEngine.explainNameNumber(vorname, nachname,
            vowelsOnly: false, label: 'Persönlichkeitszahl'),
        zufall: zufall,
      ));
    }
  }
  return fragen;
}

/// Questions answered wrong before come first, the rest keeps its order.
List<QuizFrage> wiederholungZuerst(
        List<QuizFrage> fragen, Set<String> falsch) =>
    [
      for (final f in fragen)
        if (falsch.contains(f.id)) f,
      for (final f in fragen)
        if (!falsch.contains(f.id)) f,
    ];

/// The remembered wrong answers after one answer.
Set<String> merkeAntwort(Set<String> falsch, String id, bool richtig) =>
    richtig ? ({...falsch}..remove(id)) : {...falsch, id};
