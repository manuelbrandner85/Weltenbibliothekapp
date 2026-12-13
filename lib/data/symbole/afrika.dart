// Symbol-Lexikon, Gruppe „Afrika und Adinkra“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleAfrika = <Symbolzeichen>[
  Symbolzeichen(
    id: 'sankofa',
    name: 'Sankofa',
    gruppe: 'afrika',
    kultur: SymbolKultur.afrika,
    herkunft: 'Ghana, Akan, Adinkra-Stoffe seit dem 19. Jahrhundert',
    bedeutung: 'Ein Vogel blickt zurück und holt ein Ei von seinem Rücken. Der '
        'Sinn lautet: Hole dir, was du vergessen hast. Wer die Zukunft '
        'will, muss seine Herkunft kennen.',
    heute: 'In der afrikanischen Diaspora und an Gedenkorten.',
    wo: 'Auf Stoffen und am African Burial Ground in New York',
    bekannt: 'Adinkra-Tücher trug man ursprünglich bei Trauerfeiern.',
    aehnlich: ['gye_nyame', 'duafe'],
    such: ['erinnerung', 'vogel', 'akan'],
    wiki: 'Sankofa',
    wikidata: 'Q1413952',
    bild: Symbolbild(
      'Akan MHNT.ETH.2010.25.161.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/35/Akan_MHNT.ETH.2010.25.161.jpg/500px-Akan_MHNT.ETH.2010.25.161.jpg',
      urheber: 'Roger Culos',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Goldgewicht der Akan, Museum Toulouse',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'gye_nyame',
    name: 'Gye Nyame',
    weitere: ['Außer Gott'],
    gruppe: 'afrika',
    kultur: SymbolKultur.afrika,
    herkunft: 'Ghana, Akan',
    bedeutung:
        'Das Zeichen sagt: Nur Gott. Es steht für die Allmacht Gottes und '
        'ist das beliebteste Adinkra-Zeichen.',
    heute: 'Auf Schmuck, Stoffen und an Kirchen Ghanas.',
    wo: 'Auf Geld, Möbeln und Plastikstühlen',
    aehnlich: ['sankofa', 'auge_vorsehung'],
    such: ['gott', 'allmacht', 'ghana'],
    wikidata: 'Q97141628',
    bild: Symbolbild(
      'Djembe.Ghana.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c8/Djembe.Ghana.jpg/500px-Djembe.Ghana.jpg',
      urheber: 'ZSM',
      lizenz: 'CC BY 3.0',
      zeigt:
          'Geschnitzte Trommel aus Ahwiaa, Ghana. Das Zeichen sitzt unten am '
          'Fuß',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Gye Nyame (Adinkra Symbol).svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e3/Gye_Nyame_%28Adinkra_Symbol%29.svg/500px-Gye_Nyame_%28Adinkra_Symbol%29.svg.png',
      urheber: 'kasahorow from Openclipart',
      lizenz: 'CC0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'adinkrahene',
    name: 'Adinkrahene',
    weitere: ['König der Adinkra'],
    gruppe: 'afrika',
    kultur: SymbolKultur.afrika,
    herkunft: 'Ghana, Akan',
    zeichen: '◎',
    bedeutung: 'Drei ineinanderliegende Kreise stehen für Größe, Führung und '
        'Ausstrahlung. Viele andere Zeichen sollen darauf aufbauen.',
    heute: 'Auf Stoffen und Schmuck.',
    wo: 'Auf Adinkra-Tüchern',
    aehnlich: ['gye_nyame', 'sonne'],
    such: ['kreise', 'führung', 'ghana'],
    wikidata: 'Q97155923',
    bild: Symbolbild(
      'Adinkra 1825.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ea/Adinkra_1825.jpg/500px-Adinkra_1825.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      zeigt: 'Adinkra-Tuch mit vielen Zeichen aus Ghana',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Adinkrahene.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6f/Adinkrahene.svg/500px-Adinkrahene.svg.png',
      urheber: 'Pablo Busatto',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'dwennimmen',
    name: 'Dwennimmen',
    weitere: ['Widderhörner'],
    gruppe: 'afrika',
    kultur: SymbolKultur.afrika,
    herkunft: 'Ghana, Akan',
    bedeutung:
        'Vier eingerollte Widderhörner stehen für Stärke, die bescheiden '
        'bleibt. Der Widder kämpft hart und lässt sich doch führen.',
    heute: 'Auf Stoffen und in Schulwappen.',
    wo: 'Auf Adinkra-Tüchern',
    aehnlich: ['widder', 'gye_nyame'],
    such: ['demut', 'stärke', 'ghana'],
    wikidata: 'Q97104489',
    bild: Symbolbild(
      'AdinkraCalabashStamps.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/97/AdinkraCalabashStamps.jpg/500px-AdinkraCalabashStamps.jpg',
      urheber: 'ArtProf',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Druckstempel aus Kalebassen in Ntonso, Ghana',
      foto: true,
      uebersicht: true,
    ),
    zeichnung: Symbolbild(
      'Dwennimmen.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/09/Dwennimmen.svg/500px-Dwennimmen.svg.png',
      urheber: 'Pablo Busatto',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'duafe',
    name: 'Duafe',
    weitere: ['Holzkamm'],
    gruppe: 'afrika',
    kultur: SymbolKultur.afrika,
    herkunft: 'Ghana, Akan',
    bedeutung:
        'Der Holzkamm steht für Schönheit, Pflege und weibliche Güter wie '
        'Geduld und Fürsorge.',
    heute: 'Auf Stoffen und Schmuck.',
    wo: 'Auf Adinkra-Tüchern',
    aehnlich: ['sankofa', 'eban'],
    such: ['kamm', 'frau', 'ghana'],
    wikidata: 'Q98690329',
    bild: Symbolbild(
      'Brooklyn Museum 77.79.2 Comb with Head Sankofa Bird and Clenched Fist.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0a/Brooklyn_Museum_77.79.2_Comb_with_Head_Sankofa_Bird_and_Clenched_Fist.jpg/500px-Brooklyn_Museum_77.79.2_Comb_with_Head_Sankofa_Bird_and_Clenched_Fist.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY 3.0',
      zeigt: 'Kamm der Akan, Brooklyn Museum',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Duafe.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b6/Duafe.png/500px-Duafe.png',
      urheber: 'Cropped by Pablo Busatto . Original file: Bosomba Amosah .',
      lizenz: 'Public domain',
    ),
  ),
  Symbolzeichen(
    id: 'eban',
    name: 'Eban',
    weitere: ['Zaun'],
    gruppe: 'afrika',
    kultur: SymbolKultur.afrika,
    herkunft: 'Ghana, Akan',
    bedeutung: 'Ein umzäuntes Haus steht für Geborgenheit und Liebe. Wer eine '
        'Familie hat, lebt beschützt.',
    heute: 'Auf Stoffen und Schmuck.',
    wo: 'Auf Adinkra-Tüchern',
    aehnlich: ['duafe', 'funtunfunefu'],
    such: ['haus', 'schutz', 'liebe'],
    wikidata: 'Q357360',
    bild: Symbolbild(
      'Adinkra printing.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c6/Adinkra_printing.jpg/500px-Adinkra_printing.jpg',
      urheber: 'ZSM',
      lizenz: 'CC BY 3.0',
      zeigt: 'Druck von Adinkra-Zeichen auf Stoff in Ghana',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Eban (Adinkra).png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/71/Eban_%28Adinkra%29.png/500px-Eban_%28Adinkra%29.png',
      urheber: 'Cropped by Pablo Busatto . Original file: Bosomba Amosah .',
      lizenz: 'CC BY-SA 4.0',
    ),
  ),
  Symbolzeichen(
    id: 'funtunfunefu',
    name: 'Funtunfunefu',
    weitere: ['Siamesische Krokodile'],
    gruppe: 'afrika',
    kultur: SymbolKultur.afrika,
    herkunft: 'Ghana, Akan',
    bedeutung:
        'Zwei Krokodile teilen einen Bauch und streiten doch ums Futter. '
        'Das Zeichen mahnt zu Gemeinschaft und Einigkeit.',
    heute: 'In Politik und Kunst Ghanas.',
    wo: 'Auf Goldgewichten und Stoffen',
    aehnlich: ['eban', 'handschlag'],
    such: ['krokodil', 'einheit', 'demokratie'],
    wikidata: 'Q98690338',
    bild: Symbolbild(
      'Akan MHNT.ETH.2010.25.094.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d2/Akan_MHNT.ETH.2010.25.094.jpg/500px-Akan_MHNT.ETH.2010.25.094.jpg',
      urheber: 'Roger Culos',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Goldgewicht der Akan mit zwei verbundenen Krokodilen, Museum '
          'Toulouse',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Funtunfunefu denkyemfunefu.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/92/Funtunfunefu_denkyemfunefu.png/500px-Funtunfunefu_denkyemfunefu.png',
      urheber: 'Cropped by Pablo Busatto . Original file: Bosomba Amosah .',
      lizenz: 'Public domain',
    ),
  ),
  Symbolzeichen(
    id: 'akofena',
    name: 'Akofena',
    weitere: ['Gekreuzte Schwerter'],
    gruppe: 'afrika',
    kultur: SymbolKultur.afrika,
    herkunft: 'Ghana, Akan',
    zeichen: '⚔',
    asset: 'assets/images/icons3d/swords.webp',
    bedeutung: 'Zwei Prunkschwerter stehen für Mut und rechtmäßige Macht.',
    heute: 'Im Staatswappen Ghanas.',
    wo: 'In Wappen und auf Stoffen',
    aehnlich: ['schwert', 'goldener_stuhl'],
    such: ['mut', 'macht', 'ghana'],
    wikidata: 'Q97141006',
    bild: Symbolbild(
      'Brooklyn Museum 74.218.24 Sword Gold Weight.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ac/Brooklyn_Museum_74.218.24_Sword_Gold_Weight.jpg/500px-Brooklyn_Museum_74.218.24_Sword_Gold_Weight.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY 3.0',
      zeigt: 'Goldgewicht der Akan in Form eines Schwerts, Brooklyn Museum',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Akofena.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4e/Akofena.png/500px-Akofena.png',
      urheber: 'Cropped by Pablo Busatto . Original file: Bosomba Amosah .',
      lizenz: 'Public domain',
    ),
  ),
  Symbolzeichen(
    id: 'goldener_stuhl',
    name: 'Goldener Stuhl',
    weitere: ['Sika Dwa Kofi'],
    gruppe: 'afrika',
    kultur: SymbolKultur.afrika,
    herkunft: 'Ghana, Aschanti, um 1700',
    bedeutung:
        'Der Stuhl soll vom Himmel gefallen sein und die Seele des Volkes '
        'enthalten. Niemand sitzt darauf, nicht einmal der König.',
    heute: 'Bei Festen der Aschanti.',
    wo: 'Auf der Flagge der Aschanti',
    bekannt:
        'Als der britische Gouverneur sich 1900 daraufsetzen wollte, begann '
        'ein Aufstand, geführt von Yaa Asantewaa.',
    aehnlich: ['akofena', 'krone'],
    such: ['aschanti', 'thron', 'seele'],
    wiki: 'Goldener Stuhl',
    wikidata: 'Q1471870',
    bild: Symbolbild(
      'Golden stool 31 January 1935.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/a/a3/Golden_stool_31_January_1935.jpg',
      urheber: 'UK gov',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'ife_kopf',
    name: 'Bronzekopf von Ife',
    weitere: ['Ori'],
    gruppe: 'afrika',
    kultur: SymbolKultur.afrika,
    herkunft: 'Nigeria, Yoruba, 12. bis 15. Jahrhundert',
    bedeutung: 'Der Kopf gilt bei den Yoruba als Sitz des Schicksals. Die fein '
        'gegossenen Köpfe zeigen wohl Könige.',
    heute: 'Zeichen nigerianischer Kultur.',
    wo: 'In Museen von Ife, Lagos und London',
    erzaehlt: 'Leo Frobenius hielt sie 1910 für Reste von Atlantis.',
    bekannt: 'Sie stammen von den Vorfahren der heutigen Yoruba.',
    aehnlich: ['goldener_stuhl', 'masken'],
    such: ['nigeria', 'yoruba', 'kopf'],
    wiki: 'Ile-Ife',
    wikidata: 'Q180084',
    bild: Symbolbild(
      'Ife Kings Head.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/b/b2/Ife_Kings_Head.jpg',
      urheber: 'User:Ukabia',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'nsibidi',
    name: 'Nsibidi',
    weitere: ['Zeichenschrift'],
    gruppe: 'afrika',
    kultur: SymbolKultur.afrika,
    herkunft: 'Südostnigeria und Kamerun, vor der Kolonialzeit',
    bedeutung: 'Die Zeichen stehen für Liebe, Streit, Reise oder Verhandlung. '
        'Einen Teil kannten nur Mitglieder des Ekpe-Bundes.',
    heute: 'In Kunst und Mode, im Film „Black Panther“.',
    wo: 'Auf Stoffen, Kalebassen und Haut',
    bekannt:
        'Zeichen aus dieser Schrift gelangten mit Verschleppten nach Kuba.',
    aehnlich: ['sankofa', 'veve'],
    such: ['schrift', 'geheimbund', 'nigeria'],
    wiki: 'Nsibidi-Schrift',
    wikidata: 'Q1707730',
    bild: Symbolbild(
      'Brooklyn Museum 1990.132.6 Ukara Cloth.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a1/Brooklyn_Museum_1990.132.6_Ukara_Cloth.jpg/500px-Brooklyn_Museum_1990.132.6_Ukara_Cloth.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY 3.0',
      zeigt: 'Ukara-Tuch der Igbo, Brooklyn Museum',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Nsibidi autonym.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b3/Nsibidi_autonym.svg/500px-Nsibidi_autonym.svg.png',
      urheber: 'Elphinstone Dayrell',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'ishango',
    name: 'Ishango-Knochen',
    gruppe: 'afrika',
    kultur: SymbolKultur.afrika,
    herkunft: 'Kongo, etwa 20.000 Jahre alt',
    bedeutung:
        'Auf einem Knochen stehen Kerben in Gruppen. Er gilt als eines der '
        'ältesten Zeugnisse des Zählens.',
    heute: 'In Museen und Büchern zur Mathematik.',
    wo: 'In Brüssel',
    erzaehlt: 'Er soll Primzahlen oder einen Mondkalender zeigen.',
    bekannt: 'Beides wurde vorgeschlagen und beides ist umstritten. Sicher ist '
        'nur, dass jemand absichtlich Kerben in Gruppen setzte.',
    aehnlich: ['mond', 'strichliste'],
    such: ['zählen', 'knochen', 'steinzeit'],
    wiki: 'Ishango-Knochen',
    wikidata: 'Q1077717',
    bild: Symbolbild(
      'Os d\'Ishango IRSNB.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/42/Os_d%27Ishango_IRSNB.JPG/500px-Os_d%27Ishango_IRSNB.JPG',
      urheber: 'Ben2',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Knochen von Ishango',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'san_eland',
    name: 'Elenantilope',
    weitere: ['Felsbilder der San'],
    gruppe: 'afrika',
    kultur: SymbolKultur.afrika,
    herkunft: 'Südliches Afrika, Jahrtausende alt',
    bedeutung:
        'Die größte Antilope spielt in Ritualen der San eine Hauptrolle. '
        'Ihr Bild steht für Kraft, die Heiler im Trancetanz suchen.',
    heute: 'Das Wappen Südafrikas greift die Felskunst der San auf.',
    wo: 'In den Drakensbergen',
    aehnlich: ['hirsch', 'zulu_perlen'],
    such: ['san', 'felsbild', 'trance'],
    wiki: 'Elenantilope',
    wikidata: 'Q216815',
    bild: Symbolbild(
      'ELANDS - San rock paintings at Eland Cave, Cathedral Peak, South Africa, 2017.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2f/ELANDS_-_San_rock_paintings_at_Eland_Cave%2C_Cathedral_Peak%2C_South_Africa%2C_2017.jpg/500px-ELANDS_-_San_rock_paintings_at_Eland_Cave%2C_Cathedral_Peak%2C_South_Africa%2C_2017.jpg',
      urheber: 'Josep M. Gracia',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Felsbilder der San in der Eland Cave, Drakensberge',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zulu_perlen',
    name: 'Perlensprache',
    weitere: ['Zulu-Liebesbriefe'],
    gruppe: 'afrika',
    kultur: SymbolKultur.afrika,
    herkunft: 'Südafrika, 19. und 20. Jahrhundert',
    bedeutung: 'Junge Frauen schickten Perlenbänder als Botschaft. Farbe und '
        'Dreiecke sagten etwas über Gefühle und Familienstand.',
    heute: 'Als Schmuck und Andenken.',
    wo: 'In Südafrika',
    bekannt: 'Die Bedeutung der Farben wechselte je nach Gegend, eine einzige '
        'Liste gibt es nicht.',
    aehnlich: ['san_eland', 'farbe_rot'],
    such: ['perlen', 'liebe', 'farben'],
    wiki: 'Zulu (Ethnie)',
    wikidata: 'Q129962',
    bild: Symbolbild(
      'National Museum of Ethnology, Osaka - Love letter made of beads - Zulu people in South Africa - Collected in 1996.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b7/National_Museum_of_Ethnology%2C_Osaka_-_Love_letter_made_of_beads_-_Zulu_people_in_South_Africa_-_Collected_in_1996.jpg/500px-National_Museum_of_Ethnology%2C_Osaka_-_Love_letter_made_of_beads_-_Zulu_people_in_South_Africa_-_Collected_in_1996.jpg',
      urheber: 'Yanajin33',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
      gross: true,
    ),
  ),
];
