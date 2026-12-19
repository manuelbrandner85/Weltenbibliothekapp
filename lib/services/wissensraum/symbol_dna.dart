// Weltenbibliothek 7.0, item 35 "Symbol-DNA": where a sign comes from, how
// it spread and what it means in each culture.
//
// Built from the symbol lexicon of the app (lib/data/symbole): a sign and
// its relatives (the "aehnlich" links, followed both ways, two steps deep)
// form a family. Each member gets an age estimate read from its "herkunft"
// text (for example "seit etwa 3000 v. Chr." or "12. Jahrhundert"), so the
// family can be shown as a line through time and grouped by culture. The
// estimate is marked as such; members without a readable age stay in the
// family but outside the line.

import '../../data/symbole/symbol_lexikon.dart';
import '../../data/symbole/symbol_modell.dart';

/// Age estimate of a text: [jahr] is negative before Christ.
class SymbolAlter {
  const SymbolAlter(this.jahr, this.genau);
  final int jahr;

  /// False for estimates from words like "Bronzezeit".
  final bool genau;

  String get text {
    final j = jahr.abs();
    // Years are written without a dot, only very old ages get one.
    final zahl = j >= 10000 ? '${(j / 1000).round()}.000' : '$j';
    final s = jahr < 0 ? '$zahl v. Chr.' : '$zahl';
    return genau ? 'um $s' : 'etwa $s';
  }
}

int _zahl(String s) => int.parse(s.replaceAll('.', ''));

final _jahreAlt = RegExp(r'(\d{1,3}(?:\.\d{3})+|\d+)\s+Jahre alt');
final _jahrtausend = RegExp(
    r'(früh\w*|spät\w*|frühe\w*|späte\w*)?\s*(\d{1,2})\.\s*Jahrtausend\w*(\s*v\.\s*Chr\.)?');
final _jahrhundert = RegExp(
    r'(\d{1,2})\.\s*(?:bis\s*\d{1,2}\.\s*)?Jahrhundert\w*(\s*v\.\s*Chr\.)?');
final _vorChr = RegExp(r'(\d{1,3}(?:\.\d{3})+|\d{2,5})\s*v\.\s*Chr\.');
final _nachChr =
    RegExp(r'(?<![\d.])(1\d{3}|20[0-2]\d|[3-9]\d{2})(?![\d.]|\s*v\.)');

const _woerter = <String, int>{
  'altsteinzeit': -30000,
  'jungsteinzeit': -5000,
  'steinzeit': -10000,
  'bronzezeit': -2000,
  'eisenzeit': -800,
  'frühzeit': -3000,
  'alten reich': -2500,
  'altes reich': -2500,
  'mittleren reich': -1900,
  'mittleres reich': -1900,
  'neuen reich': -1400,
  'neues reich': -1400,
  'spätantike': 400,
  'antike': -300,
  'frühmittelalter': 700,
  'frühen mittelalter': 700,
  'spätmittelalter': 1350,
  'späten mittelalter': 1350,
  'mittelalter': 1100,
  'älteres futhark': 200,
  'jüngeres futhark': 800,
  'renaissance': 1500,
  'frühen neuzeit': 1600,
  'frühe neuzeit': 1600,
  'aufklärung': 1750,
};

/// Reads the earliest age a "herkunft" text names; null when there is none.
SymbolAlter? alterAus(String text) {
  final t = text.replaceAll('\n', ' ');
  final kandidaten = <int>[];
  for (final m in _jahreAlt.allMatches(t)) {
    kandidaten.add(2000 - _zahl(m.group(1)!));
  }
  for (final m in _jahrtausend.allMatches(t)) {
    final n = int.parse(m.group(2)!);
    final vor = m.group(3) != null;
    final art = (m.group(1) ?? '').toLowerCase();
    // Start, middle or end of the millennium.
    final anteil = art.startsWith('früh')
        ? 0.0
        : art.startsWith('spät')
            ? 0.8
            : 0.5;
    final jahr = vor
        ? -((n * 1000) - (anteil * 1000)).round()
        : ((n - 1) * 1000 + anteil * 1000).round();
    kandidaten.add(jahr);
  }
  for (final m in _jahrhundert.allMatches(t)) {
    final n = int.parse(m.group(1)!);
    kandidaten.add(m.group(2) != null ? -(n * 100 - 50) : (n - 1) * 100 + 50);
  }
  final ohneJh = t.replaceAll(_jahrhundert, ' ').replaceAll(_jahrtausend, ' ');
  for (final m in _vorChr.allMatches(ohneJh)) {
    kandidaten.add(-_zahl(m.group(1)!));
  }
  final ohneVor = ohneJh.replaceAll(_vorChr, ' ');
  for (final m in _nachChr.allMatches(ohneVor)) {
    kandidaten.add(int.parse(m.group(1)!));
  }
  if (kandidaten.isNotEmpty) {
    kandidaten.sort();
    return SymbolAlter(kandidaten.first, true);
  }
  // Longer words first, so "spätantike" is not also read as "antike".
  var klein = t.toLowerCase();
  final woerter = _woerter.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  int? best;
  for (final w in woerter) {
    if (!klein.contains(w)) continue;
    final wert = _woerter[w]!;
    if (best == null || wert < best) best = wert;
    klein = klein.replaceAll(w, ' ');
  }
  return best == null ? null : SymbolAlter(best, false);
}

/// A member of the family and the sign it was reached from.
class DnaGlied {
  const DnaGlied(this.symbol, this.ueber, this.tiefe, this.alter);
  final Symbolzeichen symbol;

  /// The relative through which it belongs to the family; null for the
  /// sign itself.
  final Symbolzeichen? ueber;
  final int tiefe;
  final SymbolAlter? alter;
}

class SymbolDna {
  SymbolDna._(this.symbol, this.glieder);

  final Symbolzeichen symbol;

  /// The sign first, then its relatives by closeness.
  final List<DnaGlied> glieder;

  /// Members with an age, oldest first.
  List<DnaGlied> get zeitlinie => [
        for (final g in glieder)
          if (g.alter != null) g,
      ]..sort((a, b) => a.alter!.jahr.compareTo(b.alter!.jahr));

  /// The oldest known member, the likely root of the family.
  DnaGlied? get wurzel {
    final z = zeitlinie;
    return z.isEmpty ? null : z.first;
  }

  /// Cultures in the order they appear in time.
  Map<SymbolKultur, List<DnaGlied>> get kulturen {
    final out = <SymbolKultur, List<DnaGlied>>{};
    for (final g in [
      ...zeitlinie,
      for (final g in glieder)
        if (g.alter == null) g,
    ]) {
      out.putIfAbsent(g.symbol.kultur, () => []).add(g);
    }
    return out;
  }

  /// The family of [s]: its relatives two steps deep, at most [hoechstens].
  factory SymbolDna.von(
    Symbolzeichen s, {
    List<Symbolzeichen>? lexikon,
    int tiefe = 2,
    int hoechstens = 24,
  }) {
    final alle = lexikon ?? alleSymbole;
    final nachId = {for (final x in alle) x.id: x};
    // Links both ways: a sign also belongs to the family of those naming it.
    final nachbarn = <String, Set<String>>{};
    for (final x in alle) {
      for (final a in x.aehnlich) {
        if (!nachId.containsKey(a) || a == x.id) continue;
        nachbarn.putIfAbsent(x.id, () => {}).add(a);
        nachbarn.putIfAbsent(a, () => {}).add(x.id);
      }
    }
    final glieder = <DnaGlied>[DnaGlied(s, null, 0, alterAus(s.herkunft))];
    final gesehen = {s.id};
    var rand = [s];
    for (var t = 1; t <= tiefe && glieder.length < hoechstens; t++) {
      final neu = <Symbolzeichen>[];
      for (final von in rand) {
        final ids = (nachbarn[von.id] ?? const <String>{}).toList()..sort();
        for (final id in ids) {
          if (glieder.length >= hoechstens) break;
          if (!gesehen.add(id)) continue;
          final x = nachId[id]!;
          glieder.add(DnaGlied(x, von, t, alterAus(x.herkunft)));
          neu.add(x);
        }
      }
      rand = neu;
    }
    return SymbolDna._(s, glieder);
  }
}
