// Training tables for holding the breath on land, as apnoea divers use them
// dry. Built from your own best time. Works offline.

class AtemRunde {
  const AtemRunde(this.atmen, this.halten);

  /// Seconds of breathing calmly before holding.
  final int atmen;

  /// Seconds of holding.
  final int halten;
}

/// Best time needed for a table, in seconds.
const tabelleMindestBest = 20;

int _fuenf(double x) => (x / 5).round() * 5;

/// CO2 table: the hold stays the same (half your best), the rest before it
/// gets shorter, from 2:00 down to 0:15. Eight rounds.
List<AtemRunde> co2Tabelle(int best) {
  final halten = _fuenf(best * 0.5).clamp(10, 180).toInt();
  return [
    for (var i = 0; i < 8; i++) AtemRunde(120 - 15 * i, halten),
  ];
}

/// O2 table: the rest stays at 2:00, the hold grows from 40 to 80 percent
/// of your best. Eight rounds.
List<AtemRunde> o2Tabelle(int best) => [
      for (var i = 0; i < 8; i++)
        AtemRunde(
            120, _fuenf(best * (0.4 + 0.4 * i / 7)).clamp(10, 240).toInt()),
    ];

/// Whole length of a table in seconds.
int tabellenDauer(List<AtemRunde> t) =>
    t.fold(0, (s, r) => s + r.atmen + r.halten);
