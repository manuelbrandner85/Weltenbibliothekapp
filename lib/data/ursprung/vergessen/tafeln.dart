// Keilschrift-Tafeln selbst lesen: photo, published transliteration and the
// meaning of each word. Transliterations as given by CDLI.

import 'fund.dart';

/// Rectangle on the photo as parts of its width and height.
class TafelFeld {
  const TafelFeld(this.links, this.oben, this.rechts, this.unten);
  final double links;
  final double oben;
  final double rechts;
  final double unten;
}

class TafelWort {
  const TafelWort(this.umschrift, this.laut, this.bedeutung,
      [this.felder = const []]);

  /// Transliteration sign by sign.
  final String umschrift;

  /// How it was roughly spoken.
  final String laut;
  final String bedeutung;

  /// Where it stands on the photo. Empty when that is not certain.
  final List<TafelFeld> felder;
}

class TafelZeile {
  const TafelZeile(this.deutsch, this.worte);
  final String deutsch;
  final List<TafelWort> worte;
}

class Tafel {
  const Tafel({
    required this.id,
    required this.titel,
    required this.zeit,
    required this.kurz,
    required this.bild,
    required this.breite,
    required this.hoehe,
    required this.zeilen,
    required this.gesamt,
    required this.mehr,
    required this.quelle,
  });

  final String id;
  final String titel;
  final String zeit;
  final String kurz;
  final FundBild bild;
  final double breite;
  final double hoehe;
  final List<TafelZeile> zeilen;

  /// Translation in one piece.
  final String gesamt;
  final String mehr;
  final FundQuelle quelle;

  Iterable<TafelWort> get worte => zeilen.expand((z) => z.worte);
}

const keilschriftTafeln = <Tafel>[
  Tafel(
    id: 'urnammu',
    titel: 'Der König baut der Göttin ein Haus',
    zeit: 'Uruk, um 2100 v. Chr., sumerisch',
    kurz: 'Die leichteste Tafel: große, klare Zeichen in Stein. Du kannst '
        'jedes einzeln antippen.',
    bild: FundBild(
        'tafel_urnammu',
        'Foto der Tafel: Der König baut der Göttin ein Haus',
        'Gary Todd',
        'CC0',
        'https://commons.wikimedia.org/wiki/File:Ur-Nammu_dedication_tablet_for_the_Temple_of_Inanna_in_Uruk.jpg'),
    breite: 1000,
    hoehe: 1455,
    zeilen: [
      TafelZeile('Für Inanna,', [
        TafelWort(
            '{d}',
            'dingir',
            'Zeichen für Gott. Es wird nicht gesprochen.',
            [TafelFeld(0.121, 0.039, 0.293, 0.139)]),
        TafelWort(
            'inanna',
            'Inanna',
            'Name der Göttin der Liebe und des Krieges',
            [TafelFeld(0.571, 0.041, 0.869, 0.13)]),
      ]),
      TafelZeile('die Herrin von Eanna,', [
        TafelWort(
            'nin', 'nin', 'Herrin', [TafelFeld(0.107, 0.147, 0.321, 0.241)]),
        TafelWort('e2-an-na', 'Eanna', 'Haus des Himmels, ihr Tempel in Uruk',
            [TafelFeld(0.336, 0.147, 0.879, 0.236)]),
      ]),
      TafelZeile('seine Herrin,', [
        TafelWort(
            'nin', 'nin', 'Herrin', [TafelFeld(0.103, 0.25, 0.307, 0.346)]),
        TafelWort('a-ni', 'ani', 'sein, ihr', [
          TafelFeld(0.364, 0.25, 0.471, 0.339),
          TafelFeld(0.593, 0.25, 0.879, 0.334)
        ]),
      ]),
      TafelZeile('hat Ur-Namma,', [
        TafelWort('ur', 'ur', 'Diener, Mann von',
            [TafelFeld(0.1, 0.368, 0.311, 0.447)]),
        TafelWort('{d}namma', 'Namma',
            'Göttin des Urwassers. Zusammen: Mann der Namma', [
          TafelFeld(0.417, 0.344, 0.629, 0.437),
          TafelFeld(0.74, 0.336, 0.869, 0.422)
        ]),
      ]),
      TafelZeile('der starke Mann,', [
        TafelWort(
            'nita', 'nita', 'Mann', [TafelFeld(0.107, 0.457, 0.364, 0.545)]),
        TafelWort('kal-ga', 'kalaga', 'stark',
            [TafelFeld(0.379, 0.454, 0.879, 0.54)]),
      ]),
      TafelZeile('König von Ur,', [
        TafelWort('lugal', 'lugal', 'König, wörtlich großer Mensch',
            [TafelFeld(0.103, 0.558, 0.483, 0.646)]),
        TafelWort('uri5{ki}', 'Urim',
            'die Stadt Ur. Das Zeichen ki sagt: Das ist ein Ort.', [
          TafelFeld(0.483, 0.555, 0.871, 0.634),
          TafelFeld(0.357, 0.639, 0.507, 0.737)
        ]),
        TafelWort('ma', 'ma', 'von', [TafelFeld(0.521, 0.634, 0.857, 0.732)]),
      ]),
      TafelZeile('König von Sumer und Akkad,', [
        TafelWort(
            'lugal', 'lugal', 'König', [TafelFeld(0.103, 0.751, 0.479, 0.84)]),
        TafelWort('ki-en-gi', 'Kengi', 'Sumer', [
          TafelFeld(0.486, 0.739, 0.871, 0.84),
          TafelFeld(0.136, 0.84, 0.393, 0.914)
        ]),
        TafelWort('ki-uri', 'Kiuri', 'Akkad, das Land im Norden',
            [TafelFeld(0.397, 0.83, 0.629, 0.921)]),
        TafelWort('ke4', 'ke', 'zeigt, wer handelt',
            [TafelFeld(0.631, 0.835, 0.857, 0.921)]),
      ]),
      TafelZeile('ihr Haus', [
        TafelWort('e2', 'e', 'Haus, Tempel'),
        TafelWort('a-ni', 'ani', 'ihr'),
      ]),
      TafelZeile('gebaut', [
        TafelWort('mu-na-du3', 'munadu', 'er hat es für sie gebaut'),
      ]),
      TafelZeile('und an seinen Ort zurückgebracht.', [
        TafelWort('ki-be2', 'kibe', 'an seinen Ort'),
        TafelWort('mu-na-gi4', 'munagi', 'er hat es für sie zurückgebracht'),
      ]),
    ],
    gesamt: 'Für Inanna, die Herrin von Eanna, seine Herrin, hat Ur-Namma, '
        'der starke Mann, König von Ur, König von Sumer und Akkad, ihr '
        'Haus gebaut und an seinen Ort zurückgebracht.',
    mehr: 'Solche Tafeln lagen eingemauert im Fundament des Tempels. '
        'Lesen sollten sie die Götter und spätere Könige. Die letzten '
        'beiden Zeilen stehen auf der Rückseite.',
    quelle: FundQuelle('CDLI P226284, Inschrift RIME 3/2.01.01.34',
        'https://cdli.earth/P226284'),
  ),
  Tafel(
    id: 'kushim',
    titel: 'Der erste Name der Welt?',
    zeit: 'Uruk, um 3100 v. Chr., Urkeilschrift',
    kurz: 'Eine Abrechnung über Getreide, unterschrieben mit zwei '
        'Zeichen.',
    bild: FundBild(
        'tafel_kushim',
        'Foto der Tafel: Der erste Name der Welt?',
        'Poulpy, Louvre AO 29562',
        'gemeinfrei',
        'https://commons.wikimedia.org/wiki/File:Clay_Tablet_-_Louvre_-_AO29562.jpg'),
    breite: 560,
    hoehe: 490,
    zeilen: [
      TafelZeile('Eine Menge Getreide.', [
        TafelWort(
            '1(N45) 9(N14)',
            'Zahl',
            'ein großer und neun kleinere runde Eindrücke, gedrückt mit dem '
                'Ende eines Griffels',
            [TafelFeld(0.536, 0.082, 0.786, 0.214)]),
        TafelWort('2(N39)', 'Zahl', 'zwei Kerben für kleine Mengen',
            [TafelFeld(0.491, 0.122, 0.58, 0.255)]),
      ]),
      TafelZeile('Verantwortlich: Kuschim.', [
        TafelWort(
            'KU~b1 ŠIM~a',
            'ku-schim',
            'Name oder Amt. Das untere Zeichen gleicht einem Gefäß.',
            [TafelFeld(0.098, 0.214, 0.286, 0.5)]),
      ]),
    ],
    gesamt: 'Eine Menge Getreide. Verantwortlich: Kuschim.',
    mehr: 'Die Zeichen KU und SCHIM stehen auf vielen Tafeln dieser Zeit. '
        'Vielleicht ist Kuschim ein Mensch, und dann wäre es der '
        'älteste aufgeschriebene Name. Vielleicht ist es ein Amt oder '
        'eine Einrichtung. Entschieden ist das nicht. Die Lesung als '
        'Laut ist nur angenommen.',
    quelle:
        FundQuelle('CDLI P005362, MSVO 3, 51', 'https://cdli.earth/P005362'),
  ),
  Tafel(
    id: 'wurzel',
    titel: 'Die Wurzel aus 2',
    zeit: 'Südmesopotamien, 1800 bis 1600 v. Chr.',
    kurz: 'Eine Schülertafel mit einem Quadrat, tausend Jahre vor '
        'Pythagoras.',
    bild: FundBild(
        'tafel_wurzel',
        'Foto der Tafel: Die Wurzel aus 2',
        'A. Urcia, Yale Peabody Museum',
        'CC0',
        'https://commons.wikimedia.org/wiki/File:YBC-7289-OBV-labeled.jpg'),
    breite: 900,
    hoehe: 892,
    zeilen: [
      TafelZeile('Die Seite ist 30 lang.', [
        TafelWort('30', '30', 'drei Winkelhaken, jeder zählt zehn',
            [TafelFeld(0.107, 0.259, 0.214, 0.425)]),
      ]),
      TafelZeile('Die Wurzel aus 2 ist 1,414213.', [
        TafelWort('1', '1', 'ein senkrechter Keil',
            [TafelFeld(0.25, 0.49, 0.321, 0.612)]),
        TafelWort('24', '24', 'durch 60 geteilt: 0,4',
            [TafelFeld(0.371, 0.49, 0.469, 0.62)]),
        TafelWort('51', '51', 'durch 60 mal 60 geteilt: 0,01417',
            [TafelFeld(0.474, 0.476, 0.614, 0.62)]),
        TafelWort('10', '10', 'durch 60 mal 60 mal 60 geteilt: 0,00005',
            [TafelFeld(0.621, 0.447, 0.764, 0.612)]),
      ]),
      TafelZeile('Die Diagonale ist 42,426 lang.', [
        TafelWort('42', '42', '30 mal 1,414213 ergibt 42 und einen Rest',
            [TafelFeld(0.286, 0.692, 0.414, 0.85)]),
        TafelWort('25', '25', '25 Sechzigstel',
            [TafelFeld(0.443, 0.663, 0.629, 0.821)]),
        TafelWort('35', '35', '35 Sechzigstel davon. Zusammen 42,426',
            [TafelFeld(0.629, 0.62, 0.843, 0.728)]),
      ]),
    ],
    gesamt: 'Seite 30. Wurzel aus 2 gleich 1,414213. Diagonale 42,426.',
    mehr: 'Die Babylonier zählten in Sechzigern, wie wir noch heute '
        'Minuten und Sekunden. Ihr Wert weicht weniger als ein '
        'Zweimillionstel ab. Die schwarzen Zahlen hat das Museum ins '
        'Foto geschrieben, die Keile liegen daneben.',
    quelle: FundQuelle('CDLI P255048, YBC 7289', 'https://cdli.earth/P255048'),
  ),
  Tafel(
    id: 'amarna',
    titel: 'Ein Brief an den Pharao',
    zeit: 'Assur an Ägypten, um 1350 v. Chr., akkadisch',
    kurz: 'Der König von Assur schreibt zum ersten Mal an den Pharao. Es '
        'geht um Geschenke.',
    bild: FundBild(
        'tafel_amarna',
        'Foto der Tafel: Ein Brief an den Pharao',
        'Metropolitan Museum of Art 24.2.11',
        'CC0',
        'https://commons.wikimedia.org/wiki/File:Amarna_letter-_Royal_Letter_from_Ashur-uballit,_the_king_of_Assyria,_to_the_king_of_Egypt_MET_24.2.11_EGDP021806.jpg'),
    breite: 900,
    hoehe: 1174,
    zeilen: [
      TafelZeile('Zum König von Ägypten', [
        TafelWort(
            'a-na', 'ana', 'zu, für', [TafelFeld(0.136, 0.049, 0.914, 0.116)]),
        TafelWort(
            'lugal',
            'scharri',
            'König. Geschrieben ist das alte sumerische Zeichen, gelesen '
                'das akkadische Wort.',
            [TafelFeld(0.136, 0.049, 0.914, 0.116)]),
        TafelWort(
            'kur', 'mat', 'Land', [TafelFeld(0.136, 0.049, 0.914, 0.116)]),
        TafelWort(
            'mi-[iṣ-ṣa-ri]',
            'Mizri',
            'Ägypten. So heißt es auf Arabisch noch heute: Misr.',
            [TafelFeld(0.136, 0.049, 0.914, 0.116)]),
      ]),
      TafelZeile('sprich:', [
        TafelWort(
            'qi2-bi-[ma]',
            'qibima',
            'sprich! Gemeint ist der Schreiber, der den Brief vorliest.',
            [TafelFeld(0.136, 0.118, 0.914, 0.175)]),
      ]),
      TafelZeile('So spricht Assur-uballit, der König von Assur.', [
        TafelWort('um-ma', 'umma', 'so spricht',
            [TafelFeld(0.136, 0.177, 0.914, 0.232)]),
        TafelWort(
            '{d}a-šur-ti-la',
            'Assur-uballit',
            'Name: Der Gott Assur hat zum Leben gebracht',
            [TafelFeld(0.136, 0.177, 0.914, 0.232)]),
        TafelWort('lugal kur', 'schar mat', 'König des Landes',
            [TafelFeld(0.136, 0.177, 0.914, 0.232)]),
        TafelWort('a-šur-ma', 'Assur', 'die Stadt Assur',
            [TafelFeld(0.136, 0.177, 0.914, 0.232)]),
      ]),
      TafelZeile('Dir, deinem Haus, deinem Land,', [
        TafelWort('a-na ka-ša', 'ana kascha', 'dir',
            [TafelFeld(0.136, 0.234, 0.914, 0.289)]),
        TafelWort('e2-ka', 'bitka', 'dein Haus',
            [TafelFeld(0.136, 0.234, 0.914, 0.289)]),
        TafelWort('a-na kur-ka', 'ana matika', 'deinem Land',
            [TafelFeld(0.136, 0.234, 0.914, 0.289)]),
      ]),
      TafelZeile('deinen Streitwagen und deinen Truppen', [
        TafelWort(
            'a-na {giš}gigir-meš-ka',
            'narkabatika',
            'deinen Streitwagen. Das Zeichen giš davor heißt: aus Holz.',
            [TafelFeld(0.136, 0.291, 0.914, 0.348)]),
        TafelWort('u3', 'u', 'und', [TafelFeld(0.136, 0.291, 0.914, 0.348)]),
        TafelWort(
            'erin2-meš-ka',
            'sabika',
            'deine Truppen. Das Zeichen meš heißt: viele.',
            [TafelFeld(0.136, 0.291, 0.914, 0.348)]),
      ]),
      TafelZeile('möge es gut gehen!', [
        TafelWort('lu-u2', 'lu', 'es möge sein',
            [TafelFeld(0.136, 0.35, 0.914, 0.401)]),
        TafelWort(
            'šul-mu',
            'schulmu',
            'Heil, Wohlergehen. Verwandt mit Schalom und Salam.',
            [TafelFeld(0.136, 0.35, 0.914, 0.401)]),
      ]),
      TafelZeile('Meinen Boten habe ich zu dir geschickt.', [
        TafelWort(
            'dumu ši-ip-ri-ia',
            'mar schipria',
            'mein Bote, wörtlich Sohn der Botschaft',
            [TafelFeld(0.136, 0.403, 0.914, 0.458)]),
        TafelWort('al-tap-ra-ak-ku', 'altaprakku', 'ich habe dir geschickt',
            [TafelFeld(0.136, 0.403, 0.914, 0.458)]),
      ]),
    ],
    gesamt: 'Zum König von Ägypten sprich: So spricht Assur-uballit, der '
        'König von Assur. Dir, deinem Haus, deinem Land, deinen '
        'Streitwagen und deinen Truppen möge es gut gehen! Meinen Boten '
        'habe ich zu dir geschickt.',
    mehr: 'Die Diplomaten schrieben damals akkadisch, auch in Ägypten. '
        'Weiter im Brief schickt er einen schönen Streitwagen, zwei '
        'Pferde und ein Schmuckstück aus Lapislazuli. Der Bote soll '
        'sich dein Land ansehen und wiederkommen. Eckige Klammern '
        'heißen: Hier ist der Ton beschädigt, Fachleute haben ergänzt.',
    quelle:
        FundQuelle('CDLI P271024, Brief EA 15', 'https://cdli.earth/P271024'),
  ),
  Tafel(
    id: 'eanasir',
    titel: 'Die älteste Beschwerde',
    zeit: 'Ur, um 1750 v. Chr., akkadisch',
    kurz: 'Ein Kunde bekam schlechtes Kupfer und ist wütend.',
    bild: FundBild(
        'tafel_eanasir',
        'Foto der Tafel: Die älteste Beschwerde',
        'Joel Bellviure',
        'CC BY 4.0',
        'https://commons.wikimedia.org/wiki/File:Complaint_tablet_to_Ea-Nasir,_2023.jpg'),
    breite: 370,
    hoehe: 825,
    zeilen: [
      TafelZeile('Zu Ea-nasir', [
        TafelWort('a-na', 'ana', 'zu'),
        TafelWort('e2-a-na-ṣi-ir', 'Ea-nasir', 'Name: Der Gott Ea beschützt'),
      ]),
      TafelZeile('sprich:', [
        TafelWort('qi2-bi2-ma', 'qibima', 'sprich!'),
      ]),
      TafelZeile('So spricht Nanni.', [
        TafelWort('um-ma', 'umma', 'so spricht'),
        TafelWort('na-an-ni-ma', 'Nanni', 'Name des Kunden'),
      ]),
      TafelZeile('Als du kamst,', [
        TafelWort('a-nu-u2-ma', 'anuma', 'nun, als'),
        TafelWort('ta-al-li-ku', 'talliku', 'du kamst'),
      ]),
      TafelZeile('hast du so zu mir gesprochen:', [
        TafelWort('ki-a-am', 'kiam', 'so'),
        TafelWort('ta-aq-bi-am', 'taqbiam', 'du hast zu mir gesagt'),
        TafelWort('um-ma at-ta-a-ma', 'umma attama', 'du sagtest wörtlich'),
      ]),
      TafelZeile('Gute Kupferbarren', [
        TafelWort('gu-ba-ri', 'gubari', 'Barren aus Kupfer'),
        TafelWort('da-am-qu2-tim', 'damqutim', 'gute'),
      ]),
      TafelZeile('werde ich dem Gimil-Sin geben.', [
        TafelWort('a-na gi-mil-{d}suen', 'ana Gimil-Sin',
            'dem Gimil-Sin. Suen ist der Mondgott.'),
        TafelWort('a-na-ad-di-in', 'anaddin', 'ich werde geben'),
      ]),
    ],
    gesamt: 'Zu Ea-nasir sprich: So spricht Nanni. Als du kamst, hast du so '
        'zu mir gesprochen: Gute Kupferbarren werde ich dem Gimil-Sin '
        'geben.',
    mehr: 'Danach wird Nanni laut: Die Barren waren schlecht, sein Bote '
        'wurde beleidigt, und sein Geld hat er auch nicht zurück. Im '
        'selben Haus fand man noch mehr Beschwerden über Ea-nasir. Auf '
        'diesem Foto sind die Zeilen nicht markiert, weil die Schrift '
        'schräg läuft und wir sie nicht sicher zuordnen können.',
    quelle: FundQuelle('CDLI P414985, UET 5, 81', 'https://cdli.earth/P414985'),
  ),
  Tafel(
    id: 'kyros',
    titel: 'Ich bin Kyros',
    zeit: 'Babylon, 539 v. Chr., akkadisch',
    kurz: 'Der Perserkönig stellt sich den Babyloniern vor, in Zeile 20 '
        'des Zylinders.',
    bild: FundBild(
        'tafel_kyros',
        'Foto der Tafel: Ich bin Kyros',
        'Prioryman',
        'CC BY-SA 3.0',
        'https://commons.wikimedia.org/wiki/File:Cyrus_Cylinder_front.jpg'),
    breite: 1200,
    hoehe: 511,
    zeilen: [
      TafelZeile('Ich bin Kyros,', [
        TafelWort('a-na-ku', 'anaku', 'ich bin'),
        TafelWort('ku-ra-aš', 'Kurasch', 'Kyros'),
      ]),
      TafelZeile('König der Welt,', [
        TafelWort('lugal', 'schar', 'König'),
        TafelWort('kiš-šat', 'kischschat', 'der Gesamtheit, der Welt'),
      ]),
      TafelZeile('großer König, mächtiger König,', [
        TafelWort('lugal gal', 'scharru rabu', 'großer König'),
        TafelWort('lugal dan-nu', 'scharru dannu', 'mächtiger König'),
      ]),
      TafelZeile('König von Babylon,', [
        TafelWort('lugal', 'schar', 'König'),
        TafelWort('tin-tir{ki}', 'Babili',
            'Babylon. Geschrieben steht ein sumerischer Beiname der Stadt.'),
      ]),
      TafelZeile('König von Sumer und Akkad,', [
        TafelWort('lugal kur', 'schar mat', 'König des Landes'),
        TafelWort('šu-me-ri', 'Schumeri', 'Sumer'),
        TafelWort('u', 'u', 'und'),
        TafelWort('ak-ka-di-i', 'Akkadi', 'Akkad'),
      ]),
      TafelZeile('König der vier Weltgegenden.', [
        TafelWort('lugal', 'schar', 'König'),
        TafelWort('kib-ra-a-ti', 'kibrati', 'Ränder, Weltgegenden'),
        TafelWort('er-be2-et-ti', 'erbetti', 'vier'),
      ]),
    ],
    gesamt: 'Ich bin Kyros, König der Welt, großer König, mächtiger König, '
        'König von Babylon, König von Sumer und Akkad, König der vier '
        'Weltgegenden.',
    mehr: 'Oft heißt es, der Zylinder sei die erste Erklärung der '
        'Menschenrechte. Im Netz kreist dazu sogar eine erfundene '
        'Übersetzung mit Mindestlohn und Abschaffung der Sklaverei. '
        'Davon steht nichts darauf. Kyros lobt sich selbst und '
        'berichtet, dass er Götterbilder und Verschleppte heimkehren '
        'ließ. Die Zeile ist im Foto nicht markiert.',
    quelle: FundQuelle('CDLI P386349, BM 90920', 'https://cdli.earth/P386349'),
  ),
  Tafel(
    id: 'weltkarte',
    titel: 'Die älteste Weltkarte',
    zeit: 'Babylon, 6. Jahrhundert v. Chr.',
    kurz: 'Babylon liegt in der Mitte, und rundherum fließt das '
        'Bittermeer.',
    bild: FundBild(
        'tafel_weltkarte',
        'Foto der Tafel: Die älteste Weltkarte',
        'Osama Shukir Muhammed Amin',
        'CC BY-SA 4.0',
        'https://commons.wikimedia.org/wiki/File:Map_of_the_World_from_Sippar,_Iraq,_6th_century_BCE._British_Museum.jpg'),
    breite: 1000,
    hoehe: 1087,
    zeilen: [
      TafelZeile('Babylon liegt in der Mitte der Welt.', [
        TafelWort('tin.tir{ki}', 'Babili', 'Babylon, das breite Rechteck',
            [TafelFeld(0.562, 0.525, 0.684, 0.582)]),
      ]),
      TafelZeile('Im Süden ist Sumpf.', [
        TafelWort('ap-pa-ru', 'apparu', 'Sumpf, Schilf',
            [TafelFeld(0.598, 0.665, 0.793, 0.744)]),
      ]),
      TafelZeile('Rundherum fließt das Bittermeer.', [
        TafelWort(
            'id mar-ra-tum',
            'marratu',
            'das Bittere, das Salzmeer. Es ist der Ring aus zwei Kreisen.',
            [TafelFeld(0.441, 0.503, 0.508, 0.69)]),
      ]),
      TafelZeile('Dahinter liegen ferne Gegenden.', [
        TafelWort('na-gu-u2', 'nagu', 'Gegend, Bezirk. So heißen die Dreiecke.',
            [TafelFeld(0.336, 0.403, 0.473, 0.521)]),
      ]),
    ],
    gesamt: 'Babylon liegt in der Mitte der Welt. Im Süden ist Sumpf. '
        'Rundherum fließt das Bittermeer. Dahinter liegen ferne '
        'Gegenden.',
    mehr: 'Auf der Karte stehen auch Assyrien, Urartu und Susa. Die '
        'Dreiecke am Rand sind Gegenden, in denen nach den alten Texten '
        'seltsame Dinge wohnen. Bei einer steht: wo man die Sonne nicht '
        'sieht.',
    quelle: FundQuelle(
        'Wikipedia: Babylonian Map of the World, Beschriftung nach '
            'Horowitz',
        'https://en.wikipedia.org/wiki/Babylonian_Map_of_the_World'),
  ),
];
