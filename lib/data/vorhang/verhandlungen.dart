// Negotiation simulator (Vorhang): situations with numbers, the moves the
// reader can make and the hard tactics of the other side. The rules that turn
// a move into a reaction live in lib/services/verhandlung_engine.dart.
// Background: Harvard concept (Fisher/Ury) and the lesson 'verhandeln'.

/// What the other side does to put pressure on you.
enum GegenTyp { anker, zeitdruck, gutBoese, schweigen, fair }

/// Everything the reader can do in one round.
enum ZugArt {
  fragen,
  kriterium,
  eigenesAngebot,
  schweigen,
  planB,
  entgegenkommen,
  druck,
  annehmen,
  aussteigen,
}

/// One move as the reader sees it.
class Zug {
  const Zug({
    required this.art,
    required this.label,
    required this.sagst,
    required this.erklaerung,
    required this.wirkung,
    required this.vertrauen,
    this.lektion,
  });

  final ZugArt art;
  final String label;

  /// What you say when you choose it.
  final String sagst;

  /// Short note after the move: why it works or not.
  final String erklaerung;

  /// Share of the remaining room the other side gives up (before modifiers).
  final double wirkung;

  /// Change of trust (0..100).
  final int vertrauen;

  /// Index of the matching lesson in 'verhandeln'.
  final int? lektion;
}

/// Id of the lesson 'Verhandeln wie Profis' in alleLehren.
const verhandelnLehreId = 'verhandeln';

/// Lesson indices in 'verhandeln'.
class VerhandelnLektion {
  static const menschen = 0;
  static const interessen = 1;
  static const optionen = 2;
  static const kriterien = 3;
  static const alternative = 4;
  static const anker = 5;
  static const schweigen = 6;
  static const harteTaktiken = 7;
}

const verhandlungsZuege = <Zug>[
  Zug(
    art: ZugArt.fragen,
    label: 'Nach dem Warum fragen',
    sagst: 'Was ist Ihnen dabei eigentlich wichtig?',
    erklaerung: 'Wer nach Gründen fragt, findet Spielraum. Das Gegenüber '
        'fühlt sich gehört und gibt eher etwas nach.',
    wirkung: 0.15,
    vertrauen: 10,
    lektion: VerhandelnLektion.interessen,
  ),
  Zug(
    art: ZugArt.kriterium,
    label: 'Neutralen Maßstab nennen',
    sagst: 'Lass uns schauen, was in vergleichbaren Fällen üblich ist.',
    erklaerung: 'Ein Maßstab von außen (Marktpreis, Tabelle, Vergleich) nimmt '
        'dem Streit die Schärfe. Niemand muss nachgeben, man folgt einer '
        'fairen Regel.',
    wirkung: 0.3,
    vertrauen: 5,
    lektion: VerhandelnLektion.kriterien,
  ),
  Zug(
    art: ZugArt.eigenesAngebot,
    label: 'Eigenes Angebot nennen',
    sagst: 'Mein Vorschlag ist {ziel}, und zwar aus diesen Gründen ...',
    erklaerung: 'Ein ehrgeiziges, begründetes Angebot setzt einen Gegen-Anker. '
        'Die Mitte verschiebt sich zu deinen Gunsten.',
    wirkung: 0.35,
    vertrauen: -3,
    lektion: VerhandelnLektion.anker,
  ),
  Zug(
    art: ZugArt.schweigen,
    label: 'Schweigen und abwarten',
    sagst: '(Du sagst nichts und schaust ruhig.)',
    erklaerung: 'Stille hält kaum jemand aus. Oft füllt das Gegenüber sie mit '
        'einem besseren Angebot.',
    wirkung: 0.25,
    vertrauen: 0,
    lektion: VerhandelnLektion.schweigen,
  ),
  Zug(
    art: ZugArt.planB,
    label: 'Plan B ruhig erwähnen',
    sagst: 'Ich habe auch eine andere Möglichkeit, aber ich würde gern mit '
        'Ihnen einig werden.',
    erklaerung: 'Wer eine gute Alternative hat, muss nicht alles annehmen. '
        'Ruhig gesagt wirkt das stärker als jede Drohung.',
    wirkung: 0.3,
    vertrauen: -5,
    lektion: VerhandelnLektion.alternative,
  ),
  Zug(
    art: ZugArt.entgegenkommen,
    label: 'Ein Stück entgegenkommen',
    sagst: 'Ich komme Ihnen entgegen: {dein}. Kommen Sie mir auch entgegen?',
    erklaerung: 'Ein Zugeständnis gegen ein Zugeständnis schafft Vertrauen. '
        'Gib aber nie etwas, ohne etwas zurückzubekommen.',
    wirkung: 0.2,
    vertrauen: 12,
    lektion: VerhandelnLektion.optionen,
  ),
  Zug(
    art: ZugArt.druck,
    label: 'Druck machen',
    sagst: 'Entweder Sie gehen jetzt runter, oder wir sind fertig!',
    erklaerung: 'Druck bringt manchmal kurz etwas, kostet aber viel Vertrauen. '
        'Wird es zu viel, bricht das Gegenüber ab.',
    wirkung: 0.4,
    vertrauen: -25,
    lektion: VerhandelnLektion.menschen,
  ),
  Zug(
    art: ZugArt.annehmen,
    label: 'Angebot annehmen',
    sagst: 'Einverstanden, so machen wir es.',
    erklaerung: 'Ihr seid euch einig.',
    wirkung: 0,
    vertrauen: 5,
  ),
  Zug(
    art: ZugArt.aussteigen,
    label: 'Aussteigen, Plan B nehmen',
    sagst: 'Danke, aber so passt es für mich nicht.',
    erklaerung: 'Nein sagen ist erlaubt. Wenn das Angebot schlechter ist als '
        'dein Plan B, ist Aussteigen die richtige Wahl.',
    wirkung: 0,
    vertrauen: 0,
    lektion: VerhandelnLektion.alternative,
  ),
];

Zug zugFuer(ZugArt art) => verhandlungsZuege.firstWhere((z) => z.art == art);

/// One situation to practise.
class Verhandlung {
  const Verhandlung({
    required this.id,
    required this.titel,
    required this.lage,
    required this.rolle,
    required this.gegenueber,
    required this.typ,
    required this.taktik,
    required this.taktikErklaerung,
    required this.einheit,
    required this.duWillstMehr,
    required this.start,
    required this.ziel,
    required this.grenze,
    required this.gegenGrenze,
    required this.schritt,
    required this.planB,
    required this.eroeffnung,
    required this.saetze,
    required this.massstab,
    this.maxRunden = 6,
  });

  final String id;
  final String titel;

  /// One line for the list.
  final String lage;

  /// Who you are and what it is about.
  final String rolle;

  /// Who sits across from you.
  final String gegenueber;
  final GegenTyp typ;

  /// Name of the hard tactic of the other side.
  final String taktik;

  /// How to see it and what helps against it.
  final String taktikErklaerung;

  /// Unit shown after numbers, e.g. '€' or 'Tage'.
  final String einheit;

  /// True when a higher number is better for you (salary, selling).
  final bool duWillstMehr;

  /// First offer of the other side.
  final int start;

  /// What you hope for.
  final int ziel;

  /// Your walk-away point: worse than this and Plan B is better.
  final int grenze;

  /// Hidden limit of the other side.
  final int gegenGrenze;

  /// Offers move in steps of this size.
  final int schritt;

  /// Your best alternative, in words.
  final String planB;

  /// First sentence of the other side.
  final String eroeffnung;

  /// Lines of the other side, used round by round.
  final List<String> saetze;

  /// Neutral yardstick you can name.
  final String massstab;
  final int maxRunden;
}

const verhandlungen = <Verhandlung>[
  Verhandlung(
    id: 'gehalt',
    titel: 'Mehr Gehalt',
    lage: 'Jahresgespräch mit deiner Chefin',
    rolle: 'Du arbeitest seit drei Jahren im Betrieb und hast zusätzliche '
        'Aufgaben übernommen. Heute geht es um dein Gehalt.',
    gegenueber: 'Frau Berger, Abteilungsleitung',
    typ: GegenTyp.schweigen,
    taktik: 'Schweigen',
    taktikErklaerung: 'Frau Berger sagt nach deinem Satz lange nichts. Viele '
        'reden dann weiter und senken ihre Forderung von selbst. Halte die '
        'Stille aus und wiederhole notfalls ruhig deine Gründe.',
    einheit: '€ brutto im Monat',
    duWillstMehr: true,
    start: 3200,
    ziel: 3800,
    grenze: 3400,
    gegenGrenze: 3650,
    schritt: 50,
    planB: 'Ein anderes Unternehmen hat dir 3.400 € angeboten.',
    eroeffnung: 'Wir haben dieses Jahr nicht viel Spielraum. Ich dachte an '
        '3.200 €.',
    saetze: [
      '(Frau Berger schaut auf ihre Unterlagen und schweigt.)',
      'Hm. Ich höre zu.',
      '(Eine lange Pause.)',
      'Das Budget ist eben knapp.',
    ],
    massstab: 'Der Gehaltsspiegel für deinen Beruf in deiner Region',
  ),
  Verhandlung(
    id: 'auto',
    titel: 'Gebrauchtwagen kaufen',
    lage: 'Ein Kombi beim Händler, acht Jahre alt',
    rolle: 'Du suchst ein Auto für die Familie. Der Kombi gefällt dir, aber '
        'der Preis wirkt hoch.',
    gegenueber: 'Herr Krause, Autohändler',
    typ: GegenTyp.anker,
    taktik: 'Anker',
    taktikErklaerung: 'Herr Krause nennt zuerst einen hohen Preis. Jede '
        'Zahl danach wirkt im Vergleich günstig. Nach Tversky und Kahneman '
        'heißt das Anker-Effekt. Hilfe: an einem neutralen Maßstab festhalten '
        'und selbst früh eine eigene Zahl nennen.',
    einheit: '€',
    duWillstMehr: false,
    start: 9800,
    ziel: 8000,
    grenze: 8800,
    gegenGrenze: 8300,
    schritt: 100,
    planB: 'Ein ähnliches Auto steht privat für 8.800 € im Netz.',
    eroeffnung: 'Neu hat der 32.000 € gekostet. Für 9.800 € ist das ein '
        'Schnäppchen.',
    saetze: [
      'Bedenken Sie, was der neu gekostet hat.',
      'Bei dem Zustand ist das wirklich fair.',
      'Ich habe schon sehr knapp kalkuliert.',
      'Na gut, weil Sie es sind.',
    ],
    massstab: 'Die Preise vergleichbarer Autos in Online-Börsen',
  ),
  Verhandlung(
    id: 'miete',
    titel: 'Miete für eine Wohnung',
    lage: 'Besichtigung, viele Interessenten',
    rolle: 'Du suchst eine Zwei-Zimmer-Wohnung. Diese passt gut, die Miete '
        'liegt aber über dem, was im Viertel üblich ist.',
    gegenueber: 'Herr Lange, Vermieter',
    typ: GegenTyp.zeitdruck,
    taktik: 'Zeitdruck',
    taktikErklaerung: 'Herr Lange sagt, dass andere schon warten und du '
        'sofort entscheiden musst. Zeitdruck soll verhindern, dass du '
        'nachdenkst oder vergleichst. Hilfe: ruhig bleiben, um Bedenkzeit '
        'bitten und deinen Plan B kennen.',
    einheit: '€ kalt im Monat',
    duWillstMehr: false,
    start: 1150,
    ziel: 980,
    grenze: 1080,
    gegenGrenze: 1030,
    schritt: 10,
    planB: 'Du kannst noch ein halbes Jahr in deiner jetzigen Wohnung bleiben.',
    eroeffnung: '1.150 € kalt. Ich brauche heute eine Antwort, hinter Ihnen '
        'warten noch zwanzig Leute.',
    saetze: [
      'Die nächste Besichtigung ist in zehn Minuten.',
      'Ich kann Ihnen das nicht lange freihalten.',
      'Sagen Sie mir einfach jetzt Ja oder Nein.',
    ],
    massstab: 'Der örtliche Mietspiegel für vergleichbare Wohnungen',
    maxRunden: 5,
  ),
  Verhandlung(
    id: 'fahrrad',
    titel: 'Fahrrad verkaufen',
    lage: 'Ein Paar will dein altes Rad kaufen',
    rolle: 'Du verkaufst dein gepflegtes Trekkingrad. Ein Paar ist zur '
        'Probefahrt gekommen.',
    gegenueber: 'Tom und Sara, Käufer',
    typ: GegenTyp.gutBoese,
    taktik: 'Guter und böser Polizist',
    taktikErklaerung: 'Tom ist streng und abwertend, Sara ist freundlich und '
        'scheint auf deiner Seite. Das Wechselspiel soll dich dazu bringen, '
        'der Netten ein Zugeständnis zu machen. Hilfe: beide als ein Team '
        'sehen und auf die Sache schauen, nicht auf die Stimmung.',
    einheit: '€',
    duWillstMehr: true,
    start: 250,
    ziel: 450,
    grenze: 330,
    gegenGrenze: 410,
    schritt: 10,
    planB: 'Auf einer Kleinanzeigen-Seite bekommst du etwa 330 €.',
    eroeffnung: 'Tom: „250 €, mehr ist das alte Ding nicht wert.“',
    saetze: [
      'Sara: „Ach Tom, sei nicht so. Wir finden schon eine Lösung.“',
      'Tom: „Die Bremsen sind auch schon ziemlich abgefahren.“',
      'Sara: „Mir gefällt das Rad wirklich. Kommst du uns etwas entgegen?“',
      'Tom: „Ich habe keine Lust, hier ewig zu stehen.“',
    ],
    massstab: 'Die Preise ähnlicher Räder auf Kleinanzeigen-Seiten',
  ),
  Verhandlung(
    id: 'frist',
    titel: 'Streit im Team',
    lage: 'Die Teamleitung will das Projekt früher fertig haben',
    rolle: 'Dein Team hat zu wenig Zeit für ein Projekt. Die Teamleitung will '
        'nur wenig Aufschub geben. Ihr wollt beide, dass es gut wird.',
    gegenueber: 'Jonas, Teamleitung',
    typ: GegenTyp.fair,
    taktik: 'Keine harte Taktik',
    taktikErklaerung: 'Jonas spielt fair. Hier geht es darum, gemeinsam eine '
        'Lösung zu finden, ohne die Zusammenarbeit zu beschädigen. Druck '
        'schadet hier mehr, als er nützt.',
    einheit: 'Tage Aufschub',
    duWillstMehr: true,
    start: 3,
    ziel: 10,
    grenze: 5,
    gegenGrenze: 8,
    schritt: 1,
    planB: 'Ihr gebt einen Teil an ein anderes Team ab, das bringt '
        'etwa 5 Tage.',
    eroeffnung: 'Ich kann euch drei Tage mehr geben. Der Kunde wartet schon.',
    saetze: [
      'Ich verstehe euch. Ich muss es aber auch dem Kunden erklären.',
      'Was bräuchtet ihr genau, damit es klappt?',
      'Lass uns eine Lösung finden, mit der alle leben können.',
    ],
    massstab: 'Die Zeit, die ähnliche Projekte bisher gebraucht haben',
  ),
  Verhandlung(
    id: 'handwerker',
    titel: 'Angebot vom Handwerker',
    lage: 'Ein neues Bad, das Angebot ist hoch',
    rolle: 'Du lässt dein Bad erneuern. Der Betrieb macht gute Arbeit, das '
        'Angebot ist aber teurer als erwartet.',
    gegenueber: 'Frau Wolf, Meisterin',
    typ: GegenTyp.zeitdruck,
    taktik: 'Zeitdruck',
    taktikErklaerung: 'Frau Wolf sagt, der Preis gilt nur, wenn du diese '
        'Woche zusagst. Echte Fristen gibt es, oft sind sie aber gemacht. '
        'Hilfe: nachfragen, warum, und ein zweites Angebot einholen.',
    einheit: '€',
    duWillstMehr: false,
    start: 4200,
    ziel: 3400,
    grenze: 3900,
    gegenGrenze: 3650,
    schritt: 50,
    planB: 'Ein anderer Betrieb hat 3.900 € angeboten, kann aber erst später.',
    eroeffnung: '4.200 €. Das gilt aber nur, wenn Sie diese Woche zusagen, '
        'danach sind wir ausgebucht.',
    saetze: [
      'Mein Kalender füllt sich schnell.',
      'Ich habe noch zwei andere Kunden, die warten.',
      'Bis Freitag muss ich es wissen.',
    ],
    massstab: 'Ein zweites Angebot und übliche Preise je Quadratmeter',
    maxRunden: 5,
  ),
];

/// Sources shown on the result page.
class VerhandlungQuelle {
  const VerhandlungQuelle(this.text, this.link);
  final String text;
  final String link;
}

const verhandlungQuellen = <VerhandlungQuelle>[
  VerhandlungQuelle(
    'Roger Fisher, William Ury: Getting to Yes (Das Harvard-Konzept), 1981',
    'https://www.pon.harvard.edu/tag/getting-to-yes/',
  ),
  VerhandlungQuelle(
    'Amos Tversky, Daniel Kahneman: Judgment under Uncertainty, Science 1974 '
        '(Anker-Effekt)',
    'https://doi.org/10.1126/science.185.4157.1124',
  ),
];
