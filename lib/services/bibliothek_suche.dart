// Searches the app's own library (the books in the catalogue, all worlds),
// so a research finds what can be read right here first. No internet needed.

import '../data/buecher/buch_katalog.dart';

/// Words of a search with at least three letters, lower case.
List<String> _worte(String frage) => [
      for (final w in frage.toLowerCase().split(RegExp(r'[^a-zäöüß0-9]+')))
        if (w.length >= 3) w
    ];

/// Books of [katalog] that fit [frage]: first those with every word in title,
/// author or group, then those with every word in the description.
List<Buch> buecherZu(String frage,
    {int max = 5, List<Buch> katalog = buchKatalog}) {
  final worte = _worte(frage);
  if (worte.isEmpty) return const [];
  final vorn = <Buch>[];
  final hinten = <Buch>[];
  for (final b in katalog) {
    final kopf = '${b.titel} ${b.ruecken} ${b.autor} ${b.gruppe}'.toLowerCase();
    if (worte.every(kopf.contains)) {
      vorn.add(b);
      continue;
    }
    final alles = '$kopf ${b.einordnung}'.toLowerCase();
    if (worte.every(alles.contains)) hinten.add(b);
  }
  return [...vorn, ...hinten].take(max).toList();
}

/// Words that already make a study search about meditation or spirituality.
const _schonSpirituell = [
  'medit',
  'spirit',
  'mindful',
  'achtsam',
  'yoga',
  'prayer',
  'gebet',
  'religi',
];

/// The term sent to PubMed. With [eingrenzen] "meditation spirituality" is
/// added, unless the search already is about that.
String studienSuchwort(String frage, {required bool eingrenzen}) {
  final f = frage.trim();
  if (!eingrenzen) return f;
  final klein = f.toLowerCase();
  if (_schonSpirituell.any(klein.contains)) return f;
  return '$f meditation spirituality';
}
