// Symbol-Lexikon, Gruppe „Schutz- und Zauberzeichen“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleSchutz = <Symbolzeichen>[
  Symbolzeichen(
    id: 'pentagramm',
    name: 'Pentagramm',
    weitere: ['Drudenfuß', 'Fünfstern'],
    gruppe: 'schutz',
    kultur: SymbolKultur.orient,
    herkunft: 'Mesopotamien, um 3000 v. Chr., später Pythagoreer',
    zeichen: '⛤',
    asset: 'assets/images/icons3d/pentagram.webp',
    bedeutung: 'Fünf Linien bilden in einem Zug einen Stern. Er stand bei den '
        'Pythagoreern für Gesundheit, im Mittelalter für die fünf Wunden '
        'Christi und im Volksglauben als Drudenfuß für Schutz. In der '
        'modernen Magie steht er für die vier Elemente und den Geist.',
    heute: 'Bei Wicca, in Flaggen wie der Marokkos und als Schmuck.',
    wo: 'An Kirchen, Haustüren und Wiegen',
    erzaehlt: 'Der Stern soll von jeher Teufelszeichen sein.',
    bekannt:
        'Die Deutung „Spitze oben gut, Spitze unten böse“ geht auf Éliphas '
        'Lévi im 19. Jahrhundert zurück. Leonardos berühmter Mann steht in '
        'Kreis und Quadrat; in einen Fünfstern zeichnete Agrippa von '
        'Nettesheim den Menschen.',
    aehnlich: ['hexagramm', 'baphomet', 'goldener_schnitt', 'flammender_stern'],
    such: ['stern', 'drudenfuß', 'elemente', 'wicca'],
    wiki: 'Pentagramm',
    wikidata: 'Q182186',
    bild: Symbolbild(
      'Drudenfuss 1639.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d2/Drudenfuss_1639.jpg/500px-Drudenfuss_1639.jpg',
      urheber: 'Ramessos',
      lizenz: 'Public domain',
      zeigt: 'Drudenfuß an einem Haus in Ahrweiler, 1639',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Pentagram.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/12/Pentagram.svg/500px-Pentagram.svg.png',
      urheber: 'ineligible',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'nazar',
    name: 'Nazar',
    weitere: ['Blaues Auge', 'Nazar-Amulett'],
    gruppe: 'schutz',
    kultur: SymbolKultur.orient,
    herkunft: 'Mittelmeerraum, Augenperlen seit dem 1. Jahrtausend v. Chr.',
    zeichen: '🧿',
    asset: 'assets/images/icons3d/eye.webp',
    bedeutung:
        'Das blaue Glasauge wirft den bösen Blick zurück. Man glaubt, dass '
        'Neid und übermäßiges Lob schaden können.',
    heute: 'An Türen, Autos und Babykleidung.',
    wo: 'In der Türkei, Griechenland und Nordafrika',
    bekannt: 'Den Glauben an den bösen Blick kannten schon Griechen und Römer.',
    aehnlich: ['hamsa', 'horusauge', 'gorgoneion'],
    such: ['auge', 'böser blick', 'türkei'],
    wiki: 'Nazar-Amulett',
    wikidata: 'Q582742',
    bild: Symbolbild(
      'Blue eyes.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c8/Blue_eyes.JPG/500px-Blue_eyes.JPG',
      urheber: 'FocalPoint',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'hufeisen',
    name: 'Hufeisen',
    gruppe: 'schutz',
    kultur: SymbolKultur.europa,
    herkunft: 'Europa, seit dem Mittelalter',
    bedeutung:
        'Eisen galt als Schutz gegen Geister, und ein Pferd war wertvoll. '
        'Das gefundene Hufeisen brachte deshalb Glück.',
    heute: 'An Türen, Autos und auf Glückwunschkarten.',
    wo: 'Über Stalltüren',
    erzaehlt:
        'Nur mit der Öffnung nach oben soll das Glück nicht herausfallen.',
    bekannt: 'In manchen Gegenden hängt man es genau andersherum, damit das '
        'Glück auf die Eintretenden fließt.',
    aehnlich: ['pferd', 'kleeblatt', 'glueckscent'],
    such: ['glück', 'eisen', 'tür'],
    wiki: 'Hufeisen',
    wikidata: 'Q192130',
    bild: Symbolbild(
      'Horseshoe lucky on door.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/db/Horseshoe_lucky_on_door.jpg/500px-Horseshoe_lucky_on_door.jpg',
      urheber:
          'No machine-readable author provided. Man vyi assumed (based on copyright claims)',
      lizenz: 'Public domain',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'abrakadabra',
    name: 'Abrakadabra',
    weitere: ['Schwindeformel'],
    gruppe: 'schutz',
    kultur: SymbolKultur.antike,
    herkunft: 'Rom, Quintus Serenus Sammonicus, um 200',
    bedeutung: 'Das Wort wurde untereinander geschrieben, jedes Mal um einen '
        'Buchstaben kürzer. So wie das Wort sollte das Fieber schwinden.',
    heute: 'Bei Zauberkünstlern.',
    wo: 'Auf alten Amuletten',
    erzaehlt: 'Es soll aramäisch sein: „Ich erschaffe, während ich spreche“.',
    bekannt:
        'Das wird oft erzählt, sicher ist es nicht. Die Herkunft des Wortes '
        'ist ungeklärt.',
    aehnlich: ['salomonsiegel', 'sator'],
    such: ['zauberwort', 'fieber', 'amulett'],
    wiki: 'Abrakadabra',
    wikidata: 'Q205177',
    bild: Symbolbild(
      'Hebrew MS 19 Wellcome L0023928.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c2/Hebrew_MS_19_Wellcome_L0023928.jpg/500px-Hebrew_MS_19_Wellcome_L0023928.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY 4.0',
      zeigt:
          'Hebräische Handschrift mit Amulett-Rezepten. Rechts steht das Wort '
          'als Schwindform',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'sator',
    name: 'Sator-Quadrat',
    weitere: ['Sator Arepo'],
    gruppe: 'schutz',
    kultur: SymbolKultur.antike,
    herkunft: 'Pompeji, vor 79 n. Chr.',
    bedeutung:
        'Fünf lateinische Wörter lassen sich von allen Seiten gleich lesen. '
        'Im Mittelalter schützte das Quadrat vor Feuer und Krankheit.',
    heute: 'In Schmuck und im Film „Tenet“.',
    wo: 'An Kirchen und Häusern',
    erzaehlt: 'Es soll ein geheimes „Vaterunser“ der ersten Christen sein.',
    bekannt:
        'Die Buchstaben ergeben tatsächlich zweimal „Paternoster“ mit A und '
        'O. Da das Quadrat schon in Pompeji stand, bleibt offen, ob das '
        'Absicht war.',
    aehnlich: ['abrakadabra', 'magisches_quadrat'],
    such: ['palindrom', 'pompeji', 'feuer'],
    wiki: 'Sator-Quadrat',
    wikidata: 'Q41898',
    bild: Symbolbild(
      'Rotas square from Cirencester.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/86/Rotas_square_from_Cirencester.jpg/500px-Rotas_square_from_Cirencester.jpg',
      urheber: 'Throwawayhack',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Wandputz aus dem römischen Cirencester, England',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Palindrom TENET.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1f/Palindrom_TENET.svg/500px-Palindrom_TENET.svg.png',
      urheber: 'odder',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'hexenkreuz',
    name: 'Drudenkreuz und Dreikönigssegen',
    weitere: ['C+M+B'],
    gruppe: 'schutz',
    kultur: SymbolKultur.europa,
    herkunft: 'Alpenraum und Süddeutschland',
    bedeutung:
        'An die Tür schreibt man im Januar die Jahreszahl mit C, M und B. '
        'Es heißt „Christus mansionem benedicat“, Christus segne dieses '
        'Haus.',
    heute: 'Beim Sternsingen.',
    wo: 'Über Haustüren',
    erzaehlt: 'Die Buchstaben sollen Caspar, Melchior und Balthasar heißen.',
    bekannt:
        'Beide Deutungen sind verbreitet. Die Sternsinger selbst nennen den '
        'lateinischen Segen.',
    aehnlich: ['pentagramm', 'kreuz_lateinisch'],
    such: ['segen', 'kreide', 'dreikönig'],
    wiki: 'Haussegen',
    wikidata: 'Q1591299',
    bild: Symbolbild(
      'Haussegen EO5P2833-2.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/10/Haussegen_EO5P2833-2.jpg/500px-Haussegen_EO5P2833-2.jpg',
      urheber: 'Frank Liebig',
      lizenz: 'CC BY-SA 3.0 de',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'hexenbesen',
    name: 'Besen',
    gruppe: 'schutz',
    kultur: SymbolKultur.europa,
    herkunft: 'Europäisches Brauchtum, Hexenbilder seit dem 15. Jahrhundert',
    zeichen: '🧹',
    bedeutung: 'Der Besen kehrt Schlechtes hinaus. Als Fluggerät der Hexen '
        'erscheint er in einer Handschrift von 1451.',
    heute: 'Zu Halloween und in Märchen.',
    wo: 'Vor Haustüren als Schutz',
    erzaehlt:
        'Hexen sollen sich Salben auf Besenstiele gestrichen haben und so '
        '„geflogen“ sein.',
    bekannt:
        'Berichte über Salben mit Nachtschattengewächsen gibt es, meist von '
        'Gegnern der Hexen. Ob sie so benutzt wurden, ist unsicher.',
    aehnlich: ['katze', 'kessel'],
    such: ['hexe', 'haushalt', 'fliegen'],
    wiki: 'Hexenbesen (Mythologie)',
    wikidata: 'Q20181630',
    bild: Symbolbild(
      'Champion des dames Vaudoises.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e5/Champion_des_dames_Vaudoises.JPG/500px-Champion_des_dames_Vaudoises.JPG',
      urheber: 'Martin Le France (1410-1461)',
      lizenz: 'Public domain',
      zeigt: 'Bild aus einer Handschrift des „Champion des dames“',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'kessel',
    name: 'Hexenkessel',
    weitere: ['Kessel der Wiedergeburt'],
    gruppe: 'schutz',
    kultur: SymbolKultur.kelten,
    herkunft: 'Keltische Sagen und europäische Märchen',
    bedeutung:
        'In irischen und walisischen Sagen nährt der Kessel alle oder macht '
        'Tote lebendig. Im Märchen kochen Hexen darin.',
    heute: 'Bei Wicca und zu Halloween.',
    wo: 'In Museen, etwa der Kessel von Gundestrup',
    aehnlich: ['cernunnos', 'hexenbesen', 'gral'],
    such: ['magie', 'sage', 'nahrung'],
    wiki: 'Kessel von Gundestrup',
    wikidata: 'Q721657',
    bild: Symbolbild(
      'Gundestrupkarret F.I.7074b.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/92/Gundestrupkarret_F.I.7074b.jpg/500px-Gundestrupkarret_F.I.7074b.jpg',
      urheber: 'Nationalmuseet',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Kessel von Gundestrup, Dänemark',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'triple_moon',
    name: 'Dreifacher Mond',
    weitere: ['Mondgöttin'],
    gruppe: 'schutz',
    kultur: SymbolKultur.europa,
    herkunft: 'Neuheidentum, 20. Jahrhundert',
    bedeutung: 'Zunehmender, voller und abnehmender Mond stehen für Jungfrau, '
        'Mutter und Alte.',
    heute: 'Bei Wicca.',
    wo: 'Auf Schmuck',
    erzaehlt: 'Die dreifache Göttin soll in ganz Europa seit der Steinzeit '
        'verehrt worden sein.',
    bekannt: 'Das Bild prägte der Dichter Robert Graves 1948. Antike Göttinnen '
        'wie Hekate erscheinen zwar dreifach, aber nicht mit diesen drei '
        'Lebensaltern.',
    aehnlich: ['mond', 'triquetra', 'schwarzer_mond'],
    such: ['wicca', 'göttin', 'hekate'],
    wiki: 'Dreifaltige Göttin',
    wikidata: 'Q13623710',
    bild: Symbolbild(
      'Hekate Hecate Statue of Liberty inspiration.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/ba/Hekate_Hecate_Statue_of_Liberty_inspiration.jpg/500px-Hekate_Hecate_Statue_of_Liberty_inspiration.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      zeigt: 'Dreigestaltige Hekate, römische Kopie aus Marmor',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Triple Goddess Symbol Filled.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c0/Triple_Goddess_Symbol_Filled.svg/500px-Triple_Goddess_Symbol_Filled.svg.png',
      urheber: 'AnonMoos (first non-vector file version by Switchercat)',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'schutz_hand',
    name: 'Rote Hand und Handabdruck',
    weitere: ['Handnegativ'],
    gruppe: 'schutz',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Höhlenbilder, über 40.000 Jahre alt',
    zeichen: '✋',
    asset: 'assets/images/icons3d/cab_paw.webp',
    bedeutung:
        'Menschen legten die Hand an den Fels und bliesen Farbe darüber. Es '
        'sind die ältesten persönlichen Zeichen, die wir kennen.',
    heute: 'In Museen und als Bild gegen Gewalt.',
    wo: 'In Höhlen in Indonesien, Frankreich und Argentinien',
    bekannt: 'Auf Sulawesi ist ein Handabdruck mindestens 39.900 Jahre alt.',
    aehnlich: ['hamsa', 'ishango'],
    such: ['höhle', 'steinzeit', 'hand'],
    wiki: 'Höhlenmalerei',
    wikidata: 'Q214334',
    bild: Symbolbild(
      'SantaCruz-CuevaManos-P2210651b.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f4/SantaCruz-CuevaManos-P2210651b.jpg/500px-SantaCruz-CuevaManos-P2210651b.jpg',
      urheber: 'Mariano',
      lizenz: 'Public domain',
      zeigt: 'Höhle der Hände, Argentinien',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'gordischer_knoten',
    name: 'Gordischer Knoten',
    gruppe: 'schutz',
    kultur: SymbolKultur.antike,
    herkunft: 'Phrygien, Sage um Alexander den Großen, 333 v. Chr.',
    bedeutung:
        'Wer den Knoten löse, werde Asien beherrschen, hieß es. Alexander '
        'zerschlug ihn mit dem Schwert. Er steht für ein Problem, das man '
        'mit einem Streich löst.',
    heute: 'Als Redensart.',
    wo: 'In Kunst und Sprache',
    bekannt: 'Eine andere antike Fassung erzählt, er habe einfach den Pflock '
        'herausgezogen.',
    aehnlich: ['keltischer_knoten', 'schwert'],
    such: ['alexander', 'lösung', 'knoten'],
    wiki: 'Gordischer Knoten',
    wikidata: 'Q193373',
    bild: Symbolbild(
      'Alexander cuts the Gordian Knot.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bb/Alexander_cuts_the_Gordian_Knot.jpg/500px-Alexander_cuts_the_Gordian_Knot.jpg',
      urheber: 'Jean-Simon Berthélemy',
      lizenz: 'Public domain',
      zeigt: 'Gemälde: Alexander durchschlägt den Knoten',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'salz_schwelle',
    name: 'Salz als Schutz',
    gruppe: 'schutz',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Volksglaube vieler Länder',
    bedeutung:
        'Salz macht haltbar und galt deshalb als Mittel gegen Verfall und '
        'Geister. Man streute es auf die Schwelle und schenkt es mit Brot '
        'zum Einzug.',
    heute: 'Zum Einzug und beim Sumo-Ringen.',
    wo: 'An Türen und in Küchen',
    erzaehlt: 'Verschüttetes Salz bringt Unglück.',
    bekannt:
        'Salz war früher teuer. Auf Leonardos Abendmahl liegt vor Judas ein '
        'umgestoßenes Salzfass.',
    aehnlich: ['salz', 'hufeisen'],
    such: ['brot', 'einzug', 'geister'],
    wiki: 'Speisesalz',
    wikidata: 'Q11254',
    bild: Symbolbild(
      'Table salt with salt shaker V1.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ad/Table_salt_with_salt_shaker_V1.jpg/500px-Table_salt_with_salt_shaker_V1.jpg',
      urheber: 'Poyraz 72',
      lizenz: 'CC BY-SA 4.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'roter_faden',
    name: 'Roter Faden und rotes Band',
    weitere: ['Kabbala-Armband'],
    gruppe: 'schutz',
    kultur: SymbolKultur.judentum,
    herkunft: 'Jüdischer und östlicher Volksglaube',
    bedeutung:
        'Ein roter Faden am Handgelenk soll Neid und bösen Blick abhalten. '
        'In Indien und China gibt es ähnliche Bänder.',
    heute: 'Als Armband.',
    wo: 'An Handgelenken und Kinderwagen',
    bekannt: 'Die Redensart vom „roten Faden“ hat eine andere Quelle: Goethe '
        'beschrieb damit das rote Garn in den Tauen der britischen Marine.',
    aehnlich: ['nazar', 'hamsa', 'farbe_rot'],
    such: ['armband', 'schutz', 'goethe'],
    wiki: 'Faden',
    wikidata: 'Q1391831',
    bild: Symbolbild(
      'Rakhi tied to a man\'s wrist Hindu Festival celebrated in Mauritius.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fe/Rakhi_tied_to_a_man%27s_wrist_Hindu_Festival_celebrated_in_Mauritius.jpg/500px-Rakhi_tied_to_a_man%27s_wrist_Hindu_Festival_celebrated_in_Mauritius.jpg',
      urheber: 'carrotmadman6',
      lizenz: 'CC BY 2.0',
      zeigt: 'Rote Bänder am Handgelenk beim indischen Fest Raksha Bandhan',
      foto: true,
      gross: true,
    ),
  ),
];
