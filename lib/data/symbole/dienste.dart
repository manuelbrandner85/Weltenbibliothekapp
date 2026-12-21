// Symbol-Lexikon, Gruppe „Geheimdienste und Militär“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleDienste = <Symbolzeichen>[
  Symbolzeichen(
    id: 'cia_siegel',
    name: 'Siegel der CIA',
    gruppe: 'dienste',
    kultur: SymbolKultur.amerika,
    herkunft: 'USA, 1950',
    bedeutung:
        'Der Adlerkopf steht für Wachsamkeit, der Schild für Verteidigung. '
        'Die 16 Strahlen der Kompassrose zeigen, dass Informationen von '
        'überall zusammenlaufen.',
    heute: 'Amtssiegel der CIA.',
    wo: 'In Langley im Boden der Eingangshalle',
    bekannt: 'Die Bedeutung erklärt die Behörde auf ihrer eigenen Seite.',
    aehnlich: ['kompassrose', 'adler', 'nsa_siegel'],
    such: ['geheimdienst', 'usa', 'langley'],
    wiki: 'Central Intelligence Agency',
    wikidata: 'Q37230',
    bild: Symbolbild(
      'CIA floor seal.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5a/CIA_floor_seal.png/500px-CIA_floor_seal.png',
      urheber: 'user:Duffman',
      lizenz: 'Public domain',
      zeigt: 'Bodenmosaik in der Eingangshalle der CIA',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Seal of the Central Intelligence Agency.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/25/Seal_of_the_Central_Intelligence_Agency.svg/500px-Seal_of_the_Central_Intelligence_Agency.svg.png',
      urheber: 'The Institute of Heraldry',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'nsa_siegel',
    name: 'Siegel der NSA',
    gruppe: 'dienste',
    kultur: SymbolKultur.amerika,
    herkunft: 'USA, 1965',
    bedeutung:
        'Ein Adler hält einen Schlüssel. Er steht für Schutz und für den '
        'Zugang zu verschlüsselten Nachrichten.',
    heute: 'Amtssiegel der NSA.',
    wo: 'In Fort Meade',
    bekannt: '2013 zeigte Edward Snowden, in welchem Umfang die Behörde Daten '
        'sammelte.',
    aehnlich: ['cia_siegel', 'schluessel', 'auge_vorsehung'],
    such: ['abhören', 'snowden', 'verschlüsselung'],
    wiki: 'National Security Agency',
    wikidata: 'Q121194',
    bild: Symbolbild(
      'They Served In Silence - National Cryptologic Museum - DSC07636.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/71/They_Served_In_Silence_-_National_Cryptologic_Museum_-_DSC07636.JPG/500px-They_Served_In_Silence_-_National_Cryptologic_Museum_-_DSC07636.JPG',
      urheber: 'Daderot',
      lizenz: 'CC0',
      zeigt: 'Gedenkwand im Museum der NSA in Fort Meade, USA',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Seal of the U.S. National Security Agency.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8d/Seal_of_the_U.S._National_Security_Agency.svg/500px-Seal_of_the_U.S._National_Security_Agency.svg.png',
      urheber: 'U.S. government',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'nro_krake',
    name: 'Krake über der Erde',
    weitere: ['Missionszeichen NROL-39'],
    gruppe: 'dienste',
    kultur: SymbolKultur.amerika,
    herkunft: 'USA, Satellitenstart im Dezember 2013',
    bedeutung: 'Ein Krake umfasst die Weltkugel. Darunter steht, dass nichts '
        'außerhalb der Reichweite sei.',
    heute: 'Abzeichen eines Satellitenstarts.',
    wo: 'Auf der Rakete und Aufnähern',
    erzaehlt: 'Es soll der Beweis sein, dass Geheimdienste die Welt im Griff '
        'haben.',
    bekannt: 'Das Abzeichen ist echt und wurde kurz nach den Snowden-Berichten '
        'bekannt. Nach veröffentlichten Unterlagen ging es auf einen '
        'internen Scherz der Techniker zurück.',
    aehnlich: ['cia_siegel', 'spinne'],
    such: ['satellit', 'überwachung', 'krake'],
    wiki: 'National Reconnaissance Office',
    wikidata: 'Q427818',
    bild: Symbolbild(
      'Nrol-39.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/51/Nrol-39.jpg/500px-Nrol-39.jpg',
      urheber: 'National Reconaissance Office, US Government',
      lizenz: 'Public domain',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'mi5_auge',
    name: 'Auge im Dreieck bei MI5',
    weitere: ['Altes Emblem des MI5'],
    gruppe: 'dienste',
    kultur: SymbolKultur.europa,
    herkunft: 'Großbritannien, frühes 20. Jahrhundert',
    asset: 'assets/images/icons3d/eye.webp',
    bedeutung:
        'Ein früheres Zeichen des Inlandsdienstes zeigte ein Auge in einem '
        'Dreieck. Es stand für Wachsamkeit. Das heutige Emblem trägt '
        'geflügelten Seelöwen, Krone und Rosen.',
    heute: 'Heute durch das neuere Emblem ersetzt.',
    wo: 'In Archiven',
    erzaehlt: 'Es gilt als Beweis für den Einfluss der Illuminaten.',
    bekannt: 'Das Auge war schon vorher ein verbreitetes Bild für Wachsamkeit. '
        'Eine Verbindung zum bayerischen Orden ist nicht belegt.',
    aehnlich: ['auge_vorsehung', 'cia_siegel'],
    such: ['england', 'geheimdienst', 'wachsamkeit'],
    wiki: 'Security Service',
    wikidata: 'Q210175',
    bild: Symbolbild(
      'London - Millbank - View West on Thames House 1929-30 by Sir Frank Baines - MI5 Headquarters - - Imperial Neoclassical architecture (after Sir Edwin Lutyens).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c0/London_-_Millbank_-_View_West_on_Thames_House_1929-30_by_Sir_Frank_Baines_-_MI5_Headquarters_-_-_Imperial_Neoclassical_architecture_%28after_Sir_Edwin_Lutyens%29.jpg/500px-thumbnail.jpg',
      urheber: 'Txllxt TxllxT',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Thames House in London, Sitz des MI5',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'iao_auge',
    name: 'Pyramide der Informationsbehörde IAO',
    weitere: ['Information Awareness Office'],
    gruppe: 'dienste',
    kultur: SymbolKultur.amerika,
    herkunft: 'USA, 2002',
    bedeutung:
        'Ein Auge auf einer Pyramide blickte auf die Erde. Darunter stand '
        '„Wissen ist Macht“. Das Amt plante, große Datenmengen nach '
        'Terroristen zu durchsuchen.',
    heute: 'Nicht mehr in Gebrauch.',
    wo: 'In Archiven im Netz',
    erzaehlt: 'Das Zeichen wirkte, als hätte es sich jemand ausgedacht.',
    bekannt: 'Es war wirklich das amtliche Logo. Nach Protesten wurde es '
        'ersetzt, 2003 strich der Kongress dem Programm das Geld.',
    aehnlich: ['auge_vorsehung', 'pyramide_dollar', 'nsa_siegel'],
    such: ['überwachung', 'daten', 'pyramide'],
    wiki: 'Information Awareness Office',
    wikidata: 'Q1662471',
    bild: Symbolbild(
      'IAO-logo.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d1/IAO-logo.png/500px-IAO-logo.png',
      urheber: 'USGov-Military',
      lizenz: 'Public domain',
    ),
  ),
  Symbolzeichen(
    id: 'schild_schwert',
    name: 'Schild und Schwert',
    weitere: ['Zeichen des KGB und der Stasi'],
    gruppe: 'dienste',
    kultur: SymbolKultur.europa,
    herkunft: 'Sowjetunion und DDR',
    zeichen: '🛡',
    asset: 'assets/images/icons3d/cab_shield.webp',
    bedeutung: 'Der Schild sollte die Partei schützen, das Schwert ihre Gegner '
        'schlagen. So nannte sich die Stasi selbst: Schild und Schwert der '
        'Partei.',
    heute: 'In Museen und Gedenkstätten.',
    wo: 'In der Stasi-Zentrale in Berlin',
    bekannt: 'Sammler tauschen alte KGB-Abzeichen, für Verfolgte sind sie '
        'Zeichen des Leids.',
    aehnlich: ['schwert', 'wappenschild', 'hammer_sichel'],
    such: ['stasi', 'kgb', 'ddr'],
    wiki: 'Ministerium für Staatssicherheit',
    wikidata: 'Q153846',
    bild: Symbolbild(
      'RIAN archive 148405 Badge "Honorary State Security Operative".jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d4/RIAN_archive_148405_Badge_%22Honorary_State_Security_Operative%22.jpg/500px-RIAN_archive_148405_Badge_%22Honorary_State_Security_Operative%22.jpg',
      urheber: 'Alexander Kostin / Александр Костин',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Ehrenabzeichen der sowjetischen Staatssicherheit',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Emblema KGB.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8f/Emblema_KGB.svg/500px-Emblema_KGB.svg.png',
      urheber: 'jgaray',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'nato',
    name: 'NATO-Stern',
    weitere: ['Windrose der NATO'],
    gruppe: 'dienste',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Nordatlantikpakt, 1953',
    bedeutung:
        'Der Kreis steht für Einheit, die Kompassrose für den gemeinsamen '
        'Weg zum Frieden.',
    heute: 'Flagge und Emblem der NATO.',
    wo: 'In Brüssel',
    aehnlich: ['kompassrose', 'vereinte_nationen'],
    such: ['bündnis', 'militär', 'stern'],
    wiki: 'NATO',
    wikidata: 'Q7184',
    bild: Symbolbild(
      '160211-D-DT527-007 NATO country flags wave at the entrance of NATO headquarters in Brussels 2016.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d0/160211-D-DT527-007_NATO_country_flags_wave_at_the_entrance_of_NATO_headquarters_in_Brussels_2016.JPG/500px-160211-D-DT527-007_NATO_country_flags_wave_at_the_entrance_of_NATO_headquarters_in_Brussels_2016.JPG',
      urheber: 'Senior Master Sgt. Adrian Cadiz',
      lizenz: 'Public domain',
      zeigt: 'Flaggen und Stern vor dem NATO-Hauptquartier in Brüssel, 2016',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Flag of NATO.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/37/Flag_of_NATO.svg/500px-Flag_of_NATO.svg.png',
      urheber:
          'Current file: Found by 475847394d347339 in websites noted in the source section.',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'totenkopf',
    name: 'Totenkopf',
    weitere: ['Jolly Roger', 'Piratenflagge'],
    gruppe: 'dienste',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Grabkunst, Militär und Seeräuber, 17. und 18. Jahrhundert',
    zeichen: '☠',
    asset: 'assets/images/icons3d/cab_skull.webp',
    bedeutung: 'Schädel und gekreuzte Knochen drohen mit dem Tod oder warnen '
        'davor. Piraten wollten so eine Beute zur Aufgabe bringen.',
    heute: 'Auf Giftflaschen, Mode und Flaggen.',
    wo: 'Auf Etiketten und Kleidung',
    bekannt: 'Preußische Husaren trugen ihn schon im 18. Jahrhundert. Eine '
        'bestimmte Form nutzte die SS, sie ist in Deutschland verboten.',
    aehnlich: ['totenkopf_loge', 'calavera', 'gift'],
    such: ['piraten', 'tod', 'gefahr'],
    wiki: 'Totenkopf (Symbol)',
    wikidata: 'Q1033187',
    bild: Symbolbild(
      'Logie Old Kirk, 18th century gravestone - geograph.org.uk - 795250.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c5/Logie_Old_Kirk%2C_18th_century_gravestone_-_geograph.org.uk_-_795250.jpg/500px-Logie_Old_Kirk%2C_18th_century_gravestone_-_geograph.org.uk_-_795250.jpg',
      urheber: 'Martyn Gorman',
      lizenz: 'CC BY-SA 2.0',
      zeigt: 'Grabstein in Logie, Schottland, 18. Jahrhundert',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Skull and Crossbones.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/06/Skull_and_Crossbones.svg/500px-Skull_and_Crossbones.svg.png',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'green_beret',
    name: 'Gekreuzte Pfeile der Special Forces',
    weitere: ['De oppresso liber'],
    gruppe: 'dienste',
    kultur: SymbolKultur.amerika,
    herkunft: 'US-Armee, 20. Jahrhundert',
    asset: 'assets/images/icons3d/cab_shield.webp',
    bedeutung: 'Zwei gekreuzte Pfeile übernahm die Truppe von den indigenen '
        'Kundschaftern der Armee. Der Dolch kam später dazu.',
    heute: 'Abzeichen der US-Spezialkräfte.',
    wo: 'Auf Uniformen',
    aehnlich: ['schwert', 'medizinrad'],
    such: ['militär', 'pfeile', 'usa'],
    wiki: '1st Special Forces Command (Airborne)',
    wikidata: 'Q482421',
    bild: Symbolbild(
      'Green beret, United States Army Special Forces, c. 1962 - National Museum of American History - DSC00036.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/94/Green_beret%2C_United_States_Army_Special_Forces%2C_c._1962_-_National_Museum_of_American_History_-_DSC00036.jpg/500px-Green_beret%2C_United_States_Army_Special_Forces%2C_c._1962_-_National_Museum_of_American_History_-_DSC00036.jpg',
      urheber: 'Daderot',
      lizenz: 'CC0',
      zeigt: 'Barett der US Army Special Forces, um 1962, Washington',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'purple_heart',
    name: 'Purple Heart',
    weitere: ['Verwundetenherz'],
    gruppe: 'dienste',
    kultur: SymbolKultur.amerika,
    herkunft: 'USA, George Washington, 1782',
    bedeutung:
        'Ein violettes Herz zeigt das Bild Washingtons. Es wird Soldaten '
        'verliehen, die durch den Feind verwundet oder getötet wurden.',
    heute: 'Orden der USA.',
    wo: 'An Uniformen und Denkmälern',
    bekannt: 'Für die geplante Landung in Japan 1945 stellte man so viele her, '
        'dass der Vorrat noch Jahrzehnte reichte.',
    aehnlich: ['herz', 'eisernes_kreuz'],
    such: ['orden', 'verwundung', 'usa'],
    wiki: 'Purple Heart',
    wikidata: 'Q145752',
    bild: Symbolbild(
      'MeritBadge.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/d/d6/MeritBadge.jpg',
      urheber: 'The original uploader was Husnock at Wikimedia Commons .',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'rotes_kreuz',
    name: 'Rotes Kreuz',
    gruppe: 'dienste',
    kultur: SymbolKultur.europa,
    herkunft: 'Genf, 1864',
    bedeutung:
        'Die Flagge kehrt die Farben der Schweiz um. Das Zeichen schützt '
        'Verwundete, Helfer und Krankenhäuser im Krieg.',
    heute: 'Schutzzeichen und Zeichen der Rotkreuz-Gesellschaften.',
    wo: 'Auf Rettungswagen und Zelten',
    erzaehlt: 'Jeder Verbandskasten dürfe es tragen.',
    bekannt: 'Das Zeichen ist durch Völkerrecht und Gesetz geschützt. Deshalb '
        'ist das Zeichen für Erste Hilfe weiß auf grün.',
    aehnlich: ['roter_halbmond', 'johanniterkreuz', 'aeskulapstab'],
    such: ['hilfe', 'genf', 'schutz'],
    wiki: 'Internationale Rotkreuz- und Rothalbmond-Bewegung',
    wikidata: 'Q7178',
    bild: Symbolbild(
      'RedCrossNursen.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/00/RedCrossNursen.jpg/500px-RedCrossNursen.jpg',
      urheber: 'Souter, David Henry , 1862-1935, artist',
      lizenz: 'Public domain',
      zeigt: 'Plakat des Roten Kreuzes aus dem Ersten Weltkrieg',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Flag of the Red Cross.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Flag_of_the_Red_Cross.svg/500px-Flag_of_the_Red_Cross.svg.png',
      urheber: 'Louis Appia and Henri Dufour',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'roter_halbmond',
    name: 'Roter Halbmond und Roter Kristall',
    gruppe: 'dienste',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Osmanisches Reich 1876, Kristall seit 2005',
    bedeutung: 'Der Rote Halbmond hat denselben Schutz wie das Rote Kreuz. Der '
        'Rote Kristall kam 2005 als drittes Zeichen ohne religiösen Anklang '
        'dazu.',
    heute: 'Bei Hilfsgesellschaften, vor allem in muslimischen Ländern.',
    wo: 'Auf Krankenwagen',
    aehnlich: ['rotes_kreuz', 'halbmond_stern'],
    such: ['hilfe', 'schutz', 'kristall'],
    wiki: 'Internationale Rotkreuz- und Rothalbmond-Bewegung',
    wikidata: 'Q7178',
    bild: Symbolbild(
      'Ambulance of the Red Crescent.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/75/Ambulance_of_the_Red_Crescent.JPG/500px-Ambulance_of_the_Red_Crescent.JPG',
      urheber: 'Patrick M. Johnson-Campbell, U.S. Marine Corps',
      lizenz: 'Public domain',
      zeigt: 'Krankenwagen des Roten Halbmonds in Saudi-Arabien',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Croixrouge logos.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b6/Croixrouge_logos.jpg/500px-Croixrouge_logos.jpg',
      urheber: 'w:User:Julius.kusuma',
      lizenz: 'CC BY-SA 3.0',
      gross: true,
    ),
  ),
];
