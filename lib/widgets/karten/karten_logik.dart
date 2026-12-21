// Pure logic of the world maps: years, epochs, distances, tours, guide
// search and the daily limit for visit points. No widgets, so it can be
// tested without a device.

import 'dart:math' as math;

import '../../data/karten_modell.dart';

final _vorChristus = RegExp(r'v\.\s?Chr\.|vor Christus|v\.Chr\.');
final _vorJahren =
    RegExp(r'vor (?:etwa |rund |über |mehr als )?([\d.]+) Jahren');
final _jahrhundert = RegExp(r'(\d{1,2})\. Jahrhundert');
final _zahl = RegExp(r'(?<![\d.,])(\d{1,3}(?:\.\d{3})+|\d{1,5})(?![\d,])');

/// Reads the first year from a text such as "um 2500 v. Chr." or
/// "1971 gegründet". Before Christ gives negative years. Null when the text
/// names no year.
int? jahrAusText(String text, {int heute = 2026}) {
  final t = text.trim();
  if (t.isEmpty) return null;
  final jahre = _vorJahren.firstMatch(t);
  if (jahre != null) {
    final n = int.tryParse(jahre[1]!.replaceAll('.', ''));
    if (n != null && n > 100) return heute - n;
  }
  final zahl = _zahl.firstMatch(t);
  final jh = _jahrhundert.firstMatch(t);
  if (jh != null && (zahl == null || jh.start <= zahl.start)) {
    final n = int.parse(jh[1]!);
    final vor = _vorChristus.hasMatch(t.substring(jh.end));
    return vor ? -(n * 100) : (n - 1) * 100;
  }
  if (zahl == null) return null;
  final n = int.parse(zahl[1]!.replaceAll('.', ''));
  final rest = t.substring(zahl.end);
  final vor = rest.length < 20 && _vorChristus.hasMatch(rest);
  if (vor) return -n;
  if (n > heute + 1) return null;
  return n;
}

/// Year of a place: its own field first, then the start text.
int? kartenJahr(KartenOrt o) => o.jahr ?? jahrAusText(o.founded);

/// A span of time for the time slider.
class KartenEpoche {
  const KartenEpoche(this.label, this.von, this.bis);
  final String label;
  final int von;
  final int bis;

  bool enthaelt(int jahr) => jahr >= von && jahr <= bis;
}

const kartenEpochen = <KartenEpoche>[
  KartenEpoche('Vorzeit', -100000, -3001),
  KartenEpoche('Altertum', -3000, 499),
  KartenEpoche('Mittelalter', 500, 1499),
  KartenEpoche('Neuzeit', 1500, 1899),
  KartenEpoche('20. Jahrhundert', 1900, 1999),
  KartenEpoche('Heute', 2000, 2100),
];

/// Places whose year lies in [von, bis]. Places without a known year stay
/// visible only when [ohneJahr] is true.
List<KartenOrt> kartenImZeitraum(
  List<KartenOrt> orte,
  int von,
  int bis, {
  bool ohneJahr = false,
}) {
  final liste = <KartenOrt>[];
  for (final o in orte) {
    final j = kartenJahr(o);
    if (j == null) {
      if (ohneJahr) liste.add(o);
    } else if (j >= von && j <= bis) {
      liste.add(o);
    }
  }
  return liste;
}

/// Readable year: "2500 v. Chr." or "1971".
String kartenJahrText(int jahr) => jahr < 0 ? '${-jahr} v. Chr.' : '$jahr';

/// Distance on the globe in kilometres.
double kartenAbstandKm(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  double rad(double g) => g * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * r * math.asin(math.min(1, math.sqrt(a)));
}

/// A place and how far away it is.
class KartenNaehe {
  const KartenNaehe(this.ort, this.km);
  final KartenOrt ort;
  final double km;
}

/// The [anzahl] places closest to a position, nearest first.
List<KartenNaehe> kartenNaechste(
  List<KartenOrt> orte,
  double lat,
  double lng, {
  int anzahl = 10,
}) {
  final liste = [
    for (final o in orte)
      KartenNaehe(o, kartenAbstandKm(lat, lng, o.lat, o.lng)),
  ]..sort((a, b) => a.km.compareTo(b.km));
  return liste.take(anzahl).toList();
}

/// Readable distance: "850 m", "12 km", "1.240 km".
String kartenKmText(double km) {
  if (km < 1) return '${(km * 1000).round()} m';
  final n = km.round();
  if (n < 1000) return '$n km';
  final s = n.toString();
  return '${s.substring(0, s.length - 3)}.${s.substring(s.length - 3)} km';
}

/// Orders places into a short path: starting with the first, always the
/// nearest one not yet visited comes next.
List<KartenOrt> kartenReihenfolge(List<KartenOrt> orte) {
  if (orte.length < 3) return List.of(orte);
  final rest = List.of(orte.skip(1));
  final weg = [orte.first];
  while (rest.isNotEmpty) {
    final hier = weg.last;
    rest.sort((a, b) => kartenAbstandKm(hier.lat, hier.lng, a.lat, a.lng)
        .compareTo(kartenAbstandKm(hier.lat, hier.lng, b.lat, b.lng)));
    weg.add(rest.removeAt(0));
  }
  return weg;
}

/// Finds the places of a tour by name. Names that are missing are left out,
/// so a tour never shows an empty stop.
List<KartenOrt> kartenTourOrte(List<KartenOrt> orte, List<String> namen) {
  final nachName = <String, KartenOrt>{};
  for (final o in orte) {
    nachName[o.name] = o;
    for (final a in o.alteNamen) {
      nachName[a] = o;
    }
  }
  return [
    for (final n in namen)
      if (nachName[n] case final o?) o,
  ];
}

/// What is read out at one stop of a tour.
String kartenTourText(KartenOrt o, int nummer, int von) {
  final absatz = o.description.split('\n\n').first.trim();
  final start = o.founded.trim();
  return 'Station $nummer von $von: ${o.name}. '
      '${start.isEmpty ? '' : '$start. '}$absatz';
}

const _fuellwoerter = {
  'der',
  'die',
  'das',
  'und',
  'oder',
  'ein',
  'eine',
  'einen',
  'wo',
  'was',
  'wie',
  'wer',
  'gibt',
  'es',
  'mit',
  'von',
  'zu',
  'zum',
  'zur',
  'im',
  'in',
  'am',
  'an',
  'auf',
  'aus',
  'den',
  'dem',
  'des',
  'ist',
  'sind',
  'mir',
  'mich',
  'ich',
  'zeig',
  'zeige',
  'orte',
  'ort',
  'plätze',
  'alle',
  'welche',
  'welcher',
  'welches',
  'bitte',
  'karte',
  'für',
  'über',
  'bei',
  'nach',
  'etwas',
  'mehr',
  'gerne',
  'kann',
  'man',
  'sehen',
  'besuchen',
};

/// Words of a question that carry meaning, in lower case.
List<String> kartenSuchwoerter(String frage) => [
      for (final w in frage
          .toLowerCase()
          .split(RegExp(r'[^a-zäöüß0-9-]+', unicode: true)))
        if (w.length > 2 && !_fuellwoerter.contains(w)) _stamm(w),
    ];

/// Cuts common German plural and case endings so "Steinkreise" finds
/// "Steinkreis". Short words stay as they are.
String _stamm(String w) {
  if (w.length <= 5) return w;
  for (final e in const ['en', 'er', 'e', 'n', 's']) {
    if (w.endsWith(e)) return w.substring(0, w.length - e.length);
  }
  return w;
}

/// Local guide without the network: scores every place by how many words
/// of the question it contains. Name and keywords count more than the text.
List<KartenOrt> kartenStichwortSuche(
  List<KartenOrt> orte,
  String frage, {
  int max = 8,
}) {
  final woerter = kartenSuchwoerter(frage);
  if (woerter.isEmpty) return const [];
  final treffer = <KartenOrt, int>{};
  for (final o in orte) {
    final kopf = [
      o.name,
      o.badge,
      o.land,
      o.influence,
      ...o.stichworte,
      ...o.leute
    ].join(' ').toLowerCase();
    final text = '${o.founded} ${o.description}'.toLowerCase();
    var punkte = 0;
    for (final w in woerter) {
      if (kopf.contains(w)) {
        punkte += 3;
      } else if (text.contains(w)) {
        punkte += 1;
      }
    }
    if (punkte > 0) treffer[o] = punkte;
  }
  final liste = treffer.keys.toList()
    ..sort((a, b) => treffer[b]!.compareTo(treffer[a]!));
  return liste.take(max).toList();
}

/// Reads place names out of a guide answer: lines that start with "- " or
/// a number and name a place exactly. Unknown names are dropped.
List<KartenOrt> kartenNamenAusAntwort(List<KartenOrt> orte, String antwort) {
  final gefunden = <KartenOrt>[];
  final klein = antwort.toLowerCase();
  final sortiert = List.of(orte)
    ..sort((a, b) => b.name.length.compareTo(a.name.length));
  for (final o in sortiert) {
    final n = o.name.toLowerCase();
    final i = klein.indexOf(n);
    if (i >= 0 && !gefunden.contains(o)) gefunden.add(o);
  }
  gefunden.sort((a, b) => klein
      .indexOf(a.name.toLowerCase())
      .compareTo(klein.indexOf(b.name.toLowerCase())));
  return gefunden;
}

/// Points for the first visit of a place.
const kartenBesuchPunkte = 10;

/// How many first visits per world and day earn points.
const kartenBesucheProTag = 5;

/// How many points a new visit earns, given how many visits of this world
/// already earned points today.
int kartenPunkteFuerBesuch(int heuteBelohnt) =>
    heuteBelohnt >= kartenBesucheProTag ? 0 : kartenBesuchPunkte;

/// Two related places, drawn as one line on the map.
class KartenLinie {
  const KartenLinie(this.a, this.b, this.verbindung);
  final KartenOrt a;
  final KartenOrt b;
  final KartenVerbindung verbindung;
}

/// Every connection once, even when both places name each other.
List<KartenLinie> kartenLinien(List<KartenOrt> orte) {
  final nachName = {for (final o in orte) o.name: o};
  final gesehen = <String>{};
  final linien = <KartenLinie>[];
  for (final o in orte) {
    for (final v in o.verbindungen) {
      final ziel = nachName[v.ziel];
      if (ziel == null) continue;
      final paar = ([o.name, ziel.name]..sort()).join('\u0000');
      if (!gesehen.add(paar)) continue;
      linien.add(KartenLinie(o, ziel, v));
    }
  }
  return linien;
}

/// Result of the map guide.
class KartenFuehrerAntwort {
  const KartenFuehrerAntwort(this.orte, this.text, {required this.vonKi});
  final List<KartenOrt> orte;
  final String text;

  /// False when the AI was not reachable or named no place and the local
  /// keyword search answered instead.
  final bool vonKi;
}

/// Places the AI may choose from. The server reads a limited length, so on
/// large maps the places that fit the question come first.
List<KartenOrt> kartenFuehrerAuswahl(List<KartenOrt> orte, String frage) {
  const hoechstens = 220;
  if (orte.length <= hoechstens) return orte;
  return {...kartenStichwortSuche(orte, frage, max: 100), ...orte}
      .take(hoechstens)
      .toList();
}

/// Instructions for the AI guide, with the names it may choose from.
String kartenFuehrerAnweisung(List<KartenOrt> orte, String frage) {
  final b = StringBuffer(
      'Du bist der Kartenführer der Weltenbibliothek. Antworte auf Deutsch in '
      'einfachen, kurzen Sätzen. Wähle aus der folgenden Liste höchstens sechs '
      'Orte, die zur Frage passen, und nur Namen genau aus dieser Liste. '
      'Schreibe zuerst eine Zeile "ORTE: Name; Name" und dann "TEXT:" mit '
      'einer kurzen Tour durch diese Orte in höchstens 120 Wörtern. Erfinde '
      'nichts. Erzähle zuerst die verborgene Seite und sag immer, wer das '
      'vertritt, dann die offizielle Version. Belehre nicht. Stelle '
      'Unbewiesenes nie als Tatsache hin. Benutze das Wort Verschwörung '
      'nicht.');
  if (frage.toLowerCase().contains('freimaurer')) {
    b.write(' Bei Freimaurern nur belegte Fakten und Gegenbelege, '
        'nichts Unbewiesenes als Tatsache.');
  }
  b.write('\nOrte: ');
  b.write(kartenFuehrerAuswahl(orte, frage).map((o) => o.name).join('; '));
  return b.toString();
}

/// Reads the AI answer. Without a usable answer the keyword search is used.
KartenFuehrerAntwort kartenFuehrerAuswerten(
    List<KartenOrt> orte, String frage, String? antwort) {
  final roh = (antwort ?? '').trim();
  if (roh.isNotEmpty) {
    final t = roh.indexOf('TEXT:');
    final kopf = t >= 0 ? roh.substring(0, t) : roh;
    final gewaehlt = kartenNamenAusAntwort(orte, kopf).take(6).toList();
    if (gewaehlt.isNotEmpty) {
      final text = (t >= 0 ? roh.substring(t + 5) : '')
          .replaceAll(RegExp(r'[*#]'), '')
          .trim();
      return KartenFuehrerAntwort(gewaehlt, text, vonKi: true);
    }
  }
  final lokal = kartenStichwortSuche(orte, frage, max: 6);
  return KartenFuehrerAntwort(
    lokal,
    lokal.isEmpty
        ? 'Dazu steht kein Ort auf dieser Karte.'
        : 'Passend zu deinen Worten: ${lokal.map((o) => o.name).join(', ')}.',
    vonKi: false,
  );
}
