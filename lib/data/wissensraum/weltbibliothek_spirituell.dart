// Weltenbibliothek 7.0, item 37 "Spirituelle Weltbibliothek": the sacred
// and wisdom texts of the world's traditions, each with a short respectful
// introduction.
//
// Every work points to a real, free copy:
//   buch   a book of the app's own library (lib/data/buecher/buch_katalog.dart)
//   alt    an old text shipped with the app (lib/data/ursprung/alte_texte.dart)
//   nr     a public-domain e-book on Project Gutenberg (numbers checked on
//          gutenberg.org on 19.12.2026; most of these translations are
//          English, which the page says)
//   url    another free edition (Wikisource)
// Nothing is copied into this file twice: the app's own texts are linked.

class HeiligesWerk {
  const HeiligesWerk({
    required this.titel,
    required this.text,
    this.buch,
    this.alt,
    this.nr,
    this.url,
    this.sprache = 'Deutsch',
  });

  final String titel;

  /// One or two sentences of context.
  final String text;
  final String? buch;
  final String? alt;
  final int? nr;
  final String? url;
  final String sprache;

  /// Link of a Gutenberg e-book.
  String? get gutenbergSeite =>
      nr == null ? null : 'https://www.gutenberg.org/ebooks/$nr';
  String? get gutenbergLesen =>
      nr == null ? null : 'https://www.gutenberg.org/ebooks/$nr.html.images';
}

class Tradition {
  const Tradition({
    required this.id,
    required this.name,
    required this.welt,
    required this.wo,
    required this.einfuehrung,
    required this.achtung,
    required this.werke,
    required this.suche,
  });

  final String id;
  final String name;

  /// World of the app where it belongs.
  final String welt;
  final String wo;
  final String einfuehrung;

  /// What to keep in mind when reading, out of respect for believers.
  final String achtung;
  final List<HeiligesWerk> werke;

  /// English search on Project Gutenberg for more.
  final String suche;
}

const spirituelleTraditionen = <Tradition>[
  Tradition(
    id: 'hinduismus',
    name: 'Hinduismus',
    welt: 'energie',
    wo: 'Indien, seit etwa 1500 v. Chr.',
    einfuehrung: 'Keine Religion mit einem Gründer, sondern viele Wege mit '
        'gemeinsamen Schriften: die Veden, die Upanishaden über das Selbst '
        'und das All-Eine, die großen Epen und die Lehre des Yoga.',
    achtung: 'Die Veden wurden über Jahrhunderte mündlich weitergegeben und '
        'gelten vielen Gläubigen als gehört, nicht als geschrieben.',
    suche: 'Upanishad',
    werke: [
      HeiligesWerk(
        titel: 'Rigveda: Lied der Schöpfung',
        text: 'Eines der ältesten Lieder der Menschheit fragt, woher die Welt '
            'kommt, und lässt die Antwort offen.',
        alt: 'nasadiya',
      ),
      HeiligesWerk(
        titel: 'Rigveda: An das Feuer',
        text: 'Der erste Hymnus des Rigveda, an Agni, den Gott des Feuers.',
        alt: 'agni',
      ),
      HeiligesWerk(
        titel: 'Bhagavad Gita',
        text: 'Das Gespräch zwischen Krishna und dem Krieger Arjuna über '
            'Pflicht, Handeln und Hingabe, ein Teil des Mahabharata.',
        buch: 'bhagavadgita',
      ),
      HeiligesWerk(
        titel: 'Die Upanishaden',
        text: 'Lehrgespräche über Atman, das Selbst, und Brahman, das '
            'Ganze.',
        nr: 3283,
        sprache: 'Englisch',
      ),
      HeiligesWerk(
        titel: 'Mahabharata, Band 1',
        text: 'Das längste Epos der Welt, in der vollständigen Übersetzung '
            'von Kisari Mohan Ganguli.',
        nr: 15474,
        sprache: 'Englisch',
      ),
      HeiligesWerk(
        titel: 'Die Yoga-Sutras des Patanjali',
        text: 'Kurze Leitsätze über den Weg der Sammlung, Grundlage des '
            'klassischen Yoga.',
        nr: 2526,
        sprache: 'Englisch',
      ),
    ],
  ),
  Tradition(
    id: 'buddhismus',
    name: 'Buddhismus',
    welt: 'energie',
    wo: 'Nordindien, 5. Jahrhundert v. Chr.',
    einfuehrung: 'Siddhartha Gautama, der Buddha, lehrte einen Weg aus dem '
        'Leiden: Achtsamkeit, Mitgefühl und Einsicht. Seine Reden wurden '
        'zuerst mündlich überliefert und später im Pali-Kanon aufgeschrieben.',
    achtung: 'Für Buddhisten ist die Lehre zum Üben gedacht, nicht nur zum '
        'Lesen.',
    suche: 'Buddha',
    werke: [
      HeiligesWerk(
        titel: 'Die Reden Gotamo Buddhos, Band 1 bis 3',
        text: 'Die Mittlere Sammlung des Pali-Kanons, übersetzt von Karl '
            'Eugen Neumann.',
        buch: 'buddha_1',
      ),
      HeiligesWerk(
        titel: 'Dhammapada',
        text: 'Die bekanntesten Verse des Buddha, übersetzt von Friedrich '
            'Max Müller.',
        nr: 2017,
        sprache: 'Englisch',
      ),
      HeiligesWerk(
        titel: "The Buddha's Path of Virtue",
        text: 'Eine zweite Übersetzung des Dhammapada von F. L. Woodward, '
            'zum Vergleichen.',
        nr: 35185,
        sprache: 'Englisch',
      ),
    ],
  ),
  Tradition(
    id: 'china',
    name: 'Taoismus und Konfuzianismus',
    welt: 'energie',
    wo: 'China, seit dem 6. Jahrhundert v. Chr.',
    einfuehrung: 'Der Taoismus sucht den Einklang mit dem Tao, dem Weg der '
        'Natur. Konfuzius lehrte Menschlichkeit, Anstand und Pflichten in '
        'Familie und Staat. Beide prägen China bis heute.',
    achtung: 'Viele Sätze sind bewusst mehrdeutig; jede Übersetzung ist '
        'schon eine Deutung.',
    suche: 'Tao',
    werke: [
      HeiligesWerk(
        titel: 'I Ging, das Buch der Wandlungen',
        text: 'Das alte Orakel- und Weisheitsbuch, übersetzt von Richard '
            'Wilhelm.',
        buch: 'i_ging',
      ),
      HeiligesWerk(
        titel: 'Tao Te King',
        text: 'Die 81 kurzen Kapitel, die Laozi zugeschrieben werden, '
            'übersetzt von James Legge.',
        nr: 216,
        sprache: 'Englisch',
      ),
      HeiligesWerk(
        titel: 'Zhuangzi',
        text: 'Gleichnisse und Gespräche des taoistischen Denkers Zhuangzi.',
        nr: 59709,
        sprache: 'Englisch',
      ),
      HeiligesWerk(
        titel: 'Die Gespräche des Konfuzius',
        text: 'Aussprüche des Konfuzius, von seinen Schülern gesammelt.',
        nr: 3330,
        sprache: 'Englisch',
      ),
    ],
  ),
  Tradition(
    id: 'judentum',
    name: 'Judentum',
    welt: 'ursprung',
    wo: 'Israel und Juda, Texte seit etwa 1000 v. Chr.',
    einfuehrung: 'Im Mittelpunkt steht die Tora, die fünf Bücher Mose. Dazu '
        'kommen Propheten und Schriften, zusammen der Tanach, und die '
        'Auslegungen der Rabbiner im Talmud.',
    achtung: 'Der Tanach ist die heilige Schrift der Juden; das Christentum '
        'liest dieselben Bücher als Altes Testament, oft anders gedeutet.',
    suche: 'Talmud',
    werke: [
      HeiligesWerk(
        titel: 'Im Anfang',
        text: 'Der Anfang der Tora, auf Hebräisch und Deutsch.',
        alt: 'bereschit',
      ),
      HeiligesWerk(
        titel: 'Höre, Israel',
        text: 'Das Schma Jisrael, das zentrale Gebet des Judentums.',
        alt: 'schma',
      ),
      HeiligesWerk(
        titel: 'Psalm 23 und Kohelet',
        text: 'Der Herr ist mein Hirte, und: Alles hat seine Zeit.',
        alt: 'psalm23',
      ),
      HeiligesWerk(
        titel: 'Aus Talmud, Midrasch und Kabbala',
        text: 'Eine Auswahl rabbinischer Auslegungen und Erzählungen.',
        nr: 14368,
        sprache: 'Englisch',
      ),
    ],
  ),
  Tradition(
    id: 'christentum',
    name: 'Christentum',
    welt: 'ursprung',
    wo: 'Palästina und Mittelmeer, seit dem 1. Jahrhundert',
    einfuehrung: 'Christen glauben, dass Jesus von Nazaret der Sohn Gottes '
        'ist. Ihre Bibel verbindet das Alte Testament mit dem Neuen: den '
        'vier Evangelien, den Briefen der Apostel und der Offenbarung.',
    achtung: 'Katholische, orthodoxe und evangelische Kirchen zählen nicht '
        'ganz dieselben Bücher zur Bibel.',
    suche: 'Christian mysticism',
    werke: [
      HeiligesWerk(
        titel: 'Die Bibel nach Martin Luther',
        text: 'Die ganze Bibel in der Übersetzung Luthers, frei auf '
            'Wikisource.',
        url: 'https://de.wikisource.org/wiki/Bibel',
      ),
      HeiligesWerk(
        titel: 'Die Nachfolge Christi',
        text: 'Das Andachtsbuch des Thomas von Kempen aus dem 15. Jahrhundert, '
            'nach der Bibel eines der meistgelesenen christlichen Bücher.',
        nr: 1653,
        sprache: 'Englisch',
      ),
    ],
  ),
  Tradition(
    id: 'islam',
    name: 'Islam',
    welt: 'ursprung',
    wo: 'Arabien, seit dem 7. Jahrhundert',
    einfuehrung: 'Muslime glauben, dass Gott dem Propheten Mohammed den '
        'Koran offenbart hat. Er ist in 114 Suren geordnet und für Muslime '
        'das wörtliche Wort Gottes.',
    achtung: 'Als Koran gilt nur der arabische Text. Jede Übersetzung ist '
        'nach muslimischem Verständnis eine Deutung seiner Bedeutung.',
    suche: 'Koran',
    werke: [
      HeiligesWerk(
        titel: 'Der Koran',
        text: 'Eine vollständige englische Übersetzung.',
        nr: 2800,
        sprache: 'Englisch',
      ),
      HeiligesWerk(
        titel: 'Drei Übersetzungen nebeneinander',
        text: 'Die Übersetzungen von Yusuf Ali, Pickthall und Shakir Vers '
            'für Vers nebeneinander, gut zum Vergleichen.',
        nr: 16955,
        sprache: 'Englisch',
      ),
    ],
  ),
  Tradition(
    id: 'sufismus',
    name: 'Sufismus',
    welt: 'energie',
    wo: 'Islamische Welt, seit dem 8. Jahrhundert',
    einfuehrung: 'Die Mystik des Islam sucht die Nähe zu Gott in Liebe, '
        'Gebet und Gedicht. Ihr berühmtester Dichter ist Rumi aus dem '
        '13. Jahrhundert.',
    achtung: 'Sufis verstehen sich als Muslime; ihre Dichtung lebt aus dem '
        'Koran.',
    suche: 'Rumi',
    werke: [
      HeiligesWerk(
        titel: 'Das Masnavi',
        text: 'Rumis großes Lehrgedicht, erstes Buch, übersetzt von James '
            'Redhouse.',
        nr: 61724,
        sprache: 'Englisch',
      ),
      HeiligesWerk(
        titel: 'Persische Mystiker: Rumi',
        text: 'Ausgewählte Gedichte Rumis mit Einführung.',
        nr: 45159,
        sprache: 'Englisch',
      ),
    ],
  ),
  Tradition(
    id: 'persien',
    name: 'Zarathustra',
    welt: 'ursprung',
    wo: 'Iran, vermutlich zwischen 1500 und 500 v. Chr.',
    einfuehrung: 'Zarathustra lehrte den Kampf von Gut und Böse und die '
        'Verehrung Ahura Mazdas. Die heiligen Texte heißen Avesta; die '
        'Religion lebt bis heute bei den Parsen fort.',
    achtung: 'Wann Zarathustra lebte, ist in der Forschung umstritten.',
    suche: 'Avesta',
    werke: [
      HeiligesWerk(
        titel: 'Avesta: Wer machte den Sternen ihre Bahn?',
        text: 'Aus den Gathas, den Liedern, die Zarathustra selbst '
            'zugeschrieben werden.',
        alt: 'avesta',
      ),
    ],
  ),
  Tradition(
    id: 'aegypten',
    name: 'Altes Ägypten',
    welt: 'ursprung',
    wo: 'Niltal, 3000 bis 30 v. Chr.',
    einfuehrung: 'Die Ägypter schrieben Sprüche für das Leben nach dem Tod in '
        'Pyramiden, auf Särge und auf Papyrus. Daraus entstand das '
        'Totenbuch.',
    achtung: 'Die Religion hat keine Gläubigen mehr; ihre Texte kennen wir '
        'nur aus Gräbern und Tempeln.',
    suche: 'Egyptian religion',
    werke: [
      HeiligesWerk(
        titel: 'Totenbuch: Ich habe nicht weinen gemacht',
        text: 'Das Bekenntnis vor dem Totengericht, Kapitel 125.',
        alt: 'totenbuch',
      ),
      HeiligesWerk(
        titel: 'Das ägyptische Totenbuch',
        text: 'Eine vollständige Übersetzung der Sprüche.',
        nr: 69566,
        sprache: 'Englisch',
      ),
    ],
  ),
  Tradition(
    id: 'mesopotamien',
    name: 'Mesopotamien',
    welt: 'ursprung',
    wo: 'Sumer und Babylon, 3000 bis 500 v. Chr.',
    einfuehrung: 'Auf Tontafeln in Keilschrift stehen die ältesten Mythen '
        'der Welt: die Schöpfung aus dem Chaos, die Sintflut und Gilgamesch, '
        'der die Unsterblichkeit sucht.',
    achtung: 'Viele Tafeln sind zerbrochen; Lücken im Text sind echte '
        'Lücken, keine Kürzungen.',
    suche: 'Babylonian',
    werke: [
      HeiligesWerk(
        titel: 'Enuma Elisch: Als droben der Himmel',
        text: 'Das babylonische Schöpfungslied.',
        alt: 'enuma',
      ),
      HeiligesWerk(
        titel: 'Gilgamesch: Die Taube und der Rabe',
        text: 'Die Sintflut aus der elften Tafel des Gilgamesch-Epos.',
        alt: 'sintflut',
      ),
      HeiligesWerk(
        titel: 'Eine altbabylonische Fassung des Gilgamesch',
        text: 'Übersetzt von Morris Jastrow und Albert Clay, 1920.',
        nr: 11000,
        sprache: 'Englisch',
      ),
    ],
  ),
  Tradition(
    id: 'nordisch',
    name: 'Nordische Götterwelt',
    welt: 'ursprung',
    wo: 'Skandinavien und Island, aufgeschrieben im 13. Jahrhundert',
    einfuehrung: 'Odin, Thor, Freya und der Weltenbaum Yggdrasil: Die '
        'Mythen der Wikingerzeit kennen wir vor allem aus den beiden Edden, '
        'die Isländer nach der Christianisierung aufschrieben.',
    achtung: 'Heute berufen sich auch Gruppen auf diese Götter, die damit '
        'nichts Religiöses meinen; die Texte selbst sind alte Dichtung.',
    suche: 'Edda',
    werke: [
      HeiligesWerk(
        titel: 'Die Edda',
        text: 'Lieder und Erzählungen der Götter und Helden, übersetzt von '
            'Karl Simrock.',
        buch: 'edda_simrock',
      ),
      HeiligesWerk(
        titel: 'Völuspa: Der Seherin Ausspruch',
        text: 'Der Anfang und das Ende der Welt in einem Gedicht.',
        alt: 'voluspa',
      ),
      HeiligesWerk(
        titel: 'Die jüngere Edda',
        text: 'Snorri Sturlusons Lehrbuch der Mythen.',
        nr: 18947,
        sprache: 'Englisch',
      ),
    ],
  ),
  Tradition(
    id: 'maya',
    name: 'Maya',
    welt: 'ursprung',
    wo: 'Guatemala, aufgeschrieben im 16. Jahrhundert',
    einfuehrung: 'Das Popol Vuh erzählt, wie die Götter die Menschen aus Mais '
        'formten, und von den Heldenzwillingen in der Unterwelt. Es ist das '
        'Buch der K’iche’-Maya.',
    achtung: 'Viele Maya leben heute; das Popol Vuh ist für sie Teil ihrer '
        'Kultur, nicht nur ein altes Buch.',
    suche: 'Popol Vuh',
    werke: [
      HeiligesWerk(
        titel: 'Popol Vuh: Alles war still',
        text: 'Der Anfang der Schöpfung, für die App übersetzt.',
        alt: 'popolvuh',
      ),
      HeiligesWerk(
        titel: 'Das Popol Vuh',
        text: 'Die Sagen der K’iche’ in einer frühen Nacherzählung.',
        nr: 56550,
        sprache: 'Englisch',
      ),
    ],
  ),
  Tradition(
    id: 'shinto',
    name: 'Shinto',
    welt: 'energie',
    wo: 'Japan, alte Überlieferung',
    einfuehrung: 'Der Weg der Kami: Götter und Geister in Natur, Ahnen und '
        'Orten. Shinto kennt keine heilige Schrift wie Bibel oder Koran; '
        'die alten Chroniken Kojiki und Nihongi erzählen seine Mythen.',
    achtung: 'Die Bücher hier sind Beschreibungen von außen, von einem '
        'britischen Diplomaten um 1905.',
    suche: 'Shinto',
    werke: [
      HeiligesWerk(
        titel: 'Shinto, der Weg der Götter',
        text: 'Eine frühe Darstellung von William George Aston.',
        nr: 46038,
        sprache: 'Englisch',
      ),
    ],
  ),
  Tradition(
    id: 'hermetik',
    name: 'Hermetik',
    welt: 'energie',
    wo: 'Spätantikes Ägypten, wieder entdeckt in der Renaissance',
    einfuehrung: 'Die Lehren, die Hermes Trismegistos zugeschrieben werden: '
        'Wie oben, so unten. Sie prägten Alchemie und Esoterik.',
    achtung: 'Das Kybalion klingt uralt, erschien aber erst 1908 in den USA '
        'unter einem Decknamen. Es ist ein modernes Buch über die Hermetik, '
        'kein antiker Text.',
    suche: 'Hermes Trismegistus',
    werke: [
      HeiligesWerk(
        titel: 'Das Kybalion (1908)',
        text: 'Sieben Prinzipien in moderner Form, siehe Hinweis oben.',
        nr: 14209,
        sprache: 'Englisch',
      ),
    ],
  ),
];

Tradition? traditionMitId(String id) {
  for (final t in spirituelleTraditionen) {
    if (t.id == id) return t;
  }
  return null;
}
