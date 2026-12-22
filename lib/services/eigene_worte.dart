// Picks the user's own words out of written answers, so the end of a
// dialogue or a journey can quote them instead of a fixed text.

/// Shortens [text] to at most [max] characters at a word boundary.
String kuerzeZitat(String text, {int max = 160}) {
  final t = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (t.length <= max) return t;
  var cut = t.lastIndexOf(' ', max);
  if (cut < max ~/ 2) cut = max;
  return '${t.substring(0, cut).trimRight()} …';
}

/// The most telling answer: the last one with at least three words, else
/// the longest one. Null if all are empty.
String? eigenesZitat(Iterable<String> antworten, {int max = 160}) {
  final liste = [
    for (final a in antworten)
      if (a.trim().isNotEmpty) a.trim()
  ];
  if (liste.isEmpty) return null;
  for (final a in liste.reversed) {
    if (a.split(RegExp(r'\s+')).length >= 3) return kuerzeZitat(a, max: max);
  }
  final laengste = liste.reduce((x, y) => y.length > x.length ? y : x);
  return kuerzeZitat(laengste, max: max);
}
