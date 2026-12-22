// Logic of the detective tools of the Tresor: investigating a file on one's
// own, questioning a witness with nothing but his recorded words, the
// progress per archive room, the money trail, who knew what and when, the
// dossiers of people and the panoramas of the rooms. Pure Dart, no Flutter.

import 'dart:math' as math;

import 'tresor_interaktiv.dart';
import 'tresor_look.dart';
import 'tresor_modell.dart';
import 'tresor_stuecke.dart';

String _s(Object? v) => v == null ? '' : '$v';

List<Map> _liste(Object? v) => v is List ? v.whereType<Map>().toList() : [];

double? _zahl(Object? v) {
  if (v is num) return v.toDouble();
  return double.tryParse(_s(v));
}

/// A number that stays the same on every device and every start, unlike
/// String.hashCode.
int tresorSamen(String text) {
  var h = 17;
  for (final c in text.codeUnits) {
    h = (h * 31 + c) & 0x3fffffff;
  }
  return h;
}

// ── Exhibits with their structured data ──────────────────────────────────

/// One exhibit with the parts of its data the detective tools need.
class TresorBeweis {
  const TresorBeweis(this.stueck,
      {this.akteId = '',
      this.datum = '',
      this.fluesse = const [],
      this.wissen = const []});

  final TresorStueck stueck;

  /// File the exhibit belongs to.
  final String akteId;

  /// Date of a station of the course, for example 1976-07-14 or 1984.
  final String datum;
  final List<TresorGeldFluss> fluesse;
  final List<TresorWissen> wissen;

  factory TresorBeweis.aus(Map m) {
    final d = m['data'] is Map ? m['data'] as Map : const {};
    final s = TresorStueck.aus(m);
    return TresorBeweis(s,
        akteId: _s(m['entry_id']),
        datum: _s(d['datum']),
        fluesse: TresorGeldFluss.ausListe(d['fluesse'], s),
        wissen: TresorWissen.ausListe(d['wissen'], s));
  }
}

// ── Money trail ───────────────────────────────────────────────────────────

/// One payment: who paid whom how much, with the exhibit that says so.
class TresorGeldFluss {
  const TresorGeldFluss({
    required this.von,
    required this.an,
    required this.betrag,
    required this.waehrung,
    this.jahr = '',
    this.zusatz = '',
    this.stueckId = '',
    this.stueckTitel = '',
    this.stueckText = '',
    this.quelleTitel = '',
    this.quelleUrl = '',
  });

  final String von;
  final String an;
  final double betrag;
  final String waehrung;
  final String jahr;

  /// For example "im Monat", "mehr als" or "bewilligt".
  final String zusatz;
  final String stueckId;
  final String stueckTitel;
  final String stueckText;
  final String quelleTitel;
  final String quelleUrl;

  String get betragText => tresorGeldText(betrag, waehrung);

  /// Payments without payer, payee or a positive amount are left out.
  static List<TresorGeldFluss> ausListe(Object? v, TresorStueck s) => [
        for (final m in _liste(v))
          if (_s(m['von']).trim().isNotEmpty &&
              _s(m['an']).trim().isNotEmpty &&
              (_zahl(m['betrag']) ?? 0) > 0 &&
              (_zahl(m['betrag']) ?? 0).isFinite)
            TresorGeldFluss(
              von: _s(m['von']).trim(),
              an: _s(m['an']).trim(),
              betrag: _zahl(m['betrag'])!,
              waehrung: _s(m['waehrung']).trim(),
              jahr: _s(m['jahr']).trim(),
              zusatz: _s(m['zusatz']).trim(),
              stueckId: s.id,
              stueckTitel: s.titel,
              stueckText: s.text,
              quelleTitel: s.quelleTitel,
              quelleUrl: s.quelleUrl,
            ),
      ];
}

String _deutscheZahl(double v, int stellen) {
  var t = v.toStringAsFixed(stellen);
  if (t.contains('.')) {
    t = t.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  final teile = t.split('.');
  final ganz = teile.first;
  final buf = StringBuffer();
  for (var i = 0; i < ganz.length; i++) {
    if (i > 0 && (ganz.length - i) % 3 == 0) buf.write('.');
    buf.write(ganz[i]);
  }
  if (teile.length > 1) buf.write(',${teile[1]}');
  return buf.toString();
}

/// 1920000000 Dollar as "1,92 Mrd. Dollar", 386486 as "386.486 Dollar".
String tresorGeldText(double betrag, String waehrung) {
  final w = waehrung.isEmpty ? '' : ' $waehrung';
  if (betrag >= 1e9) return '${_deutscheZahl(betrag / 1e9, 2)} Mrd.$w';
  if (betrag >= 1e6) return '${_deutscheZahl(betrag / 1e6, 2)} Mio.$w';
  return '${_deutscheZahl(betrag, 2)}$w';
}

/// A payer or payee on the drawing.
class TresorGeldKnoten {
  const TresorGeldKnoten(this.name, this.oben, this.hoehe, this.summe);
  final String name;
  final double oben;
  final double hoehe;

  /// Amounts by currency, as text.
  final String summe;

  double get mitte => oben + hoehe / 2;
}

/// The band of one payment between its two ends.
class TresorGeldBand {
  const TresorGeldBand(this.fluss, this.links, this.rechts, this.dicke);
  final TresorGeldFluss fluss;

  /// Middle of the band at the payer and at the payee.
  final double links;
  final double rechts;
  final double dicke;
}

class TresorGeldLayout {
  const TresorGeldLayout(this.hoehe, this.links, this.rechts, this.baender);
  final double hoehe;
  final List<TresorGeldKnoten> links;
  final List<TresorGeldKnoten> rechts;
  final List<TresorGeldBand> baender;

  static const leer = TresorGeldLayout(0, [], [], []);
}

/// Smooth course from 0 to 1, the shape of every band.
double tresorKurve(double t) {
  final x = t.clamp(0.0, 1.0);
  return x * x * (3 - 2 * x);
}

/// Places payers on the left, payees on the right and a band for every
/// payment. Thickness follows the size of the amount on a log scale, so a
/// billion and a hundred dollars both stay visible.
TresorGeldLayout tresorGeldLayout(List<TresorGeldFluss> fluesse,
    {double duenn = 6,
    double dick = 30,
    double luecke = 22,
    double mindest = 18}) {
  if (fluesse.isEmpty) return TresorGeldLayout.leer;
  final logs = [for (final f in fluesse) math.log(f.betrag) / math.ln10];
  final lo = logs.reduce(math.min);
  final hi = logs.reduce(math.max);
  double dickeVon(int i) => hi - lo < 0.001
      ? (duenn + dick) / 2
      : duenn + (dick - duenn) * (logs[i] - lo) / (hi - lo);

  List<TresorGeldKnoten> stapel(List<String> namen,
      String Function(TresorGeldFluss) seite, Map<String, double> unten) {
    final out = <TresorGeldKnoten>[];
    var y = 0.0;
    for (final n in namen) {
      var h = 0.0;
      final summen = <String, double>{};
      for (var i = 0; i < fluesse.length; i++) {
        if (seite(fluesse[i]) != n) continue;
        h += dickeVon(i) + 4;
        final w = fluesse[i].waehrung;
        summen[w] = (summen[w] ?? 0) + fluesse[i].betrag;
      }
      final roh = math.max(h - 4, 0.0);
      h = math.max(roh, mindest);
      out.add(TresorGeldKnoten(
          n,
          y,
          h,
          [for (final e in summen.entries) tresorGeldText(e.value, e.key)]
              .join(' + ')));
      // The bands sit in the middle of a node that is taller than they are.
      unten[n] = y + (h - roh) / 2;
      y += h + luecke;
    }
    return out;
  }

  final vonNamen = <String>[];
  final anNamen = <String>[];
  for (final f in fluesse) {
    if (!vonNamen.contains(f.von)) vonNamen.add(f.von);
    if (!anNamen.contains(f.an)) anNamen.add(f.an);
  }
  final startL = <String, double>{};
  final startR = <String, double>{};
  final links = stapel(vonNamen, (f) => f.von, startL);
  final rechts = stapel(anNamen, (f) => f.an, startR);
  final hl = links.isEmpty ? 0.0 : links.last.oben + links.last.hoehe;
  final hr = rechts.isEmpty ? 0.0 : rechts.last.oben + rechts.last.hoehe;
  final hoehe = math.max(hl, hr);
  // The shorter side is centred against the taller one.
  final versatzL = (hoehe - hl) / 2;
  final versatzR = (hoehe - hr) / 2;
  List<TresorGeldKnoten> verschoben(List<TresorGeldKnoten> k, double d) => [
        for (final x in k)
          TresorGeldKnoten(x.name, x.oben + d, x.hoehe, x.summe)
      ];
  final baender = <TresorGeldBand>[];
  final fuellL = <String, double>{};
  final fuellR = <String, double>{};
  for (var i = 0; i < fluesse.length; i++) {
    final f = fluesse[i];
    final d = dickeVon(i);
    final l = startL[f.von]! + versatzL + (fuellL[f.von] ?? 0);
    final r = startR[f.an]! + versatzR + (fuellR[f.an] ?? 0);
    fuellL[f.von] = (fuellL[f.von] ?? 0) + d + 4;
    fuellR[f.an] = (fuellR[f.an] ?? 0) + d + 4;
    baender.add(TresorGeldBand(f, l + d / 2, r + d / 2, d));
  }
  return TresorGeldLayout(hoehe, verschoben(links, versatzL),
      verschoben(rechts, versatzR), baender);
}

/// Middle of a band at [x] between the two columns [x0] and [x1].
double tresorBandMitte(TresorGeldBand b, double x, double x0, double x1) {
  final t = x1 <= x0 ? 0.0 : (x - x0) / (x1 - x0);
  return b.links + (b.rechts - b.links) * tresorKurve(t);
}

/// The band under a tap, the thinnest first when two overlap.
TresorGeldBand? tresorGeldBandBei(
    TresorGeldLayout l, double x, double y, double x0, double x1,
    {double rand = 6}) {
  if (x < x0 - rand || x > x1 + rand) return null;
  TresorGeldBand? best;
  for (final b in l.baender) {
    final m = tresorBandMitte(b, x, x0, x1);
    if ((y - m).abs() <= b.dicke / 2 + rand &&
        (best == null || b.dicke < best.dicke)) {
      best = b;
    }
  }
  return best;
}

/// Files with payments, the one with the most first.
Map<String, List<TresorGeldFluss>> tresorGeldNachAkte(
    List<TresorBeweis> beweise) {
  final out = <String, List<TresorGeldFluss>>{};
  for (final b in beweise) {
    if (b.fluesse.isEmpty) continue;
    out.putIfAbsent(b.akteId, () => []).addAll(b.fluesse);
  }
  final keys = out.keys.toList()
    ..sort((a, b) {
      final z = out[b]!.length.compareTo(out[a]!.length);
      return z != 0 ? z : a.compareTo(b);
    });
  return {for (final k in keys) k: out[k]!};
}

// ── Who knew what and when ────────────────────────────────────────────────

/// From [ab] on, [wer] knew [was]. The exhibit is the proof.
class TresorWissen {
  const TresorWissen({
    required this.wer,
    required this.ab,
    required this.was,
    this.zeitText = '',
    this.stueckTitel = '',
    this.stueckText = '',
    this.quelleTitel = '',
    this.quelleUrl = '',
  });
  final String wer;

  /// Date as 1976-07-14, 1984-06 or 1961.
  final String ab;
  final String was;

  /// The date as it stands in the file, for example "14. Juli 1976".
  final String zeitText;
  final String stueckTitel;
  final String stueckText;
  final String quelleTitel;
  final String quelleUrl;

  double? get wert => tresorDatumWert(ab);

  static List<TresorWissen> ausListe(Object? v, TresorStueck s) => [
        for (final m in _liste(v))
          if (_s(m['wer']).trim().isNotEmpty &&
              _s(m['was']).trim().isNotEmpty &&
              tresorDatumWert(_s(m['ab'])) != null)
            TresorWissen(
              wer: _s(m['wer']).trim(),
              ab: _s(m['ab']).trim(),
              was: _s(m['was']).trim(),
              zeitText: s.zeit,
              stueckTitel: s.titel,
              stueckText: s.text,
              quelleTitel: s.quelleTitel,
              quelleUrl: s.quelleUrl,
            ),
      ];
}

final _datum = RegExp(r'^(-?\d{1,4})(?:-(\d{1,2}))?(?:-(\d{1,2}))?');

/// 1976-07-14 as a year with its fraction; null when it is no date.
double? tresorDatumWert(String text) {
  final m = _datum.firstMatch(text.trim());
  if (m == null) return null;
  final j = int.parse(m.group(1)!);
  final mo = int.tryParse(m.group(2) ?? '') ?? 0;
  final t = int.tryParse(m.group(3) ?? '') ?? 0;
  if (mo > 12 || t > 31) return null;
  if (mo == 0) return j.toDouble();
  return j + (mo - 1) / 12 + (t == 0 ? 0 : (t - 1) / 365);
}

/// One lane of the track: an actor and what he learnt, oldest first.
class TresorWissensSpur {
  const TresorWissensSpur(this.wer, this.eintraege);
  final String wer;
  final List<TresorWissen> eintraege;
  double get ab => eintraege.first.wert ?? 0;
}

class TresorWissensBild {
  const TresorWissensBild(this.spuren, this.von, this.bis, this.marken);
  final List<TresorWissensSpur> spuren;
  final double von;
  final double bis;

  /// Further stations of the file on the axis, as year values.
  final List<double> marken;

  /// Place of [wert] between 0 and 1 on the axis.
  double anteil(double wert) =>
      bis <= von ? 0.5 : ((wert - von) / (bis - von)).clamp(0.0, 1.0);

  /// Whole years worth a label, at most [hoechstens].
  List<int> jahre({int hoechstens = 6}) {
    final a = von.ceil();
    final b = bis.floor();
    if (b < a) return [von.round()];
    final schritt = math.max(1, ((b - a) / (hoechstens - 1)).ceil());
    return [for (var j = a; j <= b; j += schritt) j];
  }
}

/// Lanes per actor, the one who knew first on top. [stationen] are the dates
/// of the other stations of the file, shown as ticks.
TresorWissensBild tresorWissensBild(List<TresorWissen> wissen,
    {List<String> stationen = const []}) {
  final gruppen = <String, List<TresorWissen>>{};
  for (final w in wissen) {
    if (w.wert == null) continue;
    gruppen.putIfAbsent(w.wer, () => []).add(w);
  }
  final spuren = [
    for (final g in gruppen.entries)
      TresorWissensSpur(
          g.key, g.value..sort((a, b) => a.wert!.compareTo(b.wert!))),
  ]..sort((a, b) {
      final z = a.ab.compareTo(b.ab);
      return z != 0 ? z : a.wer.compareTo(b.wer);
    });
  final marken = [
    for (final s in stationen)
      if (tresorDatumWert(s) != null) tresorDatumWert(s)!,
  ];
  final alle = [
    for (final s in spuren)
      for (final e in s.eintraege) e.wert!,
    ...marken,
  ];
  if (alle.isEmpty) return const TresorWissensBild([], 0, 1, []);
  var lo = alle.reduce(math.min);
  var hi = alle.reduce(math.max);
  if (hi - lo < 1) {
    lo -= 0.5;
    hi += 0.5;
  }
  final rand = (hi - lo) * 0.06;
  return TresorWissensBild(spuren, lo - rand, hi + rand, marken);
}

// ── Investigating a file on one's own ────────────────────────────────────

/// One clue that is turned over.
class TresorSpur {
  const TresorSpur(this.art, this.titel, this.text,
      {this.zeit = '', this.quelleTitel = '', this.quelleUrl = ''});

  /// What kind of clue it is, for the label: Ablauf, Dokument, Wortlaut …
  final String art;
  final String titel;
  final String text;
  final String zeit;
  final String quelleTitel;
  final String quelleUrl;
}

/// A question of the investigation; answered once, no second try.
class TresorVerhoer {
  const TresorVerhoer(this.frage, this.antworten, this.richtig, this.erklaerung,
      {this.fallId = '', this.quelleTitel = '', this.quelleUrl = ''});
  final String frage;
  final List<String> antworten;
  final int richtig;
  final String erklaerung;

  /// Set for a question written by hand for a case.
  final String fallId;
  final String quelleTitel;
  final String quelleUrl;

  bool get vonHand => fallId.isNotEmpty;
}

/// A step: a clue, a question or the verdict at the end.
class TresorErmittlungsSchritt {
  const TresorErmittlungsSchritt.spur(TresorSpur s)
      : spur = s,
        frage = null;
  const TresorErmittlungsSchritt.frage(TresorVerhoer f)
      : spur = null,
        frage = f;
  const TresorErmittlungsSchritt.urteil()
      : spur = null,
        frage = null;

  final TresorSpur? spur;
  final TresorVerhoer? frage;
  bool get istUrteil => spur == null && frage == null;
}

/// The verdicts a person can give, in this order.
const tresorUrteile = <String, String>{
  'belegt': 'Belegt: Die Akten tragen die Geschichte.',
  'umstritten': 'Umstritten: Es gibt Unterlagen, aber mehrere Deutungen.',
  'widerlegt': 'Bestritten: Behörden, Gerichte oder Fachleute sehen es anders.',
  'faelschung': 'Gefälscht: Das Papier selbst ist nicht echt.',
};

class TresorErmittlung {
  const TresorErmittlung(this.akte, this.schritte);
  final TresorAkte akte;
  final List<TresorErmittlungsSchritt> schritte;

  List<TresorVerhoer> get fragen => [
        for (final s in schritte)
          if (s.frage != null) s.frage!,
      ];

  List<TresorSpur> get spuren => [
        for (final s in schritte)
          if (s.spur != null) s.spur!,
      ];

  /// Questions plus the verdict.
  int get wertungen => fragen.length + 1;
}

/// [richtig] placed at a fixed place among [falsche], chosen by [samen].
List<String> _mischen(String richtig, List<String> falsche, int samen) {
  final out = [...falsche];
  out.insert(samen % (falsche.length + 1), richtig);
  return out;
}

/// Two other values out of [kandidaten], chosen by [samen], never [richtig].
List<String> _andere(List<String> kandidaten, String richtig, int samen,
    {int anzahl = 2}) {
  final pool = [
    for (final k in kandidaten.toSet())
      if (k.trim().isNotEmpty && k != richtig) k,
  ]..sort();
  if (pool.length < anzahl) return const [];
  final out = <String>[];
  var i = samen % pool.length;
  while (out.length < anzahl) {
    out.add(pool[i % pool.length]);
    i += 7;
    if (out.toSet().length != out.length) {
      out.removeLast();
      i++;
    }
  }
  return out;
}

TresorSpur _spurAus(TresorBeweis b) {
  final s = b.stueck;
  final art = switch (s.teil) {
    'zeit' => 'Ablauf',
    'dokument' => 'Dokument',
    'nachricht' => 'Im Wortlaut',
    'zahl' => 'Zahl',
    'geld' => 'Spur des Geldes',
    'frage' => 'Offene Frage',
    'andere' => 'Was erzählt wird',
    'offiziell' => 'Was offiziell gilt',
    _ => 'Beweisstück',
  };
  final wer = [
    if (s.von.isNotEmpty) 'Von ${s.von}',
    if (s.an.isNotEmpty) 'an ${s.an}',
  ].join(' ');
  final text = s.teil == 'zahl' && s.wert.isNotEmpty
      ? '${s.wert}${s.text.isEmpty ? '' : '\n${s.text}'}'
      : s.teil == 'nachricht' && wer.isNotEmpty
          ? '$wer:\n${s.text}'
          : s.text;
  return TresorSpur(art, s.titel, text,
      zeit: s.zeit, quelleTitel: s.quelleTitel, quelleUrl: s.quelleUrl);
}

/// The investigation of [akte]: clues from its exhibits, questions made from
/// its data and questions written by hand for its cases, then the verdict.
/// The same file always gives the same investigation.
TresorErmittlung tresorErmittlungBauen(
  TresorAkte akte,
  List<TresorBeweis> beweise, {
  List<TresorFall> faelle = const [],
  List<TresorAkte> alle = const [],
}) {
  final samen = tresorSamen(akte.id);
  List<TresorBeweis> teil(String t) => [
        for (final b in beweise)
          if (b.stueck.teil == t) b
      ];

  final zeit = teil('zeit')
    ..sort((a, b) => (tresorDatumWert(a.datum) ?? 0)
        .compareTo(tresorDatumWert(b.datum) ?? 0));
  final spuren = <TresorSpur>[
    if (akte.kurz.isNotEmpty)
      TresorSpur('Ausgangslage', akte.titel, akte.kurz,
          zeit: akte.zeit, quelleTitel: akte.herkunft, quelleUrl: akte.url),
    for (final b in zeit.take(3)) _spurAus(b),
    for (final b in teil('dokument').take(2)) _spurAus(b),
    for (final b in teil('nachricht').take(2)) _spurAus(b),
    for (final b in teil('zahl').take(1)) _spurAus(b),
    for (final b in teil('geld').take(1)) _spurAus(b),
    for (final b in teil('andere').take(1)) _spurAus(b),
    for (final b in teil('offiziell').take(1)) _spurAus(b),
    for (final b in teil('frage').take(1)) _spurAus(b),
  ];
  if (spuren.length <= 1 && akte.auszug.isNotEmpty) {
    spuren.add(TresorSpur('Auszug im Original', akte.herkunft, akte.auszug,
        quelleTitel: akte.herkunft, quelleUrl: akte.url));
  }
  if (spuren.length <= 1 && akte.analyse.isNotEmpty) {
    spuren.add(TresorSpur('Was die Akten zeigen', akte.titel, akte.analyse,
        quelleTitel: akte.herkunft, quelleUrl: akte.url));
  }

  final fragen = <TresorVerhoer>[];
  // Written by hand: the steps of the cases that point to this file.
  for (final f in faelle) {
    for (final st in f.schritte) {
      if (st.akte != akte.id || fragen.length >= 3) continue;
      fragen.add(TresorVerhoer(
          st.frage, st.antworten, st.richtig, st.erklaerung,
          fallId: f.id, quelleTitel: akte.herkunft, quelleUrl: akte.url));
    }
  }

  // Who plays a role here.
  final hier = {for (final p in akte.personen) p.id};
  final mitRolle = [
    for (final p in akte.personen)
      if (p.rolleHier.trim().isNotEmpty) p,
  ];
  if (mitRolle.isNotEmpty) {
    final p = mitRolle[samen % mitRolle.length];
    final fremde = <String>[
      for (final a in alle)
        for (final q in a.personen)
          if (!hier.contains(q.id) && q.art == p.art) q.name,
    ];
    final falsch = _andere(fremde, p.name, samen);
    if (falsch.isNotEmpty) {
      final antworten = _mischen(p.name, falsch, samen);
      fragen.add(TresorVerhoer(
          'Wer ist in dieser Akte „${p.rolleHier}“?',
          antworten,
          antworten.indexOf(p.name),
          '${p.name}${p.rolle.isEmpty ? '' : ', ${p.rolle}'}.',
          quelleTitel: akte.herkunft,
          quelleUrl: akte.url));
    }
  }

  // When something happened.
  final mitZeit = [
    for (final b in zeit)
      if (b.stueck.zeit.trim().isNotEmpty) b,
  ];
  final zeiten = {for (final b in mitZeit) b.stueck.zeit};
  if (zeiten.length >= 3) {
    final b = mitZeit[(samen ~/ 3) % mitZeit.length];
    final falsch = _andere(zeiten.toList(), b.stueck.zeit, samen);
    if (falsch.isNotEmpty) {
      final antworten = _mischen(b.stueck.zeit, falsch, samen ~/ 5);
      fragen.add(TresorVerhoer('Wann war das: „${b.stueck.titel}“?', antworten,
          antworten.indexOf(b.stueck.zeit), b.stueck.text,
          quelleTitel: b.stueck.quelleTitel, quelleUrl: b.stueck.quelleUrl));
    }
  }

  // Who wrote or said it.
  final briefe = [
    for (final b in teil('nachricht'))
      if (b.stueck.von.trim().isNotEmpty) b,
  ];
  final absender = {for (final b in briefe) b.stueck.von};
  if (absender.length >= 3) {
    final b = briefe[(samen ~/ 11) % briefe.length];
    final falsch = _andere(absender.toList(), b.stueck.von, samen ~/ 13);
    if (falsch.isNotEmpty) {
      final antworten = _mischen(b.stueck.von, falsch, samen ~/ 17);
      fragen.add(TresorVerhoer('Von wem stammt: „${b.stueck.titel}“?',
          antworten, antworten.indexOf(b.stueck.von), b.stueck.text,
          quelleTitel: b.stueck.quelleTitel, quelleUrl: b.stueck.quelleUrl));
    }
  }

  // Which figure belongs to what.
  final zahlen = [
    for (final b in teil('zahl'))
      if (b.stueck.wert.trim().isNotEmpty) b,
  ];
  final werte = {for (final b in zahlen) b.stueck.wert};
  if (werte.length >= 3 && fragen.length < 5) {
    final b = zahlen[(samen ~/ 19) % zahlen.length];
    final falsch = _andere(werte.toList(), b.stueck.wert, samen ~/ 23);
    if (falsch.isNotEmpty) {
      final antworten = _mischen(b.stueck.wert, falsch, samen ~/ 29);
      fragen.add(TresorVerhoer(
          'Welche Zahl gehört zu „${b.stueck.titel}“?',
          antworten,
          antworten.indexOf(b.stueck.wert),
          b.stueck.text.isEmpty ? b.stueck.titel : b.stueck.text,
          quelleTitel: b.stueck.quelleTitel,
          quelleUrl: b.stueck.quelleUrl));
    }
  }

  final gewaehlt = fragen.take(5).toList();
  // Two clues, then a question, while there are both.
  final schritte = <TresorErmittlungsSchritt>[];
  var f = 0;
  for (var i = 0; i < spuren.length; i++) {
    schritte.add(TresorErmittlungsSchritt.spur(spuren[i]));
    if (i.isOdd && f < gewaehlt.length) {
      schritte.add(TresorErmittlungsSchritt.frage(gewaehlt[f++]));
    }
  }
  while (f < gewaehlt.length) {
    schritte.add(TresorErmittlungsSchritt.frage(gewaehlt[f++]));
  }
  schritte.add(const TresorErmittlungsSchritt.urteil());
  return TresorErmittlung(akte, schritte);
}

/// One run through an investigation.
class TresorErmittlungsLauf {
  TresorErmittlungsLauf(this.ermittlung);
  final TresorErmittlung ermittlung;

  int _schritt = 0;
  final Map<int, int> _antworten = {};
  String? _urteil;

  int get schritt => _schritt;
  bool get fertig => _urteil != null;
  String? get urteil => _urteil;

  TresorErmittlungsSchritt get aktuell =>
      ermittlung.schritte[math.min(_schritt, ermittlung.schritte.length - 1)];

  /// The answer given at step [i], null when none yet.
  int? antwortBei(int i) => _antworten[i];

  /// Steps already turned over, the current one included.
  List<TresorErmittlungsSchritt> get offen =>
      ermittlung.schritte.take(_schritt + 1).toList();

  /// Whether the current step lets the person go on.
  bool get kannWeiter {
    final s = aktuell;
    if (s.istUrteil) return false;
    if (s.frage != null) return _antworten.containsKey(_schritt);
    return _schritt < ermittlung.schritte.length - 1;
  }

  /// Commits to an answer of the current question; returns whether it is
  /// right. A second answer does not count.
  bool antworten(int antwort) {
    final f = aktuell.frage;
    if (f == null || _antworten.containsKey(_schritt)) return false;
    _antworten[_schritt] = antwort;
    return antwort == f.richtig;
  }

  void weiter() {
    if (kannWeiter) _schritt++;
  }

  /// The verdict at the end; only once.
  void urteilen(String stufe) {
    if (!aktuell.istUrteil || _urteil != null) return;
    if (!tresorUrteile.containsKey(stufe)) return;
    _urteil = stufe;
  }

  bool get urteilRichtig => _urteil == ermittlung.akte.beleg;

  int get richtige {
    var n = 0;
    for (final e in _antworten.entries) {
      if (ermittlung.schritte[e.key].frage?.richtig == e.value) n++;
    }
    return n + (urteilRichtig ? 1 : 0);
  }

  /// Cases whose questions all were in this run and all answered right.
  Set<String> get geloesteFaelle {
    final gut = <String, bool>{};
    for (var i = 0; i < ermittlung.schritte.length; i++) {
      final f = ermittlung.schritte[i].frage;
      if (f == null || !f.vonHand) continue;
      gut[f.fallId] = (gut[f.fallId] ?? true) && _antworten[i] == f.richtig;
    }
    return {
      for (final e in gut.entries)
        if (e.value) e.key
    };
  }

  /// The investigation counts when at least half of all answers are right.
  bool get bestanden => fertig && richtige * 2 >= ermittlung.wertungen;

  /// Points of the app: ten for every right answer.
  int get punkte => 10 * richtige;
}

// ── Questioning a witness ─────────────────────────────────────────────────

const _titel = {
  'präsident',
  'präsidentin',
  'us-präsident',
  'bundeskanzler',
  'bundeskanzlerin',
  'kanzler',
  'kanzlerin',
  'botschafter',
  'us-botschafter',
  'general',
  'oberst',
  'oberstleutnant',
  'senator',
  'senatorin',
  'kardinal',
  'papst',
  'dr.',
  'prof.',
  'professor',
  'minister',
  'ministerin',
  'außenminister',
  'justizminister',
  'innenminister',
  'direktor',
  'richter',
  'richterin',
  'staatsanwalt',
  'admiral',
  'major',
  'kapitän',
  'hauptmann',
  'könig',
  'königin',
  'sir',
  'lord',
  'herr',
  'frau',
  'pater',
  'agent',
};

List<String> _namensTeile(String s) => [
      for (final t in s.toLowerCase().split(RegExp(r'[\s]+')))
        if (t.isNotEmpty) t,
    ];

/// Whether [von], the sender of an exhibit, is the person [p]. A sender with
/// only a surname, like "Präsident Kennedy", counts when no other person of
/// [andere] has the same surname, or when the title fits the role.
bool tresorIstVon(TresorPerson p, String von,
    {List<TresorPerson> andere = const []}) {
  final roh = von.trim();
  if (roh.isEmpty || p.name.trim().isEmpty) return false;
  final name = p.name.toLowerCase();
  final vorne = roh.split(',').first.toLowerCase();
  if (p.art == 'organisation') {
    final wort = RegExp('(^|[^a-zäöüß])${RegExp.escape(name)}(\$|[^a-zäöüß])');
    return wort.hasMatch(roh.toLowerCase());
  }
  final teile = [
    for (final t in _namensTeile(vorne))
      if (!_titel.contains(t)) t,
  ];
  if (teile.isEmpty) return false;
  if (teile.join(' ') == name || vorne.contains(name)) return true;
  final eigene = _namensTeile(name);
  final nachname = eigene.last;
  if (teile.last != nachname) return false;
  // Every first name or initial of the sender must be one of the person.
  for (final t in teile.take(teile.length - 1)) {
    if (!eigene.contains(t)) return false;
  }
  if (teile.length > 1) return true;
  final gleiche = [
    for (final q in andere)
      if (q.id != p.id &&
          q.art == 'person' &&
          _namensTeile(q.name).isNotEmpty &&
          _namensTeile(q.name).last == nachname)
        q,
  ];
  if (gleiche.isEmpty) return true;
  // Same surname twice: the title must point to this one.
  final titel = [
    for (final t in _namensTeile(vorne))
      if (_titel.contains(t)) t,
  ];
  final rolle = p.rolle.toLowerCase();
  return titel.isNotEmpty && titel.any(rolle.contains);
}

/// Recorded words of [p] among [beweise]: messages and statements whose
/// sender is the person.
List<TresorBeweis> tresorZitateVon(TresorPerson p, List<TresorBeweis> beweise,
        {List<TresorPerson> andere = const []}) =>
    [
      for (final b in beweise)
        if (b.stueck.teil == 'nachricht' &&
            b.stueck.text.trim().isNotEmpty &&
            tresorIstVon(p, b.stueck.von, andere: andere))
          b,
    ];

const _fuellwoerter = {
  'der',
  'die',
  'das',
  'und',
  'oder',
  'ein',
  'eine',
  'einen',
  'einem',
  'einer',
  'ist',
  'sind',
  'war',
  'waren',
  'hat',
  'haben',
  'hast',
  'hatte',
  'hattest',
  'du',
  'sie',
  'ihr',
  'ich',
  'wir',
  'es',
  'er',
  'mit',
  'von',
  'zu',
  'zum',
  'zur',
  'auf',
  'aus',
  'bei',
  'für',
  'über',
  'was',
  'wie',
  'wer',
  'wann',
  'warum',
  'wieso',
  'weshalb',
  'wo',
  'den',
  'dem',
  'des',
  'nicht',
  'auch',
  'noch',
  'schon',
  'dass',
  'denn',
  'dann',
  'als',
  'an',
  'im',
  'in',
  'um',
  'so',
  'sich',
  'sein',
  'seine',
  'deine',
  'dein',
  'dir',
  'dich',
  'mir',
  'mich',
  'uns',
  'euch',
  'man',
  'the',
  'and',
  'of',
  'to',
  'you',
  'what',
  'did',
  'were',
  'have',
  'has',
  'is',
  'are',
  'that',
  'this',
  'for',
  'damals',
  'eigentlich',
  'genau',
  'davon',
  'darüber',
  'dazu',
  'gesagt',
  'sagen',
  'sagst',
  'sagte',
};

String _stamm(String w) {
  var s = w;
  for (final e in ['ungen', 'ung', 'en', 'er', 'es', 'e', 'n', 's']) {
    if (s.length > 5 && s.endsWith(e)) {
      s = s.substring(0, s.length - e.length);
      break;
    }
  }
  return s;
}

/// Word stems of a text, for matching a question to recorded words.
Set<String> tresorStaemme(String text) => {
      for (final w in text.toLowerCase().split(RegExp(r'[^a-zäöüß0-9]+')))
        if (w.length >= 3 && !_fuellwoerter.contains(w)) _stamm(w),
    };

/// Recorded words that fit [frage], the best first; none when nothing fits.
List<TresorBeweis> tresorZitateZurFrage(String frage, List<TresorBeweis> zitate,
    {int hoechstens = 3}) {
  final f = tresorStaemme(frage);
  if (f.isEmpty) return const [];
  final wertung = <TresorBeweis, int>{};
  for (final z in zitate) {
    final s = z.stueck;
    final w = tresorStaemme(
        '${s.titel} ${s.text} ${s.original} ${s.an} ${s.zeit} ${s.einordnung}');
    final treffer = f.where(w.contains).length;
    if (treffer > 0) wertung[z] = treffer;
  }
  final liste = wertung.keys.toList()
    ..sort((a, b) => wertung[b]!.compareTo(wertung[a]!));
  return liste.take(hoechstens).toList();
}

/// The request to the AI: it may only choose among the numbered quotes.
String tresorZeugenAuftrag(
    TresorPerson p, String frage, List<TresorBeweis> zitate) {
  final b = StringBuffer()
    ..writeln('Du wählst nur aus. Unten stehen belegte Zitate von ${p.name}, '
        'jedes mit einer Nummer. Frage: „${frage.trim()}“')
    ..writeln('Antworte ausschließlich mit den Nummern der Zitate, die die '
        'Frage beantworten, höchstens drei, durch Komma getrennt. Passt '
        'keines, antworte mit 0. Schreibe sonst nichts.');
  for (var i = 0; i < zitate.length && i < 40; i++) {
    final s = zitate[i].stueck;
    var t = '${s.titel}: ${s.text}';
    if (t.length > 400) t = t.substring(0, 400);
    b.writeln('${i + 1}. $t');
  }
  return b.toString();
}

/// Numbers out of the answer of the AI that point to a quote; at most three.
List<int> tresorZeugenNummern(String antwort, int anzahl) {
  final out = <int>[];
  for (final m in RegExp(r'\d+').allMatches(antwort)) {
    final n = int.parse(m.group(0)!);
    if (n >= 1 && n <= anzahl && !out.contains(n - 1)) out.add(n - 1);
    if (out.length == 3) break;
  }
  return out;
}

// ── Progress per archive room ────────────────────────────────────────────

class TresorRaumStand {
  const TresorRaumStand({
    required this.akten,
    required this.gelesen,
    required this.faelle,
    required this.geloest,
    required this.ermittelt,
    this.offeneAkten = const [],
    this.offeneFaelle = const [],
    this.nichtErmittelt = const [],
  });

  final int akten;
  final int gelesen;
  final int faelle;
  final int geloest;

  /// Files investigated on one's own: the traces found.
  final int ermittelt;
  final List<TresorAkte> offeneAkten;
  final List<TresorFall> offeneFaelle;
  final List<TresorAkte> nichtErmittelt;

  /// Share of everything there is to do in the room.
  double get anteil {
    final alles = akten * 2 + faelle;
    return alles == 0 ? 0 : (gelesen + ermittelt + geloest) / alles;
  }

  bool get fertig =>
      offeneAkten.isEmpty && offeneFaelle.isEmpty && nichtErmittelt.isEmpty;
}

/// Cases whose proof or questions lie in [akten].
List<TresorFall> tresorFaelleIn(
    List<TresorAkte> akten, List<TresorFall> faelle) {
  final ids = {for (final a in akten) a.id};
  return [
    for (final f in faelle)
      if (ids.contains(f.beleg) || f.schritte.any((s) => ids.contains(s.akte)))
        f,
  ];
}

TresorRaumStand tresorRaumStand(List<TresorAkte> akten, TresorFortschritt stand,
    {List<TresorFall> faelle = const []}) {
  final hier = tresorFaelleIn(akten, faelle);
  return TresorRaumStand(
    akten: akten.length,
    gelesen: akten.where((a) => stand.gelesen.contains(a.id)).length,
    faelle: hier.length,
    geloest: hier.where((f) => stand.geloest.contains(f.id)).length,
    ermittelt: akten.where((a) => stand.ermittelt.contains(a.id)).length,
    offeneAkten: [
      for (final a in akten)
        if (!stand.gelesen.contains(a.id)) a
    ],
    offeneFaelle: [
      for (final f in hier)
        if (!stand.geloest.contains(f.id)) f
    ],
    nichtErmittelt: [
      for (final a in akten)
        if (!stand.ermittelt.contains(a.id)) a
    ],
  );
}

// ── Panorama of an archive room ──────────────────────────────────────────

/// Wide photo of a room: 3:1, made for swiping.
String tresorPanoramaBild(String raum) =>
    'pages:tresor/panorama/${raum == 'raum' ? 'raum' : 'raum_$raum'}.webp';

/// A place in the panorama that opens files, as a share of width and height.
class TresorRegalPunkt {
  const TresorRegalPunkt(this.x, this.y, this.name);
  final double x;
  final double y;
  final String name;
}

/// The rooms follow one plan: something tall on the left (two levels), a
/// table in the middle, a cabinet or shelf on the right. The x values are
/// where these stand in the panorama of the room.
List<TresorRegalPunkt> _plan(double l, double m, double r, String links,
        String mitte, String rechts) =>
    [
      TresorRegalPunkt(l, 0.34, '$links, oben'),
      TresorRegalPunkt(l, 0.58, '$links, unten'),
      TresorRegalPunkt(m, 0.66, mitte),
      TresorRegalPunkt(r, 0.55, rechts),
    ];

final tresorPanoramaPunkte = <String, List<TresorRegalPunkt>>{
  'raum': _plan(0.1, 0.36, 0.93, 'Hohes Regal mit Kisten', 'Großer Holztisch',
      'Regal rechts'),
  'attentate':
      _plan(0.1, 0.38, 0.85, 'Regal mit Beweiskisten', 'Stahltisch', 'Spinde'),
  'buecher': _plan(
      0.12, 0.39, 0.91, 'Bücherwand', 'Schreibtisch', 'Bücherregal rechts'),
  'deutschland': _plan(0.12, 0.5, 0.8, 'Aktenschränke', 'Säcke mit Schnipseln',
      'Aktenschränke rechts'),
  'epstein': _plan(0.06, 0.4, 0.79, 'Regal mit Kisten',
      'Schreibtisch mit Kisten', 'Aktenschränke'),
  'forschung': _plan(0.13, 0.4, 0.85, 'Werkbank mit Spule',
      'Tisch mit Bauplänen', 'Holzschrank'),
  'geheimdienste':
      _plan(0.06, 0.38, 0.86, 'Regal mit Bändern', 'Tonbandgerät', 'Tresor'),
  'geld': _plan(
      0.1, 0.41, 0.84, 'Goldregal', 'Pult mit Kassenbuch', 'Stahlschrank'),
  'kirche': _plan(0.12, 0.5, 0.93, 'Regal mit Pergamenten',
      'Tisch mit Handschrift', 'Bücherregal'),
  'kulte': _plan(0.1, 0.39, 0.88, 'Dunkler Schrank', 'Runder Tisch', 'Regal'),
  'leaks':
      _plan(0.09, 0.52, 0.84, 'Schließfächer', 'Glasvitrine', 'Serverschrank'),
  'logen': _plan(0.11, 0.4, 0.85, 'Holzschrank', 'Tisch', 'Bücherschrank'),
  'machenschaften': _plan(
      0.08, 0.4, 0.85, 'Regal mit Kisten', 'Tisch mit Akte', 'Aktenschrank'),
  'medizin': _plan(
      0.11, 0.42, 0.84, 'Medizinschrank', 'Sessel und Wagen', 'Aktenschrank'),
  'nachrichten': _plan(0.07, 0.43, 0.72, 'Regal mit Kisten',
      'Tisch mit Telefonen', 'Koffer auf dem Schrank'),
  'pharma': _plan(0.1, 0.41, 0.85, 'Schrank mit Flaschen', 'Labortisch',
      'Regal mit Kisten'),
  'schriften':
      _plan(0.11, 0.4, 0.86, 'Vitrine', 'Tisch mit Kodex', 'Regal mit Rollen'),
  'staat': _plan(0.12, 0.41, 0.86, 'Kartenschrank', 'Runder Tisch', 'Spind'),
  'ton':
      _plan(0.09, 0.43, 0.92, 'Filmrollen', 'Projektor', 'Filmrollen rechts'),
  'ueberwachung':
      _plan(0.08, 0.45, 0.86, 'Geräteschrank', 'Pult mit Monitoren', 'Schrank'),
  'ufo': _plan(
      0.15, 0.41, 0.85, 'Radarschrank', 'Tisch mit Fotos', 'Aktenschrank'),
};

/// The places of a room; a room without its own plan gets the reading hall.
List<TresorRegalPunkt> tresorRaumPunkte(String raum) =>
    tresorPanoramaPunkte[raum] ?? tresorPanoramaPunkte['raum']!;

/// Files on the places of a room: each kind on its own place, big kinds
/// split, so every place holds something while there are files.
List<List<TresorAkte>> tresorAufRegale(List<TresorAkte> akten, int plaetze) {
  if (plaetze <= 0) return const [];
  final gruppen = <List<TresorAkte>>[];
  for (final art in tresorArtenIn(akten)) {
    gruppen.add(tresorFiltern(akten, art: art));
  }
  // Kinds without a name of their own still need a place.
  final verteilt = {for (final g in gruppen) ...g.map((a) => a.id)};
  final rest = [
    for (final a in akten)
      if (!verteilt.contains(a.id)) a,
  ];
  if (rest.isNotEmpty) gruppen.add(rest);
  while (gruppen.length < plaetze) {
    var i = -1;
    for (var j = 0; j < gruppen.length; j++) {
      if (gruppen[j].length > 1 &&
          (i < 0 || gruppen[j].length > gruppen[i].length)) {
        i = j;
      }
    }
    if (i < 0) break;
    final g = gruppen.removeAt(i);
    final h = (g.length + 1) ~/ 2;
    gruppen.insert(i, g.sublist(h));
    gruppen.insert(i, g.sublist(0, h));
  }
  while (gruppen.length > plaetze) {
    final b = gruppen.removeLast();
    gruppen.last.addAll(b);
  }
  while (gruppen.length < plaetze) {
    gruppen.add([]);
  }
  return gruppen;
}

// ── Dossier of a person ───────────────────────────────────────────────────

/// One office or role of a person, with its years.
class TresorRolle {
  const TresorRolle(this.rolle, {this.von = '', this.bis = ''});
  final String rolle;
  final String von;
  final String bis;

  /// Years as one short text: 1961–1963, seit 1990, bis 1975 or ''.
  String get zeitraum {
    if (von.isEmpty && bis.isEmpty) return '';
    if (von == bis) return von;
    if (bis.isEmpty) return 'ab $von';
    if (von.isEmpty) return 'bis $bis';
    return '$von–$bis';
  }
}

/// A source of the biography.
class TresorBioQuelle {
  const TresorBioQuelle(this.titel, this.url, {this.lizenz = ''});
  final String titel;
  final String url;
  final String lizenz;
}

/// A person with everything the dossier shows. Photo and longer text come
/// from optional columns and stay empty when the database has none.
class TresorDossier {
  const TresorDossier(this.person,
      {this.bildUrl = '',
      this.bildQuelle = '',
      this.bildSeite = '',
      this.bio = '',
      this.bioQuelle = '',
      this.leben = '',
      this.rollen = const [],
      this.quellen = const [],
      this.zitate = const [],
      this.offen = true});

  final TresorPerson person;
  final String bildUrl;
  final String bildQuelle;

  /// Archive page of the photo with its licence.
  final String bildSeite;
  final String bio;
  final String bioQuelle;

  /// Life dates, e.g. 1917–1963 or * 1961.
  final String leben;
  final List<TresorRolle> rollen;
  final List<TresorBioQuelle> quellen;

  /// Documented quotations of the person, as exhibits.
  final List<TresorBeweis> zitate;

  /// False for private people and victims: only name, role and summary.
  final bool offen;

  /// Only a real photo from a trusted place and with its credit.
  bool get hatBild =>
      offen && bildQuelle.trim().isNotEmpty && tresorBildErlaubt(bildUrl);

  factory TresorDossier.aus(Map m) {
    String erstes(List<String> keys) {
      for (final k in keys) {
        final v = m[k];
        if (v is! String) continue;
        if (v.trim().isNotEmpty) return v.trim();
      }
      return '';
    }

    final person = TresorPerson.aus(m);
    final quellen = [
      for (final q in _liste(m['bio_sources']))
        if (_s(q['url']).startsWith('https://'))
          TresorBioQuelle(_s(q['titel']).ifLeer('Quelle'), _s(q['url']),
              lizenz: _s(q['lizenz'])),
    ];
    final offen = m['dossier'] != false;
    return TresorDossier(person,
        bildUrl: erstes(['photo_url', 'image_url']),
        bildQuelle: erstes(['photo_credit', 'image_credit']),
        bildSeite: erstes(['photo_page']),
        bio: offen ? erstes(['bio', 'biography', 'story']) : '',
        bioQuelle: quellen.isNotEmpty
            ? quellen.first.url
            : erstes(['bio_source', 'bio_source_url', 'source_url']),
        leben: offen ? erstes(['life']) : '',
        rollen: offen
            ? [
                for (final r in _liste(m['roles']))
                  if (_s(r['rolle']).trim().isNotEmpty)
                    TresorRolle(_s(r['rolle']).trim(),
                        von: _s(r['von']).trim(), bis: _s(r['bis']).trim()),
              ]
            : const [],
        quellen: offen ? quellen : const [],
        zitate: offen ? tresorZitateAusDossier(person, m['quotes']) : const [],
        offen: offen);
  }
}

/// Documented quotations from the dossier column, shaped like exhibits so
/// that the witness and the dossier show them the same way. Only quotes
/// with a German text and a checked https source are kept.
List<TresorBeweis> tresorZitateAusDossier(TresorPerson p, Object? quotes) {
  final out = <TresorBeweis>[];
  final liste = _liste(quotes);
  for (var i = 0; i < liste.length; i++) {
    final q = liste[i];
    final de = _s(q['de']).trim();
    final url = _s(q['url']).trim();
    if (de.isEmpty || !url.startsWith('https://')) continue;
    final original = _s(q['original']).trim();
    final sprache = _s(q['sprache']).trim();
    out.add(TresorBeweis.aus({
      'id': 'dossier_${p.id}_$i',
      'entry_id': '',
      'part': 'nachricht',
      'title': _s(q['quelle']).trim().ifLeer('Belegtes Zitat'),
      'body': de,
      'date_text': _s(q['datum']).trim(),
      'source_title': _s(q['quelle']).trim().ifLeer('Wikiquote'),
      'source_url': url,
      'data': {
        'von': p.name,
        'form': 'zitat',
        if (original.isNotEmpty && original != de) 'original': original,
        if (sprache.isNotEmpty && sprache != 'de') 'sprache': sprache,
      },
    }));
  }
  return out;
}

extension on String {
  String ifLeer(String sonst) => trim().isEmpty ? sonst : this;
}

/// Files in which [personId] appears, oldest first, those without a date
/// at the end.
List<TresorAkte> tresorAktenVon(String personId, List<TresorAkte> akten) {
  final out = [
    for (final a in akten)
      if (a.personen.any((p) => p.id == personId)) a,
  ];
  out.sort((a, b) {
    final x = a.von;
    final y = b.von;
    if (x == null && y == null) return a.sortierung.compareTo(b.sortierung);
    if (x == null) return 1;
    if (y == null) return -1;
    return x.compareTo(y);
  });
  return out;
}

/// The role of [personId] in [akte], empty when none is named.
String tresorRolleIn(String personId, TresorAkte akte) {
  for (final p in akte.personen) {
    if (p.id == personId) return p.rolleHier;
  }
  return '';
}

/// Surname to search the senders of all exhibits with.
String tresorSuchname(TresorPerson p) {
  final t = _namensTeile(p.name);
  if (t.isEmpty) return '';
  if (p.art == 'organisation') return p.name.trim();
  // A trailing number like "II." is no surname.
  final echte = [
    for (final x in t)
      if (!RegExp(r'^[ivx]+\.?$').hasMatch(x) && x != 'jr.') x,
  ];
  final n = echte.isEmpty ? t.last : echte.last;
  return p.name
      .split(RegExp(r'\s+'))
      .firstWhere((w) => w.toLowerCase() == n, orElse: () => n);
}
