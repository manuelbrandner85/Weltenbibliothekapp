// Ikigai: finds the words that show up in more than one of the four answers
// (same word or same word stem) and names the four overlaps of the classic
// Ikigai picture. Every saved sheet is kept with its day, so versions can be
// compared. Kept only on this phone.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// The four areas, in the order of the screen.
const ikigaiBereiche = ['liebe', 'koennen', 'welt', 'leben'];

const ikigaiBereichName = {
  'liebe': 'Was du gern tust',
  'koennen': 'Was du gut kannst',
  'welt': 'Was andere brauchen',
  'leben': 'Was dich trägt',
};

/// The overlaps of two areas, with their usual names.
const ikigaiPaare = <(String, String, String, String)>[
  ('Leidenschaft', 'liebe', 'koennen', 'Gern tun und gut können'),
  ('Mission', 'liebe', 'welt', 'Gern tun und was andere brauchen'),
  ('Berufung', 'welt', 'leben', 'Was andere brauchen und was dich trägt'),
  ('Beruf', 'koennen', 'leben', 'Gut können und was dich trägt'),
];

const _fuellwoerter = {
  'aber',
  'alle',
  'alles',
  'als',
  'also',
  'am',
  'an',
  'auch',
  'auf',
  'aus',
  'bei',
  'bin',
  'bis',
  'bist',
  'da',
  'dabei',
  'damit',
  'dann',
  'das',
  'dass',
  'dein',
  'deine',
  'dem',
  'den',
  'denn',
  'der',
  'des',
  'die',
  'dies',
  'diese',
  'dir',
  'doch',
  'dort',
  'du',
  'durch',
  'ein',
  'eine',
  'einem',
  'einen',
  'einer',
  'eines',
  'er',
  'es',
  'etwas',
  'für',
  'gar',
  'gern',
  'gerne',
  'gut',
  'hab',
  'habe',
  'haben',
  'hat',
  'ich',
  'ihm',
  'ihn',
  'ihr',
  'im',
  'immer',
  'in',
  'ist',
  'ja',
  'je',
  'jede',
  'jeden',
  'kann',
  'kein',
  'keine',
  'man',
  'mehr',
  'mein',
  'meine',
  'meinem',
  'meinen',
  'meiner',
  'mich',
  'mir',
  'mit',
  'nach',
  'nicht',
  'nichts',
  'noch',
  'nur',
  'ob',
  'oder',
  'ohne',
  'schon',
  'sehr',
  'sein',
  'sich',
  'sie',
  'sind',
  'so',
  'über',
  'um',
  'und',
  'uns',
  'unser',
  'viel',
  'viele',
  'vom',
  'von',
  'vor',
  'war',
  'was',
  'weil',
  'wenn',
  'wer',
  'wie',
  'wieder',
  'will',
  'wir',
  'wird',
  'wo',
  'zu',
  'zum',
  'zur',
  'mag',
  'mache',
  'machen',
  'macht',
  'tun',
  'tue',
  'kannst',
  'können',
  'andere',
  'anderen',
  'leute',
  'menschen',
  'dinge',
  'ding',
  'sachen',
};

/// Lower case, umlauts kept, and the most common German endings removed,
/// so "Gärten", "Garten" and "Gartenarbeit" can meet.
String ikigaiStamm(String wort) {
  var w = wort.toLowerCase();
  for (final e in const [
    'ungen',
    'innen',
    'heiten',
    'keiten',
    'ung',
    'heit',
    'keit',
    'lich',
    'isch',
    'chen',
    'erin',
    'ern',
    'en',
    'er',
    'es',
    'em',
    'in',
    'e',
    'n',
    's',
  ]) {
    if (w.length - e.length >= 4 && w.endsWith(e)) {
      w = w.substring(0, w.length - e.length);
      break;
    }
  }
  return w.replaceAll('ä', 'a').replaceAll('ö', 'o').replaceAll('ü', 'u');
}

/// Two stems belong together if they are equal, or the shorter one (at least
/// four letters) is the start of the longer one ("garten" in "gartenarbeit").
bool ikigaiAehnlich(String a, String b) {
  if (a == b) return true;
  final kurz = a.length <= b.length ? a : b;
  final lang = a.length <= b.length ? b : a;
  return kurz.length >= 4 && lang.startsWith(kurz);
}

/// The meaningful words of [text]: at least three letters, no filler words.
List<String> ikigaiWoerter(String text) => [
      for (final m in RegExp(r'[A-Za-zÄÖÜäöüß]+').allMatches(text))
        if (m.group(0)!.length >= 3 &&
            !_fuellwoerter.contains(m.group(0)!.toLowerCase()))
          m.group(0)!,
    ];

class IkigaiErgebnis {
  const IkigaiErgebnis(this.paare, this.mitte, this.ausgefuellt);

  /// Name of the overlap ("Leidenschaft" …) → words found in both areas.
  final Map<String, List<String>> paare;

  /// Words that show up in three or four areas: the centre.
  final List<String> mitte;

  /// How many of the four areas have an answer.
  final int ausgefuellt;

  bool get leer => mitte.isEmpty && paare.values.every((w) => w.isEmpty);
}

/// Finds the overlaps in the answers. [werte] uses the keys of
/// [ikigaiBereiche]; other keys are ignored.
IkigaiErgebnis ikigaiAuswerten(Map<String, String> werte) {
  // Per area: stem → first spelling the user wrote.
  final proBereich = <String, Map<String, String>>{};
  for (final b in ikigaiBereiche) {
    final m = <String, String>{};
    for (final w in ikigaiWoerter(werte[b] ?? '')) {
      m.putIfAbsent(ikigaiStamm(w), () => w);
    }
    proBereich[b] = m;
  }

  String? treffer(String stamm, String bereich) {
    for (final e in proBereich[bereich]!.entries) {
      if (ikigaiAehnlich(stamm, e.key)) return e.key;
    }
    return null;
  }

  final paare = <String, List<String>>{};
  for (final (name, a, b, _) in ikigaiPaare) {
    final gefunden = <String>[];
    final schon = <String>{};
    for (final e in proBereich[a]!.entries) {
      if (treffer(e.key, b) != null && schon.add(e.key)) gefunden.add(e.value);
    }
    paare[name] = gefunden;
  }

  // Centre: count areas per stem, matched loosely.
  final mitte = <String>[];
  final gezaehlt = <String>{};
  for (final b in ikigaiBereiche) {
    for (final e in proBereich[b]!.entries) {
      if (gezaehlt.any((g) => ikigaiAehnlich(g, e.key))) continue;
      gezaehlt.add(e.key);
      var n = 0;
      for (final andere in ikigaiBereiche) {
        if (treffer(e.key, andere) != null) n++;
      }
      if (n >= 3) mitte.add(e.value);
    }
  }
  final ausgefuellt = [
    for (final b in ikigaiBereiche)
      if ((werte[b] ?? '').trim().isNotEmpty) b
  ].length;
  return IkigaiErgebnis(paare, mitte, ausgefuellt);
}

/// What stayed, what is new and what is gone between two versions, by word
/// stem over all answers.
({List<String> geblieben, List<String> neu, List<String> weg}) ikigaiVergleich(
    Map<String, String> alt, Map<String, String> neu) {
  Map<String, String> stamm(Map<String, String> w) {
    final m = <String, String>{};
    for (final b in [...ikigaiBereiche, 'satz']) {
      for (final x in ikigaiWoerter(w[b] ?? '')) {
        m.putIfAbsent(ikigaiStamm(x), () => x);
      }
    }
    return m;
  }

  final a = stamm(alt);
  final n = stamm(neu);
  bool drin(String s, Map<String, String> m) =>
      m.keys.any((k) => ikigaiAehnlich(s, k));
  return (
    geblieben: [
      for (final e in n.entries)
        if (drin(e.key, a)) e.value
    ],
    neu: [
      for (final e in n.entries)
        if (!drin(e.key, a)) e.value
    ],
    weg: [
      for (final e in a.entries)
        if (!drin(e.key, n)) e.value
    ],
  );
}

class IkigaiFassung {
  const IkigaiFassung(this.wann, this.werte);

  final DateTime wann;
  final Map<String, String> werte;
}

class IkigaiFassungen {
  static const schluessel = 'ikigai_fassungen_v1';
  static const _max = 30;

  /// Oldest first.
  static Future<List<IkigaiFassung>> laden() async {
    final raw = (await SharedPreferences.getInstance()).getString(schluessel);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return [];
      final out = <IkigaiFassung>[];
      for (final e in list) {
        if (e is! Map) continue;
        final wann = DateTime.tryParse('${e['wann']}');
        final w = e['werte'];
        if (wann == null || w is! Map) continue;
        out.add(IkigaiFassung(
            wann, {for (final x in w.entries) '${x.key}': '${x.value}'}));
      }
      out.sort((a, b) => a.wann.compareTo(b.wann));
      return out;
    } catch (_) {
      return [];
    }
  }

  /// Adds a version. A version equal to the newest one is not stored twice.
  static Future<void> hinzufuegen(Map<String, String> werte) async {
    final alle = await laden();
    if (alle.isNotEmpty && jsonEncode(alle.last.werte) == jsonEncode(werte)) {
      return;
    }
    alle.add(IkigaiFassung(DateTime.now(), werte));
    while (alle.length > _max) {
      alle.removeAt(0);
    }
    await (await SharedPreferences.getInstance()).setString(
        schluessel,
        jsonEncode([
          for (final f in alle)
            {'wann': f.wann.toIso8601String(), 'werte': f.werte}
        ]));
  }
}
