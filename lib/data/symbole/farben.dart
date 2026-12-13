// Symbol-Lexikon, Gruppe „Farben“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleFarben = <Symbolzeichen>[
  Symbolzeichen(
    id: 'farbe_rot',
    name: 'Rot',
    gruppe: 'farben',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Älteste Malfarbe der Menschheit',
    zeichen: '🔴',
    asset: 'assets/images/icons3d/gem_red.webp',
    bedeutung:
        'Rot ist die Farbe von Blut und Feuer. Sie steht für Liebe, Gefahr '
        'und Macht, in China für Glück und Hochzeit.',
    heute: 'Bei Warnungen, Ampeln und politischen Bewegungen.',
    wo: 'Auf Stoppschildern, Herzen und Fahnen',
    erzaehlt: 'Stiere sollen auf Rot wütend werden.',
    bekannt: 'Stiere sehen kein Rot, sie reagieren auf die Bewegung des Tuchs.',
    aehnlich: ['farbe_schwarz', 'herz', 'stoppschild'],
    such: ['liebe', 'gefahr', 'blut'],
    wiki: 'Rot',
    wikidata: 'Q3142',
    bild: Symbolbild(
      'Altamira Ocre MHNT.PRE.2012.0.611.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/ca/Altamira_Ocre_MHNT.PRE.2012.0.611.jpg/500px-Altamira_Ocre_MHNT.PRE.2012.0.611.jpg',
      urheber: 'Didier Descouens',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Ocker aus der Höhle von Altamira, Spanien, rund 15.000 Jahre alt',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'farbe_schwarz',
    name: 'Schwarz',
    gruppe: 'farben',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Ägypten und Europa',
    zeichen: '⚫',
    asset: 'assets/images/icons3d/gem_black.webp',
    bedeutung:
        'Schwarz steht in Europa für Trauer, Ernst und Eleganz. In Ägypten '
        'war es die Farbe der fruchtbaren Erde und des Lebens.',
    heute: 'Bei Trauer, Mode und Roben.',
    wo: 'Bei Beerdigungen und vor Gericht',
    aehnlich: ['farbe_weiss', 'schwarze_flagge'],
    such: ['trauer', 'eleganz', 'nacht'],
    wiki: 'Schwarz',
    wikidata: 'Q23445',
    bild: Symbolbild(
      'Dress (AM 1966.41-3).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/72/Dress_%28AM_1966.41-3%29.jpg/500px-Dress_%28AM_1966.41-3%29.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY 4.0',
      zeigt: 'Oberteil eines schwarzen Satinkleids, Auckland Museum',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'farbe_weiss',
    name: 'Weiß',
    gruppe: 'farben',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Viele Kulturen',
    zeichen: '⚪',
    asset: 'assets/images/icons3d/gem_white.webp',
    bedeutung:
        'Weiß steht in Europa für Reinheit und Frieden. In Teilen Asiens '
        'ist es die Farbe der Trauer.',
    heute: 'Bei Hochzeiten, Taufen und als Parlamentärsflagge.',
    wo: 'Auf Brautkleidern und weißen Fahnen',
    bekannt: 'Das weiße Brautkleid wurde erst durch Königin Victoria 1840 zur '
        'Mode.',
    aehnlich: ['farbe_schwarz', 'taube'],
    such: ['reinheit', 'frieden', 'hochzeit'],
    wiki: 'Weiß',
    wikidata: 'Q23444',
    bild: Symbolbild(
      'Victoria of baden wedding.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2a/Victoria_of_baden_wedding.jpg/500px-Victoria_of_baden_wedding.jpg',
      urheber: 'Smycka sth',
      lizenz: 'Public domain',
      zeigt: 'Victoria von Baden als Braut, 1881',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'farbe_blau',
    name: 'Blau',
    gruppe: 'farben',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Ägypten und Europa',
    zeichen: '🔵',
    asset: 'assets/images/icons3d/gem_blue.webp',
    bedeutung:
        'Blau steht für Himmel, Wasser, Treue und Ruhe. Der Farbstoff aus '
        'Lapislazuli war so teuer, dass Maler ihn für Maria aufhoben.',
    heute: 'Bei UNO, EU und vielen Banken.',
    wo: 'Auf Mariengemälden und Uniformen',
    bekannt:
        '„Blaues Blut“ kommt vom spanischen Adel, bei dem durch helle Haut '
        'die Adern schimmerten.',
    aehnlich: ['farbe_rot', 'vereinte_nationen'],
    such: ['himmel', 'treue', 'maria'],
    wiki: 'Blau',
    wikidata: 'Q1088',
    bild: Symbolbild(
      'Ultramarinepigment.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/67/Ultramarinepigment.jpg/500px-Ultramarinepigment.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      zeigt: 'Farbpulver Ultramarin',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'farbe_gruen',
    name: 'Grün',
    gruppe: 'farben',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Viele Kulturen',
    zeichen: '🟢',
    asset: 'assets/images/icons3d/gem_green.webp',
    bedeutung:
        'Grün steht für Natur, Wachstum und Hoffnung. Im Islam ist es die '
        'Farbe des Paradieses.',
    heute: 'Bei Umweltgruppen, Ampeln und Flaggen.',
    wo: 'Auf Flaggen von Saudi-Arabien und Irland',
    erzaehlt: 'Grün soll Unglück am Theater bringen.',
    bekannt: 'Grüne Farben enthielten im 19. Jahrhundert oft Arsen und waren '
        'wirklich giftig.',
    aehnlich: ['farbe_gelb', 'kleeblatt', 'recycling'],
    such: ['natur', 'hoffnung', 'arsen'],
    wiki: 'Grün',
    wikidata: 'Q3133',
    bild: Symbolbild(
      'Malachite, Zaire.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/55/Malachite%2C_Zaire.jpg/500px-Malachite%2C_Zaire.jpg',
      urheber: 'JJ Harrison ( https://www.jjharrison.com.au/ )',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Malachit, ein grünes Mineral',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'farbe_gelb',
    name: 'Gelb',
    gruppe: 'farben',
    kultur: SymbolKultur.weltweit,
    herkunft: 'China und Europa',
    zeichen: '🟡',
    asset: 'assets/images/icons3d/gem_yellow.webp',
    bedeutung:
        'Gelb ist die Farbe der Sonne. In China gehörte sie dem Kaiser. In '
        'Europa musste sie oft von Ausgegrenzten getragen werden.',
    heute: 'Als Warnfarbe und bei der Post.',
    wo: 'Auf Warnschildern und Briefkästen',
    bekannt: 'Den Zwang zum gelben Zeichen für Juden gab es schon im '
        'Mittelalter, die Nationalsozialisten griffen ihn auf.',
    aehnlich: ['farbe_gruen', 'davidstern', 'sonne'],
    such: ['kaiser', 'warnung', 'neid'],
    wiki: 'Gelb',
    wikidata: 'Q943',
    bild: Symbolbild(
      'Xuanzong of Ming.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/df/Xuanzong_of_Ming.jpg/500px-Xuanzong_of_Ming.jpg',
      urheber: 'Unbekannt, Ming-Zeit',
      lizenz: 'Public domain',
      zeigt: 'Bildnis des Ming-Kaisers Yongle',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'farbe_violett',
    name: 'Violett und Purpur',
    gruppe: 'farben',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Phönizien und Rom',
    zeichen: '🟣',
    asset: 'assets/images/icons3d/gem_violet.webp',
    bedeutung: 'Purpur aus Meeresschnecken war kostbarer als Gold und den '
        'Herrschenden vorbehalten. Violett steht heute für Buße, '
        'Spiritualität und Frauenrechte.',
    heute: 'In der Kirche zur Fastenzeit und in der Frauenbewegung.',
    wo: 'Auf Bischofsgewändern',
    bekannt: 'Für ein einziges Gramm brauchte man rund 10.000 Schnecken.',
    aehnlich: ['farbe_rot', 'bischofsstab'],
    such: ['kaiser', 'schnecke', 'frauen'],
    wiki: 'Purpur (Farbstoff)',
    wikidata: 'Q5180360',
    bild: Symbolbild(
      'Emperor Justinian and his retinue. San Vitale. Ravena, Italy 2.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b3/Emperor_Justinian_and_his_retinue._San_Vitale._Ravena%2C_Italy_2.jpg/500px-Emperor_Justinian_and_his_retinue._San_Vitale._Ravena%2C_Italy_2.jpg',
      urheber: 'Ввласенко',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Kaiser Justinian im Purpurmantel, Mosaik in Ravenna',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'farbe_gold',
    name: 'Gold (Farbe)',
    gruppe: 'farben',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Viele Kulturen',
    zeichen: '🟡',
    asset: 'assets/images/icons3d/coin.webp',
    bedeutung: 'Gold glänzt und vergeht nicht. Es steht für Sonne, Götter und '
        'Sieg.',
    heute: 'Bei Medaillen, Kuppeln und Hochzeiten.',
    wo: 'Auf Ikonen und Siegerpodesten',
    aehnlich: ['gold_sonne', 'krone', 'heiligenschein'],
    such: ['sieg', 'sonne', 'reichtum'],
    wiki: 'Gold (Farbe)',
    wikidata: 'Q208045',
    bild: Symbolbild(
      'Gold Death Mask of Tutankhamun.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4a/Gold_Death_Mask_of_Tutankhamun.jpg/500px-Gold_Death_Mask_of_Tutankhamun.jpg',
      urheber: 'Thomas Clouet',
      lizenz: 'CC BY 4.0',
      zeigt: 'Goldmaske des Tutanchamun',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'farbe_orange',
    name: 'Orange und Safran',
    gruppe: 'farben',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Indien und Niederlande',
    zeichen: '🟠',
    asset: 'assets/images/icons3d/gem_orange.webp',
    bedeutung: 'Safran und Orange tragen Mönche und Asketen als Zeichen des '
        'Verzichts. In den Niederlanden steht Orange für das Königshaus.',
    heute: 'Bei Mönchen, Fans und der Müllabfuhr.',
    wo: 'In Klöstern und Stadien',
    erzaehlt: 'Möhren sollen den Niederlanden zuliebe orange gezüchtet worden '
        'sein.',
    bekannt: 'Orange Möhren verbreiteten sich dort im 17. Jahrhundert. Dass es '
        'dem Königshaus galt, ist nicht belegt.',
    aehnlich: ['farbe_gelb', 'dharmachakra'],
    such: ['mönche', 'niederlande', 'safran'],
    wiki: 'Orange (Farbe)',
    wikidata: 'Q39338',
    bild: Symbolbild(
      'Buddhist monk 1.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/31/Buddhist_monk_1.jpg/500px-Buddhist_monk_1.jpg',
      urheber: 'Brian Jeffery Beggerly from S\'pore',
      lizenz: 'CC BY 2.0',
      zeigt: 'Buddhistischer Mönch',
      foto: true,
    ),
  ),
];
