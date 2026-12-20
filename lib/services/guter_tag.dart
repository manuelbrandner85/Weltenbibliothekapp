// "Guter Tag für dein Vorhaben": looks through the coming days for the ones
// that suit a plan by the old rules of moon phase, moon sign and weekday.

import 'moon_calculator.dart';
import 'tag_himmel.dart';

class Vorhaben {
  const Vorhaben({
    required this.name,
    required this.phasen,
    required this.phaseSatz,
    required this.zeichen,
    required this.planeten,
    required this.heute,
  });

  final String name;

  /// Moon phases that suit it, and why.
  final Set<MondGruppe> phasen;
  final String phaseSatz;

  /// Moon signs 0..11 that suit it.
  final Set<int> zeichen;

  /// Rulers of weekday and hour that suit it.
  final List<String> planeten;

  /// What can be prepared already today.
  final String heute;
}

const vorhaben = [
  Vorhaben(
    name: 'Etwas Neues anfangen',
    phasen: {MondGruppe.neu, MondGruppe.zunehmend},
    phaseSatz: 'Das gilt als gute Zeit zum Anfangen.',
    zeichen: {0, 4, 8},
    planeten: ['Sonne', 'Mars'],
    heute: 'Schreib heute den ersten kleinen Schritt auf, dann fällt der '
        'Anfang leicht.',
  ),
  Vorhaben(
    name: 'Ein wichtiges Gespräch',
    phasen: {MondGruppe.zunehmend, MondGruppe.voll},
    phaseSatz: 'Viel Licht steht für Offenheit.',
    zeichen: {2, 6, 10},
    planeten: ['Merkur', 'Venus'],
    heute: 'Schreib heute einen Satz auf, den du auf jeden Fall sagen willst.',
  ),
  Vorhaben(
    name: 'Einen Vertrag unterschreiben',
    phasen: {MondGruppe.zunehmend},
    phaseSatz: 'Das steht für etwas, das wachsen soll.',
    zeichen: {1, 5, 9},
    planeten: ['Jupiter', 'Merkur'],
    heute: 'Lies heute das Kleingedruckte und schreib deine Fragen auf.',
  ),
  Vorhaben(
    name: 'Eine Reise beginnen',
    phasen: {MondGruppe.zunehmend, MondGruppe.voll},
    phaseSatz: 'Ein heller Mond galt früher als guter Begleiter.',
    zeichen: {2, 8, 10},
    planeten: ['Merkur', 'Mond', 'Jupiter'],
    heute: 'Leg heute drei Dinge bereit, die mitsollen.',
  ),
  Vorhaben(
    name: 'Ein Treffen mit Herz',
    phasen: {MondGruppe.zunehmend, MondGruppe.voll},
    phaseSatz: 'Ein heller Mond steht für Nähe.',
    zeichen: {1, 3, 6},
    planeten: ['Venus', 'Mond'],
    heute: 'Schreib diesem Menschen heute eine kurze, herzliche Nachricht.',
  ),
  Vorhaben(
    name: 'Aufräumen und loslassen',
    phasen: {MondGruppe.abnehmend},
    phaseSatz: 'Das gilt als gute Zeit zum Loslassen.',
    zeichen: {5, 7, 9},
    planeten: ['Saturn', 'Mars'],
    heute: 'Stell heute eine leere Kiste hin für alles, was gehen darf.',
  ),
  Vorhaben(
    name: 'Lernen oder eine Prüfung',
    phasen: {MondGruppe.zunehmend},
    phaseSatz: 'Das steht für Aufnehmen und Behalten.',
    zeichen: {2, 5, 10},
    planeten: ['Merkur', 'Jupiter'],
    heute: 'Lies heute zehn Minuten und erzähl danach jemandem, was du noch '
        'weißt.',
  ),
  Vorhaben(
    name: 'Ruhe und Erholung',
    phasen: {MondGruppe.abnehmend, MondGruppe.neu},
    phaseSatz: 'Das gilt als Zeit zum Ausruhen.',
    zeichen: {3, 7, 11},
    planeten: ['Mond', 'Venus'],
    heute: 'Trag dir heute schon eine freie Stunde in den Kalender ein.',
  ),
];

/// Ruler with its article in the dative.
const herrscherDativ = {
  'Sonne': 'der Sonne',
  'Mond': 'dem Mond',
  'Mars': 'dem Mars',
  'Merkur': 'dem Merkur',
  'Jupiter': 'dem Jupiter',
  'Venus': 'der Venus',
  'Saturn': 'dem Saturn',
};

/// Ruler with its article in the genitive.
const herrscherGenitiv = {
  'Sonne': 'der Sonne',
  'Mond': 'des Mondes',
  'Mars': 'des Mars',
  'Merkur': 'des Merkur',
  'Jupiter': 'des Jupiter',
  'Venus': 'der Venus',
  'Saturn': 'des Saturn',
};

class GuterTag {
  const GuterTag({
    required this.tag,
    required this.punkte,
    required this.mond,
    required this.gruende,
  });

  /// Local date.
  final DateTime tag;

  /// 0 to 7: phase 3, sign 2, weekday 2.
  final int punkte;

  /// Moon at noon.
  final MoonSnapshot mond;
  final List<String> gruende;
}

GuterTag bewerteTag(Vorhaben v, DateTime tag) {
  final moon =
      calculateMoonSnapshot(DateTime(tag.year, tag.month, tag.day, 12).toUtc());
  final ruler = tagesHerrscher(tag.weekday);
  final phase = v.phasen.contains(mondGruppe(moon.phaseKey));
  final sign = v.zeichen.contains(moon.moonSignIndex);
  final day = v.planeten.contains(ruler);
  return GuterTag(
    tag: DateTime(tag.year, tag.month, tag.day),
    punkte: (phase ? 3 : 0) + (sign ? 2 : 0) + (day ? 2 : 0),
    mond: moon,
    gruende: [
      if (phase) '${moon.phaseLabel}. ${v.phaseSatz}',
      if (sign) 'Der Mond steht mittags im Zeichen ${moon.moonSignName}.',
      if (day) 'Der Tag gehört nach alter Zählung ${herrscherDativ[ruler]}.',
    ],
  );
}

/// The best [anzahl] of [tage] days from [ab] on, best first, earlier first
/// among equals.
List<GuterTag> guteTage(Vorhaben v, DateTime ab,
    {int tage = 30, int anzahl = 3}) {
  final all = [
    for (var i = 0; i < tage; i++)
      bewerteTag(v, DateTime(ab.year, ab.month, ab.day + i)),
  ]..sort((a, b) {
      final c = b.punkte.compareTo(a.punkte);
      return c != 0 ? c : a.tag.compareTo(b.tag);
    });
  return all.take(anzahl).toList();
}
