// Symbol-Lexikon, Gruppe „Islam und Persien“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleIslam = <Symbolzeichen>[
  Symbolzeichen(
    id: 'halbmond_stern',
    name: 'Halbmond und Stern',
    weitere: ['Hilal'],
    gruppe: 'islam',
    kultur: SymbolKultur.islam,
    herkunft: 'Antike Münzen, seit den Osmanen mit dem Islam verbunden',
    zeichen: '☪',
    asset: 'assets/images/icons3d/crescent_star.webp',
    bedeutung:
        'Sichel und Stern stehen heute für den Islam und viele muslimische '
        'Länder. Der neue Mond bestimmt die Monate des islamischen '
        'Kalenders.',
    heute: 'Auf Moscheen und Flaggen, etwa von Türkei, Tunesien und Pakistan.',
    wo: 'Auf Minaretten und als Roter Halbmond',
    erzaehlt: 'Es soll das Zeichen eines alten Mondgottes namens Allah sein.',
    bekannt: 'Das Zeichen gehörte schon zu Städten wie Byzantion und kam erst '
        'über die Osmanen zum Islam. Der Koran verbietet ausdrücklich, '
        'Sonne oder Mond anzubeten.',
    aehnlich: ['mond', 'rub_el_hizb', 'roter_halbmond'],
    such: ['islam', 'osmanen', 'flagge'],
    wiki: 'Hilal (Mondsichel)',
    wikidata: 'Q3592503',
    bild: Symbolbild(
      'Coin of the Sasanian king Kavadh II, minted at Ray in 628.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/32/Coin_of_the_Sasanian_king_Kavadh_II%2C_minted_at_Ray_in_628.jpg/500px-Coin_of_the_Sasanian_king_Kavadh_II%2C_minted_at_Ray_in_628.jpg',
      urheber: 'Classical Numismatic Group ; [1]',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Münze des persischen Königs Kavadh II., 628. Sichel und Stern '
          'stehen am Rand',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Star and Crescent.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/09/Star_and_Crescent.svg/500px-Star_and_Crescent.svg.png',
      urheber: 'Original uploader was Kbolino at en.wikipedia.org',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'rub_el_hizb',
    name: 'Rub al-Hizb',
    weitere: ['Achtstern'],
    gruppe: 'islam',
    kultur: SymbolKultur.islam,
    herkunft: 'Koranhandschriften',
    zeichen: '۞',
    bedeutung: 'Zwei übereinandergelegte Quadrate markieren im Koran die '
        'Abschnitte für die Lesung.',
    heute: 'In Wappen von Turkmenistan und Usbekistan.',
    wo: 'In Koranausgaben und Fliesenmustern',
    aehnlich: ['achtzackstern', 'halbmond_stern'],
    such: ['koran', 'quadrat', 'stern'],
    wiki: 'Rub al-hizb',
    wikidata: 'Q93863',
    bild: Symbolbild(
      'U+06DE.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ed/U%2B06DE.svg/500px-U%2B06DE.svg.png',
      urheber: 'Sarang',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'kaaba',
    name: 'Kaaba',
    gruppe: 'islam',
    kultur: SymbolKultur.islam,
    herkunft: 'Mekka, schon vor dem Islam Heiligtum',
    bedeutung:
        'Das würfelförmige Gebäude ist die Gebetsrichtung aller Muslime. Es '
        'steht für die Einheit im Glauben. Pilger umrunden es siebenmal.',
    heute: 'Ziel der Pilgerfahrt.',
    wo: 'In Mekka und auf Gebetsteppichen',
    erzaehlt: 'Der Würfel soll ein Zeichen des Saturn sein.',
    bekannt:
        'Der Name bedeutet „Würfel“. Islamische Quellen nennen Abraham als '
        'Erbauer, einen Bezug zum Saturn kennen sie nicht.',
    aehnlich: ['schwarzer_wuerfel', 'halbmond_stern'],
    such: ['mekka', 'gebet', 'pilger'],
    wiki: 'Kaaba',
    wikidata: 'Q29466',
    bild: Symbolbild(
      'The Ka\'ba, Great Mosque of Mecca, Saudi Arabia (4).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/89/The_Ka%27ba%2C_Great_Mosque_of_Mecca%2C_Saudi_Arabia_%284%29.jpg/500px-The_Ka%27ba%2C_Great_Mosque_of_Mecca%2C_Saudi_Arabia_%284%29.jpg',
      urheber: 'Richard Mortel',
      lizenz: 'CC BY 2.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zulfikar',
    name: 'Zulfikar',
    weitere: ['Schwert Alis'],
    gruppe: 'islam',
    kultur: SymbolKultur.islam,
    herkunft: 'Frühislamische Überlieferung',
    bedeutung:
        'Das Schwert mit gespaltener Klinge gehörte nach der Überlieferung '
        'Ali, dem Schwiegersohn Mohammeds. Es steht für Mut und '
        'Gerechtigkeit.',
    heute: 'Als Anhänger, vor allem bei Schiiten und Aleviten.',
    wo: 'Auf osmanischen Fahnen und Schmuck',
    aehnlich: ['schwert', 'halbmond_stern'],
    such: ['ali', 'schiiten', 'aleviten'],
    wiki: 'Dhū l-faqār',
    wikidata: 'Q1207785',
    bild: Symbolbild(
      'COLLECTIE TROPENMUSEUM Katoenen banier met Arabische kalligrafie TMnr 5663-1.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/50/COLLECTIE_TROPENMUSEUM_Katoenen_banier_met_Arabische_kalligrafie_TMnr_5663-1.jpg/500px-COLLECTIE_TROPENMUSEUM_Katoenen_banier_met_Arabische_kalligrafie_TMnr_5663-1.jpg',
      urheber: 'Tropenmuseum',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Banner aus Baumwolle mit dem Schwert, Wereldmuseum',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'schahada',
    name: 'Schahada',
    weitere: ['Islamisches Glaubensbekenntnis'],
    gruppe: 'islam',
    kultur: SymbolKultur.islam,
    herkunft: 'Frühislam, 7. Jahrhundert',
    bedeutung:
        'Der Satz lautet: Es gibt keinen Gott außer Gott, Mohammed ist der '
        'Gesandte Gottes. Schön geschrieben ist er selbst ein Bild.',
    heute: 'Auf der Flagge Saudi-Arabiens.',
    wo: 'In Moscheen und Schriftkunst',
    bekannt:
        'Die Terrorgruppe IS zeigte einen Teil des Bekenntnisses auf ihrer '
        'schwarzen Fahne. Diese Fahne ist in Deutschland verboten, das '
        'Bekenntnis selbst selbstverständlich nicht.',
    aehnlich: ['halbmond_stern', 'extrem_is'],
    such: ['glaube', 'schrift', 'kalligrafie'],
    wiki: 'Schahāda',
    wikidata: 'Q41831',
    bild: Symbolbild(
      'Quarter dinar of Abu’l-Husayn al-Mu’ayyad, AH 400.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f7/Quarter_dinar_of_Abu%E2%80%99l-Husayn_al-Mu%E2%80%99ayyad%2C_AH_400.jpg/500px-Quarter_dinar_of_Abu%E2%80%99l-Husayn_al-Mu%E2%80%99ayyad%2C_AH_400.jpg',
      urheber: 'CNG coins',
      lizenz: 'CC BY-SA 2.5',
      zeigt: 'Goldmünze aus dem Iran, 1009 oder 1010',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Shahadah-1.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7a/Shahadah-1.svg/500px-Shahadah-1.svg.png',
      urheber: 'Own work',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'faravahar',
    name: 'Faravahar',
    weitere: ['Fravahar'],
    gruppe: 'islam',
    kultur: SymbolKultur.orient,
    herkunft: 'Persien, Achämeniden, seit dem 6. Jahrhundert v. Chr.',
    bedeutung: 'Ein Mann wächst aus einer geflügelten Scheibe. Für Zoroastrier '
        'erinnert er an gute Gedanken, gute Worte und gute Taten.',
    heute: 'Zeichen der Zoroastrier und vieler Iraner.',
    wo: 'In Persepolis und als Anhänger',
    bekannt: 'Was die Perser selbst damit meinten, ist offen: den Gott Ahura '
        'Mazda, den Schutzgeist oder den Glanz des Königs. Vorbild war die '
        'geflügelte Sonne.',
    aehnlich: ['gefluegelte_sonne', 'feuer_element'],
    such: ['zarathustra', 'persien', 'iran'],
    wiki: 'Faravahar',
    wikidata: 'Q161942',
    bild: Symbolbild(
      'Faravahar relief.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/95/Faravahar_relief.jpg/500px-Faravahar_relief.jpg',
      urheber: 'Majid Taghipour',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Steinrelief im Iran',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Faravahar neu.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e5/Faravahar_neu.svg/500px-Faravahar_neu.svg.png',
      urheber: 'Furfur',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'loewe_sonne',
    name: 'Löwe und Sonne',
    gruppe: 'islam',
    kultur: SymbolKultur.orient,
    herkunft: 'Persien, seit dem 12. und 13. Jahrhundert',
    bedeutung: 'Ein Löwe mit Schwert trägt die Sonne auf dem Rücken. Das Bild '
        'stammt aus der Sternkunde: die Sonne im Löwen.',
    heute: 'Bis 1979 auf der Flagge Irans, heute bei Gegnern der Islamischen '
        'Republik.',
    wo: 'Auf alten Münzen und Fahnen',
    aehnlich: ['loewe', 'sonne'],
    such: ['iran', 'schah'],
    wikidata: 'Q3182327',
    bild: Symbolbild(
      'Coin of Mohammad Shah Qajar, minted in Tehran, dated 1842-1843.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/26/Coin_of_Mohammad_Shah_Qajar%2C_minted_in_Tehran%2C_dated_1842-1843.jpg/500px-Coin_of_Mohammad_Shah_Qajar%2C_minted_in_Tehran%2C_dated_1842-1843.jpg',
      urheber: 'American Numismatic Society',
      lizenz: 'CC0',
      zeigt: 'Goldmünze des Mohammad Schah aus Teheran, 1842 bis 1843',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Lion and Sun (Pahlavi Dynasty).svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f5/Lion_and_Sun_%28Pahlavi_Dynasty%29.svg/500px-Lion_and_Sun_%28Pahlavi_Dynasty%29.svg.png',
      urheber: 'Sodacan',
      lizenz: 'CC BY-SA 3.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'achtzackstern',
    name: 'Achtzackiger Stern',
    weitere: ['Stern der Ischtar'],
    gruppe: 'islam',
    kultur: SymbolKultur.orient,
    herkunft: 'Mesopotamien, 3. Jahrtausend v. Chr.',
    zeichen: '✴',
    bedeutung: 'Der Stern steht für die Göttin Inanna oder Ischtar und den '
        'Planeten Venus, der morgens und abends leuchtet.',
    heute: 'In Museen und im früheren Wappen des Irak.',
    wo: 'Auf Grenzsteinen und Siegeln',
    aehnlich: ['venus', 'rub_el_hizb'],
    such: ['babylon', 'ischtar', 'venus'],
    wiki: 'Ištar',
    wikidata: 'Q47553',
    bild: Symbolbild(
      'Kudurru Melishipak Louvre Sb23 Ishtar-star.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/a/aa/Kudurru_Melishipak_Louvre_Sb23_Ishtar-star.jpg',
      urheber: 'Unknown artist Unknown artist',
      lizenz: 'Public domain',
      zeigt: 'Kudurru des Königs Melischipak, Louvre',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'simurgh',
    name: 'Simurgh',
    gruppe: 'islam',
    kultur: SymbolKultur.orient,
    herkunft: 'Persische Mythologie',
    bedeutung:
        'Ein riesiger, weiser Vogel lebt auf dem Berg Alburz. Im Königsbuch '
        'des Firdausi zieht er den Helden Zal groß.',
    heute: 'In Kunst und Literatur Irans.',
    wo: 'Auf Seidenstoffen und Schalen',
    bekannt: 'In der Dichtung des Attar suchen dreißig Vögel ihren König und '
        'erkennen, dass sie selbst „si murgh“, dreißig Vögel, sind.',
    aehnlich: ['phoenix', 'garuda'],
    such: ['vogel', 'persien', 'weisheit'],
    wiki: 'Simorgh (Mythologie)',
    wikidata: 'Q548119',
    bild: Symbolbild(
      'Sassanid silver plate by Nickmard Khoey.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/41/Sassanid_silver_plate_by_Nickmard_Khoey.jpg/500px-Sassanid_silver_plate_by_Nickmard_Khoey.jpg',
      urheber: 'Nickmard Khoey',
      lizenz: 'CC BY-SA 2.0',
      zeigt: 'Vergoldeter Silberteller aus dem Reich der Sasaniden',
      foto: true,
      gross: true,
    ),
  ),
];
