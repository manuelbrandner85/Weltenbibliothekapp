// Symbol-Lexikon, Gruppe „Judentum und Kabbala“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleJudentum = <Symbolzeichen>[
  Symbolzeichen(
    id: 'davidstern',
    name: 'Davidstern',
    weitere: ['Magen David'],
    gruppe: 'judentum',
    kultur: SymbolKultur.judentum,
    herkunft:
        'Verzierung seit der Antike, Zeichen der Prager Gemeinde seit dem '
        '14. Jahrhundert',
    zeichen: '✡',
    asset: 'assets/images/icons3d/hexagram.webp',
    bedeutung:
        'Der sechszackige Stern heißt auf Hebräisch „Schild Davids“. Seit '
        'dem 19. Jahrhundert ist er das allgemeine Zeichen des Judentums.',
    heute: 'Auf der Flagge Israels, in Synagogen und als Schmuck.',
    wo: 'Auf Synagogen, Grabsteinen und Flaggen',
    bekannt: 'Die Nationalsozialisten zwangen Juden, einen gelben Stern zu '
        'tragen. König David selbst wird mit dem Zeichen erst im '
        'Mittelalter verbunden.',
    aehnlich: ['hexagramm', 'menora', 'salomonsiegel'],
    such: ['israel', 'stern', 'hebräisch'],
    wiki: 'Davidstern',
    wikidata: 'Q161396',
    bild: Symbolbild(
      'Leningrad Codex Folio 474a.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a9/Leningrad_Codex_Folio_474a.jpg/500px-Leningrad_Codex_Folio_474a.jpg',
      urheber: 'Shmuel ben Ya\'akov',
      lizenz: 'Public domain',
      zeigt: 'Seite des Codex Leningradensis, einer hebräischen Bibel von 1008',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Star of David3.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bc/Star_of_David3.svg/500px-Star_of_David3.svg.png',
      urheber: 'Baba66',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'hexagramm',
    name: 'Hexagramm',
    weitere: ['Sechsstern'],
    gruppe: 'judentum',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Ornament in vielen Kulturen seit dem Altertum',
    zeichen: '✡',
    asset: 'assets/images/icons3d/hexagram.webp',
    bedeutung:
        'Zwei Dreiecke durchdringen sich. In der Alchemie stehen sie für '
        'Feuer und Wasser, in Indien für Shiva und Shakti. Allgemein gilt '
        'der Stern als Verbindung von Gegensätzen.',
    heute: 'In Religion, Kunst und Brauchtum.',
    wo: 'An Gasthäusern als Brauerstern, in Kirchen und Tempeln',
    erzaehlt: 'Der Satz „Wie oben, so unten“ soll durch das Hexagramm uralt '
        'überliefert sein.',
    bekannt: 'Der Satz steht in der Smaragdtafel, einem Text des frühen '
        'Mittelalters. Ein Hexagramm kommt darin nicht vor, beides wurde '
        'später verbunden.',
    aehnlich: [
      'davidstern',
      'feuer_element',
      'wasser_element',
      'brauerstern',
      'sri_yantra'
    ],
    such: ['stern', 'dreieck', 'gegensätze'],
    wiki: 'Hexagramm',
    wikidata: 'Q1164668',
    bild: Symbolbild(
      'Magen David carving 0963 (507865665).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/11/Magen_David_carving_0963_%28507865665%29.jpg/500px-Magen_David_carving_0963_%28507865665%29.jpg',
      urheber: 'James Emery from Douglasville, United States',
      lizenz: 'CC BY 2.0',
      zeigt: 'Steinrelief in Kafarnaum am See Genezareth',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Hexagram (Interlaced).svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b0/Hexagram_%28Interlaced%29.svg/500px-Hexagram_%28Interlaced%29.svg.png',
      urheber: 'Lanouq',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'menora',
    name: 'Menora',
    weitere: ['Siebenarmiger Leuchter'],
    gruppe: 'judentum',
    kultur: SymbolKultur.judentum,
    herkunft: 'Stiftshütte und Tempel in Jerusalem, 2. Buch Mose 25',
    zeichen: '🕎',
    asset: 'assets/images/icons3d/cab_menorah.webp',
    bedeutung:
        'Der siebenarmige Leuchter brannte im Tempel. Er steht für Licht, '
        'Schöpfung und das Volk Israel.',
    heute: 'Staatswappen Israels.',
    wo: 'Am Titusbogen in Rom',
    erzaehlt:
        'Die Römer sollen den Leuchter nach Rom gebracht haben, wo er noch '
        'heute im Vatikan versteckt sei.',
    bekannt: 'Der Titusbogen zeigt, wie er nach der Zerstörung Jerusalems im '
        'Jahr 70 fortgetragen wird. Seine Spur verliert sich nach dem 5. '
        'Jahrhundert. Der Leuchter zu Chanukka hat acht Arme und ein '
        'Dienstlicht.',
    aehnlich: ['davidstern', 'jachin_boas'],
    such: ['leuchter', 'tempel', 'israel'],
    wiki: 'Menora',
    wikidata: 'Q170476',
    bild: Symbolbild(
      'Menorah (Arc de Titus, Rome).jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/6/6c/Menorah_%28Arc_de_Titus%2C_Rome%29.jpg',
      urheber: 'Gunnar Bach Pedersen',
      lizenz: 'CC0',
      zeigt: 'Relief am Titusbogen in Rom',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'chai',
    name: 'Chai',
    weitere: ['Chaj'],
    gruppe: 'judentum',
    kultur: SymbolKultur.judentum,
    herkunft: 'Judentum, als Anhänger vor allem seit dem 20. Jahrhundert',
    zeichen: 'חי',
    bedeutung: 'Das hebräische Wort heißt „lebendig“. Seine Buchstaben haben '
        'zusammen den Zahlenwert 18, deshalb schenkt man gern Beträge, die '
        'durch 18 teilbar sind.',
    heute: 'Als Anhänger und Glückszeichen.',
    wo: 'Auf Schmuck',
    aehnlich: ['davidstern', 'ankh'],
    such: ['leben', 'achtzehn', 'hebräisch'],
    wikidata: 'Q15304537',
    bild: Symbolbild(
      'Silver necklace with a Chai Hamsa pendant, March 2024 15.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a2/Silver_necklace_with_a_Chai_Hamsa_pendant%2C_March_2024_15.jpg/500px-Silver_necklace_with_a_Chai_Hamsa_pendant%2C_March_2024_15.jpg',
      urheber: 'Chenspec',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Silberner Anhänger. Das blaue Wort in der Hand ist Chai',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Hebrew Chai Symbol.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6c/Hebrew_Chai_Symbol.svg/500px-Hebrew_Chai_Symbol.svg.png',
      urheber: 'AnonMoos',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'hamsa',
    name: 'Hamsa',
    weitere: ['Hand der Fatima', 'Hand der Mirjam'],
    gruppe: 'judentum',
    kultur: SymbolKultur.orient,
    herkunft: 'Naher Osten und Nordafrika',
    zeichen: '🪬',
    asset: 'assets/images/icons3d/cab_hamsa.webp',
    bedeutung:
        'Eine offene Hand, oft mit einem Auge, schützt vor dem bösen Blick. '
        'Das Wort bedeutet auf Arabisch „fünf“. Juden, Muslime und Christen '
        'der Region verwenden sie.',
    heute: 'Als Schmuck und Türschild.',
    wo: 'An Türen, Schmuck und Autos',
    bekannt: 'Im Islam bezieht sie sich auf Fatima, die Tochter Mohammeds, im '
        'Judentum auf Mirjam, die Schwester des Mose.',
    aehnlich: ['nazar', 'horusauge', 'schutz_hand'],
    such: ['hand', 'schutz', 'böser blick'],
    wiki: 'Hand der Fatima',
    wikidata: 'Q15268353',
    bild: Symbolbild(
      'Jüdisches Amulett.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/55/J%C3%BCdisches_Amulett.jpg/500px-J%C3%BCdisches_Amulett.jpg',
      urheber: 'LGLou',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Jüdisches Amulett mit Psalm 67, Jüdisches Museum der Schweiz',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'WPVA-khamsa.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cd/WPVA-khamsa.svg/500px-WPVA-khamsa.svg.png',
      urheber:
          'first version Fluff This W3C-unspecified vector image was created with Adobe Ill',
      lizenz: 'CC BY 3.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'lebensbaum_kabbala',
    name: 'Baum der Sephiroth',
    weitere: ['Kabbalistischer Lebensbaum'],
    gruppe: 'judentum',
    kultur: SymbolKultur.judentum,
    herkunft: 'Kabbala, Spanien und Provence, 12. und 13. Jahrhundert',
    bedeutung:
        'Zehn Kreise stehen für Eigenschaften, durch die Gott wirkt, von '
        'der Krone bis zum Reich. 22 Wege verbinden sie wie die hebräischen '
        'Buchstaben.',
    heute: 'In Kabbala, Esoterik und Tarotdeutung.',
    wo: 'In Handschriften und Büchern',
    bekannt:
        'Die feste Zuordnung zu Tarotkarten stammt von Okkultisten des 19. '
        'Jahrhunderts, nicht aus der jüdischen Überlieferung.',
    aehnlich: ['lebensbaum', 'davidstern', 'metatrons_wuerfel'],
    such: ['sephiroth', 'kabbala', 'tarot'],
    wiki: 'Sephiroth',
    wikidata: 'Q660267',
    bild: Symbolbild(
      'Tree of Life, Medieval.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/c/c3/Tree_of_Life%2C_Medieval.jpg',
      urheber: 'Paolo Riccio',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'lebensbaum',
    name: 'Lebensbaum',
    weitere: ['Baum des Lebens'],
    gruppe: 'judentum',
    kultur: SymbolKultur.orient,
    herkunft: 'Alter Orient, Bibel und viele andere Kulturen',
    zeichen: '🌳',
    asset: 'assets/images/icons3d/tree.webp',
    bedeutung:
        'Ein Baum verbindet Erde und Himmel und spendet Leben. In der Bibel '
        'steht er im Garten Eden, in Assyrien neben dem König.',
    heute: 'Auf Schmuck, Grabsteinen und Teppichen.',
    wo: 'In Reliefs, Kirchen und auf Schmuck',
    aehnlich: ['yggdrasil', 'lebensbaum_kabbala', 'akazie'],
    such: ['baum', 'paradies', 'leben'],
    wiki: 'Baum des Lebens',
    wikidata: 'Q1651237',
    bild: Symbolbild(
      'Assyrian winged genius before the sacred tree, relief from Nimrud, Vatican Museums.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ad/Assyrian_winged_genius_before_the_sacred_tree%2C_relief_from_Nimrud%2C_Vatican_Museums.jpg/500px-Assyrian_winged_genius_before_the_sacred_tree%2C_relief_from_Nimrud%2C_Vatican_Museums.jpg',
      urheber: 'Wilfredo Rodríguez (Wilfredor)',
      lizenz: 'CC0',
      zeigt: 'Assyrisches Relief aus Nimrud, 9. Jahrhundert v. Chr.',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'tetragramm',
    name: 'Tetragramm',
    weitere: ['JHWH'],
    gruppe: 'judentum',
    kultur: SymbolKultur.judentum,
    herkunft: 'Altes Israel, Mescha-Stele um 840 v. Chr.',
    zeichen: 'יהוה',
    bedeutung: 'Vier hebräische Buchstaben schreiben den Namen Gottes. Fromme '
        'Juden sprechen ihn nicht aus und lesen stattdessen „Adonai“, mein '
        'Herr.',
    heute: 'In Bibeln und Gebetbüchern.',
    wo: 'Auch in barocken Kirchen im Strahlenkranz',
    bekannt: '„Jehova“ entstand, als Christen die Konsonanten mit den Vokalen '
        'von „Adonai“ zusammenlasen.',
    aehnlich: ['auge_vorsehung', 'davidstern'],
    such: ['gott', 'name', 'hebräisch'],
    wiki: 'JHWH',
    wikidata: 'Q105173',
    bild: Symbolbild(
      'Tetragrammaton Georgskirche Obermieming.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a4/Tetragrammaton_Georgskirche_Obermieming.jpg/500px-Tetragrammaton_Georgskirche_Obermieming.jpg',
      urheber: 'Sorti du passé, Un savoir oublié',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Über dem Hochaltar der Georgskirche in Obermieming, Tirol',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'YHWH.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a8/YHWH.svg/500px-YHWH.svg.png',
      urheber: 'User:Mormegil',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'loewe_juda',
    name: 'Löwe von Juda',
    gruppe: 'judentum',
    kultur: SymbolKultur.judentum,
    herkunft: 'Bibel, 1. Buch Mose 49',
    zeichen: '🦁',
    asset: 'assets/images/icons3d/cab_lion.webp',
    bedeutung:
        'Jakob nennt seinen Sohn Juda einen jungen Löwen. Das Tier steht '
        'für den Stamm Juda, das Königtum Davids und im Christentum für '
        'Jesus.',
    heute: 'Wappen Jerusalems und Zeichen der Rastafari.',
    wo: 'In Synagogen und auf Reggae-Plakaten',
    bekannt: 'Äthiopiens Kaiser führten ihn bis 1974, weil sie sich auf Salomo '
        'beriefen.',
    aehnlich: ['loewe', 'davidstern'],
    such: ['jerusalem', 'äthiopien', 'rastafari'],
    wiki: 'Löwe Judas',
    wikidata: 'Q1365128',
    bild: Symbolbild(
      'Judský lev, Addis Abeba.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bb/Judsk%C3%BD_lev%2C_Addis_Abeba.jpg/500px-Judsk%C3%BD_lev%2C_Addis_Abeba.jpg',
      urheber: 'Ondřej Žváček',
      lizenz: 'CC BY 2.5',
      zeigt: 'Denkmal des Löwen von Juda in Addis Abeba, Äthiopien',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Lion of Judah emblem of the Ethiopian Empire.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/08/Lion_of_Judah_emblem_of_the_Ethiopian_Empire.svg/500px-Lion_of_Judah_emblem_of_the_Ethiopian_Empire.svg.png',
      urheber:
          'No machine-readable author provided. R-41 assumed (based on copyright claims).',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'schofar',
    name: 'Schofar',
    weitere: ['Widderhorn'],
    gruppe: 'judentum',
    kultur: SymbolKultur.judentum,
    herkunft: 'Altes Israel',
    zeichen: '📯',
    asset: 'assets/images/icons3d/cab_horn.webp',
    bedeutung: 'Das Horn ruft zu Neujahr und am Versöhnungstag zur Umkehr. Es '
        'erinnert an den Widder, den Abraham anstelle seines Sohnes '
        'opferte.',
    heute: 'Im jüdischen Gottesdienst.',
    wo: 'In Synagogen',
    erzaehlt:
        'Der Fall der Mauern von Jericho durch Hörner soll auf Schallwaffen '
        'hindeuten.',
    bekannt:
        'Grabungen fanden für die fragliche Zeit keine passende Stadtmauer. '
        'Der Text wird als Glaubenserzählung verstanden.',
    aehnlich: ['widder', 'menora'],
    such: ['horn', 'neujahr', 'jericho'],
    wiki: 'Schofar',
    wikidata: 'Q48298',
    bild: Symbolbild(
      'Shofar-16-Zachi-Evenor.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/76/Shofar-16-Zachi-Evenor.jpg/500px-Shofar-16-Zachi-Evenor.jpg',
      urheber: 'Zachi Evenor',
      lizenz: 'CC BY 2.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'golem_emet',
    name: 'Emet',
    weitere: ['Wort auf der Stirn des Golem'],
    gruppe: 'judentum',
    kultur: SymbolKultur.judentum,
    herkunft: 'Jüdische Sage, Mittelalter und Prag',
    zeichen: 'אמת',
    bedeutung:
        'Das hebräische Wort „emet“ heißt Wahrheit. In der Sage belebt es '
        'den Golem aus Lehm. Wischt man den ersten Buchstaben weg, bleibt '
        '„met“, tot.',
    heute: 'In Literatur, Film und Spielen.',
    wo: 'In Prager Sagen und Museen',
    erzaehlt:
        'Auf dem Dachboden der Prager Altneu-Synagoge soll der Golem noch '
        'liegen.',
    bekannt: 'Die Geschichte von Rabbi Löw und dem Golem wurde erst im 19. '
        'Jahrhundert aufgeschrieben.',
    aehnlich: ['tetragramm', 'lebensbaum_kabbala'],
    such: ['wahrheit', 'prag', 'lehm'],
    wiki: 'Golem',
    wikidata: 'Q215085',
    bild: Symbolbild(
      'Golem – Mikoláš Aleš (Staré pověsti české).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f1/Golem_%E2%80%93_Mikol%C3%A1%C5%A1_Ale%C5%A1_%28Star%C3%A9_pov%C4%9Bsti_%C4%8Desk%C3%A9%29.jpg/500px-Golem_%E2%80%93_Mikol%C3%A1%C5%A1_Ale%C5%A1_%28Star%C3%A9_pov%C4%9Bsti_%C4%8Desk%C3%A9%29.jpg',
      urheber: 'Mikoláš Aleš',
      lizenz: 'Public domain',
      zeigt: 'Zeichnung von Mikoláš Aleš',
      foto: true,
      gross: true,
    ),
  ),
];
