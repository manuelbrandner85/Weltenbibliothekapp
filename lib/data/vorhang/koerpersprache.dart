// Body signs: what they can mean, what they do not prove, and where that is
// known from. Pictures from Darwin's book of 1872, the others are made with AI.

import '../akten/akten_modell.dart';

class KoerperZeichen {
  const KoerperZeichen({
    required this.id,
    required this.name,
    required this.gruppe,
    required this.kurz,
    required this.kann,
    required this.grenze,
    required this.tipp,
    required this.quelle,
    this.bild,
    this.kiText = '',
  });

  final String id;
  final String name;
  final String gruppe;

  /// What you see.
  final String kurz;

  /// What it can mean.
  final List<String> kann;

  /// What you cannot conclude from it.
  final String grenze;
  final String tipp;
  final AktenQuelle quelle;

  /// Historic picture; otherwise an AI picture with [kiText] as caption.
  final AktenBild? bild;
  final String kiText;

  String get datei => bild?.datei ?? 'vorhang/koerper_$id.webp';
}

const _darwin = 'Charles Darwin, „The Expression of the Emotions“, 1872';
const _tafel =
    'https://commons.wikimedia.org/wiki/File:Expression_of_the_Emotions_Plate_';

const darwinBuch = AktenQuelle(
    'Charles Darwin, Der Ausdruck der Gemütsbewegungen, 1872 (englisch)',
    'https://www.gutenberg.org/ebooks/1227');

const koerperGruppen = [
  'Gesicht',
  'Augen',
  'Hände',
  'Körperhaltung',
  'Stimme',
  'Berührung',
  'Raum',
];

const koerperZeichen = [
  KoerperZeichen(
    id: 'mikro',
    name: 'Kurze Gesichtsausdrücke',
    gruppe: 'Gesicht',
    kurz: 'Für einen Moment huscht ein Gefühl über das Gesicht.',
    kann: [
      'Ein Mundwinkel geht kurz hoch. Das kann Spott oder Verachtung sein.',
      'Die Stirn zieht sich zusammen. Vielleicht ärgert sich jemand, vielleicht denkt er nur nach.',
    ],
    grenze:
        'Du siehst höchstens ein Gefühl und nie seinen Grund. Wer Angst hat, dass man ihm nicht glaubt, sieht genauso aus wie jemand, der Angst hat aufzufliegen.',
    tipp: 'Frag nach, statt zu raten: „Wie siehst du das?“',
    quelle: AktenQuelle('Wikipedia, Mikroexpression',
        'https://de.wikipedia.org/wiki/Mikroexpression'),
    bild: AktenBild(
      datei: 'vorhang/gefuehl_hohn.webp',
      breite: 650,
      hoehe: 760,
      text:
          'Die Oberlippe hebt sich auf einer Seite. Darwin zeigte das Bild als Beispiel für Hohn.',
      herkunft: 'Oscar Gustave Rejlander, $_darwin, gemeinfrei',
      url: '${_tafel}IV.png',
    ),
  ),
  KoerperZeichen(
    id: 'laecheln',
    name: 'Echtes Lächeln',
    gruppe: 'Gesicht',
    kurz: 'Neben dem Mund lächeln auch die Augen mit.',
    kann: [
      'Bei echter Freude heben sich oft die Wangen, und neben den Augen entstehen kleine Falten.',
      'Lächelt nur der Mund, ist es häufig ein höfliches Lächeln. Das ist nichts Schlechtes.',
    ],
    grenze:
        'Lange hieß es, dieses Lächeln könne man nicht spielen. Versuche zeigten, dass es vielen Menschen doch gelingt. Ein schönes Lächeln ist also kein Beweis.',
    tipp: 'Probier es vor dem Spiegel. Danach kannst du unten das Quiz machen.',
    quelle: AktenQuelle('Wikipedia, Smile (englisch)',
        'https://en.wikipedia.org/wiki/Smile'),
    bild: AktenBild(
      datei: 'vorhang/laecheln_echt.webp',
      breite: 602,
      hoehe: 760,
      text:
          'Dieser Mann lächelte wirklich. Der Arzt Duchenne de Boulogne fotografierte ihn in den 1850er Jahren.',
      herkunft: 'Duchenne de Boulogne, $_darwin, gemeinfrei',
      url: '${_tafel}III.png',
    ),
  ),
  KoerperZeichen(
    id: 'nase',
    name: 'Naserümpfen',
    gruppe: 'Gesicht',
    kurz: 'Die Nase kräuselt sich, die Oberlippe geht hoch.',
    kann: [
      'So sehen Menschen oft aus, wenn sie etwas eklig finden.',
      'Auch ein Vorschlag kann diesen Ausdruck auslösen.',
    ],
    grenze:
        'Manchen kitzelt einfach die Nase, oder die Sonne blendet. Ein einzelner Moment sagt wenig.',
    tipp: 'Sag ruhig: „Du wirkst nicht überzeugt. Was stört dich?“',
    quelle: darwinBuch,
    bild: AktenBild(
      datei: 'vorhang/gefuehl_ekel.webp',
      breite: 414,
      hoehe: 760,
      text:
          'Der Fotograf Rejlander stellte für Darwins Buch selbst Ekel dar.',
      herkunft: 'Oscar Gustave Rejlander, $_darwin, gemeinfrei',
      url: '${_tafel}V.png',
    ),
  ),
  KoerperZeichen(
    id: 'blick',
    name: 'Blickkontakt',
    gruppe: 'Augen',
    kurz: 'Wie lange sich zwei Menschen in die Augen sehen.',
    kann: [
      'Ein ruhiger Blick zeigt oft, dass jemand zuhört.',
      'Langes Anstarren empfinden viele als unangenehm.',
      'Wer überlegt, schaut häufig weg. So kann er besser nachdenken.',
    ],
    grenze:
        'Wegschauen ist kein Zeichen für eine Lüge. Schüchterne und autistische Menschen meiden Blicke oft. In Japan gilt es als höflich, vor Älteren den Blick zu senken.',
    tipp: 'Schau so lange hin, wie es sich für euch beide gut anfühlt.',
    quelle: AktenQuelle('Wikipedia, Eye contact (englisch)',
        'https://en.wikipedia.org/wiki/Eye_contact'),
    kiText:
        'Nachgestellt mit KI: Zwei Menschen sitzen sich gegenüber und sehen sich an.',
  ),
  KoerperZeichen(
    id: 'pupille',
    name: 'Große Pupillen',
    gruppe: 'Augen',
    kurz: 'Die schwarze Mitte des Auges wird weiter.',
    kann: [
      'Meistens ist es einfach dunkler geworden.',
      'Pupillen werden auch größer, wenn jemand angestrengt nachdenkt oder aufgeregt ist.',
    ],
    grenze:
        'Ob jemand dich mag, kannst du daran nicht ablesen. Auch Augentropfen und manche Medikamente machen die Pupillen groß.',
    tipp:
        'Sind die Pupillen plötzlich verschieden groß, etwa nach einem Sturz, ist das ein Notfall. Ruf dann die 112.',
    quelle: AktenQuelle('Wikipedia, Pupillary response (englisch)',
        'https://en.wikipedia.org/wiki/Pupillary_response'),
    kiText:
        'Nachgestellt mit KI: Ein Auge aus der Nähe mit weiter Pupille.',
  ),
  KoerperZeichen(
    id: 'blickrichtung',
    name: 'Nach oben schauen',
    gruppe: 'Augen',
    kurz: 'Die Augen wandern beim Antworten zur Seite oder nach oben.',
    kann: [
      'Viele Menschen schauen weg, wenn sie sich an etwas erinnern oder rechnen.',
    ],
    grenze:
        'Es heißt oft, ein Blick nach rechts oben verrate eine Lüge. Ein Team um Richard Wiseman prüfte das 2012 in drei Untersuchungen und fand keinen Zusammenhang.',
    tipp: 'Vergiss die Richtung und hör lieber auf den Inhalt.',
    quelle: AktenQuelle('Wiseman und andere, 2012 (englisch)',
        'https://pmc.ncbi.nlm.nih.gov/articles/PMC3394779'),
    kiText:
        'Nachgestellt mit KI: Eine Frau schaut beim Nachdenken nach oben.',
  ),
  KoerperZeichen(
    id: 'handflaechen',
    name: 'Offene Hände',
    gruppe: 'Hände',
    kurz: 'Beim Sprechen sind die Handflächen zu sehen.',
    kann: [
      'Offene Hände wirken auf viele einladend.',
      'Zeigen die Handflächen nach unten, wirkt es eher wie „Ruhe bitte“.',
    ],
    grenze:
        'Wer das weiß, kann es üben. Auch ein Betrüger kann offene Hände zeigen.',
    tipp: 'Lass deine Hände beim Sprechen einfach mitreden.',
    quelle: AktenQuelle('Wikipedia, Gestik',
        'https://de.wikipedia.org/wiki/Gestik'),
    kiText:
        'Nachgestellt mit KI: Eine Person spricht mit offenen Händen am Tisch.',
  ),
  KoerperZeichen(
    id: 'kirchturm',
    name: 'Fingerspitzen aneinander',
    gruppe: 'Hände',
    kurz: 'Die Finger beider Hände bilden ein kleines Dach.',
    kann: [
      'Viele machen das, wenn sie ruhig zuhören oder nachdenken.',
      'Auf andere wirkt es oft sicher und überlegt.',
    ],
    grenze:
        'Es kann auch nur eine Gewohnheit sein. Ob jemand recht hat, steht nicht in seinen Fingern.',
    tipp: 'Wenn du nicht weißt, wohin mit den Händen, ist das eine gute Haltung.',
    quelle: AktenQuelle('Wikipedia, Merkel-Raute',
        'https://de.wikipedia.org/wiki/Merkel-Raute'),
    kiText:
        'Nachgestellt mit KI: Zwei Hände, deren Fingerspitzen sich berühren.',
  ),
  KoerperZeichen(
    id: 'haendereiben',
    name: 'Hände reiben',
    gruppe: 'Hände',
    kurz: 'Die Handflächen reiben aneinander.',
    kann: [
      'Oft ist jemandem kalt.',
      'Manchmal freut sich jemand auf das, was kommt.',
    ],
    grenze:
        'Ob schnell oder langsam gerieben wird, verrät keinen geheimen Plan. Dafür gibt es keinen Nachweis.',
    tipp: 'Frag, ob du die Heizung anmachen sollst. Meist ist das die Lösung.',
    quelle: AktenQuelle('Wikipedia, Gestik',
        'https://de.wikipedia.org/wiki/Gestik'),
    kiText: 'Nachgestellt mit KI: Ein Mann reibt sich im Freien die Hände.',
  ),
  KoerperZeichen(
    id: 'zuwendung',
    name: 'Zugewandt oder abgewandt',
    gruppe: 'Körperhaltung',
    kurz: 'Wohin Oberkörper und Füße zeigen.',
    kann: [
      'Wer sich ganz zu dir dreht, hat meist Zeit für dich.',
      'Zeigen Füße und Schultern schon zur Tür, möchte jemand vielleicht los.',
    ],
    grenze:
        'Ein unbequemer Stuhl, ein steifer Nacken oder ein lautes Geräusch erklären es genauso gut.',
    tipp: 'Frag freundlich: „Musst du weiter?“ Das entlastet beide.',
    quelle: AktenQuelle('Wikipedia, Posture (englisch)',
        'https://en.wikipedia.org/wiki/Posture_(psychology)'),
    kiText:
        'Nachgestellt mit KI: Zwei Menschen reden im Flur, einer steht schon halb zur Tür.',
  ),
  KoerperZeichen(
    id: 'spiegeln',
    name: 'Spiegeln',
    gruppe: 'Körperhaltung',
    kurz: 'Zwei Menschen bewegen sich ähnlich, ohne es zu merken.',
    kann: [
      'Unter Freunden geschieht das oft von selbst.',
      'Wer gespiegelt wird, fühlt sich häufig verstanden.',
    ],
    grenze:
        'Manche Verkäufer machen es mit Absicht. Und viele Menschen spiegeln wenig, obwohl sie dich mögen.',
    tipp:
        'Kopiere niemanden absichtlich. Hör zu, dann kommt es von allein.',
    quelle: AktenQuelle('Wikipedia, Mirroring (englisch)',
        'https://en.wikipedia.org/wiki/Mirroring'),
    kiText:
        'Nachgestellt mit KI: Zwei Freunde sitzen im Café in derselben Haltung.',
  ),
  KoerperZeichen(
    id: 'arme',
    name: 'Verschränkte Arme',
    gruppe: 'Körperhaltung',
    kurz: 'Die Arme liegen gekreuzt vor der Brust.',
    kann: [
      'Es kann Abstand bedeuten.',
      'Genauso oft ist es kalt, der Stuhl hat keine Lehnen, oder es ist einfach bequem.',
    ],
    grenze:
        'Verschränkte Arme allein heißen nicht Nein.',
    tipp: 'Achte darauf, ob sich gleichzeitig der Ton ändert.',
    quelle: AktenQuelle('Wikipedia, Posture (englisch)',
        'https://en.wikipedia.org/wiki/Posture_(psychology)'),
    kiText: 'Nachgestellt mit KI: Eine Frau steht mit verschränkten Armen.',
  ),
  KoerperZeichen(
    id: 'stimme',
    name: 'Stimme und Tempo',
    gruppe: 'Stimme',
    kurz: 'Wie hoch, wie laut und wie schnell jemand spricht.',
    kann: [
      'Wer aufgeregt ist, spricht oft schneller und höher.',
      'Geht die Stimme am Satzende hoch, klingt eine Aussage wie eine Frage.',
    ],
    grenze:
        'In manchen Gegenden hebt man die Stimme am Satzende ganz selbstverständlich. Das sagt nichts über Unsicherheit.',
    tipp: 'Sprich den wichtigsten Satz langsam und lass die Stimme am Ende sinken.',
    quelle: AktenQuelle('Wikipedia, High rising terminal (englisch)',
        'https://en.wikipedia.org/wiki/High_rising_terminal'),
    kiText: 'Nachgestellt mit KI: Eine Frau spricht vor einer kleinen Gruppe.',
  ),
  KoerperZeichen(
    id: 'aehm',
    name: '„Ähm“ und Pausen',
    gruppe: 'Stimme',
    kurz: 'Kleine Füllwörter und Stille mitten im Satz.',
    kann: [
      'Jemand sucht das passende Wort.',
      'Das „Ähm“ zeigt den anderen: Ich bin noch nicht fertig.',
    ],
    grenze:
        'Solche Laute gibt es in sehr vielen Sprachen. Ein Zeichen für eine Lüge sind sie nicht.',
    tipp: 'Halt die Stille drei Sekunden aus. Oft kommt dann das Eigentliche.',
    quelle: AktenQuelle('Wikipedia, Speech disfluency (englisch)',
        'https://en.wikipedia.org/wiki/Speech_disfluency'),
    kiText:
        'Nachgestellt mit KI: Ein Mann hält beim Erzählen inne und denkt nach.',
  ),
  KoerperZeichen(
    id: 'selbst',
    name: 'Sich selbst berühren',
    gruppe: 'Berührung',
    kurz: 'Die Hand geht an Hals, Nase, Ohr oder Arm.',
    kann: [
      'Manche beruhigen sich so, wenn sie angespannt sind.',
      'Oft juckt es nur.',
    ],
    grenze:
        'Dass ein Griff ans Ohr bedeutet, jemand wolle etwas nicht hören, ist nicht nachgewiesen. Das Gleiche gilt für die Nase und das Lügen.',
    tipp: 'Wird jemand immer unruhiger, biete eine kurze Pause an.',
    quelle: AktenQuelle(
        'Bond und DePaulo 2006: Lügen erkennen (englisch)',
        'https://doi.org/10.1207/s15327957pspr1003_2'),
    kiText:
        'Nachgestellt mit KI: Eine Frau fasst sich beim Zuhören an den Hals.',
  ),
  KoerperZeichen(
    id: 'schulter',
    name: 'Hand auf der Schulter',
    gruppe: 'Berührung',
    kurz: 'Jemand berührt dich kurz an Arm oder Schulter.',
    kann: [
      'Es kann trösten oder loben.',
      'Manchmal soll es auch zeigen, wer hier das Sagen hat.',
    ],
    grenze:
        'In Südeuropa und Lateinamerika berühren sich Menschen im Gespräch viel öfter als im Norden. Derselbe Griff bedeutet also nicht überall dasselbe.',
    tipp: 'Du darfst jederzeit sagen: „Bitte nicht anfassen.“',
    quelle: AktenQuelle('Wikipedia, Haptic communication (englisch)',
        'https://en.wikipedia.org/wiki/Haptic_communication'),
    kiText:
        'Nachgestellt mit KI: Eine Kollegin legt einem Mann die Hand auf die Schulter.',
  ),
  KoerperZeichen(
    id: 'abstand',
    name: 'Abstand',
    gruppe: 'Raum',
    kurz: 'Wie nah zwei Menschen beieinanderstehen.',
    kann: [
      'Bis etwa 45 Zentimeter lassen viele nur vertraute Menschen heran.',
      'Mit Fremden halten die meisten ungefähr einen Meter Abstand oder mehr.',
    ],
    grenze:
        'Edward Hall nannte diese Zahlen 1963 nur als Anhalt. In jedem Land sieht es anders aus.',
    tipp: 'Wird es dir zu eng, geh einen Schritt zur Seite statt zurück.',
    quelle: AktenQuelle('Wikipedia, Proxemics (englisch)',
        'https://en.wikipedia.org/wiki/Proxemics'),
    kiText:
        'Nachgestellt mit KI: Menschen warten mit Abstand an einer Haltestelle.',
  ),
  KoerperZeichen(
    id: 'platz',
    name: 'Platz einnehmen',
    gruppe: 'Raum',
    kurz: 'Jemand macht sich breit oder legt seine Sachen überallhin.',
    kann: [
      'Es kann zeigen, dass sich jemand wohlfühlt.',
      'Es kann auch heißen: Das hier ist mein Platz.',
    ],
    grenze:
        'Lange Beine, ein voller Rucksack oder Rückenschmerzen brauchen auch Platz.',
    tipp: 'Rück deine Sachen ruhig zurecht und sag: „Ich setze mich hierhin.“',
    quelle: AktenQuelle('Wikipedia, Proxemics (englisch)',
        'https://en.wikipedia.org/wiki/Proxemics'),
    kiText:
        'Nachgestellt mit KI: Ein Mann breitet am Besprechungstisch seine Unterlagen aus.',
  ),
];

/// The same sign in other countries.
class LandZeichen {
  const LandZeichen(this.zeichen, this.text, this.quelle);
  final String zeichen;
  final String text;
  final AktenQuelle quelle;
}

const landZeichen = [
  LandZeichen(
      'Nicken',
      'In Griechenland, Bulgarien, der Türkei und im Iran heißt es oft Nein, wenn jemand den Kopf einmal nach oben wirft. Für uns sieht das fast wie ein Nicken aus.',
      AktenQuelle('Wikipedia, Nod (englisch)',
          'https://en.wikipedia.org/wiki/Nod_(gesture)')),
  LandZeichen(
      'Daumen hoch',
      'Bei uns heißt es „gut“ oder beim Zählen „eins“. Im Iran war die Geste lange eine grobe Beleidigung.',
      AktenQuelle('Wikipedia, Thumb signal (englisch)',
          'https://en.wikipedia.org/wiki/Thumb_signal')),
  LandZeichen(
      'Abstand',
      'In einer Untersuchung von 2017 wünschten sich Menschen in Rumänien, Ungarn und Saudi-Arabien über 1,20 Meter Abstand zu Fremden. In Argentinien, Peru und Bulgarien reichten weniger als 90 Zentimeter.',
      AktenQuelle('Wikipedia, Personal space (englisch)',
          'https://en.wikipedia.org/wiki/Personal_space')),
  LandZeichen(
      'Blick senken',
      'In Japan und in Teilen Nigerias zeigt ein gesenkter Blick Respekt. Hier wird er leicht als Unsicherheit missverstanden.',
      AktenQuelle('Wikipedia, Eye contact (englisch)',
          'https://en.wikipedia.org/wiki/Eye_contact')),
  LandZeichen(
      'Lächeln',
      'Nicht überall lächelt man Fremde an. In manchen Ländern wirkt das eher merkwürdig als freundlich.',
      AktenQuelle('Wikipedia, Smile (englisch)',
          'https://en.wikipedia.org/wiki/Smile')),
];

/// One question of the picture quiz.
class GesichtFrage {
  const GesichtFrage(
      this.frage, this.datei, this.breite, this.hoehe, this.antworten,
      this.richtig, this.erklaerung, this.tafel);
  final String frage;
  final String datei;
  final int breite;
  final int hoehe;
  final List<String> antworten;
  final int richtig;
  final String erklaerung;
  final String tafel;

  String get url => '$_tafel$tafel.png';
}

const _lachFrage = 'Ist dieses Lächeln echt oder gestellt?';
const _fuehlFrage = 'Was soll dieses Gesicht zeigen?';

const gesichtFragen = [
  GesichtFrage(
      _lachFrage,
      'vorhang/laecheln_strom.webp',
      603,
      760,
      ['Echt', 'Gestellt'],
      1,
      'Hier zieht elektrischer Strom die Mundwinkel hoch. Darwin zeigte das Bild 24 Menschen. Keiner nannte einfach Freude, manche sagten „ein böser Scherz“ oder „er versucht zu lachen“.',
      'III'),
  GesichtFrage(
      _lachFrage,
      'vorhang/laecheln_echt.webp',
      602,
      760,
      ['Echt', 'Gestellt'],
      0,
      'Derselbe Mann, diesmal ohne Strom. Die Wangen sind gehoben, neben den Augen liegen Falten. Laut Darwin erkannten alle sofort ein natürliches Lächeln.',
      'III'),
  GesichtFrage(
      _lachFrage,
      'vorhang/laecheln_2.webp',
      593,
      760,
      ['Echt', 'Gestellt'],
      0,
      'Darwin hielt das Lächeln dieses Mädchens für echt. Doktor Wallich hat sie fotografiert.',
      'III'),
  GesichtFrage(
      _fuehlFrage,
      'vorhang/gefuehl_schreck.webp',
      630,
      760,
      ['Schrecken', 'Wut', 'Müdigkeit'],
      0,
      'Zwölf von fünfzehn Menschen sahen hier Schrecken oder Entsetzen. Auch dieses Gesicht entstand mit elektrischem Strom.',
      'VII'),
  GesichtFrage(
      _fuehlFrage,
      'vorhang/gefuehl_achsel.webp',
      455,
      631,
      ['Ich freue mich', 'Ich kann nichts dafür', 'Ich bin stolz'],
      1,
      'Hochgezogene Schultern und offene Hände: Rejlander zeigte für Darwin, wie jemand sagt, dass er nichts tun kann.',
      'VI'),
  GesichtFrage(
      _fuehlFrage,
      'vorhang/gefuehl_staunen.webp',
      729,
      760,
      ['Staunen', 'Ekel', 'Langeweile'],
      0,
      'Offener Mund, hohe Augenbrauen, erhobene Hände. Rejlander spielte das Staunen. Darwin schrieb, dass Bildunterschriften unser Urteil stark beeinflussen. Ohne sie ist es schwerer.',
      'VII'),
  GesichtFrage(
      _fuehlFrage,
      'vorhang/gefuehl_verachtung.webp',
      642,
      760,
      ['Trauer', 'Angst', 'Verachtung'],
      2,
      'Halb geschlossene Augen und ein abgewandter Kopf. Die Frau stellt sich vor, das Foto eines Verehrers zu zerreißen, den sie nicht leiden kann.',
      'V'),
  GesichtFrage(
      _fuehlFrage,
      'vorhang/gefuehl_empoerung.webp',
      441,
      634,
      ['Heimweh', 'Empörung', 'Freude'],
      1,
      'Geballte Fäuste, gerader Rücken, fester Blick. Auch diese Rolle spielte Rejlander für Darwin.',
      'VI'),
];
