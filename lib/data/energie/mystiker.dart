// All voices of "Mystiker und Eingeweihte" and what is counted from them.

import 'mystiker_christen.dart';
import 'mystiker_modell.dart';
import 'mystiker_neuzeit.dart';
import 'mystiker_osten.dart';

/// Sorted by birth.
final List<Mystiker> mystiker = [
  ...mystikerOsten,
  ...mystikerChristen,
  ...mystikerNeuzeit,
]..sort((a, b) => a.geboren.compareTo(b.geboren));

Mystiker? mystikerMitId(String id) {
  for (final m in mystiker) {
    if (m.id == id) return m;
  }
  return null;
}

/// A sentence together with the person who said it.
class MystikTagesWort {
  const MystikTagesWort(this.mensch, this.wort);
  final Mystiker mensch;
  final MystikWort wort;
}

/// First the first sentence of everybody, then the second, so that the same
/// voice never comes twice in a row.
final List<MystikTagesWort> mystikWorteReihe = [
  for (var i = 0; mystiker.any((m) => m.worte.length > i); i++)
    for (final m in mystiker)
      if (m.worte.length > i) MystikTagesWort(m, m.worte[i]),
];

/// The same sentence all day, another one tomorrow.
MystikTagesWort mystikWortAm(DateTime tag) {
  final tage = DateTime.utc(tag.year, tag.month, tag.day)
      .difference(DateTime.utc(2026))
      .inDays;
  return mystikWorteReihe[tage % mystikWorteReihe.length];
}

/// Everything the guided practices read aloud, for voice recordings.
List<String> get mystikSprechtexte => [
      for (final m in mystiker)
        for (final s in m.uebung.schritte) '${s.titel}. ${s.text}',
    ];

/// One event on the common line through time.
class MystikEreignis {
  const MystikEreignis(this.jahr, this.wann, this.text, this.mensch);
  final int jahr;
  final String wann;
  final String text;
  final Mystiker mensch;
}

final _jahr = RegExp(r'\d{3,4}');

/// Every station with a year, oldest first.
final List<MystikEreignis> mystikZeitlinie = [
  for (final m in mystiker)
    for (final s in m.stationen)
      if (_jahr.firstMatch(s.wann) case final j?)
        MystikEreignis(int.parse(j[0]!), s.wann, s.text, m),
]..sort((a, b) {
    final n = a.jahr.compareTo(b.jahr);
    return n != 0 ? n : a.mensch.geboren.compareTo(b.mensch.geboren);
  });
