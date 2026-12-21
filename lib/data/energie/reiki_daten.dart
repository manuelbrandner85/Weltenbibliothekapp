// Reiki and the laying on of hands: the twelve positions of a full treatment,
// where the practice comes from and what studies found. Every source link was
// opened while writing.

import '../akten/akten_modell.dart';

enum ReikiBereich {
  ganz('Ganzer Körper'),
  kopf('Kopf und Hals'),
  rumpf('Brust und Bauch'),
  beine('Beine und Füße');

  const ReikiBereich(this.label);
  final String label;
}

class ReikiPosition {
  const ReikiPosition({
    required this.id,
    required this.name,
    required this.bereich,
    required this.selbst,
    required this.andere,
    this.schwebend = false,
  });

  final String id;
  final String name;
  final ReikiBereich bereich;

  /// How to place the hands on yourself and on somebody else.
  final String selbst;
  final String andere;

  /// For another person the hands stay above the body here.
  final bool schwebend;
}

/// Order from the head down to the feet, as in [reikiPositionenQuelle].
const reikiPositionen = <ReikiPosition>[
  ReikiPosition(
    id: 'augen',
    name: 'Augen und Stirn',
    bereich: ReikiBereich.kopf,
    selbst: 'Schließ die Augen. Leg beide Hände wie eine Schale über die '
        'Augen. Die Finger ruhen auf der Stirn. Drück nicht auf die Augen.',
    andere: 'Sitz hinter dem Kopf. Halte beide Hände wie eine Schale über die '
        'geschlossenen Augen. Die Finger liegen leicht auf den Wangenknochen. '
        'Drück nicht auf die Augen und lass die Nase frei.',
  ),
  ReikiPosition(
    id: 'schlaefen',
    name: 'Schläfen und Ohren',
    bereich: ReikiBereich.kopf,
    selbst: 'Leg die Handflächen links und rechts an die Schläfen. Die Finger '
        'zeigen nach oben. Lass die Schultern sinken.',
    andere: 'Leg die Handflächen weich an die Schläfen. Die Finger liegen vor '
        'den Ohren.',
  ),
  ReikiPosition(
    id: 'hinterkopf',
    name: 'Hinterkopf',
    bereich: ReikiBereich.kopf,
    selbst: 'Leg beide Hände an den Hinterkopf, dort wo er in den Nacken '
        'übergeht. Im Liegen ruht der Kopf in den Händen.',
    andere: 'Schieb die Hände langsam unter den Kopf. Er ruht schwer in deinen '
        'Handflächen, die Fingerspitzen berühren den Nacken.',
  ),
  ReikiPosition(
    id: 'hals',
    name: 'Hals',
    bereich: ReikiBereich.kopf,
    selbst: 'Leg eine Hand locker an den Hals und die andere darunter auf das '
        'Brustbein. Drück nicht auf die Kehle.',
    andere: 'Halte die Hände wie ein kleines Dach über den Hals, ohne ihn zu '
        'berühren. Viele Menschen sind hier empfindlich.',
    schwebend: true,
  ),
  ReikiPosition(
    id: 'herz',
    name: 'Herz',
    bereich: ReikiBereich.rumpf,
    selbst: 'Leg beide Hände nebeneinander auf die Mitte der Brust. Spür, wie '
        'sich der Brustkorb hebt und senkt.',
    andere: 'Halte die Hände über das Brustbein. Berühre diese Stelle nur, '
        'wenn ihr es vorher abgesprochen habt.',
    schwebend: true,
  ),
  ReikiPosition(
    id: 'rippen',
    name: 'Untere Rippen',
    bereich: ReikiBereich.rumpf,
    selbst: 'Leg die Hände links und rechts auf die unteren Rippen. Beim '
        'Einatmen gehen sie ein wenig auseinander.',
    andere: 'Sitz an der Seite. Leg beide Hände nebeneinander auf die unteren '
        'Rippen, zuerst auf einer Seite. Nach der halben Zeit wechselst du.',
  ),
  ReikiPosition(
    id: 'taille',
    name: 'Oberbauch',
    bereich: ReikiBereich.rumpf,
    selbst: 'Leg beide Hände unter den Rippen quer über den Bauch, sodass sich '
        'die Fingerspitzen fast berühren.',
    andere: 'Leg die Hände hintereinander quer über die Taille, unterhalb der '
        'Rippen. Nur das Gewicht der Hände, kein Druck.',
  ),
  ReikiPosition(
    id: 'becken',
    name: 'Beckenknochen',
    bereich: ReikiBereich.rumpf,
    selbst: 'Leg je eine Hand auf den vorderen Beckenknochen, links und '
        'rechts. Lass den Bauch weich.',
    andere: 'Leg je eine Hand außen auf den Beckenknochen. Frag vorher, ob das '
        'angenehm ist.',
  ),
  ReikiPosition(
    id: 'unterbauch',
    name: 'Unterbauch',
    bereich: ReikiBereich.rumpf,
    selbst: 'Leg beide Hände übereinander auf den Bauch unterhalb des Nabels. '
        'Atme bis dorthin.',
    andere: 'Halte die Hände mit etwas Abstand über den Unterbauch. Hier wird '
        'nicht berührt. Viele lassen diese Stelle ganz aus.',
    schwebend: true,
  ),
  ReikiPosition(
    id: 'knie',
    name: 'Knie',
    bereich: ReikiBereich.beine,
    selbst: 'Setz dich bequem hin. Leg auf jedes Knie eine Hand.',
    andere: 'Leg auf jedes Knie eine Hand. Stütz dich nicht ab.',
  ),
  ReikiPosition(
    id: 'knoechel',
    name: 'Knöchel',
    bereich: ReikiBereich.beine,
    selbst: 'Zieh die Füße heran und umfasse beide Knöchel mit den Händen.',
    andere: 'Setz dich ans Fußende und umfasse beide Knöchel leicht.',
  ),
  ReikiPosition(
    id: 'fuesse',
    name: 'Fußsohlen',
    bereich: ReikiBereich.beine,
    selbst: 'Leg die Hände an die Fußsohlen. Geht das nicht bequem, nimm '
        'einen Fuß nach dem anderen.',
    andere: 'Leg die Handflächen an beide Fußsohlen. So endet die '
        'Behandlung. Löse die Hände danach ganz langsam.',
  ),
];

List<ReikiPosition> reikiFuer(ReikiBereich b) => b == ReikiBereich.ganz
    ? reikiPositionen
    : [
        for (final p in reikiPositionen)
          if (p.bereich == b) p,
      ];

const reikiMinuten = <int>[1, 2, 3, 5];

const reikiPositionenQuelle = AktenQuelle(
    'Integrative Healthcare: Reiki Hand Positions (englisch)',
    'https://www.integrativehealthcare.org/mt/reiki-hand-positions/');

const reikiRegeln = <String>[
  'Ärgere dich nicht.',
  'Sorge dich nicht.',
  'Sei dankbar.',
  'Arbeite eifrig.',
  'Sei freundlich zu allen.',
];

const _wikiReiki =
    AktenQuelle('Wikipedia: Reiki', 'https://de.wikipedia.org/wiki/Reiki');

class ReikiKapitel {
  const ReikiKapitel(this.titel, this.text, this.quellen, {this.bild});
  final String titel;
  final String text;
  final List<AktenQuelle> quellen;

  /// Key in reikiBilder.
  final String? bild;
}

const reikiKapitel = <ReikiKapitel>[
  ReikiKapitel(
    'Mikao Usui',
    'Reiki kommt aus Japan. Mikao Usui wurde 1865 geboren. Auf seinem '
        'Gedenkstein steht, dass er auf dem Berg Kurama 21 Tage fastete und '
        'dort seine Einsicht hatte. Danach eröffnete er in Tokio eine Praxis '
        'und unterrichtete nach derselben Inschrift über 2000 Menschen. Er '
        'starb am 9. März 1926.',
    [
      _wikiReiki,
      AktenQuelle('Wikipedia: Mikao Usui (englisch)',
          'https://en.wikipedia.org/wiki/Mikao_Usui'),
    ],
    bild: 'usui',
  ),
  ReikiKapitel(
    'Chujiro Hayashi',
    'Hayashi war Arzt bei der Marine und lernte in den 1920er Jahren bei '
        'Usui. Auf ihn gehen die zwölf Handpositionen einer Vollbehandlung '
        'zurück. In seinem Haus in Tokio arbeiteten 20 Behandler an zehn '
        'Liegen, immer zu zweit an einem Menschen.',
    [
      _wikiReiki,
      AktenQuelle('Wikipedia: Chujiro Hayashi (englisch)',
          'https://en.wikipedia.org/wiki/Chujiro_Hayashi'),
    ],
    bild: 'hayashi',
  ),
  ReikiKapitel(
    'Hawayo Takata',
    'Takata wurde 1900 auf Hawaii geboren und lernte bei Hayashi in Tokio. '
        'Durch sie kam Reiki in den Westen. Sie bildete 22 Meister aus. 1981 '
        'erreichte Reiki über Deutschland auch Europa.',
    [
      _wikiReiki,
      AktenQuelle('Wikipedia: Hawayo Takata (englisch)',
          'https://en.wikipedia.org/wiki/Hawayo_Takata'),
    ],
  ),
  ReikiKapitel(
    'Handauflegen im Christentum',
    'Viel älter ist das Handauflegen in der Bibel. Mose legt Josua die Hände '
        'auf, um ihm sein Amt zu geben. Jesus legt Kranken die Hände auf, und '
        'die frühen Christen führten das fort. Bis heute gehört die Geste zu '
        'Taufe, Konfirmation, Trauung und Weihe.',
    [
      AktenQuelle('Wikipedia: Handauflegung',
          'https://de.wikipedia.org/wiki/Handauflegung'),
      AktenQuelle('Wikipedia: Laying on of hands (englisch)',
          'https://en.wikipedia.org/wiki/Laying_on_of_hands'),
    ],
    bild: 'weihe',
  ),
  ReikiKapitel(
    'Therapeutic Touch',
    'In den 1970er Jahren entwickelten die Pflegeprofessorin Dolores Krieger '
        'und Dora Kunz in den USA diese Methode. Die Hände bewegen sich '
        'meist wenige Zentimeter über dem Körper. Wer so arbeitet, sagt: Ich '
        'spüre das Energiefeld des Menschen.',
    [
      AktenQuelle('Wikipedia: Therapeutic touch (englisch)',
          'https://en.wikipedia.org/wiki/Therapeutic_touch'),
    ],
  ),
];

const reikiStudien = <ReikiKapitel>[
  ReikiKapitel(
    'Hilft Reiki gegen Krankheiten?',
    'Das US-Gesundheitsinstitut NCCIH schreibt: Für keinen '
        'gesundheitlichen Zweck ist klar gezeigt, dass Reiki wirkt. Eine '
        'Übersicht von 2008 über neun Studien fand die Belege nicht '
        'ausreichend. Eine Cochrane-Übersicht von 2015 zu Angst und '
        'Depression fand nur drei Studien und konnte weder Nutzen noch '
        'Schaden feststellen.',
    [
      AktenQuelle(
          'NCCIH: Reiki (englisch)', 'https://www.nccih.nih.gov/health/reiki'),
      AktenQuelle('Lee, Pittler, Ernst 2008 (englisch)',
          'https://pubmed.ncbi.nlm.nih.gov/18410352/'),
      AktenQuelle('Cochrane 2015: Joyce, Herbison (englisch)',
          'https://pubmed.ncbi.nlm.nih.gov/25835541/'),
    ],
  ),
  ReikiKapitel(
    'Lässt sich das Energiefeld spüren?',
    'Die Schülerin Emily Rosa prüfte das 1998. 21 geübte Behandler sollten '
        'ohne hinzusehen sagen, über welcher ihrer Hände eine fremde Hand '
        'war. Sie lagen in 123 von 280 Versuchen richtig. Das sind 44 von '
        '100, also nicht mehr als beim Raten.',
    [
      AktenQuelle('Rosa und andere 1998, JAMA (englisch)',
          'https://pubmed.ncbi.nlm.nih.gov/9533499/'),
    ],
  ),
];
