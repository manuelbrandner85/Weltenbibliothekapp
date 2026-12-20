// Text comparison for every search field: "Kraeuter" finds "Kräuter", the
// order of the words does not matter, and one typing error is forgiven when
// nothing fits exactly.
import 'package:flutter/painting.dart';

import '../data/symbole/symbol_lexikon.dart' show symbolNorm;

List<String> _worte(String s) =>
    symbolNorm(s).split(' ').where((w) => w.isNotEmpty).toList();

/// True when all words of [eingabe] are in one of [texte]. Empty input fits.
bool sucheTrifft(String eingabe, Iterable<String?> texte) {
  final worte = _worte(eingabe);
  if (worte.isEmpty) return true;
  final alles = texte.map((t) => symbolNorm(t ?? '')).join(' ');
  return worte.every(alles.contains);
}

/// True when every word of [eingabe] is at most a typing error away from a
/// word in [text]. Short words have to fit exactly.
bool sucheAehnlich(String eingabe, String text) {
  final worte = _worte(eingabe);
  if (worte.isEmpty || worte.every((w) => w.length < 5)) return false;
  final hier = _worte(text);
  return worte.every((w) {
    final erlaubt = w.length >= 8 ? 2 : (w.length >= 5 ? 1 : 0);
    return hier.any((h) =>
        h.startsWith(w) ||
        (erlaubt > 0 &&
            (h.length - w.length).abs() <= erlaubt &&
            tippfehler(w, h, erlaubt) <= erlaubt));
  });
}

/// Number of typing errors between two words (missing, additional, wrong or
/// swapped letters). Stops counting above [grenze].
int tippfehler(String a, String b, [int grenze = 2]) {
  if (a == b) return 0;
  if ((a.length - b.length).abs() > grenze) return grenze + 1;
  var vorvor = <int>[];
  var vor = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final jetzt = List<int>.filled(b.length + 1, i);
    var klein = i;
    for (var j = 1; j <= b.length; j++) {
      final gleich = a[i - 1] == b[j - 1];
      var w = vor[j - 1] + (gleich ? 0 : 1);
      if (vor[j] + 1 < w) w = vor[j] + 1;
      if (jetzt[j - 1] + 1 < w) w = jetzt[j - 1] + 1;
      if (i > 1 &&
          j > 1 &&
          a[i - 1] == b[j - 2] &&
          a[i - 2] == b[j - 1] &&
          vorvor[j - 2] + 1 < w) {
        w = vorvor[j - 2] + 1;
      }
      jetzt[j] = w;
      if (w < klein) klein = w;
    }
    if (klein > grenze) return grenze + 1;
    vorvor = vor;
    vor = jetzt;
  }
  return vor[b.length];
}

/// [text] with the searched words marked.
TextSpan sucheMarkiert(String text, String eingabe,
    {required TextStyle stil, required Color farbe}) {
  final worte = _worte(eingabe).where((w) => w.length > 1).toList();
  if (worte.isEmpty) return TextSpan(text: text, style: stil);
  // Position of every normalised letter in the original text.
  final norm = StringBuffer();
  final woher = <int>[];
  for (var i = 0; i < text.length; i++) {
    final n = symbolNorm(text[i]);
    final teil = n.isEmpty ? ' ' : n;
    norm.write(teil);
    for (var k = 0; k < teil.length; k++) {
      woher.add(i);
    }
  }
  final suchen = norm.toString();
  final an = List<bool>.filled(text.length, false);
  for (final w in worte) {
    var von = suchen.indexOf(w);
    while (von >= 0) {
      for (var i = woher[von]; i <= woher[von + w.length - 1]; i++) {
        an[i] = true;
      }
      von = suchen.indexOf(w, von + w.length);
    }
  }
  final teile = <TextSpan>[];
  var start = 0;
  for (var i = 1; i <= text.length; i++) {
    if (i < text.length && an[i] == an[start]) continue;
    teile.add(TextSpan(
      text: text.substring(start, i),
      style: an[start]
          ? TextStyle(color: farbe, fontWeight: FontWeight.w700)
          : null,
    ));
    start = i;
  }
  return TextSpan(style: stil, children: teile);
}
