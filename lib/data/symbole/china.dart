// Symbol-Lexikon, Gruppe „China und Taoismus“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleChina = <Symbolzeichen>[
  Symbolzeichen(
    id: 'yin_yang',
    name: 'Yin und Yang',
    weitere: ['Taijitu'],
    gruppe: 'china',
    kultur: SymbolKultur.china,
    herkunft:
        'China, Gedanke im 1. Jahrtausend v. Chr., heutiges Bild seit der '
        'Song- und Ming-Zeit',
    zeichen: '☯',
    asset: 'assets/images/icons3d/yin_yang.webp',
    bedeutung: 'Zwei Kräfte ergänzen sich: dunkel und hell, ruhend und bewegt. '
        'Jede trägt einen Punkt der anderen in sich. Keine ist gut oder '
        'böse.',
    heute: 'Zeichen des Taoismus und der Kampfkunst.',
    wo: 'Auf der Flagge Südkoreas, in Tempeln und Schulen',
    bekannt: 'Sehr ähnliche Muster finden sich auf römischen Schilden der '
        'Spätantike. Ein Zusammenhang ist nicht bekannt.',
    aehnlich: ['trigramme', 'enso', 'taegeuk'],
    such: ['gegensätze', 'tao', 'gleichgewicht'],
    wiki: 'Yin und Yang',
    wikidata: 'Q62744',
    bild: Symbolbild(
      'Daoist-symbols Qingyanggong Chengdu.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/88/Daoist-symbols_Qingyanggong_Chengdu.jpg/500px-Daoist-symbols_Qingyanggong_Chengdu.jpg',
      urheber: 'Felix Andrews ( Floybix )',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Steinrelief im Tempel Qingyang Gong in Chengdu, China',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Yin and yang.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/41/Yin_and_yang.svg/500px-Yin_and_yang.svg.png',
      urheber: 'Iruka13',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'trigramme',
    name: 'Acht Trigramme',
    weitere: ['Bagua'],
    gruppe: 'china',
    kultur: SymbolKultur.china,
    herkunft: 'China, I Ging, 1. Jahrtausend v. Chr.',
    bedeutung:
        'Durchgezogene und unterbrochene Linien bilden acht Zeichen, etwa '
        'Himmel, Erde, Feuer und Wasser. Aus ihnen entstehen die 64 Bilder '
        'des I Ging.',
    heute: 'In Feng Shui, Kampfkunst und Orakel.',
    wo: 'Auf Spiegeln über Türen',
    bekannt: 'Gottfried Wilhelm Leibniz erkannte darin eine Verwandtschaft zu '
        'seinem Rechnen mit Null und Eins.',
    aehnlich: ['yin_yang', 'taegeuk'],
    such: ['i ging', 'orakel', 'linien'],
    wiki: 'Acht Trigramme',
    wikidata: 'Q340846',
    bild: Symbolbild(
      'Song Bronze Bagua Mirror with Eight Trigrams Decor.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f2/Song_Bronze_Bagua_Mirror_with_Eight_Trigrams_Decor.jpg/500px-Song_Bronze_Bagua_Mirror_with_Eight_Trigrams_Decor.jpg',
      urheber: '八卦鏡。國立故宮博物院，台北， www.npm.gov.tw',
      lizenz: 'CC0',
      zeigt: 'Bronzespiegel der Song-Zeit, Palastmuseum Taipeh',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Ba Gua pósN.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/01/Ba_Gua_p%C3%B3sN.png/500px-Ba_Gua_p%C3%B3sN.png',
      urheber: 'TarcísioTS at Portuguese Wikipedia',
      lizenz: 'Public domain',
    ),
  ),
  Symbolzeichen(
    id: 'drache_china',
    name: 'Chinesischer Drache',
    weitere: ['Long'],
    gruppe: 'china',
    kultur: SymbolKultur.china,
    herkunft: 'China, seit der Jungsteinzeit',
    zeichen: '🐉',
    asset: 'assets/images/icons3d/cab_dragon.webp',
    bedeutung:
        'Der Drache bringt Regen und Glück und stand für den Kaiser. Anders '
        'als in Europa ist er kein Ungeheuer.',
    heute: 'Bei Neujahrsfesten und Bootsrennen.',
    wo: 'An Palästen, Tempeln und Gewändern',
    bekannt: 'Der Drache mit fünf Klauen war dem Kaiser vorbehalten.',
    aehnlich: ['drache', 'fenghuang', 'yin_yang'],
    such: ['kaiser', 'regen', 'neujahr'],
    wiki: 'Long (Mythologie)',
    wikidata: 'Q215605',
    bild: Symbolbild(
      'DatongJiulongBi.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7b/DatongJiulongBi.jpg/500px-DatongJiulongBi.jpg',
      urheber: 'User:Doron',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Neun-Drachen-Mauer in Datong',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'fenghuang',
    name: 'Fenghuang',
    weitere: ['Chinesischer Phönix'],
    gruppe: 'china',
    kultur: SymbolKultur.china,
    herkunft: 'China',
    bedeutung:
        'Der Vogel zeigt sich nur in guten Zeiten. Neben dem Drachen steht '
        'er für die Kaiserin und für die Braut.',
    heute: 'Auf Hochzeiten.',
    wo: 'Auf Gewändern und Porzellan',
    bekannt: 'Mit dem griechischen Phönix, der verbrennt und neu entsteht, hat '
        'er ursprünglich nichts zu tun.',
    aehnlich: ['phoenix', 'drache_china'],
    such: ['vogel', 'kaiserin', 'hochzeit'],
    wiki: 'Fenghuang',
    wikidata: 'Q527525',
    bild: Symbolbild(
      'Fenghuang.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2c/Fenghuang.JPG/500px-Fenghuang.JPG',
      urheber: 'Unbekannt',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'qilin',
    name: 'Qilin',
    weitere: ['Kirin'],
    gruppe: 'china',
    kultur: SymbolKultur.china,
    herkunft: 'China, erwähnt seit dem 5. Jahrhundert v. Chr.',
    bedeutung: 'Ein sanftes Wesen mit Schuppen und Horn kündigt einen weisen '
        'Herrscher an. Es soll beim Gehen kein Gras zertreten.',
    heute: 'Als Glücksfigur.',
    wo: 'Vor Palästen; in Japan auf Bierflaschen',
    bekannt:
        'Als 1414 eine Giraffe an den Hof kam, begrüßte man sie als Qilin.',
    aehnlich: ['einhorn', 'drache_china'],
    such: ['fabelwesen', 'glück', 'giraffe'],
    wiki: 'Qilin',
    wikidata: 'Q14138',
    bild: Symbolbild(
      'QingQilin.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/57/QingQilin.jpg/500px-QingQilin.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC SA 1.0',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'wunschzeichen_fu',
    name: 'Fu',
    weitere: ['Glück'],
    gruppe: 'china',
    kultur: SymbolKultur.china,
    herkunft: 'China',
    zeichen: '福',
    bedeutung:
        'Das Schriftzeichen bedeutet Glück und Segen. Zum Neujahr hängt man '
        'es an die Tür, oft auf dem Kopf.',
    heute: 'Zu Neujahr.',
    wo: 'An Türen und auf roten Umschlägen',
    bekannt: 'Auf dem Kopf stehend heißt auf Chinesisch „dao“, genau wie '
        '„angekommen“. So ist das Glück angekommen.',
    aehnlich: ['doppeltes_glueck', 'neko'],
    such: ['glück', 'neujahr', 'schriftzeichen'],
    wikidata: 'Q5506869',
    bild: Symbolbild(
      'Chinese New Year decorations 2005.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a6/Chinese_New_Year_decorations_2005.jpg/500px-Chinese_New_Year_decorations_2005.jpg',
      urheber: 'Helanhuaren',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'doppeltes_glueck',
    name: 'Doppeltes Glück',
    weitere: ['Shuangxi'],
    gruppe: 'china',
    kultur: SymbolKultur.china,
    herkunft: 'China',
    zeichen: '囍',
    bedeutung:
        'Das Zeichen für Freude steht zweimal nebeneinander. Es wünscht dem '
        'Brautpaar gemeinsames Glück.',
    heute: 'Bei Hochzeiten.',
    wo: 'Auf Einladungen, Laternen und Geschirr',
    aehnlich: ['wunschzeichen_fu', 'drache_china'],
    such: ['hochzeit', 'freude'],
    wiki: 'Doppelglück',
    wikidata: 'Q39737',
    bild: Symbolbild(
      'Double Happiness Lantern.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/57/Double_Happiness_Lantern.JPG/500px-Double_Happiness_Lantern.JPG',
      urheber: 'Mk2010',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Laterne mit dem Doppelzeichen',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Shuangxi Button.png',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/d/d3/Shuangxi_Button.png',
      urheber: 'Tinette .',
      lizenz: 'CC BY-SA 3.0',
    ),
  ),
  Symbolzeichen(
    id: 'langlebigkeit',
    name: 'Shou',
    weitere: ['Langes Leben'],
    gruppe: 'china',
    kultur: SymbolKultur.china,
    herkunft: 'China',
    zeichen: '壽',
    bedeutung:
        'Das Schriftzeichen steht für ein langes Leben. Es gibt hunderte '
        'Zierformen, häufig als rundes Emblem.',
    heute: 'Zu Geburtstagen Älterer.',
    wo: 'Auf Seide und Porzellan',
    aehnlich: ['wunschzeichen_fu', 'kranich'],
    such: ['alter', 'geburtstag'],
    wiki: 'Fu Lu Shou',
    wikidata: 'Q2633257',
    bild: Symbolbild(
      'Chinese - Pilgrim Bottle with the Character "Shou" (Long Life) - Walters 491685 - Side A.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/32/Chinese_-_Pilgrim_Bottle_with_the_Character_%22Shou%22_%28Long_Life%29_-_Walters_491685_-_Side_A.jpg/500px-Chinese_-_Pilgrim_Bottle_with_the_Character_%22Shou%22_%28Long_Life%29_-_Walters_491685_-_Side_A.jpg',
      urheber: 'Walters Art Museum',
      lizenz: 'Public domain',
      zeigt: 'Chinesische Pilgerflasche mit dem Zeichen in der Mitte, Walters '
          'Art Museum',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'fuenf_elemente',
    name: 'Fünf Wandlungsphasen',
    weitere: ['Wuxing'],
    gruppe: 'china',
    kultur: SymbolKultur.china,
    herkunft: 'China, seit etwa 4. Jahrhundert v. Chr.',
    bedeutung:
        'Holz, Feuer, Erde, Metall und Wasser bringen einander hervor und '
        'halten einander in Schach. Gemeint sind Vorgänge, keine Stoffe.',
    heute: 'In Medizin, Kampfkunst und Feng Shui.',
    wo: 'In Schaubildern mit fünfzackigem Stern',
    aehnlich: ['feuer_element', 'yin_yang', 'pentagramm'],
    such: ['holz', 'metall', 'wandel'],
    wiki: 'Fünf-Elemente-Lehre',
    wikidata: 'Q218652',
    bild: Symbolbild(
      'Taijitu 06075171.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/eb/Taijitu_06075171.jpg/500px-Taijitu_06075171.jpg',
      urheber: '（宋）朱震',
      lizenz: 'Public domain',
      zeigt: 'Alter chinesischer Druck. In der Mitte sind die fünf '
          'Wandlungsphasen verbunden',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Wuxing de.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/92/Wuxing_de.svg/500px-Wuxing_de.svg.png',
      urheber:
          'File:Wuxing_fr.svg : Benoît Stella alias User:BenduKiwi derivative work: Ju gats',
      lizenz: 'CC BY-SA 3.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'steinloewen',
    name: 'Wächterlöwen',
    weitere: ['Fu-Hunde'],
    gruppe: 'china',
    kultur: SymbolKultur.china,
    herkunft: 'China, seit der Han-Zeit',
    zeichen: '🦁',
    asset: 'assets/images/icons3d/cab_lion.webp',
    bedeutung:
        'Ein Paar bewacht den Eingang. Das Männchen legt die Pfote auf eine '
        'Kugel, das Weibchen auf ein Junges.',
    heute: 'Vor Banken, Tempeln und Restaurants.',
    wo: 'In der Verbotenen Stadt',
    bekannt: 'In China lebten keine Löwen. Künstler kannten sie von Geschenken '
        'aus dem Westen.',
    aehnlich: ['loewe', 'drache_china'],
    such: ['wächter', 'eingang'],
    wiki: 'Wächterlöwe',
    wikidata: 'Q1069772',
    bild: Symbolbild(
      'Chinese lion-Summer Palace, Beijing.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/95/Chinese_lion-Summer_Palace%2C_Beijing.JPG/500px-Chinese_lion-Summer_Palace%2C_Beijing.JPG',
      urheber: 'Unbekannt',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Löwe am Sommerpalast, Peking',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'bambus',
    name: 'Bambus',
    gruppe: 'china',
    kultur: SymbolKultur.china,
    herkunft: 'China, Literatenmalerei',
    asset: 'assets/images/icons3d/leaf.webp',
    bedeutung: 'Bambus biegt sich im Sturm und bricht nicht. Er steht für '
        'Aufrichtigkeit und Ausdauer.',
    heute: 'In Malerei und Gärten.',
    wo: 'Auf Rollbildern',
    aehnlich: ['kranich', 'kirschbluete'],
    such: ['ausdauer', 'malerei'],
    wiki: 'Bambus',
    wikidata: 'Q670887',
    bild: Symbolbild(
      'Bamboo Richelieu.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8b/Bamboo_Richelieu.jpg/500px-Bamboo_Richelieu.jpg',
      urheber: 'Manfred Heyde',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'muenze_china',
    name: 'Chinesische Lochmünze',
    weitere: ['Käsch'],
    gruppe: 'china',
    kultur: SymbolKultur.china,
    herkunft: 'China, seit der Qin-Zeit, 3. Jahrhundert v. Chr.',
    bedeutung:
        'Der runde Rand steht für den Himmel, das eckige Loch für die Erde. '
        'Mit rotem Band verbunden, gelten die Münzen als Geldbringer.',
    heute: 'Als Glücksbringer und im Feng Shui.',
    wo: 'An Schlüsselanhängern und Kassen',
    bekannt: 'Das Loch diente vor allem praktisch dazu, die Münzen auf Schnüre '
        'zu ziehen.',
    aehnlich: ['glueckscent', 'wunschzeichen_fu'],
    such: ['geld', 'feng shui', 'glück'],
    wiki: 'Käsch',
    wikidata: 'Q6279611',
    bild: Symbolbild(
      'Tang Kaiyuan Coin (14251544611).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a7/Tang_Kaiyuan_Coin_%2814251544611%29.jpg/500px-Tang_Kaiyuan_Coin_%2814251544611%29.jpg',
      urheber: 'Gary Todd from Xinzheng, China',
      lizenz: 'CC0',
      zeigt: 'Münze der Tang-Zeit',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'taegeuk',
    name: 'Taegeuk',
    gruppe: 'china',
    kultur: SymbolKultur.china,
    herkunft: 'Korea',
    bedeutung:
        'Rot und Blau greifen im Kreis ineinander und stehen für Himmel und '
        'Erde. In der Flagge stehen daneben vier Trigramme.',
    heute: 'Flagge Südkoreas und Taekwondo.',
    wo: 'Auf Fahnen und Tempeltoren',
    aehnlich: ['yin_yang', 'trigramme'],
    such: ['korea', 'flagge'],
    wiki: 'Flagge Südkoreas',
    wikidata: 'Q2084954',
    bild: Symbolbild(
      'Taegeuk in Naju Hyanggyo.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ed/Taegeuk_in_Naju_Hyanggyo.jpg/500px-Taegeuk_in_Naju_Hyanggyo.jpg',
      urheber: 'Mar del Este',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Tor der alten Konfuziusschule in Naju, Südkorea',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Taegeuk variation 1.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/04/Taegeuk_variation_1.svg/500px-Taegeuk_variation_1.svg.png',
      urheber: 'Sangjinhwa',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
];
