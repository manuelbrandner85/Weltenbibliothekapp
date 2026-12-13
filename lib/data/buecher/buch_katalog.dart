// The complete books of the library: one shelf per world.
//
// Only what the shelf needs before a book is loaded lives here. The texts and
// the pictures are fetched by BuecherService from `<pagesBase>/buecher/`.

import 'dart:ui' show Color;

/// Colours title and author are stamped with. Each book names the one that
/// stands out from its binding (at least 3:1, measured on the pictures).
abstract final class Praegung {
  static const gold = Color(0xFFE3C477);

  /// For bindings of medium brightness.
  static const hellgold = Color(0xFFF3DFA6);
  static const silber = Color(0xFFD9DCE2);

  /// For pale bindings.
  static const braun = Color(0xFF4A3018);

  /// For orange, ochre and other colours gold drowns in.
  static const dunkelbraun = Color(0xFF2A180C);
  static const dunkelblau = Color(0xFF162A44);
}

/// Letters of the time the book comes from.
enum BuchSchriftart { klassisch, gebrochen, jugendstil, sachlich }

class Buch {
  const Buch({
    required this.id,
    required this.titel,
    required this.ruecken,
    required this.autor,
    this.uebersetzer,
    required this.jahr,
    required this.welt,
    required this.gruppe,
    this.gutenberg,
    this.wikisource,
    this.zeno,
    required this.zeichen,
    required this.grund,
    this.praegung = Praegung.gold,
    this.schrift = BuchSchriftart.klassisch,
    required this.einordnung,
  });

  final String id;
  final String titel;

  /// Short title for the spine.
  final String ruecken;
  final String autor;

  /// Translator or editor, ready to read ("Übersetzt von ...").
  final String? uebersetzer;
  final String jahr;
  final String welt;
  final String gruppe;

  /// Number at Project Gutenberg, or else the page at de.wikisource.org.
  final int? gutenberg;
  final String? wikisource;

  /// Page at zeno.org, for texts that neither of the two has.
  final String? zeno;

  /// Length in characters, rounded. Thickness of the spine and reading time;
  /// the exact number comes with the text.
  final int zeichen;

  /// Colour of the binding, used until its picture is there.
  final Color grund;

  /// Colour of the stamped letters on cover and spine.
  final Color praegung;
  final BuchSchriftart schrift;

  /// What it is about and how to read it today.
  final String einordnung;

  static final _band = RegExp(r', (Band \d+)$');

  /// "Band 2", if the book is one of several.
  String? get band => _band.firstMatch(titel)?[1];
  String get titelOhneBand => titel.replaceFirst(_band, '');

  String get quelle => zeno != null
      ? 'Zeno.org'
      : gutenberg == null
          ? 'Wikisource'
          : 'Project Gutenberg, Nr. $gutenberg';

  String get quelleUrl => zeno != null
      ? 'http://www.zeno.org/$zeno'
      : gutenberg == null
          ? 'https://de.wikisource.org/wiki/$wikisource'
          : 'https://www.gutenberg.org/ebooks/$gutenberg';

  /// Reading time at a calm pace (about 1100 characters a minute).
  String get lesezeit {
    final minuten = zeichen / 1100;
    if (minuten < 55) return 'etwa ${(minuten / 5).ceil() * 5} Minuten';
    final stunden = (minuten / 60).round();
    return stunden <= 1 ? 'etwa 1 Stunde' : 'etwa $stunden Stunden';
  }

  /// All words of [frage] appear in title, author or group.
  bool passtZu(String frage) {
    final text = '$titel $ruecken $autor $gruppe'.toLowerCase();
    final worte = frage.trim().toLowerCase().split(RegExp(r'\s+'));
    return worte.every(text.contains);
  }
}

Buch? buchMitId(String id) {
  for (final b in buchKatalog) {
    if (b.id == id) return b;
  }
  return null;
}

List<Buch> buecherDerWelt(String welt) =>
    buchKatalog.where((b) => b.welt == welt).toList();

/// The books of a world by group, in the order of the catalogue.
Map<String, List<Buch>> buecherNachGruppe(String welt) {
  final gruppen = <String, List<Buch>>{};
  for (final b in buecherDerWelt(welt)) {
    gruppen.putIfAbsent(b.gruppe, () => []).add(b);
  }
  return gruppen;
}

const List<Buch> buchKatalog = [
  // ── Materie ───────────────────────────────────────────────────────────────
  Buch(
    id: 'einstein_relativitaet',
    titel: 'Über die spezielle und die allgemeine Relativitätstheorie',
    ruecken: 'Relativitätstheorie',
    autor: 'Albert Einstein',
    jahr: '1917',
    welt: 'materie',
    gruppe: 'Wissenschaft',
    gutenberg: 77850,
    zeichen: 137000,
    grund: Color(0xFF25304C),
    schrift: BuchSchriftart.sachlich,
    einordnung:
        'Einstein erklärt seine Theorie selbst, mit Zügen, Uhren und Maßstäben '
        'statt mit viel Mathematik. Schulwissen reicht für die meisten Kapitel. '
        'Die Grundgedanken gelten bis heute. Nur das Weltbild am Ende des '
        'Buches stammt aus der Zeit, bevor man die Ausdehnung des Alls '
        'entdeckte.',
  ),
  Buch(
    id: 'darwin_arten',
    titel: 'Über die Entstehung der Arten',
    ruecken: 'Die Entstehung der Arten',
    autor: 'Charles Darwin',
    uebersetzer: 'Übersetzt von H. G. Bronn',
    jahr: '1860',
    welt: 'materie',
    gruppe: 'Wissenschaft',
    gutenberg: 69172,
    zeichen: 1195000,
    grund: Color(0xFF335042),
    einordnung:
        'Darwin trägt zusammen, warum Arten nicht fest sind, sondern sich über '
        'lange Zeit durch natürliche Auslese verändern. Das ist die erste '
        'deutsche Übersetzung. Wie Vererbung genau funktioniert, wusste damals '
        'noch niemand. Der Kern der Theorie ist heute sehr gut belegt.',
  ),
  Buch(
    id: 'haeckel_weltraetsel',
    titel: 'Die Welträtsel',
    ruecken: 'Die Welträtsel',
    autor: 'Ernst Haeckel',
    jahr: '1899',
    welt: 'materie',
    gruppe: 'Wissenschaft',
    gutenberg: 59547,
    zeichen: 636000,
    grund: Color(0xFF3C6964),
    schrift: BuchSchriftart.jugendstil,
    einordnung:
        'Ein Bestseller seiner Zeit: Haeckel will Natur, Geist und Religion aus '
        'einem einzigen Prinzip erklären. Das Buch zeigt, wie selbstsicher die '
        'Naturwissenschaft um 1900 auftrat. Haeckel vertrat eine Rangordnung '
        'menschlicher „Rassen“ und gilt als ein Wegbereiter der Eugenik. Diese '
        'Ansichten sind wissenschaftlich widerlegt.',
  ),
  Buch(
    id: 'lippmann_alchemie',
    titel: 'Entstehung und Ausbreitung der Alchemie',
    ruecken: 'Geschichte der Alchemie',
    autor: 'Edmund O. von Lippmann',
    jahr: '1919',
    welt: 'materie',
    gruppe: 'Wissenschaft',
    gutenberg: 77700,
    zeichen: 2457000,
    grund: Color(0xFF432D2E),
    einordnung:
        'Ein Chemiker verfolgt die Alchemie von der Antike über die Araber bis '
        'ins Abendland, Quelle für Quelle. Das Werk ist sehr umfangreich und '
        'eignet sich gut zum Nachschlagen. Manche Datierung hat die Forschung '
        'seither berichtigt.',
  ),
  Buch(
    id: 'spengler_1',
    titel: 'Der Untergang des Abendlandes, Band 1',
    ruecken: 'Untergang des Abendlandes 1',
    autor: 'Oswald Spengler',
    jahr: '1918',
    welt: 'materie',
    gruppe: 'Gesellschaft',
    gutenberg: 77042,
    zeichen: 1368000,
    grund: Color(0xFF3C3F42),
    schrift: BuchSchriftart.sachlich,
    einordnung:
        'Spengler beschreibt Kulturen wie Lebewesen, die aufblühen, altern und '
        'sterben. Das Buch traf nach dem Ersten Weltkrieg den Nerv der Zeit. '
        'Die Grundthese lehnen Historiker heute weitgehend ab. Spengler war '
        'außerdem ein Gegner der Demokratie, das prägt viele seiner Urteile.',
  ),
  Buch(
    id: 'spengler_2',
    titel: 'Der Untergang des Abendlandes, Band 2',
    ruecken: 'Untergang des Abendlandes 2',
    autor: 'Oswald Spengler',
    jahr: '1922',
    welt: 'materie',
    gruppe: 'Gesellschaft',
    gutenberg: 77043,
    zeichen: 1468000,
    grund: Color(0xFF3C2228),
    schrift: BuchSchriftart.sachlich,
    einordnung:
        'Der zweite Band handelt von Stadt und Land, Völkern, Religion, Staat '
        'und Geld. Spengler sagt einen neuen „Cäsarismus“ voraus, also die '
        'Herrschaft einzelner starker Männer. Was er über Völker, „Rassen“ und '
        'das Judentum schreibt, ist oft abwertend und sachlich nicht haltbar. '
        'Man liest es als Zeugnis seiner Zeit.',
  ),
  Buch(
    id: 'manifest',
    titel: 'Manifest der Kommunistischen Partei',
    ruecken: 'Kommunistisches Manifest',
    autor: 'Karl Marx, Friedrich Engels',
    jahr: '1848',
    welt: 'materie',
    gruppe: 'Gesellschaft',
    wikisource: 'Manifest_der_Kommunistischen_Partei_(1848)',
    zeichen: 90000,
    grund: Color(0xFFBF6159),
    praegung: Praegung.dunkelbraun,
    schrift: BuchSchriftart.sachlich,
    einordnung:
        'Eine kurze Kampfschrift über Klassen, Arbeit und Eigentum, erschienen '
        'im Revolutionsjahr 1848. Kaum ein politischer Text hat mehr bewirkt. '
        'Auf ihn beriefen sich soziale Bewegungen ebenso wie Diktaturen mit '
        'Millionen Opfern. Beides gehört zu seiner Geschichte.',
  ),
  Buch(
    id: 'kant_frieden',
    titel: 'Zum ewigen Frieden',
    ruecken: 'Zum ewigen Frieden',
    autor: 'Immanuel Kant',
    jahr: '1795',
    welt: 'materie',
    gruppe: 'Gesellschaft',
    gutenberg: 46873,
    zeichen: 113000,
    grund: Color(0xFFCC9265),
    praegung: Praegung.dunkelbraun,
    einordnung:
        'Kant entwirft in Form eines Vertrags, wie Staaten dauerhaft Frieden '
        'halten könnten: mit Rechtsstaaten, einem Bund der Völker und '
        'Gastrecht. Viele Gedanken finden sich später beim Völkerbund und bei '
        'den Vereinten Nationen wieder.',
  ),
  Buch(
    id: 'kant_aufklaerung',
    titel: 'Was ist Aufklärung?',
    ruecken: 'Was ist Aufklärung?',
    autor: 'Immanuel Kant',
    jahr: '1784',
    welt: 'materie',
    gruppe: 'Gesellschaft',
    gutenberg: 30821,
    zeichen: 20000,
    grund: Color(0xFFDC974F),
    praegung: Praegung.dunkelbraun,
    einordnung:
        'Nur wenige Seiten lang. Kant ruft dazu auf, den eigenen Verstand zu '
        'benutzen und Meinungen nicht einfach zu übernehmen. Ein guter '
        'Einstieg in sein Denken.',
  ),

  // ── Vorhang ───────────────────────────────────────────────────────────────
  Buch(
    id: 'freud_traumdeutung',
    titel: 'Die Traumdeutung',
    ruecken: 'Die Traumdeutung',
    autor: 'Sigmund Freud',
    jahr: '1900',
    welt: 'vorhang',
    gruppe: 'Psyche und Macht',
    gutenberg: 40739,
    zeichen: 1457000,
    grund: Color(0xFF1E3054),
    praegung: Praegung.silber,
    schrift: BuchSchriftart.jugendstil,
    einordnung:
        'Eines der Gründungswerke der Psychoanalyse. Freud deutet Träume, auch '
        'seine eigenen, als verkleidete Wünsche. Die heutige Schlafforschung '
        'teilt diese Deutung in großen Teilen nicht. Als Blick auf das '
        'Unbewusste hat das Buch Kunst und Denken trotzdem tief geprägt.',
  ),
  Buch(
    id: 'freud_massen',
    titel: 'Massenpsychologie und Ich-Analyse',
    ruecken: 'Massenpsychologie',
    autor: 'Sigmund Freud',
    jahr: '1921',
    welt: 'vorhang',
    gruppe: 'Psyche und Macht',
    gutenberg: 30843,
    zeichen: 161000,
    grund: Color(0xFF727179),
    praegung: Praegung.hellgold,
    schrift: BuchSchriftart.sachlich,
    einordnung:
        'Warum verhalten sich Menschen in der Masse anders als allein, und was '
        'bindet sie an einen Führer? Freud antwortet mit Identifikation und '
        'Gefühlsbindung. Belegt im heutigen Sinn ist das nicht. Als Denkanstoß '
        'zu Gefolgschaft bleibt der Text wertvoll.',
  ),
  Buch(
    id: 'freud_totem',
    titel: 'Totem und Tabu',
    ruecken: 'Totem und Tabu',
    autor: 'Sigmund Freud',
    jahr: '1913',
    welt: 'vorhang',
    gruppe: 'Psyche und Macht',
    gutenberg: 37065,
    zeichen: 394000,
    grund: Color(0xFF996042),
    praegung: Praegung.hellgold,
    einordnung:
        'Freud sucht den Ursprung von Verboten und Religion in einer Urhorde. '
        'Völkerkundler haben diese Erzählung schon früh zurückgewiesen. Auch '
        'der Vergleich indigener Völker mit Kindern oder seelisch Kranken ist '
        'falsch und abwertend. Lesenswert ist das Buch als Versuch, Kultur aus '
        'der Seele zu erklären.',
  ),
  Buch(
    id: 'freud_unheimlich',
    titel: 'Das Unheimliche',
    ruecken: 'Das Unheimliche',
    autor: 'Sigmund Freud',
    jahr: '1919',
    welt: 'vorhang',
    gruppe: 'Psyche und Macht',
    gutenberg: 34222,
    zeichen: 83000,
    grund: Color(0xFF442B48),
    praegung: Praegung.silber,
    schrift: BuchSchriftart.jugendstil,
    einordnung:
        'Warum gruselt uns gerade das Vertraute? Freud geht der Frage an '
        'Wörtern, Puppen, Doppelgängern und einer Erzählung von E. T. A. '
        'Hoffmann nach. Der kurze Aufsatz wird bis heute in Literatur- und '
        'Filmwissenschaft gelesen.',
  ),
  Buch(
    id: 'nietzsche_macht',
    titel: 'Der Wille zur Macht',
    ruecken: 'Der Wille zur Macht',
    autor: 'Friedrich Nietzsche',
    uebersetzer: 'Herausgegeben von Max Brahn',
    jahr: '1917',
    welt: 'vorhang',
    gruppe: 'Psyche und Macht',
    gutenberg: 60360,
    zeichen: 699000,
    grund: Color(0xFF32323A),
    einordnung:
        'Nietzsche hat dieses Buch nie veröffentlicht: Es ist eine Auswahl aus '
        'seinen nachgelassenen Notizen, die andere nach seinem Tod geordnet '
        'haben. Titel und Reihenfolge täuschen ein fertiges System vor, das es '
        'so nicht gab, und wurden später von den Nationalsozialisten '
        'missbraucht. Am besten liest man es als Sammlung einzelner Gedanken.',
  ),
  Buch(
    id: 'nietzsche_jenseits',
    titel: 'Jenseits von Gut und Böse',
    ruecken: 'Jenseits von Gut und Böse',
    autor: 'Friedrich Nietzsche',
    jahr: '1886',
    welt: 'vorhang',
    gruppe: 'Psyche und Macht',
    gutenberg: 7204,
    zeichen: 392000,
    grund: Color(0xFF501B2B),
    einordnung: 'In kurzen, scharfen Abschnitten prüft Nietzsche, woher unsere '
        'moralischen Urteile kommen und wem sie nützen. Das fordert heraus und '
        'ist oft absichtlich überspitzt. Seine Sätze über Frauen und seine '
        'Vorliebe für Rangordnungen liest man heute kritisch.',
  ),
  Buch(
    id: 'henne_symbolik',
    titel: 'Kurzgefaßte Symbolik der Freimaurerei',
    ruecken: 'Symbolik der Freimaurerei',
    autor: 'Otto Henne am Rhyn',
    jahr: 'um 1900',
    welt: 'vorhang',
    gruppe: 'Geheimes',
    gutenberg: 73599,
    zeichen: 198000,
    grund: Color(0xFF222325),
    einordnung:
        'Ein Historiker und Freimaurer erklärt, wofür Zirkel, Winkelmaß und '
        'andere Zeichen stehen. Damit lassen sich Deutungen aus dem Internet '
        'an einer alten Quelle prüfen. Was er über die Herkunft mancher '
        'Bräuche sagt, ist Überlieferung und nicht immer belegt.',
  ),
  Buch(
    id: 'soldan_hexen_2',
    titel: 'Geschichte der Hexenprozesse, Band 2',
    ruecken: 'Hexenprozesse 2',
    autor: 'Wilhelm Gottlieb Soldan',
    uebersetzer: 'Bearbeitet von Heinrich Heppe',
    jahr: '1880',
    welt: 'vorhang',
    gruppe: 'Geheimes',
    gutenberg: 25048,
    zeichen: 827000,
    grund: Color(0xFF9C5C44),
    praegung: Praegung.hellgold,
    schrift: BuchSchriftart.gebrochen,
    einordnung:
        'Ein frühes Standardwerk zur Hexenverfolgung, gearbeitet aus alten '
        'Akten und Schriften. Die Opferzahlen älterer Bücher sind meist zu '
        'hoch, heute geht man für Europa von etwa 40.000 bis 60.000 '
        'Hinrichtungen aus. Einige Schilderungen sind schwer zu ertragen.',
  ),

  // ── Energie ───────────────────────────────────────────────────────────────
  Buch(
    id: 'buddha_1',
    titel: 'Die Reden Gotamo Buddhos, Band 1',
    ruecken: 'Reden Gotamo Buddhos 1',
    autor: 'Buddha',
    uebersetzer: 'Übersetzt von Karl Eugen Neumann',
    jahr: '1896',
    welt: 'energie',
    gruppe: 'Weisheit',
    gutenberg: 48345,
    zeichen: 1024000,
    grund: Color(0xFFEF904D),
    praegung: Praegung.dunkelbraun,
    einordnung: 'Die ersten fünfzig Lehrreden der mittleren Sammlung aus dem '
        'Pali-Kanon. Neumann übersetzte sie als einer der Ersten direkt aus '
        'dem Pali ins Deutsche. Seine Sprache ist feierlich und wiederholt '
        'sich wie das Original. Neuere Übersetzungen sind im Detail genauer.',
  ),
  Buch(
    id: 'buddha_2',
    titel: 'Die Reden Gotamo Buddhos, Band 2',
    ruecken: 'Reden Gotamo Buddhos 2',
    autor: 'Buddha',
    uebersetzer: 'Übersetzt von Karl Eugen Neumann',
    jahr: '1900',
    welt: 'energie',
    gruppe: 'Weisheit',
    gutenberg: 48901,
    zeichen: 1074000,
    grund: Color(0xFFBC7D4C),
    praegung: Praegung.dunkelbraun,
    einordnung:
        'Das zweite Fünfzig der mittleren Sammlung: Gespräche mit Hausleuten, '
        'Mönchen, Wanderern und Königen. Jede Rede steht für sich, man kann '
        'überall anfangen. Wer wenig Zeit hat, liest eine Rede am Abend.',
  ),
  Buch(
    id: 'buddha_3',
    titel: 'Die Reden Gotamo Buddhos, Band 3',
    ruecken: 'Reden Gotamo Buddhos 3',
    autor: 'Buddha',
    uebersetzer: 'Übersetzt von Karl Eugen Neumann',
    jahr: '1902',
    welt: 'energie',
    gruppe: 'Weisheit',
    gutenberg: 49044,
    zeichen: 946000,
    grund: Color(0xFF552C30),
    einordnung:
        'Der letzte Band der mittleren Sammlung, unter anderem mit Reden über '
        'Achtsamkeit und Atem. Die Texte wurden lange mündlich weitergegeben, '
        'bevor man sie aufschrieb. Was davon wörtlich vom Buddha stammt, lässt '
        'sich nicht sicher sagen.',
  ),
  Buch(
    id: 'i_ging',
    titel: 'I Ging, das Buch der Wandlungen',
    ruecken: 'I Ging',
    autor: 'überliefert',
    uebersetzer: 'Übersetzt von Richard Wilhelm',
    jahr: '1924',
    welt: 'energie',
    gruppe: 'Weisheit',
    zeno: 'Philosophie/M/Anonym/I+Ging+-+Buch+der+Wandlungen',
    zeichen: 409000,
    grund: Color(0xFF7A1F1A),
    einordnung:
        'Das alte chinesische Orakelbuch mit seinen 64 Zeichen. Zu jedem '
        'gehören ein Urteil, ein Bild und sechs Linien. Wilhelm übersetzte es '
        'in Qingdao zusammen mit dem Gelehrten Lao Naixuan und erklärt jeden '
        'Spruch. Hier steht das erste Buch mit dem ganzen Text. Wilhelms '
        'zweites und drittes Buch, die Kommentare, findest du bei der Quelle.',
  ),
  Buch(
    id: 'bhagavadgita',
    titel: 'Bhagavadgita: Des Erhabenen Sang',
    ruecken: 'Bhagavadgita',
    autor: 'überliefert',
    uebersetzer: 'Übersetzt von Leopold von Schroeder',
    jahr: '1912',
    welt: 'energie',
    gruppe: 'Weisheit',
    gutenberg: 33186,
    zeichen: 171000,
    grund: Color(0xFF235F80),
    einordnung:
        'Vor einer Schlacht will der Krieger Arjuna nicht kämpfen, Krishna '
        'antwortet ihm. Daraus wird ein Gespräch über Pflicht, Handeln ohne '
        'Eigennutz und Hingabe. Für viele Hindus ist es eine heilige Schrift. '
        'Schroeder überträgt in Versen und nimmt sich dafür manche Freiheit.',
  ),
  Buch(
    id: 'nietzsche_zarathustra',
    titel: 'Also sprach Zarathustra',
    ruecken: 'Also sprach Zarathustra',
    autor: 'Friedrich Nietzsche',
    jahr: '1883',
    welt: 'energie',
    gruppe: 'Weisheit',
    gutenberg: 7205,
    zeichen: 515000,
    grund: Color(0xFFF3F1E8),
    praegung: Praegung.braun,
    schrift: BuchSchriftart.jugendstil,
    einordnung:
        'Ein Weiser steigt vom Berg und spricht in Gleichnissen, der Ton '
        'erinnert an die Bibel. Es geht um Selbstüberwindung, Einsamkeit und '
        'die Bejahung des Lebens. Mit dem historischen Zarathustra hat die '
        'Figur wenig zu tun. Den „Übermenschen“ haben die Nationalsozialisten '
        'später für ihre Rassenlehre missbraucht.',
  ),
  Buch(
    id: 'schopenhauer_aphorismen',
    titel: 'Aphorismen zur Lebensweisheit',
    ruecken: 'Aphorismen zur Lebensweisheit',
    autor: 'Arthur Schopenhauer',
    jahr: '1851',
    welt: 'energie',
    gruppe: 'Weisheit',
    gutenberg: 47406,
    zeichen: 443000,
    grund: Color(0xFF7A7D50),
    praegung: Praegung.hellgold,
    einordnung:
        'Wie lebt man möglichst ruhig und zufrieden? Schopenhauer unterscheidet, '
        'was einer ist, was er hat und was er in den Augen anderer gilt. Er '
        'schreibt klar, spöttisch und lebensnah. Seine Bemerkungen über Frauen '
        'und Ehre gehören ins 19. Jahrhundert.',
  ),
  Buch(
    id: 'kneipp_wasserkur',
    titel: 'Meine Wasserkur',
    ruecken: 'Meine Wasserkur',
    autor: 'Sebastian Kneipp',
    jahr: '1886',
    welt: 'energie',
    gruppe: 'Heilung und Geist',
    gutenberg: 56814,
    zeichen: 862000,
    grund: Color(0xFFB4BEC8),
    praegung: Praegung.dunkelblau,
    einordnung:
        'Der Pfarrer aus Wörishofen beschreibt Güsse, Bäder, Wickel und '
        'Heilpflanzen mit vielen Fallgeschichten. Einzelne Anwendungen nutzt '
        'man noch heute zur Vorsorge. Seine Heilversprechen bei schweren '
        'Krankheiten sind nicht haltbar. Das Buch ersetzt keinen Arzt, manche '
        'Ratschläge können sogar schaden.',
  ),
  Buch(
    id: 'kneipp_leben',
    titel: 'So sollt ihr leben!',
    ruecken: 'So sollt ihr leben!',
    autor: 'Sebastian Kneipp',
    jahr: '1889',
    welt: 'energie',
    gruppe: 'Heilung und Geist',
    gutenberg: 37267,
    zeichen: 830000,
    grund: Color(0xFF88A494),
    praegung: Praegung.dunkelbraun,
    einordnung:
        'Kneipps Ratgeber für Gesunde: einfaches Essen, Bewegung, Licht, Luft, '
        'Kleidung und Schlaf. Vieles klingt erstaunlich heutig. Anderes, etwa '
        'zu Erziehung und Krankheiten, ist überholt. Bei Beschwerden bitte '
        'ärztlich abklären lassen.',
  ),
  Buch(
    id: 'steiner_freiheit',
    titel: 'Die Philosophie der Freiheit',
    ruecken: 'Philosophie der Freiheit',
    autor: 'Rudolf Steiner',
    jahr: '1894',
    welt: 'energie',
    gruppe: 'Heilung und Geist',
    gutenberg: 53493,
    zeichen: 352000,
    grund: Color(0xFFA56F85),
    praegung: Praegung.dunkelbraun,
    schrift: BuchSchriftart.jugendstil,
    einordnung:
        'Steiner fragt, ob ein Mensch wirklich frei handeln kann, und setzt '
        'dabei auf das eigene Denken. Das Buch entstand Jahre vor der '
        'Anthroposophie und lässt sich ohne ihre Lehren lesen. Wer seine '
        'späteren Schriften kennt, findet hier den Ausgangspunkt.',
  ),
  Buch(
    id: 'kant_geisterseher',
    titel: 'Träume eines Geistersehers',
    ruecken: 'Träume eines Geistersehers',
    autor: 'Immanuel Kant',
    jahr: '1766',
    welt: 'energie',
    gruppe: 'Heilung und Geist',
    gutenberg: 36076,
    zeichen: 150000,
    grund: Color(0xFF65756B),
    praegung: Praegung.hellgold,
    einordnung:
        'Kant prüft die Berichte des Sehers Emanuel Swedenborg über Gespräche '
        'mit Geistern, neugierig und spöttisch zugleich. Am Ende steht die '
        'Frage, wo unser Wissen aufhört. Ein gutes Beispiel dafür, wie man '
        'Ungewöhnliches prüft.',
  ),
  Buch(
    id: 'tagore_gitanjali',
    titel: 'Gitanjali',
    ruecken: 'Gitanjali',
    autor: 'Rabindranath Tagore',
    uebersetzer: 'Übersetzt von Marie Luise Gothein',
    jahr: '1914',
    welt: 'energie',
    gruppe: 'Heilung und Geist',
    gutenberg: 65541,
    zeichen: 69000,
    grund: Color(0xFFF2EAD4),
    praegung: Praegung.braun,
    schrift: BuchSchriftart.jugendstil,
    einordnung:
        'Gut hundert kurze Gesänge an ein göttliches Du, leise und voller '
        'Bilder aus Bengalen. 1913 erhielt Tagore als erster Autor außerhalb '
        'Europas den Nobelpreis für Literatur. Die deutsche Fassung geht auf '
        'seine eigene englische Übertragung zurück.',
  ),

  // ── Ursprung ──────────────────────────────────────────────────────────────
  Buch(
    id: 'edda_simrock',
    titel: 'Die Edda, die ältere und jüngere',
    ruecken: 'Die Edda',
    autor: 'unbekannte Dichter und Snorri Sturluson',
    uebersetzer: 'Übersetzt von Karl Simrock',
    jahr: '1876',
    welt: 'ursprung',
    gruppe: 'Mythen',
    wikisource: 'Die_Edda_(Simrock_1876)',
    zeichen: 774500,
    grund: Color(0xFF34505C),
    schrift: BuchSchriftart.gebrochen,
    einordnung:
        'Die Lieder von Odin, Thor, Sigurd und dem Ende der Welt, dazu die '
        'Erzählungen, die Snorri Sturluson um 1220 auf Island aufschrieb. Die '
        'Lieder stehen in einer Handschrift von etwa 1270, aufgeschrieben von '
        'Christen. Simrock ahmt den alten Stabreim nach, das klingt schön, '
        'ist aber oft freier als eine heutige Übersetzung. In Einleitung und '
        'Anmerkungen nimmt er die Götter des Nordens für die Deutschen in '
        'Anspruch. So dachte man im 19. Jahrhundert.',
  ),
  Buch(
    id: 'golther_mythologie',
    titel: 'Handbuch der germanischen Mythologie',
    ruecken: 'Germanische Mythologie',
    autor: 'Wolfgang Golther',
    jahr: '1895',
    welt: 'ursprung',
    gruppe: 'Mythen',
    gutenberg: 77891,
    zeichen: 1617000,
    grund: Color(0xFF6F473C),
    schrift: BuchSchriftart.gebrochen,
    einordnung:
        'Götter, Riesen, Elben und Seelenglaube, geordnet nach den alten '
        'Quellen. Ein gründliches Nachschlagewerk zu Edda, Sagas und '
        'Volksglauben. Vieles ist heute anders bewertet, und der nationale Ton '
        'der Kaiserzeit klingt mit.',
  ),
  Buch(
    id: 'nibelungenlied',
    titel: 'Das Nibelungenlied',
    ruecken: 'Das Nibelungenlied',
    autor: 'überliefert',
    jahr: 'um 1200',
    welt: 'ursprung',
    gruppe: 'Mythen',
    gutenberg: 14915,
    zeichen: 574000,
    grund: Color(0xFF3F3F42),
    schrift: BuchSchriftart.gebrochen,
    einordnung:
        'Siegfried, Kriemhild, Hagen: eine Geschichte von Liebe, Verrat und '
        'Rache, die in den Untergang führt. Aufgeschrieben wurde sie um 1200, '
        'der Dichter ist unbekannt. Hier liest du eine neuhochdeutsche '
        'Übertragung in Strophen.',
  ),
  Buch(
    id: 'grimm_sagen',
    titel: 'Deutsche Sagen',
    ruecken: 'Deutsche Sagen',
    autor: 'Brüder Grimm',
    jahr: '1816',
    welt: 'ursprung',
    gruppe: 'Mythen',
    gutenberg: 76558,
    zeichen: 632000,
    grund: Color(0xFF254E3E),
    schrift: BuchSchriftart.gebrochen,
    einordnung:
        'Anders als Märchen hängen Sagen an wirklichen Orten: Zwerge im Berg, '
        'weiße Frauen, versunkene Schlösser. Die Brüder Grimm sammelten sie aus '
        'alten Büchern und Erzählungen. Einige Stücke enthalten Vorurteile, '
        'auch gegen Juden. Sie zeigen das Denken ihrer Entstehungszeit.',
  ),
  Buch(
    id: 'grimm_maerchen_1',
    titel: 'Märchen der Brüder Grimm, Band 1',
    ruecken: 'Grimms Märchen 1',
    autor: 'Brüder Grimm',
    jahr: '1812',
    welt: 'ursprung',
    gruppe: 'Mythen',
    wikisource: 'Kinder-_und_Haus-M%C3%A4rchen_Band_1_(1812)',
    zeichen: 600000,
    grund: Color(0xFFBA5442),
    praegung: Praegung.hellgold,
    schrift: BuchSchriftart.gebrochen,
    einordnung:
        'Froschkönig, Rapunzel, Hänsel und Gretel in der ersten Ausgabe. '
        'Manches ist rauer, als man es aus heutigen Kinderbüchern kennt. Zum '
        'Vorlesen für kleine Kinder schaut man besser vorher selbst hinein.',
  ),
  Buch(
    id: 'grimm_maerchen_2',
    titel: 'Märchen der Brüder Grimm, Band 2',
    ruecken: 'Grimms Märchen 2',
    autor: 'Brüder Grimm',
    jahr: '1815',
    welt: 'ursprung',
    gruppe: 'Mythen',
    wikisource: 'Kinder-_und_Haus-M%C3%A4rchen_Band_2_(1815)',
    zeichen: 600000,
    grund: Color(0xFF2B3F54),
    schrift: BuchSchriftart.gebrochen,
    einordnung:
        'Der zweite Band mit vielen weniger bekannten Märchen. Einen großen '
        'Teil davon erzählte Dorothea Viehmann aus der Nähe von Kassel. Wie im '
        'ersten Band gibt es harte Szenen, und einzelne Stücke sind '
        'judenfeindlich.',
  ),
  Buch(
    id: 'humboldt_reise_1',
    titel: 'Reise in die Äquinoktial-Gegenden, Band 1',
    ruecken: 'Humboldts Reise 1',
    autor: 'Alexander von Humboldt',
    uebersetzer: 'Deutsch von Hermann Hauff',
    jahr: '1859',
    welt: 'ursprung',
    gruppe: 'Völker und Reisen',
    gutenberg: 22492,
    zeichen: 690000,
    grund: Color(0xFF789990),
    praegung: Praegung.dunkelbraun,
    einordnung:
        'Der erste von vier Bänden über Humboldts große Amerikareise, vom '
        'Aufbruch in Spanien über Teneriffa bis nach Venezuela. Er misst, '
        'sammelt und erzählt zugleich.',
  ),
  Buch(
    id: 'humboldt_reise_2',
    titel: 'Reise in die Äquinoktial-Gegenden, Band 2',
    ruecken: 'Humboldts Reise 2',
    autor: 'Alexander von Humboldt',
    uebersetzer: 'Deutsch von Hermann Hauff',
    jahr: '1859',
    welt: 'ursprung',
    gruppe: 'Völker und Reisen',
    gutenberg: 24746,
    zeichen: 704000,
    grund: Color(0xFF405A4E),
    einordnung:
        'Der zweite von vier Bänden führt durch Venezuela. Humboldt beschreibt '
        'Pflanzen, Erdbeben, Städte und das Leben in den Missionen. Er war ein '
        'entschiedener Gegner der Sklaverei.',
  ),
  Buch(
    id: 'humboldt_reise_3',
    titel: 'Reise in die Äquinoktial-Gegenden, Band 3',
    ruecken: 'Humboldts Reise 3',
    autor: 'Alexander von Humboldt',
    uebersetzer: 'Deutsch von Hermann Hauff',
    jahr: '1860',
    welt: 'ursprung',
    gruppe: 'Völker und Reisen',
    gutenberg: 28280,
    zeichen: 688000,
    grund: Color(0xFFAC8B6A),
    praegung: Praegung.dunkelbraun,
    einordnung:
        'Der dritte von vier Bänden: mit dem Boot auf dem Orinoko, zwischen '
        'Stromschnellen, Krokodilen und Mückenschwärmen. Über die Völker am '
        'Fluss schreibt Humboldt aufmerksam, aber mit dem Blick eines '
        'Europäers seiner Zeit.',
  ),
  Buch(
    id: 'humboldt_reise_4',
    titel: 'Reise in die Äquinoktial-Gegenden, Band 4',
    ruecken: 'Humboldts Reise 4',
    autor: 'Alexander von Humboldt',
    uebersetzer: 'Deutsch von Hermann Hauff',
    jahr: '1860',
    welt: 'ursprung',
    gruppe: 'Völker und Reisen',
    gutenberg: 38638,
    zeichen: 703000,
    grund: Color(0xFF708392),
    praegung: Praegung.dunkelbraun,
    einordnung:
        'Der letzte Band des Reiseberichts: die Wasserverbindung zwischen '
        'Orinoko und Amazonas und der Weg zurück zur Küste. Dazu kommen '
        'Betrachtungen über das Land und seine Menschen.',
  ),
  Buch(
    id: 'nordenskioeld_indianer',
    titel: 'Indianerleben',
    ruecken: 'Indianerleben',
    autor: 'Erland Nordenskiöld',
    jahr: '1912',
    welt: 'ursprung',
    gruppe: 'Völker und Reisen',
    gutenberg: 73205,
    zeichen: 511000,
    grund: Color(0xFFC46F59),
    praegung: Praegung.dunkelbraun,
    schrift: BuchSchriftart.jugendstil,
    einordnung:
        'Der schwedische Forscher besuchte mehrere Völker im Gran Chaco und '
        'erzählt von Alltag, Festen, Spielen und Sagen. Er schreibt mit '
        'Achtung und kritisiert, wie Weiße die Menschen dort behandeln. '
        'Wortwahl und manche Urteile stammen trotzdem aus der Kolonialzeit.',
  ),
  Buch(
    id: 'tacitus_germania',
    titel: 'Die Germania',
    ruecken: 'Die Germania',
    autor: 'Tacitus',
    jahr: '98',
    welt: 'ursprung',
    gruppe: 'Völker und Reisen',
    gutenberg: 39573,
    zeichen: 83000,
    grund: Color(0xFFE5E4D8),
    praegung: Praegung.braun,
    einordnung:
        'Die bekannteste antike Schrift über die Völker jenseits des Rheins. '
        'Tacitus war vermutlich nie dort und hält zugleich den Römern einen '
        'Spiegel vor. Später machte man daraus ein falsches Bild von „reinen“ '
        'Germanen. Mit diesem Wissen bleibt es eine wichtige Quelle.',
  ),
];
