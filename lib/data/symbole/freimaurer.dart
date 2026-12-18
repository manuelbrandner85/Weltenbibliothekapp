// Symbol-Lexikon, Gruppe „Freimaurerei“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleFreimaurer = <Symbolzeichen>[
  Symbolzeichen(
    id: 'zirkel_winkel',
    name: 'Zirkel und Winkelmaß',
    weitere: ['Square and Compasses'],
    gruppe: 'freimaurer',
    kultur: SymbolKultur.europa,
    herkunft: 'Werkzeuge der Steinmetze, als Logenzeichen seit dem 18. '
        'Jahrhundert',
    asset: 'assets/images/icons3d/square_compasses.webp',
    bedeutung: 'Der Winkel erinnert daran, das eigene Handeln am Recht '
        'auszurichten. Der Zirkel steht für das Maß, das man seinen '
        'Wünschen und dem Umgang mit anderen setzt. Zusammen beschreiben '
        'sie die Arbeit an sich selbst.',
    heute: 'Erkennungszeichen der Freimaurer in aller Welt, oft als Anstecker.',
    wo: 'An Logenhäusern, Grabsteinen und Ringen',
    erzaehlt:
        'Im Netz wird das Zeichen oft als Siegel einer geheimen Weltregierung '
        'gedeutet. Diese Deutung geht auf Streitschriften gegen die Logen '
        'zurück, etwa von Augustin Barruel aus dem Jahr 1797.',
    bekannt: 'Die Werkzeuge stammen aus dem Bauhandwerk. Es gibt keine '
        'gemeinsame Weltleitung, jede Großloge ist selbstständig, und viele '
        'Logen nennen ihre Adresse öffentlich. In Deutschland sind Logen '
        'eingetragene Vereine. Ihre Ziele sind Menschlichkeit, Toleranz, '
        'Brüderlichkeit und Hilfe für andere.',
    aehnlich: ['buchstabe_g', 'winkelwaage', 'auge_vorsehung'],
    such: ['loge', 'werkzeug', 'geometrie'],
    wiki: 'Freimaurerei',
    wikidata: 'Q2297776',
    bild: Symbolbild(
      'Cimetière vieux de Béziers - tombe Jean Labarthe - relief.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/37/Cimeti%C3%A8re_vieux_de_B%C3%A9ziers_-_tombe_Jean_Labarthe_-_relief.jpg/500px-Cimeti%C3%A8re_vieux_de_B%C3%A9ziers_-_tombe_Jean_Labarthe_-_relief.jpg',
      urheber: 'Sukkoria',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Grabmal auf dem alten Friedhof von Béziers, Frankreich',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Square and Compasses no G.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b5/Square_and_Compasses_no_G.svg/500px-Square_and_Compasses_no_G.svg.png',
      urheber: 'SgtShyGuy',
      lizenz: 'CC0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'buchstabe_g',
    name: 'Buchstabe G',
    gruppe: 'freimaurer',
    kultur: SymbolKultur.europa,
    herkunft: 'Englische Logen, 18. Jahrhundert',
    zeichen: 'G',
    bedeutung: 'Das G steht zwischen Zirkel und Winkel. Es wird als Geometrie '
        'gelesen, die Grundlage der Baukunst, und im englischen Sprachraum '
        'auch als God, also Gott.',
    heute: 'Vor allem in englischen und amerikanischen Logen, in Deutschland '
        'seltener.',
    wo: 'In Logenräumen und auf Abzeichen',
    bekannt: 'Alte Logentexte aus dem 18. Jahrhundert nennen ausdrücklich die '
        'Geometrie. Die Lesung als Gott kam daneben auf.',
    aehnlich: ['zirkel_winkel', 'flammender_stern'],
    such: ['loge', 'gott', 'geometrie'],
    wiki: 'Freimaurerei',
    wikidata: 'Q41726',
    bild: Symbolbild(
      'Loja Maçônica Fraternidade Nº 3, Pelotas, Brasil7.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ad/Loja_Ma%C3%A7%C3%B4nica_Fraternidade_N%C2%BA_3%2C_Pelotas%2C_Brasil7.JPG/500px-Loja_Ma%C3%A7%C3%B4nica_Fraternidade_N%C2%BA_3%2C_Pelotas%2C_Brasil7.JPG',
      urheber: 'Eugenio Hansen, OFS',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Giebel einer Loge in Pelotas, Brasilien',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Masonic SquareCompassesG.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6f/Masonic_SquareCompassesG.svg/500px-Masonic_SquareCompassesG.svg.png',
      urheber: 'EricCable at English Wikipedia',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'rauer_stein',
    name: 'Rauer und behauener Stein',
    weitere: ['Kubischer Stein'],
    gruppe: 'freimaurer',
    kultur: SymbolKultur.europa,
    herkunft: 'Steinmetzhandwerk, Logen seit dem 18. Jahrhundert',
    asset: 'assets/images/icons3d/rock.webp',
    bedeutung:
        'Der unbehauene Stein steht für den Menschen mit Ecken und Fehlern. '
        'Der behauene Würfel passt in den Bau und steht für das, was durch '
        'Arbeit an sich selbst entsteht.',
    heute: 'Sinnbild des Lehrlings und des Gesellen.',
    wo: 'Auf Logenteppichen und als echter Stein im Logenraum',
    aehnlich: ['zirkel_winkel', 'kelle', 'kaaba'],
    such: ['loge', 'steinmetz', 'würfel'],
    wiki: 'Freimaurerei',
    wikidata: 'Q41726',
    bild: Symbolbild(
      'RoughAshlar.JPG',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/3/3f/RoughAshlar.JPG',
      urheber: 'Comason',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Rauer Stein als Lehrstück der Freimaurer',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'kelle',
    name: 'Maurerkelle',
    gruppe: 'freimaurer',
    kultur: SymbolKultur.europa,
    herkunft: 'Bauhandwerk, Logen seit dem 18. Jahrhundert',
    bedeutung:
        'Mit der Kelle wird Mörtel verstrichen, der die Steine verbindet. '
        'In der Loge steht sie deshalb für Verschwiegenheit, Güte und das '
        'Verbindende unter Menschen.',
    heute: 'Werkzeug des Meistergrades in vielen Lehrarten.',
    wo: 'Auf Logenteppichen und Mitgliedsabzeichen',
    aehnlich: ['rauer_stein', 'zirkel_winkel'],
    such: ['mörtel', 'loge'],
    wiki: 'Maurerkelle',
    wikidata: 'Q3918600',
    bild: Symbolbild(
      'Masonic trowel used to lay the cornerstone of the Bennington Battle Monument on August 16, 1887, silver - Bennington Museum - Bennington, VT - DSC08690.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dd/Masonic_trowel_used_to_lay_the_cornerstone_of_the_Bennington_Battle_Monument_on_August_16%2C_1887%2C_silver_-_Bennington_Museum_-_Bennington%2C_VT_-_DSC08690.JPG/500px-Masonic_trowel_used_to_lay_the_cornerstone_of_the_Bennington_Battle_Monument_on_August_16%2C_1887%2C_silver_-_Bennington_Museum_-_Bennington%2C_VT_-_DSC08690.JPG',
      urheber: 'Daderot',
      lizenz: 'Public domain',
      zeigt: 'Silberne Kelle von der Grundsteinlegung des Denkmals in '
          'Bennington, USA, 1887',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'freimaurerschurz',
    name: 'Freimaurerschurz',
    weitere: ['Lederschurz'],
    gruppe: 'freimaurer',
    kultur: SymbolKultur.europa,
    herkunft: 'Arbeitskleidung der Steinmetze, seit dem 18. Jahrhundert '
        'Logentracht',
    bedeutung:
        'Der weiße Schurz erinnert an die Arbeitsschürze der Bauleute. Er '
        'steht für Arbeit, und seine Farbe für eine reine Absicht. '
        'Verzierungen zeigen Grad und Amt an.',
    heute: 'Wird bei Logentreffen getragen.',
    wo: 'In Logen und Museen, etwa der Schurz von George Washington',
    aehnlich: ['zirkel_winkel', 'kelle'],
    such: ['schürze', 'loge'],
    wiki: 'Maurerschurz',
    wikidata: 'Q1340150',
    bild: Symbolbild(
      'Masonic Apron of Meriwether Lewis.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6c/Masonic_Apron_of_Meriwether_Lewis.jpg/500px-Masonic_Apron_of_Meriwether_Lewis.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      zeigt: 'Schurz von Meriwether Lewis',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'jachin_boas',
    name: 'Jachin und Boas',
    weitere: ['Zwei Säulen'],
    gruppe: 'freimaurer',
    kultur: SymbolKultur.judentum,
    herkunft: 'Tempel Salomos nach der Bibel, 1. Buch der Könige 7',
    asset: 'assets/images/icons3d/temple.webp',
    bedeutung:
        'Zwei Bronzesäulen standen nach der Bibel vor dem Tempel Salomos. '
        'Die Namen werden meist als „er richtet auf“ und „in ihm ist '
        'Stärke“ gedeutet. In Logen rahmen sie den Eingang.',
    heute: 'Säulenpaar in Logenräumen, auch auf der Tarotkarte der '
        'Hohepriesterin.',
    wo: 'An Logeneingängen und im Tarot',
    erzaehlt:
        'Säulen mit diesen Namen im Würzburger Dom sollen zeigen, dass es '
        'schon im Mittelalter Freimaurer gab.',
    bekannt: 'Die beiden Säulen im Dom gibt es wirklich. Sie beziehen sich '
        'auf die Bibel. Logen im heutigen Sinn gibt es erst seit 1717, als '
        'sich in London die erste Großloge bildete. In der Loge stehen die '
        'Säulen für Stärke und Beständigkeit.',
    aehnlich: ['zirkel_winkel', 'musivisches_pflaster', 'menora'],
    such: ['säule', 'tempel', 'salomo'],
    wiki: 'Jachin und Boas',
    wikidata: 'Q379458',
    bild: Symbolbild(
      'Jachin and Boaz; or, an authentic key to the door of free-masonry, both ancient and modern Fleuron T130392-1.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b3/Jachin_and_Boaz%3B_or%2C_an_authentic_key_to_the_door_of_free-masonry%2C_both_ancient_and_modern_Fleuron_T130392-1.png/500px-Jachin_and_Boaz%3B_or%2C_an_authentic_key_to_the_door_of_free-masonry%2C_both_ancient_and_modern_Fleuron_T130392-1.png',
      urheber: 'R. S.',
      lizenz: 'Public domain',
      zeigt: 'Druck aus dem Buch „Jachin and Boaz“, 18. Jahrhundert',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'musivisches_pflaster',
    name: 'Musivisches Pflaster',
    weitere: ['Schachbrettboden'],
    gruppe: 'freimaurer',
    kultur: SymbolKultur.europa,
    herkunft: 'Logenräume seit dem 18. Jahrhundert',
    bedeutung:
        'Der schwarz und weiß gewürfelte Boden steht für die Gegensätze des '
        'Lebens: Licht und Dunkel, Freude und Leid. Man geht über beides.',
    heute: 'Boden oder Teppich im Logenraum.',
    wo: 'In Logenhäusern',
    erzaehlt:
        'Schachbrettböden in Filmen und Musikvideos werden oft als geheimes '
        'Logenzeichen gedeutet.',
    bekannt:
        'Das Muster ist seit der Antike ein üblicher Bodenbelag und findet '
        'sich in Kirchen, Schlössern und Küchen. Ein Boden in diesem Muster '
        'zeigt nicht, dass Freimaurer dahinterstehen. In der Loge erinnert '
        'er daran, mit Gutem und Schwerem im Leben gelassen umzugehen.',
    aehnlich: ['jachin_boas', 'yin_yang'],
    such: ['schachbrett', 'boden', 'schwarz weiß'],
    wiki: 'Freimaurerei',
    wikidata: 'Q41726',
    bild: Symbolbild(
      'Masonic Lodge interior, Town, Beamish Museum, 20 October 2007 (2).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bc/Masonic_Lodge_interior%2C_Town%2C_Beamish_Museum%2C_20_October_2007_%282%29.jpg/500px-Masonic_Lodge_interior%2C_Town%2C_Beamish_Museum%2C_20_October_2007_%282%29.jpg',
      urheber: 'Richard Corfield',
      lizenz: 'CC BY 2.0',
      zeigt: 'Logenraum im Freilichtmuseum Beamish, England',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'akazie',
    name: 'Akazienzweig',
    weitere: ['Akazie'],
    gruppe: 'freimaurer',
    kultur: SymbolKultur.europa,
    herkunft: 'Hiram-Legende der Logen, 18. Jahrhundert',
    bedeutung: 'Der immergrüne Zweig markiert in der Logenlegende das Grab des '
        'Baumeisters Hiram. Er steht für das, was den Tod überdauert, und '
        'für Hoffnung.',
    heute: 'Beigabe bei Trauerfeiern von Logen.',
    wo: 'Auf Todesanzeigen und Grabsteinen von Freimaurern',
    bekannt:
        'Die Geschichte vom erschlagenen Baumeister ist eine Erzählung der '
        'Logen. Die Bibel kennt Hiram, aber nicht diesen Mord.',
    aehnlich: ['lebensbaum', 'lorbeerkranz'],
    such: ['zweig', 'hiram', 'grab'],
    wiki: 'Akazien',
    wikidata: 'Q5861969',
    bild: Symbolbild(
      'Acacia aulacocarpa tree.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/90/Acacia_aulacocarpa_tree.jpg/500px-Acacia_aulacocarpa_tree.jpg',
      urheber: 'Ethel Aardvark',
      lizenz: 'CC BY 3.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'winkelwaage',
    name: 'Setzwaage und Senkblei',
    weitere: ['Winkelwaage', 'Lot'],
    gruppe: 'freimaurer',
    kultur: SymbolKultur.europa,
    herkunft: 'Bauhandwerk seit der Antike',
    bedeutung: 'Die Setzwaage prüft die Waagerechte und steht in der Loge für '
        'Gleichheit. Das Senkblei prüft die Senkrechte und steht für '
        'Aufrichtigkeit.',
    heute: 'Abzeichen der beiden Aufseher einer Loge.',
    wo: 'Auf Amtsabzeichen und Logenteppichen',
    bekannt: 'Schon römische Grabsteine von Bauleuten zeigen Setzwaagen.',
    aehnlich: ['zirkel_winkel', 'waage_gerechtigkeit'],
    such: ['lot', 'gleichheit', 'werkzeug'],
    wiki: 'Setzwaage',
    wikidata: 'Q350060',
    bild: Symbolbild(
      'Level (Senior Warden) collar jewel, Liskeard Masonic Hall, Cornwall - September 2026.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2d/Level_%28Senior_Warden%29_collar_jewel%2C_Liskeard_Masonic_Hall%2C_Cornwall_-_September_2026.jpg/500px-Level_%28Senior_Warden%29_collar_jewel%2C_Liskeard_Masonic_Hall%2C_Cornwall_-_September_2026.jpg',
      urheber: 'Mutney',
      lizenz: 'CC BY 4.0',
      zeigt: 'Amtszeichen einer Loge in Liskeard, Cornwall',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'flammender_stern',
    name: 'Flammender Stern',
    gruppe: 'freimaurer',
    kultur: SymbolKultur.europa,
    herkunft: 'Logen des 18. Jahrhunderts',
    zeichen: '★',
    bedeutung:
        'Ein fünfzackiger Stern mit Flammen oder Strahlen, häufig mit einem '
        'G in der Mitte. Er gilt als Licht, das dem Gesellen den Weg zeigt.',
    heute: 'Schmuck in Logenräumen.',
    wo: 'Auf Logenteppichen und Lampen',
    aehnlich: ['pentagramm', 'buchstabe_g', 'roter_stern'],
    such: ['stern', 'licht', 'loge'],
    wiki: 'Pentagramm',
    wikidata: 'Q182186',
    bild: Symbolbild.eigen(
      'echt/flammender_stern.webp',
      zeigt: 'Flammender Stern aus Messing mit dem Buchstaben G',
    ),
  ),
  Symbolzeichen(
    id: 'bienenkorb',
    name: 'Bienenkorb',
    weitere: ['Bienenstock'],
    gruppe: 'freimaurer',
    kultur: SymbolKultur.europa,
    herkunft: 'Antikes Bild des Fleißes, Logen im 18. Jahrhundert',
    bedeutung:
        'Viele Bienen schaffen zusammen, was keine allein kann. Der Korb '
        'steht deshalb für Fleiß und Gemeinschaft.',
    heute: 'Wappenzeichen von Utah und altes Logo von Sparkassen und '
        'Genossenschaften.',
    wo: 'Auf Logenbildern, Wappen und alten Bankgebäuden',
    bekannt:
        'Utah übernahm den Korb von den Mormonen, die ihr Gebiet „Deseret“ '
        'nannten. Das Wort steht im Buch Mormon für die Honigbiene.',
    aehnlich: ['biene'],
    such: ['honig', 'fleiß', 'utah'],
    wiki: 'Bienenstock',
    wikidata: 'Q165107',
    bild: Symbolbild(
      'Washington Monument Deseret Stone in 2000.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/75/Washington_Monument_Deseret_Stone_in_2000.jpg/500px-Washington_Monument_Deseret_Stone_in_2000.jpg',
      urheber: 'National Park Service',
      lizenz: 'Public domain',
      zeigt: 'Gedenkstein aus Utah im Washington Monument, 1853',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'jakobsleiter',
    name: 'Jakobsleiter',
    weitere: ['Himmelsleiter'],
    gruppe: 'freimaurer',
    kultur: SymbolKultur.judentum,
    herkunft: 'Bibel, 1. Buch Mose 28',
    bedeutung:
        'Jakob sieht im Traum eine Leiter zum Himmel, auf der Engel auf und '
        'ab steigen. Sie steht für die Verbindung von Erde und Himmel. Auf '
        'Logenteppichen tragen die Sprossen Tugenden wie Glaube, Hoffnung '
        'und Liebe.',
    heute: 'Bild in Kirchen und Logen, Name vieler steiler Wege.',
    wo: 'In Buchmalerei, Kirchenfenstern und Logen',
    aehnlich: ['lebensbaum_kabbala', 'kreuz_lateinisch'],
    such: ['engel', 'leiter', 'traum'],
    wiki: 'Jakobsleiter (Bibel)',
    wikidata: 'Q607715',
    bild: Symbolbild(
      'Blake jacobsladder.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ea/Blake_jacobsladder.jpg/500px-Blake_jacobsladder.jpg',
      urheber: 'William Blake',
      lizenz: 'Public domain',
      zeigt: 'William Blake: Jakobs Traum',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'totenkopf_loge',
    name: 'Sarg und Totenkopf',
    weitere: ['Memento mori'],
    gruppe: 'freimaurer',
    kultur: SymbolKultur.europa,
    herkunft: 'Christliche Grabkunst seit dem Mittelalter, Logen im 18. '
        'Jahrhundert',
    zeichen: '☠',
    bedeutung: 'Schädel und Sarg erinnern daran, dass jeder stirbt. In der '
        'Meistererhebung der Logen mahnen sie, die eigene Zeit gut zu '
        'nutzen.',
    heute: 'In Logenritualen und als Motiv auf Schmuck und Kleidung.',
    wo: 'Auf alten Grabsteinen, in Klöstern und Logenräumen',
    erzaehlt: 'Der Schädel wird oft als Beleg für Teufelskult oder Opfer '
        'angeführt.',
    bekannt: 'Der Gedanke „Bedenke, dass du stirbst“ ist christlich-antik. '
        'Schädelbilder waren im Barock auf Gräbern und Gemälden üblich. '
        'Die Erzählung vom Teufelskult der Logen stammt vor allem von Léo '
        'Taxil. Er verbreitete sie ab 1885 und gab 1897 in Paris öffentlich '
        'zu, alles erfunden zu haben.',
    aehnlich: ['totenkopf', 'sanduhr', 'skull_and_bones'],
    such: ['tod', 'schädel', 'vergänglichkeit'],
    wiki: 'Memento mori',
    wikidata: 'Q273383',
    bild: Symbolbild(
      'Skull mural, Camborne Masonic Hall, Cornwall - April 2024.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ef/Skull_mural%2C_Camborne_Masonic_Hall%2C_Cornwall_-_April_2024.jpg/500px-Skull_mural%2C_Camborne_Masonic_Hall%2C_Cornwall_-_April_2024.jpg',
      urheber: 'Mutney',
      lizenz: 'CC0',
      zeigt: 'Wandmalerei im Logenhaus von Camborne, Cornwall',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'lehrlingsteppich',
    name: 'Logenteppich',
    weitere: ['Arbeitstafel', 'Tapis'],
    gruppe: 'freimaurer',
    kultur: SymbolKultur.europa,
    herkunft: 'Englische und französische Logen, 18. Jahrhundert',
    asset: 'assets/images/icons3d/scroll.webp',
    bedeutung:
        'Der Teppich in der Mitte des Raums zeigt die Werkzeuge und Bilder '
        'eines Grades. Früher zeichnete man sie mit Kreide auf den Boden '
        'und wischte sie danach weg.',
    heute: 'Liegt bei der Arbeit in der Loge aus.',
    wo: 'In Logenhäusern und Freimaurermuseen wie Bayreuth',
    aehnlich: ['musivisches_pflaster', 'zirkel_winkel'],
    such: ['kreide', 'tafel', 'loge'],
    wikidata: 'Q4284138',
    bild: Symbolbild(
      'Unknown artist - Tracing Board - D2008-51 - Museum of Freemasonry.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4d/Unknown_artist_-_Tracing_Board_-_D2008-51_-_Museum_of_Freemasonry.jpg/500px-Unknown_artist_-_Tracing_Board_-_D2008-51_-_Museum_of_Freemasonry.jpg',
      urheber: 'anonymous',
      lizenz: 'Public domain',
      zeigt: 'Alte Arbeitstafel, Museum of Freemasonry, London',
      foto: true,
      gross: true,
    ),
  ),
];
