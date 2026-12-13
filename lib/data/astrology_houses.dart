// Haus-Deutungen fuer Equal-House-System.
// Bereich B1 -- UI-Lookup-Tabelle.

library;

class HouseInterpretation {
  final int number;
  final String name;
  final String shortMeaning;
  final String keyTopic;

  /// Old Latin name with its translation, after the verse in Firmicus Maternus.
  final String oldName;

  /// What the house tells in everyday life.
  final String text;

  /// Something to think about.
  final String question;
  const HouseInterpretation(
      this.number, this.name, this.shortMeaning, this.keyTopic,
      {required this.oldName, required this.text, required this.question});
}

/// What a house is, for the page that lists all twelve.
const astrologyHousesIntro =
    'Die Häuser teilen den Himmel im Augenblick deiner Geburt in zwölf Felder. '
    'Das erste beginnt am Osthorizont, dort, wo gerade dein Aszendent aufging. '
    'Die Zeichen zeigen in der Astrologie, wie du etwas lebst. Die Häuser '
    'zeigen, wo im Leben es sich abspielt. Die Einteilung ist rund 2000 Jahre '
    'alt, und die alten lateinischen Namen stehen schon bei Firmicus Maternus '
    'im 4. Jahrhundert. Sie ist ein Deutungsbild, keine Messung. Nimm, was dir '
    'etwas sagt.';

const astrologyHousesSource = 'https://de.wikipedia.org/wiki/Haus_(Astrologie)';

const List<HouseInterpretation> astrologyHouses = [
  HouseInterpretation(
    1,
    'Erstes Haus (Aszendent)',
    'Selbst, Erscheinung, Identität. Wie du in die Welt eintrittst.',
    'Aszendent',
    oldName: 'Vita, das Leben',
    text:
        'Hier geht es um den ersten Eindruck: wie du einen Raum betrittst, wie '
        'du dich bewegst und womit andere dich gleich verbinden. Es ist auch '
        'das Haus des Anfangs. Planeten hier sieht man dir meist an, noch bevor '
        'du etwas gesagt hast. Wer vor Sonnenaufgang geboren ist, hat oft die '
        'Sonne in diesem Haus.',
    question:
        'Was sollen Menschen spüren, wenn sie dir zum ersten Mal begegnen?',
  ),
  HouseInterpretation(
    2,
    'Zweites Haus',
    'Besitz, Werte, Ressourcen, Selbstwert. Was dir wirklich gehört.',
    'Werte',
    oldName: 'Spes, die Hoffnung',
    text:
        'Dieses Haus erzählt, was dir Sicherheit gibt: Geld, ein Zuhause voller '
        'vertrauter Dinge, dein Können. Es zeigt auch, wie leicht es dir fällt, '
        'deinen eigenen Wert zu sehen. Planeten hier färben, wie du verdienst, '
        'sparst und genießt. Ob jemand reich wird, steht darin nicht.',
    question:
        'Was würdest du behalten, wenn du nur fünf Dinge behalten dürftest?',
  ),
  HouseInterpretation(
    3,
    'Drittes Haus',
    'Kommunikation, Geschwister, kurze Reisen, Lernen.',
    'Kommunikation',
    oldName: 'Fratres, die Geschwister. Auch Dea, das Haus der Göttin',
    text: 'Das ist die Welt vor deiner Haustür: Geschwister, Nachbarn, Schule, '
        'tägliche Wege und all die kleinen Gespräche. Es geht darum, wie du '
        'denkst, fragst und erzählst. Planeten hier zeigen, ob du eher '
        'schnell und viel redest oder lange zuhörst, bevor du etwas sagst.',
    question: 'Mit wem würdest du gern wieder einmal in Ruhe reden?',
  ),
  HouseInterpretation(
    4,
    'Viertes Haus (IC)',
    'Heim, Familie, Wurzeln, innere Basis. Wo du dich geborgen fühlst.',
    'Wurzeln',
    oldName: 'Parentes, die Eltern',
    text:
        'Hier liegt der tiefste Punkt des Himmels, wie das Fundament unter einem '
        'Haus. Es geht um Herkunft, Eltern, Vorfahren und um den Ort, an dem du '
        'die Tür hinter dir zumachst. Planeten hier erzählen, was du von '
        'zu Hause mitbekommen hast und was du für dein eigenes Zuhause brauchst.',
    question: 'Was aus deiner Familie willst du weitergeben und was nicht?',
  ),
  HouseInterpretation(
    5,
    'Fünftes Haus',
    'Kreativität, Romantik, Kinder, Spielfreude. Wo du dich ausdrückst.',
    'Kreativität',
    oldName: 'Filii, die Kinder',
    text:
        'In diesem Haus wird gespielt. Es steht für alles, was aus dir kommt und '
        'Freude macht: Kinder, Verliebtheit, Musik, Feste, ein selbst gebauter '
        'Tisch. Es geht nicht um Leistung, sondern um das Leuchten dabei. '
        'Planeten hier zeigen, wobei du die Zeit vergisst.',
    question: 'Was hast du als Kind stundenlang gemacht?',
  ),
  HouseInterpretation(
    6,
    'Sechstes Haus',
    'Gesundheit, Alltag, Dienst, Arbeit, Routinen.',
    'Alltag',
    oldName: 'Valetudo, das Befinden',
    text:
        'Hier steht der ganz normale Tag: Aufstehen, Arbeiten, Essen, Aufräumen, '
        'Schlafen. Es zeigt, wie du dich um Aufgaben kümmerst und um deinen '
        'Körper. Planeten hier erzählen von deinem Rhythmus. Über Krankheiten '
        'sagt ein Horoskop nichts aus. Wenn dir etwas fehlt, geh bitte zum Arzt.',
    question: 'Welche kleine Gewohnheit tut dir wirklich gut?',
  ),
  HouseInterpretation(
    7,
    'Siebtes Haus (Deszendent)',
    'Partnerschaften, Ehe, offene Feinde. Spiegel des Selbst.',
    'Partnerschaft',
    oldName: 'Coniunx, der Ehepartner',
    text:
        'Gegenüber vom Ich liegt das Du. Dieses Haus steht für Liebe, Ehe, enge '
        'Zusammenarbeit und auch für Streit, der offen ausgetragen wird. Oft '
        'ziehen uns Menschen an, die etwas leben, das wir uns selbst nicht '
        'zutrauen. Planeten hier zeigen, was du beim anderen suchst.',
    question: 'Was bewunderst du an den Menschen, die du liebst?',
  ),
  HouseInterpretation(
    8,
    'Achtes Haus',
    'Transformation, geteilte Ressourcen, Tod/Wiedergeburt, Okkultismus.',
    'Transformation',
    oldName: 'Mors, der Tod',
    text:
        'Früher las man hier vom Tod und vom Erbe. Heute deutet man es als das '
        'Haus der großen Wandlungen: Abschied, tiefe Nähe, gemeinsames Geld, '
        'Geheimnisse und Krisen, aus denen man anders herauskommt. Niemand '
        'kann aus einem Horoskop ablesen, wann ein Mensch stirbt.',
    question: 'Welche schwere Zeit hat dich stärker gemacht?',
  ),
  HouseInterpretation(
    9,
    'Neuntes Haus',
    'Philosophie, Fernreisen, höhere Bildung, Spiritualität.',
    'Sinn',
    oldName: 'Deus, das Haus Gottes',
    text:
        'Das dritte Haus kennt die Nachbarschaft, das neunte will in die Ferne. '
        'Es geht um Reisen, Studium, Glauben, Recht und um die Frage, wofür '
        'das alles gut ist. Planeten hier zeigen, was deinen Blick weitet und '
        'woran du glaubst, auch wenn du es nicht beweisen kannst.',
    question: 'Welche Reise oder welches Buch hat deine Sicht verändert?',
  ),
  HouseInterpretation(
    10,
    'Zehntes Haus (MC)',
    'Karriere, Berufung, öffentliches Ansehen. Was du der Welt zeigst.',
    'Berufung',
    oldName: 'Medium Caelum, die Himmelsmitte',
    text:
        'Das ist der höchste Punkt im Horoskop, von allen Seiten zu sehen. Hier '
        'steht, wofür man dich kennt: Beruf, Verantwortung, ein Amt, ein Lebenswerk. '
        'Es muss keine Karriere sein. Auch wer eine Familie trägt oder einen '
        'Verein zusammenhält, lebt dieses Haus. Wer mittags geboren ist, hat '
        'die Sonne oft in seiner Nähe.',
    question: 'Wofür möchtest du in Erinnerung bleiben?',
  ),
  HouseInterpretation(
    11,
    'Elftes Haus',
    'Freundschaften, Gruppen, Zukunftsvisionen, Hoffnungen.',
    'Vision',
    oldName: 'Bonus Daemon, der gute Geist',
    text:
        'Hier sitzen die Freunde mit am Tisch. Es geht um Gruppen, gemeinsame '
        'Ziele und um Ideen, die größer sind als du allein. In der Antike galt '
        'es als eines der glücklichsten Häuser. Planeten hier zeigen, welche '
        'Rolle du in einer Gemeinschaft übernimmst.',
    question: 'In welcher Runde kannst du ganz du selbst sein?',
  ),
  HouseInterpretation(
    12,
    'Zwölftes Haus',
    'Unterbewusstsein, Rückzug, Karma, verborgene Feinde, Spiritualität.',
    'Unterbewusstes',
    oldName: 'Malus Daemon, der böse Geist',
    text:
        'Der alte Name klingt hart, weil dieses Feld nah am Horizont schlecht zu '
        'sehen ist. Es steht für alles, was im Stillen geschieht: Träume, '
        'Gebet, Alleinsein, Sorgen, über die man nicht spricht, und Hilfe, die '
        'niemand bemerkt. Planeten hier brauchen Ruhe, dann werden sie zu einer '
        'verborgenen Kraft.',
    question: 'Wohin ziehst du dich zurück, wenn dir alles zu viel wird?',
  ),
];

HouseInterpretation? houseFor(int n) {
  if (n < 1 || n > 12) return null;
  return astrologyHouses[n - 1];
}
