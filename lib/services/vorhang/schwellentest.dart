// Self test on subliminal perception: plan of the trials and honest
// evaluation against chance.

import 'dart:math';

/// Possible answers per trial, so a pure guess is right in one of four.
const schwellenAntworten = 4;

const schwellenWoerter = ['GARTEN', 'FENSTER', 'SOMMER', 'WASSER'];
const schwellenFormen = ['Kreis', 'Dreieck', 'Quadrat', 'Kreuz'];

class SchwellenVersuch {
  SchwellenVersuch({
    required this.loesung,
    required this.form,
    required this.leicht,
  });

  /// Index in the list of words or shapes.
  final int loesung;

  /// A shape instead of a word.
  final bool form;

  /// Control trial, long enough for everybody to see.
  final bool leicht;

  int? antwort;
  bool? bemerkt;

  /// Time on the screen as measured, null without a flash.
  Duration? gezeigt;

  bool get richtig => antwort == loesung;
}

/// Ten hard trials and five control trials in mixed order.
List<SchwellenVersuch> schwellenPlan(Random zufall) => [
      for (var i = 0; i < 15; i++)
        SchwellenVersuch(
          loesung: zufall.nextInt(schwellenAntworten),
          form: i.isOdd,
          leicht: i % 3 == 2,
        ),
    ]..shuffle(zufall);

/// Chance of at least [treffer] hits in [n] guesses with probability [p].
double trefferDurchZufall(int treffer, int n,
    [double p = 1 / schwellenAntworten]) {
  if (treffer <= 0) return 1;
  if (treffer > n) return 0;
  var summe = 0.0;
  for (var k = treffer; k <= n; k++) {
    var binom = 1.0;
    for (var i = 0; i < k; i++) {
      binom *= (n - i) / (i + 1);
    }
    summe += binom * pow(p, k) * pow(1 - p, n - k);
  }
  return min(1, summe);
}

class SchwellenErgebnis {
  SchwellenErgebnis(List<SchwellenVersuch> versuche)
      : schwer = [
          for (final v in versuche)
            if (!v.leicht && v.antwort != null) v
        ],
        leicht = [
          for (final v in versuche)
            if (v.leicht && v.antwort != null) v
        ];

  final List<SchwellenVersuch> schwer;
  final List<SchwellenVersuch> leicht;

  int get trefferSchwer => schwer.where((v) => v.richtig).length;
  int get trefferLeicht => leicht.where((v) => v.richtig).length;

  /// Hard trials in which nothing was noticed.
  List<SchwellenVersuch> get unbemerkt => [
        for (final v in schwer)
          if (v.bemerkt == false) v
      ];
  int get trefferUnbemerkt => unbemerkt.where((v) => v.richtig).length;

  double get zufall => trefferDurchZufall(trefferSchwer, schwer.length);
  double get zufallUnbemerkt =>
      trefferDurchZufall(trefferUnbemerkt, unbemerkt.length);

  /// Whether the control trials went well enough to trust the result.
  bool get brauchbar => leicht.isNotEmpty && trefferLeicht * 2 > leicht.length;

  /// Average time a hard picture really was on the screen, in milliseconds.
  double? get mittlereDauer {
    final zeiten = [
      for (final v in schwer)
        if (v.gezeigt != null) v.gezeigt!
    ];
    if (zeiten.isEmpty) return null;
    return zeiten.fold(0, (s, d) => s + d.inMicroseconds) /
        zeiten.length /
        1000;
  }
}
