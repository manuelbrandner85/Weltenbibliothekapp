// Resins, woods and herbs for incense: what is told about them, how they are
// used, a helper for mixtures and the safe way to do it.

import '../akten/akten_modell.dart';

enum RaeucherArt {
  harz('Harze'),
  holz('Hölzer und Rinden'),
  kraut('Kräuter');

  const RaeucherArt(this.label);
  final String label;
}

enum Absicht {
  klaeren('Raum klären', 'Alles, was schwer im Raum hängt, darf gehen.'),
  ruhe('Zur Ruhe kommen', 'Ich darf jetzt still werden.'),
  schutz('Schutz', 'Dieses Haus ist ein guter Ort.'),
  dank('Dank und Gebet', 'Danke für das, was da ist.'),
  loslassen('Loslassen', 'Ich lasse los, was vorbei ist.'),
  neubeginn('Neubeginn', 'Ich öffne die Tür für das, was kommt.');

  const Absicht(this.label, this.satz);
  final String label;

  /// Sentence to say during the ritual.
  final String satz;
}

class RaeucherStoff {
  const RaeucherStoff({
    required this.id,
    required this.name,
    required this.art,
    required this.duft,
    required this.lehre,
    required this.wann,
    required this.fuer,
    required this.quellen,
    this.kohle = false,
    this.achtung,
    this.pflanze,
  });

  final String id;
  final String name;
  final RaeucherArt art;
  final String duft;

  /// What is told or known about its use.
  final String lehre;
  final String wann;

  /// Intentions it suits. Our own assignment, based on [lehre].
  final Set<Absicht> fuer;

  /// Resins only smoke on glowing charcoal.
  final bool kohle;
  final String? achtung;

  /// Id in heilPflanzen: its photo and page are used.
  final String? pflanze;
  final List<AktenQuelle> quellen;
}

const _w = 'https://de.wikipedia.org/wiki';
const _en = 'https://en.wikipedia.org/wiki';

const raeucherStoffe = <RaeucherStoff>[
  RaeucherStoff(
    id: 'weihrauch',
    name: 'Weihrauch',
    art: RaeucherArt.harz,
    duft: 'Frisch, harzig, ein wenig nach Zitrone',
    lehre: 'Im alten Ägypten brannte er im Tempel und bei der Mumifizierung. '
        'Die Ägypter nannten seine Tropfen den Schweiß der Götter. Im Tempel '
        'der Israeliten und später in der katholischen Messe steht der '
        'aufsteigende Rauch für das Gebet.',
    wann: 'Zu Festen, zum Gebet und wenn ein Raum feierlich werden soll.',
    fuer: {Absicht.dank, Absicht.klaeren, Absicht.schutz},
    kohle: true,
    quellen: [AktenQuelle('Wikipedia: Weihrauch', '$_w/Weihrauch')],
  ),
  RaeucherStoff(
    id: 'myrrhe',
    name: 'Myrrhe',
    art: RaeucherArt.harz,
    duft: 'Warm, erdig, etwas bitter',
    lehre: 'Plutarch berichtet, dass in ägyptischen Tempeln dreimal am Tag '
        'geräuchert wurde: morgens Weihrauch, mittags Myrrhe und abends die '
        'Mischung Kyphi.',
    wann: 'Am Abend, bei Abschied und in der Trauer.',
    fuer: {Absicht.loslassen, Absicht.ruhe, Absicht.dank},
    kohle: true,
    quellen: [
      AktenQuelle('Wikipedia: Myrrhe', '$_w/Myrrhe'),
      AktenQuelle('Wikipedia: Kyphi', '$_w/Kyphi'),
    ],
  ),
  RaeucherStoff(
    id: 'benzoe',
    name: 'Benzoe',
    art: RaeucherArt.harz,
    duft: 'Süß und weich wie Vanille',
    lehre: 'In Indien gehört Benzoe in viele Tempelmischungen. Auch der '
        'Weihrauch der russisch-orthodoxen Kirche enthält viel davon.',
    wann: 'Wenn es gemütlich werden soll. Nimm wenig, es raucht stark.',
    fuer: {Absicht.ruhe, Absicht.dank},
    kohle: true,
    quellen: [AktenQuelle('Wikipedia: Benzoeharz', '$_w/Benzoeharz')],
  ),
  RaeucherStoff(
    id: 'copal',
    name: 'Kopal',
    art: RaeucherArt.harz,
    duft: 'Hell, klar, nach Zitrone und Harz',
    lehre: 'Das Wort kommt aus dem Nahuatl, copalli heißt Räucherwerk. Die '
        'alten Kulturen Mittelamerikas verbrannten Kopal bei ihren '
        'Zeremonien. Indigene Gemeinschaften in Mexiko tun es bis heute.',
    wann: 'Am Morgen und vor etwas Neuem.',
    fuer: {Absicht.neubeginn, Absicht.klaeren, Absicht.dank},
    kohle: true,
    quellen: [AktenQuelle('Wikipedia: Copal (englisch)', '$_en/Copal')],
  ),
  RaeucherStoff(
    id: 'dammar',
    name: 'Dammar',
    art: RaeucherArt.harz,
    duft: 'Fein, leicht, zitronig',
    lehre: 'Ein Harz aus Indien und Südostasien. Es braucht viel Hitze und '
        'gehört auf glühende Kohle.',
    wann: 'Wenn der Kopf schwer ist und du Licht im Raum möchtest.',
    fuer: {Absicht.neubeginn, Absicht.klaeren},
    kohle: true,
    quellen: [
      AktenQuelle('Wikipedia: Dammar', '$_w/Dammar'),
      AktenQuelle('Wikipedia: Räucherwerk', '$_w/R%C3%A4ucherwerk'),
    ],
  ),
  RaeucherStoff(
    id: 'bernstein',
    name: 'Bernstein',
    art: RaeucherArt.harz,
    duft: 'Harzig, dunkel, wie ein Kiefernwald',
    lehre: 'In Indien nahm man Bernstein anstelle von Weihrauch. Auch in '
        'Ritualen der Sufis kommt er vor.',
    wann: 'An dunklen Tagen, sparsam als kleine Prise.',
    fuer: {Absicht.schutz, Absicht.neubeginn},
    kohle: true,
    achtung: 'Nimm nur gekauften Räucherbernstein. Strandfunde können Phosphor '
        'aus alten Bomben sein und sich von selbst entzünden.',
    quellen: [AktenQuelle('Wikipedia: Bernstein', '$_w/Bernstein')],
  ),
  RaeucherStoff(
    id: 'mastix',
    name: 'Mastix',
    art: RaeucherArt.harz,
    duft: 'Zart, frisch, leicht nach Pistazie',
    lehre: 'Das Harz kommt von der griechischen Insel Chios. In Ägypten '
        'gehörte es zum Kyphi, das am Abend für den Sonnengott Re brannte.',
    wann: 'Für klare Gedanken und stille Momente.',
    fuer: {Absicht.klaeren, Absicht.dank},
    kohle: true,
    quellen: [
      AktenQuelle('Wikipedia: Mastix', '$_w/Mastix'),
      AktenQuelle('Wikipedia: Kyphi', '$_w/Kyphi'),
    ],
  ),
  RaeucherStoff(
    id: 'styrax',
    name: 'Styrax',
    art: RaeucherArt.harz,
    duft: 'Süß, blumig, balsamisch',
    lehre: 'Der Orientalische Amberbaum lieferte viele Jahrhunderte lang '
        'dieses Harz. Schon Theophrast und Herodot schrieben darüber.',
    wann: 'Am Abend und für schöne Stunden zu zweit.',
    fuer: {Absicht.ruhe, Absicht.dank},
    kohle: true,
    quellen: [
      AktenQuelle('Wikipedia: Orientalischer Amberbaum',
          '$_w/Orientalischer_Amberbaum'),
    ],
  ),
  RaeucherStoff(
    id: 'drachenblut',
    name: 'Drachenblut',
    art: RaeucherArt.harz,
    duft: 'Kräftig, würzig, herb',
    lehre: 'Ein tiefrotes Harz, das man seit der Antike zum Räuchern, Färben '
        'und als Heilmittel nutzt. Es kam auf der Weihrauchstraße nach '
        'Europa.',
    wann: 'Wenn du eine Grenze ziehen möchtest. Immer nur eine Prise.',
    fuer: {Absicht.schutz, Absicht.loslassen},
    kohle: true,
    quellen: [
      AktenQuelle("Wikipedia: Dragon's blood (englisch)",
          '$_en/Dragon%27s_blood'),
    ],
  ),
  RaeucherStoff(
    id: 'fichtenharz',
    name: 'Fichtenharz',
    art: RaeucherArt.harz,
    duft: 'Nach Wald und Kerzen',
    lehre: 'Das Harz heimischer Nadelbäume heißt auch Waldweihrauch.',
    wann: 'Im Winter und wenn dir der Wald fehlt.',
    fuer: {Absicht.schutz, Absicht.klaeren, Absicht.neubeginn},
    kohle: true,
    achtung: 'Kratz nie frische Wunden der Bäume auf. Nimm nur trockene '
        'Tropfen, die von selbst abfallen, und frag den Waldbesitzer.',
    quellen: [AktenQuelle('Wikipedia: Fichtenharz', '$_w/Fichtenharz')],
  ),
  RaeucherStoff(
    id: 'sandelholz',
    name: 'Sandelholz',
    art: RaeucherArt.holz,
    duft: 'Weich, warm, cremig',
    lehre: 'Der alte Name Chandana wird als Holz zum Räuchern gedeutet. In '
        'Ostasien gehört es zu den wichtigsten Räucherhölzern überhaupt.',
    wann: 'Zur Meditation und vor dem Schlafen.',
    fuer: {Absicht.ruhe, Absicht.dank},
    achtung: 'Das indische Sandelholz ist bedroht. Kauf kleine Mengen aus '
        'geprüftem Anbau.',
    quellen: [
      AktenQuelle('Wikipedia: Sandalwood (englisch)', '$_en/Sandalwood'),
    ],
  ),
  RaeucherStoff(
    id: 'adlerholz',
    name: 'Adlerholz',
    art: RaeucherArt.holz,
    duft: 'Tief, süß und holzig, sehr besonders',
    lehre: 'Das Holz wird erst duftend, wenn ein Pilz den Baum befällt und er '
        'sich mit Harz wehrt. Schon Dioskurides nennt es im 1. Jahrhundert '
        'als Räucherwerk.',
    wann: 'Für einen seltenen, besonderen Moment.',
    fuer: {Absicht.dank, Absicht.ruhe},
    achtung: 'Die Bäume sind geschützt. Kauf nur Ware mit Nachweis.',
    quellen: [
      AktenQuelle('Wikipedia: Adlerholz', '$_w/Adlerholz'),
      AktenQuelle('Wikipedia: Agarwood (englisch)', '$_en/Agarwood'),
    ],
  ),
  RaeucherStoff(
    id: 'palosanto',
    name: 'Palo Santo',
    art: RaeucherArt.holz,
    duft: 'Süß, nach Zitrus und Minze',
    lehre: 'Der Name heißt heiliges Holz. In Ecuador, Peru und Bolivien nimmt '
        'man es gegen schlechte Energie im Haus.',
    wann: 'Als glimmender Span nach Besuch oder Streit.',
    fuer: {Absicht.klaeren, Absicht.neubeginn},
    achtung: 'Nimm nur Holz von Bäumen, die von selbst gefallen sind.',
    quellen: [
      AktenQuelle('Wikipedia: Bursera graveolens (englisch)',
          '$_en/Bursera_graveolens'),
    ],
  ),
  RaeucherStoff(
    id: 'zeder',
    name: 'Zeder',
    art: RaeucherArt.holz,
    duft: 'Trocken, holzig, wie ein Bleistift',
    lehre: 'Zedernholz gehört zu den klassischen Räucherhölzern. Auch '
        'indigene Völker Nordamerikas räuchern mit Zeder, meist sind das dort '
        'andere Bäume mit demselben Namen.',
    wann: 'Wenn du Halt und Ruhe suchst.',
    fuer: {Absicht.schutz, Absicht.ruhe},
    quellen: [
      AktenQuelle('Wikipedia: Räucherwerk', '$_w/R%C3%A4ucherwerk'),
      AktenQuelle('Wikipedia: Incense (englisch)', '$_en/Incense'),
    ],
  ),
  RaeucherStoff(
    id: 'wacholder',
    name: 'Wacholder',
    art: RaeucherArt.kraut,
    duft: 'Würzig, frisch, nach Nadelwald',
    lehre: 'Ein alter Volksname ist Räucherstrauch. Verwendet werden Nadeln, '
        'Zweige und Beeren.',
    wann: 'In den Raunächten und beim Einzug in eine Wohnung.',
    fuer: {Absicht.schutz, Absicht.klaeren},
    pflanze: 'wacholder',
    achtung: 'Trockene Nadeln sprühen Funken. Nimm wenig auf einmal.',
    quellen: [
      AktenQuelle('Wikipedia: Gemeiner Wacholder', '$_w/Gemeiner_Wacholder'),
    ],
  ),
  RaeucherStoff(
    id: 'zimt',
    name: 'Zimt',
    art: RaeucherArt.holz,
    duft: 'Süß, warm, nach Winter',
    lehre: 'Im alten Ägypten und im römischen Reich war Zimt zuerst '
        'Räucherwerk und Heilmittel, erst später ein Gewürz.',
    wann: 'Als kleine Zugabe, wenn dir warm ums Herz werden soll.',
    fuer: {Absicht.dank, Absicht.neubeginn},
    quellen: [AktenQuelle('Wikipedia: Zimt', '$_w/Zimt')],
  ),
  RaeucherStoff(
    id: 'sternanis',
    name: 'Sternanis',
    art: RaeucherArt.holz,
    duft: 'Süß, nach Lakritz',
    lehre: 'In Japan räuchert man mit dem nahe verwandten Japanischen '
        'Sternanis. Für zu Hause nimmst du besser den Echten Sternanis aus '
        'dem Gewürzregal.',
    wann: 'Als kleine Zugabe in Wintermischungen.',
    fuer: {Absicht.ruhe, Absicht.schutz},
    achtung: 'Der Japanische Sternanis sieht fast gleich aus und ist giftig, '
        'wenn man ihn isst. Kauf nur Ware für die Küche.',
    quellen: [
      AktenQuelle('Wikipedia: Echter Sternanis', '$_w/Echter_Sternanis'),
    ],
  ),
  RaeucherStoff(
    id: 'salbei',
    name: 'Echter Salbei',
    art: RaeucherArt.kraut,
    duft: 'Herb, klar, würzig',
    lehre: 'Der Salbei aus dem Garten gehört zu den bekannten Räucherkräutern. '
        'Er ist eine gute Wahl anstelle des Weißen Salbeis.',
    wann: 'Nach Krankheit, Streit oder einem langen Tag.',
    fuer: {Absicht.klaeren, Absicht.loslassen, Absicht.schutz},
    pflanze: 'salbei',
    quellen: [
      AktenQuelle('Wikipedia: Räucherwerk', '$_w/R%C3%A4ucherwerk'),
    ],
  ),
  RaeucherStoff(
    id: 'weisser_salbei',
    name: 'Weißer Salbei',
    art: RaeucherArt.kraut,
    duft: 'Stark, herb, kampferartig',
    lehre: 'Für mehrere indigene Völker Nordamerikas ist er heilig. Er gehört '
        'zu ihren Zeremonien.',
    wann: 'Wir empfehlen dir stattdessen den Salbei aus dem Garten.',
    fuer: {Absicht.klaeren},
    achtung: 'Er wird in der Natur zu viel und oft ohne Erlaubnis gepflückt. '
        'Viele indigene Menschen bitten darum, ihn ihnen zu überlassen.',
    quellen: [
      AktenQuelle('Wikipedia: Salvia apiana (englisch)',
          '$_en/Salvia_apiana'),
      AktenQuelle('Wikipedia: Smudging (englisch)', '$_en/Smudging'),
    ],
  ),
  RaeucherStoff(
    id: 'beifuss',
    name: 'Beifuß',
    art: RaeucherArt.kraut,
    duft: 'Herb, warm, leicht bitter',
    lehre: 'Im Volksglauben räucherte man mit Beifuß Häuser und Ställe in den '
        'zwölf Raunächten und zur Sonnenwende, um böse Geister '
        'fernzuhalten.',
    wann: 'In den Raunächten und an Übergängen.',
    fuer: {Absicht.loslassen, Absicht.schutz, Absicht.klaeren},
    pflanze: 'beifuss',
    achtung: 'Nicht bei einer Allergie gegen Korbblütler.',
    quellen: [AktenQuelle('Wikipedia: Beifuß', '$_w/Beifu%C3%9F')],
  ),
  RaeucherStoff(
    id: 'rosmarin',
    name: 'Rosmarin',
    art: RaeucherArt.kraut,
    duft: 'Kräftig, frisch, harzig',
    lehre: 'Weil er ähnlich riecht, nahm man Rosmarin früher als Ersatz für '
        'teuren Weihrauch.',
    wann: 'Am Morgen und vor einer Aufgabe, die Klarheit braucht.',
    fuer: {Absicht.neubeginn, Absicht.klaeren, Absicht.dank},
    pflanze: 'rosmarin',
    quellen: [AktenQuelle('Wikipedia: Rosmarin', '$_w/Rosmarin')],
  ),
  RaeucherStoff(
    id: 'thymian',
    name: 'Thymian',
    art: RaeucherArt.kraut,
    duft: 'Würzig, warm',
    lehre: 'Sein Name kommt vielleicht vom griechischen Wort für Räuchern. Im '
        'alten Griechenland mischte man ihn dazu, um Geist und Gemüt zu '
        'beleben.',
    wann: 'Wenn du Mut brauchst oder müde bist.',
    fuer: {Absicht.neubeginn, Absicht.schutz},
    pflanze: 'thymian',
    quellen: [AktenQuelle('Wikipedia: Thymian', '$_w/Thymian')],
  ),
  RaeucherStoff(
    id: 'lavendel',
    name: 'Lavendel',
    art: RaeucherArt.kraut,
    duft: 'Blumig, im Rauch eher krautig',
    lehre: 'Lavendel kennt man vor allem als Duft- und Heilpflanze. Einen '
        'alten Räucherbrauch konnten wir nicht belegen. Beliebt ist er wegen '
        'seines Dufts.',
    wann: 'Am Abend, am besten nur erwärmt auf einem Stövchen.',
    fuer: {Absicht.ruhe, Absicht.loslassen},
    pflanze: 'lavendel',
    quellen: [
      AktenQuelle('Wikipedia: Echter Lavendel', '$_w/Echter_Lavendel'),
    ],
  ),
  RaeucherStoff(
    id: 'lorbeer',
    name: 'Lorbeer',
    art: RaeucherArt.kraut,
    duft: 'Würzig, frisch',
    lehre: 'Er war dem Gott Apollo heilig und wird mit dem Orakel von Delphi '
        'verbunden. Man sagte ihm nach, dass er vor Zauber und Feuer '
        'schützt.',
    wann: 'Wenn du eine Frage klären möchtest.',
    fuer: {Absicht.schutz, Absicht.neubeginn},
    achtung: 'Trockene Blätter knistern und springen. Zerreib sie vorher.',
    quellen: [
      AktenQuelle('Wikipedia: Echter Lorbeer', '$_w/Echter_Lorbeer'),
    ],
  ),
  RaeucherStoff(
    id: 'mariengras',
    name: 'Mariengras',
    art: RaeucherArt.kraut,
    duft: 'Süß, nach Heu und Vanille',
    lehre: 'Viele indigene Völker Nordamerikas halten es heilig. Sie flechten '
        'es zu Zöpfen und räuchern damit.',
    wann: 'Zum Schluss einer Räucherung, für etwas Gutes.',
    fuer: {Absicht.dank, Absicht.neubeginn},
    quellen: [
      AktenQuelle('Wikipedia: Hierochloe odorata (englisch)',
          '$_en/Hierochloe_odorata'),
    ],
  ),
  RaeucherStoff(
    id: 'eisenkraut',
    name: 'Eisenkraut',
    art: RaeucherArt.kraut,
    duft: 'Zurückhaltend, nach Heu',
    lehre: 'Seit alter Zeit gilt es als heilige Pflanze. Man reinigte damit '
        'Opfersteine und Altäre.',
    wann: 'Vor einer Feier oder am Hausaltar.',
    fuer: {Absicht.klaeren, Absicht.dank},
    quellen: [
      AktenQuelle('Wikipedia: Echtes Eisenkraut', '$_w/Echtes_Eisenkraut'),
    ],
  ),
  RaeucherStoff(
    id: 'alant',
    name: 'Alant',
    art: RaeucherArt.kraut,
    duft: 'Warm, würzig, etwas bitter',
    lehre: 'In der Steiermark räucherte man am Heiligen Abend Stuben und '
        'Ställe mit Alant aus. Er sollte Dämonen abwehren.',
    wann: 'Zu Weihnachten und in dunklen Wochen.',
    fuer: {Absicht.schutz, Absicht.loslassen},
    achtung: 'Nicht bei einer Allergie gegen Korbblütler.',
    quellen: [AktenQuelle('Wikipedia: Echter Alant', '$_w/Echter_Alant')],
  ),
  RaeucherStoff(
    id: 'speik',
    name: 'Speik',
    art: RaeucherArt.kraut,
    duft: 'Erdig, tief, wie Baldrian',
    lehre: 'Eine kleine Pflanze der Alpen. Man nahm sie zum Räuchern, für '
        'Seife und gegen Motten.',
    wann: 'Am Abend, wenn der Tag nachhängt.',
    fuer: {Absicht.ruhe, Absicht.loslassen},
    achtung: 'Speik steht unter Schutz. Kauf ihn und pflück ihn nicht.',
    quellen: [AktenQuelle('Wikipedia: Echter Speik', '$_w/Echter_Speik')],
  ),
];

RaeucherStoff raeucherStoff(String id) =>
    raeucherStoffe.firstWhere((s) => s.id == id);

class MischungsTeil {
  const MischungsTeil(this.stoff, this.teile);
  final RaeucherStoff stoff;
  final int teile;
}

/// Mixture for an intention: a resin or wood as base, herbs for the rest.
///
/// [vorrat] are the ids somebody has at home; they come first. Without
/// [kohle] everything that needs charcoal is left out. Endangered plants are
/// only suggested if they are at home already.
List<MischungsTeil> mischeFuer(
  Absicht absicht, {
  Set<String> vorrat = const {},
  bool kohle = true,
}) {
  final passend = [
    for (final s in raeucherStoffe)
      if (s.fuer.contains(absicht) &&
          (kohle || !s.kohle) &&
          (vorrat.contains(s.id) || !_nurVorhanden.contains(s.id)))
        s,
  ];
  // Stable: what is at home first, the order of the list otherwise.
  final sortiert = [
    ...passend.where((s) => vorrat.contains(s.id)),
    ...passend.where((s) => !vorrat.contains(s.id)),
  ];
  final basis = sortiert.where((s) => s.art != RaeucherArt.kraut).take(1);
  final rest = sortiert.where((s) => s.art == RaeucherArt.kraut).take(2);
  return [
    for (final s in basis) MischungsTeil(s, 2),
    for (final s in rest) MischungsTeil(s, 1),
  ];
}

const _nurVorhanden = {'weisser_salbei', 'adlerholz', 'speik'};

/// What has to be true before anything is lit.
const raeucherPruefung = <String>[
  'Niemand im Raum hat Asthma, ist schwanger oder ein Baby.',
  'Tiere sind in einem anderen Zimmer. Vögel vertragen Rauch gar nicht.',
  'Die Schale ist feuerfest, mit Sand gefüllt und steht auf einem Stein oder '
      'Untersetzer.',
  'Vorhänge, Papier und trockene Zweige sind weit weg.',
  'Ich kann gleich danach gut lüften und bleibe die ganze Zeit dabei.',
];

const raeucherMelder = 'Rauchmelder können auslösen. Räucher sparsam und '
    'nicht direkt darunter. Hast du ihn abgedeckt, mach ihn sofort danach '
    'wieder frei.';

class RaeucherSchritt {
  const RaeucherSchritt(this.titel, this.text, this.sekunden, this.bild,
      this.bildText);
  final String titel;
  final String text;
  final int sekunden;

  /// Picture name in pages_extra/energie/raeuchern/.
  final String bild;
  final String bildText;

  String get datei => 'energie/raeuchern/$bild.webp';
}

/// The ritual in the right order for charcoal or without it.
List<RaeucherSchritt> raeucherRitual(
  Absicht absicht,
  List<MischungsTeil> mischung,
) {
  final namen = mischung.map((m) => m.stoff.name).join(', ');
  final kohle = mischung.any((m) => m.stoff.kohle);
  return [
    const RaeucherSchritt(
      'Ankommen',
      'Mach Musik und Bildschirme aus. Stell alles bereit und atme dreimal '
          'tief durch.',
      60,
      'schale',
      'Eine Räucherschale aus Ton mit Sand steht auf einer Steinplatte.',
    ),
    if (kohle)
      const RaeucherSchritt(
        'Kohle anzünden',
        'Halte die Kohle mit einer Zange und zünde sie am Rand an. Leg sie auf '
            'den Sand. Warte, bis sie überall grau ist, sonst riecht sie nach '
            'Rauch und nicht nach Harz.',
        300,
        'kohle',
        'Eine glühende Räucherkohle mit grauer Asche liegt im Sand.',
      )
    else
      const RaeucherSchritt(
        'Kräuter anglimmen',
        'Leg eine Prise in die Schale oder auf ein Räucherstövchen. In der '
            'Schale zündest du sie kurz an und bläst die Flamme sofort aus. '
            'Es soll nur glimmen.',
        90,
        'kraeuter',
        'Getrocknete Kräuter glimmen in einer Schale mit Sand.',
      ),
    RaeucherSchritt(
      'Auflegen',
      'Gib eine Messerspitze der Mischung auf: $namen. Sprich dazu laut oder '
          'leise: ${absicht.satz}',
      60,
      kohle ? 'kohle' : 'kraeuter',
      kohle
          ? 'Eine glühende Räucherkohle mit grauer Asche liegt im Sand.'
          : 'Getrocknete Kräuter glimmen in einer Schale mit Sand.',
    ),
    const RaeucherSchritt(
      'Durch den Raum gehen',
      'Trag die Schale mit einem Tuch oder Untersetzer langsam an den Wänden '
          'entlang und in die Ecken. Bleib weg von Vorhängen und Rauchmelder.',
      240,
      'schale',
      'Eine Räucherschale aus Ton mit Sand steht auf einer Steinplatte.',
    ),
    const RaeucherSchritt(
      'Nachspüren',
      'Stell die Schale ab und setz dich dazu. Schau dem Rauch zu.',
      120,
      'schale',
      'Eine Räucherschale aus Ton mit Sand steht auf einer Steinplatte.',
    ),
    const RaeucherSchritt(
      'Weit lüften',
      'Öffne die Fenster ganz. Der alte Rauch zieht hinaus, frische Luft '
          'kommt herein.',
      600,
      'lueften',
      'Ein weit geöffnetes Fenster mit Blick in den Garten.',
    ),
    const RaeucherSchritt(
      'Glut löschen',
      'Deck die Glut mit Sand zu. Nach einer Stunde prüfst du vorsichtig, ob '
          'alles kalt ist. Erst dann kommt der Rest in den Müll.',
      30,
      'schale',
      'Eine Räucherschale aus Ton mit Sand steht auf einer Steinplatte.',
    ),
  ];
}

class RaeucherKapitel {
  const RaeucherKapitel(this.titel, this.text, this.quellen, {this.bild});
  final String titel;
  final String text;
  final List<AktenQuelle> quellen;

  /// Key in raeuchernBilder.
  final String? bild;
}

const raeucherWissen = <RaeucherKapitel>[
  RaeucherKapitel(
    'Fünftausend Jahre Rauch',
    'Das älteste bekannte Räuchergefäß fand man in Qustul in Nubien, im '
        'heutigen Grenzland von Ägypten und Sudan. Es ist rund 5000 Jahre '
        'alt. In China räucherte man spätestens um 2000 vor Christus.',
    [AktenQuelle('Wikipedia: Incense (englisch)', '$_en/Incense')],
    bild: 'qustul',
  ),
  RaeucherKapitel(
    'Rauch in der Kirche',
    'In der katholischen Messe schwingt der Weihrauch im Fass an Ketten. Der '
        'aufsteigende Rauch steht für das Gebet, das nach oben geht.',
    [
      AktenQuelle('Wikipedia: Weihrauch', '$_w/Weihrauch'),
    ],
    bild: 'kirche',
  ),
  RaeucherKapitel(
    'Die zwölf Raunächte',
    'In den Nächten um den Jahreswechsel gingen Priester oder Bauern mit '
        'Rauch durch Haus und Stall. Berichte darüber gibt es schon von 1520 '
        'und 1534.',
    [AktenQuelle('Wikipedia: Rauhnacht', '$_w/Raunacht')],
  ),
  RaeucherKapitel(
    'Was der Rauch mit der Luft macht',
    'Beim Räuchern entsteht Feinstaub, und zwar deutlich mehr, als draußen '
        'erlaubt ist. Das Umweltbundesamt rät von Räucherstäbchen ab. In einer '
        'Langzeitstudie hatten Menschen, die sehr oft Rauch einatmeten, öfter '
        'Krebs in den oberen Atemwegen. Räucher darum selten, wenig und immer '
        'mit anschließendem Lüften.',
    [
      AktenQuelle(
          'Umweltbundesamt: Lüften gegen Staub',
          'https://www.umweltbundesamt.de/themen/'
              'lueften-ist-das-beste-mittel-gegen-staub'),
      AktenQuelle(
          'Wikipedia: Räucherstäbchen', '$_w/R%C3%A4ucherst%C3%A4bchen'),
    ],
  ),
];
