// Birth cards of the Major Arcana: day, month and year are added as whole
// numbers, then the digits of the sum until the number fits a card.

import '../data/tarot_minor_arcana.dart';

int quersummeVon(int n) {
  var sum = 0;
  for (var rest = n; rest > 0; rest ~/= 10) {
    sum += rest % 10;
  }
  return sum;
}

class TarotGeburtskarten {
  TarotGeburtskarten(DateTime birth)
      : summe = birth.day + birth.month + birth.year {
    var n = quersummeVon(summe);
    while (n > 22) {
      _vorher.add(n);
      n = quersummeVon(n);
    }
    zahlen.add(n);
    while (n > 9) {
      n = quersummeVon(n);
      zahlen.add(n);
    }
  }

  /// Day + month + year.
  final int summe;

  /// Sums above 22 that had to be added up once more.
  final List<int> _vorher = [];

  /// The numbers of the cards, the highest first: one, two, or three (19, 10,
  /// 1). 22 stands for the Fool.
  final List<int> zahlen = [];

  List<TarotCard> get karten =>
      [for (final z in zahlen) tarotMajorArcana[z == 22 ? 0 : z]];

  /// "2011 → 4", every sum up to the last card.
  String get weg => [summe, ..._vorher, ...zahlen].join(' → ');
}
