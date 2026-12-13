// Symbol-Lexikon, Gruppe „Magische Siegel und Teufelszeichen“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleSiegel = <Symbolzeichen>[
  Symbolzeichen(
    id: 'salomonsiegel',
    name: 'Siegel Salomos',
    weitere: ['Ring Salomos'],
    gruppe: 'siegel',
    kultur: SymbolKultur.orient,
    herkunft:
        'Jüdische und islamische Überlieferung, Spätantike und Mittelalter',
    zeichen: '✡',
    asset: 'assets/images/icons3d/hexagram.webp',
    bedeutung: 'König Salomo soll mit einem Ring Geister befohlen haben. Das '
        'Siegel zeigt man als Fünf- oder Sechsstern.',
    heute: 'In Schmuck und Zauberbüchern.',
    wo: 'Auf Amuletten und in islamischer Kunst',
    bekannt: 'Den Ring erwähnt schon das „Testament Salomos“, ein Text der '
        'Spätantike.',
    aehnlich: ['hexagramm', 'davidstern', 'sigille'],
    such: ['geister', 'ring', 'könig'],
    wikidata: 'Q2594210',
    bild: Symbolbild(
      'Talismanic Scroll MET h1 1978.546.32.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8a/Talismanic_Scroll_MET_h1_1978.546.32.jpg/500px-Talismanic_Scroll_MET_h1_1978.546.32.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC0',
      zeigt: 'Talismanrolle aus Papier, Metropolitan Museum',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Seal of Solomon (Simple Version).svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/36/Seal_of_Solomon_%28Simple_Version%29.svg/500px-Seal_of_Solomon_%28Simple_Version%29.svg.png',
      urheber:
          'User Securiger on en.wikipedia , SVG version User Pitoutom on fr.wikipedia',
      lizenz: 'CC BY-SA 3.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'sigille',
    name: 'Sigille',
    weitere: ['Magisches Siegel'],
    gruppe: 'siegel',
    kultur: SymbolKultur.europa,
    herkunft: 'Zauberbücher der frühen Neuzeit, modern seit Austin Osman Spare',
    bedeutung:
        'Ein Zeichen fasst einen Namen oder einen Wunsch zusammen. Magier '
        'zeichnen es, um sich ganz darauf zu sammeln.',
    heute: 'In Magie und Kunst.',
    wo: 'In Büchern wie der Lemegeton',
    bekannt:
        'Heute bildet man Sigillen oft, indem man doppelte Buchstaben eines '
        'Wunsches streicht. Das geht auf Spare zurück, frühes 20. '
        'Jahrhundert.',
    aehnlich: ['salomonsiegel', 'leviathankreuz', 'aegishjalmur'],
    such: ['magie', 'wunsch', 'zeichen'],
    wiki: 'Sigille',
    wikidata: 'Q1758446',
    bild: Symbolbild(
      'La Clavicule ou La Clef de Salomon, the Key of Solomon Wellcome L0043445.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c5/La_Clavicule_ou_La_Clef_de_Salomon%2C_the_Key_of_Solomon_Wellcome_L0043445.jpg/500px-La_Clavicule_ou_La_Clef_de_Salomon%2C_the_Key_of_Solomon_Wellcome_L0043445.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY 4.0',
      zeigt: 'Handschrift des „Schlüssels Salomos“, Wellcome Collection',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'baphomet',
    name: 'Baphomet',
    weitere: ['Sabbatbock'],
    gruppe: 'siegel',
    kultur: SymbolKultur.europa,
    herkunft: 'Name aus Templerprozessen 1307, Bild von Éliphas Lévi 1856',
    asset: 'assets/images/icons3d/cab_devil_mask.webp',
    bedeutung:
        'Lévis Figur mit Ziegenkopf, Flügeln und Fackel sollte Gegensätze '
        'vereinen: Mensch und Tier, Mann und Frau, oben und unten.',
    heute: 'Bei der Church of Satan und dem Satanic Temple, dort als '
        'Protestfigur.',
    wo: 'In Büchern, auf Tarotkarten und als Statue in den USA',
    erzaehlt: 'Die Templer sollen einen Götzen dieses Namens angebetet haben.',
    bekannt: 'Die Aussagen kamen unter Folter zustande und widersprechen sich. '
        'Der Name ist vermutlich eine altfranzösische Form von Mohammed.',
    aehnlich: ['pentagramm', 'cernunnos', 'templerkreuz'],
    such: ['teufel', 'ziege', 'lévi'],
    wiki: 'Baphomet',
    wikidata: 'Q243362',
    bild: Symbolbild(
      'Baphomet by Éliphas Lévi.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8d/Baphomet_by_%C3%89liphas_L%C3%A9vi.jpg/500px-Baphomet_by_%C3%89liphas_L%C3%A9vi.jpg',
      urheber: 'Eliphas Levi',
      lizenz: 'Public domain',
      zeigt: 'Zeichnung von Éliphas Lévi, 1856',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'leviathankreuz',
    name: 'Leviathankreuz',
    weitere: ['Satanskreuz'],
    gruppe: 'siegel',
    kultur: SymbolKultur.europa,
    herkunft: 'Alchemistisches Zeichen, seit den 1960er Jahren satanistisch',
    bedeutung: 'Ein Doppelkreuz steht auf einer liegenden Acht. In alten '
        'Laborlisten gehört es zu den Zeichen für Schwefel.',
    heute: 'Bei Satanisten, im Metal und in der Mode.',
    wo: 'In der „Satanischen Bibel“ von Anton LaVey',
    erzaehlt: 'Es soll ein uraltes Siegel des Teufels sein.',
    bekannt: 'Die Verbindung zum Satanismus schuf LaVey 1969.',
    aehnlich: ['schwefel', 'baphomet', 'lemniskate'],
    such: ['satan', 'schwefel', 'lavey'],
    wiki: 'Church of Satan',
    wikidata: 'Q11680940',
    bild: Symbolbild(
      'Black sulfur symbol.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b3/Black_sulfur_symbol.svg/500px-Black_sulfur_symbol.svg.png',
      urheber: 'Own work',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'hexagramm_thelema',
    name: 'Unikursales Hexagramm',
    weitere: ['Hexagramm der Thelema'],
    gruppe: 'siegel',
    kultur: SymbolKultur.europa,
    herkunft: 'Golden Dawn und Aleister Crowley, um 1900',
    bedeutung: 'Der Sechsstern wird in einem einzigen Zug gezeichnet. Crowley '
        'setzte eine Blume in die Mitte.',
    heute: 'Bei Thelema und in Serien.',
    wo: 'Auf Schmuck und in „Supernatural“',
    aehnlich: ['hexagramm', 'sigille'],
    such: ['crowley', 'golden dawn'],
    wiki: 'Thelema',
    wikidata: 'Q7884806',
    bild: Symbolbild(
      'Silver ring with symbol "unicursal hexagram" on fabric (cropped).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e4/Silver_ring_with_symbol_%22unicursal_hexagram%22_on_fabric_%28cropped%29.jpg/500px-Silver_ring_with_symbol_%22unicursal_hexagram%22_on_fabric_%28cropped%29.jpg',
      urheber: 'Pittigrilli',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Silberring mit dem Zeichen',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Solid unicursal hexagram.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a5/Solid_unicursal_hexagram.svg/500px-Solid_unicursal_hexagram.svg.png',
      urheber: 'Elembis',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'monas',
    name: 'Monas Hieroglyphica',
    weitere: ['Zeichen des John Dee'],
    gruppe: 'siegel',
    kultur: SymbolKultur.europa,
    herkunft: 'John Dee, 1564',
    bedeutung: 'Mond, Sonne, Kreuz und das Zeichen des Widders sind zu einem '
        'verbunden. Dee sah darin die Einheit des Kosmos.',
    heute: 'Bei Esoterikern und Kunstfreunden.',
    wo: 'In Dees Buch von 1564',
    bekannt: 'Dee beriet Königin Elisabeth I. und suchte Gespräche mit Engeln. '
        'Sein Werk gilt bis heute als schwer verständlich.',
    aehnlich: ['quecksilber', 'rosenkreuz', 'sigille'],
    such: ['john dee', 'kosmos', 'engel'],
    wiki: 'Monas Hieroglyphica',
    wikidata: 'Q908061',
    bild: Symbolbild(
      'Monas hieroglyphica Wellcome L0068354.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/19/Monas_hieroglyphica_Wellcome_L0068354.jpg/500px-Monas_hieroglyphica_Wellcome_L0068354.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY 4.0',
      zeigt: 'Seite aus John Dees Buch „Monas hieroglyphica“',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Dee glyph (fixed width).svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/67/Dee_glyph_%28fixed_width%29.svg/500px-Dee_glyph_%28fixed_width%29.svg.png',
      urheber: 'Kwamikagami',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'magisches_quadrat',
    name: 'Magisches Quadrat',
    weitere: ['Lo Shu'],
    gruppe: 'siegel',
    kultur: SymbolKultur.china,
    herkunft: 'China, später arabische und europäische Magie',
    bedeutung:
        'Alle Reihen, Spalten und Diagonalen ergeben dieselbe Summe. Den '
        'Planeten ordnete man eigene Quadrate zu.',
    heute: 'In Mathematik und Rätseln.',
    wo: 'In Albrecht Dürers Kupferstich „Melencolia I“',
    bekannt: 'In Dürers Quadrat steht unten die Jahreszahl 1514.',
    aehnlich: ['sator', 'saturn'],
    such: ['zahlen', 'dürer', 'planeten'],
    wiki: 'Magisches Quadrat',
    wikidata: 'Q192089',
    bild: Symbolbild(
      'Albrecht Dürer - Melencolia I (detail).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7e/Albrecht_D%C3%BCrer_-_Melencolia_I_%28detail%29.jpg/500px-Albrecht_D%C3%BCrer_-_Melencolia_I_%28detail%29.jpg',
      urheber: 'Albrecht Dürer',
      lizenz: 'Public domain',
      zeigt: 'Ausschnitt aus Albrecht Dürers „Melencolia I“, 1514',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Magicsquareexample.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e4/Magicsquareexample.svg/500px-Magicsquareexample.svg.png',
      urheber: 'User:Phidauex',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'henochisch',
    name: 'Henochisches Siegel',
    weitere: ['Sigillum Dei Aemeth'],
    gruppe: 'siegel',
    kultur: SymbolKultur.europa,
    herkunft: 'Mittelalter, John Dee, 16. Jahrhundert',
    asset: 'assets/images/icons3d/scroll.webp',
    bedeutung:
        'Auf einer Wachsscheibe liegen Siebenecke, Sterne und Gottesnamen '
        'ineinander. Dee stellte seinen Sehstein darauf.',
    heute: 'In der Ritualmagie.',
    wo: 'Im British Museum',
    bekannt:
        'Die „Engelssprache“ gaben Dee und Edward Kelley als Botschaft aus. '
        'Sprachforscher finden darin englischen Satzbau.',
    aehnlich: ['monas', 'sigille', 'zahl_7'],
    such: ['engel', 'magie', 'kristall'],
    wiki: 'Henochische Sprache',
    wikidata: 'Q2284769',
    bild: Symbolbild(
      'John Dee\'s Seal of God British Museum 26 07 2013.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/07/John_Dee%27s_Seal_of_God_British_Museum_26_07_2013.jpg/500px-John_Dee%27s_Seal_of_God_British_Museum_26_07_2013.jpg',
      urheber: 'Vassil',
      lizenz: 'CC0',
      zeigt: 'Wachssiegel von John Dee, British Museum',
      foto: true,
      gross: true,
    ),
  ),
];
