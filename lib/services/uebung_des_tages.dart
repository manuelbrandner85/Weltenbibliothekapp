// "Übung passend zum Tag": picks one exercise from the planetary hour, the
// moon phase, the personal day and the reader's own history. Everything is
// computed and stored on the phone.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'spirit_day.dart';
import 'tag_himmel.dart';

class UebungVorlage {
  const UebungVorlage(this.titel, this.dauer, this.schritte);
  final String titel;
  final String dauer;
  final List<String> schritte;
}

/// Two exercises per planet, after the themes tradition gives each planet.
const planetUebungen = <String, List<UebungVorlage>>{
  'Sonne': [
    UebungVorlage('Ins Licht stellen', '5 Minuten', [
      'Stell dich ans Fenster oder nach draußen, das Gesicht zum Licht.',
      'Atme fünfmal langsam ein und aus.',
      'Sag dir eine Sache, die du gut kannst.',
    ]),
    UebungVorlage('Etwas zeigen', '10 Minuten', [
      'Such dir eine Arbeit von dir aus, auf die du stolz bist.',
      'Zeig sie heute einem Menschen oder schreib auf, warum sie gelungen ist.',
    ]),
  ],
  'Mond': [
    UebungVorlage('Gefühle aufschreiben', '10 Minuten', [
      'Nimm Papier und schreib drei Gefühle von heute auf.',
      'Schreib zu jedem, wann es zuerst kam.',
      'Lies es einmal durch, ohne etwas zu ändern.',
    ]),
    UebungVorlage('Wasser bewusst trinken', '3 Minuten', [
      'Füll ein Glas mit Wasser und setz dich hin.',
      'Trink es in kleinen Schlucken und spür, wie es dich kühlt.',
    ]),
  ],
  'Mars': [
    UebungVorlage('Kraft bewegen', '10 Minuten', [
      'Geh zügig oder mach zwanzig Kniebeugen.',
      'Spür danach zwei Minuten deinen Herzschlag.',
    ]),
    UebungVorlage('Eine Sache anpacken', '15 Minuten', [
      'Such die Aufgabe, die du am längsten aufschiebst.',
      'Arbeite fünfzehn Minuten daran, dann darfst du aufhören.',
    ]),
  ],
  'Merkur': [
    UebungVorlage('Drei Sätze schreiben', '5 Minuten', [
      'Schreib in drei Sätzen auf, was dich gerade beschäftigt.',
      'Streich jedes Wort, das nicht nötig ist.',
    ]),
    UebungVorlage('Atem zählen', '5 Minuten', [
      'Setz dich aufrecht hin.',
      'Zähl beim Ausatmen von eins bis zehn, dann beginn von vorn.',
      'Wenn du dich verzählst, fang einfach wieder bei eins an.',
    ]),
  ],
  'Jupiter': [
    UebungVorlage('Etwas schenken', '10 Minuten', [
      'Überleg, wem du heute eine Freude machen kannst.',
      'Gib etwas: Zeit, Hilfe, ein gutes Wort oder eine Kleinigkeit.',
    ]),
    UebungVorlage('Dankbarkeit', '5 Minuten', [
      'Schreib fünf Dinge auf, für die du heute dankbar bist.',
      'Bei einem davon schreib, wer dazu beigetragen hat.',
    ]),
  ],
  'Venus': [
    UebungVorlage('Schönes bemerken', '10 Minuten', [
      'Geh langsam durch deine Wohnung oder nach draußen.',
      'Such drei Dinge, die schön sind, und schau sie lange an.',
    ]),
    UebungVorlage('Ein liebes Wort', '5 Minuten', [
      'Schreib einem Menschen, was du an ihm schätzt.',
    ]),
  ],
  'Saturn': [
    UebungVorlage('Ordnung an einem Ort', '15 Minuten', [
      'Wähle eine Schublade, einen Tisch oder einen Ordner.',
      'Räum nur diesen einen Ort auf, gründlich.',
    ]),
    UebungVorlage('Stille sitzen', '10 Minuten', [
      'Setz dich ohne Handy hin.',
      'Tu nichts und schau, was kommt. Es muss nichts kommen.',
    ]),
  ],
};

const _mondSchritt = {
  MondGruppe.neu:
      'Neumond: Leg vorher eine Absicht für die nächsten zwei Wochen fest.',
  MondGruppe.zunehmend:
      'Zunehmender Mond: Mach danach einen kleinen nächsten Schritt.',
  MondGruppe.voll: 'Vollmond: Schau danach zurück, was sich seit dem Neumond '
      'getan hat.',
  MondGruppe.abnehmend:
      'Abnehmender Mond: Lass danach eine Sache bewusst los.',
};

class TagesUebung {
  const TagesUebung({
    required this.titel,
    required this.dauer,
    required this.schritte,
    required this.warum,
  });
  final String titel;
  final String dauer;
  final List<String> schritte;

  /// One plain sentence per reason the exercise was chosen.
  final List<String> warum;
}

/// Chooses today's exercise. [zuletzt] are titles done in the last days;
/// they are avoided when there is an alternative.
TagesUebung uebungFuer({
  required MondGruppe mond,
  required String mondText,
  required String planet,
  int? persoenlicherTag,
  String? musterThema,
  Set<String> zuletzt = const {},
}) {
  final options = planetUebungen[planet] ?? planetUebungen['Sonne']!;
  final pick = options.firstWhere((o) => !zuletzt.contains(o.titel),
      orElse: () => options.first);
  final steps = [...pick.schritte, _mondSchritt[mond]!];
  final why = <String>[
    'Gerade ist eine $planet-Stunde. Die Überlieferung verbindet '
        '${_planetThema[planet] ?? 'den Planeten'} mit dieser Zeit.',
    'Der Mond: $mondText.',
  ];
  final day = persoenlicherTag;
  if (day != null && day >= 1 && day <= 9) {
    steps.add(spiritDaySteps[day - 1]);
    why.add('Dein persönlicher Tag ist die $day: ${spiritDayTexts[day - 1]}');
  }
  if (musterThema != null && musterThema.isNotEmpty) {
    why.add('In deinen Berechnungen kommt oft das Thema „$musterThema“ vor.');
  }
  if (zuletzt.contains(options.first.titel) && pick != options.first) {
    why.add('„${options.first.titel}“ hast du kürzlich gemacht, darum heute '
        'etwas anderes.');
  }
  return TagesUebung(
    titel: pick.titel,
    dauer: pick.dauer,
    schritte: steps,
    warum: why,
  );
}

const _planetThema = {
  'Sonne': 'Selbstvertrauen und Licht',
  'Mond': 'Gefühle und Fürsorge',
  'Mars': 'Kraft und Mut',
  'Merkur': 'Denken, Sprache und Atem',
  'Jupiter': 'Großzügigkeit und Dank',
  'Venus': 'Schönheit und Zuneigung',
  'Saturn': 'Ordnung, Grenzen und Stille',
};

class ErledigteUebung {
  const ErledigteUebung(this.titel, this.am);
  final String titel;
  final DateTime am;
}

/// Done exercises, only on this phone.
class UebungsLog {
  UebungsLog._();
  static const key = 'uebung_erledigt_v1';

  static Future<List<ErledigteUebung>> laden() async {
    final raw = (await SharedPreferences.getInstance()).getString(key);
    if (raw == null) return [];
    try {
      return [
        for (final j in jsonDecode(raw) as List)
          if (j is Map && DateTime.tryParse('${j['am']}') != null)
            ErledigteUebung('${j['titel']}', DateTime.parse('${j['am']}')),
      ];
    } catch (_) {
      return [];
    }
  }

  static Future<void> erledigt(String titel, {DateTime? am}) async {
    final list = await laden();
    list.add(ErledigteUebung(titel, am ?? DateTime.now()));
    final from = list.length > 200 ? list.length - 200 : 0;
    await (await SharedPreferences.getInstance()).setString(
        key,
        jsonEncode([
          for (final e in list.skip(from))
            {'titel': e.titel, 'am': e.am.toIso8601String()},
        ]));
  }

  static Future<void> loeschen() async =>
      (await SharedPreferences.getInstance()).remove(key);

  /// Titles done within the last [tage] days.
  static Set<String> kuerzlich(List<ErledigteUebung> list, DateTime now,
          {int tage = 2}) =>
      {
        for (final e in list)
          if (now.difference(e.am).inHours < tage * 24) e.titel,
      };
}
