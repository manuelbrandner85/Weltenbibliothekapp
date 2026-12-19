// Weltenbibliothek 7.0, items 28 and 29: one index over everything the app
// ships, so a topic can be seen through all four worlds and every entry
// knows its neighbours in the other worlds.
//
// Built from the local sources of the app search (appSuche). Nothing new is
// stored: the index is computed on the phone the first time it is needed.
// Two entries are neighbours when they share meaningful words; rare words
// count more than common ones (inverse document frequency), and a neighbour
// in another world gets a small bonus, because crossing worlds is the point.

import 'dart:math' as math;

import '../../data/symbole/symbol_lexikon.dart' show symbolNorm;
import '../app_suche/app_suche.dart';

/// The four worlds in the order of the app.
const weltenReihe = ['materie', 'energie', 'vorhang', 'ursprung'];

/// Words that say where something stands, not what it is about.
const _ortWorte = {
  'materie',
  'energie',
  'vorhang',
  'ursprung',
  'lektion',
  'lektionen',
  'lehre',
  'symbol',
  'symbole',
  'zeitleiste',
  'akte',
  'akten',
  'buch',
  'band',
  'kapitel',
  'werkzeug',
  'seite',
  'thema',
  'erklaert',
  'wissen',
  'heute',
  'immer',
  'viele',
  'einen',
  'einem',
  'einer',
  'seine',
  'ihre',
  'ihren',
  'seinen',
  'diesem',
  'dieses',
  'jahr',
  'jahre',
  'jahren',
  'gibt',
  'wurde',
  'werden',
  'wird',
  'sein',
  'sind',
  'auch',
  'noch',
  'schon',
  'nur',
  'sehr',
  'kann',
  'koennen',
  'zwei',
  'drei',
  'erste',
  'ersten',
  'ohne',
  'dann',
  'denn',
  'weil',
  'wenn',
  'also',
  'doch',
  'heisst',
  'steht',
  'zeigt',
};

/// One entry of the app with the words that describe it.
class IndexEintrag {
  IndexEintrag(
      this.quelle, this.quelleName, this.treffer, this.worte, this.titelWorte);

  /// Id of the search source, together with [treffer].id the address that
  /// opens the entry again (see AppSuche.oeffne).
  final String quelle;
  final String quelleName;
  final SuchTreffer treffer;
  final Set<String> worte;
  final Set<String> titelWorte;

  String get welt => treffer.welt;
  String get schluessel => '$quelle/${treffer.id}';
}

/// A neighbour with the words both entries share.
class Nachbar {
  const Nachbar(this.eintrag, this.staerke, this.gemeinsam);
  final IndexEintrag eintrag;
  final double staerke;

  /// The shared words, most telling first.
  final List<String> gemeinsam;
}

/// A word that appears in more than one world for the same topic.
class Bruecke {
  const Bruecke(this.wort, this.welten);
  final String wort;
  final List<String> welten;
}

/// Meaningful words of a text, normalised like the search.
Set<String> bedeutungsWorte(String text, {int hoechstens = 80}) {
  final out = <String>{};
  for (final w in symbolNorm(text).split(' ')) {
    if (w.length < 4 || _ortWorte.contains(w) || stichworte(w).isEmpty) {
      continue;
    }
    if (int.tryParse(w) != null) continue;
    out.add(w);
    if (out.length >= hoechstens) break;
  }
  return out;
}

class WeltenIndex {
  WeltenIndex(List<IndexEintrag> eintraege)
      : eintraege = List.unmodifiable(eintraege) {
    for (final e in this.eintraege) {
      for (final w in e.worte) {
        (_mit[w] ??= []).add(e);
      }
      _nachSchluessel[e.schluessel] = e;
    }
  }

  /// Every local entry of the app search that belongs to one of the worlds.
  factory WeltenIndex.aus(AppSuche suche) {
    final liste = <IndexEintrag>[];
    for (final q in suche.quellen.whereType<LokaleQuelle>()) {
      for (final t in q.eintraege) {
        if (!weltenReihe.contains(t.welt)) continue;
        final titel = bedeutungsWorte(t.titel, hoechstens: 12);
        final worte = {
          ...titel,
          ...bedeutungsWorte('${t.untertitel} ${t.worte}'),
        };
        if (worte.isEmpty) continue;
        liste.add(IndexEintrag(q.id, q.name, t, worte, titel));
      }
    }
    return WeltenIndex(liste);
  }

  static final _wortTeil = RegExp(r'[\p{L}]{4,}', unicode: true);

  /// How a normalised word was written, for showing it ("Ägypten" instead
  /// of "aegypten"). Filled lazily from the titles.
  late final Map<String, String> _anzeige = () {
    final m = <String, String>{};
    for (final e in eintraege) {
      for (final teil in _wortTeil.allMatches(e.treffer.titel)) {
        final o = teil[0]!;
        m.putIfAbsent(symbolNorm(o), () => o);
      }
    }
    return m;
  }();

  /// The word as people write it.
  String anzeige(String wort) {
    final o = _anzeige[wort];
    if (o != null) return o;
    return wort.isEmpty ? wort : wort[0].toUpperCase() + wort.substring(1);
  }

  final List<IndexEintrag> eintraege;
  final _mit = <String, List<IndexEintrag>>{};
  final _nachSchluessel = <String, IndexEintrag>{};

  IndexEintrag? eintrag(String schluessel) => _nachSchluessel[schluessel];

  /// How telling a word is: rare words weigh more.
  double gewicht(String wort) {
    final n = _mit[wort]?.length ?? 0;
    if (n == 0) return 0;
    return math.log(eintraege.length / n);
  }

  /// Words that appear in too many entries say nothing about a single one.
  bool _zuHaeufig(String wort) =>
      (_mit[wort]?.length ?? 0) > math.max(40, eintraege.length ~/ 25);

  /// Entries that share telling words with [e], strongest first.
  List<Nachbar> nachbarn(IndexEintrag e, {int hoechstens = 12}) {
    final punkte = <IndexEintrag, double>{};
    final geteilt = <IndexEintrag, List<String>>{};
    for (final w in e.worte) {
      if (_zuHaeufig(w)) continue;
      final g = gewicht(w) * (e.titelWorte.contains(w) ? 2 : 1);
      for (final o in _mit[w] ?? const <IndexEintrag>[]) {
        if (identical(o, e) || o.treffer.titel == e.treffer.titel) continue;
        final mehr = o.titelWorte.contains(w) ? 1.5 : 1.0;
        punkte[o] = (punkte[o] ?? 0) + g * mehr;
        (geteilt[o] ??= []).add(w);
      }
    }
    final liste = <Nachbar>[
      for (final p in punkte.entries)
        // One shared rare word in the title is enough, otherwise two words.
        if (geteilt[p.key]!.length >= 2 ||
            p.key.titelWorte.contains(geteilt[p.key]!.first))
          Nachbar(
            p.key,
            p.value * (p.key.welt == e.welt ? 1.0 : 1.25),
            (geteilt[p.key]!..sort((a, b) => gewicht(b).compareTo(gewicht(a))))
                .take(4)
                .toList(),
          ),
    ]..sort((a, b) => b.staerke.compareTo(a.staerke));
    return _gemischt(liste, hoechstens);
  }

  /// Takes the strongest neighbours but at most half from one world, so the
  /// view always reaches into the other worlds when it can.
  List<Nachbar> _gemischt(List<Nachbar> liste, int hoechstens) {
    final proWelt = <String, int>{};
    final grenze = math.max(2, (hoechstens / 2).ceil());
    final out = <Nachbar>[];
    final rest = <Nachbar>[];
    for (final n in liste) {
      final c = proWelt[n.eintrag.welt] ?? 0;
      if (c < grenze) {
        proWelt[n.eintrag.welt] = c + 1;
        out.add(n);
      } else {
        rest.add(n);
      }
      if (out.length >= hoechstens) return out;
    }
    for (final n in rest) {
      if (out.length >= hoechstens) break;
      out.add(n);
    }
    return out;
  }

  /// Entries about [thema], ranked like the app search.
  List<IndexEintrag> zuThema(String thema) {
    final treffer = ordneTreffer([for (final e in eintraege) e.treffer], thema);
    final reihe = {for (var i = 0; i < treffer.length; i++) treffer[i]: i};
    final gefunden = [
      for (final e in eintraege)
        if (reihe.containsKey(e.treffer)) e,
    ]..sort((a, b) => reihe[a.treffer]!.compareTo(reihe[b.treffer]!));
    if (gefunden.isNotEmpty) return gefunden;
    // Nothing by title: entries that carry the words of the topic.
    final worte = bedeutungsWorte(thema);
    if (worte.isEmpty) return const [];
    final punkte = <IndexEintrag, double>{};
    for (final w in worte) {
      for (final e in _mit[w] ?? const <IndexEintrag>[]) {
        punkte[e] = (punkte[e] ?? 0) + gewicht(w);
      }
    }
    final liste = punkte.keys.toList()
      ..sort((a, b) => punkte[b]!.compareTo(punkte[a]!));
    return liste;
  }

  /// The topic split by world: at most [proWelt] entries each.
  Map<String, List<IndexEintrag>> nachWelten(String thema, {int proWelt = 6}) {
    final out = {for (final w in weltenReihe) w: <IndexEintrag>[]};
    for (final e in zuThema(thema)) {
      final l = out[e.welt]!;
      if (l.length < proWelt) l.add(e);
    }
    return out;
  }

  /// Words that carry the topic in two or more worlds: these are the bridges
  /// between the worlds. Most worlds first, then the rarest word.
  List<Bruecke> bruecken(Map<String, List<IndexEintrag>> welten,
      {String thema = '', int hoechstens = 10}) {
    final eigene = bedeutungsWorte(thema);
    final wo = <String, Set<String>>{};
    for (final entry in welten.entries) {
      for (final e in entry.value) {
        for (final w in e.worte) {
          if (eigene.contains(w) || _zuHaeufig(w)) continue;
          (wo[w] ??= {}).add(entry.key);
        }
      }
    }
    final liste = [
      for (final p in wo.entries)
        if (p.value.length >= 2)
          Bruecke(p.key, [
            for (final w in weltenReihe)
              if (p.value.contains(w)) w
          ]),
    ]..sort((a, b) {
        final c = b.welten.length.compareTo(a.welten.length);
        return c != 0 ? c : gewicht(b.wort).compareTo(gewicht(a.wort));
      });
    return liste.take(hoechstens).toList();
  }
}
