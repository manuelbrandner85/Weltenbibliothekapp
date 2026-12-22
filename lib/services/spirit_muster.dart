// "Deine Muster": every result a Spirit tool shows is noted here, only on
// this phone. Recurring themes across tools are then put side by side. Every
// tradition keeps its own meaning: a Maya tone or a Feng Shui star is no
// number of numerology.
// Stored only on the device; it can be deleted one by one or all. The
// Götter-Dialog sends the latest results only with the reader's consent.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'maya_kalender.dart';

class MusterEintrag {
  const MusterEintrag({
    required this.tool,
    required this.label,
    required this.wert,
    required this.thema,
    required this.am,
  });

  /// Spirit tool, e.g. "Numerologie".
  final String tool;

  /// What was computed, e.g. "Lebenszahl".
  final String label;
  final String wert;

  /// Theme the tradition links to the value, e.g. "Freiheit". Empty if none.
  final String thema;
  final DateTime am;

  String get schluessel => '$tool|$label';

  Map<String, dynamic> toJson() => {
        'tool': tool,
        'label': label,
        'wert': wert,
        'thema': thema,
        'am': am.toIso8601String(),
      };

  static MusterEintrag? fromJson(Object? j) {
    if (j is! Map) return null;
    final am = DateTime.tryParse('${j['am']}');
    final tool = '${j['tool'] ?? ''}';
    if (am == null || tool.isEmpty) return null;
    return MusterEintrag(
      tool: tool,
      label: '${j['label'] ?? ''}',
      wert: '${j['wert'] ?? ''}',
      thema: '${j['thema'] ?? ''}',
      am: am,
    );
  }
}

/// Themes traditions link to numbers (Pythagorean numerology).
const zahlThemen = {
  1: 'Neubeginn',
  2: 'Verbindung',
  3: 'Ausdruck',
  4: 'Ordnung',
  5: 'Freiheit',
  6: 'Fürsorge',
  7: 'Innenschau',
  8: 'Kraft',
  9: 'Abschluss',
  11: 'Eingebung',
  22: 'Aufbau',
  33: 'Hingabe',
};

/// Themes of the twelve signs, from their element and mode.
const zeichenThemen = {
  'Widder': 'Neubeginn',
  'Stier': 'Ordnung',
  'Zwillinge': 'Ausdruck',
  'Krebs': 'Fürsorge',
  'Löwe': 'Ausdruck',
  'Jungfrau': 'Ordnung',
  'Waage': 'Verbindung',
  'Skorpion': 'Wandel',
  'Schütze': 'Freiheit',
  'Steinbock': 'Kraft',
  'Wassermann': 'Freiheit',
  'Fische': 'Eingebung',
};

const chakraThemen = {
  'Wurzel': 'Ordnung',
  'Sakral': 'Verbindung',
  'Solarplexus': 'Kraft',
  'Herz': 'Fürsorge',
  'Hals': 'Ausdruck',
  'Stirn': 'Eingebung',
  'Krone': 'Hingabe',
};

/// Theme for a value shown by a tool, or empty. Numbers get the themes of
/// numerology here; use [themaFuerSystem] when the tool is known.
String themaFuer(String wert) {
  final v = wert.trim();
  final n = int.tryParse(v);
  if (n != null) return zahlThemen[n] ?? '';
  final leading = RegExp(r'^(\d{1,2})\b').firstMatch(v);
  if (leading != null) {
    return zahlThemen[int.parse(leading.group(1)!)] ?? '';
  }
  return namensThema(v);
}

/// Theme from the name of a sign or a chakra in [wert], never from a number.
String namensThema(String wert) {
  for (final e in zeichenThemen.entries) {
    if (wert.contains(e.key)) return e.value;
  }
  for (final e in chakraThemen.entries) {
    if (wert.contains(e.key)) return e.value;
  }
  return '';
}

/// Tools whose numbers are numbers of numerology. Elsewhere a number is a
/// Maya tone, a star, a house or a per cent and has no numerology theme.
const zahlenWerkzeuge = {
  'Numerologie',
  'Alltags-Numerologie',
  'Lo-Shu-Quadrat',
  'Namen vergleichen',
};

/// The 20 day signs of the Maya, same order as [mayaTage]. From the meaning
/// the app gives each sign (weltzeichen_texte.dart).
const mayaThemen = [
  'Fürsorge', // Imix: nährt, was entsteht
  'Ausdruck', // Ik: Worte und frische Luft
  'Innenschau', // Akbal: nach innen gehen
  'Neubeginn', // Kan: viele Möglichkeiten, der erste Schritt
  'Eingebung', // Chicchan: mit dem Körper spüren
  'Wandel', // Cimi: Altes gehen lassen
  'Kraft', // Manik: anpacken
  'Ausdruck', // Lamat: das Schöne, Freude
  'Fürsorge', // Muluc: mitfühlen, zurückgeben
  'Verbindung', // Oc: treu begleiten
  'Ausdruck', // Chuen: spielerisch gestalten
  'Aufbau', // Eb: den langen Weg gehen
  'Ordnung', // Ben: Halt geben
  'Eingebung', // Ix: dem Gespür vertrauen
  'Innenschau', // Men: das Ganze von oben sehen
  'Abschluss', // Cib: aus dem Gewesenen lernen, verzeihen
  'Wandel', // Caban: in Bewegung bringen
  'Ausdruck', // Etznab: die Wahrheit sagen
  'Wandel', // Cauac: Altes wegwaschen
  'Abschluss', // Ahau: zum Abschluss bringen
];

/// Stars 1 to 9 of Nine Star Ki (index 0 is star 1), from their texts.
const sternThemen = [
  'Innenschau', // 1 Wasser: tief und leise
  'Fürsorge', // 2 Erde: sorgt für andere
  'Neubeginn', // 3 Donner: fängt gern an
  'Verbindung', // 4 Wind: vermittelt
  'Ordnung', // 5 Mitte: hält viel aus
  'Kraft', // 6 Himmel: Verantwortung
  'Ausdruck', // 7 See: Freude
  'Aufbau', // 8 Berg: ausdauernd
  'Ausdruck', // 9 Feuer: strahlt
];

/// The five elements of China, from elementTexte.
const elementThemen = {
  'Holz': 'Neubeginn',
  'Feuer': 'Ausdruck',
  'Erde': 'Ordnung',
  'Metall': 'Abschluss',
  'Wasser': 'Innenschau',
};

/// Planets as rulers of a time: vedic periods and the ruler of the year.
const planetThemen = {
  'Ketu': 'Abschluss',
  'Venus': 'Verbindung',
  'Sonne': 'Ausdruck',
  'Mond': 'Fürsorge',
  'Mars': 'Kraft',
  'Rahu': 'Freiheit',
  'Jupiter': 'Innenschau',
  'Saturn': 'Aufbau',
  'Merkur': 'Ausdruck',
};

/// Human Design types, by key and by German label.
const hdTypThemen = {
  'manifestor': 'Neubeginn',
  'generator': 'Kraft',
  'manifesting_generator': 'Freiheit',
  'projector': 'Verbindung',
  'reflector': 'Innenschau',
  'Manifestor': 'Neubeginn',
  'Generator': 'Kraft',
  'Manifesting Generator': 'Freiheit',
  'Projektor': 'Verbindung',
  'Reflektor': 'Innenschau',
};

/// Enneagram types 1 to 9.
const enneagrammThemen = {
  1: 'Ordnung',
  2: 'Fürsorge',
  3: 'Kraft',
  4: 'Ausdruck',
  5: 'Innenschau',
  6: 'Verbindung',
  7: 'Freiheit',
  8: 'Kraft',
  9: 'Verbindung',
};

/// The twelve archetypes, same order as archetypes12.
const archetypThemen = [
  'Neubeginn', // Der Unschuldige
  'Verbindung', // Der Gewöhnliche
  'Kraft', // Der Held
  'Fürsorge', // Der Fürsorger
  'Freiheit', // Der Suchende
  'Verbindung', // Der Liebende
  'Wandel', // Der Rebell
  'Ausdruck', // Der Schöpfer
  'Ordnung', // Der Herrscher
  'Wandel', // Der Magier
  'Innenschau', // Der Weise
  'Freiheit', // Der Narr
];

const doshaThemen = {
  'Vata': 'Freiheit',
  'Pitta': 'Kraft',
  'Kapha': 'Ordnung',
};

/// Aura colours, the same order as the chakras.
const auraThemen = {
  'Rot': 'Ordnung',
  'Orange': 'Verbindung',
  'Gelb': 'Kraft',
  'Grün': 'Fürsorge',
  'Blau': 'Ausdruck',
  'Indigo': 'Eingebung',
  'Violett': 'Hingabe',
};

/// Tools with their own rule in [themaFuerSystem].
const _systemWerkzeuge = {
  'Maya und Baumkreis',
  'Feng Shui',
  'Chinesisches Horoskop',
  'Vedisches Horoskop',
  'Jahresherrscher',
  'Human Design',
  'Ayurveda-Typ',
  'Aura-Quiz',
  'Biorhythmus',
  'Planetenstunden',
  'Guter Tag',
  'Jahreshoroskop',
  'Tarot-Geburtskarte',
  'Kabbala',
  'Hermetik',
};

String _erstesWort(String wert, Map<String, String> themen) {
  String? best;
  var at = 1 << 30;
  for (final e in themen.entries) {
    final i = wert.indexOf(e.key);
    if (i >= 0 && i < at) {
      at = i;
      best = e.value;
    }
  }
  return best ?? '';
}

/// Theme of a result by the rules of its own tradition. Maya tones, Feng
/// Shui stars, houses and per cent never get the themes of numerology.
String themaFuerSystem(String tool, String label, String wert) {
  final v = wert.trim();
  switch (tool) {
    case 'Maya und Baumkreis':
      if (label != 'Maya-Tag') return '';
      final i = mayaTage.indexOf(v.split(' ').last);
      return i < 0 ? '' : mayaThemen[i];
    case 'Feng Shui':
      final n = int.tryParse(v);
      if (label != 'Jahresstern' || n == null || n < 1 || n > 9) return '';
      return sternThemen[n - 1];
    case 'Chinesisches Horoskop':
      return label == 'Tagesmeister' ? _erstesWort(v, elementThemen) : '';
    case 'Vedisches Horoskop':
      return label == 'Lebensphase' ? _erstesWort(v, planetThemen) : '';
    case 'Jahresherrscher':
      return label == 'Jahresherrscher' ? _erstesWort(v, planetThemen) : '';
    case 'Human Design':
      return label == 'Typ' ? hdTypThemen[v] ?? '' : '';
    case 'Ayurveda-Typ':
      // A mixed type has no single theme.
      return label == 'Typ' ? doshaThemen[v] ?? '' : '';
    case 'Aura-Quiz':
      return auraThemen[v] ?? '';
  }
  if (zahlenWerkzeuge.contains(tool)) return themaFuer(v);
  // All other tools: signs and chakras by name, no bare numbers.
  return namensThema(v);
}

/// The theme of an entry by today's rules. Entries noted before these
/// rules got the theme of numerology for every number; that is corrected
/// here. A theme a tool gave on purpose stays.
String musterThemaVon(MusterEintrag e) {
  final neu = themaFuerSystem(e.tool, e.label, e.wert);
  final bekannt = _systemWerkzeuge.contains(e.tool) ||
      zahlenWerkzeuge.contains(e.tool) ||
      e.thema == themaFuer(e.wert);
  return bekannt ? neu : e.thema;
}

/// One theme that comes up in several results.
class MusterThema {
  const MusterThema(this.thema, this.eintraege);
  final String thema;
  final List<MusterEintrag> eintraege;

  int get anzahl => eintraege.length;
  Set<String> get tools => {for (final e in eintraege) e.tool};

  /// Recurring: at least twice, from at least two tools.
  bool get wiederkehrend => anzahl >= 2 && tools.length >= 2;
}

/// Latest result per tool and label, grouped by theme; strongest first.
List<MusterThema> musterAuswerten(List<MusterEintrag> alle) {
  final latest = <String, MusterEintrag>{};
  for (final e in alle) {
    final had = latest[e.schluessel];
    if (had == null || e.am.isAfter(had.am)) latest[e.schluessel] = e;
  }
  final byTheme = <String, List<MusterEintrag>>{};
  for (final e in latest.values) {
    final thema = musterThemaVon(e);
    if (thema.isEmpty) continue;
    byTheme.putIfAbsent(thema, () => []).add(e);
  }
  final out = [
    for (final e in byTheme.entries) MusterThema(e.key, e.value),
  ];
  out.sort((a, b) {
    final c = b.tools.length.compareTo(a.tools.length);
    return c != 0 ? c : b.anzahl.compareTo(a.anzahl);
  });
  return out;
}

class SpiritMusterLog {
  SpiritMusterLog._();

  static const key = 'spirit_muster_v1';
  static const max = 300;

  static Future<List<MusterEintrag>> laden() async {
    final raw = (await SharedPreferences.getInstance()).getString(key);
    if (raw == null) return [];
    try {
      final out = <MusterEintrag>[];
      for (final j in jsonDecode(raw) as List) {
        final e = MusterEintrag.fromJson(j);
        if (e != null) out.add(e);
      }
      return out;
    } catch (_) {
      return [];
    }
  }

  static Future<void> _speichern(List<MusterEintrag> list) async {
    final from = list.length > max ? list.length - max : 0;
    await (await SharedPreferences.getInstance()).setString(
        key, jsonEncode([for (final e in list.skip(from)) e.toJson()]));
  }

  /// Notes a result. The same tool, label and value on the same day is
  /// noted once.
  static Future<void> merken(String tool, String label, String wert,
      {String? thema, DateTime? am}) async {
    if (tool.isEmpty || wert.trim().isEmpty) return;
    final when = am ?? DateTime.now();
    final list = await laden();
    list.removeWhere((e) =>
        e.tool == tool &&
        e.label == label &&
        e.wert == wert &&
        e.am.year == when.year &&
        e.am.month == when.month &&
        e.am.day == when.day);
    list.add(MusterEintrag(
      tool: tool,
      label: label,
      wert: wert,
      thema: thema ?? themaFuerSystem(tool, label, wert),
      am: when,
    ));
    await _speichern(list);
  }

  static Future<void> entfernen(MusterEintrag e) async {
    final list = await laden();
    list.removeWhere((x) =>
        x.tool == e.tool &&
        x.label == e.label &&
        x.wert == e.wert &&
        x.am == e.am);
    await _speichern(list);
  }

  static Future<void> alleLoeschen() async =>
      (await SharedPreferences.getInstance()).remove(key);
}
