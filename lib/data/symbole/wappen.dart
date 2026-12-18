// Symbol-Lexikon, Gruppe „Wappen und Staaten“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleWappen = <Symbolzeichen>[
  Symbolzeichen(
    id: 'wappenschild',
    name: 'Wappenschild',
    gruppe: 'wappen',
    kultur: SymbolKultur.europa,
    herkunft: 'Westeuropa, 12. Jahrhundert',
    zeichen: '🛡',
    asset: 'assets/images/icons3d/cab_shield.webp',
    bedeutung:
        'Bemalte Schilde machten Ritter in Rüstung erkennbar. Bald standen '
        'die Zeichen für Familien, Städte und Länder.',
    heute: 'Bei Städten, Ländern, Vereinen und Familien.',
    wo: 'An Rathäusern und Ortstafeln',
    erzaehlt: 'Jeder Nachname soll ein altes Familienwappen haben.',
    bekannt: 'Wappen gehören bestimmten Familien, nicht einem Namen. In '
        'Deutschland darf jeder ein neues annehmen.',
    aehnlich: ['lilie', 'adler', 'loewe'],
    such: ['heraldik', 'ritter', 'familie'],
    wiki: 'Wappen',
    wikidata: 'Q14659',
    bild: Symbolbild(
      'Siebmacher134.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/53/Siebmacher134.jpg/500px-Siebmacher134.jpg',
      urheber: 'Johann Siebmacher',
      lizenz: 'Public domain',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'adler',
    name: 'Adler',
    weitere: ['Reichsadler', 'Bundesadler'],
    gruppe: 'wappen',
    kultur: SymbolKultur.europa,
    herkunft: 'Rom, später Kaiser und viele Staaten',
    zeichen: '🦅',
    asset: 'assets/images/icons3d/cab_eagle.webp',
    bedeutung:
        'Der Adler war das Zeichen der römischen Legionen und des Gottes '
        'Jupiter. Er steht für Herrschaft und Weitblick.',
    heute: 'Wappen Deutschlands, Österreichs und Polens, Siegel der USA.',
    wo: 'Auf Pässen, Münzen und im Bundestag',
    bekannt: 'Der Reichsadler mit Hakenkreuz ist in Deutschland verboten, der '
        'Bundesadler selbst geht auf das Mittelalter zurück.',
    aehnlich: ['doppeladler', 'garuda', 'adler_schlange'],
    such: ['kaiser', 'wappen', 'bundestag'],
    wiki: 'Adler (Wappentier)',
    wikidata: 'Q358148',
    bild: Symbolbild(
      'Codex Manesse Heinrich VI. (HRR).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/44/Codex_Manesse_Heinrich_VI._%28HRR%29.jpg/500px-Codex_Manesse_Heinrich_VI._%28HRR%29.jpg',
      urheber: 'Meister des Codex Manesse',
      lizenz: 'Public domain',
      zeigt: 'Kaiser Heinrich im Codex Manesse, um 1300 bis 1340. Der Adler '
          'steht auf Schild und Helm',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Bundesadler.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2c/Bundesadler.svg/500px-Bundesadler.svg.png',
      urheber:
          'Original: Siegmund v. Weech, Berlin 1921 / Federal Government of Germany Vector:',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'doppeladler',
    name: 'Doppeladler',
    gruppe: 'wappen',
    kultur: SymbolKultur.orient,
    herkunft: 'Hethiter, 2. Jahrtausend v. Chr., später Byzanz, Heiliges '
        'Römisches Reich und Russland',
    zeichen: '🦅',
    asset: 'assets/live/symbol_adler.webp',
    bedeutung:
        'Zwei Köpfe blicken in zwei Richtungen. Das wird oft als Herrschaft '
        'über Ost und West gelesen.',
    heute: 'Wappen von Russland, Serbien, Montenegro und Albanien.',
    wo: 'Auf Flaggen, Fußballtrikots und Kirchen',
    erzaehlt: 'Er gilt als Geheimzeichen der Freimaurer.',
    bekannt: 'Der Schottische Ritus führt ihn offen als Abzeichen der '
        'höchsten Grade, übernommen aus der Wappenkunst. Geheim ist daran '
        'nichts. Die ältesten Bilder sind über 3000 Jahre älter und stehen '
        'in Alaca Höyük und Yazılıkaya.',
    aehnlich: ['adler', 'zahl_33', 'lilie'],
    such: ['byzanz', 'habsburg', 'russland'],
    wiki: 'Doppeladler',
    wikidata: 'Q622964',
    bild: Symbolbild(
      'A floor pattern (2667804172).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bd/A_floor_pattern_%282667804172%29.jpg/500px-A_floor_pattern_%282667804172%29.jpg',
      urheber: 'Chadica from Jerusalem, Israel',
      lizenz: 'CC BY 2.0',
      zeigt: 'Fußboden in der Grabeskirche, Jerusalem',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Byzantine Palaiologos Eagle.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b4/Byzantine_Palaiologos_Eagle.svg/500px-Byzantine_Palaiologos_Eagle.svg.png',
      urheber: 'Goran tek-en',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'loewe',
    name: 'Löwe',
    weitere: ['Wappenlöwe'],
    gruppe: 'wappen',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Alter Orient, europäische Wappen seit dem 12. Jahrhundert',
    zeichen: '🦁',
    asset: 'assets/images/icons3d/cab_lion.webp',
    bedeutung: 'Der Löwe steht für Mut und Königtum. In Wappen steht er meist '
        'aufgerichtet.',
    heute: 'In Wappen von Hessen, Bayern, Tschechien und England.',
    wo: 'An Toren, Brunnen und Rathäusern',
    aehnlich: ['steinloewen', 'loewe_juda', 'loewe_zeichen'],
    such: ['könig', 'mut', 'wappen'],
    wiki: 'Löwe (Wappentier)',
    wikidata: 'Q338814',
    bild: Symbolbild(
      'P2030113 Goldener Löwe Schwarza 3.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/18/P2030113_Goldener_L%C3%B6we_Schwarza_3.jpg/500px-P2030113_Goldener_L%C3%B6we_Schwarza_3.jpg',
      urheber: 'NoRud',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Hauszeichen „Goldener Löwe“ in Rudolstadt-Schwarza',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Lion rampant - outline.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/09/Lion_rampant_-_outline.svg/500px-Lion_rampant_-_outline.svg.png',
      urheber: 'Sette-quattro',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'krone',
    name: 'Krone',
    gruppe: 'wappen',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Alter Orient und Antike',
    zeichen: '👑',
    asset: 'assets/images/icons3d/cab_crown.webp',
    bedeutung: 'Der Reif auf dem Kopf hebt einen Menschen heraus. Er steht für '
        'Herrschaft, Sieg und Würde.',
    heute: 'Bei Königshäusern, in Wappen und auf Produkten.',
    wo: 'In Schatzkammern, etwa in Wien',
    aehnlich: ['lorbeerkranz', 'dornenkrone', 'reichsapfel'],
    such: ['könig', 'macht'],
    wiki: 'Krone',
    wikidata: 'Q170984',
    bild: Symbolbild(
      'Reichskrone Schatzkammer.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1d/Reichskrone_Schatzkammer.jpg/500px-Reichskrone_Schatzkammer.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Reichskrone, Schatzkammer Wien',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'reichsapfel',
    name: 'Reichsapfel',
    weitere: ['Globus cruciger'],
    gruppe: 'wappen',
    kultur: SymbolKultur.europa,
    herkunft: 'Römische und christliche Kaiser',
    bedeutung:
        'Eine Kugel mit Kreuz zeigt die Welt unter christlicher Herrschaft.',
    heute: 'In Kronschätzen und Wappen.',
    wo: 'In Wien und London',
    erzaehlt: 'Weil man die Erde als Kugel darstellte, könne das Mittelalter '
        'nicht an eine Scheibe geglaubt haben.',
    bekannt:
        'Das ist richtig: Gelehrte des Mittelalters wussten, dass die Erde '
        'eine Kugel ist. Die Legende von der Scheibe kam im 19. Jahrhundert '
        'auf.',
    aehnlich: ['krone', 'erde_planet'],
    such: ['kaiser', 'kugel', 'welt'],
    wiki: 'Reichsapfel',
    wikidata: 'Q461585',
    bild: Symbolbild(
      'Imperial Orb of the HRE.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ee/Imperial_Orb_of_the_HRE.jpg/500px-Imperial_Orb_of_the_HRE.jpg',
      urheber: 'Arnoldius',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Reichsapfel des Heiligen Römischen Reiches',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'baer_berlin',
    name: 'Berliner Bär',
    gruppe: 'wappen',
    kultur: SymbolKultur.europa,
    herkunft: 'Berlin, Siegel von 1280',
    zeichen: '🐻',
    asset: 'assets/images/icons3d/cab_bear.webp',
    bedeutung: 'Der Bär spielt wohl auf den Klang des Namens Berlin an.',
    heute: 'Wappen Berlins.',
    wo: 'Auf Filmpreisen und Straßenschildern',
    erzaehlt: 'Der Name Berlin soll vom Bären kommen.',
    bekannt:
        'Sprachforscher leiten ihn von einem slawischen Wort für Sumpf ab.',
    aehnlich: ['baer', 'adler'],
    such: ['berlin', 'wappen', 'siegel'],
    wiki: 'Berliner Bär',
    wikidata: 'Q884928',
    bild: Symbolbild(
      'Rathaus Schoeneberg Wappen Berlin.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1f/Rathaus_Schoeneberg_Wappen_Berlin.jpg/500px-Rathaus_Schoeneberg_Wappen_Berlin.jpg',
      urheber: 'Axel Mauruszat',
      lizenz: 'Attribution',
      zeigt: 'Wappen am Rathaus Schöneberg, Berlin',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Berliner Baer.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/77/Berliner_Baer.svg/500px-Berliner_Baer.svg.png',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'hammer_sichel',
    name: 'Hammer und Sichel',
    gruppe: 'wappen',
    kultur: SymbolKultur.europa,
    herkunft: 'Russland, 1917 und 1918',
    bedeutung: 'Der Hammer steht für Arbeiter, die Sichel für Bauern. Zusammen '
        'wurden sie Zeichen der Sowjetunion und kommunistischer Parteien.',
    heute: 'Bei kommunistischen Parteien und auf alten Bauten.',
    wo: 'An Metrostationen und Denkmälern',
    bekannt: 'In Deutschland ist es erlaubt, außer als Kennzeichen der '
        'verbotenen KPD. In Lettland, Litauen und der Ukraine ist die '
        'öffentliche Verwendung verboten, denn dort steht es für Besatzung '
        'und Verfolgung.',
    aehnlich: ['roter_stern', 'sense'],
    such: ['kommunismus', 'arbeiter', 'sowjetunion'],
    wiki: 'Hammer und Sichel',
    wikidata: 'Q170266',
    bild: Symbolbild(
      'A.P.Apinis.Medal.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bb/A.P.Apinis.Medal.png/500px-A.P.Apinis.Medal.png',
      urheber: 'Kalnroze',
      lizenz: 'Public domain',
      zeigt: 'Medaille aus der Lettischen Sowjetrepublik, 1965',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Hammer and sickle.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7e/Hammer_and_sickle.svg/500px-Hammer_and_sickle.svg.png',
      urheber: 'Russia',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'roter_stern',
    name: 'Roter Stern',
    weitere: ['Sowjetstern'],
    gruppe: 'wappen',
    kultur: SymbolKultur.europa,
    herkunft: 'Rote Armee, 1918',
    zeichen: '★',
    bedeutung:
        'Der fünfzackige Stern gehörte zur Roten Armee. Die Zacken wurden '
        'als fünf Kontinente oder fünf Finger der Arbeiterhand erklärt.',
    heute: 'Auf alten Flugzeugen, Kremltürmen und Marken wie Heineken.',
    wo: 'Auf Denkmälern in Osteuropa',
    aehnlich: ['hammer_sichel', 'pentagramm', 'flammender_stern'],
    such: ['armee', 'sowjetunion', 'stern'],
    wiki: 'Roter Stern',
    wikidata: 'Q208578',
    bild: Symbolbild(
      'The Soviet Union 1969 CPA 3825 stamp (Kremlin Red Star and USSR Arms).png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3d/The_Soviet_Union_1969_CPA_3825_stamp_%28Kremlin_Red_Star_and_USSR_Arms%29.png/500px-The_Soviet_Union_1969_CPA_3825_stamp_%28Kremlin_Red_Star_and_USSR_Arms%29.png',
      urheber: 'USSR Post',
      lizenz: 'Public domain',
      zeigt: 'Sowjetische Briefmarke, 1969',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Red star.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/34/Red_star.svg/500px-Red_star.svg.png',
      urheber: 'Zscout370 and F l a n k e r',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'union_jack',
    name: 'Union Jack',
    weitere: ['Union Flag'],
    gruppe: 'wappen',
    kultur: SymbolKultur.europa,
    herkunft: 'Großbritannien, heutige Form 1801',
    bedeutung:
        'Drei Kreuze liegen übereinander: Georg für England, Andreas für '
        'Schottland und Patrick für Irland.',
    heute: 'Staatsflagge des Vereinigten Königreichs.',
    wo: 'Auf Flaggen von Australien und Neuseeland',
    bekannt: 'Wales fehlt, weil es 1606 schon zu England gehörte.',
    aehnlich: ['andreaskreuz', 'wappenschild'],
    such: ['england', 'schottland', 'flagge'],
    wiki: 'Union Jack',
    wikidata: 'Q83278',
    bild: Symbolbild(
      'Union Jack Flag flying high 276 (7294563900).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/73/Union_Jack_Flag_flying_high_276_%287294563900%29.jpg/500px-Union_Jack_Flag_flying_high_276_%287294563900%29.jpg',
      urheber: 'Rian (Ree) Saunders',
      lizenz: 'CC BY 2.0',
      zeigt: 'Wehende Flagge des Vereinigten Königreichs',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Flag of the United Kingdom (3-5).svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/83/Flag_of_the_United_Kingdom_%283-5%29.svg/500px-Flag_of_the_United_Kingdom_%283-5%29.svg.png',
      urheber: 'Original: Acts of Union 1800 Vector: Yaddah',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'andreaskreuz',
    name: 'Andreaskreuz',
    weitere: ['Schragen'],
    gruppe: 'wappen',
    kultur: SymbolKultur.europa,
    herkunft: 'Überlieferung zum Apostel Andreas',
    bedeutung:
        'Der Apostel soll an einem schrägen Kreuz gestorben sein. Es steht '
        'auf der Flagge Schottlands.',
    heute: 'Auf Flaggen und an Bahnübergängen.',
    wo: 'An Bahnübergängen',
    bekannt: 'Am Bahnübergang heißt es: Der Zug hat Vorrang.',
    aehnlich: ['union_jack', 'kreuz_lateinisch'],
    such: ['schottland', 'bahnübergang', 'x'],
    wiki: 'Andreaskreuz',
    wikidata: 'Q201960',
    bild: Symbolbild(
      'The Saltire, National Flag of Scotland. - geograph.org.uk - 817671.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/d/d8/The_Saltire%2C_National_Flag_of_Scotland._-_geograph.org.uk_-_817671.jpg',
      urheber: 'james denham',
      lizenz: 'CC BY-SA 2.0',
      zeigt: 'Schottische Flagge in Athelstaneford',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Saint Andrew\'s cross.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ac/Saint_Andrew%27s_cross.svg/500px-Saint_Andrew%27s_cross.svg.png',
      urheber: 'Offnfopt',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'ukraine_tryzub',
    name: 'Tryzub',
    weitere: ['Ukrainischer Dreizack'],
    gruppe: 'wappen',
    kultur: SymbolKultur.europa,
    herkunft: 'Kiewer Rus, Münzen um 1000',
    bedeutung:
        'Das Zeichen der Fürsten der Kiewer Rus ist seit 1918 und wieder '
        'seit 1992 Staatswappen der Ukraine.',
    heute: 'Auf Pässen, Uniformen und Münzen.',
    wo: 'Auf Gold- und Silbermünzen Wolodymyrs des Großen',
    bekannt: 'Ob es einen Falken im Sturzflug, einen Dreizack oder ein '
        'Besitzzeichen darstellt, ist offen.',
    aehnlich: ['dreizack', 'adler'],
    such: ['ukraine', 'kiew', 'falke'],
    wiki: 'Wappen der Ukraine',
    wikidata: 'Q199433',
    bild: Symbolbild(
      'Coin of Volodymyr the Great.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/57/Coin_of_Volodymyr_the_Great.jpg/500px-Coin_of_Volodymyr_the_Great.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      zeigt: 'Silbermünze von Fürst Wolodymyr, um 980 bis 1015',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Coat of Arms of Ukraine.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cf/Coat_of_Arms_of_Ukraine.svg/500px-Coat_of_Arms_of_Ukraine.svg.png',
      urheber: 'Андрей Перцев',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'eu_sterne',
    name: 'Zwölf Sterne',
    weitere: ['Europaflagge'],
    gruppe: 'wappen',
    kultur: SymbolKultur.europa,
    herkunft: 'Europarat, 1955',
    bedeutung: 'Zwölf goldene Sterne bilden einen Kreis. Zwölf steht für '
        'Vollständigkeit, der Kreis für Einheit.',
    heute: 'Flagge der EU und des Europarats.',
    wo: 'An Grenzen, Baustellen und auf Geldscheinen',
    erzaehlt: 'Es soll der Sternenkranz der Maria aus der Offenbarung sein.',
    bekannt:
        'Der Zeichner Arsène Heitz sagte später, er habe daran gedacht. Der '
        'Beschluss selbst nennt nur Vollkommenheit. Mit der Zahl der '
        'Mitgliedsländer hat die Zwölf nichts zu tun.',
    aehnlich: ['zahl_12', 'venus'],
    such: ['europa', 'sterne', 'maria'],
    wiki: 'Europaflagge',
    wikidata: 'Q122482',
    bild: Symbolbild(
      'Brussels 23 March 2016 - Gathering at the Bourse (25706889600).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/98/Brussels_23_March_2016_-_Gathering_at_the_Bourse_%2825706889600%29.jpg/500px-Brussels_23_March_2016_-_Gathering_at_the_Bourse_%2825706889600%29.jpg',
      urheber: 'Valentina Calà',
      lizenz: 'CC BY-SA 2.0',
      zeigt: 'Belgische und europäische Flagge am Brüsseler Rathausplatz, auf '
          'Halbmast, 2016',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Flag of Europe.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b7/Flag_of_Europe.svg/500px-Flag_of_Europe.svg.png',
      urheber:
          'User:Verdy p , User:-xfi- , User:Paddu , User:Nightstallion , User:Funakoshi , U',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'vereinte_nationen',
    name: 'Emblem der Vereinten Nationen',
    gruppe: 'wappen',
    kultur: SymbolKultur.weltweit,
    herkunft: 'San Francisco, 1945, Form von 1946',
    bedeutung: 'Eine Weltkarte mit dem Nordpol in der Mitte ist von Ölzweigen '
        'umrahmt. Sie steht für Frieden auf der ganzen Erde.',
    heute: 'Bei der UNO und ihren Organisationen.',
    wo: 'In New York, Genf, Wien und Bonn',
    erzaehlt: 'Die Karte soll beweisen, dass die Erde flach ist.',
    bekannt: 'Es ist eine übliche Projektion, gewählt, damit kein Land in der '
        'Mitte steht.',
    aehnlich: ['oelzweig', 'flache_erde'],
    such: ['uno', 'frieden', 'weltkarte'],
    wiki: 'Flagge der Vereinten Nationen',
    wikidata: 'Q172446',
    bild: Symbolbild(
      'Flag-of-the-United-Nations.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/96/Flag-of-the-United-Nations.jpg/500px-Flag-of-the-United-Nations.jpg',
      urheber: 'Makaristos',
      lizenz: 'Public domain',
      zeigt: 'Flagge an der United Nations Plaza in San Francisco',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Flag of the United Nations.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2f/Flag_of_the_United_Nations.svg/500px-Flag_of_the_United_Nations.svg.png',
      urheber:
          'See File history below for details. Denelson83 , Zscout370 ve Madden',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'pfadfinderlilie',
    name: 'Pfadfinderlilie',
    gruppe: 'wappen',
    kultur: SymbolKultur.europa,
    herkunft: 'Robert Baden-Powell, um 1907',
    zeichen: '⚜',
    asset: 'assets/images/icons3d/fleur.webp',
    bedeutung:
        'Die drei Blätter erinnern an das dreifache Versprechen. Die Form '
        'kommt von der Nordnadel auf alten Kompassen.',
    heute: 'Bei Pfadfindern weltweit.',
    wo: 'Auf Hemden und Halstüchern',
    aehnlich: ['lilie', 'kompassrose'],
    such: ['pfadfinder', 'kompass'],
    wiki: 'Lilie (Pfadfinder)',
    wikidata: 'Q834113',
    bild: Symbolbild(
      'Badge and pin (AM 626443-2) (cropped).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/97/Badge_and_pin_%28AM_626443-2%29_%28cropped%29.jpg/500px-Badge_and_pin_%28AM_626443-2%29_%28cropped%29.jpg',
      urheber: 'JA Wylie & Co.',
      lizenz: 'CC BY 4.0',
      zeigt: 'Verdienstabzeichen der Pfadfinder, Auckland Museum',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'World Scout Emblem.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/53/World_Scout_Emblem.png/500px-World_Scout_Emblem.png',
      urheber: 'Srsharpe33',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'kompassrose',
    name: 'Kompassrose',
    weitere: ['Windrose'],
    gruppe: 'wappen',
    kultur: SymbolKultur.europa,
    herkunft: 'Seekarten des Mittelmeers, 14. Jahrhundert',
    zeichen: '🧭',
    asset: 'assets/images/icons3d/compass.webp',
    bedeutung:
        'Der Stern zeigt die Himmelsrichtungen. Im übertragenen Sinn steht '
        'er für Orientierung.',
    heute: 'Auf Karten, Logos und Tätowierungen.',
    wo: 'Auf Seekarten, bei der NATO und der CIA',
    bekannt: 'Alte Karten schmückten den Norden oft mit einer Lilie und den '
        'Osten mit einem Kreuz.',
    aehnlich: ['vegvisir', 'pfadfinderlilie', 'nato'],
    such: ['himmelsrichtung', 'seefahrt', 'stern'],
    wiki: 'Windrose',
    wikidata: 'Q640047',
    bild: Symbolbild(
      'Center compass rose in 1543 France, from- Guillaume Brouscon. World chart, which includes America and a large Terra Java (Australia). HM 46. PORTOLAN ATLAS and NAUTICAL ALMANAC. France, 1543 (cropped).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/07/Center_compass_rose_in_1543_France%2C_from-_Guillaume_Brouscon._World_chart%2C_which_includes_America_and_a_large_Terra_Java_%28Australia%29._HM_46._PORTOLAN_ATLAS_and_NAUTICAL_ALMANAC._France%2C_1543_%28cropped%29.jpg/500px-thumbnail.jpg',
      urheber: 'Guillaume Brouscon',
      lizenz: 'Public domain',
      zeigt: 'Seekarte von Guillaume Brouscon, Frankreich, 1543',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Compass rose german.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8f/Compass_rose_german.svg/500px-Compass_rose_german.svg.png',
      urheber: 'Soeren Gasch',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
];
