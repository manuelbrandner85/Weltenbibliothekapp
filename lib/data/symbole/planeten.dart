// Symbol-Lexikon, Gruppe „Planeten und Sternzeichen“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symbolePlaneten = <Symbolzeichen>[
  Symbolzeichen(
    id: 'sonne',
    name: 'Sonne',
    weitere: ['Sol'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft: 'Kreis mit Punkt, als Planetenzeichen seit der frühen Neuzeit '
        'üblich',
    zeichen: '☉',
    asset: 'assets/images/icons3d/sun.webp',
    bedeutung:
        'Der Kreis mit Punkt steht in der Astrologie für Kern, Wille und '
        'Lebenskraft. Schon die ägyptische Hieroglyphe für den Sonnengott '
        'Re sah so aus.',
    heute: 'In Astronomie und Astrologie.',
    wo: 'In Horoskopen und Sternkarten',
    aehnlich: ['gold_sonne', 'mond', 'gefluegelte_sonne'],
    such: ['planet', 'licht', 'stern'],
    wiki: 'Sonne',
    wikidata: 'Q525',
    bild: Symbolbild(
      'Sun920607.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/a/aa/Sun920607.jpg',
      urheber: 'NASA',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'mond',
    name: 'Mond',
    weitere: ['Luna'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft: 'Antike Himmelskunde',
    zeichen: '☽',
    asset: 'assets/images/icons3d/moon_sickle.webp',
    bedeutung:
        'Die Sichel steht für Wechsel, Gefühl und Rhythmus. Viele Kulturen '
        'zählten ihre Monate nach dem Mond.',
    heute: 'In Kalendern, Astrologie und Astronomie.',
    wo: 'In Horoskopen und Kalendern',
    erzaehlt: 'Bei Vollmond sollen mehr Kinder geboren werden und Menschen '
        'schlechter schlafen.',
    bekannt:
        'Auswertungen von Geburtszahlen finden keinen Zusammenhang mit den '
        'Mondphasen. Beim Schlaf gibt es einzelne Studien mit kleinen '
        'Unterschieden und andere ohne.',
    aehnlich: ['silber_mond', 'halbmond_stern', 'triple_moon'],
    such: ['planet', 'sichel', 'nacht'],
    wiki: 'Mond',
    wikidata: 'Q405',
    bild: Symbolbild(
      'Full Moon Luc Viatour.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dd/Full_Moon_Luc_Viatour.jpg/500px-Full_Moon_Luc_Viatour.jpg',
      urheber: 'Luc Viatour',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'merkur',
    name: 'Merkur',
    weitere: ['Merkurzeichen'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft:
        'Griechische Planetenzeichen der Spätantike, Kreuz später ergänzt',
    zeichen: '☿',
    asset: 'assets/images/icons3d/planet_mercury.webp',
    bedeutung: 'Das Zeichen geht auf den Stab des Götterboten zurück. In der '
        'Astrologie steht Merkur für Sprache, Handel und Verstand.',
    heute: 'In Astronomie und Astrologie, in der Botanik für Zwitterblüten.',
    wo: 'In Horoskopen und Bestimmungsbüchern',
    erzaehlt: '„Rückläufiger Merkur“ soll Technik und Absprachen stören.',
    bekannt: 'Die Rückläufigkeit ist ein Anblick von der Erde aus: Merkur '
        'überholt uns auf der inneren Bahn. Ein Einfluss auf Geräte wurde '
        'nicht gefunden.',
    aehnlich: ['quecksilber', 'hermesstab'],
    such: ['planet', 'bote', 'rückläufig'],
    wiki: 'Merkur (Planet)',
    wikidata: 'Q308',
    bild: Symbolbild(
      'Mercury in color - Prockter07-edit1.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d9/Mercury_in_color_-_Prockter07-edit1.jpg/500px-Mercury_in_color_-_Prockter07-edit1.jpg',
      urheber:
          'National Aeronautics and Space Administration / Johns Hopkins University Applied',
      lizenz: 'Public domain',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'venus',
    name: 'Venus',
    weitere: ['Venuszeichen', 'Weiblich'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechische Planetenzeichen der Spätantike',
    zeichen: '♀',
    asset: 'assets/images/icons3d/planet_venus.webp',
    bedeutung:
        'In der Astrologie steht die Venus für Liebe, Schönheit und Werte. '
        'Seit Carl von Linné bezeichnet das Zeichen in der Biologie das '
        'Weibliche.',
    heute: 'Zeichen für Frauen und die Frauenbewegung.',
    wo: 'In Horoskopen, an Türen und auf Plakaten',
    erzaehlt: 'Oft heißt es, das Zeichen zeige den Handspiegel der Göttin.',
    bekannt: 'Forscher leiten es eher von griechischen Abkürzungen des '
        'Planetennamens ab.',
    aehnlich: ['mars', 'kupfer_venus'],
    such: ['planet', 'frau', 'liebe'],
    wiki: 'Venus (Planet)',
    wikidata: 'Q313',
    bild: Symbolbild(
      'PIA23791-Venus-RealAndEnhancedContrastViews-20200608 (cropped).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c7/PIA23791-Venus-RealAndEnhancedContrastViews-20200608_%28cropped%29.jpg/500px-PIA23791-Venus-RealAndEnhancedContrastViews-20200608_%28cropped%29.jpg',
      urheber: 'NASA/JPL-Caltech',
      lizenz: 'Public domain',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'erde_planet',
    name: 'Erde',
    weitere: ['Radkreuz der Erde'],
    gruppe: 'planeten',
    kultur: SymbolKultur.europa,
    herkunft: 'Neuzeitliches astronomisches Zeichen',
    zeichen: '♁',
    asset: 'assets/images/icons3d/earth.webp',
    bedeutung: 'Ein Kreis mit Kreuz, entweder darin oder darauf. Das Kreuz im '
        'Kreis wird als Äquator und Meridian gelesen, die zweite Form als '
        'Reichsapfel.',
    heute: 'In der Astronomie.',
    wo: 'In Fachbüchern',
    aehnlich: ['radkreuz', 'reichsapfel', 'erde_element'],
    such: ['planet', 'globus'],
    wiki: 'Erde',
    wikidata: 'Q2',
    bild: Symbolbild(
      'The Blue Marble (remastered).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cb/The_Blue_Marble_%28remastered%29.jpg/500px-The_Blue_Marble_%28remastered%29.jpg',
      urheber:
          'NASA/Apollo 17 crew; taken by either Harrison Schmitt or Ron Evans',
      lizenz: 'Public domain',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'mars',
    name: 'Mars',
    weitere: ['Marszeichen', 'Männlich'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechische Planetenzeichen der Spätantike',
    zeichen: '♂',
    asset: 'assets/images/icons3d/planet_mars.webp',
    bedeutung:
        'In der Astrologie steht Mars für Tatkraft und Streit. Seit Carl '
        'von Linné bezeichnet das Zeichen in der Biologie das Männliche.',
    heute: 'Zeichen für Männer.',
    wo: 'In Horoskopen, an Türen und in der Biologie',
    erzaehlt: 'Meist heißt es, das Zeichen zeige Schild und Speer des '
        'Kriegsgottes.',
    bekannt: 'Wie bei der Venus gehen Forscher eher von einer alten Abkürzung '
        'des Namens aus.',
    aehnlich: ['venus', 'eisen_mars'],
    such: ['planet', 'mann', 'krieg'],
    wiki: 'Mars (Planet)',
    wikidata: 'Q111',
    bild: Symbolbild(
      'Mars - August 30 2021 - Flickr - Kevin M. Gill.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0c/Mars_-_August_30_2021_-_Flickr_-_Kevin_M._Gill.png/500px-Mars_-_August_30_2021_-_Flickr_-_Kevin_M._Gill.png',
      urheber: 'Kevin Gill from Los Angeles, CA, United States',
      lizenz: 'CC BY 2.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'jupiter',
    name: 'Jupiter',
    weitere: ['Jupiterzeichen'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechische Planetenzeichen der Spätantike',
    zeichen: '♃',
    asset: 'assets/images/icons3d/planet_jupiter.webp',
    bedeutung:
        'In der Astrologie steht Jupiter für Wachstum, Glück und Weite. Das '
        'Zeichen gilt als Z mit Strich, der Anfangsbuchstabe von Zeus.',
    heute: 'In Astronomie und Astrologie.',
    wo: 'In Horoskopen und Sternkarten',
    erzaehlt: 'Das Rezeptzeichen der Ärzte soll vom Jupiterzeichen stammen.',
    bekannt: 'Das Rezeptzeichen ist eine Abkürzung des lateinischen „recipe“, '
        'also „nimm“.',
    aehnlich: ['saturn', 'blitz'],
    such: ['planet', 'zeus', 'glück'],
    wiki: 'Jupiter (Planet)',
    wikidata: 'Q319',
    bild: Symbolbild(
      'Jupiter OPAL 2024 (cropped).png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bb/Jupiter_OPAL_2024_%28cropped%29.png/500px-Jupiter_OPAL_2024_%28cropped%29.png',
      urheber: 'NASA/STSCI (S.T.A.R.S)',
      lizenz: 'Public domain',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'saturn',
    name: 'Saturn',
    weitere: ['Saturnzeichen'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechische Planetenzeichen der Spätantike',
    zeichen: '♄',
    asset: 'assets/images/icons3d/saturn.webp',
    bedeutung: 'In der Astrologie steht Saturn für Grenzen, Zeit und Prüfung. '
        'Später las man das Zeichen als Sichel des Gottes.',
    heute: 'In Astronomie und Astrologie.',
    wo: 'In Horoskopen und Sternkarten',
    erzaehlt:
        'Im Internet wird ein geheimer „Saturnkult“ mit schwarzen Würfeln '
        'behauptet.',
    bekannt: 'Das Sechseck am Nordpol des Saturn ist eine echte Wolkenform, '
        'entdeckt auf Bildern der Voyager-Sonden. Einen Beleg für einen '
        'weltweiten Kult gibt es nicht.',
    aehnlich: ['blei_saturn', 'schwarzer_wuerfel', 'sense'],
    such: ['planet', 'zeit', 'sichel'],
    wiki: 'Saturn (Planet)',
    wikidata: 'Q193',
    bild: Symbolbild(
      'Saturn from Cassini Orbiter (2004-10-06).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e3/Saturn_from_Cassini_Orbiter_%282004-10-06%29.jpg/500px-Saturn_from_Cassini_Orbiter_%282004-10-06%29.jpg',
      urheber: 'NASA/JPL/Space Science Institute',
      lizenz: 'Public domain',
      zeigt: 'Aufnahme der Raumsonde Cassini, 2004',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'uranus',
    name: 'Uranus',
    weitere: ['Uranuszeichen'],
    gruppe: 'planeten',
    kultur: SymbolKultur.europa,
    herkunft: 'Zeichen nach der Entdeckung 1781',
    zeichen: '♅',
    asset: 'assets/images/icons3d/planet_uranus.webp',
    bedeutung:
        'Wilhelm Herschel entdeckte den Planeten 1781. Ein Zeichen enthält '
        'das H seines Namens, ein zweites verbindet Sonne und Marszeichen. '
        'In der Astrologie steht Uranus für Umbruch.',
    heute: 'In Astronomie und Astrologie.',
    wo: 'In Horoskopen und Sternkarten',
    aehnlich: ['neptun', 'pluto'],
    such: ['planet', 'herschel', 'umbruch'],
    wiki: 'Uranus (Planet)',
    wikidata: 'Q324',
    bild: Symbolbild(
      'Uranus Voyager2 color calibrated.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/69/Uranus_Voyager2_color_calibrated.png/500px-Uranus_Voyager2_color_calibrated.png',
      urheber: 'Ardenau4',
      lizenz: 'CC0',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'neptun',
    name: 'Neptun',
    weitere: ['Neptunzeichen'],
    gruppe: 'planeten',
    kultur: SymbolKultur.europa,
    herkunft: 'Zeichen nach der Entdeckung 1846',
    zeichen: '♆',
    asset: 'assets/images/icons3d/planet_neptune.webp',
    bedeutung:
        'Das Zeichen ist der Dreizack des Meeresgottes. In der Astrologie '
        'steht Neptun für Traum, Sehnsucht und Täuschung.',
    heute: 'In Astronomie und Astrologie.',
    wo: 'In Horoskopen und Sternkarten',
    aehnlich: ['dreizack', 'uranus'],
    such: ['planet', 'meer', 'traum'],
    wiki: 'Neptun (Planet)',
    wikidata: 'Q332',
    bild: Symbolbild(
      'Neptune Voyager2 color calibrated.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b9/Neptune_Voyager2_color_calibrated.png/500px-Neptune_Voyager2_color_calibrated.png',
      urheber: 'NASA / Voyager 2 / PDS / OPUS / Ardenau4',
      lizenz: 'CC0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'pluto',
    name: 'Pluto',
    weitere: ['Plutozeichen'],
    gruppe: 'planeten',
    kultur: SymbolKultur.europa,
    herkunft: 'Zeichen nach der Entdeckung 1930',
    zeichen: '♇',
    bedeutung:
        'P und L bilden das Zeichen: die ersten Buchstaben von Pluto und '
        'zugleich die Initialen von Percival Lowell, der nach dem '
        'Himmelskörper suchen ließ.',
    heute: 'In der Astrologie steht Pluto für Wandlung.',
    wo: 'In Horoskopen',
    bekannt: 'Seit 2006 führt die Internationale Astronomische Union Pluto als '
        'Zwergplaneten.',
    aehnlich: ['neptun', 'uranus'],
    such: ['planet', 'zwergplanet', 'lowell'],
    wiki: 'Pluto',
    wikidata: 'Q339',
    bild: Symbolbild(
      'Pluto in True Color - High-Res.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ef/Pluto_in_True_Color_-_High-Res.jpg/500px-Pluto_in_True_Color_-_High-Res.jpg',
      urheber:
          'NASA/Johns Hopkins University Applied Physics Laboratory/Southwest Research Inst',
      lizenz: 'Public domain',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'widder',
    name: 'Widder',
    weitere: ['Aries'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft: 'Babylonischer und griechischer Tierkreis',
    zeichen: '♈',
    asset: 'assets/images/icons3d/zodiac_aries.webp',
    bedeutung: 'Das Zeichen zeigt die Hörner des Widders. Es steht am '
        'Frühlingsanfang und gilt als Bild für Anfang und Mut.',
    heute: 'In Horoskopen, Geburtszeit etwa 21. März bis 20. April.',
    wo: 'In Zeitschriften und auf Schmuck',
    bekannt:
        'Durch das Wandern der Erdachse steht die Sonne am Frühlingsanfang '
        'heute im Sternbild Fische, nicht mehr im Widder. Westliche '
        'Horoskope rechnen mit den alten Abschnitten.',
    aehnlich: ['stier', 'waage', 'feuer_element'],
    such: ['sternzeichen', 'tierkreis', 'horoskop'],
    wiki: 'Widder (Tierkreiszeichen)',
    wikidata: 'Q32067',
    bild: Symbolbild(
      'Sebald Beham, Mars, NGA 4281.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b1/Sebald_Beham%2C_Mars%2C_NGA_4281.jpg/500px-Sebald_Beham%2C_Mars%2C_NGA_4281.jpg',
      urheber: 'Sebald Beham',
      lizenz: 'CC0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'stier',
    name: 'Stier',
    weitere: ['Taurus'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft: 'Babylonischer und griechischer Tierkreis',
    zeichen: '♉',
    asset: 'assets/images/icons3d/zodiac_taurus.webp',
    bedeutung: 'Kreis und Hörner zeigen einen Stierkopf. Das Zeichen steht für '
        'Ausdauer, Besitz und Sinnlichkeit.',
    heute: 'In Horoskopen, etwa 21. April bis 20. Mai.',
    wo: 'In Zeitschriften und auf Schmuck',
    aehnlich: ['widder', 'skorpion', 'stier_tier'],
    such: ['sternzeichen', 'tierkreis', 'horoskop'],
    wiki: 'Stier (Tierkreiszeichen)',
    wikidata: 'Q164016',
    bild: Symbolbild(
      'Sebald Beham, Venus, NGA 4283.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f8/Sebald_Beham%2C_Venus%2C_NGA_4283.jpg/500px-Sebald_Beham%2C_Venus%2C_NGA_4283.jpg',
      urheber: 'Sebald Beham',
      lizenz: 'CC0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zwillinge',
    name: 'Zwillinge',
    weitere: ['Gemini'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft: 'Babylonischer und griechischer Tierkreis',
    zeichen: '♊',
    asset: 'assets/images/icons3d/zodiac_gemini.webp',
    bedeutung: 'Zwei Striche mit Querbalken stehen für Kastor und Pollux. Das '
        'Zeichen gilt als Bild für Neugier und Gespräch.',
    heute: 'In Horoskopen, etwa 21. Mai bis 21. Juni.',
    wo: 'In Zeitschriften und auf Schmuck',
    aehnlich: ['schuetze', 'luft_element', 'merkur'],
    such: ['sternzeichen', 'tierkreis', 'horoskop'],
    wiki: 'Zwillinge (Tierkreiszeichen)',
    wikidata: 'Q129214',
    bild: Symbolbild(
      'Gemini2.jpg',
      klein: 'https://upload.wikimedia.org/wikipedia/commons/b/be/Gemini2.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'krebs',
    name: 'Krebs',
    weitere: ['Cancer'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft: 'Babylonischer und griechischer Tierkreis',
    zeichen: '♋',
    asset: 'assets/images/icons3d/zodiac_cancer.webp',
    bedeutung: 'Zwei gegenläufige Bögen werden als Krebsscheren gelesen. Das '
        'Zeichen steht für Schutz, Familie und Gefühl.',
    heute: 'In Horoskopen, etwa 22. Juni bis 22. Juli.',
    wo: 'In Zeitschriften und auf Schmuck',
    bekannt: 'Der „Wendekreis des Krebses“ trägt seinen Namen, weil die Sonne '
        'dort früher zur Sommersonnenwende im Krebs stand.',
    aehnlich: ['steinbock', 'wasser_element', 'mond'],
    such: ['sternzeichen', 'tierkreis', 'horoskop'],
    wiki: 'Krebs (Tierkreiszeichen)',
    wikidata: 'Q161701',
    bild: Symbolbild(
      'Diana (Luna) met sterrenbeeld Kreeft Lvna (titel op object) Zeven planeten en sterrenbeelden (serietitel), RP-P-OB-10.833.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/98/Diana_%28Luna%29_met_sterrenbeeld_Kreeft_Lvna_%28titel_op_object%29_Zeven_planeten_en_sterrenbeelden_%28serietitel%29%2C_RP-P-OB-10.833.jpg/500px-Diana_%28Luna%29_met_sterrenbeeld_Kreeft_Lvna_%28titel_op_object%29_Zeven_planeten_en_sterrenbeelden_%28serietitel%29%2C_RP-P-OB-10.833.jpg',
      urheber: 'Rijksmuseum',
      lizenz: 'CC0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'loewe_zeichen',
    name: 'Löwe (Sternzeichen)',
    weitere: ['Leo'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft: 'Babylonischer und griechischer Tierkreis',
    zeichen: '♌',
    asset: 'assets/images/icons3d/zodiac_leo.webp',
    bedeutung: 'Das Zeichen zeigt Mähne oder Schwanz des Löwen. Es steht für '
        'Stolz, Wärme und Ausstrahlung.',
    heute: 'In Horoskopen, etwa 23. Juli bis 23. August.',
    wo: 'In Zeitschriften und auf Schmuck',
    aehnlich: ['wassermann', 'loewe', 'sonne'],
    such: ['sternzeichen', 'tierkreis', 'horoskop'],
    wiki: 'Löwe (Tierkreiszeichen)',
    wikidata: 'Q159816',
    bild: Symbolbild(
      'Apollo (Sol) met sterrenbeeld Leeuw Sol (titel op object) Zeven planeten en sterrenbeelden (serietitel), RP-P-H-H-1037.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c5/Apollo_%28Sol%29_met_sterrenbeeld_Leeuw_Sol_%28titel_op_object%29_Zeven_planeten_en_sterrenbeelden_%28serietitel%29%2C_RP-P-H-H-1037.jpg/500px-Apollo_%28Sol%29_met_sterrenbeeld_Leeuw_Sol_%28titel_op_object%29_Zeven_planeten_en_sterrenbeelden_%28serietitel%29%2C_RP-P-H-H-1037.jpg',
      urheber: 'Rijksmuseum',
      lizenz: 'CC0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'jungfrau',
    name: 'Jungfrau',
    weitere: ['Virgo'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft: 'Babylonischer und griechischer Tierkreis',
    zeichen: '♍',
    asset: 'assets/images/icons3d/zodiac_virgo.webp',
    bedeutung:
        'Das Sternbild zeigt eine Frau mit Kornähre. Das Zeichen steht für '
        'Ernte, Sorgfalt und Ordnung.',
    heute: 'In Horoskopen, etwa 24. August bis 23. September.',
    wo: 'In Zeitschriften und auf Schmuck',
    aehnlich: ['fische', 'erde_element'],
    such: ['sternzeichen', 'tierkreis', 'horoskop'],
    wiki: 'Jungfrau (Tierkreiszeichen)',
    wikidata: 'Q134061',
    bild: Symbolbild(
      'Virgo2.jpg',
      klein: 'https://upload.wikimedia.org/wikipedia/commons/f/f8/Virgo2.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'waage',
    name: 'Waage',
    weitere: ['Libra'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft: 'Babylonischer und römischer Tierkreis',
    zeichen: '♎',
    asset: 'assets/images/icons3d/zodiac_libra.webp',
    bedeutung: 'Die Waage ist das einzige Zeichen ohne Lebewesen. Sie steht am '
        'Herbstanfang, wenn Tag und Nacht gleich lang sind, und gilt als '
        'Bild für Ausgleich.',
    heute: 'In Horoskopen, etwa 24. September bis 23. Oktober.',
    wo: 'In Zeitschriften und auf Schmuck',
    aehnlich: ['widder', 'waage_gerechtigkeit'],
    such: ['sternzeichen', 'tierkreis', 'horoskop'],
    wiki: 'Waage (Tierkreiszeichen)',
    wikidata: 'Q134394',
    bild: Symbolbild(
      'Fotothek df tg 0004434 Astrologie ^ Sternzeichen ^ Kalender.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8c/Fotothek_df_tg_0004434_Astrologie_%5E_Sternzeichen_%5E_Kalender.jpg/500px-Fotothek_df_tg_0004434_Astrologie_%5E_Sternzeichen_%5E_Kalender.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'skorpion',
    name: 'Skorpion',
    weitere: ['Scorpio'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft: 'Babylonischer und griechischer Tierkreis',
    zeichen: '♏',
    asset: 'assets/images/icons3d/zodiac_scorpio.webp',
    bedeutung:
        'Ein M mit Stachel zeigt das Tier. Das Zeichen steht für Tiefe, Tod '
        'und Neubeginn.',
    heute: 'In Horoskopen, etwa 24. Oktober bis 22. November.',
    wo: 'In Zeitschriften und auf Schmuck',
    aehnlich: ['stier', 'pluto', 'skorpion_tier'],
    such: ['sternzeichen', 'tierkreis', 'horoskop'],
    wiki: 'Skorpion (Tierkreiszeichen)',
    wikidata: 'Q134398',
    bild: Symbolbild(
      'Scorpio2.jpg',
      klein: 'https://upload.wikimedia.org/wikipedia/commons/5/57/Scorpio2.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'schuetze',
    name: 'Schütze',
    weitere: ['Sagittarius'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft: 'Babylonischer und griechischer Tierkreis',
    zeichen: '♐',
    asset: 'assets/images/icons3d/zodiac_sagittarius.webp',
    bedeutung:
        'Der Pfeil gehört einem Kentauren mit Bogen. Das Zeichen steht für '
        'Ziele, Reisen und Weite.',
    heute: 'In Horoskopen, etwa 23. November bis 21. Dezember.',
    wo: 'In Zeitschriften und auf Schmuck',
    erzaehlt: 'Zwischen Skorpion und Schütze soll ein 13. Sternzeichen '
        'verschwiegen werden.',
    bekannt: 'Die Sonne zieht tatsächlich durch das Sternbild Schlangenträger. '
        'Der Tierkreis der Astrologie besteht aber aus zwölf gleich großen '
        'Abschnitten und nicht aus den Sternbildern.',
    aehnlich: ['zwillinge', 'jupiter', 'feuer_element'],
    such: ['sternzeichen', 'tierkreis', 'schlangenträger'],
    wiki: 'Schütze (Tierkreiszeichen)',
    wikidata: 'Q2194186',
    bild: Symbolbild(
      'Fotothek df tg 0004436 Astrologie ^ Sternzeichen ^ Kalender.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/75/Fotothek_df_tg_0004436_Astrologie_%5E_Sternzeichen_%5E_Kalender.jpg/500px-Fotothek_df_tg_0004436_Astrologie_%5E_Sternzeichen_%5E_Kalender.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'steinbock',
    name: 'Steinbock',
    weitere: ['Capricornus'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft: 'Babylonischer und griechischer Tierkreis',
    zeichen: '♑',
    asset: 'assets/images/icons3d/zodiac_capricorn.webp',
    bedeutung:
        'Das Wesen ist halb Ziege, halb Fisch und stammt aus Babylonien. Es '
        'steht für Ausdauer, Pflicht und langen Atem.',
    heute: 'In Horoskopen, etwa 22. Dezember bis 20. Januar.',
    wo: 'In Zeitschriften und auf Schmuck',
    aehnlich: ['krebs', 'saturn'],
    such: ['sternzeichen', 'tierkreis', 'horoskop'],
    wiki: 'Steinbock (Tierkreiszeichen)',
    wikidata: 'Q164272',
    bild: Symbolbild(
      'Miscellanea Astronomica - Mermen and Capricorn BldK.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/21/Miscellanea_Astronomica_-_Mermen_and_Capricorn_BldK.jpg/500px-Miscellanea_Astronomica_-_Mermen_and_Capricorn_BldK.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'wassermann',
    name: 'Wassermann',
    weitere: ['Aquarius'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft: 'Babylonischer und griechischer Tierkreis',
    zeichen: '♒',
    asset: 'assets/images/icons3d/zodiac_aquarius.webp',
    bedeutung:
        'Zwei Wellen zeigen das Wasser, das der Mann ausgießt. Das Zeichen '
        'steht für Freiheit und Gemeinsinn und zählt trotz der Wellen zu '
        'den Luftzeichen.',
    heute: 'In Horoskopen, etwa 21. Januar bis 19. Februar.',
    wo: 'In Zeitschriften und auf Schmuck',
    erzaehlt: 'Das „Wassermannzeitalter“ soll eine neue Zeit des Friedens '
        'bringen.',
    bekannt: 'Der Gedanke stützt sich auf die Wanderung des Frühlingspunkts. '
        'Wann das Zeitalter beginnen soll, geben verschiedene Autoren sehr '
        'unterschiedlich an.',
    aehnlich: ['loewe_zeichen', 'uranus', 'luft_element'],
    such: ['sternzeichen', 'tierkreis', 'new age'],
    wiki: 'Wassermann (Tierkreiszeichen)',
    wikidata: 'Q162119',
    bild: Symbolbild(
      'Aquarius2.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/c/c8/Aquarius2.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'fische',
    name: 'Fische',
    weitere: ['Pisces'],
    gruppe: 'planeten',
    kultur: SymbolKultur.antike,
    herkunft: 'Babylonischer und griechischer Tierkreis',
    zeichen: '♓',
    asset: 'assets/images/icons3d/zodiac_pisces.webp',
    bedeutung:
        'Zwei Fische schwimmen in verschiedene Richtungen und sind durch '
        'ein Band verbunden. Das Zeichen steht für Mitgefühl und Traum.',
    heute: 'In Horoskopen, etwa 20. Februar bis 20. März.',
    wo: 'In Zeitschriften und auf Schmuck',
    aehnlich: ['jungfrau', 'neptun', 'ichthys'],
    such: ['sternzeichen', 'tierkreis', 'horoskop'],
    wiki: 'Fische (Tierkreiszeichen)',
    wikidata: 'Q1254190',
    bild: Symbolbild(
      'Pisces2.jpg',
      klein: 'https://upload.wikimedia.org/wikipedia/commons/b/bf/Pisces2.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'mondknoten',
    name: 'Mondknoten',
    weitere: ['Drachenkopf und Drachenschwanz'],
    gruppe: 'planeten',
    kultur: SymbolKultur.indien,
    herkunft: 'Indische, persische und mittelalterliche Sternkunde',
    zeichen: '☊',
    bedeutung: 'Die Knoten sind die zwei Punkte, an denen die Mondbahn die '
        'Sonnenbahn schneidet. In der Astrologie stehen sie für Herkunft '
        'und Richtung.',
    heute: 'In Horoskopen, vor allem in Indien als Rahu und Ketu.',
    wo: 'In Horoskopen und Finsternistafeln',
    erzaehlt: 'In vielen Kulturen hieß es, ein Drache verschlinge bei einer '
        'Finsternis die Sonne.',
    bekannt:
        'Finsternisse entstehen nur, wenn Voll- oder Neumond nahe an einem '
        'Knoten steht. Daher kommt der Name „drakonitischer Monat“.',
    aehnlich: ['mond', 'sonne', 'drache'],
    such: ['finsternis', 'rahu', 'ketu'],
    wiki: 'Mondknoten',
    wikidata: 'Q937943',
    bild: Symbolbild(
      'Les 9 devas.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/df/Les_9_devas.jpg/500px-Les_9_devas.jpg',
      urheber: 'Ddalbiez',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Sandsteinrelief der neun indischen Himmelsgötter, Kambodscha, um '
          '1000. Auch die beiden Mondknoten gehören zu ihnen',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'schwarzer_mond',
    name: 'Schwarzer Mond Lilith',
    weitere: ['Lilith'],
    gruppe: 'planeten',
    kultur: SymbolKultur.europa,
    herkunft: 'Astrologie des 20. Jahrhunderts',
    asset: 'assets/images/icons3d/moon_new.webp',
    bedeutung:
        'Gemeint ist meist der erdfernste Punkt der Mondbahn. Er steht in '
        'der Astrologie für das Verdrängte und für Eigenständigkeit.',
    heute: 'In neueren Horoskopen.',
    wo: 'In Horoskopen',
    bekannt: 'Der Punkt ist berechnet und kein Himmelskörper. Der Name stammt '
        'von Lilith aus der jüdischen Überlieferung.',
    aehnlich: ['mond', 'mondknoten'],
    such: ['lilith', 'apogäum'],
    wiki: 'Lilith',
    wikidata: 'Q180627',
    bild: Symbolbild(
      'Supermoon comparison.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/c/ca/Supermoon_comparison.jpg',
      urheber: 'Marcoaliaslama',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Links der Vollmond in gewöhnlicher Entfernung, rechts in Erdnähe',
      foto: true,
    ),
  ),
];
