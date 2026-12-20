// Symbol-Lexikon, Gruppe „Politische und verbotene Zeichen“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleExtrem = <Symbolzeichen>[
  Symbolzeichen(
    id: 'extrem_hakenkreuz',
    name: 'Hakenkreuz',
    weitere: ['NS-Symbol'],
    gruppe: 'extrem',
    kultur: SymbolKultur.europa,
    herkunft: 'Völkische Bewegung um 1900, NSDAP seit 1920',
    bedeutung: 'Völkische Gruppen deuteten die alte Swastika als „arisches“ '
        'Zeichen um. Als Symbol der NSDAP steht es für Diktatur, Krieg und '
        'den Mord an sechs Millionen Juden und vielen weiteren Menschen.',
    heute: 'In Deutschland nach § 86a StGB verboten. Erlaubt ist die '
        'Verwendung zur Aufklärung, in Kunst, Wissenschaft und '
        'Berichterstattung.',
    wo: 'In Museen, Gedenkstätten und Geschichtsbüchern',
    erzaehlt: 'Es soll ein altgermanisches Zeichen der Überlegenheit sein.',
    bekannt:
        'Das Zeichen gibt es in vielen Kulturen, eine „arische Rasse“ gibt '
        'es nicht. Durchgestrichene Hakenkreuze gegen Nazis sind nach einem '
        'Urteil des Bundesgerichtshofs von 2007 erlaubt.',
    aehnlich: ['swastika', 'extrem_ss', 'extrem_sonne'],
    such: ['verboten', 'nationalsozialismus', '86a'],
    wiki: 'Swastika',
    wikidata: 'Q45513',
    bild: Symbolbild(
      'U-505 Reichskriegsflagge handover.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b7/U-505_Reichskriegsflagge_handover.jpg/500px-U-505_Reichskriegsflagge_handover.jpg',
      urheber: 'U.S. Navy',
      lizenz: 'Public domain',
      zeigt:
          'Die erbeutete Kriegsfahne des U-Boots U 505 wird im Mai 1945 in den USA übergeben',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Hakenkreuz.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d9/Hakenkreuz.svg/500px-Hakenkreuz.svg.png',
      urheber: 'RootOfAllLight',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
    rechtshinweis: true,
  ),
  Symbolzeichen(
    id: 'extrem_ss',
    name: 'SS-Runen',
    weitere: ['Doppelte Sigrune'],
    gruppe: 'extrem',
    kultur: SymbolKultur.europa,
    herkunft: 'SS, 1930er Jahre',
    bedeutung: 'Zwei gezackte S-Runen waren das Abzeichen der SS, die '
        'Konzentrationslager betrieb und Massenmorde verübte.',
    heute: 'In Deutschland nach § 86a StGB verboten.',
    wo: 'In Museen und Gedenkstätten',
    bekannt:
        'Der Grafiker Walter Heck zeichnete das Abzeichen Anfang der 1930er '
        'Jahre. Es hat keine germanische Geschichte.',
    aehnlich: ['sowilo', 'extrem_hakenkreuz', 'totenkopf'],
    such: ['verboten', 'runen', '86a'],
    wiki: 'Schutzstaffel',
    wikidata: 'Q44687',
    bild: Symbolbild(
      'Torpedo Schreibmaschine German typewriter with Nazi Germany doppelte Siegrunen SS bolts sign symbol key Ikke rør pga koronavirus Lofoten Krigsminnemuseum WWII Museum Norway 2022IMG 8114.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/de/Torpedo_Schreibmaschine_German_typewriter_with_Nazi_Germany_doppelte_Siegrunen_SS_bolts_sign_symbol_key_Ikke_r%C3%B8r_pga_koronavirus_Lofoten_Krigsminnemuseum_WWII_Museum_Norway_2022IMG_8114.jpg/500px-thumbnail.jpg',
      urheber: 'Wolfmann',
      lizenz: 'CC BY-SA 4.0',
      zeigt:
          'Schreibmaschine im Kriegsmuseum der Lofoten in Norwegen. Die SS ließ sich eine eigene Taste mit ihrem Abzeichen einbauen',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Schutzstaffel Abzeichen.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/00/Schutzstaffel_Abzeichen.svg/500px-Schutzstaffel_Abzeichen.svg.png',
      urheber: 'R-41',
      lizenz: 'Public domain',
      gross: true,
    ),
    rechtshinweis: true,
  ),
  Symbolzeichen(
    id: 'extrem_sonne',
    name: 'Schwarze Sonne',
    weitere: ['Sonnenrad mit zwölf Sigrunen'],
    gruppe: 'extrem',
    kultur: SymbolKultur.europa,
    herkunft: 'Wewelsburg, SS, 1930er und 1940er Jahre',
    bedeutung: 'Das Bodenornament im Nordturm der Wewelsburg besteht aus zwölf '
        'Sigrunen. Rechtsextreme nutzen es als Ersatz für das Hakenkreuz.',
    heute: 'In Deutschland kann die Verwendung je nach Zusammenhang nach § 86a '
        'StGB strafbar sein.',
    wo: 'Auf der Wewelsburg, dort mit Erklärung im Museum',
    erzaehlt: 'Sie gilt als uraltes Geheimzeichen mit magischer Kraft.',
    bekannt: 'Wie die SS das Ornament nannte, ist nicht bekannt. Den Namen '
        '„Schwarze Sonne“ bekam es erst durch einen Roman von 1991.',
    aehnlich: ['extrem_ss', 'sonne'],
    such: ['wewelsburg', 'sigrune', '86a'],
    wiki: 'Schwarze Sonne',
    wikidata: 'Q69264',
    bild: Symbolbild(
      'Schwarze Sonne Obergruppenführersaal (SS Generals\' Hall).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/08/Schwarze_Sonne_Obergruppenf%C3%BChrersaal_%28SS_Generals%27_Hall%29.jpg/500px-Schwarze_Sonne_Obergruppenf%C3%BChrersaal_%28SS_Generals%27_Hall%29.jpg',
      urheber: 'Sunnydog',
      lizenz: 'Public domain',
      zeigt:
          'Das Bodenornament im Nordturm der Wewelsburg, heute Teil der Gedenkstätte',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Black Sun.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/ff/Black_Sun.svg/500px-Black_Sun.svg.png',
      urheber: 'Ratatosk',
      lizenz: 'CC BY-SA 2.0 de',
      gross: true,
    ),
    rechtshinweis: true,
  ),
  Symbolzeichen(
    id: 'extrem_odal',
    name: 'Odalrune mit Füßen',
    weitere: ['Zeichen der Wiking-Jugend'],
    gruppe: 'extrem',
    kultur: SymbolKultur.europa,
    herkunft: 'NS-Organisationen, später Wiking-Jugend',
    bedeutung:
        'Eine veränderte Odalrune stand im Nationalsozialismus für „Blut '
        'und Boden“. Die Wiking-Jugend übernahm sie.',
    heute: 'Als Kennzeichen der 1994 verbotenen Wiking-Jugend nach § 86a StGB '
        'strafbar.',
    wo: 'In Verfassungsschutzberichten',
    bekannt: 'Als Buchstabe in echten alten Inschriften ist die Rune nicht '
        'verboten. Es kommt auf Form und Zusammenhang an.',
    aehnlich: ['othala', 'extrem_ss'],
    such: ['rune', 'verboten', '86a'],
    wiki: 'Wiking-Jugend',
    wikidata: 'Q883437',
    bild: Symbolbild(
      'Book cover with the Odal rune.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/49/Book_cover_with_the_Odal_rune.jpg/500px-Book_cover_with_the_Odal_rune.jpg',
      urheber: 'Schaij',
      lizenz: 'CC BY-SA 4.0',
      zeigt:
          'Buch aus der NS-Zeit von 1938, herausgegeben vom Amt des Reichsbauernführers',
      foto: true,
      gross: true,
    ),
    rechtshinweis: true,
  ),
  Symbolzeichen(
    id: 'extrem_keltenkreuz',
    name: 'Keltenkreuz der extremen Rechten',
    weitere: ['White-Power-Kreuz'],
    gruppe: 'extrem',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Rechtsextreme Szene, seit dem 20. Jahrhundert',
    bedeutung:
        'Ein gleicharmiges Kreuz in einem Kreis steht in der Szene für die '
        'angebliche Überlegenheit „weißer“ Menschen.',
    heute: 'In Deutschland kann es strafbar sein, denn es war Zeichen einer '
        'verbotenen Organisation. Der Bundesgerichtshof bestätigte das '
        '2008.',
    wo: 'In Verfassungsschutzberichten',
    bekannt: 'Irische Hochkreuze und Schmuck ohne diesen Bezug sind nicht '
        'gemeint.',
    aehnlich: ['keltenkreuz', 'extrem_hakenkreuz'],
    such: ['verboten', 'rassismus', '86a'],
    wiki: 'White Power',
    wikidata: 'Q27204840',
    bild: Symbolbild(
      'Aryan Guard 2009-03-21.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4b/Aryan_Guard_2009-03-21.jpg/500px-Aryan_Guard_2009-03-21.jpg',
      urheber: 'Robert Thivierge',
      lizenz: 'CC BY-SA 3.0',
      zeigt:
          'Neonazis marschieren 2009 mit schwarzen Fahnen durch Calgary in Kanada',
      foto: true,
      gross: true,
    ),
    rechtshinweis: true,
  ),
  Symbolzeichen(
    id: 'wolfsangel',
    name: 'Wolfsangel',
    gruppe: 'extrem',
    kultur: SymbolKultur.europa,
    herkunft: 'Jagdgerät und Forstzeichen, Wappen seit dem Mittelalter',
    bedeutung:
        'Der Haken diente zum Fang von Wölfen und stand auf Grenzsteinen '
        'und in Wappen. Im Krieg nutzte ihn eine SS-Division.',
    heute: 'In Ortswappen erlaubt. Als Kennzeichen verbotener Gruppen wie der '
        'Jungen Front nach § 86a StGB strafbar.',
    wo: 'In Wappen, etwa von Wolfstein',
    erzaehlt: 'Sie soll eine alte Rune sein.',
    bekannt: 'In keinem alten Runenalphabet kommt sie vor.',
    aehnlich: ['eihwaz', 'extrem_odal'],
    such: ['wolf', 'jagd', '86a'],
    wiki: 'Wolfsangel',
    wikidata: 'Q1753856',
    bild: Symbolbild(
      'Wolfsangel Grenzstein.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/7/76/Wolfsangel_Grenzstein.jpg',
      urheber: 'Axel Hindemith',
      lizenz: 'Public domain',
      zeigt: 'Alter Grenzstein im Deister bei Hannover',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Wolfsangel.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0a/Wolfsangel.svg/500px-Wolfsangel.svg.png',
      urheber: 'MesserWoland',
      lizenz: 'CC BY-SA 3.0',
      gross: true,
    ),
    rechtshinweis: true,
  ),
  Symbolzeichen(
    id: 'extrem_zahlen',
    name: 'Zahlencodes 18, 28 und 88',
    weitere: ['Szene-Codes'],
    gruppe: 'extrem',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Neonaziszene, seit den 1980er und 1990er Jahren',
    bedeutung: 'Die Zahlen stehen für Buchstaben im Alphabet: 1 und 8 für die '
        'Initialen Hitlers, 88 für den verbotenen Gruß, 28 für die '
        'verbotene Gruppe „Blood and Honour“.',
    heute: 'Die Codes umgehen Verbote. Je nach Zusammenhang können sie '
        'trotzdem strafbar sein; viele Zulassungsstellen vergeben solche '
        'Kennzeichen nicht.',
    wo: 'Auf Kleidung, Trikots und im Netz',
    bekannt:
        'Nicht jede 88 ist ein Code: In China ist sie eine Glückszahl, und '
        'viele Menschen sind 1988 geboren.',
    aehnlich: ['zahl_8', 'extrem_hakenkreuz'],
    such: ['88', '18', 'code'],
    wiki: 'Rechtsextreme Symbole und Zeichen',
    wikidata: 'Q4481602',
    bild: Symbolbild(
      'Elektrostal. Parking No 19. img 046.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a3/Elektrostal._Parking_No_19._img_046.jpg/500px-Elektrostal._Parking_No_19._img_046.jpg',
      urheber: 'Dmitry Makeev',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Schmiererei an einer Garage in Russland, 2020',
      foto: true,
      gross: true,
    ),
    rechtshinweis: true,
  ),
  Symbolzeichen(
    id: 'extrem_is',
    name: 'Schwarze Fahne des IS',
    weitere: ['Siegel-Fahne'],
    gruppe: 'extrem',
    kultur: SymbolKultur.orient,
    herkunft: 'Terrororganisation „Islamischer Staat“, seit etwa 2006',
    bedeutung: 'Die Fahne zeigt einen Teil des Glaubensbekenntnisses und einen '
        'Kreis, der das Siegel des Propheten nachahmen soll.',
    heute: 'In Deutschland seit 2014 verboten.',
    wo: 'In Berichten über Terror',
    bekannt: 'Muslime in aller Welt lehnen es ab, dass Terroristen ihr '
        'Bekenntnis benutzen.',
    aehnlich: ['schahada'],
    such: ['terror', 'verboten', 'fahne'],
    wiki: 'Islamischer Staat (Terrororganisation)',
    wikidata: 'Q2429253',
    bild: Symbolbild(
      'LTC Rod Coffey, 2nd Cavalry Regiment, with captured ISIS flag in Iraq, March 2008.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/0/04/LTC_Rod_Coffey%2C_2nd_Cavalry_Regiment%2C_with_captured_ISIS_flag_in_Iraq%2C_March_2008.jpg',
      urheber: 'U.S. Army',
      lizenz: 'Public domain',
      zeigt: 'Ein US-Soldat mit einer erbeuteten Fahne im Irak, März 2008',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Islamic State flag.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/58/Islamic_State_flag.svg/500px-Islamic_State_flag.svg.png',
      urheber: 'Yo',
      lizenz: 'Public domain',
      gross: true,
    ),
    rechtshinweis: true,
  ),
  Symbolzeichen(
    id: 'extrem_hamas',
    name: 'Fahne und Stirnband der Hamas',
    weitere: ['Grüne Fahne mit Glaubensbekenntnis'],
    gruppe: 'extrem',
    kultur: SymbolKultur.orient,
    herkunft: 'Islamistische Hamas, gegründet 1987 in Gaza',
    bedeutung: 'Grüne Fahnen und Stirnbänder mit dem islamischen '
        'Glaubensbekenntnis sind das Erkennungszeichen der Hamas und ihres '
        'bewaffneten Arms, der Qassam-Brigaden. Die Organisation verübte am '
        '7. Oktober 2023 den Überfall auf Israel mit rund 1200 Toten.',
    heute: 'In Deutschland seit November 2023 verboten (Betätigungsverbot). '
        'Ihre Kennzeichen fallen unter § 86a StGB. Die EU führt die Hamas als '
        'Terrororganisation.',
    wo: 'In Berichten über den Nahostkonflikt',
    erzaehlt: 'Die Fahne sei nur ein Zeichen des Glaubens.',
    bekannt: 'Das Glaubensbekenntnis selbst ist nicht verboten und steht auch '
        'auf der Fahne Saudi-Arabiens. Strafbar ist es, die Zeichen der Hamas '
        'zu zeigen, um für sie zu werben.',
    aehnlich: ['schahada', 'extrem_is'],
    such: ['terror', 'verboten', 'fahne', 'nahost', '86a'],
    wiki: 'Hamas',
    wikidata: 'Q38799',
    bild: Symbolbild(
      'Pro Hamas Rally in Damascus.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/11/Pro_Hamas_Rally_in_Damascus.jpg/500px-Pro_Hamas_Rally_in_Damascus.jpg',
      urheber: 'Thephotostrand',
      lizenz: 'CC BY 2.0',
      zeigt: 'Kundgebung für die Hamas in Damaskus mit grünen Stirnbändern '
          'und Fahnen',
      foto: true,
    ),
    rechtshinweis: true,
  ),
  Symbolzeichen(
    id: 'extrem_pkk',
    name: 'Fahne der PKK',
    weitere: ['Roter Stern im gelben Kreis'],
    gruppe: 'extrem',
    kultur: SymbolKultur.orient,
    herkunft: 'Arbeiterpartei Kurdistans (PKK), gegründet 1978',
    bedeutung: 'Ein roter Stern in einem gelben Kreis auf rotem Grund steht '
        'für die PKK, die jahrzehntelang bewaffnet gegen den türkischen Staat '
        'kämpfte. Oft ist auch ihr Gründer Abdullah Öcalan abgebildet.',
    heute: 'In Deutschland seit 1993 verboten, ihre Kennzeichen fallen unter '
        '§ 86a StGB. 2025 erklärte die PKK ihre Auflösung, das Verbot gilt '
        'weiter.',
    wo: 'Auf Demonstrationen, oft abgeklebt',
    erzaehlt: 'Jedes kurdische Zeichen sei verboten.',
    bekannt: 'Die kurdischen Farben Rot, Weiß, Grün mit gelber Sonne sind '
        'erlaubt. Verboten sind nur die Zeichen der PKK und ihrer '
        'Ableger.',
    aehnlich: ['roter_stern', 'hammer_sichel'],
    such: ['verboten', 'fahne', 'kurden', 'türkei', '86a'],
    wiki: 'Arbeiterpartei Kurdistans',
    wikidata: 'Q152220',
    bild: Symbolbild(
      'DSC00241 PKK Logo noch nicht überklebt Demo 2016 FFM ed01.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bf/DSC00241_PKK_Logo_noch_nicht_%C3%BCberklebt_Demo_2016_FFM_ed01.jpg/500px-DSC00241_PKK_Logo_noch_nicht_%C3%BCberklebt_Demo_2016_FFM_ed01.jpg',
      urheber: 'X-angel',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Demonstration in Frankfurt 2016, im Kasten das noch nicht '
          'abgeklebte Zeichen der PKK',
      foto: true,
    ),
    zeichnung: Symbolbild(
      "Flag of Kurdistan Workers' Party.svg",
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/df/Flag_of_Kurdistan_Workers%27_Party.svg/500px-Flag_of_Kurdistan_Workers%27_Party.svg.png',
      urheber: 'Herrn',
      lizenz: 'CC BY-SA 3.0',
      gross: true,
    ),
    rechtshinweis: true,
  ),
  Symbolzeichen(
    id: 'extrem_reichsflagge',
    name: 'Reichskriegsflagge',
    weitere: ['Schwarz-weiß-rote Fahnen'],
    gruppe: 'extrem',
    kultur: SymbolKultur.europa,
    herkunft: 'Norddeutscher Bund 1867, Kaiserreich, spätere Fassungen',
    bedeutung:
        'Es gab mehrere Fassungen. Schwarz, Weiß und Rot waren die Farben '
        'des Kaiserreichs; Rechtsextreme und „Reichsbürger“ zeigen sie '
        'heute als Absage an die Bundesrepublik.',
    heute: 'Die Fassung von 1935 mit Hakenkreuz ist verboten. Ältere Fassungen '
        'sind nicht strafbar, können aber als Ordnungswidrigkeit eingezogen '
        'werden.',
    wo: 'Auf Demonstrationen und in Museen',
    bekannt: 'Die Farben der Demokratie sind Schwarz, Rot und Gold, getragen '
        'schon 1832 beim Hambacher Fest.',
    aehnlich: ['adler', 'eisernes_kreuz'],
    such: ['reichsbürger', 'kaiserreich', 'fahne'],
    wiki: 'Reichskriegsflagge',
    wikidata: 'Q527072',
    bild: Symbolbild(
      'Reichskriegsflagge (Imperial War Flag), Germany, c. 1917 - Braunschweigisches Landesmuseum - DSC04749.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c9/Reichskriegsflagge_%28Imperial_War_Flag%29%2C_Germany%2C_c._1917_-_Braunschweigisches_Landesmuseum_-_DSC04749.JPG/500px-Reichskriegsflagge_%28Imperial_War_Flag%29%2C_Germany%2C_c._1917_-_Braunschweigisches_Landesmuseum_-_DSC04749.JPG',
      urheber: 'Daderot',
      lizenz: 'Public domain',
      zeigt:
          'Fahne aus dem Kaiserreich, um 1917, im Braunschweigischen Landesmuseum',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'War ensign of Germany (1938–1945).svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/11/War_ensign_of_Germany_%281938%E2%80%931945%29.svg/500px-War_ensign_of_Germany_%281938%E2%80%931945%29.svg.png',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      gross: true,
    ),
    rechtshinweis: true,
  ),
  Symbolzeichen(
    id: 'extrem_konfoederierte',
    name: 'Konföderiertenflagge',
    weitere: ['Südstaatenflagge'],
    gruppe: 'extrem',
    kultur: SymbolKultur.amerika,
    herkunft: 'USA, Bürgerkrieg 1861 bis 1865',
    bedeutung: 'Ein blaues Kreuz mit Sternen auf Rot war die Kriegsfahne der '
        'Südstaaten, die für den Erhalt der Sklaverei kämpften.',
    heute: 'In Deutschland erlaubt, aber oft als rassistisches Zeichen '
        'gemeint.',
    wo: 'Auf Konzerten, Motorrädern und Kundgebungen',
    erzaehlt: 'Sie stehe nur für Heimat und Rebellion.',
    bekannt: 'Die Südstaaten nannten in ihren Erklärungen selbst die Sklaverei '
        'als Grund. Im 20. Jahrhundert wurde die Fahne Zeichen gegen die '
        'Gleichberechtigung.',
    aehnlich: ['andreaskreuz'],
    such: ['südstaaten', 'sklaverei', 'rassismus'],
    wiki: 'Kriegsflaggen der Konföderierten Staaten von Amerika',
    wikidata: 'Q1788743',
    bild: Symbolbild(
      'Fort McAllister battle flag, GA, US.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a4/Fort_McAllister_battle_flag%2C_GA%2C_US.jpg/500px-Fort_McAllister_battle_flag%2C_GA%2C_US.jpg',
      urheber: 'Jud McCranie',
      lizenz: 'CC BY-SA 4.0',
      zeigt:
          'Fahne einer Einheit aus Georgia von 1863, ausgestellt in Fort McAllister',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'extrem_graue_woelfe',
    name: 'Wolfsgruß',
    weitere: ['Graue Wölfe'],
    gruppe: 'extrem',
    kultur: SymbolKultur.orient,
    herkunft: 'Türkische Ultranationalisten, 1960er Jahre',
    bedeutung: 'Zeige- und kleiner Finger stehen hoch wie Ohren, die anderen '
        'bilden die Schnauze. Der Gruß gehört zur rechtsextremen '
        'Ülkücü-Bewegung.',
    heute: 'In Österreich verboten, in Deutschland erlaubt und vom '
        'Verfassungsschutz beobachtet.',
    wo: 'Auf Kundgebungen und bei Fußballspielen',
    bekannt: 'Grundschulen nutzen dieselbe Handform als „Leisefuchs“. Viele '
        'ersetzen ihn deshalb.',
    aehnlich: ['wolf', 'hand_hoerner'],
    such: ['türkei', 'nationalismus', 'leisefuchs'],
    wiki: 'Graue Wölfe',
    wikidata: 'Q116467884',
    bild: Symbolbild(
      'Wolfsgruß Graue Woelfe.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a8/Wolfsgru%C3%9F_Graue_Woelfe.jpg/500px-Wolfsgru%C3%9F_Graue_Woelfe.jpg',
      urheber: 'Canlanma',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Die Handhaltung, aufgenommen 2010',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'anarchie',
    name: 'Anarchiezeichen',
    weitere: ['A im Kreis'],
    gruppe: 'extrem',
    kultur: SymbolKultur.europa,
    herkunft: 'Frankreich und Italien, 1964',
    bedeutung: 'Das A steht für Anarchie, der Kreis wird als O für Ordnung '
        'gelesen: Ordnung ohne Herrschaft.',
    heute: 'Bei anarchistischen Gruppen und im Punk.',
    wo: 'An Hauswänden und Jacken',
    erzaehlt: 'Es soll aus dem Spanischen Bürgerkrieg stammen.',
    bekannt: 'Die heutige Verwendung begann 1964 in einem Pariser Jugendblatt.',
    aehnlich: ['antifa', 'schwarze_flagge'],
    such: ['punk', 'freiheit', 'kreis'],
    wiki: 'Anarchistische Symbolik',
    wikidata: 'Q486334',
    bild: Symbolbild(
      'Anarchy A Stencil.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b4/Anarchy_A_Stencil.jpg/500px-Anarchy_A_Stencil.jpg',
      urheber: 'Dfrg.msc',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Schablonenbild an einer Wand',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Anarchy-symbol.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7a/Anarchy-symbol.svg/500px-Anarchy-symbol.svg.png',
      urheber: 'Linuxerist , Froztbyte , Arcy',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'antifa',
    name: 'Antifaschistische Aktion',
    weitere: ['Zwei Fahnen'],
    gruppe: 'extrem',
    kultur: SymbolKultur.europa,
    herkunft: 'Deutschland, 1932, Neufassung in den 1980er Jahren',
    bedeutung: 'Zwei Fahnen wehen in einem Ring. Ursprünglich waren beide rot, '
        'heute steht meist eine schwarze neben einer roten.',
    heute: 'Bei antifaschistischen Gruppen.',
    wo: 'Auf Aufklebern und Demonstrationen',
    erzaehlt: '„Die Antifa“ soll ein Verein mit Vorstand und Bezahlung sein.',
    bekannt: 'Es gibt viele unabhängige Gruppen und Einzelne, aber keine '
        'gemeinsame Organisation.',
    aehnlich: ['anarchie', 'hammer_sichel'],
    such: ['links', 'fahnen', 'widerstand'],
    wiki: 'Antifaschistische Aktion',
    wikidata: 'Q42791778',
    bild: Symbolbild(
      'Antifa-Fahne auf Demo in Kiel.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6b/Antifa-Fahne_auf_Demo_in_Kiel.jpg/500px-Antifa-Fahne_auf_Demo_in_Kiel.jpg',
      urheber: 'Michael Brandtner',
      lizenz: 'CC BY 4.0',
      zeigt: 'Fahne auf einer Demonstration in Kiel, 2025',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'schwarze_flagge',
    name: 'Schwarze Flagge',
    gruppe: 'extrem',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Anarchismus, seit den 1880er Jahren',
    bedeutung:
        'Die Fahne ohne Wappen verneint jeden Staat. Schwarz steht dabei '
        'auch für Trauer und Hunger.',
    heute: 'Bei anarchistischen Gruppen und in der Schifffahrt als Warnung.',
    wo: 'Auf Demonstrationen',
    aehnlich: ['anarchie', 'farbe_schwarz'],
    such: ['anarchismus', 'trauer'],
    wiki: 'Schwarze Fahne',
    wikidata: 'Q1436739',
    bild: Symbolbild(
      'Black flag protesters.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bc/Black_flag_protesters.jpg/500px-Black_flag_protesters.jpg',
      urheber: 'Sage Ross',
      lizenz: 'CC BY-SA 2.0',
      zeigt: 'Demonstrierende mit schwarzer Fahne',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'BlackFlag.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d5/BlackFlag.svg/500px-BlackFlag.svg.png',
      urheber: 'Stevo (vectorization)',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'erhobene_faust',
    name: 'Erhobene Faust',
    gruppe: 'extrem',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Arbeiterbewegung, frühes 20. Jahrhundert',
    bedeutung: 'Fünf Finger werden zusammen zur Kraft. Die Faust steht für '
        'Widerstand und Zusammenhalt.',
    heute: 'Bei Gewerkschaften, Frauenbewegung und Black Lives Matter.',
    wo: 'Auf Plakaten und bei den Olympischen Spielen 1968',
    bekannt:
        'Tommie Smith und John Carlos hoben 1968 in Mexiko die Faust gegen '
        'Rassismus und mussten abreisen.',
    aehnlich: ['handschlag', 'roter_stern'],
    such: ['protest', 'solidarität', '1968'],
    wiki: 'Erhobene Faust',
    wikidata: 'Q2543966',
    bild: Symbolbild(
      'Spanish War Children (restored).png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/73/Spanish_War_Children_%28restored%29.png/500px-Spanish_War_Children_%28restored%29.png',
      urheber: 'Locospotter',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'regenbogenfahne',
    name: 'Regenbogenfahne',
    weitere: ['Pride-Flagge'],
    gruppe: 'extrem',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Gilbert Baker, San Francisco, 1978',
    asset: 'assets/images/icons3d/cab_rainbow_cloud.webp',
    bedeutung:
        'Die Farben stehen für die Vielfalt von Menschen und Lebensweisen. '
        'Jede Farbe hatte bei Baker einen eigenen Sinn, etwa Rot für Leben '
        'und Grün für Natur.',
    heute: 'Bei der queeren Bewegung.',
    wo: 'Auf Paraden und an Rathäusern',
    bekannt: 'Regenbogenfahnen nutzten auch Bauern im 16. Jahrhundert und die '
        'italienische Friedensbewegung.',
    aehnlich: ['taube', 'peace'],
    such: ['vielfalt', 'liebe', 'pride'],
    wiki: 'Regenbogenflagge',
    wikidata: 'Q7676378',
    bild: Symbolbild(
      'Rainbow flag in San Francisco.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/02/Rainbow_flag_in_San_Francisco.jpg/500px-Rainbow_flag_in_San_Francisco.jpg',
      urheber: 'Burkhard Mücke',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Flagge am Harvey Milk Plaza in San Francisco',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Gay Pride Flag.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/48/Gay_Pride_Flag.svg/500px-Gay_Pride_Flag.svg.png',
      urheber: 'Guanaco and subsequent editors',
      lizenz: 'Copyrighted free use',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'bundschuh',
    name: 'Bundschuh',
    gruppe: 'extrem',
    kultur: SymbolKultur.europa,
    herkunft: 'Südwestdeutschland, 1493 bis 1517',
    bedeutung: 'Der geschnürte Schuh des Bauern stand gegen den Stiefel der '
        'Ritter. Aufständische malten ihn auf ihre Fahnen.',
    heute: 'In Museen und Ortswappen.',
    wo: 'In Bruchsal und im Elsass',
    aehnlich: ['erhobene_faust', 'sense'],
    such: ['bauernkrieg', 'aufstand', 'schuh'],
    wiki: 'Bundschuh-Bewegung',
    wikidata: 'Q786772',
    bild: Symbolbild(
      'Parasztok támadása.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6a/Parasztok_t%C3%A1mad%C3%A1sa.jpg/500px-Parasztok_t%C3%A1mad%C3%A1sa.jpg',
      urheber: 'Egy XVI. századi augsburgi fametszet után.',
      lizenz: 'Public domain',
      zeigt:
          'Holzschnitt aus dem 16. Jahrhundert: Bauern mit der Bundschuhfahne '
          'umringen einen Ritter',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Bundschuhfahne (brown-on-white version).svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bb/Bundschuhfahne_%28brown-on-white_version%29.svg/500px-Bundschuhfahne_%28brown-on-white_version%29.svg.png',
      urheber: 'Dahn',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
  ),
];
