// Symbol-Lexikon, Gruppe „Amerika“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleAmerika = <Symbolzeichen>[
  Symbolzeichen(
    id: 'medizinrad',
    name: 'Medizinrad',
    weitere: ['Medicine Wheel'],
    gruppe: 'amerika',
    kultur: SymbolKultur.amerika,
    herkunft:
        'Nordamerikanische Plains, Steinkreise bis zu mehrere tausend Jahre '
        'alt',
    bedeutung: 'Ein Kreis mit vier Speichen steht für Himmelsrichtungen, '
        'Jahreszeiten und Lebensalter. Jedes Volk hat eigene Farben und '
        'Lehren dazu.',
    heute: 'In Zeremonien und Beratungsarbeit.',
    wo: 'Am Medicine Mountain in Wyoming',
    bekannt:
        'Das farbige Rad als allgemeines „indianisches“ Zeichen verbreitete '
        'sich erst im 20. Jahrhundert.',
    aehnlich: ['radkreuz', 'mandala', 'traumfaenger'],
    such: ['himmelsrichtungen', 'plains', 'kreis'],
    wiki: 'Medicine Wheel',
    wikidata: 'Q1060893',
    bild: Symbolbild(
      'MedicineWheel.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/91/MedicineWheel.jpg/500px-MedicineWheel.jpg',
      urheber: 'U.S. Forest Service Photo',
      lizenz: 'Public domain',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'traumfaenger',
    name: 'Traumfänger',
    weitere: ['Dreamcatcher'],
    gruppe: 'amerika',
    kultur: SymbolKultur.amerika,
    herkunft: 'Ojibwe, Nordamerika',
    bedeutung: 'Ein Reif mit Netz hängt über dem Bett der Kinder. Er soll böse '
        'Träume fangen und gute durchlassen.',
    heute: 'Als Deko in aller Welt.',
    wo: 'In Schlafzimmern und Autos',
    erzaehlt: 'Er gilt als uralter Brauch aller „Indianer“.',
    bekannt: 'Er stammt von den Ojibwe und verbreitete sich erst in den 1960er '
        'und 70er Jahren. Viele Angehörige dieser Völker sehen die '
        'Massenware kritisch.',
    aehnlich: ['medizinrad', 'spinne'],
    such: ['traum', 'netz', 'ojibwe'],
    wiki: 'Traumfänger',
    wikidata: 'Q257179',
    bild: Symbolbild(
      'Atrapasuenos.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d4/Atrapasuenos.jpg/500px-Atrapasuenos.jpg',
      urheber: 'Jorge Barrios',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'totempfahl',
    name: 'Totempfahl',
    gruppe: 'amerika',
    kultur: SymbolKultur.amerika,
    herkunft: 'Nordwestküste Nordamerikas',
    zeichen: '🗿',
    bedeutung:
        'Geschnitzte Figuren erzählen die Geschichte einer Familie, etwa '
        'Rabe, Bär oder Orca. Es sind Wappen und Denkmäler, keine Götter.',
    heute: 'In Kanada und Alaska.',
    wo: 'In Vancouver und auf Haida Gwaii',
    erzaehlt: '„Am unteren Ende des Totempfahls“ meint im Englischen den '
        'Geringsten.',
    bekannt: 'Oft ist die unterste Figur gerade die wichtigste.',
    aehnlich: ['rabe', 'thunderbird'],
    such: ['haida', 'familie', 'schnitzerei'],
    wiki: 'Wappenpfahl',
    wikidata: 'Q83809',
    bild: Symbolbild(
      'Totempfähle im Stanley Park P5270309.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bc/Totempf%C3%A4hle_im_Stanley_Park_P5270309.JPG/500px-Totempf%C3%A4hle_im_Stanley_Park_P5270309.JPG',
      urheber: 'Hans-Peter Eckhardt 16:14, 21. Jun. 2007 (CEST)',
      lizenz: 'CC BY-SA 2.0 de',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'thunderbird',
    name: 'Donnervogel',
    weitere: ['Thunderbird'],
    gruppe: 'amerika',
    kultur: SymbolKultur.amerika,
    herkunft: 'Viele Völker Nordamerikas',
    zeichen: '🦅',
    asset: 'assets/images/icons3d/cab_eagle.webp',
    bedeutung:
        'Der riesige Vogel macht mit den Flügeln Donner und mit den Augen '
        'Blitze. Er kämpft gegen Wesen der Tiefe.',
    heute: 'In Kunst, Vereins- und Automarken.',
    wo: 'Auf Totempfählen und Felsbildern',
    aehnlich: ['totempfahl', 'adler', 'blitz'],
    such: ['donner', 'vogel', 'gewitter'],
    wiki: 'Donnervogel (Mythologie)',
    wikidata: 'Q264471',
    bild: Symbolbild(
      'Thunderbird on Totem Pole.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9c/Thunderbird_on_Totem_Pole.jpg/500px-Thunderbird_on_Totem_Pole.jpg',
      urheber: 'Dr Haggis',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'quetzalcoatl',
    name: 'Gefiederte Schlange',
    weitere: ['Quetzalcoatl', 'Kukulkan'],
    gruppe: 'amerika',
    kultur: SymbolKultur.amerika,
    herkunft: 'Mexiko, seit Teotihuacan, 3. Jahrhundert',
    zeichen: '🐍',
    asset: 'assets/images/icons3d/cab_snake.webp',
    bedeutung:
        'Vogel und Schlange verbinden Himmel und Erde. Der Gott brachte den '
        'Menschen Wind, Mais und Wissen.',
    heute: 'In Kunst und Tourismus Mexikos.',
    wo: 'In Teotihuacan und Chichén Itzá',
    erzaehlt: 'Die Azteken sollen Cortés für den zurückgekehrten Gott gehalten '
        'haben.',
    bekannt: 'Diese Geschichte taucht erst Jahrzehnte nach der Eroberung in '
        'Texten auf und gilt vielen Forschern als nachträglich.',
    aehnlich: ['schlange', 'sonnenstein'],
    such: ['maya', 'azteken', 'pyramide'],
    wiki: 'Quetzalcoatl',
    wikidata: 'Q179818',
    bild: Symbolbild(
      'Teotihuacan Feathered Serpent (Jami Dwyer).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0f/Teotihuacan_Feathered_Serpent_%28Jami_Dwyer%29.jpg/500px-Teotihuacan_Feathered_Serpent_%28Jami_Dwyer%29.jpg',
      urheber: 'Jami Dwyer',
      lizenz: 'CC BY-SA 2.0',
      zeigt: 'Gefiederte Schlange in Teotihuacán',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'sonnenstein',
    name: 'Aztekischer Sonnenstein',
    weitere: ['Aztekenkalender'],
    gruppe: 'amerika',
    kultur: SymbolKultur.amerika,
    herkunft: 'Mexiko-Stadt, frühes 16. Jahrhundert',
    bedeutung: 'In der Mitte blickt ein Göttergesicht, umgeben von vier '
        'vergangenen Weltzeitaltern und zwanzig Tageszeichen.',
    heute: 'Auf Münzen und Andenken Mexikos.',
    wo: 'Im Anthropologischen Museum in Mexiko-Stadt',
    erzaehlt: '2012 sollte nach diesem Stein die Welt untergehen.',
    bekannt:
        'Der Stein ist aztekisch. Das Datum 2012 kam aus der Langen Zählung '
        'der Maya, dort endete nur ein Abschnitt und der nächste begann.',
    aehnlich: ['quetzalcoatl', 'maya_zahlen'],
    such: ['kalender', 'azteken', '2012'],
    wiki: 'Stein der Sonne',
    wikidata: 'Q786806',
    bild: Symbolbild(
      '1479 Stein der fünften Sonne, sog. Aztekenkalender, Ollin Tonatiuh anagoria.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b1/1479_Stein_der_f%C3%BCnften_Sonne%2C_sog._Aztekenkalender%2C_Ollin_Tonatiuh_anagoria.JPG/500px-1479_Stein_der_f%C3%BCnften_Sonne%2C_sog._Aztekenkalender%2C_Ollin_Tonatiuh_anagoria.JPG',
      urheber: 'Anagoria',
      lizenz: 'CC BY 3.0',
      zeigt: 'Sonnenstein der Azteken, 1479',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'maya_zahlen',
    name: 'Maya-Null',
    weitere: ['Muschelzeichen'],
    gruppe: 'amerika',
    kultur: SymbolKultur.amerika,
    herkunft: 'Mittelamerika, seit etwa 4. Jahrhundert',
    bedeutung:
        'Punkte zählen eins, Striche fünf, eine Muschel bedeutet null. Die '
        'Maya rechneten mit der Null unabhängig von Indien.',
    heute: 'In Museen und Unterricht.',
    wo: 'Auf Stelen und in Handschriften',
    aehnlich: ['sonnenstein', 'null'],
    such: ['null', 'rechnen', 'maya'],
    wiki: 'Maya-Zahlschrift',
    wikidata: 'Q335109',
    bild: Symbolbild(
      'Maya Hieroglyphs Plate 32.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0f/Maya_Hieroglyphs_Plate_32.jpg/500px-Maya_Hieroglyphs_Plate_32.jpg',
      urheber: 'Sylvanus Morley',
      lizenz: 'Public domain',
      zeigt: 'Seite aus dem Dresdner Codex. Punkte und Balken sind die Zahlen',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Mayan00 19.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/43/Mayan00_19.svg/500px-Mayan00_19.svg.png',
      urheber: 'sarang',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'adler_schlange',
    name: 'Adler mit Schlange',
    weitere: ['Gründungszeichen Mexikos'],
    gruppe: 'amerika',
    kultur: SymbolKultur.amerika,
    herkunft: 'Mexica, Gründung von Tenochtitlan 1325',
    zeichen: '🦅',
    asset: 'assets/images/icons3d/cab_eagle.webp',
    bedeutung:
        'Ein Gott versprach den Mexica eine Heimat, wo ein Adler auf einem '
        'Kaktus sitzt. Dort gründeten sie die Stadt, auf der heute '
        'Mexiko-Stadt liegt.',
    heute: 'Auf der Flagge Mexikos.',
    wo: 'Auf Flagge und Münzen',
    bekannt: 'Manche frühen Bilder zeigen den Adler ohne Schlange.',
    aehnlich: ['adler', 'quetzalcoatl'],
    such: ['mexiko', 'kaktus', 'flagge'],
    wiki: 'Wappen Mexikos',
    wikidata: 'Q170867',
    bild: Symbolbild(
      'Codex Mendoza folio 2r.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e2/Codex_Mendoza_folio_2r.jpg/500px-Codex_Mendoza_folio_2r.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      zeigt: 'Gründung von Tenochtitlan im Codex Mendoza, 16. Jahrhundert',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Coat of arms of Mexico.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2a/Coat_of_arms_of_Mexico.svg/500px-Coat_of_arms_of_Mexico.svg.png',
      urheber:
          'Omar Alejandro Covarrubias Neri based on the arms by Francisco Eppens Helguera (',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'nazca_kolibri',
    name: 'Kolibri von Nazca',
    weitere: ['Nazca-Linien'],
    gruppe: 'amerika',
    kultur: SymbolKultur.amerika,
    herkunft: 'Peru, etwa 200 v. Chr. bis 600 n. Chr.',
    bedeutung:
        'Riesige Tiere und Linien wurden in den Wüstenboden gescharrt. Sie '
        'hängen vermutlich mit Wasser, Prozessionen und Göttern zusammen.',
    heute: 'Welterbe und Wahrzeichen Perus.',
    wo: 'In der Wüste zwischen Nazca und Palpa',
    erzaehlt:
        'Erich von Däniken deutete sie als Landebahnen für Außerirdische.',
    bekannt: 'Der weiche Boden eignet sich nicht zum Landen. Mit Pflöcken und '
        'Schnüren lassen sich die Figuren gut übertragen.',
    aehnlich: ['chakana', 'sphinx'],
    such: ['peru', 'geoglyphen', 'vogel'],
    wiki: 'Nazca-Linien',
    wikidata: 'Q2620036',
    bild: Symbolbild(
      'Líneas de Nazca, Nazca, Perú, 2015-07-29, DD 52.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a5/L%C3%ADneas_de_Nazca%2C_Nazca%2C_Per%C3%BA%2C_2015-07-29%2C_DD_52.JPG/500px-L%C3%ADneas_de_Nazca%2C_Nazca%2C_Per%C3%BA%2C_2015-07-29%2C_DD_52.JPG',
      urheber: 'Diego Delso',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Kolibri der Nazca-Linien, Peru',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'chakana',
    name: 'Chakana',
    weitere: ['Andenkreuz'],
    gruppe: 'amerika',
    kultur: SymbolKultur.amerika,
    herkunft: 'Andenraum, Formen seit Tiwanaku',
    bedeutung:
        'Das Stufenkreuz wird als Verbindung von Unterwelt, Erde und Himmel '
        'gelesen. Der Name wird mit „Brücke“ übersetzt.',
    heute: 'Zeichen der Andenvölker.',
    wo: 'An Steinen in Bolivien und Peru',
    bekannt: 'Stufenmotive sind alt. Die heute verbreiteten genauen Deutungen '
        'stammen aus dem 20. Jahrhundert.',
    aehnlich: ['radkreuz', 'nazca_kolibri'],
    such: ['inka', 'kreuz', 'anden'],
    wiki: 'Andenkreuz',
    wikidata: 'Q490394',
    bild: Symbolbild(
      'CruzzersChakana.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ab/CruzzersChakana.jpg/500px-CruzzersChakana.jpg',
      urheber: 'Cruzzer2',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Anhänger aus Stein in Form der Chakana',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Tawa chakana.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d5/Tawa_chakana.svg/500px-Tawa_chakana.svg.png',
      urheber: 'Huhsunqu',
      lizenz: 'CC BY-SA 2.5',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'mann_im_labyrinth',
    name: 'Mann im Labyrinth',
    weitere: ['I’itoi'],
    gruppe: 'amerika',
    kultur: SymbolKultur.amerika,
    herkunft: 'Tohono O’odham, Arizona',
    bedeutung:
        'Eine Figur steht am Eingang eines Labyrinths. Der Weg zeigt das '
        'Leben mit seinen Wendungen bis zur Mitte.',
    heute: 'Siegel der Tohono O’odham Nation.',
    wo: 'Auf Körben und Silberschmuck',
    bekannt: 'Das Muster gleicht dem kretischen Labyrinth. Ob es von dort kam '
        'oder eigenständig entstand, ist nicht geklärt.',
    aehnlich: ['labyrinth', 'medizinrad'],
    such: ['arizona', 'lebensweg'],
    wiki: 'Tohono O’Odham',
    wikidata: 'Q1937531',
    bild: Symbolbild(
      'Man in the maze.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9b/Man_in_the_maze.jpg/500px-Man_in_the_maze.jpg',
      urheber: 'Jared Tarbell',
      lizenz: 'CC BY 2.0',
      zeigt: 'Das Motiv als runde Wandtafel',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'kokopelli',
    name: 'Kokopelli',
    weitere: ['Flötenspieler'],
    gruppe: 'amerika',
    kultur: SymbolKultur.amerika,
    herkunft: 'Südwesten der USA, Felsbilder seit etwa 1000 Jahren',
    bedeutung:
        'Ein buckliger Flötenspieler bringt Regen, Fruchtbarkeit und Musik.',
    heute: 'Auf Andenken und Schmuck.',
    wo: 'Auf Felsbildern und Keramik',
    bekannt: 'Der Name kommt von einer Figur der Hopi. Ob die alten Bilder '
        'dieselbe Gestalt meinen, ist unsicher.',
    aehnlich: ['medizinrad', 'didgeridoo'],
    such: ['flöte', 'hopi', 'fruchtbarkeit'],
    wiki: 'Kokopelli',
    wikidata: 'Q1364569',
    bild: Symbolbild(
      'Kokopelli 1.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7e/Kokopelli_1.jpg/500px-Kokopelli_1.jpg',
      urheber: 'Carptrash ( talk ) aka Einar Einarsson Kvaran',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'veve',
    name: 'Veve',
    weitere: ['Vodou-Zeichen'],
    gruppe: 'amerika',
    kultur: SymbolKultur.amerika,
    herkunft: 'Haiti, westafrikanische und indigene Wurzeln',
    bedeutung:
        'Mit Maismehl zeichnet man auf den Boden das Zeichen eines Geistes '
        'und lädt ihn ein. Das Herz gehört Erzulie, das Kreuz Papa Legba '
        'oder Baron Samedi.',
    heute: 'Im haitianischen Vodou.',
    wo: 'In Tempeln und auf Fahnen',
    erzaehlt: 'Vodou gilt in Filmen als Magie mit Nadelpuppen.',
    bekannt: 'Vodou ist eine Religion. Die Nadelpuppe stammt eher aus '
        'europäischen Zauberbräuchen und aus Hollywood.',
    aehnlich: ['nsibidi', 'herz'],
    such: ['haiti', 'vodou', 'geist'],
    wiki: 'Veve',
    wikidata: 'Q947041',
    bild: Symbolbild(
      'Collectie Nationaal Museum van Wereldculturen AM-670-9 Dambala Haiti.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/76/Collectie_Nationaal_Museum_van_Wereldculturen_AM-670-9_Dambala_Haiti.jpg/500px-Collectie_Nationaal_Museum_van_Wereldculturen_AM-670-9_Dambala_Haiti.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      zeigt: 'Bestickte Fahne für den Geist Damballa aus Haiti, Wereldmuseum',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Vevé Ezili Dantor.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/27/Vev%C3%A9_Ezili_Dantor.jpg/500px-Vev%C3%A9_Ezili_Dantor.jpg',
      urheber: 'Oficinalis',
      lizenz: 'CC BY-SA 4.0',
    ),
  ),
  Symbolzeichen(
    id: 'calavera',
    name: 'Calavera',
    weitere: ['Totenkopf aus Zucker'],
    gruppe: 'amerika',
    kultur: SymbolKultur.amerika,
    herkunft: 'Mexiko, Tag der Toten',
    zeichen: '💀',
    asset: 'assets/images/icons3d/cab_skull.webp',
    bedeutung:
        'Bunte Schädel aus Zucker begrüßen die Verstorbenen, die in dieser '
        'Nacht zu Besuch kommen. Der Tod gehört hier zum Leben.',
    heute: 'Am 1. und 2. November.',
    wo: 'Auf Hausaltären und Märkten',
    bekannt:
        'Die elegante Dame „La Catrina“ zeichnete José Guadalupe Posada um '
        '1910 als Spott auf die Reichen.',
    aehnlich: ['totenkopf', 'totenkopf_loge'],
    such: ['mexiko', 'schädel', 'ahnen'],
    wiki: 'Tag der Toten',
    wikidata: 'Q309256',
    bild: Symbolbild(
      'Alfeñiques 3.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3b/Alfe%C3%B1iques_3.jpg/500px-Alfe%C3%B1iques_3.jpg',
      urheber: 'Tomás Castelazo',
      lizenz: 'CC BY-SA 2.5',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'didgeridoo',
    name: 'Didgeridoo',
    gruppe: 'amerika',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Nordaustralien, Aborigines',
    bedeutung: 'Das Blasinstrument aus ausgehöhltem Holz begleitet Zeremonien. '
        'Bemalungen zeigen Tiere und Muster der jeweiligen Gemeinschaft.',
    heute: 'In Zeremonien und Weltmusik.',
    wo: 'Im Arnhemland',
    erzaehlt: 'Das Instrument soll 40.000 Jahre alt sein.',
    bekannt: 'Felsbilder deuten auf etwa 1500 Jahre hin. Viel älter ist die '
        'Kultur der Menschen, nicht unbedingt das Instrument.',
    aehnlich: ['kokopelli', 'regenbogenschlange'],
    such: ['australien', 'musik', 'aborigines'],
    wiki: 'Didgeridoo',
    wikidata: 'Q189388',
    bild: Symbolbild(
      'Didgeridoo player.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/71/Didgeridoo_player.jpg/500px-Didgeridoo_player.jpg',
      urheber: '-jkb-',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'regenbogenschlange',
    name: 'Regenbogenschlange',
    gruppe: 'amerika',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Australien, Aborigines',
    zeichen: '🌈',
    asset: 'assets/images/icons3d/cab_rainbow_cloud.webp',
    bedeutung:
        'Das Schöpferwesen formte Flüsse und Täler, als es über das Land '
        'zog. Es lebt in Wasserlöchern und steht für Regen und '
        'Fruchtbarkeit.',
    heute: 'In Kunst und Erzählungen.',
    wo: 'Auf Felsbildern im Kakadu-Nationalpark',
    aehnlich: ['schlange', 'midgardschlange'],
    such: ['australien', 'schöpfung', 'wasser'],
    wiki: 'Regenbogenschlange',
    wikidata: 'Q1476490',
    bild: Symbolbild(
      'RainbowSerpent.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/a/a7/RainbowSerpent.jpg',
      urheber: 'The original uploader was Digitaltribes at English Wikipedia .',
      lizenz: 'CC BY 2.5',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'koru',
    name: 'Koru',
    weitere: ['Farnspirale'],
    gruppe: 'amerika',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Neuseeland, Māori',
    zeichen: '🌿',
    asset: 'assets/images/icons3d/spiral.webp',
    bedeutung:
        'Der junge Farn rollt sich auf. Das Zeichen steht für neues Leben, '
        'Wachstum und Frieden.',
    heute: 'In Schnitzerei, Schmuck und im Logo von Air New Zealand.',
    wo: 'An Versammlungshäusern und als Anhänger',
    aehnlich: ['spirale', 'triskele'],
    such: ['neuseeland', 'farn', 'maori'],
    wiki: 'Koru (Symbol)',
    wikidata: 'Q3108354',
    bild: Symbolbild(
      'Koru Unfurling.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e9/Koru_Unfurling.JPG/500px-Koru_Unfurling.JPG',
      urheber: 'Jon Radoff',
      lizenz: 'CC BY 2.5',
      foto: true,
      gross: true,
    ),
  ),
];
