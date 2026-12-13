// Symbol-Lexikon, Gruppe „Japan“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleJapan = <Symbolzeichen>[
  Symbolzeichen(
    id: 'chrysantheme',
    name: 'Chrysanthemensiegel',
    weitere: ['Kiku no Gomon'],
    gruppe: 'japan',
    kultur: SymbolKultur.japan,
    herkunft: 'Japan, Kaiserhaus seit dem 12. und 13. Jahrhundert',
    zeichen: '🌼',
    bedeutung:
        'Die Blüte mit 16 Blättern steht für den Kaiser und lässt an die '
        'Sonne denken.',
    heute: 'Auf japanischen Reisepässen und am Kaiserpalast.',
    wo: 'An Toren, Pässen und Schreinen',
    bekannt: 'Andere durften die Form mit 16 vollen Blättern nicht verwenden.',
    aehnlich: ['sonne', 'sonnenflagge', 'mon'],
    such: ['kaiser', 'blume', 'siegel'],
    wiki: 'Nationales und Kaiserliches Siegel Japans',
    wikidata: 'Q170556',
    bild: Symbolbild(
      'Yasukuni Shrine Sinmon.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/52/Yasukuni_Shrine_Sinmon.jpg/500px-Yasukuni_Shrine_Sinmon.jpg',
      urheber: 'Kakidai',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Tor des Yasukuni-Schreins in Tokio',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Imperial Seal of Japan.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/37/Imperial_Seal_of_Japan.svg/500px-Imperial_Seal_of_Japan.svg.png',
      urheber: 'Philip Nilsson',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'mon',
    name: 'Mon',
    weitere: ['Familienwappen', 'Kamon'],
    gruppe: 'japan',
    kultur: SymbolKultur.japan,
    herkunft: 'Japan, seit der Heian-Zeit, 12. Jahrhundert',
    bedeutung:
        'Einfarbige runde Zeichen kennzeichneten Adelsfamilien und später '
        'fast alle Häuser. Häufig sind Pflanzen, Vögel und Fächer.',
    heute: 'Auf Kimonos, Grabsteinen und Firmenzeichen.',
    wo: 'Auf Fahnen, Dachziegeln und Kleidung',
    bekannt: 'Das Zeichen von Mitsubishi verbindet zwei alte Familienwappen.',
    aehnlich: ['chrysantheme', 'malve', 'mitsubishi'],
    such: ['familie', 'wappen', 'samurai'],
    wiki: 'Mon (Japan)',
    wikidata: 'Q600964',
    bild: Symbolbild(
      'Samurai armor with Matsumae family crest, Japan, view 2 - Glenbow Museum - DSC00599.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/44/Samurai_armor_with_Matsumae_family_crest%2C_Japan%2C_view_2_-_Glenbow_Museum_-_DSC00599.JPG/500px-Samurai_armor_with_Matsumae_family_crest%2C_Japan%2C_view_2_-_Glenbow_Museum_-_DSC00599.JPG',
      urheber: 'Daderot',
      lizenz: 'CC0',
      zeigt: 'Rüstung mit dem Wappen der Familie Matsumae',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Japanese family crest takanoha.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ee/Japanese_family_crest_takanoha.svg/500px-Japanese_family_crest_takanoha.svg.png',
      urheber: 'Kace Kaminaga / Kubo Michal',
      lizenz: 'CC BY-SA 2.5',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'malve',
    name: 'Tokugawa-Wappen',
    weitere: ['Drei Haselwurzblätter'],
    gruppe: 'japan',
    kultur: SymbolKultur.japan,
    herkunft: 'Japan, Shogune der Edo-Zeit, 1603 bis 1868',
    bedeutung:
        'Drei herzförmige Blätter in einem Kreis standen für die Familie '
        'der Shogune.',
    heute: 'In Museen, Schreinen und Filmen.',
    wo: 'In Nikko',
    bekannt:
        'In japanischen Fernsehserien genügt das Vorzeigen, und alle Gegner '
        'fallen auf die Knie.',
    aehnlich: ['mon', 'chrysantheme'],
    such: ['shogun', 'edo'],
    wiki: 'Tokugawa',
    wikidata: 'Q1412769',
    bild: Symbolbild(
      'NikkoTokugawaCrest4878a.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/87/NikkoTokugawaCrest4878a.jpg/500px-NikkoTokugawaCrest4878a.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'torii',
    name: 'Torii',
    weitere: ['Schreintor'],
    gruppe: 'japan',
    kultur: SymbolKultur.japan,
    herkunft: 'Japan, Shinto',
    zeichen: '⛩',
    asset: 'assets/images/icons3d/temple.webp',
    bedeutung:
        'Das Tor trennt den Alltag vom heiligen Bereich. Wer hindurchgeht, '
        'betritt den Ort der Götter.',
    heute: 'Auf Landkarten Zeichen für einen Schrein.',
    wo: 'In Miyajima und Fushimi Inari',
    aehnlich: ['shimenawa', 'sonne'],
    such: ['shinto', 'tor', 'schrein'],
    wiki: 'Torii',
    wikidata: 'Q234731',
    bild: Symbolbild(
      'Itsukushima Gate.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0e/Itsukushima_Gate.jpg/500px-Itsukushima_Gate.jpg',
      urheber: 'JordyMeow',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Tor im Meer vor Itsukushima',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'shimenawa',
    name: 'Shimenawa',
    weitere: ['Heiliges Seil'],
    gruppe: 'japan',
    kultur: SymbolKultur.japan,
    herkunft: 'Japan, Shinto',
    bedeutung: 'Ein gedrehtes Reisstrohseil mit Zickzackstreifen aus Papier '
        'umgrenzt heilige Orte, Bäume und Felsen.',
    heute: 'An Schreinen und zu Neujahr.',
    wo: 'Am Schrein von Izumo',
    aehnlich: ['torii', 'gordischer_knoten'],
    such: ['seil', 'shinto', 'reinheit'],
    wiki: 'Shimenawa',
    wikidata: 'Q1887421',
    bild: Symbolbild(
      'Izumo-taisha Shrine, Izumo City, Shimane Prefecture, May 2008.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/67/Izumo-taisha_Shrine%2C_Izumo_City%2C_Shimane_Prefecture%2C_May_2008.jpg/500px-Izumo-taisha_Shrine%2C_Izumo_City%2C_Shimane_Prefecture%2C_May_2008.jpg',
      urheber: 'puffyjet',
      lizenz: 'CC BY 2.0',
      zeigt: 'Großes Strohseil am Schrein Izumo-Taisha',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'neko',
    name: 'Maneki-neko',
    weitere: ['Winkekatze'],
    gruppe: 'japan',
    kultur: SymbolKultur.japan,
    herkunft: 'Japan, 19. Jahrhundert',
    zeichen: '🐱',
    asset: 'assets/images/icons3d/cab_cat.webp',
    bedeutung:
        'Die Katze winkt Gäste und Geld heran. Die rechte Pfote soll Geld, '
        'die linke Kunden bringen.',
    heute: 'In Läden und Restaurants.',
    wo: 'An der Kasse',
    erzaehlt: 'Sie winkt zum Abschied.',
    bekannt:
        'In Japan winkt man jemanden mit der Handfläche nach unten herbei. '
        'Was für uns nach „Tschüss“ aussieht, heißt „Komm her“.',
    aehnlich: ['katze', 'wunschzeichen_fu', 'daruma'],
    such: ['glück', 'geld', 'katze'],
    wiki: 'Maneki-neko',
    wikidata: 'Q460679',
    bild: Symbolbild(
      'PD-Maneki Neko.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/45/PD-Maneki_Neko.JPG/500px-PD-Maneki_Neko.JPG',
      urheber: 'Photograph: 竹麦魚(Searobin) Original uploaded by: 竹麦魚',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'daruma',
    name: 'Daruma',
    weitere: ['Wunschfigur'],
    gruppe: 'japan',
    kultur: SymbolKultur.japan,
    herkunft: 'Japan, 17. und 18. Jahrhundert',
    bedeutung:
        'Die runde Figur ohne Augen steht immer wieder auf. Man malt ein '
        'Auge bei einem Wunsch und das zweite, wenn er erfüllt ist.',
    heute: 'Zu Neujahr und bei Wahlen.',
    wo: 'In Takasaki',
    bekannt: 'Vorbild ist der Mönch Bodhidharma, der neun Jahre lang meditiert '
        'haben soll.',
    aehnlich: ['neko', 'enso'],
    such: ['wunsch', 'ausdauer', 'zen'],
    wiki: 'Daruma',
    wikidata: 'Q276107',
    bild: Symbolbild(
      'Daruma Doll.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e3/Daruma_Doll.jpg/500px-Daruma_Doll.jpg',
      urheber: 'Brücke-Osteuropa',
      lizenz: 'CC0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'kranich',
    name: 'Kranich',
    weitere: ['Tsuru'],
    gruppe: 'japan',
    kultur: SymbolKultur.japan,
    herkunft: 'Japan und China',
    bedeutung:
        'Der Vogel steht für langes Leben und Treue. Wer tausend Kraniche '
        'aus Papier faltet, soll einen Wunsch frei haben.',
    heute: 'Als Zeichen für Frieden und bei Hochzeiten.',
    wo: 'Im Friedenspark von Hiroshima und im Logo von Japan Airlines',
    bekannt: 'Sadako Sasaki faltete Kraniche, als sie nach der Atombombe an '
        'Leukämie erkrankte. Seitdem sind sie ein Friedenszeichen.',
    aehnlich: ['friedenstaube', 'langlebigkeit'],
    such: ['origami', 'hiroshima', 'wunsch'],
    wiki: 'Senbazuru',
    wikidata: 'Q926655',
    bild: Symbolbild(
      'Hiden Senbazuru Orikata-S14-1.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a1/Hiden_Senbazuru_Orikata-S14-1.jpg/500px-Hiden_Senbazuru_Orikata-S14-1.jpg',
      urheber: 'Shimokōbe Shūsui (Japanese, died 1797)',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'kirschbluete',
    name: 'Kirschblüte',
    weitere: ['Sakura'],
    gruppe: 'japan',
    kultur: SymbolKultur.japan,
    herkunft: 'Japan',
    zeichen: '🌸',
    bedeutung: 'Die Blüte hält nur wenige Tage. Sie steht für Schönheit und '
        'Vergänglichkeit.',
    heute: 'Im Frühling feiern Menschen unter den Bäumen.',
    wo: 'In Parks, auf Münzen und Polizeimützen',
    bekannt: 'Im Krieg benutzte die Regierung das Bild für gefallene Soldaten.',
    aehnlich: ['chrysantheme', 'bambus', 'totenkopf_loge'],
    such: ['frühling', 'vergänglichkeit'],
    wiki: 'Japanische Kirschblüte',
    wikidata: 'Q871991',
    bild: Symbolbild(
      'Cherry blossoms at Yoshinoyama 01.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/79/Cherry_blossoms_at_Yoshinoyama_01.jpg/500px-Cherry_blossoms_at_Yoshinoyama_01.jpg',
      urheber: 'Tawashi2006',
      lizenz: 'CC BY 2.1 jp',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'sonnenflagge',
    name: 'Hinomaru',
    weitere: ['Sonnenscheibe'],
    gruppe: 'japan',
    kultur: SymbolKultur.japan,
    herkunft: 'Japan, als Staatsflagge seit 1999 gesetzlich',
    bedeutung:
        'Der rote Kreis auf Weiß zeigt die aufgehende Sonne. Japan nennt '
        'sich „Ursprung der Sonne“.',
    heute: 'Staatsflagge Japans.',
    wo: 'An Amtsgebäuden',
    bekannt:
        'Die Flagge mit 16 Strahlen führte die Armee im Krieg. In Korea und '
        'China weckt sie deshalb schlimme Erinnerungen.',
    aehnlich: ['sonne', 'chrysantheme'],
    such: ['flagge', 'sonne'],
    wiki: 'Flagge Japans',
    wikidata: 'Q43175',
    bild: Symbolbild(
      'Flag-for-the-Emperor-Birthday-Japan-Tenchosetsu-Toyohara-Kunichika.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9b/Flag-for-the-Emperor-Birthday-Japan-Tenchosetsu-Toyohara-Kunichika.png/500px-Flag-for-the-Emperor-Birthday-Japan-Tenchosetsu-Toyohara-Kunichika.png',
      urheber: 'Toyohara Kunichika',
      lizenz: 'Public domain',
      zeigt:
          'Farbholzschnitt von Toyohara Kunichika zum Geburtstag des Kaisers',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Flag of Japan.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9e/Flag_of_Japan.svg/500px-Flag_of_Japan.svg.png',
      urheber: 'Various',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'oni_maske',
    name: 'Oni und Hannya',
    weitere: ['Dämonenmaske'],
    gruppe: 'japan',
    kultur: SymbolKultur.japan,
    herkunft: 'Japan, Nō-Theater seit dem 14. Jahrhundert',
    asset: 'assets/images/icons3d/cab_devil_mask.webp',
    bedeutung: 'Die gehörnte Hannya zeigt eine Frau, die durch Eifersucht zum '
        'Dämon wurde. Je nach Neigung wirkt sie wütend oder traurig. Oni '
        'sind gehörnte Riesen.',
    heute: 'Im Theater und auf Tätowierungen.',
    wo: 'Auf Bühnen und an Dächern',
    bekannt: 'An Dachfirsten schützen Oni-Gesichter das Haus.',
    aehnlich: ['masken', 'gorgoneion'],
    such: ['dämon', 'theater', 'schutz'],
    wikidata: 'Q1205100',
    bild: Symbolbild(
      'Han\'nya type noh mask, with inscription Omi utsu, Edo period, 1600s-1700s AD, wood, polychromy - Tokyo National Museum - Ueno Park, Tokyo, Japan - DSC08983.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7f/Han%27nya_type_noh_mask%2C_with_inscription_Omi_utsu%2C_Edo_period%2C_1600s-1700s_AD%2C_wood%2C_polychromy_-_Tokyo_National_Museum_-_Ueno_Park%2C_Tokyo%2C_Japan_-_DSC08983.jpg/500px-Han%27nya_type_noh_mask%2C_with_inscription_Omi_utsu%2C_Edo_period%2C_1600s-1700s_AD%2C_wood%2C_polychromy_-_Tokyo_National_Museum_-_Ueno_Park%2C_Tokyo%2C_Japan_-_DSC08983.jpg',
      urheber: 'Daderot',
      lizenz: 'Public domain',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'tomoe',
    name: 'Tomoe',
    weitere: ['Mitsudomoe'],
    gruppe: 'japan',
    kultur: SymbolKultur.japan,
    herkunft: 'Japan, seit dem Altertum',
    bedeutung: 'Drei tropfenförmige Wirbel kreisen umeinander. Sie werden mit '
        'Wasser, Donner und dem Kriegsgott Hachiman verbunden.',
    heute: 'An Schreinen und in Comics.',
    wo: 'Auf Trommeln, Dachziegeln und Wappen',
    aehnlich: ['triskele', 'yin_yang', 'mon'],
    such: ['wirbel', 'hachiman', 'trommel'],
    wiki: 'Tomoe (Symbol)',
    wikidata: 'Q1557435',
    bild: Symbolbild(
      '(Roof tiles featuring mitsudomoe pattern in Katsura Imperial Villa, Japan) - DPLA - 00e3efb108bd1fe56aef3594cb772527.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e6/%28Roof_tiles_featuring_mitsudomoe_pattern_in_Katsura_Imperial_Villa%2C_Japan%29_-_DPLA_-_00e3efb108bd1fe56aef3594cb772527.jpg/500px-%28Roof_tiles_featuring_mitsudomoe_pattern_in_Katsura_Imperial_Villa%2C_Japan%29_-_DPLA_-_00e3efb108bd1fe56aef3594cb772527.jpg',
      urheber: 'Carlquist, Sherwin John, 1930-2021',
      lizenz: 'CC BY 4.0',
      zeigt: 'Dachziegel der Kaiserlichen Villa Katsura in Kyoto',
      foto: true,
      gross: true,
    ),
  ),
];
