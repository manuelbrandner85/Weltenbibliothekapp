// Puts a correlation between two areas of life into plain words, so no one
// has to read a bare number like 0,63.

/// Fewer check-ins than this give no figure at all.
const zusammenhangMindestEintraege = 6;

/// From about this many check-ins the figure is fairly steady.
const zusammenhangVerlaesslichAb = 20;

/// How the figure is computed, in plain words.
const zusammenhangRechenweg =
    'Die App vergleicht deine letzten bis zu 30 Einträge: Liegt ein Bereich '
    'an einem Tag über seinem Durchschnitt, liegt der andere dann auch drüber '
    '(oder darunter)? Daraus entsteht eine Zahl zwischen −1 und +1 '
    '(Pearson-Korrelation). +1 heißt: immer im Gleichschritt, −1: immer '
    'gegenläufig, 0: kein Zusammenhang. Gerechnet wird ab '
    '$zusammenhangMindestEintraege Einträgen, einigermaßen verlässlich ist es '
    'ab etwa $zusammenhangVerlaesslichAb. Ein Zusammenhang zeigt nicht, was '
    'was verursacht.';

/// Strength in one word: "stark", "deutlich", "schwach" or "kaum".
String zusammenhangStaerke(double r) {
  final a = r.abs();
  if (a >= 0.7) return 'stark';
  if (a >= 0.4) return 'deutlich';
  if (a >= 0.2) return 'schwach';
  return 'kaum';
}

/// One sentence about two areas [a] and [b] with correlation [r] over [n]
/// check-ins.
String zusammenhangInWorten(double r, String a, String b, int n) {
  if (n < zusammenhangMindestEintraege) {
    return 'Für $a und $b braucht es mindestens '
        '$zusammenhangMindestEintraege Einträge, bisher sind es $n.';
  }
  final staerke = zusammenhangStaerke(r);
  final String satz;
  if (staerke == 'kaum') {
    satz = '$a und $b hängen bei dir kaum zusammen. Sie bewegen sich '
        'unabhängig voneinander.';
  } else if (r > 0) {
    satz = '$a und $b hängen bei dir $staerke zusammen: Ist $a an einem Tag '
        'gut, ist meist auch $b gut.';
  } else {
    satz = '$a und $b laufen bei dir $staerke gegeneinander: Ist $a an einem '
        'Tag gut, ist $b meist schwächer.';
  }
  final hinweis = n < zusammenhangVerlaesslichAb
      ? ' Mit $n Einträgen ist das noch ein erster Eindruck.'
      : '';
  return '$satz$hinweis';
}
