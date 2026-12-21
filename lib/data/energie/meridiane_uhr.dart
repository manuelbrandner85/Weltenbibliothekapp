// The twelve main meridians with their two hours of the organ clock, short
// sequences of pressure points and what studies found.

import '../akten/akten_modell.dart';

class Meridian {
  const Meridian({
    required this.name,
    required this.kuerzel,
    required this.von,
    required this.element,
    required this.yin,
    required this.verlauf,
    required this.lehre,
    required this.tipp,
  });

  final String name;

  /// Start of the short form of its points.
  final String kuerzel;

  /// First hour of its two hours.
  final int von;
  final String element;
  final bool yin;
  final String verlauf;
  final String lehre;

  /// One small thing for this time of day.
  final String tipp;

  int get bis => (von + 2) % 24;
  String get zeit => '$von bis $bis Uhr';
}

/// In the order of the organ clock, starting with the lung.
const meridiane = <Meridian>[
  Meridian(
    name: 'Lunge',
    kuerzel: 'Lu',
    von: 3,
    element: 'Metall',
    yin: true,
    verlauf: 'Vom Brustkorb innen am Arm entlang bis zum Daumen.',
    lehre: 'Steht für den Atem, das Aufnehmen und das Loslassen.',
    tipp: 'Bist du wach, atme zehnmal langsam aus und bleib liegen.',
  ),
  Meridian(
    name: 'Dickdarm',
    kuerzel: 'Di',
    von: 5,
    element: 'Metall',
    yin: false,
    verlauf: 'Vom Zeigefinger außen am Arm hinauf bis neben die Nase.',
    lehre: 'Steht für das Abgeben, was nicht mehr gebraucht wird.',
    tipp: 'Trink nach dem Aufstehen ein Glas lauwarmes Wasser.',
  ),
  Meridian(
    name: 'Magen',
    kuerzel: 'Ma',
    von: 7,
    element: 'Erde',
    yin: false,
    verlauf: 'Vom Gesicht über Brust und Bauch vorne am Bein bis zur zweiten '
        'Zehe.',
    lehre: 'Steht für das Annehmen von Nahrung und Eindrücken.',
    tipp: 'Iss ein warmes Frühstück im Sitzen, ohne Handy.',
  ),
  Meridian(
    name: 'Milz',
    kuerzel: 'Mi',
    von: 9,
    element: 'Erde',
    yin: true,
    verlauf: 'Von der großen Zehe innen am Bein hinauf bis zum Brustkorb.',
    lehre: 'Steht für das Umwandeln, auch von Gedanken.',
    tipp: 'Jetzt gelingt vielen das Denken gut. Mach das Schwerste zuerst.',
  ),
  Meridian(
    name: 'Herz',
    kuerzel: 'He',
    von: 11,
    element: 'Feuer',
    yin: true,
    verlauf: 'Von der Achsel innen am Arm bis zum kleinen Finger.',
    lehre: 'Steht für Freude und den Geist, der dort wohnt.',
    tipp: 'Mach mittags eine echte Pause und sprich mit jemandem, den du '
        'magst.',
  ),
  Meridian(
    name: 'Dünndarm',
    kuerzel: 'Dü',
    von: 13,
    element: 'Feuer',
    yin: false,
    verlauf: 'Vom kleinen Finger außen am Arm über die Schulter bis vor das '
        'Ohr.',
    lehre: 'Steht für das Trennen von Wichtigem und Unwichtigem.',
    tipp: 'Streich eine Sache von deiner Liste, die niemand vermisst.',
  ),
  Meridian(
    name: 'Blase',
    kuerzel: 'Bl',
    von: 15,
    element: 'Wasser',
    yin: false,
    verlauf: 'Vom inneren Auge über Kopf und Rücken bis zur kleinen Zehe.',
    lehre: 'Steht für das Halten und Lösen von Spannung.',
    tipp: 'Steh auf und streck den Rücken lang.',
  ),
  Meridian(
    name: 'Niere',
    kuerzel: 'Ni',
    von: 17,
    element: 'Wasser',
    yin: true,
    verlauf: 'Von der Fußsohle innen am Bein hinauf bis unter das '
        'Schlüsselbein.',
    lehre: 'Steht für die Grundkraft, mit der du geboren bist.',
    tipp: 'Reib dir die Hände warm und leg sie an den unteren Rücken.',
  ),
  Meridian(
    name: 'Herzbeutel',
    kuerzel: 'Pe',
    von: 19,
    element: 'Feuer',
    yin: true,
    verlauf: 'Von der Brust innen am Arm bis zum Mittelfinger.',
    lehre: 'Schützt nach der Lehre das Herz. Steht für Nähe.',
    tipp: 'Schalt das helle Licht aus und verbring Zeit mit deinen Liebsten.',
  ),
  Meridian(
    name: 'Dreifacher Erwärmer',
    kuerzel: '3E',
    von: 21,
    element: 'Feuer',
    yin: false,
    verlauf: 'Vom Ringfinger außen am Arm um das Ohr bis zur Augenbraue.',
    lehre: 'Kein Organ, sondern das Zusammenspiel von Brust, Bauch und '
        'Becken.',
    tipp: 'Leg das Handy weg und mach dich bettfertig.',
  ),
  Meridian(
    name: 'Gallenblase',
    kuerzel: 'Gb',
    von: 23,
    element: 'Holz',
    yin: false,
    verlauf: 'Vom Auge seitlich an Kopf, Rumpf und Bein bis zur vierten Zehe.',
    lehre: 'Steht für Mut und Entscheidungen.',
    tipp: 'Schlaf. Entscheidungen haben Zeit bis morgen.',
  ),
  Meridian(
    name: 'Leber',
    kuerzel: 'Le',
    von: 1,
    element: 'Holz',
    yin: true,
    verlauf: 'Von der großen Zehe innen am Bein bis zum Brustkorb.',
    lehre: 'Steht für den freien Fluss und den Umgang mit Ärger.',
    tipp: 'Liegst du wach, schreib den Gedanken auf und leg den Stift weg.',
  ),
];

/// The meridian that has its time in the given hour (0 to 23).
Meridian meridianUm(int stunde) => meridiane
    .firstWhere((m) => stunde == m.von || stunde == (m.von + 1) % 24);

/// Short form of the meridian of a point, for example 'Di' for Di4.
String meridianKuerzel(String punktId) {
  if (punktId.startsWith('3E')) return '3E';
  return punktId.replaceAll(RegExp(r'\d+$'), '');
}

class DruckFolge {
  const DruckFolge(this.name, this.wofuer, this.punkte, this.heute);
  final String name;
  final String wofuer;
  final List<String> punkte;
  final String heute;
}

const druckFolgen = <DruckFolge>[
  DruckFolge(
    'Nacken und Schultern',
    'Nach langem Sitzen',
    ['Gb20', 'Bl10', 'Gb21', 'Dü3'],
    'Stell dir für morgen einen Wecker, der dich jede Stunde einmal aufstehen '
        'lässt.',
  ),
  DruckFolge(
    'Ruhig werden',
    'Bei Anspannung und Sorgen',
    ['Yintang', 'KG17', 'Pe6', 'He7'],
    'Schreib den Gedanken auf, der am lautesten ist. Dann ist er nicht nur im '
        'Kopf.',
  ),
  DruckFolge(
    'Vor dem Schlafen',
    'Für den Abend im Bett',
    ['He7', 'Mi6', 'Ni1'],
    'Leg das Handy heute eine halbe Stunde früher weg.',
  ),
  DruckFolge(
    'Kopfdruck',
    'Bei Spannung in Stirn und Kiefer',
    ['Bl2', 'Ma6', 'Di4', 'Le3'],
    'Trink ein großes Glas Wasser und schau zehn Minuten nicht auf einen '
        'Bildschirm.',
  ),
  DruckFolge(
    'Bauch und Verdauung',
    'Wenn etwas schwer im Magen liegt',
    ['KG12', 'Ma25', 'Ma36'],
    'Geh nach dem nächsten Essen eine Runde um den Block.',
  ),
  DruckFolge(
    'Freie Nase',
    'Am Anfang einer Erkältung',
    ['Di20', 'Bl2', 'Lu7', '3E5'],
    'Halte dich warm und geh heute früh ins Bett.',
  ),
];

class MeridianText {
  const MeridianText(this.titel, this.text, this.quellen);
  final String titel;
  final String text;
  final List<AktenQuelle> quellen;
}

const meridianWissen = <MeridianText>[
  MeridianText(
    'Was sind Meridiane?',
    'In der chinesischen Lehre fließt die Lebenskraft Qi auf Bahnen durch den '
        'Körper. Die ältesten Texte dazu lagen in Gräbern der Han-Zeit in '
        'Mawangdui und Zhangjiashan. Später wurden daraus zwölf Hauptbahnen '
        'mit mehreren hundert Punkten.',
    [
      AktenQuelle('Wikipedia: Meridian (englisch)',
          'https://en.wikipedia.org/wiki/Meridian_(Chinese_medicine)'),
    ],
  ),
  MeridianText(
    'Gibt es sie wirklich?',
    'Im Körper hat man keine Bahnen gefunden, die zu den Meridianen passen. '
        'Auch für die Organuhr gibt es keine wissenschaftliche Bestätigung. '
        'Du kannst die Lehre als Landkarte nutzen, um deinen Körper besser '
        'kennenzulernen.',
    [
      AktenQuelle('Wikipedia: Akupunkturpunkte (englisch)',
          'https://en.wikipedia.org/wiki/List_of_acupuncture_points'),
      AktenQuelle(
          'Wikipedia: Organuhr', 'https://de.wikipedia.org/wiki/Organuhr'),
    ],
  ),
  MeridianText(
    'Pe6 gegen Übelkeit',
    'Dieser Punkt ist gut untersucht. Eine Cochrane-Übersicht von 2015 '
        'wertete 59 Studien mit 7667 Menschen aus. Wer nach einer Operation '
        'Pe6 gereizt bekam, hatte seltener Übelkeit als mit einer '
        'Scheinbehandlung. Die Sicherheit dieser Belege war gering.',
    [
      AktenQuelle('Cochrane 2015: Pe6 nach Operationen (englisch)',
          'https://pubmed.ncbi.nlm.nih.gov/26522652/'),
    ],
  ),
  MeridianText(
    'Akupunktur bei Schmerzen',
    'Das US-Gesundheitsinstitut NCCIH schreibt, dass Akupunktur bei manchen '
        'Schmerzen helfen kann, etwa an Rücken, Nacken und Knie. Ein Teil der '
        'Wirkung kommt wohl nicht von der genauen Stelle.',
    [
      AktenQuelle(
          'NCCIH: Akupunktur (englisch)',
          'https://www.nccih.nih.gov/health/'
              'acupuncture-effectiveness-and-safety'),
    ],
  ),
];
