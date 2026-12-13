// Symbol-Lexikon, Gruppe „Alchemie und Elemente“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleAlchemie = <Symbolzeichen>[
  Symbolzeichen(
    id: 'feuer_element',
    name: 'Feuer',
    weitere: ['Dreieck mit Spitze nach oben'],
    gruppe: 'alchemie',
    kultur: SymbolKultur.europa,
    herkunft: 'Vier-Elemente-Lehre der Griechen, Zeichen aus der Alchemie der '
        'frühen Neuzeit',
    zeichen: '🜂',
    bedeutung:
        'Das aufrechte Dreieck ahmt die steigende Flamme nach. Feuer gilt '
        'als heiß und trocken und steht für Wandlung, Wille und Energie.',
    heute: 'In Esoterik, Astrologie und Schmuck.',
    wo: 'In alten Alchemiebüchern und auf Tätowierungen',
    bekannt: 'Die vier Elemente gehen auf Empedokles zurück, 5. Jahrhundert v. '
        'Chr. Die Dreieckszeichen sind viel jünger.',
    aehnlich: ['wasser_element', 'hexagramm', 'luft_element'],
    such: ['element', 'dreieck', 'flamme'],
    wiki: 'Feuer',
    wikidata: 'Q3196',
    bild: Symbolbild(
      'A Table of Chymicall & Philosophicall Charecters with their Significations as they are Usually Found in Chymicall Authors both Printed & Manuscript - DPLA - 9da4d3b98b35ee7a3a92f3b5594482e3.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/07/A_Table_of_Chymicall_%26_Philosophicall_Charecters_with_their_Significations_as_they_are_Usually_Found_in_Chymicall_Authors_both_Printed_%26_Manuscript_-_DPLA_-_9da4d3b98b35ee7a3a92f3b5594482e3.jpg/500px-thumbnail.jpg',
      urheber: 'Basilius Valentinus',
      lizenz: 'Public domain',
      zeigt: 'Handgeschriebene Tafel alchemistischer Zeichen. Das Feuer steht '
          'dort unter „Ignis“',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'wasser_element',
    name: 'Wasser',
    weitere: ['Dreieck mit Spitze nach unten'],
    gruppe: 'alchemie',
    kultur: SymbolKultur.europa,
    herkunft: 'Alchemie der frühen Neuzeit',
    zeichen: '🜄',
    bedeutung:
        'Das umgekehrte Dreieck zeigt nach unten, wohin Wasser fließt. Es '
        'gilt als kalt und feucht und steht für Gefühl und Anpassung.',
    heute: 'In Esoterik, Astrologie und Schmuck.',
    wo: 'In alten Alchemiebüchern und auf Tätowierungen',
    aehnlich: ['feuer_element', 'erde_element', 'wassermann'],
    such: ['element', 'dreieck'],
    wiki: 'Wasser',
    wikidata: 'Q283',
    bild: Symbolbild(
      'A Table of Chymicall & Philosophicall Charecters with their Significations as they are Usually Found in Chymicall Authors both Printed & Manuscript - DPLA - 9da4d3b98b35ee7a3a92f3b5594482e3.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/07/A_Table_of_Chymicall_%26_Philosophicall_Charecters_with_their_Significations_as_they_are_Usually_Found_in_Chymicall_Authors_both_Printed_%26_Manuscript_-_DPLA_-_9da4d3b98b35ee7a3a92f3b5594482e3.jpg/500px-thumbnail.jpg',
      urheber: 'Basilius Valentinus',
      lizenz: 'Public domain',
      zeigt: 'Handgeschriebene Tafel alchemistischer Zeichen. Das Wasser steht '
          'dort unter „Aqua“',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'luft_element',
    name: 'Luft',
    weitere: ['Dreieck mit Querstrich'],
    gruppe: 'alchemie',
    kultur: SymbolKultur.europa,
    herkunft: 'Alchemie der frühen Neuzeit',
    zeichen: '🜁',
    bedeutung:
        'Das Feuerdreieck bekommt einen Querstrich. Luft gilt als heiß und '
        'feucht und steht für Denken und Beweglichkeit.',
    heute: 'In Esoterik und Astrologie.',
    wo: 'In alten Alchemiebüchern',
    aehnlich: ['feuer_element', 'erde_element'],
    such: ['element', 'dreieck', 'wind'],
    wiki: 'Luft',
    wikidata: 'Q7391292',
    bild: Symbolbild(
      'A Table of Chymicall & Philosophicall Charecters with their Significations as they are Usually Found in Chymicall Authors both Printed & Manuscript - DPLA - 9da4d3b98b35ee7a3a92f3b5594482e3.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/07/A_Table_of_Chymicall_%26_Philosophicall_Charecters_with_their_Significations_as_they_are_Usually_Found_in_Chymicall_Authors_both_Printed_%26_Manuscript_-_DPLA_-_9da4d3b98b35ee7a3a92f3b5594482e3.jpg/500px-thumbnail.jpg',
      urheber: 'Basilius Valentinus',
      lizenz: 'Public domain',
      zeigt: 'Handgeschriebene Tafel alchemistischer Zeichen. Die Luft steht '
          'dort unter „Aer“',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'erde_element',
    name: 'Erde',
    weitere: ['Umgekehrtes Dreieck mit Querstrich'],
    gruppe: 'alchemie',
    kultur: SymbolKultur.europa,
    herkunft: 'Alchemie der frühen Neuzeit',
    zeichen: '🜃',
    bedeutung:
        'Das Wasserdreieck mit Querstrich bezeichnet die Erde. Sie gilt als '
        'kalt und trocken und steht für Festigkeit und Körper.',
    heute: 'In Esoterik und Astrologie.',
    wo: 'In alten Alchemiebüchern',
    aehnlich: ['wasser_element', 'salz', 'erde_planet'],
    such: ['element', 'dreieck'],
    wiki: 'Vier-Elemente-Lehre',
    wikidata: 'Q188520',
    bild: Symbolbild(
      'A Table of Chymicall & Philosophicall Charecters with their Significations as they are Usually Found in Chymicall Authors both Printed & Manuscript - DPLA - 9da4d3b98b35ee7a3a92f3b5594482e3.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/07/A_Table_of_Chymicall_%26_Philosophicall_Charecters_with_their_Significations_as_they_are_Usually_Found_in_Chymicall_Authors_both_Printed_%26_Manuscript_-_DPLA_-_9da4d3b98b35ee7a3a92f3b5594482e3.jpg/500px-thumbnail.jpg',
      urheber: 'Basilius Valentinus',
      lizenz: 'Public domain',
      zeigt: 'Handgeschriebene Tafel alchemistischer Zeichen. Die Erde steht '
          'dort unter „Terra“',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'schwefel',
    name: 'Schwefel',
    weitere: ['Sulphur'],
    gruppe: 'alchemie',
    kultur: SymbolKultur.europa,
    herkunft: 'Alchemie, Lehre von drei Prinzipien bei Paracelsus, 16. '
        'Jahrhundert',
    bedeutung:
        'Ein Dreieck über einem Kreuz steht für Schwefel. Für Alchemisten '
        'war er das Brennende, das Männliche, bei Paracelsus die Seele der '
        'Dinge.',
    heute: 'Als Schmuckzeichen und in der Fantasy.',
    wo: 'In Laborbüchern der frühen Neuzeit',
    erzaehlt: 'Häufig wird das Leviathankreuz mit doppeltem Querbalken als '
        '„Satanszeichen“ erklärt.',
    bekannt: 'Das Zeichen war eines von mehreren für Schwefel. Die Church of '
        'Satan machte es ab den 1960er Jahren zu ihrem Symbol.',
    aehnlich: ['quecksilber', 'salz', 'leviathankreuz'],
    such: ['sulfur', 'tria prima'],
    wiki: 'Schwefel',
    wikidata: 'Q682',
    bild: Symbolbild(
      'Sulfur - El Desierto mine, San Pablo de Napa, Daniel Campos Province, Potosí, Bolivia.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/88/Sulfur_-_El_Desierto_mine%2C_San_Pablo_de_Napa%2C_Daniel_Campos_Province%2C_Potos%C3%AD%2C_Bolivia.jpg/500px-Sulfur_-_El_Desierto_mine%2C_San_Pablo_de_Napa%2C_Daniel_Campos_Province%2C_Potos%C3%AD%2C_Bolivia.jpg',
      urheber: 'Ivar Leidus',
      lizenz: 'CC BY-SA 4.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'quecksilber',
    name: 'Quecksilber',
    weitere: ['Mercurius'],
    gruppe: 'alchemie',
    kultur: SymbolKultur.europa,
    herkunft: 'Metall und Planet Merkur, seit der Spätantike verbunden',
    zeichen: '☿',
    asset: 'assets/images/icons3d/planet_mercury.webp',
    bedeutung:
        'Das flüssige Metall galt als beweglicher Geist, der zwischen fest '
        'und flüchtig vermittelt. Es teilt sich das Zeichen mit dem '
        'Planeten Merkur.',
    heute: 'In der Sternkunde für den Planeten, in der Alchemie für das '
        'Metall.',
    wo: 'In Laborbüchern und Horoskopen',
    aehnlich: ['schwefel', 'salz', 'hermesstab', 'merkur'],
    such: ['mercurius', 'metall'],
    wiki: 'Quecksilber',
    wikidata: 'Q925',
    bild: Symbolbild(
      'Mercury-element.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/8/86/Mercury-element.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'salz',
    name: 'Salz',
    weitere: ['Sal'],
    gruppe: 'alchemie',
    kultur: SymbolKultur.europa,
    herkunft: 'Drittes Prinzip bei Paracelsus, 16. Jahrhundert',
    asset: 'assets/images/icons3d/gem_white.webp',
    bedeutung:
        'Ein Kreis mit waagerechtem Strich. Salz steht für den Körper und '
        'das Feste, das nach dem Verbrennen übrig bleibt.',
    heute: 'In Esoterik und Schmuck.',
    wo: 'In Laborbüchern der frühen Neuzeit',
    aehnlich: ['schwefel', 'quecksilber'],
    such: ['körper', 'tria prima'],
    wiki: 'Salze',
    wikidata: 'Q12370',
    bild: Symbolbild(
      'A Table of Chymicall & Philosophicall Charecters with their Significations as they are Usually Found in Chymicall Authors both Printed & Manuscript - DPLA - 9da4d3b98b35ee7a3a92f3b5594482e3.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/07/A_Table_of_Chymicall_%26_Philosophicall_Charecters_with_their_Significations_as_they_are_Usually_Found_in_Chymicall_Authors_both_Printed_%26_Manuscript_-_DPLA_-_9da4d3b98b35ee7a3a92f3b5594482e3.jpg/500px-thumbnail.jpg',
      urheber: 'Basilius Valentinus',
      lizenz: 'Public domain',
      zeigt: 'Handgeschriebene Tafel alchemistischer Zeichen. Salz steht dort '
          'unter „Sal“',
      foto: true,
      uebersicht: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'stein_der_weisen',
    name: 'Stein der Weisen',
    weitere: ['Lapis philosophorum'],
    gruppe: 'alchemie',
    kultur: SymbolKultur.europa,
    herkunft: 'Alchemie, Bild aus dem 17. Jahrhundert',
    bedeutung: 'Der Stein sollte unedle Metalle in Gold verwandeln und Leben '
        'verlängern. Ein bekanntes Bild setzt Kreis, Quadrat, Dreieck und '
        'Kreis ineinander: aus Gegensätzen wird eine Einheit.',
    heute: 'Motiv in Büchern und Filmen, etwa bei Harry Potter.',
    wo: 'In Michael Maiers Buch Atalanta fugiens von 1617',
    erzaehlt: 'Es heißt, einzelne Meister wie Nicolas Flamel hätten den Stein '
        'besessen.',
    bekannt: 'Flamel lebte im 14. Jahrhundert als Schreiber in Paris. Die '
        'alchemistischen Schriften unter seinem Namen erschienen erst lange '
        'nach seinem Tod.',
    aehnlich: ['ouroboros', 'schwefel', 'quadratur'],
    such: ['gold', 'flamel', 'verwandlung'],
    wiki: 'Stein der Weisen',
    wikidata: 'Q182053',
    bild: Symbolbild(
      'Ripley alchemical scroll - Philosophical mercury in the tree of life draws out a child - Leonard Smethley, Princeton University Library, 1624.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/91/Ripley_alchemical_scroll_-_Philosophical_mercury_in_the_tree_of_life_draws_out_a_child_-_Leonard_Smethley%2C_Princeton_University_Library%2C_1624.jpg/500px-Ripley_alchemical_scroll_-_Philosophical_mercury_in_the_tree_of_life_draws_out_a_child_-_Leonard_Smethley%2C_Princeton_University_Library%2C_1624.jpg',
      urheber: 'Leonard Smethley after George Ripley',
      lizenz: 'Public domain',
      zeigt: 'Alchemistische Schriftrolle nach George Ripley, 1624',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'ouroboros',
    name: 'Ouroboros',
    weitere: ['Uroboros', 'Schwanzfresser'],
    gruppe: 'alchemie',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Ägypten, Schrein des Tutanchamun, 14. Jahrhundert v. Chr.',
    zeichen: '🐍',
    asset: 'assets/live/symbol_ouro.webp',
    bedeutung: 'Eine Schlange beißt in den eigenen Schwanz. Sie steht für den '
        'Kreislauf von Werden und Vergehen und für die Einheit von Anfang '
        'und Ende. In der Alchemie begleitet sie der griechische Satz „Eins '
        'ist alles“.',
    heute: 'Beliebt als Schmuck, Tätowierung und Filmzeichen.',
    wo: 'Auf antiken Gemmen und in griechischen Alchemie-Handschriften',
    erzaehlt:
        'Auch die nordische Midgardschlange wird oft als dasselbe Zeichen '
        'genannt.',
    bekannt: 'Beide Bilder ähneln sich, sind aber unabhängig überliefert. Der '
        'älteste bekannte Ouroboros steht auf einem Schrein aus dem Grab '
        'Tutanchamuns.',
    aehnlich: ['midgardschlange', 'lemniskate', 'stein_der_weisen', 'schlange'],
    such: ['schlange', 'kreislauf', 'ewigkeit', 'alchemie'],
    wiki: 'Ouroboros',
    wikidata: 'Q237970',
    bild: Symbolbild(
      'Ägyptisches Museum Kairo 2016-03-29 Tutanchamun Grabschatz 09 - cropped.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cf/%C3%84gyptisches_Museum_Kairo_2016-03-29_Tutanchamun_Grabschatz_09_-_cropped.jpg/500px-%C3%84gyptisches_Museum_Kairo_2016-03-29_Tutanchamun_Grabschatz_09_-_cropped.jpg',
      urheber: 'Djehouty',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Vergoldeter Schrein aus dem Grab Tutanchamuns',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'gold_sonne',
    name: 'Gold',
    weitere: ['Sonne der Alchemie'],
    gruppe: 'alchemie',
    kultur: SymbolKultur.europa,
    herkunft: 'Zuordnung von Metallen und Planeten seit der Antike',
    zeichen: '☉',
    asset: 'assets/images/icons3d/sun.webp',
    bedeutung:
        'Gold und Sonne teilen sich den Kreis mit Punkt. Gold rostet nicht '
        'und galt darum als vollkommenes Metall und Ziel des '
        'alchemistischen Werks.',
    heute: 'Als Sonnenzeichen in Astronomie und Astrologie.',
    wo: 'In Laborbüchern und Horoskopen',
    aehnlich: ['sonne', 'silber_mond', 'stein_der_weisen'],
    such: ['metall', 'kreis', 'punkt'],
    wiki: 'Gold',
    wikidata: 'Q897',
    bild: Symbolbild(
      'A moon above a queen dressed in blue, and a sun above a king Wellcome V0025630.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/35/A_moon_above_a_queen_dressed_in_blue%2C_and_a_sun_above_a_king_Wellcome_V0025630.jpg/500px-A_moon_above_a_queen_dressed_in_blue%2C_and_a_sun_above_a_king_Wellcome_V0025630.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY 4.0',
      zeigt: 'König unter der Sonne und Königin unter dem Mond, alchemistische '
          'Malerei, Wellcome Collection',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'silber_mond',
    name: 'Silber',
    weitere: ['Luna'],
    gruppe: 'alchemie',
    kultur: SymbolKultur.europa,
    herkunft: 'Zuordnung von Metallen und Planeten seit der Antike',
    zeichen: '☽',
    asset: 'assets/images/icons3d/moon_sickle.webp',
    bedeutung: 'Silber gehört zum Mond, wegen des hellen Glanzes. Es gilt als '
        'empfangendes Gegenstück zum Gold.',
    heute: 'Als Mondzeichen in Astronomie und Astrologie.',
    wo: 'In Laborbüchern und Apotheken',
    aehnlich: ['gold_sonne', 'mond'],
    such: ['metall', 'mond'],
    wiki: 'Silber',
    wikidata: 'Q1090',
    bild: Symbolbild(
      'Silver crystal.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/55/Silver_crystal.jpg/500px-Silver_crystal.jpg',
      urheber: 'Alchemist-hp ( talk ) ( www.pse-mendelejew.de )',
      lizenz: 'CC BY-SA 3.0 de',
      zeigt: 'Silberkristall',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'kupfer_venus',
    name: 'Kupfer',
    weitere: ['Venusmetall'],
    gruppe: 'alchemie',
    kultur: SymbolKultur.europa,
    herkunft: 'Antike Verbindung mit Zypern und der Göttin Aphrodite',
    zeichen: '♀',
    asset: 'assets/images/icons3d/planet_venus.webp',
    bedeutung:
        'Kupfer gehört zur Venus. Die Insel Zypern lieferte Kupfer, gab ihm '
        'den Namen und galt als Heimat der Göttin Aphrodite.',
    heute: 'Zeichen der Venus und des Weiblichen.',
    wo: 'In Laborbüchern, Biologie und Horoskopen',
    aehnlich: ['venus', 'eisen_mars'],
    such: ['metall', 'zypern'],
    wiki: 'Kupfer',
    wikidata: 'Q753',
    bild: Symbolbild(
      'Cuivre Michigan.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/14/Cuivre_Michigan.jpg/500px-Cuivre_Michigan.jpg',
      urheber: 'Didier Descouens',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Gediegenes Kupfer aus Michigan',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'eisen_mars',
    name: 'Eisen',
    weitere: ['Marsmetall'],
    gruppe: 'alchemie',
    kultur: SymbolKultur.europa,
    herkunft: 'Antike Verbindung mit dem Kriegsgott',
    zeichen: '♂',
    asset: 'assets/images/icons3d/planet_mars.webp',
    bedeutung:
        'Eisen gehört zum Mars, weil Waffen daraus geschmiedet wurden. Der '
        'Kreis mit Pfeil wird meist als Schild und Speer gelesen.',
    heute: 'Zeichen des Männlichen in der Biologie.',
    wo: 'In Laborbüchern, Biologie und Horoskopen',
    aehnlich: ['mars', 'kupfer_venus'],
    such: ['metall', 'krieg'],
    wiki: 'Eisen',
    wikidata: 'Q677',
    bild: Symbolbild(
      'Iron electrolytic and 1cm3 cube.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ad/Iron_electrolytic_and_1cm3_cube.jpg/500px-Iron_electrolytic_and_1cm3_cube.jpg',
      urheber: 'Alchemist-hp ( talk ) ( www.pse-mendelejew.de )',
      lizenz: 'FAL',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'blei_saturn',
    name: 'Blei',
    weitere: ['Saturnmetall'],
    gruppe: 'alchemie',
    kultur: SymbolKultur.europa,
    herkunft: 'Antike und mittelalterliche Metalllehre',
    zeichen: '♄',
    asset: 'assets/images/icons3d/saturn.webp',
    bedeutung: 'Das schwere, dunkle Blei gehört zum langsamen Saturn. Für '
        'Alchemisten war es der Anfang, aus dem Gold werden sollte.',
    heute: 'Redensart vom „bleiernen“ Gefühl.',
    wo: 'In Laborbüchern',
    bekannt: 'Eine Bleivergiftung hieß früher Saturnismus.',
    aehnlich: ['saturn', 'gold_sonne'],
    such: ['metall', 'schwer'],
    wiki: 'Blei',
    wikidata: 'Q708',
    bild: Symbolbild(
      'Lead electrolytic and 1cm3 cube.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e6/Lead_electrolytic_and_1cm3_cube.jpg/500px-Lead_electrolytic_and_1cm3_cube.jpg',
      urheber: 'Alchemist-hp ( talk ) ( www.pse-mendelejew.de )',
      lizenz: 'FAL',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'retorte',
    name: 'Retorte',
    weitere: ['Destillierkolben'],
    gruppe: 'alchemie',
    kultur: SymbolKultur.europa,
    herkunft: 'Labore der Alchemisten, Geräte seit der Spätantike',
    zeichen: '⚗',
    asset: 'assets/images/icons3d/cab_flask.webp',
    bedeutung:
        'Das Gefäß mit langem, gebogenem Hals diente zum Destillieren. Es '
        'steht für Verwandlung durch Hitze und heute für die Chemie.',
    heute: 'Zeichen für Labor, Chemie und Versuch.',
    wo: 'Auf Apothekenschildern und Schulbüchern',
    aehnlich: ['stein_der_weisen', 'quecksilber'],
    such: ['labor', 'chemie', 'destillieren'],
    wiki: 'Retorte',
    wikidata: 'Q638009',
    bild: Symbolbild(
      'My retort.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/8/84/My_retort.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'gruener_loewe',
    name: 'Grüner Löwe',
    gruppe: 'alchemie',
    kultur: SymbolKultur.europa,
    herkunft: 'Alchemie, Rosarium philosophorum, 16. Jahrhundert',
    bedeutung: 'Ein grüner Löwe verschlingt die Sonne. Das Bild beschreibt ein '
        'scharfes Lösungsmittel, das selbst Gold angreift.',
    heute: 'Motiv für Kunst und Tätowierungen.',
    wo: 'In alchemistischen Bilderhandschriften',
    bekannt:
        'Alchemisten verbargen Rezepte in Bildern. Häufig wird der Löwe als '
        'grünes Vitriol oder Königswasser gelesen, sicher ist es nicht.',
    aehnlich: ['loewe', 'gold_sonne', 'stein_der_weisen'],
    such: ['löwe', 'sonne', 'vitriol'],
    wikidata: 'Q2246472',
    bild: Symbolbild(
      'Green lion consuming the sun.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/7/7c/Green_lion_consuming_the_sun.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
];
