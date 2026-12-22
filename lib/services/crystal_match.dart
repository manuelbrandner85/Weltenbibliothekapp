// Which stones fit a goal. Everything comes from the texts in crystalLibrary.

import '../data/crystal_library.dart';

const List<CrystalEntry> crystals = crystalLibrary;

class CrystalGoal {
  const CrystalGoal(
      this.name, this.emoji, this.hint, this.words, this.step, this.question);

  final String name;
  final String emoji;
  final String hint;

  /// Words in the intentions of a stone; the first one counts most.
  final List<String> words;

  /// Small action for today that also works without a stone.
  final String step;
  final String question;
}

const crystalGoals = [
  CrystalGoal(
    'Beruhigung',
    '🌊',
    'Stress, Schlaf, Geduld',
    ['beruhigung', 'stress', 'schlaf', 'geduld', 'sanftheit', 'friede'],
    'Nimm den Stein in die Hand und atme zehnmal langsam aus. Ein glatter Kiesel geht auch.',
    'Was hat dich heute unruhig gemacht?',
  ),
  CrystalGoal(
    'Mut',
    '🔥',
    'Vor Auftritten, neuen Schritten',
    ['mut', 'selbstvertrauen', 'selbstbehauptung', 'motivation', 'antrieb'],
    'Steck den Stein ein und erledige heute eine Sache, vor der du dich drückst. Der erste kleine Schritt reicht.',
    'Wovor hast du Respekt, obwohl du es eigentlich willst?',
  ),
  CrystalGoal(
    'Liebe',
    '💗',
    'Selbstliebe, Beziehung, Versöhnung',
    ['liebe', 'versöhnung', 'beziehung', 'herz', 'verzeihen', 'mitgefühl'],
    'Leg den Stein an deinen Lieblingsplatz und sag heute einem Menschen etwas Freundliches. Das darfst auch du sein.',
    'Wem möchtest du wieder näherkommen?',
  ),
  CrystalGoal(
    'Schutz',
    '🛡️',
    'Bei Stress, Streit, zu viel Trubel',
    ['schutz', 'aura'],
    'Trag den Stein bei dir und sag heute einmal freundlich Nein, wenn dir etwas zu viel wird.',
    'Wo brauchst du gerade eine klare Grenze?',
  ),
  CrystalGoal(
    'Erdung',
    '🌳',
    'Bodenständigkeit, Ruhe im Sturm',
    ['erdung', 'stabilität', 'standhaftigkeit', 'heimat', 'balance', 'erde'],
    'Stell dich mit dem Stein in der Hand fest auf beide Füße und spür eine Minute lang den Boden.',
    'Was gibt dir im Alltag Halt?',
  ),
  CrystalGoal(
    'Klarheit',
    '💎',
    'Entscheidungen, klares Denken',
    ['klarheit', 'wahrheit', 'entscheidung', 'weisheit', 'bewusstheit'],
    'Leg den Stein vor dich und schreib eine offene Frage in einem einzigen Satz auf.',
    'Welche Antwort kennst du eigentlich schon?',
  ),
  CrystalGoal(
    'Wohlstand',
    '💰',
    'Geld, Erfolg, gute Gelegenheiten',
    ['wohlstand', 'erfolg', 'manifestation', 'glück', 'großzügigkeit'],
    'Leg den Stein auf deine Unterlagen und kümmere dich zehn Minuten um eine Geldsache, die liegen geblieben ist.',
    'Was bedeutet genug für dich?',
  ),
  CrystalGoal(
    'Kreativität',
    '🎨',
    'Bei Blockaden, vor neuen Ideen',
    ['kreativität', 'inspiration', 'ausdruck', 'visionen'],
    'Stell den Stein vor dich und male oder schreib fünf Minuten drauflos, ohne etwas zu verbessern.',
    'Was würdest du machen, wenn es niemand bewertet?',
  ),
  CrystalGoal(
    'Heilung',
    '🌿',
    'Kummer, Trost, gut zu dir sein',
    ['heilung', 'selbstvergebung', 'hoffnung', 'inneres', 'freude'],
    'Halt den Stein in der Hand und tu heute eine Sache, die dir guttut: ein Bad, frische Luft oder früh schlafen.',
    'Was würdest du einem Freund raten, dem es so geht wie dir?',
  ),
  CrystalGoal(
    'Konzentration',
    '📚',
    'Lernen, Prüfungen, Büro',
    [
      'konzentration',
      'lernen',
      'lernerfolg',
      'prüfungen',
      'logisches',
      'disziplin'
    ],
    'Leg den Stein auf den Tisch und das Handy in ein anderes Zimmer. Arbeite 20 Minuten an einer Sache.',
    'Was lenkt dich am meisten ab?',
  ),
  CrystalGoal(
    'Spiritualität',
    '✨',
    'Meditation, Stille, Intuition',
    ['spirit', 'meditation', 'intuition', 'schwingung', 'engel'],
    'Setz dich mit dem Stein fünf Minuten still hin und achte auf den ersten Gedanken, der bleibt.',
    'Wann hast du zuletzt auf dein Bauchgefühl gehört?',
  ),
  CrystalGoal(
    'Loslassen',
    '🍂',
    'Trauer, Trennung, alte Muster',
    [
      'loslassen',
      'trauer',
      'neuanfang',
      'transformation',
      'wandlung',
      'erneuerung'
    ],
    'Schreib auf einen Zettel, was vorbei sein darf. Leg den Stein eine Nacht darauf und wirf den Zettel morgen weg.',
    'Was hältst du fest, obwohl es dich schwer macht?',
  ),
];

/// What the stone stands for, most important first.
List<String> crystalTraits(CrystalEntry c) => c.intentions;

final _gap = RegExp(r'[^a-zäöüß]+');

bool _has(String label, String word) {
  final l = label.toLowerCase();
  // "Mut" must not match "Mutter".
  return word.length > 3 ? l.contains(word) : l.split(_gap).contains(word);
}

/// Intentions of [c] that fit [goal].
List<String> crystalReasons(CrystalEntry c, CrystalGoal goal) {
  List<String> fitting(List<String> labels) => [
        for (final l in labels)
          if (goal.words.any((w) => _has(l, w))) l,
      ];
  final own = fitting(c.intentions);
  return own.isEmpty ? fitting(c.tags) : own;
}

int _points(CrystalEntry c, CrystalGoal goal) {
  var points = 0;
  for (final r in crystalReasons(c, goal)) {
    points += _has(r, goal.words.first) ? 3 : 1;
  }
  return points;
}

/// The goal that [c] fits best, or null.
CrystalGoal? crystalGoalOf(CrystalEntry c) {
  CrystalGoal? best;
  for (final g in crystalGoals) {
    if (_points(c, g) > (best == null ? 0 : _points(c, best))) best = g;
  }
  return best;
}

/// Same order all day, another one tomorrow.
int _mix(String s) => s.codeUnits.fold(7, (h, u) => (h * 31 + u) % 1000003);

/// Best first. Among equals by [seed] if given, else in alphabetical order,
/// so the list stays the same every day.
List<CrystalEntry> _ranked(Map<CrystalEntry, int> points, [String? seed]) =>
    points.keys.toList()
      ..sort((a, b) {
        final byPoints = points[b]!.compareTo(points[a]!);
        if (byPoints != 0) return byPoints;
        if (seed == null) return a.name.compareTo(b.name);
        return _mix('$seed${a.name}').compareTo(_mix('$seed${b.name}'));
      });

/// How well [c] fits: points of the goal, 3 more for the chakra, 2 more for
/// the element. 0 means it does not fit.
int crystalFitPoints(CrystalEntry c, CrystalGoal goal,
    {String? chakra, String? element}) {
  final p = _points(c, goal);
  if (p <= 0) return 0;
  return p +
      (chakra != null && c.chakra == chakra ? 3 : 0) +
      (element != null && c.element == element ? 2 : 0);
}

/// Stones for [goal], best first. Stones that do not fit are left out.
/// Equal stones stand in alphabetical order: the list does not change from
/// one day to the next. [day] is no longer used and stays for old callers.
List<CrystalEntry> rankCrystals(
  CrystalGoal goal, {
  String? chakra,
  String? element,
  Iterable<CrystalEntry>? from,
  DateTime? day,
}) =>
    _ranked({
      for (final c in from ?? crystals)
        if (crystalFitPoints(c, goal, chakra: chakra, element: element) > 0)
          c: crystalFitPoints(c, goal, chakra: chakra, element: element),
    });

/// Second stones for [stone] and [goal], best first.
List<CrystalEntry> crystalPartners(CrystalEntry stone, CrystalGoal goal) =>
    _ranked({
      for (final c in crystals)
        if (c.name != stone.name && _points(c, goal) > 0)
          c: _points(c, goal) +
              (c.element != null && c.element == stone.element ? 1 : 0),
    }, stone.name);

/// Other names. Stones that stood twice in the collection lead to the one that
/// stayed, so saved stones are kept.
const _aliases = {
  'quarz': 'Bergkristall',
  'quartz': 'Bergkristall',
  'blutstein': 'Hämatit',
  'lapis': 'Lapis Lazuli',
  'tigers eye': 'Tigerauge',
  'roter jaspis': 'Jaspis (Roter)',
  'ozeanjaspis': 'Jaspis (Ozean)',
  'honigcalcit': 'Calcit (Honig)',
  'kyanit': 'Kyanit (Blauer)',
  'carneol': 'Karneol',
  'sternaragonit': 'Aragonit',
  'drachenstein': 'Septarie',
  'nephrit': 'Jade',
  'jadeit': 'Jade',
  'disthen': 'Kyanit (Blauer)',
};

List<String> _words(String s) => s
    .toLowerCase()
    .replaceAll('ä', 'ae')
    .replaceAll('ö', 'oe')
    .replaceAll('ü', 'ue')
    .replaceAll('ß', 'ss')
    .split(RegExp('[^a-z]+'))
  ..removeWhere((w) => w.isEmpty);

final Map<String, CrystalEntry> _byName = () {
  final map = <String, CrystalEntry>{};
  for (final c in crystals) {
    map[_words(c.name).join()] = c;
    map.putIfAbsent(_words(c.nameEn).join(), () => c);
  }
  // "Achroit (Weißer Turmalin)" is also found by either half.
  for (final c in crystals) {
    for (final part in c.name.split('(')) {
      final key = _words(part).join();
      if (key.length > 6) map.putIfAbsent(key, () => c);
    }
  }
  _aliases.forEach((alias, name) {
    map.putIfAbsent(
        _words(alias).join(), () => crystals.firstWhere((c) => c.name == name));
  });
  return map;
}();

final _ending = RegExp(r'(kristall|stein|druse|spitze|stufe)$');

/// The stone that [text] names, in any spelling, or null.
CrystalEntry? findCrystal(String text) {
  final words = _words(text);
  // The longest name wins: "Schwarzer Turmalin" before "Turmalin".
  for (var n = words.length < 4 ? words.length : 4; n > 0; n--) {
    for (var i = 0; i + n <= words.length; i++) {
      final name = words.sublist(i, i + n).join();
      final hit = _byName[name] ?? _byName[name.replaceFirst(_ending, '')];
      if (hit != null) return hit;
    }
  }
  return null;
}
