// Signs that fit a theme, and how to draw them with one finger.

class SymbolTheme {
  const SymbolTheme(
      this.name, this.signs, this.sentence, this.step, this.question);

  final String name;
  final List<String> signs;

  /// Said silently while breathing.
  final String sentence;
  final String step;
  final String question;
}

const symbolThemes = [
  SymbolTheme(
    'Ruhe',
    ['Lotus', 'Om', 'Triskele'],
    'Ich darf still sein.',
    'Mal das Zeichen auf einen Zettel und leg ihn neben dein Bett. Schau es vor dem Schlafen kurz an.',
    'Wo findest du am leichtesten Ruhe?',
  ),
  SymbolTheme(
    'Schutz',
    ['Hamsa', 'Auge des Horus', 'Mjölnir'],
    'Ich passe gut auf mich auf.',
    'Mal das Zeichen klein auf einen Zettel und steck ihn ein. Er erinnert dich daran, heute auf dich zu achten.',
    'Bei wem fühlst du dich sicher?',
  ),
  SymbolTheme(
    'Neuanfang',
    ['Skarabäus', 'Ankh'],
    'Ich darf neu beginnen.',
    'Schreib unter das Zeichen einen Satz: Ab heute mache ich etwas anders. Und was genau?',
    'Was möchtest du hinter dir lassen?',
  ),
  SymbolTheme(
    'Mut',
    ['Trishula', 'Tonatiuh-Scheibe'],
    'Ich traue mich einen Schritt.',
    'Mal das Zeichen mit dem Finger in deine Handfläche, bevor du heute etwas Schwieriges angehst.',
    'Was würdest du tun, wenn du sicher wärst, dass es gut geht?',
  ),
  SymbolTheme(
    'Liebe',
    ['Endloser Knoten', 'Baum des Lebens'],
    'Ich bin verbunden.',
    'Mal das Zeichen auf eine Karte und schenk sie jemandem, den du magst.',
    'Wem möchtest du heute Danke sagen?',
  ),
  SymbolTheme(
    'Klarheit',
    ['Vegvísir', 'Awen', 'Dharma-Rad'],
    'Ich sehe den nächsten Schritt.',
    'Schreib deine offene Frage unter das Zeichen. Lies sie heute Abend noch einmal.',
    'Was ist der nächste kleine Schritt?',
  ),
  SymbolTheme(
    'Halt',
    ['Djed-Pfeiler', 'Yggdrasil'],
    'Ich stehe fest.',
    'Stell dich einen Moment fest auf beide Füße und denk dabei an das Zeichen.',
    'Was trägt dich, wenn es schwer wird?',
  ),
];

const symbolDrawing = {
  'Lotus':
      'Ein spitzes Blatt in die Mitte, dann links und rechts je zwei Blätter dazu.',
  'Om':
      'Eine große Drei, rechts daran ein Schwung, oben ein kleiner Bogen mit einem Punkt.',
  'Triskele': 'Drei Spiralen, die alle in der Mitte beginnen.',
  'Hamsa':
      'Eine offene Hand mit drei Fingern in der Mitte und je einem Daumen außen. In die Handfläche ein Auge.',
  'Auge des Horus':
      'Ein Auge mit Braue, darunter ein Strich nach unten und eine Linie, die sich einrollt.',
  'Mjölnir': 'Ein kurzer Stiel, daran ein breiter Hammerkopf nach unten.',
  'Skarabäus':
      'Ein ovaler Käfer, ein Strich für die Flügel, sechs Beine, darüber die Sonne als Kreis.',
  'Ankh':
      'Ein Kreuz, und oben statt des Balkens eine Schlaufe wie ein Tropfen.',
  'Trishula': 'Ein langer Stab, oben drei Spitzen. Die äußeren sind gebogen.',
  'Tonatiuh-Scheibe':
      'Ein Kreis, ein größerer Kreis darum, dann Strahlen nach allen Seiten.',
  'Endloser Knoten':
      'Ein Band, das sich immer wieder kreuzt und dort ankommt, wo es begonnen hat.',
  'Baum des Lebens':
      'Zehn Kreise: drei links, drei rechts, vier in der Mitte. Verbinde sie mit Linien.',
  'Vegvísir':
      'Vier Linien, die sich in der Mitte kreuzen. An jedes der acht Enden ein paar kleine Querstriche.',
  'Awen':
      'Drei Strahlen, die oben eng beieinander sind und nach unten auseinandergehen.',
  'Dharma-Rad':
      'Ein Kreis mit acht Speichen und einem kleinen Kreis in der Mitte.',
  'Djed-Pfeiler':
      'Ein senkrechter Pfeiler, oben vier kurze Querbalken übereinander.',
  'Yggdrasil': 'Ein Stamm, oben weite Äste, unten ebenso weite Wurzeln.',
};
