// The personal picture of what someone reads, computed on the phone only.
//
// Input are "signals" (an opened page, a finished lesson, a saved entry, a
// book in progress) and "candidates" (entries of the app's search register).
// Output:
//   * WissensProfil   themes with weights and how much of each world was read
//   * empfehle(...)   recommendations, each with the reason in plain words
//   * verbindungen()  surprising pairs from two worlds that share a theme
//   * wegStufe(...)   the stage of the personal path in one world
//
// Everything is plain Dart without Flutter, so it runs in an isolate and is
// covered by unit tests. Nothing here leaves the phone.

import 'dart:math' as math;

import 'wissen_worte.dart';

const kWelten = ['materie', 'energie', 'vorhang', 'ursprung'];

const kWeltNamen = {
  'materie': 'Materie',
  'energie': 'Energie',
  'vorhang': 'Vorhang',
  'ursprung': 'Ursprung',
};

/// Something the person did with the content of the app.
class Signal {
  const Signal({
    required this.titel,
    required this.welt,
    this.quelle = '',
    this.id = '',
    this.text = '',
    this.zeit,
    this.gewicht = 1,
  });

  final String titel;
  final String welt;

  /// Source and id in the search register; empty when not known.
  final String quelle;
  final String id;

  /// A little more text about the entry (key words, first sentences).
  final String text;
  final DateTime? zeit;

  /// 1 opened, 1.5 lesson done, 2 saved, up to 2 for a book in progress.
  final double gewicht;

  String get schluessel => quelle.isEmpty ? 'titel|$titel' : '$quelle|$id';
}

/// An entry of the app that could be shown to the person.
class Kandidat {
  const Kandidat({
    required this.quelle,
    required this.id,
    required this.titel,
    required this.untertitel,
    required this.welt,
    this.text = '',
  });

  final String quelle;
  final String id;
  final String titel;
  final String untertitel;
  final String welt;

  /// First part of the content; only used to find themes.
  final String text;

  String get schluessel => '$quelle|$id';
}

class ThemaGewicht {
  const ThemaGewicht(this.norm, this.anzeige, this.gewicht, this.herkunft);

  final String norm;
  final String anzeige;
  final double gewicht;

  /// Title of the entry that gave this theme the most weight.
  final String herkunft;
}

class WeltStand {
  const WeltStand(this.welt, this.anzahl, this.zuletzt);

  final String welt;

  /// Different entries read in this world.
  final int anzahl;
  final DateTime? zuletzt;

  String get stufe => wegStufe(anzahl);
  double get fortschritt => wegFortschritt(anzahl);
}

const _stufen = [
  (0, 'Noch nicht betreten'),
  (1, 'Erste Schritte'),
  (4, 'Unterwegs'),
  (12, 'Vertieft'),
  (30, 'Zuhause'),
];

/// Stage of the path in one world after [anzahl] different entries.
String wegStufe(int anzahl) {
  var name = _stufen.first.$2;
  for (final (ab, n) in _stufen) {
    if (anzahl >= ab) name = n;
  }
  return name;
}

/// 0..1 on the way to the next stage; 1 at the last stage.
double wegFortschritt(int anzahl) {
  for (var i = 0; i < _stufen.length - 1; i++) {
    final von = _stufen[i].$1;
    final bis = _stufen[i + 1].$1;
    if (anzahl < bis) return (anzahl - von) / (bis - von);
  }
  return 1;
}

/// Entries still needed for the next stage, 0 at the last one.
int bisNaechsteStufe(int anzahl) {
  for (final (ab, _) in _stufen) {
    if (anzahl < ab) return ab - anzahl;
  }
  return 0;
}

class WissensProfil {
  const WissensProfil({
    required this.themen,
    required this.welten,
    required this.anzahl,
  });

  /// Strongest first.
  final List<ThemaGewicht> themen;
  final Map<String, WeltStand> welten;

  /// Different entries in all.
  final int anzahl;

  bool get leer => anzahl == 0;

  /// World with the fewest entries; the first of [kWelten] on a tie.
  String get leisesteWelt {
    var best = kWelten.first;
    for (final w in kWelten) {
      if ((welten[w]?.anzahl ?? 0) < (welten[best]?.anzahl ?? 0)) best = w;
    }
    return best;
  }

  /// [vorlieben]: theme key -> factor from "Passt" / "Nicht für mich".
  factory WissensProfil.aus(
    List<Signal> signale, {
    DateTime? jetzt,
    Map<String, double> vorlieben = const {},
    double halbwertTage = 45,
  }) {
    final now = jetzt ?? DateTime.now();
    // One signal per entry: the strongest weight, the newest time.
    final proEintrag = <String, Signal>{};
    for (final s in signale) {
      if (s.titel.trim().isEmpty) continue;
      final alt = proEintrag[s.schluessel];
      if (alt == null) {
        proEintrag[s.schluessel] = s;
        continue;
      }
      final zeit = _spaeter(alt.zeit, s.zeit);
      proEintrag[s.schluessel] = Signal(
        titel: alt.titel,
        welt: alt.welt.isEmpty ? s.welt : alt.welt,
        quelle: alt.quelle,
        id: alt.id,
        text: alt.text.length >= s.text.length ? alt.text : s.text,
        zeit: zeit,
        gewicht: math.max(alt.gewicht, s.gewicht),
      );
    }

    final gewichte = <String, double>{};
    final anzeige = <String, String>{};
    final herkunft = <String, (double, String)>{};
    final zaehler = <String, int>{};
    final zuletzt = <String, DateTime>{};

    for (final s in proEintrag.values) {
      if (kWelten.contains(s.welt)) {
        zaehler[s.welt] = (zaehler[s.welt] ?? 0) + 1;
        final z = s.zeit;
        if (z != null && (zuletzt[s.welt]?.isBefore(z) ?? true)) {
          zuletzt[s.welt] = z;
        }
      }
      final alterTage = s.zeit == null
          ? halbwertTage
          : math.max(0, now.difference(s.zeit!).inHours / 24);
      final frische = math.pow(0.5, alterTage / halbwertTage).toDouble();
      final basis = s.gewicht * frische;
      void zaehle(Wort w, double faktor) {
        final g = basis * faktor;
        gewichte[w.norm] = (gewichte[w.norm] ?? 0) + g;
        anzeige.putIfAbsent(w.norm, () => w.anzeige);
        final h = herkunft[w.norm];
        if (h == null || g > h.$1) herkunft[w.norm] = (g, s.titel);
      }

      final imTitel = <String>{};
      for (final w in wichtigeWorte(s.titel, hoechstens: 8)) {
        imTitel.add(w.norm);
        zaehle(w, 2);
      }
      for (final w in wichtigeWorte(s.text, hoechstens: 20)) {
        if (!imTitel.contains(w.norm)) zaehle(w, 1);
      }
    }

    final themen = [
      for (final e in gewichte.entries)
        ThemaGewicht(
          e.key,
          anzeige[e.key] ?? e.key,
          e.value * (vorlieben[e.key] ?? 1),
          herkunft[e.key]?.$2 ?? '',
        ),
    ]
      ..removeWhere((t) => t.gewicht <= 0)
      ..sort((a, b) => b.gewicht.compareTo(a.gewicht));

    return WissensProfil(
      themen: themen,
      welten: {
        for (final w in kWelten) w: WeltStand(w, zaehler[w] ?? 0, zuletzt[w]),
      },
      anzahl: proEintrag.length,
    );
  }

  static DateTime? _spaeter(DateTime? a, DateTime? b) {
    if (a == null) return b;
    if (b == null) return a;
    return a.isAfter(b) ? a : b;
  }
}

/// A recommendation and why it was chosen, in plain words.
class Empfehlung {
  const Empfehlung(this.kandidat, this.punkte, this.gruende, this.themen);

  final Kandidat kandidat;
  final double punkte;
  final List<String> gruende;

  /// Theme keys that matched, for "Passt" / "Nicht für mich".
  final List<String> themen;
}

/// Themes of a candidate: title words count double.
class _KandidatWorte {
  _KandidatWorte(this.titel, this.text);
  final List<Wort> titel;
  final List<Wort> text;
}

_KandidatWorte _worteVon(Kandidat k) => _KandidatWorte(
      wichtigeWorte('${k.titel} ${k.untertitel}', hoechstens: 10),
      wichtigeWorte(k.text, hoechstens: 30),
    );

/// Up to [anzahl] candidates that fit the themes of [profil]. Entries in
/// [bekannt] (already read) and [abgelehnt] are left out. At most half from
/// one world and four from one source, so the list stays varied.
List<Empfehlung> empfehle(
  WissensProfil profil,
  List<Kandidat> kandidaten, {
  Set<String> bekannt = const {},
  Set<String> abgelehnt = const {},
  int anzahl = 12,
}) {
  if (profil.leer || profil.themen.isEmpty || kandidaten.isEmpty) {
    return const [];
  }
  final top = {for (final t in profil.themen.take(40)) t.norm: t};
  final worte = [for (final k in kandidaten) _worteVon(k)];

  // How rare a theme is among all candidates: rare themes say more.
  final df = <String, int>{};
  for (final w in worte) {
    for (final n in {
      ...w.titel.map((x) => x.norm),
      ...w.text.map((x) => x.norm)
    }) {
      df[n] = (df[n] ?? 0) + 1;
    }
  }
  final n = kandidaten.length;
  double idf(String norm) => math.log((n + 1) / ((df[norm] ?? 0) + 1)) + 1;

  final leise = profil.leisesteWelt;
  final leiseAnzahl = profil.welten[leise]?.anzahl ?? 0;
  final vielAnzahl =
      profil.welten.values.fold<int>(0, (m, w) => math.max(m, w.anzahl));
  final ausgleich = profil.anzahl >= 3 && vielAnzahl >= leiseAnzahl + 3;

  final roh = <Empfehlung>[];
  for (var i = 0; i < kandidaten.length; i++) {
    final k = kandidaten[i];
    if (bekannt.contains(k.schluessel) || abgelehnt.contains(k.schluessel)) {
      continue;
    }
    final beitrag = <String, double>{};
    void pruefe(Wort w, double faktor) {
      final t = top[w.norm];
      if (t == null) return;
      final p = t.gewicht * faktor * idf(w.norm);
      if (p > (beitrag[w.norm] ?? 0)) beitrag[w.norm] = p;
    }

    for (final w in worte[i].titel) {
      pruefe(w, 2);
    }
    for (final w in worte[i].text) {
      pruefe(w, 1);
    }
    if (beitrag.isEmpty) continue;
    var punkte = beitrag.values.fold<double>(0, (s, v) => s + v);
    final reihe = beitrag.keys.toList()
      ..sort((a, b) => beitrag[b]!.compareTo(beitrag[a]!));
    final erstes = top[reihe.first]!;
    final gruende = <String>[
      erstes.herkunft.isEmpty
          ? 'Passt zu deinem Thema „${erstes.anzeige}“.'
          : 'Passt zu „${erstes.anzeige}“, das kam in „${erstes.herkunft}“ vor.',
      if (reihe.length > 1)
        'Auch dabei: ${reihe.skip(1).take(2).map((x) => top[x]!.anzeige).join(', ')}.',
    ];
    if (ausgleich && k.welt == leise) {
      punkte *= 1.25;
      gruende.add(
          'Aus der Welt ${kWeltNamen[leise]}, in der du bisher wenig warst.');
    }
    roh.add(Empfehlung(k, punkte, gruende, reihe.take(3).toList()));
  }
  roh.sort((a, b) => b.punkte.compareTo(a.punkte));

  final proWelt = <String, int>{};
  final proQuelle = <String, int>{};
  final maxWelt = (anzahl / 2).ceil();
  final out = <Empfehlung>[];
  for (final e in roh) {
    final w = e.kandidat.welt;
    final q = e.kandidat.quelle;
    if ((proWelt[w] ?? 0) >= maxWelt || (proQuelle[q] ?? 0) >= 4) continue;
    proWelt[w] = (proWelt[w] ?? 0) + 1;
    proQuelle[q] = (proQuelle[q] ?? 0) + 1;
    out.add(e);
    if (out.length >= anzahl) break;
  }
  return out;
}

/// Two entries from different worlds that share a theme.
class Verbindung {
  const Verbindung(this.a, this.b, this.wort, this.ausDeinenThemen);

  final Kandidat a;
  final Kandidat b;

  /// The shared theme as it is written.
  final String wort;

  /// True when the theme is one of the person's own themes.
  final bool ausDeinenThemen;
}

/// Up to [anzahl] surprising pairs. The same [seed] gives the same pairs,
/// so the feed of a day stays the same until "Neu mischen". Themes of
/// [bevorzugt] (the person's own) come first when they connect two worlds.
List<Verbindung> verbindungen(
  List<Kandidat> kandidaten,
  int seed, {
  int anzahl = 6,
  List<String> bevorzugt = const [],
}) {
  final r = math.Random(seed);
  // theme -> world -> candidates (title hits first)
  final index = <String, Map<String, List<int>>>{};
  final imTitel = <String, Set<int>>{};
  final anzeige = <String, String>{};
  for (var i = 0; i < kandidaten.length; i++) {
    final k = kandidaten[i];
    if (!kWelten.contains(k.welt)) continue;
    final titelWorte =
        wichtigeWorte('${k.titel} ${k.untertitel}', hoechstens: 8);
    final textWorte = wichtigeWorte(k.text, hoechstens: 15);
    for (final w in [...titelWorte, ...textWorte]) {
      final proWelt = index.putIfAbsent(w.norm, () => {});
      final liste = proWelt.putIfAbsent(k.welt, () => []);
      if (!liste.contains(i)) liste.add(i);
      anzeige.putIfAbsent(w.norm, () => w.anzeige);
    }
    for (final w in titelWorte) {
      imTitel.putIfAbsent(w.norm, () => {}).add(i);
    }
  }

  bool geeignet(String norm) {
    final proWelt = index[norm];
    if (proWelt == null || proWelt.length < 2 || norm.length < 6) return false;
    final gesamt = proWelt.values.fold<int>(0, (s, l) => s + l.length);
    return gesamt >= 2 && gesamt <= 40 && (imTitel[norm]?.isNotEmpty ?? false);
  }

  final eigene = [
    for (final b in bevorzugt)
      if (geeignet(b)) b
  ];
  final andere = [
    for (final n in index.keys)
      if (geeignet(n)) n
  ]..sort();
  andere.shuffle(r);
  final reihe = <String>[
    ...eigene.take((anzahl / 2).ceil()),
    ...andere.where((n) => !eigene.contains(n)),
  ];

  final benutzt = <int>{};
  final out = <Verbindung>[];
  for (final norm in reihe) {
    if (out.length >= anzahl) break;
    final proWelt = index[norm]!;
    final welten = proWelt.keys.toList()..sort();
    welten.shuffle(r);
    int? waehle(String welt) {
      final liste = proWelt[welt]!.where((i) => !benutzt.contains(i)).toList();
      if (liste.isEmpty) return null;
      final titel =
          liste.where((i) => imTitel[norm]?.contains(i) ?? false).toList();
      final aus = titel.isNotEmpty ? titel : liste;
      return aus[r.nextInt(aus.length)];
    }

    int? a;
    int? b;
    for (final w in welten) {
      final i = waehle(w);
      if (i == null) continue;
      if (a == null) {
        a = i;
      } else if (kandidaten[i].welt != kandidaten[a].welt) {
        b = i;
        break;
      }
    }
    if (a == null || b == null) continue;
    benutzt
      ..add(a)
      ..add(b);
    out.add(Verbindung(kandidaten[a], kandidaten[b], anzeige[norm] ?? norm,
        eigene.contains(norm)));
  }
  return out;
}
