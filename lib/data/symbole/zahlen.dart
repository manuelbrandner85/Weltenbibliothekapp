// Symbol-Lexikon, Gruppe „Zahlen“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleZahlen = <Symbolzeichen>[
  Symbolzeichen(
    id: 'null',
    name: 'Null',
    gruppe: 'zahlen',
    kultur: SymbolKultur.indien,
    herkunft: 'Babylon als Platzhalter, Indien als Zahl im 7. Jahrhundert',
    zeichen: '0',
    bedeutung:
        'Die Null steht für nichts und macht zugleich aus einer Eins eine '
        'Zehn. Brahmagupta gab 628 Regeln für das Rechnen mit ihr.',
    heute: 'In jeder Zahl, jedem Rechner.',
    wo: 'Im Binärcode und auf Thermometern',
    bekannt: 'Das Wort Ziffer kommt wie Null vom arabischen sifr, „leer“.',
    aehnlich: ['maya_zahlen', 'trigramme'],
    such: ['nichts', 'rechnen', 'indien'],
    wiki: 'Null',
    wikidata: 'Q204',
    bild: Symbolbild(
      '0121521 Chaturbhuj Temple, Gwalior Fort, Madhya Pradesh 37 (where is zero in this Hindu inscription).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9c/0121521_Chaturbhuj_Temple%2C_Gwalior_Fort%2C_Madhya_Pradesh_37_%28where_is_zero_in_this_Hindu_inscription%29.jpg/500px-0121521_Chaturbhuj_Temple%2C_Gwalior_Fort%2C_Madhya_Pradesh_37_%28where_is_zero_in_this_Hindu_inscription%29.jpg',
      urheber: 'Ms Sarah Welch',
      lizenz: 'CC0',
      zeigt: 'Inschrift im Chaturbhuj-Tempel von Gwalior, Indien. Der Kreis '
          'zeigt auf die Zahl 270',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zahl_3',
    name: 'Drei',
    weitere: ['Dreiheit'],
    gruppe: 'zahlen',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Viele Kulturen',
    zeichen: '3',
    asset: 'assets/images/icons3d/triquetra_up.webp',
    bedeutung:
        'Anfang, Mitte und Ende machen etwas vollständig. Viele Religionen '
        'kennen Dreiheiten, Märchen drei Wünsche und drei Prüfungen.',
    heute: 'In Religion, Märchen und Sprichwörtern.',
    wo: 'In der Dreifaltigkeit und im Trishula',
    aehnlich: ['triquetra', 'triskele', 'trishula'],
    such: ['dreifaltigkeit', 'märchen'],
    wiki: 'Drei',
    wikidata: 'Q201',
    bild: Symbolbild(
      'St Swithin\'s church stained glass uk - 893546.png',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/f/f6/St_Swithin%27s_church_stained_glass_uk_-_893546.png',
      urheber: 'Evelyn Simak, St Swithin\'s church',
      lizenz: 'CC BY-SA 2.5',
      zeigt: 'Glasfenster mit einem Zeichen der Dreifaltigkeit, England',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Maya 3.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/30/Maya_3.svg/500px-Maya_3.svg.png',
      urheber: 'Slomox',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zahl_4',
    name: 'Vier',
    gruppe: 'zahlen',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Europa und Ostasien',
    zeichen: '4',
    asset: 'assets/images/icons3d/square_sign.webp',
    bedeutung: 'Vier Himmelsrichtungen, Jahreszeiten und Elemente stehen für '
        'Ordnung und Erde. In Ostasien meidet man die Zahl.',
    heute: 'In Ordnungssystemen, in Asien als Unglückszahl.',
    wo: 'In Aufzügen in China ohne vierten Stock',
    bekannt: 'Auf Chinesisch, Japanisch und Koreanisch klingt die Vier ähnlich '
        'wie „Tod“.',
    aehnlich: ['medizinrad', 'zahl_8', 'zahl_13'],
    such: ['unglück', 'himmelsrichtung', 'china'],
    wiki: 'Vier',
    wikidata: 'Q202',
    bild: Symbolbild(
      'KellsFol027v4Evang.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c2/KellsFol027v4Evang.jpg/500px-KellsFol027v4Evang.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      zeigt: 'Die vier Evangelisten im Book of Kells',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zahl_5',
    name: 'Fünf',
    gruppe: 'zahlen',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Viele Kulturen',
    zeichen: '5',
    asset: 'assets/images/icons3d/pentagram.webp',
    bedeutung:
        'Fünf Finger und fünf Sinne machen die Zahl zum Bild des Menschen. '
        'Im Islam gibt es fünf Säulen, in China fünf Wandlungsphasen.',
    heute: 'In Religion und Zählweise.',
    wo: 'In Hamsa und Pentagramm',
    aehnlich: ['pentagramm', 'hamsa', 'fuenf_elemente'],
    such: ['hand', 'mensch', 'sinne'],
    wiki: 'Fünf',
    wikidata: 'Q203',
    bild: Symbolbild(
      'Vitruvian.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/17/Vitruvian.jpg/500px-Vitruvian.jpg',
      urheber: 'Leonardo da Vinci',
      lizenz: 'Public domain',
      zeigt: 'Leonardo da Vinci: Der vitruvianische Mensch',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'zahl_6',
    name: 'Sechs',
    gruppe: 'zahlen',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Mathematik und Bibel',
    zeichen: '6',
    asset: 'assets/images/icons3d/hexagram.webp',
    bedeutung: 'In sechs Tagen entstand nach der Bibel die Welt. Die Zahl ist '
        'gleich der Summe ihrer Teiler und heißt deshalb vollkommen.',
    heute: 'Auf Würfeln und in Honigwaben.',
    wo: 'In Waben und Schneeflocken',
    bekannt:
        'Bienenwaben sind sechseckig, weil so am wenigsten Wachs nötig ist.',
    aehnlich: ['hexagramm', 'biene', 'wuerfel_zahl'],
    such: ['vollkommen', 'schöpfung', 'wabe'],
    wiki: 'Sechs',
    wikidata: 'Q23488',
    bild: Symbolbild(
      'Snowflake macro photography 1.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d7/Snowflake_macro_photography_1.jpg/500px-Snowflake_macro_photography_1.jpg',
      urheber: 'Alexey Kljatov',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Schneekristall in starker Vergrößerung',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zahl_7',
    name: 'Sieben',
    gruppe: 'zahlen',
    kultur: SymbolKultur.orient,
    herkunft: 'Mesopotamien, sieben sichtbare Wandelsterne',
    zeichen: '7',
    asset: 'assets/images/icons3d/cab_calendar_dial.webp',
    bedeutung:
        'Sonne, Mond und fünf Planeten gaben den sieben Wochentagen ihre '
        'Namen. Die Zahl steht für Vollständigkeit und Glück.',
    heute: 'In Religion, Märchen und Glücksspiel.',
    wo: 'In der Woche, den sieben Weltwundern und der Menora',
    bekannt: 'Auch der Mond half: Seine Viertel dauern gut sieben Tage.',
    aehnlich: ['menora', 'zahl_12', 'zahl_8'],
    such: ['glück', 'woche', 'planeten'],
    wiki: 'Sieben',
    wikidata: 'Q23350',
    bild: Symbolbild(
      'Hieronymus Bosch- The Seven Deadly Sins and the Four Last Things.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/03/Hieronymus_Bosch-_The_Seven_Deadly_Sins_and_the_Four_Last_Things.JPG/500px-Hieronymus_Bosch-_The_Seven_Deadly_Sins_and_the_Four_Last_Things.JPG',
      urheber: 'Hieronymus Bosch or follower',
      lizenz: 'Public domain',
      zeigt: 'Hieronymus Bosch: Die sieben Todsünden',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zahl_8',
    name: 'Acht',
    gruppe: 'zahlen',
    kultur: SymbolKultur.weltweit,
    herkunft: 'China und Christentum',
    zeichen: '8',
    asset: 'assets/images/icons3d/infinity.webp',
    bedeutung:
        'In China klingt die Acht ähnlich wie „reich werden“ und ist die '
        'liebste Glückszahl. Im Christentum steht sie für Neuanfang, '
        'deshalb sind viele Taufbecken achteckig.',
    heute: 'Bei Telefonnummern, Hausnummern und Autokennzeichen in China.',
    wo: 'An Taufkirchen und in Asien',
    bekannt:
        'Die Olympischen Spiele in Peking begannen am 8.8.2008 um 8 Minuten '
        'nach 8.',
    aehnlich: ['lemniskate', 'dharmachakra', 'zahl_4'],
    such: ['glück', 'china', 'taufe'],
    wiki: 'Acht',
    wikidata: 'Q23355',
    bild: Symbolbild(
      'Castel del Monte - Andria.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/63/Castel_del_Monte_-_Andria.jpg/500px-Castel_del_Monte_-_Andria.jpg',
      urheber: 'ParisTaras',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Castel del Monte in Apulien, ein Bau mit acht Ecken',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zahl_9',
    name: 'Neun',
    gruppe: 'zahlen',
    kultur: SymbolKultur.weltweit,
    herkunft: 'China, Norden und Ägypten',
    zeichen: '9',
    asset: 'assets/images/icons3d/numbers.webp',
    bedeutung:
        'Die Neun ist die höchste einstellige Zahl. In China stand sie für '
        'den Kaiser, im Norden gibt es neun Welten.',
    heute: 'In Mythen und im Sprichwort von den neun Leben der Katze.',
    wo: 'In der Verbotenen Stadt',
    bekannt:
        'Nimmt man eine beliebige Zahl mal neun, ergibt die Quersumme immer '
        'wieder neun.',
    aehnlich: ['yggdrasil', 'drache_china', 'katze'],
    such: ['kaiser', 'welten'],
    wiki: 'Neun',
    wikidata: 'Q19108',
    bild: Symbolbild(
      'Muses sarcophagus Louvre MR880.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0c/Muses_sarcophagus_Louvre_MR880.jpg/500px-Muses_sarcophagus_Louvre_MR880.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      zeigt: 'Römischer Sarkophag mit den neun Musen, Louvre',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zahl_11',
    name: 'Elf',
    weitere: ['Narrenzahl'],
    gruppe: 'zahlen',
    kultur: SymbolKultur.europa,
    herkunft: 'Mittelalterliche Deutung, rheinischer Karneval',
    zeichen: '11',
    asset: 'assets/images/icons3d/cab_masks.webp',
    bedeutung:
        'Die Elf liegt zwischen den zehn Geboten und den zwölf Aposteln. '
        'Sie überschreitet das Maß und wurde zur Zahl der Narren.',
    heute: 'Am 11.11. um 11 Uhr 11 beginnt der Karneval.',
    wo: 'In Köln, Mainz und Düsseldorf',
    erzaehlt: 'Die Uhrzeit 11:11 soll eine Botschaft sein.',
    bekannt: 'Man schaut oft auf die Uhr und merkt sich nur die auffälligen '
        'Zeiten. Fachleute nennen das selektive Wahrnehmung.',
    aehnlich: ['zahl_12', 'pareidolie'],
    such: ['karneval', 'narren', 'uhrzeit'],
    wiki: 'Elf',
    wikidata: 'Q37136',
    bild: Symbolbild(
      'Międzyrzec-Podlaski-180927-house-number-Rymarska-11.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ea/Mi%C4%99dzyrzec-Podlaski-180927-house-number-Rymarska-11.jpg/500px-Mi%C4%99dzyrzec-Podlaski-180927-house-number-Rymarska-11.jpg',
      urheber: 'Grzegorz W. Tężycki',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Hausnummer in Międzyrzec Podlaski, Polen',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zahl_12',
    name: 'Zwölf',
    gruppe: 'zahlen',
    kultur: SymbolKultur.orient,
    herkunft: 'Mesopotamien',
    zeichen: '12',
    asset: 'assets/images/icons3d/cab_clock.webp',
    bedeutung:
        'Zwölf Monate, Stunden, Sternzeichen, Stämme Israels und Apostel: '
        'Die Zahl steht für ein volles Maß.',
    heute: 'Auf Uhren, in Dutzend und Kalender.',
    wo: 'Auf jedem Zifferblatt',
    bekannt: 'Zwölf lässt sich durch zwei, drei, vier und sechs teilen und war '
        'deshalb im Handel praktisch.',
    aehnlich: ['eu_sterne', 'zahl_13', 'widder'],
    such: ['uhr', 'apostel', 'monate'],
    wiki: 'Zwölf',
    wikidata: 'Q36977',
    bild: Symbolbild(
      'Prague Astronomical Clock Face.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b2/Prague_Astronomical_Clock_Face.jpg/500px-Prague_Astronomical_Clock_Face.jpg',
      urheber: 'Lloyd Tudor',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Astronomische Uhr in Prag',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zahl_13',
    name: 'Dreizehn',
    weitere: ['Unglückszahl'],
    gruppe: 'zahlen',
    kultur: SymbolKultur.europa,
    herkunft: 'Europa, verbreitet seit dem 17. und 18. Jahrhundert',
    zeichen: '13',
    asset: 'assets/images/icons3d/numbers.webp',
    bedeutung:
        'Die Dreizehn stört die runde Zwölf. Beim letzten Abendmahl saßen '
        'dreizehn am Tisch.',
    heute: 'In Hotels und Flugzeugen oft ausgelassen.',
    wo: 'Auf dem Siegel der USA für 13 Gründerstaaten',
    erzaehlt: 'Freitag, der 13., soll unglücklich sein, weil an diesem Tag die '
        'Templer verhaftet wurden.',
    bekannt:
        'Die Verhaftung war wirklich am Freitag, dem 13. Oktober 1307. Der '
        'Aberglaube vom Freitag, dem 13., ist aber erst seit dem 19. und '
        '20. Jahrhundert belegt. In Italien fürchtet man eher die 17.',
    aehnlich: ['pyramide_dollar', 'templerkreuz', 'zahl_12'],
    such: ['unglück', 'freitag', 'templer'],
    wiki: 'Dreizehn',
    wikidata: 'Q37141',
    bild: Symbolbild(
      'Elevator missing 13th floor.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ab/Elevator_missing_13th_floor.jpg/500px-Elevator_missing_13th_floor.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Aufzug ohne 13. Stockwerk',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zahl_17',
    name: 'Siebzehn',
    gruppe: 'zahlen',
    kultur: SymbolKultur.antike,
    herkunft: 'Italien',
    zeichen: '17',
    asset: 'assets/images/icons3d/numbers.webp',
    bedeutung:
        'Römisch XVII lässt sich zu VIXI umstellen: „Ich habe gelebt“, also '
        '„ich bin tot“. Deshalb gilt die 17 in Italien als Unglückszahl.',
    heute: 'In Italien fehlt sie oft als Sitzreihe.',
    wo: 'In italienischen Flugzeugen',
    aehnlich: ['zahl_13'],
    such: ['italien', 'unglück', 'rom'],
    wiki: 'Siebzehn',
    wikidata: 'Q40118',
    bild: Symbolbild(
      'Sign number 17 on Jerusalem Street.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0b/Sign_number_17_on_Jerusalem_Street.jpg/500px-Sign_number_17_on_Jerusalem_Street.jpg',
      urheber: 'Korenn',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Hausnummer in Jerusalem',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zahl_23',
    name: 'Dreiundzwanzig',
    weitere: ['Illuminaten-Zahl'],
    gruppe: 'zahlen',
    kultur: SymbolKultur.amerika,
    herkunft: 'Robert Anton Wilson, 1975',
    zeichen: '23',
    asset: 'assets/images/icons3d/numbers.webp',
    bedeutung: 'William S. Burroughs sammelte Zufälle mit der 23. Robert Anton '
        'Wilson machte sie in der Romanreihe „Illuminatus!“ berühmt.',
    heute: 'In Filmen, Musik und Witzen.',
    wo: 'Im Film „23“ über den Hacker Karl Koch',
    erzaehlt: 'Hinter der Zahl sollen die Illuminaten stecken.',
    bekannt:
        'Die Romane sind Satire. Wilson schrieb selbst, dass man jede Zahl '
        'überall findet, wenn man sie sucht.',
    aehnlich: ['illuminaten_eule', 'pareidolie', 'zahl_11'],
    such: ['illuminatus', 'zufall', 'hacker'],
    wiki: 'Dreiundzwanzig',
    wikidata: 'Q48240',
    bild: Symbolbild(
      '23 (house number) - Cappellmeister.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c9/23_%28house_number%29_-_Cappellmeister.jpg/500px-23_%28house_number%29_-_Cappellmeister.jpg',
      urheber: 'Andreas Cappell from Erlangen, Germany',
      lizenz: 'CC BY 2.0',
      zeigt: 'Hausnummer in Stein',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zahl_33',
    name: 'Dreiunddreißig',
    gruppe: 'zahlen',
    kultur: SymbolKultur.europa,
    herkunft: 'Christentum und Schottischer Ritus',
    zeichen: '33',
    asset: 'assets/images/icons3d/numbers.webp',
    bedeutung:
        'Jesus soll 33 Jahre alt geworden sein, Dantes Gesänge zählen je '
        '33. Im Schottischen Ritus ist der 33. Grad eine Ehrung.',
    heute: 'In Literatur und Logen.',
    wo: 'In der „Göttlichen Komödie“',
    erzaehlt: 'Im Netz heißt es, die Träger des 33. Grades bildeten eine '
        'geheime Weltregierung.',
    bekannt:
        'Der Schottische Ritus ist ein Zusatzangebot für Freimaurermeister. '
        'Der höchste Grad der Freimaurerei ist der dritte, der Meister. Den '
        '33. Grad verleiht ein Oberster Rat als Ehrung für langjährige '
        'Mitarbeit. Er gibt keine Befehlsgewalt über Logen.',
    aehnlich: ['doppeladler', 'zirkel_winkel'],
    such: ['grad', 'jesus', 'dante'],
    wiki: 'Grad (Freimaurerei)',
    wikidata: 'Q1764682',
    bild: Symbolbild(
      'Sign number 33 on Jerusalem Street.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e5/Sign_number_33_on_Jerusalem_Street.jpg/500px-Sign_number_33_on_Jerusalem_Street.jpg',
      urheber: 'Korenn',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Hausnummer in Jerusalem',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zahl_42',
    name: 'Zweiundvierzig',
    weitere: ['Antwort auf alles'],
    gruppe: 'zahlen',
    kultur: SymbolKultur.europa,
    herkunft: 'Douglas Adams, 1978',
    zeichen: '42',
    asset: 'assets/images/icons3d/cab_globe.webp',
    bedeutung:
        'In „Per Anhalter durch die Galaxis“ rechnet ein Computer Millionen '
        'Jahre und nennt als Antwort 42. Nur die Frage kennt niemand.',
    heute: 'Unter Programmierern und Fans.',
    wo: 'In Suchmaschinen und Witzen',
    erzaehlt: 'Es soll ein versteckter Code dahinterstehen.',
    bekannt:
        'Adams sagte, er habe einfach eine gewöhnliche kleine Zahl gewählt. '
        'Im ägyptischen Totengericht gibt es tatsächlich 42 Richter, das '
        'ist Zufall.',
    aehnlich: ['zahl_23', 'feder_maat'],
    such: ['adams', 'computer', 'humor'],
    wiki: '42 (Antwort)',
    wikidata: 'Q1879675',
    bild: Symbolbild(
      'Hausnummer 42.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/69/Hausnummer_42.JPG/500px-Hausnummer_42.JPG',
      urheber: '4028mdk09',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Hausnummer in Dudenhofen, Hessen',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zahl_666',
    name: 'Sechshundertsechsundsechzig',
    weitere: ['Zahl des Tieres'],
    gruppe: 'zahlen',
    kultur: SymbolKultur.christentum,
    herkunft: 'Offenbarung des Johannes 13, um 95 n. Chr.',
    zeichen: '666',
    asset: 'assets/images/icons3d/cab_devil_mask.webp',
    bedeutung: '„Die Zahl des Tieres“ steht im letzten Buch der Bibel. Viele '
        'Forscher lesen sie als Kaiser Nero, denn sein Name ergibt in '
        'hebräischen Zahlbuchstaben 666.',
    heute: 'In Filmen und im Metal.',
    wo: 'Im Buch der Offenbarung',
    erzaehlt: 'Sie soll in Strichcodes, Impfungen und Firmenzeichen stecken.',
    bekannt: 'Einige alte Handschriften nennen 616. Auch das passt zu einer '
        'anderen Schreibweise von Nero.',
    aehnlich: ['strichcode', 'procter_mond', 'chrome_browser'],
    such: ['teufel', 'nero', 'offenbarung'],
    wiki: 'Sechshundertsechsundsechzig',
    wikidata: 'Q666',
    bild: Symbolbild(
      'The Beast with Seven Heads and the Beast with Lamb\'s Horns MET DP816929.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e7/The_Beast_with_Seven_Heads_and_the_Beast_with_Lamb%27s_Horns_MET_DP816929.jpg/500px-The_Beast_with_Seven_Heads_and_the_Beast_with_Lamb%27s_Horns_MET_DP816929.jpg',
      urheber: 'Albrecht Dürer',
      lizenz: 'CC0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'zahl_108',
    name: 'Hundertacht',
    gruppe: 'zahlen',
    kultur: SymbolKultur.indien,
    herkunft: 'Hinduismus und Buddhismus',
    zeichen: '108',
    asset: 'assets/images/icons3d/mala.webp',
    bedeutung:
        'Gebetsketten haben 108 Perlen. Die Zahl gilt in Indien als heilig '
        'und vollständig.',
    heute: 'In Yoga und Andacht.',
    wo: 'In Japan schlägt die Tempelglocke zu Neujahr 108 Mal',
    erzaehlt: 'Der Abstand der Erde zur Sonne soll genau 108 Sonnendurchmesser '
        'betragen.',
    bekannt: 'Das stimmt ungefähr, der Wert schwankt im Jahr zwischen etwa 105 '
        'und 109. Dass die Zahl daher kommt, ist nicht überliefert.',
    aehnlich: ['om', 'mantra_mani', 'zahl_9'],
    such: ['perlen', 'yoga', 'gebet'],
    wiki: 'Mala (Gebetskette)',
    wikidata: 'Q1336519',
    bild: Symbolbild(
      'Japamala com sementes de rudraksha e quartzo rosa.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4f/Japamala_com_sementes_de_rudraksha_e_quartzo_rosa.jpg/500px-Japamala_com_sementes_de_rudraksha_e_quartzo_rosa.jpg',
      urheber: 'AAdas',
      lizenz: 'CC BY-SA 4.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'wuerfel_zahl',
    name: 'Würfel',
    gruppe: 'zahlen',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Alter Orient, über 4000 Jahre alt',
    bedeutung: 'Der Würfel steht für Zufall und Schicksal. Gegenüberliegende '
        'Seiten ergeben immer sieben.',
    heute: 'In Spielen und Redensarten.',
    wo: 'In Gräbern von Ur und auf Spieltischen',
    bekannt:
        '„Der Würfel ist gefallen“ soll Caesar 49 v. Chr. am Rubikon gesagt '
        'haben.',
    aehnlich: ['zahl_6', 'zahl_7', 'schwarzer_wuerfel'],
    such: ['zufall', 'caesar', 'spiel'],
    wiki: 'Spielwürfel',
    wikidata: 'Q45089',
    bild: Symbolbild(
      'Roman bone dice from Silchester.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/99/Roman_bone_dice_from_Silchester.jpg/500px-Roman_bone_dice_from_Silchester.jpg',
      urheber: 'BabelStone',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Römische Würfel aus Silchester',
      foto: true,
    ),
  ),
];
