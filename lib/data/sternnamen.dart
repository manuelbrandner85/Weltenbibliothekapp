// Where planets and weekdays got their names, and three old star maps.

import 'akten/akten_modell.dart';

class Wandelstern {
  const Wandelstern(
      this.name, this.zeichen, this.gott, this.babylon, this.tag, this.tagText);
  final String name;

  /// Symbol, shown in the app font for signs.
  final String zeichen;
  final String gott;
  final String babylon;
  final String tag;
  final String tagText;
}

const sternnamenEinleitung =
    'Mit bloßem Auge sieht man sieben Himmelslichter, die vor den Sternen '
    'wandern: Sonne, Mond, Mars, Merkur, Jupiter, Venus und Saturn. Das Wort '
    'Planet kommt aus dem Griechischen und heißt Wanderer. Schon die Babylonier '
    'gaben jedem Wanderer einen Gott. Die Griechen übernahmen das, die Römer '
    'übersetzten es in ihre eigenen Götter. So heißen sie bis heute.';

const wandelsterne = [
  Wandelstern('Sonne', '☉', 'Sol', 'Schamasch, der Sonnengott', 'Sonntag',
      'Der Tag der Sonne. Kaiser Konstantin machte ihn im Jahr 321 zum Ruhetag.'),
  Wandelstern('Mond', '☽', 'Luna', 'Sin, der Mondgott', 'Montag',
      'Der Tag des Mondes. Im Französischen heißt er lundi, nach Luna.'),
  Wandelstern(
      'Mars',
      '♂',
      'Mars, Gott des Krieges',
      'Nergal, Gott des Krieges',
      'Dienstag',
      'Die Römer nannten ihn Tag des Mars, französisch mardi. Die Germanen '
          'setzten ihren Gott Tyr ein, der auch Ziu heißt.'),
  Wandelstern(
      'Merkur',
      '☿',
      'Merkur, der Götterbote',
      'Nabu, Gott der Schreibkunst und der Weisheit',
      'Mittwoch',
      'Der Tag des Merkur, französisch mercredi. Im Englischen steckt Wotan in '
          'Wednesday. Bei uns wollten die Missionare den Gott nicht im Kalender '
          'haben, deshalb heißt der Tag schlicht Mitte der Woche.'),
  Wandelstern(
      'Jupiter',
      '♃',
      'Jupiter, der höchste Gott',
      'Marduk, der höchste Gott von Babylon',
      'Donnerstag',
      'Der Tag des Jupiter, französisch jeudi. Die Germanen nahmen ihren '
          'Donnergott Donar, im Norden Thor.'),
  Wandelstern(
      'Venus',
      '♀',
      'Venus, Göttin der Liebe',
      'Ischtar, Göttin der Liebe',
      'Freitag',
      'Der Tag der Venus, französisch vendredi. Bei den Germanen wurde daraus '
          'der Tag der Göttin Frija, im Norden Frigg.'),
  Wandelstern(
      'Saturn',
      '♄',
      'Saturn, Gott des Ackerbaus',
      'Ninurta, Gott des Ackerbaus',
      'Samstag',
      'Im Englischen heißt er noch nach Saturn: Saturday. Unser Wort Samstag '
          'kommt vom Sabbat, dem Ruhetag der Juden. Im Nordosten sagt man '
          'Sonnabend.'),
];

const wochenfolgeText =
    'Geordnet nach ihrer scheinbaren Geschwindigkeit heißen die sieben: '
    'Saturn, Jupiter, Mars, Sonne, Venus, Merkur, Mond. In der alten '
    'Sterndeutung regiert jeder der Reihe nach eine Stunde. Der Tag heißt nach '
    'dem, der die erste Stunde regiert. Nach 24 Stunden ist man drei Schritte '
    'weiter: von Saturn zur Sonne, von der Sonne zum Mond, vom Mond zum Mars. '
    'Genau so folgen Samstag, Sonntag, Montag und Dienstag aufeinander. Der '
    'Römer Cassius Dio beschrieb diese Rechnung schon um das Jahr 200.';

const ferneplanetenText =
    'Uranus, Neptun und Pluto kannte im Altertum niemand. Man braucht dafür ein '
    'Fernrohr. Uranus wurde 1781 entdeckt, Neptun 1846 und Pluto 1930. Deshalb '
    'fehlen sie in den Wochentagen und in der alten Sterndeutung. Erst danach '
    'haben Astrologen ihnen Bedeutungen gegeben.';

const sternnamenQuellen = [
  AktenQuelle(
      'Wikipedia: Wochentag', 'https://de.wikipedia.org/wiki/Wochentag'),
  AktenQuelle('Wikipedia (englisch): Planet, Abschnitt über die Namen',
      'https://en.wikipedia.org/wiki/Planet'),
  AktenQuelle('Wikipedia: Planet', 'https://de.wikipedia.org/wiki/Planet'),
  AktenQuelle('Wikipedia: Planetenstunde',
      'https://de.wikipedia.org/wiki/Planetenstunde'),
  AktenQuelle('Wikipedia: Dienstag', 'https://de.wikipedia.org/wiki/Dienstag'),
  AktenQuelle('Wikipedia: Freitag', 'https://de.wikipedia.org/wiki/Freitag'),
];

class Sternkarte {
  const Sternkarte(this.titel, this.text, this.bild, this.quellen);
  final String titel;
  final String text;
  final AktenBild bild;
  final List<AktenQuelle> quellen;
}

const _bDuerer = AktenBild(
  datei: 'raunaechte/duerer.webp',
  breite: 1142,
  hoehe: 1216,
  text: 'Der nördliche Sternhimmel von Albrecht Dürer, Holzschnitt, 1515.',
  herkunft: 'Albrecht Dürer, CC0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Albrecht_D%C3%BCrer,_The_Northern_Celestial_Hemisphere,_1515,_NGA_43181.jpg',
);

const _bCellarius = AktenBild(
  datei: 'raunaechte/cellarius.webp',
  breite: 1216,
  hoehe: 1013,
  text: 'Der nördliche Sternhimmel über der Erdkugel aus der „Harmonia '
      'Macrocosmica“, hier im Nachdruck von 1708.',
  herkunft: 'Andreas Cellarius, gemeinfrei, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Haemisphaerii_borealis_coeli_et_terrae_sphaerica_scenographia_-_CBT_5870392.jpg',
);

const _bNinive = AktenBild(
  datei: 'raunaechte/ninive.webp',
  breite: 1050,
  hoehe: 1068,
  text: 'Die Sternscheibe aus Ninive im British Museum, Nummer K.8538.',
  herkunft: 'CC0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:British_Museum_Cuneiform_planisphere_K8538.jpg',
);

const sternkarten = [
  Sternkarte(
    'Dürers Sternkarte von 1515',
    'Das sind die ersten gedruckten Sternkarten Europas, eine für den Norden '
        'und eine für den Süden. Johannes Stabius entwarf das Netz, Konrad '
        'Heinfogel bestimmte die Sterne, Albrecht Dürer zeichnete die Bilder '
        'für den Holzschnitt. In den Ecken der Nordkarte sitzen vier alte '
        'Sterngelehrte: Aratos, Ptolemäus, Manilius und der Perser al-Sufi. '
        'Die Figuren sind von außen gesehen, wie auf einem Globus. Deshalb '
        'stehen sie seitenverkehrt zum Himmel.',
    _bDuerer,
    [
      AktenQuelle('Wikipedia: Johannes Stabius',
          'https://de.wikipedia.org/wiki/Johannes_Stabius'),
      AktenQuelle('Wikipedia (englisch): Geschichte der Sternkarten',
          'https://en.wikipedia.org/wiki/Celestial_cartography'),
    ],
  ),
  Sternkarte(
    'Der Himmelsatlas des Cellarius von 1660',
    'Andreas Cellarius zeigte in seiner „Harmonia Macrocosmica“ auf 29 großen '
        'Tafeln, wie man sich das Weltall vorstellte: mit der Erde in der Mitte '
        'nach Ptolemäus, mit der Sonne in der Mitte nach Kopernikus und die '
        'Mischung aus beiden nach Tycho Brahe. Dazu kamen Sternkarten mit den '
        'alten Bildern und andere, auf denen christliche Figuren die '
        'Tierkreiszeichen ersetzen. Das Buch erschien 1660 in Amsterdam.',
    _bCellarius,
    [
      AktenQuelle('Wikipedia: Harmonia Macrocosmica',
          'https://de.wikipedia.org/wiki/Harmonia_Macrocosmica'),
    ],
  ),
  Sternkarte(
    'Die Sternscheibe aus Ninive',
    'Diese runde Tontafel lag in den Ruinen von Ninive im heutigen Irak. '
        'Assyrische Schreiber ritzten im 7. Jahrhundert vor Christus '
        'Sternbilder und Sternnamen in acht Feldern hinein. Als '
        'der Palast zerstört wurde, ist ein Teil in der Hitze verglast. Später '
        'setzte man die Scheibe aus Bruchstücken zusammen. Im Netz sieht man oft Fotos von '
        'glatten Nachbildungen, die in der Hand gehalten werden. Das hier ist '
        'das Original.\n\n'
        'Zwei britische Ingenieure, Alan Bond und Mark Hempsell, behaupteten '
        '2008, die Tafel beschreibe einen Asteroiden, der im Jahr 3123 vor '
        'Christus bei Köfels in Tirol einschlug. Das passt zeitlich nicht '
        'zusammen: Der große Bergsturz von Köfels ist rund 9500 Jahre alt, wie '
        'Holz unter den Felsen zeigt. Er geschah also mehr als 4000 Jahre vor '
        'dem genannten Datum.',
    _bNinive,
    [
      AktenQuelle('Cuneiform Digital Library: Tafel K.8538 (englisch)',
          'https://cdli.mpiwg-berlin.mpg.de/artifacts/397674'),
      AktenQuelle('Wikimedia Commons: Foto und Beschreibung (englisch)',
          'https://commons.wikimedia.org/wiki/File:British_Museum_Cuneiform_planisphere_K8538.jpg'),
      AktenQuelle('Universität Bristol 2008: die Behauptung (englisch)',
          'https://www.bristol.ac.uk/news/2008/212017945233.html'),
      AktenQuelle('Fachzeitschrift NHESS 2021: der Bergsturz (englisch)',
          'https://nhess.copernicus.org/articles/21/2461/2021/'),
    ],
  ),
];
