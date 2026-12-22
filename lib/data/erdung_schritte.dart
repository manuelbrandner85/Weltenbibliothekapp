// Steps of the "Erdung" exercises for every length you can choose. Each
// exercise has phases with a share of the time; ankommen and ausklingen
// stay short, the middle grows with the length. Works offline.

class ErdungPhase {
  const ErdungPhase(this.titel, this.text, this.anteil);

  final String titel;
  final String text;

  /// Share of the whole time, compared with the other phases.
  final int anteil;
}

class ErdungUebung {
  const ErdungUebung(this.name, this.minuten, this.phasen,
      {this.hinweis, this.standard});

  final String name;

  /// Lengths you can choose, in minutes.
  final List<int> minuten;
  final List<ErdungPhase> phasen;

  /// Safety note shown before the start.
  final String? hinweis;

  /// Length chosen at first; the first one when null.
  final int? standard;

  int get startMinuten => standard ?? minuten.first;
}

/// Shortest step in seconds.
const erdungMindestSekunden = 15;

/// The steps of [u] for [minuten], in seconds that add up exactly.
List<ErdungSchritt> erdungSchritte(
    ErdungUebung u, int minuten) {
  final gesamt = minuten * 60;
  final summe = u.phasen.fold<int>(0, (s, p) => s + p.anteil);
  final sek = [
    for (final p in u.phasen)
      (gesamt * p.anteil / summe ~/ 5 * 5)
          .clamp(erdungMindestSekunden, gesamt)
          .toInt(),
  ];
  // The rest goes to the longest phase, so the clock ends on the minute.
  var groesste = 0;
  for (var i = 1; i < sek.length; i++) {
    if (u.phasen[i].anteil > u.phasen[groesste].anteil) groesste = i;
  }
  sek[groesste] += gesamt - sek.fold<int>(0, (s, x) => s + x);
  return [
    for (var i = 0; i < u.phasen.length; i++)
      ErdungSchritt(
          titel: u.phasen[i].titel, text: u.phasen[i].text, sekunden: sek[i]),
  ];
}

/// "5 Min", "10 bis 30 Min".
String erdungDauerText(ErdungUebung u) {
  final a = u.minuten.first, b = u.minuten.last;
  return a == b ? '$a Min' : '$a bis $b Min';
}

ErdungUebung? erdungUebung(String name) {
  for (final u in erdungUebungen) {
    if (u.name == name) return u;
  }
  return null;
}

const erdungUebungen = <ErdungUebung>[
  ErdungUebung(
    'Barfuß laufen',
    [5, 10, 15, 20, 30],
    standard: 10,
    hinweis: 'Schau vorher, ob der Boden frei von Scherben und Dornen ist. '
        'Unter 12 Grad reichen wenige Minuten.',
    [
      ErdungPhase(
          'Ankommen',
          'Zieh Schuhe und Socken aus und stell dich ruhig hin. Spür, wo deine '
              'Sohlen den Boden berühren: Fersen, Ballen, Zehen.',
          2),
      ErdungPhase(
          'Langsame Schritte',
          'Geh sehr langsam. Setz zuerst die Ferse auf, roll über die Außenkante '
              'ab und drück zuletzt mit den Zehen ab. Achte nur auf die Füße.',
          4),
      ErdungPhase(
          'Den Boden spüren',
          'Such dir verschiedene Untergründe: Gras, Erde, Sand oder kleine '
              'Steine. Ist es kühl oder warm, weich oder fest, feucht oder '
              'trocken?',
          5),
      ErdungPhase(
          'Im Atem gehen',
          'Geh nun im Takt deines Atems: zwei Schritte beim Einatmen, drei beim '
              'Ausatmen. Wird der Kopf laut, kehr zu den Sohlen zurück.',
          4),
      ErdungPhase(
          'Stehen und nachspüren',
          'Bleib stehen und schließ kurz die Augen. Wie fühlen sich deine Füße '
              'jetzt an? Kribbeln, Wärme, Schwere?',
          2),
      ErdungPhase(
          'Ausklang',
          'Wisch die Füße ab oder wasch sie und zieh warme Socken an. Nimm das '
              'Gefühl in den Füßen noch eine Weile mit.',
          1),
    ],
  ),
  ErdungUebung(
    '4-7-8 Atemübung',
    [3, 5, 10],
    standard: 5,
    hinweis: 'Wird dir schwindlig, atme einfach normal weiter. Am Anfang '
        'reichen vier Runden am Stück, dann eine Pause.',
    [
      ErdungPhase(
          'Ankommen',
          'Setz dich aufrecht hin. Leg die Zungenspitze hinter die oberen '
              'Schneidezähne. Atme einmal ganz durch den Mund aus.',
          1),
      ErdungPhase(
          'Vier Runden 4-7-8',
          'Atme 4 Sekunden durch die Nase ein, halte 7 Sekunden, atme 8 '
              'Sekunden hörbar durch den Mund aus. Vier Runden, dann weiter.',
          3),
      ErdungPhase(
          'Normal atmen',
          'Lass den Atem jetzt wieder von selbst kommen. Spür, wie sich Brust '
              'und Bauch anfühlen.',
          2),
      ErdungPhase(
          'Noch vier Runden',
          'Noch einmal vier Runden: 4 ein, 7 halten, 8 aus. Das Zählen darf '
              'langsamer werden, wichtig ist nur: aus länger als ein.',
          3),
      ErdungPhase(
          'Nachspüren',
          'Atme normal und bleib noch sitzen. Was ist jetzt ruhiger als vorher?',
          1),
    ],
  ),
  ErdungUebung(
    'Baum-Meditation',
    [10, 15, 20, 30],
    standard: 15,
    [
      ErdungPhase(
          'Einen Baum wählen',
          'Geh zu einem Baum, der dir gefällt. Sieh ihn dir von unten bis oben '
              'an: Wurzeln, Rinde, Äste, Blätter.',
          2),
      ErdungPhase(
          'Anlehnen',
          'Lehn deinen Rücken an den Stamm oder leg beide Hände auf die Rinde. '
              'Stell die Füße hüftbreit hin.',
          2),
      ErdungPhase(
          'Wurzeln',
          'Stell dir vor, aus deinen Füßen wachsen Wurzeln neben die Wurzeln '
              'des Baums, tief in die Erde. Beim Ausatmen sinkst du ein '
              'Stück schwerer in den Boden.',
          4),
      ErdungPhase(
          'Mit dem Baum atmen',
          'Beim Einatmen steigt deine Aufmerksamkeit den Stamm hinauf bis in '
              'die Krone. Beim Ausatmen sinkt sie zurück in die Wurzeln.',
          5),
      ErdungPhase(
          'Lauschen',
          'Hör, was um den Baum herum geschieht: Wind in den Blättern, Vögel, '
              'Schritte. Fühl die Rinde unter den Händen.',
          3),
      ErdungPhase(
          'Danken und lösen',
          'Nimm die Hände langsam weg. Wenn du magst, sag innerlich Danke. Geh '
              'ein paar Schritte und spür deine Füße.',
          1),
    ],
  ),
  ErdungUebung(
    'Natur-Atemzug',
    [5, 10, 15, 20],
    standard: 10,
    [
      ErdungPhase(
          'Ankommen',
          'Such dir einen Platz draußen oder am offenen Fenster. Steh oder sitz '
              'bequem und lass die Schultern sinken.',
          1),
      ErdungPhase(
          'Riechen',
          'Atme langsam durch die Nase ein. Was riechst du? Erde, Gras, Regen, '
              'Holz, Stadtluft? Benenne es leise.',
          3),
      ErdungPhase(
          'Lange ausatmen',
          'Atme etwa 4 Sekunden ein und 6 Sekunden aus. Beim Ausatmen werden '
              'Kiefer und Bauch weich.',
          4),
      ErdungPhase(
          'Weit schauen',
          'Lass den Blick in die Ferne gehen, zu Bäumen, Himmel oder Wolken. '
              'Atme weiter ruhig, ohne etwas zu erzwingen.',
          3),
      ErdungPhase('Nachspüren',
          'Leg eine Hand auf den Bauch und spür drei Atemzüge lang nach.', 1),
    ],
  ),
  ErdungUebung(
    'Stein-Meditation',
    [5, 10, 15],
    standard: 10,
    [
      ErdungPhase(
          'Den Stein nehmen',
          'Nimm einen Stein in die Hand, der gut hineinpasst. Setz dich und '
              'leg die Hand mit dem Stein in den Schoß.',
          1),
      ErdungPhase(
          'Gewicht',
          'Spür, wie schwer er ist. Lass die Hand ein wenig sinken, als würde '
              'der Stein dich nach unten ziehen.',
          3),
      ErdungPhase(
          'Oberfläche',
          'Fahr mit dem Daumen über den Stein: glatt, rau, Kanten, Rillen. '
              'Ist er kühl oder schon warm von deiner Hand?',
          3),
      ErdungPhase(
          'Atmen mit dem Stein',
          'Beim Einatmen hältst du den Stein locker, beim Ausatmen drückst du '
              'ihn sanft. Dein Atem wird dabei ruhig und gleichmäßig.',
          3),
      ErdungPhase(
          'Ausklang',
          'Leg den Stein vor dich hin und sieh ihn an. Steck ihn ein, wenn du '
              'ihn heute bei dir haben willst.',
          1),
    ],
  ),
  ErdungUebung(
    'Wasser-Erdung',
    [5, 10, 15],
    standard: 10,
    hinweis: 'Nur in flachem, ruhigem Wasser, in dem du sicher stehst. Bei '
        'kaltem Wasser reichen wenige Minuten.',
    [
      ErdungPhase(
          'Ankommen',
          'Stell dich ans Ufer und sieh aufs Wasser. Zieh Schuhe und Socken '
              'aus.',
          1),
      ErdungPhase(
          'Hineingehen',
          'Geh langsam ins flache Wasser, Schritt für Schritt. Spür die '
              'Temperatur an Zehen, Sohlen und Knöcheln.',
          2),
      ErdungPhase(
          'Stehen',
          'Steh still. Spür, wie das Wasser sich bewegt und der Boden unter '
              'den Füßen nachgibt. Atme langsam aus.',
          4),
      ErdungPhase(
          'Lauschen',
          'Hör dem Wasser zu. Schließ kurz die Augen, wenn du sicher stehst.',
          2),
      ErdungPhase(
          'Hinausgehen',
          'Geh langsam wieder ans Ufer. Trockne die Füße gut ab und zieh warme '
              'Socken an.',
          1),
    ],
  ),
  ErdungUebung(
    '5-4-3-2-1-Übung',
    [3, 5],
    standard: 5,
    [
      ErdungPhase(
          '5 Dinge sehen',
          'Schau dich um und nenne fünf Dinge, die du siehst. Leise oder in '
              'Gedanken, ganz genau: „die grüne Tasse“.',
          2),
      ErdungPhase(
          '4 Dinge spüren',
          'Nenne vier Dinge, die du spürst: Füße auf dem Boden, Stoff auf der '
              'Haut, Luft im Gesicht, die Lehne im Rücken.',
          2),
      ErdungPhase('3 Dinge hören',
          'Nenne drei Geräusche, nah und fern. Auch Stille hat Geräusche.', 2),
      ErdungPhase(
          '2 Dinge riechen',
          'Nenne zwei Gerüche. Riech an deinem Ärmel, wenn dir nichts auffällt.',
          1),
      ErdungPhase('1 Ding schmecken',
          'Nenne einen Geschmack im Mund, oder nimm einen Schluck Wasser.', 1),
      ErdungPhase('Ankommen',
          'Atme einmal lang aus. Du bist hier, an diesem Ort, jetzt.', 1),
    ],
  ),
  ErdungUebung(
    'Waldbaden',
    [20, 30, 40, 60],
    standard: 40,
    hinweis: 'Bleib auf Wegen, die du kennst, und sag jemandem, wo du bist. '
        'Das Handy bleibt stumm in der Tasche, nur der Gong ruft dich.',
    [
      ErdungPhase(
          'Ankommen am Waldrand',
          'Bleib am Waldrand stehen. Stell das Handy stumm. Atme dreimal tief '
              'und sag dir: Ich habe kein Ziel.',
          1),
      ErdungPhase(
          'Langsam gehen',
          'Geh halb so schnell wie sonst. Spür jeden Schritt auf dem '
              'Waldboden: Laub, Moos, Wurzeln.',
          5),
      ErdungPhase(
          'Hören',
          'Bleib stehen und schließ die Augen. Zähl alle Geräusche, die du '
              'hörst: Vögel, Wind, Bach, dein eigener Atem.',
          3),
      ErdungPhase(
          'Riechen und tasten',
          'Riech an Erde, Rinde oder Nadeln. Leg die Hand auf Moos oder einen '
              'Stamm. Nimm dir Zeit für jede Stelle.',
          3),
      ErdungPhase(
          'Sitzen',
          'Such dir einen Platz zum Sitzen, auf einem Stamm oder einer Jacke. '
              'Sieh einfach zu, was sich bewegt.',
          5),
      ErdungPhase(
          'Ohne Ziel weitergehen',
          'Geh weiter, wohin dich etwas zieht, ein Licht, ein Geräusch. Bleib '
              'stehen, so oft du willst.',
          4),
      ErdungPhase(
          'Zurückkehren',
          'Geh langsam zurück zum Waldrand. Bleib dort noch einmal stehen und '
              'nimm einen Gedanken mit, der dir heute kam.',
          1),
    ],
  ),
  ErdungUebung(
    'Hände in die Erde',
    [10, 15, 20, 30],
    standard: 15,
    [
      ErdungPhase(
          'Vorbereiten',
          'Leg dir Topf, Erde und Pflanze hin, oder geh in den Garten. Zieh '
              'die Handschuhe aus, wenn deine Haut das verträgt.',
          1),
      ErdungPhase(
          'Die Erde fühlen',
          'Greif in die Erde. Ist sie feucht oder trocken, krümelig oder '
              'schwer? Riech daran.',
          2),
      ErdungPhase(
          'Arbeiten',
          'Topf um, jäte oder lockere den Boden. Mach eine Sache nach der '
              'anderen, langsam und genau.',
          5),
      ErdungPhase('Gießen',
          'Gieß die Pflanze und sieh zu, wie das Wasser einsickert.', 1),
      ErdungPhase(
          'Ansehen',
          'Wasch dir die Hände und sieh dir an, was du geschafft hast. Gib der '
              'Pflanze einen Platz, an dem du sie oft siehst.',
          1),
    ],
  ),
];

/// One timed step of a grounding exercise.
class ErdungSchritt {
  const ErdungSchritt(
      {required this.titel, required this.text, required this.sekunden});
  final String titel;
  final String text;
  final int sekunden;
}
