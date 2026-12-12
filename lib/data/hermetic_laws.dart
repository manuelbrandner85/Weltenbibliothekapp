// The seven hermetic laws and which of them fits a described situation.

import 'package:flutter/material.dart' show Color;

class HermeticLaw {
  const HermeticLaw({
    required this.number,
    required this.name,
    required this.latin,
    required this.color,
    required this.summary,
    required this.explanation,
    required this.practice,
    required this.affirmation,
    required this.plain,
    required this.task,
    required this.question,
    required this.keywords,
  });

  final String number;
  final String name;
  final String latin;
  final Color color;
  final String summary;
  final String explanation;
  final String practice;
  final String affirmation;

  /// The law in everyday words.
  final String plain;

  /// Step for today; {} stands for the part of life.
  final String task;
  final String question;

  /// Beginnings of words that point to this law.
  final List<String> keywords;

  String taskFor(String area) => task.replaceFirst('{}', area);
}

const hermeticLaws = [
  HermeticLaw(
    number: 'I',
    name: 'Gesetz des Geistes',
    latin: 'Mens Omnia',
    color: Color(0xFFFFD54F),
    summary: 'Das All ist Geist; das Universum ist mental.',
    explanation:
        'Für das Kybalion beginnt alles im Geist. Im Alltag heißt das: Wie du über etwas denkst, färbt, wie du es erlebst.',
    practice:
        'Achte heute auf einen Gedanken, der immer wiederkommt. Frag dich, ob er stimmt.',
    affirmation: 'Ich wähle, welchem Gedanken ich glaube.',
    plain: 'Was du oft denkst, bestimmt mit, wie du etwas erlebst.',
    task:
        'Schreib den Gedanken auf, der {} am häufigsten kommt. Frag dich: Weiß ich das, oder denke ich das nur?',
    question: 'Welcher Gedanke kommt immer wieder?',
    keywords: [
      'grübel',
      'grübl',
      'gedanke',
      'denk',
      'kopf',
      'sorge',
      'zweifel',
      'einbild',
      'konzentr',
    ],
  ),
  HermeticLaw(
    number: 'II',
    name: 'Gesetz der Entsprechung',
    latin: 'Analogia',
    color: Color(0xFFB935CF),
    summary: 'Wie oben, so unten; wie innen, so außen.',
    explanation:
        'Im Kleinen zeigen sich oft dieselben Muster wie im Großen. Wer innen unruhig ist, hat es außen oft auch unruhig.',
    practice:
        'Räum eine kleine Ecke auf und schau, ob dir das auch innen guttut.',
    affirmation: 'Was ich im Kleinen ordne, wirkt weiter.',
    plain:
        'Was dich außen stört, hat oft mit etwas in dir zu tun. Das ist ein Hinweis, kein Vorwurf.',
    task:
        'Nimm ein Gefühl, das dich {} stört. Überleg, woher du es schon kennst, und schreib einen Satz dazu auf.',
    question: 'Wann hast du dich schon einmal genauso gefühlt?',
    keywords: [
      'immer wieder',
      'schon wieder',
      'jedes mal',
      'muster',
      'wiederhol',
      'dasselbe',
      'das gleiche',
      'wie früher',
      'kindheit',
      'eltern',
    ],
  ),
  HermeticLaw(
    number: 'III',
    name: 'Gesetz der Bewegung',
    latin: 'Vibratio',
    color: Color(0xFF26C6DA),
    summary: 'Nichts ruht; alles bewegt sich; alles schwingt.',
    explanation:
        'Nichts steht still, auch Stimmungen nicht. Sie kommen, verändern sich und gehen.',
    practice:
        'Tu etwas, das dich in Bewegung bringt: Musik, frische Luft, ein gutes Gespräch.',
    affirmation: 'Meine Stimmung darf sich ändern.',
    plain: 'Deine Stimmung ist nicht fest. Du kannst sie ein Stück bewegen.',
    task:
        'Hör ein Lied, das dir guttut, und geh dabei fünf Minuten. Schau danach neu auf das, was {} los ist.',
    question: 'Was bringt dich zuverlässig in bessere Stimmung?',
    keywords: [
      'stress',
      'unruh',
      'nervös',
      'müde',
      'erschöpf',
      'energie',
      'stimmung',
      'lustlos',
      'antrieb',
      'schlaf',
    ],
  ),
  HermeticLaw(
    number: 'IV',
    name: 'Gesetz der Gegensätze',
    latin: 'Polaritas',
    color: Color(0xFFEC407A),
    summary: 'Alles ist dual; alles hat zwei Pole; Gegensätze sind identisch.',
    explanation:
        'Heiß und kalt sind beides Temperaturen. So liegen auch Angst und Mut auf derselben Linie, mit vielen Stufen dazwischen.',
    practice:
        'Such nicht das Gegenteil, sondern nur die nächste Stufe: von Ärger zu Nachfragen, von Angst zu einem kleinen Schritt.',
    affirmation: 'Ein kleiner Schritt in die andere Richtung genügt.',
    plain:
        'Zwei Gegensätze sind die beiden Enden derselben Sache. Dazwischen liegen viele Schritte.',
    task:
        'Schreib auf, was {} schwer ist. Schreib daneben eine Sache, die trotzdem gut ist.',
    question: 'Was wäre ein kleiner Schritt in die andere Richtung?',
    keywords: [
      'angst',
      'ängst',
      'wut',
      'wüt',
      'ärger',
      'hass',
      'streit',
      'konflikt',
      'neid',
      'eifers',
      'feind',
      'mutlos',
    ],
  ),
  HermeticLaw(
    number: 'V',
    name: 'Gesetz des Rhythmus',
    latin: 'Rhythmus',
    color: Color(0xFF66BB6A),
    summary: 'Alles fließt aus und ein; alles hat seine Gezeiten.',
    explanation:
        'Auf viel Kraft folgt Müdigkeit, auf eine schwere Zeit wieder eine leichtere. Das Pendel schwingt zurück.',
    practice: 'Nutz gute Tage zum Anpacken und stille Tage zum Nachdenken.',
    affirmation: 'Alles hat seine Zeit.',
    plain: 'Auf jede Ebbe folgt wieder Flut. Nichts bleibt, wie es gerade ist.',
    task:
        'Entscheide für heute: handeln oder ausruhen. Beides ist {} erlaubt, nur eins davon musst du nicht erzwingen.',
    question: 'Was darf gerade einfach seine Zeit brauchen?',
    keywords: [
      'warte',
      'geduld',
      'pause',
      'phase',
      'trennung',
      'getrennt',
      'abschied',
      'trauer',
      'traurig',
      'verlust',
      'verloren',
      'vorbei',
      'rückschlag',
      'tiefpunkt',
    ],
  ),
  HermeticLaw(
    number: 'VI',
    name: 'Gesetz von Ursache und Wirkung',
    latin: 'Causa et Effectus',
    color: Color(0xFFFF7043),
    summary: 'Jede Ursache hat ihre Wirkung; jede Wirkung ihre Ursache.',
    explanation:
        'Was du tust, hat Folgen. Nicht alles liegt in deiner Hand, aber ein Teil schon.',
    practice: 'Frag dich: Welchen Teil davon kann ich selbst ändern?',
    affirmation: 'Ich kümmere mich um meinen Teil.',
    plain:
        'Kleine Schritte von heute haben später Folgen. Es geht nicht um Schuld, sondern um den nächsten Schritt.',
    task:
        'Such {} eine Sache, die du selbst ändern kannst, und mach davon heute zehn Minuten.',
    question: 'Welche kleine Handlung würde in drei Monaten etwas ändern?',
    keywords: [
      'geld',
      'schulden',
      'job',
      'arbeit',
      'kündig',
      'fehler',
      'schuld',
      'entscheid',
      'folgen',
      'prüfung',
      'ziel',
      'gewohnheit',
    ],
  ),
  HermeticLaw(
    number: 'VII',
    name: 'Gesetz von Tun und Empfangen',
    latin: 'Genus',
    color: Color(0xFF7E57C2),
    summary:
        'Geschlecht ist in allem; alles hat sein maskulines und feminines Prinzip.',
    explanation:
        'Das Kybalion nennt es männlich und weiblich. Gemeint sind zwei Kräfte, die jeder Mensch hat: anpacken und geschehen lassen.',
    practice:
        'Schau, welche der beiden gerade zu kurz kommt, und gib ihr heute Raum.',
    affirmation: 'Ich darf handeln, und ich darf warten.',
    plain:
        'Zum Leben gehören Tun und Geschehenlassen. Eins von beiden kommt gerade zu kurz.',
    task:
        'Tust du {} sehr viel? Dann lass heute eine Sache liegen. Wartest du eher? Dann mach einen ersten kleinen Anruf oder Schritt.',
    question: 'Was fällt dir schwerer: anpacken oder abwarten?',
    keywords: [
      'zu viel',
      'überforder',
      'allein',
      'alleine',
      'kümmer',
      'kontroll',
      'loslassen',
      'passiv',
      'nachgeb',
      'helfen',
      'verantwort',
    ],
  ),
];

HermeticLaw hermeticLawOfTheDay(DateTime day) =>
    hermeticLaws[DateTime.utc(day.year, day.month, day.day)
            .difference(DateTime.utc(2024))
            .inDays %
        hermeticLaws.length];

/// Words of [text] that begin with one of [stems].
List<String> _wordsWith(String text, List<String> stems) => [
      for (final s in stems)
        for (final m in RegExp('(?:^|[^a-zäöüß])($s[a-zäöüß]*)')
            .allMatches(text.toLowerCase()))
          m[1]!,
    ];

/// Words that speak for [law].
Set<String> hermeticHits(HermeticLaw law, String situation) =>
    _wordsWith(situation, law.keywords).toSet();

/// How much answer 0 to 3 of each question speaks for its law.
const _weights = [
  [0, 1, 2, 3],
  [0, 1, 2, 3],
  [3, 3, 2, 0],
  [3, 2, 0, 0],
  [0, 1, 2, 3],
  [0, 1, 2, 3],
  [3, 1, 1, 3],
];

/// Laws that fit the situation and the answers, best first. [answers] maps
/// the question to the chosen answer and may be incomplete.
List<HermeticLaw> matchHermeticLaws(String situation, Map<int, int> answers) {
  int words(int i) => hermeticHits(hermeticLaws[i], situation).length;
  int points(int i) {
    final w = words(i);
    final answer = answers[i];
    return (w == 0 ? 0 : (w + 2).clamp(3, 5)) +
        (answer == null ? 0 : _weights[i][answer]);
  }

  final order = [
    for (var i = 0; i < hermeticLaws.length; i++)
      if (points(i) > 0) i,
  ]..sort((a, b) {
      final byPoints = points(b).compareTo(points(a));
      if (byPoints != 0) return byPoints;
      final byWords = words(b).compareTo(words(a));
      return byWords != 0 ? byWords : a.compareTo(b);
    });
  return [for (final i in order) hermeticLaws[i]];
}

/// The part of life the situation is about.
String hermeticArea(String situation) {
  bool has(List<String> stems) => _wordsWith(situation, stems).isNotEmpty;
  if (has(const [
    'krank',
    'schmerz',
    'gesundheit',
    'arzt',
    'diagnose',
    'operation'
  ])) {
    return 'rund um deine Gesundheit';
  }
  if (has(const [
    'partner',
    'freund',
    'mann',
    'frau',
    'beziehung',
    'ehefrau',
    'ehemann',
    'meine ehe',
    'verliebt',
    'liebeskummer',
    'familie',
    'mutter',
    'vater',
    'tochter',
    'sohn',
    'kind',
    'trennung'
  ])) {
    return 'in dieser Beziehung';
  }
  if (has(const [
    'geld',
    'schulden',
    'job',
    'arbeit',
    'chef',
    'kolleg',
    'kündig',
    'miete',
    'rechnung',
    'firma'
  ])) {
    return 'bei Arbeit und Geld';
  }
  return 'in deiner Lage';
}

/// Danger for body or life: then help comes first, not a law.
bool needsRealHelp(String situation) => _wordsWith(situation, const [
      'umbring',
      'umzubring',
      'bringe mich um',
      'suizid',
      'selbstmord',
      'sterben will',
      'will sterben',
      'nicht mehr leben',
      'nicht mehr weiterleben',
      'leben beenden',
      'mir das leben nehmen',
      'mir etwas antun',
      'selbst verletz',
      'selbstverletz',
      'ritze mich',
      'gewalt',
      'schlägt mich',
      'schlägt er',
      'schlägt sie',
      'verprügel',
      'geschlagen',
      'missbrauch',
      'vergewalt',
      'bedroh',
      'stalk',
    ]).isNotEmpty;
