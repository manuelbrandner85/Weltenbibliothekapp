// Own signs of everyday life and the patterns in them. Everything is stored
// and counted on this phone, from the user's own entries only.

import 'dart:convert';
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

import '../../data/energie/zeichen_lexikon.dart';
import '../moon_calculator.dart';
import 'fruehere_leben_ablage.dart';

const zeichenStimmungen = {
  'ruhig': 'Ruhig',
  'froh': 'Froh',
  'traurig': 'Traurig',
  'unruhig': 'Unruhig',
  'suchend': 'Voller Fragen',
  'erschoepft': 'Erschöpft',
};

class ZeichenEintrag extends Eintrag {
  const ZeichenEintrag({
    required this.id,
    required this.am,
    required this.art,
    required this.was,
    this.stimmung = '',
    this.notiz = '',
  });

  @override
  final String id;

  /// When it was seen.
  final DateTime am;
  final ZeichenArt art;
  final String was;

  /// Key of [zeichenStimmungen] or empty.
  final String stimmung;
  final String notiz;

  /// Same signs have the same key, however they were written.
  String get schluessel =>
      (deutungZu(was, art: art)?.name ?? was).trim().toLowerCase();

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'am': am.toUtc().toIso8601String(),
        'art': art.name,
        'was': was,
        'stimmung': stimmung,
        'notiz': notiz,
      };

  static ZeichenEintrag fromJson(Map<String, dynamic> j) => ZeichenEintrag(
        id: j['id'] as String,
        am: DateTime.parse(j['am'] as String).toLocal(),
        art: ZeichenArt.values.firstWhere((a) => a.name == j['art'],
            orElse: () => ZeichenArt.anderes),
        was: j['was'] as String,
        stimmung: j['stimmung'] as String? ?? '',
        notiz: j['notiz'] as String? ?? '',
      );
}

const zeichenAblage =
    Ablage<ZeichenEintrag>('zeichen_alltag_v1', ZeichenEintrag.fromJson);

/// Entries of the older coincidence diary of the app, ready to be taken over.
/// Their id comes from their time, so nothing is taken over twice.
Future<List<ZeichenEintrag>> alteZufaelle() async {
  final roh = (await SharedPreferences.getInstance())
          .getStringList('synchronizitaeten_v1') ??
      const <String>[];
  final liste = <ZeichenEintrag>[];
  for (final r in roh) {
    try {
      final j = jsonDecode(r) as Map<String, dynamic>;
      final am = DateTime.parse(j['created'] as String).toLocal();
      final text = (j['note'] as String).trim();
      if (text.isEmpty) continue;
      liste.add(ZeichenEintrag(
        id: 'alt_${am.microsecondsSinceEpoch}',
        am: am,
        art: switch (j['category']) {
          'numbers' => ZeichenArt.zahl,
          'animals' => ZeichenArt.tier,
          'meeting' => ZeichenArt.begegnung,
          'dream' => ZeichenArt.traum,
          _ => ZeichenArt.anderes,
        },
        was: text.length > 60 ? '${text.substring(0, 58)} …' : text,
        notiz: text.length > 60 ? text : '',
      ));
    } catch (_) {
      // A damaged line stays where it is.
    }
  }
  return liste;
}

/// Chance of [k] or more hits in [n] tries that hit with [p] each.
double zufallsChance(int k, int n, double p) {
  if (k <= 0) return 1;
  if (k > n) return 0;
  var term = math.pow(1 - p, n).toDouble();
  var darunter = term;
  for (var i = 1; i < k; i++) {
    term *= (n - i + 1) / i * p / (1 - p);
    darunter += term;
  }
  return (1 - darunter).clamp(0.0, 1.0);
}

/// Quarter of the moon around new, first quarter, full and last quarter.
const mondViertel = [
  'um den Neumond',
  'beim zunehmenden Halbmond',
  'um den Vollmond',
  'beim abnehmenden Halbmond',
];

int mondViertelVon(DateTime d) =>
    ((calculateMoonSnapshot(d.toUtc()).phaseAngle + 45) % 360) ~/ 90;

const _wochentage = [
  'Montag',
  'Dienstag',
  'Mittwoch',
  'Donnerstag',
  'Freitag',
  'Samstag',
  'Sonntag',
];

class _Zeit {
  const _Zeit(this.name, this.stunden);
  final String name;

  /// Waking hours in this part of the day, 0 for the night.
  final int stunden;
}

const _tageszeiten = [
  _Zeit('nachts', 0),
  _Zeit('am Vormittag', 5),
  _Zeit('am Nachmittag', 6),
  _Zeit('am Abend', 6),
];

/// 23 to 6 is night, then 6 to 11, 11 to 17 and 17 to 23.
int tageszeitVon(DateTime d) {
  final h = d.hour;
  if (h < 6 || h >= 23) return 0;
  return h < 11
      ? 1
      : h < 17
          ? 2
          : 3;
}

/// How sure a pattern is.
enum MusterGewicht {
  /// Counted, but chance explains it well.
  zufall,

  /// Rarer than one in twenty by chance alone.
  auffaellig,

  /// A plain count that has no chance to compare with.
  gezaehlt;
}

class ZeichenBefund {
  const ZeichenBefund(this.titel, this.text, this.gewicht);
  final String titel;
  final String text;
  final MusterGewicht gewicht;
}

/// Entries needed before anything is counted.
const zeichenMindestens = 8;

/// Everything that can be said about [alle] entries.
List<ZeichenBefund> zeichenMuster(List<ZeichenEintrag> alle) {
  if (alle.length < zeichenMindestens) return const [];
  final e = [...alle]..sort((a, b) => a.am.compareTo(b.am));
  return [
    ..._haeufigstes(e),
    ..._wiederholt(e),
    ..._zusammen(e),
    ..._tageszeit(e),
    ..._wochentag(e),
    ..._mond(e),
    ..._stimmung(e),
  ];
}

DateTime _tag(DateTime d) => DateTime(d.year, d.month, d.day);

int _spitze(List<int> z) => z.indexOf(z.reduce(math.max));

MusterGewicht _gewicht(int k, int n, double p, int klassen) =>
    zufallsChance(k, n, p) * klassen < 0.05
        ? MusterGewicht.auffaellig
        : MusterGewicht.zufall;

String _dazu(MusterGewicht g) => g == MusterGewicht.auffaellig
    ? ' Das ist mehr, als der Zufall meistens bringt.'
    : ' Das kann gut Zufall sein.';

/// The word as the user wrote it last.
String _wort(List<ZeichenEintrag> e, String key) =>
    e.lastWhere((x) => x.schluessel == key).was;

List<ZeichenBefund> _haeufigstes(List<ZeichenEintrag> e) {
  final z = <String, int>{};
  for (final x in e) {
    z[x.schluessel] = (z[x.schluessel] ?? 0) + 1;
  }
  final top = z.entries.reduce((a, b) => b.value > a.value ? b : a);
  if (top.value < 2) return const [];
  return [
    ZeichenBefund(
        'Dein häufigstes Zeichen',
        '„${_wort(e, top.key)}“ kam ${top.value}-mal vor, bei ${e.length} '
            'Einträgen.',
        MusterGewicht.gezaehlt),
  ];
}

/// Same sign again within a day.
List<ZeichenBefund> _wiederholt(List<ZeichenEintrag> e) {
  final zuletzt = <String, DateTime>{};
  final z = <String, int>{};
  for (final x in e) {
    final vorher = zuletzt[x.schluessel];
    if (vorher != null &&
        x.am.difference(vorher) <= const Duration(hours: 24)) {
      z[x.schluessel] = (z[x.schluessel] ?? 0) + 1;
    }
    zuletzt[x.schluessel] = x.am;
  }
  if (z.isEmpty) return const [];
  final top = z.entries.reduce((a, b) => b.value > a.value ? b : a);
  return [
    ZeichenBefund(
        'Kurz hintereinander',
        '„${_wort(e, top.key)}“ kam ${top.value == 1 ? 'einmal' : '${top.value}-mal'} '
            'innerhalb eines Tages wieder. Was dich einmal berührt hat, fällt dir '
            'danach leichter auf.',
        MusterGewicht.gezaehlt),
  ];
}

/// Two different signs that share more than one day.
List<ZeichenBefund> _zusammen(List<ZeichenEintrag> e) {
  final tage = <DateTime, Set<String>>{};
  for (final x in e) {
    tage.putIfAbsent(_tag(x.am), () => {}).add(x.schluessel);
  }
  final paare = <String, int>{};
  final namen = <String, List<String>>{};
  for (final s in tage.values) {
    final l = s.toList()..sort();
    for (var i = 0; i < l.length; i++) {
      for (var j = i + 1; j < l.length; j++) {
        final k = '${l[i]}\n${l[j]}';
        paare[k] = (paare[k] ?? 0) + 1;
        namen[k] = [l[i], l[j]];
      }
    }
  }
  if (paare.isEmpty) return const [];
  final top = paare.entries.reduce((a, b) => b.value > a.value ? b : a);
  if (top.value < 2) return const [];
  final n = namen[top.key]!;
  return [
    ZeichenBefund(
        'Oft am selben Tag',
        '„${_wort(e, n[0])}“ und „${_wort(e, n[1])}“ kamen an ${top.value} Tagen '
            'zusammen vor.',
        MusterGewicht.gezaehlt),
  ];
}

List<ZeichenBefund> _tageszeit(List<ZeichenEintrag> e) {
  final z = List.filled(4, 0);
  for (final x in e) {
    z[tageszeitVon(x.am)]++;
  }
  final i = _spitze(z);
  final zeit = _tageszeiten[i];
  final zahl = 'Du bemerkst Zeichen am häufigsten ${zeit.name}: ${z[i]} von '
      '${e.length}.';
  if (zeit.stunden == 0) {
    return [
      ZeichenBefund(
          'Tageszeit',
          '$zahl Nachts ist es still, da fällt vieles auf, was am Tag untergeht.',
          MusterGewicht.gezaehlt),
    ];
  }
  // Compared with 17 waking hours, night entries left out.
  final g = _gewicht(z[i], e.length - z[0], zeit.stunden / 17, 3);
  return [
    ZeichenBefund(
        'Tageszeit',
        '$zahl${_dazu(g)} Es hängt auch davon ab, wann du Zeit zum Hinsehen '
            'hast.',
        g),
  ];
}

/// Days count once, however many signs they brought.
List<DateTime> _tage(List<ZeichenEintrag> e) =>
    {for (final x in e) _tag(x.am)}.toList()..sort();

List<ZeichenBefund> _wochentag(List<ZeichenEintrag> e) {
  final tage = _tage(e);
  if (tage.length < zeichenMindestens ||
      tage.last.difference(tage.first).inDays < 14) {
    return const [];
  }
  final z = List.filled(7, 0);
  for (final t in tage) {
    z[t.weekday - 1]++;
  }
  final i = _spitze(z);
  final g = _gewicht(z[i], tage.length, 1 / 7, 7);
  return [
    ZeichenBefund(
        'Wochentag',
        'Am häufigsten ist es ein ${_wochentage[i]}: ${z[i]} von '
            '${tage.length} Tagen mit Zeichen.${_dazu(g)}',
        g),
  ];
}

List<ZeichenBefund> _mond(List<ZeichenEintrag> e) {
  final tage = _tage(e);
  if (tage.length < zeichenMindestens ||
      tage.last.difference(tage.first).inDays < 29) {
    return const [];
  }
  final z = List.filled(4, 0);
  for (final t in tage) {
    z[mondViertelVon(DateTime(t.year, t.month, t.day, 12))]++;
  }
  final i = _spitze(z);
  final g = _gewicht(z[i], tage.length, 1 / 4, 4);
  return [
    ZeichenBefund(
        'Mond',
        'Die meisten Tage mit Zeichen lagen ${mondViertel[i]}: ${z[i]} von '
            '${tage.length}.${_dazu(g)}',
        g),
  ];
}

List<ZeichenBefund> _stimmung(List<ZeichenEintrag> e) {
  final z = <String, int>{};
  for (final x in e) {
    if (zeichenStimmungen.containsKey(x.stimmung)) {
      z[x.stimmung] = (z[x.stimmung] ?? 0) + 1;
    }
  }
  final n = z.values.fold(0, (a, b) => a + b);
  if (n < zeichenMindestens) return const [];
  final top = z.entries.reduce((a, b) => b.value > a.value ? b : a);
  return [
    ZeichenBefund(
        'Deine Stimmung',
        'Am häufigsten stand dabei: ${zeichenStimmungen[top.key]}, '
            '${top.value} von $n. Vielleicht siehst du in dieser Stimmung '
            'genauer hin.',
        MusterGewicht.gezaehlt),
  ];
}
