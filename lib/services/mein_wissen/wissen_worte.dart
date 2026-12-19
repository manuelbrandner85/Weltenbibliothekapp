// Words that carry meaning, used by the personal library on the phone
// ("Mein Weg", "Für dich", "Entdecken"). Pure Dart, no network.
//
// German nouns start with a capital letter, so a word counts when it is
// written with a capital, has at least five letters and is not a common
// filler. Plural and case endings are cut off, so "Symbole" and "Symbol"
// count as one theme. The written form of the first occurrence is kept for
// the screen.

import '../../data/symbole/symbol_lexikon.dart' show symbolNorm;

/// Normalised words that are written with a capital but say nothing.
const _leer = <String>{
  'aber',
  'abend',
  'achtung',
  'alles',
  'allem',
  'alter',
  'andere',
  'anderen',
  'anfang',
  'antwort',
  'antworten',
  'arten',
  'auch',
  'ausserdem',
  'beginn',
  'beide',
  'beiden',
  'beispiel',
  'bereich',
  'bereiche',
  'bild',
  'bilder',
  'buecher',
  'buches',
  'dabei',
  'daher',
  'damals',
  'damit',
  'danach',
  'dann',
  'darum',
  'dazu',
  'denn',
  'deshalb',
  'diese',
  'diesem',
  'diesen',
  'dieser',
  'dieses',
  'doch',
  'dort',
  'eigentlich',
  'einer',
  'eines',
  'einem',
  'einen',
  'einige',
  'einmal',
  'ende',
  'erste',
  'ersten',
  'etwa',
  'etwas',
  'frage',
  'fragen',
  'ganz',
  'ganze',
  'gegen',
  'genau',
  'gerade',
  'gleich',
  'grund',
  'gruende',
  'heute',
  'hier',
  'hinter',
  'immer',
  'jahre',
  'jahren',
  'jahres',
  'jahrhundert',
  'jahrhunderte',
  'jahrhunderten',
  'jeder',
  'jedes',
  'jetzt',
  'kapitel',
  'keine',
  'kurz',
  'lektion',
  'lektionen',
  'leute',
  'manche',
  'meist',
  'meisten',
  'menschen',
  'mehr',
  'nach',
  'noch',
  'oben',
  'oder',
  'ohne',
  'quelle',
  'quellen',
  'rund',
  'sache',
  'schon',
  'seite',
  'seiten',
  'selbst',
  'sogar',
  'spaeter',
  'stelle',
  'tage',
  'tagen',
  'teil',
  'teile',
  'text',
  'texte',
  'trotzdem',
  'ueber',
  'unter',
  'viele',
  'vielen',
  'vieles',
  'vielleicht',
  'warum',
  'weil',
  'weiter',
  'welche',
  'welcher',
  'welches',
  'welt',
  'welten',
  'wenig',
  'wenn',
  'wieder',
  'woche',
  'wochen',
  'zeit',
  'zeiten',
  'zudem',
  'zuerst',
  'zwei',
  'zwischen',
};

final _wortMuster = RegExp(r'\p{Lu}\p{Ll}{4,}', unicode: true);

class Wort {
  const Wort(this.norm, this.anzeige);

  /// Lowercase, without umlauts and endings: the key of the theme.
  final String norm;

  /// As it was written the first time.
  final String anzeige;
}

/// The key of a theme: normalised and without plural or case ending.
String wortStamm(String wort) {
  var n = symbolNorm(wort);
  for (final endung in const [
    'innen',
    'ungen',
    'en',
    'er',
    'es',
    'e',
    'n',
    's'
  ]) {
    if (n.endsWith(endung) && n.length - endung.length >= 5) {
      n = n.substring(0, n.length - endung.length);
      break;
    }
  }
  return n;
}

/// Meaningful words of [text], each once, in the order they appear.
List<Wort> wichtigeWorte(String text, {int hoechstens = 40}) {
  final out = <Wort>[];
  final gesehen = <String>{};
  for (final m in _wortMuster.allMatches(text)) {
    final roh = m.group(0)!;
    if (_leer.contains(symbolNorm(roh))) continue;
    final norm = wortStamm(roh);
    if (norm.length < 5 || _leer.contains(norm) || !gesehen.add(norm)) {
      continue;
    }
    out.add(Wort(norm, roh));
    if (out.length >= hoechstens) break;
  }
  return out;
}
