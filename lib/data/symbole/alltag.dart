// Symbol-Lexikon, Gruppe „Alltag, Warnung und Liebe“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleAlltag = <Symbolzeichen>[
  Symbolzeichen(
    id: 'peace',
    name: 'Peace-Zeichen',
    weitere: ['CND-Symbol'],
    gruppe: 'alltag',
    kultur: SymbolKultur.europa,
    herkunft: 'Gerald Holtom, London, 1958',
    zeichen: '☮',
    asset: 'assets/images/icons3d/peace.webp',
    bedeutung: 'Die Linien verbinden die Flaggenzeichen für N und D: Nuclear '
        'Disarmament, atomare Abrüstung. Gezeichnet wurde es für den '
        'Ostermarsch nach Aldermaston.',
    heute: 'Zeichen für Frieden weltweit.',
    wo: 'Auf Plakaten und Schmuck',
    erzaehlt: 'Es soll ein zerbrochenes Kreuz oder eine „Todesrune“ sein.',
    bekannt:
        'Holtom erklärte den Entwurf selbst. Er dachte zusätzlich an einen '
        'verzweifelten Menschen mit gesenkten Armen.',
    aehnlich: ['friedenstaube', 'algiz', 'victory'],
    such: ['abrüstung', 'hippie', 'ostermarsch'],
    wiki: 'Friedenszeichen',
    wikidata: 'Q510345',
    bild: Symbolbild(
      'Help end demonstrations LCCN2016648568.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/ff/Help_end_demonstrations_LCCN2016648568.jpg/500px-Help_end_demonstrations_LCCN2016648568.jpg',
      urheber: 'Yanker Poster Collection',
      lizenz: 'Public domain',
      zeigt: 'Amerikanisches Plakat gegen den Krieg, Library of Congress',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Peace symbol (bold).svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8c/Peace_symbol_%28bold%29.svg/500px-Peace_symbol_%28bold%29.svg.png',
      urheber: 'Kwamikagami',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'friedenstaube',
    name: 'Friedenstaube',
    gruppe: 'alltag',
    kultur: SymbolKultur.europa,
    herkunft: 'Pablo Picasso, 1949, biblische Wurzel',
    zeichen: '🕊',
    asset: 'assets/images/icons3d/cab_dove.webp',
    bedeutung:
        'Picassos Zeichnung warb für einen Friedenskongress in Paris. Eine '
        'weiße Taube auf Blau stand später für die Friedensbewegung.',
    heute: 'Auf Plakaten und Aufklebern.',
    wo: 'In Museen und an Autos',
    bekannt: 'Picassos Tochter wurde im selben Jahr geboren und heißt Paloma, '
        'Taube.',
    aehnlich: ['taube', 'peace', 'kranich'],
    such: ['frieden', 'picasso', 'noah'],
    wiki: 'Friedenstaube',
    wikidata: 'Q87758078',
    bild: Symbolbild(
      'UN art 1.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fc/UN_art_1.JPG/500px-UN_art_1.JPG',
      urheber: 'Gryffindor',
      lizenz: 'Public domain',
      zeigt:
          'Mosaik im Haus der Vereinten Nationen, Geschenk von Papst Johannes '
          'Paul II., 1979',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'oelzweig',
    name: 'Ölzweig',
    weitere: ['Olivenzweig'],
    gruppe: 'alltag',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechenland und Bibel',
    bedeutung: 'Der Ölbaum braucht viele Jahre ohne Krieg, bis er trägt. Sein '
        'Zweig steht für Frieden und Sieg.',
    heute: 'Im Emblem der UNO und im Siegel der USA.',
    wo: 'In Wappen und auf Medaillen',
    aehnlich: ['taube', 'lorbeerkranz', 'vereinte_nationen'],
    such: ['frieden', 'olive', 'olympia'],
    wiki: 'Olivenbaum',
    wikidata: 'Q37083',
    bild: Symbolbild(
      'Athens - 500-400 BC - silver tetradrachm - head of Athena - owl - Athens Agora Museum.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c8/Athens_-_500-400_BC_-_silver_tetradrachm_-_head_of_Athena_-_owl_-_Athens_Agora_Museum.jpg/500px-Athens_-_500-400_BC_-_silver_tetradrachm_-_head_of_Athena_-_owl_-_Athens_Agora_Museum.jpg',
      urheber: 'ArchaiOptix',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Silbermünze aus Athen. Am Helm der Athene sitzen Olivenblätter',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'herz',
    name: 'Herz',
    weitere: ['Herzform'],
    gruppe: 'alltag',
    kultur: SymbolKultur.europa,
    herkunft: 'Europa, Liebeszeichen seit dem 13. bis 15. Jahrhundert',
    zeichen: '❤',
    asset: 'assets/images/icons3d/heart.webp',
    bedeutung:
        'Die rote Form steht für Liebe und Leben. Sie ähnelt einem echten '
        'Herzen nur wenig.',
    heute: 'Auf Karten, in Nachrichten und am Valentinstag.',
    wo: 'Auf Spielkarten, Bäumen und Telefonen',
    erzaehlt: 'Die Form soll vom Samen der Silphium-Pflanze stammen.',
    bekannt: 'Münzen aus Kyrene zeigen tatsächlich einen solchen Samen. Eine '
        'Verbindung bis ins Mittelalter ist nicht nachgewiesen, Efeublätter '
        'gelten als anderes Vorbild.',
    aehnlich: ['herz_jesu', 'claddagh', 'farbe_rot'],
    such: ['liebe', 'valentin', 'silphium'],
    wiki: 'Herz (Symbol)',
    wikidata: 'Q826930',
    bild: Symbolbild(
      'Playing Card, 1900 (CH 18807545).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3e/Playing_Card%2C_1900_%28CH_18807545%29.jpg/500px-Playing_Card%2C_1900_%28CH_18807545%29.jpg',
      urheber: 'Made by Ferdinand Piatnik and Sons',
      lizenz: 'Public domain',
      zeigt: 'Spielkarte aus Wien, um 1900',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Suit Hearts (open clipart).svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/02/Suit_Hearts_%28open_clipart%29.svg/500px-Suit_Hearts_%28open_clipart%29.svg.png',
      urheber: 'Nicu Buculei, edited by User:DieBuche',
      lizenz: 'CC0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'ring',
    name: 'Ehering',
    weitere: ['Verlobungsring'],
    gruppe: 'alltag',
    kultur: SymbolKultur.antike,
    herkunft: 'Ägypten und Rom',
    zeichen: '💍',
    bedeutung:
        'Ein Reif ohne Anfang und Ende steht für Treue. In Rom gab der Mann '
        'einen Ring als Pfand.',
    heute: 'Bei Hochzeiten.',
    wo: 'An der Hand',
    erzaehlt: 'Vom Ringfinger soll eine Ader direkt zum Herzen führen.',
    bekannt: 'Das schrieben schon antike Autoren. Anatomisch gibt es diese '
        'besondere Ader nicht.',
    aehnlich: ['claddagh', 'ouroboros', 'lemniskate'],
    such: ['hochzeit', 'treue', 'finger'],
    wiki: 'Ring (Schmuck)',
    wikidata: 'Q842096',
    bild: Symbolbild(
      'Byzantine - Marriage Ring - Walters 571715 - Top.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a3/Byzantine_-_Marriage_Ring_-_Walters_571715_-_Top.jpg/500px-Byzantine_-_Marriage_Ring_-_Walters_571715_-_Top.jpg',
      urheber: 'Walters Art Museum',
      lizenz: 'Public domain',
      zeigt: 'Byzantinischer Ehering, Walters Art Museum',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'rose',
    name: 'Rose',
    gruppe: 'alltag',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Persien, Griechenland und Europa',
    zeichen: '🌹',
    asset: 'assets/images/icons3d/cab_rose.webp',
    bedeutung:
        'Die Rose steht für Liebe, mit ihren Dornen auch für Schmerz. Über '
        'Tischen oder Beichtstühlen mahnte sie zum Schweigen: sub rosa, '
        '„unter der Rose“.',
    heute: 'Als Blume der Liebe und in Wappen.',
    wo: 'In Gärten, Kirchenfenstern und am 1. Mai',
    bekannt:
        'Die Tudor-Rose in Rot und Weiß zeigte das Ende des Rosenkriegs in '
        'England.',
    aehnlich: ['rosenkreuz', 'lutherrose', 'lilie'],
    such: ['liebe', 'schweigen', 'tudor'],
    wiki: 'Rosen',
    wikidata: 'Q34687',
    bild: Symbolbild(
      'Hundsrose.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cc/Hundsrose.jpg/500px-Hundsrose.jpg',
      urheber: 'Walter J. Pilsak , Waldsassen',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'schluessel',
    name: 'Schlüssel',
    gruppe: 'alltag',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Antike',
    zeichen: '🔑',
    asset: 'assets/images/icons3d/key.webp',
    bedeutung: 'Der Schlüssel steht für Zugang, Vertrauen und Geheimnis. '
        'Hausfrauen trugen das Schlüsselbund als Zeichen ihrer Macht im '
        'Haus.',
    heute: 'In Wappen, etwa von Bremen, und bei Passwörtern.',
    wo: 'In Wappen und auf Schmuck',
    aehnlich: ['schluessel_petri', 'nsa_siegel', 'janus'],
    such: ['zugang', 'geheimnis', 'bremen'],
    wiki: 'Schlüssel',
    wikidata: 'Q132041',
    bild: Symbolbild(
      'Bronze ring key MET DP124936.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6e/Bronze_ring_key_MET_DP124936.jpg/500px-Bronze_ring_key_MET_DP124936.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC0',
      zeigt: 'Römischer Schlüssel aus Bronze',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'apfel',
    name: 'Apfel',
    weitere: ['Paradiesapfel'],
    gruppe: 'alltag',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Griechenland und Christentum',
    zeichen: '🍎',
    asset: 'assets/images/icons3d/cab_apple.webp',
    bedeutung:
        'Der Apfel steht für Versuchung, Liebe und Wissen. Im griechischen '
        'Mythos löste ein goldener Apfel den Trojanischen Krieg aus.',
    heute: 'In Märchen und Logos.',
    wo: 'In Paradiesbildern',
    erzaehlt: 'Eva soll einen Apfel gegessen haben.',
    bekannt:
        'In der Bibel steht nur „Frucht“. Auf Lateinisch heißt malum sowohl '
        '„Apfel“ als auch „Übel“, das half dem Bild.',
    aehnlich: ['apfel_logo', 'schlange', 'reichsapfel'],
    such: ['paradies', 'eva', 'versuchung'],
    wiki: 'Kulturapfel',
    wikidata: 'Q18674606',
    bild: Symbolbild(
      'Duerers Paradiesschlange 1507.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/7/73/Duerers_Paradiesschlange_1507.jpg',
      urheber: 'Albrecht Dürer',
      lizenz: 'Public domain',
      zeigt: 'Ausschnitt aus Albrecht Dürers „Adam und Eva“, 1507',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'ostereier',
    name: 'Osterei',
    gruppe: 'alltag',
    kultur: SymbolKultur.christentum,
    herkunft: 'Persien und Christentum',
    zeichen: '🥚',
    bedeutung:
        'Aus der harten Schale kommt Leben. Christen sahen darin das Grab, '
        'aus dem Jesus auferstand. Im Iran schenkt man Eier zu Neujahr.',
    heute: 'Zu Ostern.',
    wo: 'Auf Märkten und in Nestern',
    bekannt:
        'Während der Fastenzeit durfte man keine Eier essen. Zu Ostern gab '
        'es deshalb besonders viele.',
    aehnlich: ['hase', 'lamm'],
    such: ['ostern', 'leben', 'frühling'],
    wiki: 'Osterei',
    wikidata: 'Q163886',
    bild: Symbolbild(
      'Painted Easter Egg - Pysanky Museum - Kolomiya - The Carpathians - Ukraine - 01 (27217730441) (2).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7f/Painted_Easter_Egg_-_Pysanky_Museum_-_Kolomiya_-_The_Carpathians_-_Ukraine_-_01_%2827217730441%29_%282%29.jpg/500px-Painted_Easter_Egg_-_Pysanky_Museum_-_Kolomiya_-_The_Carpathians_-_Ukraine_-_01_%2827217730441%29_%282%29.jpg',
      urheber: 'Adam Jones from Kelowna, BC, Canada',
      lizenz: 'CC BY-SA 2.0',
      zeigt: 'Bemaltes Ei aus dem Museum in Kolomyja, Ukraine',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'waage_gerechtigkeit',
    name: 'Justitia',
    weitere: ['Waage und Augenbinde'],
    gruppe: 'alltag',
    kultur: SymbolKultur.antike,
    herkunft: 'Ägypten, Griechenland und Rom',
    zeichen: '⚖',
    asset: 'assets/images/icons3d/scales.webp',
    bedeutung: 'Die Waage wägt Gründe, das Schwert setzt das Urteil durch. Die '
        'Augenbinde steht für ein Urteil ohne Ansehen der Person.',
    heute: 'An Gerichten.',
    wo: 'In Frankfurt auf dem Römerberg',
    bekannt:
        'Die Binde war anfangs Spott: In einem Buch von 1494 verbindet ein '
        'Narr der Justitia die Augen. Die Frankfurter Figur trägt keine.',
    aehnlich: ['feder_maat', 'waage', 'schwert'],
    such: ['recht', 'gericht', 'schwert'],
    wiki: 'Justitia',
    wikidata: 'Q1102307',
    bild: Symbolbild(
      'Maison du Renard (Brussels) - Detail of the statue of Lady Justice (Justicia).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/16/Maison_du_Renard_%28Brussels%29_-_Detail_of_the_statue_of_Lady_Justice_%28Justicia%29.jpg/500px-Maison_du_Renard_%28Brussels%29_-_Detail_of_the_statue_of_Lady_Justice_%28Justicia%29.jpg',
      urheber: 'iMahesh',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Justitia an einem Haus in Brüssel',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'schwert',
    name: 'Schwert',
    gruppe: 'alltag',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Bronzezeit',
    zeichen: '⚔',
    asset: 'assets/images/icons3d/cab_sword_hands.webp',
    bedeutung: 'Das Schwert steht für Macht, Kampf und Unterscheidung. Könige '
        'schlugen damit Ritter.',
    heute: 'In Wappen und im Tarot.',
    wo: 'In Museen und Sagen',
    aehnlich: ['waage_gerechtigkeit', 'zulfikar', 'akofena'],
    such: ['ritter', 'macht', 'excalibur'],
    wiki: 'Schwert',
    wikidata: 'Q12791',
    bild: Symbolbild(
      'Albion Hospitaller Medieval Sword 1 (6092737619) (II).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/94/Albion_Hospitaller_Medieval_Sword_1_%286092737619%29_%28II%29.jpg/500px-Albion_Hospitaller_Medieval_Sword_1_%286092737619%29_%28II%29.jpg',
      urheber: 'Søren Niedziella from Denmark',
      lizenz: 'CC BY 2.0',
      zeigt: 'Nachbau eines mittelalterlichen Schwerts',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'sanduhr',
    name: 'Sanduhr',
    weitere: ['Stundenglas'],
    gruppe: 'alltag',
    kultur: SymbolKultur.europa,
    herkunft: 'Europa, 14. Jahrhundert',
    zeichen: '⏳',
    asset: 'assets/images/icons3d/hourglass.webp',
    bedeutung:
        'Der Sand rinnt unaufhaltsam. Das Glas steht für die Lebenszeit und '
        'hängt oft am Tod mit der Sense.',
    heute: 'Als Zeichen fürs Warten am Computer.',
    wo: 'Auf alten Grabsteinen und Piratenflaggen',
    aehnlich: ['sense', 'totenkopf_loge', 'saturn'],
    such: ['zeit', 'vergänglichkeit', 'tod'],
    wiki: 'Sanduhr',
    wikidata: 'Q179904',
    bild: Symbolbild(
      'Hourglass Lisboa Tomb.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fb/Hourglass_Lisboa_Tomb.JPG/500px-Hourglass_Lisboa_Tomb.JPG',
      urheber: 'Jamcelsus at lb.wikipedia',
      lizenz: 'CC BY-SA 3.0 lu',
      zeigt: 'Geflügelte Sanduhr an einem Grab in Lissabon',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'sense',
    name: 'Sensenmann',
    weitere: ['Sense'],
    gruppe: 'alltag',
    kultur: SymbolKultur.europa,
    herkunft: 'Europa, nach der Pest im 14. Jahrhundert',
    bedeutung: 'Der Tod mäht die Menschen wie Gras. Das Gerippe mit Sense '
        'verbreitete sich in der Zeit der großen Pest.',
    heute: 'In Filmen und auf Tarotkarten.',
    wo: 'In Totentänzen, etwa in Lübeck und Basel',
    aehnlich: ['sanduhr', 'totenkopf', 'saturn'],
    such: ['tod', 'pest', 'totentanz'],
    wiki: 'Sensenmann',
    wikidata: 'Q161936',
    bild: Symbolbild(
      'SépultureCathelineau.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ac/S%C3%A9pultureCathelineau.JPG/500px-S%C3%A9pultureCathelineau.JPG',
      urheber:
          'No machine-readable author provided. Kirtap assumed (based on copyright claims).',
      lizenz: 'CC BY 2.5',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'spirale',
    name: 'Spirale',
    gruppe: 'alltag',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Altsteinzeit und Jungsteinzeit',
    zeichen: '🌀',
    asset: 'assets/images/icons3d/spiral.webp',
    bedeutung: 'Die Linie windet sich nach innen oder außen. Sie steht für '
        'Wachstum, Wandel und den Weg zur Mitte.',
    heute: 'In Kunst, Schmuck und Hypnosebildern.',
    wo: 'In Newgrange, auf Schnecken und Galaxien',
    bekannt: 'Über die Bedeutung der steinzeitlichen Spiralen weiß man nichts '
        'Sicheres.',
    aehnlich: ['triskele', 'labyrinth', 'koru'],
    such: ['wachstum', 'steinzeit', 'galaxie'],
    wiki: 'Spirale',
    wikidata: 'Q189114',
    bild: Symbolbild(
      'Newgrange Entrance Stone - Flickr - Qole Pejorian.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c0/Newgrange_Entrance_Stone_-_Flickr_-_Qole_Pejorian.jpg/500px-Newgrange_Entrance_Stone_-_Flickr_-_Qole_Pejorian.jpg',
      urheber: 'Alan Bruce from Kelowna, Canada',
      lizenz: 'CC BY 2.0',
      zeigt: 'Stein am Eingang von Newgrange, Irland',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'recycling',
    name: 'Recyclingzeichen',
    weitere: ['Drei Pfeile'],
    gruppe: 'alltag',
    kultur: SymbolKultur.amerika,
    herkunft: 'Gary Anderson, USA, 1970',
    asset: 'assets/images/icons3d/cab_globe.webp',
    bedeutung:
        'Drei Pfeile bilden ein Möbiusband: sammeln, verwerten, neu kaufen. '
        'Gezeichnet hat es ein Student für einen Wettbewerb.',
    heute: 'Auf Verpackungen.',
    wo: 'Auf Flaschen und Kartons',
    erzaehlt: 'Jedes Dreieck mit Zahl soll bedeuten, dass der Kunststoff '
        'wiederverwertet wird.',
    bekannt: 'Die Zahl nennt nur die Art des Kunststoffs. Auch der Grüne Punkt '
        'sagt nur, dass für die Entsorgung bezahlt wurde.',
    aehnlich: ['lemniskate', 'triskele', 'farbe_gruen'],
    such: ['umwelt', 'plastik', 'müll'],
    wiki: 'Recycling-Code',
    wikidata: 'Q219534',
    bild: Symbolbild(
      'Recycling bin bottles&cans.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/86/Recycling_bin_bottles%26cans.jpg/500px-Recycling_bin_bottles%26cans.jpg',
      urheber: 'J.smith',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Sammelbehälter in einem Park in Kalifornien',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Reciclagem.png',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/1/12/Reciclagem.png',
      urheber: 'Marcelo Reis',
      lizenz: 'CC BY-SA 3.0',
    ),
  ),
  Symbolzeichen(
    id: 'radioaktiv',
    name: 'Strahlenwarnzeichen',
    weitere: ['Trefoil'],
    gruppe: 'alltag',
    kultur: SymbolKultur.amerika,
    herkunft: 'Berkeley, Kalifornien, 1946',
    asset: 'assets/images/icons3d/atom.webp',
    bedeutung: 'Drei Flügel gehen von einem Punkt aus. Das Zeichen warnt vor '
        'ionisierender Strahlung.',
    heute: 'In Kliniken, Laboren und Kraftwerken.',
    wo: 'An Türen und Behältern',
    bekannt: '2007 kam ein rotes Zusatzzeichen mit Totenkopf und fliehender '
        'Person dazu, weil viele das alte nicht verstanden.',
    aehnlich: ['biogefahr', 'hochspannung', 'gift'],
    such: ['strahlung', 'atom', 'warnung'],
    wiki: 'Strahlenwarnzeichen',
    wikidata: 'Q13404247',
    bild: Symbolbild(
      'Krasnoselye PSRER Radiation warning sign 2026-04-20.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c7/Krasnoselye_PSRER_Radiation_warning_sign_2026-04-20.jpg/500px-Krasnoselye_PSRER_Radiation_warning_sign_2026-04-20.jpg',
      urheber: 'Budgawl',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Warnschild in Krasnoselje, Belarus',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Radioactive.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b5/Radioactive.svg/500px-Radioactive.svg.png',
      urheber: 'Cary Bass',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'biogefahr',
    name: 'Biogefährdung',
    weitere: ['Biohazard'],
    gruppe: 'alltag',
    kultur: SymbolKultur.amerika,
    herkunft: 'Dow Chemical, USA, 1966',
    asset: 'assets/images/icons3d/cab_microscope.webp',
    bedeutung:
        'Drei offene Ringe liegen über einem Kreis. Die Gestalter suchten '
        'absichtlich eine Form, die noch nichts bedeutet und sich gut '
        'einprägt.',
    heute: 'In Laboren und Krankenhäusern.',
    wo: 'Auf Abfallbehältern und in Zombiefilmen',
    aehnlich: ['radioaktiv', 'gift', 'triskele'],
    such: ['labor', 'virus', 'warnung'],
    wiki: 'Biogefährdung',
    wikidata: 'Q864488',
    bild: Symbolbild(
      'Biohazard bag.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/05/Biohazard_bag.jpg/500px-Biohazard_bag.jpg',
      urheber: 'Community Emergency Response Team (CERT)',
      lizenz: 'Public domain',
      zeigt: 'Beutel für medizinischen Abfall',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'ISO 7010 W009.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f5/ISO_7010_W009.svg/500px-ISO_7010_W009.svg.png',
      urheber: 'MaxxL',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'gift',
    name: 'Giftzeichen',
    weitere: ['Totenkopf auf Flaschen'],
    gruppe: 'alltag',
    kultur: SymbolKultur.europa,
    herkunft: '19. Jahrhundert',
    zeichen: '☠',
    asset: 'assets/images/icons3d/cab_skull.webp',
    bedeutung:
        'Der Schädel warnt davor, etwas zu schlucken oder einzuatmen. Heute '
        'steht er in einer roten Raute.',
    heute: 'Auf Chemikalien.',
    wo: 'Im Labor und im Baumarkt',
    bekannt: 'Kinder dachten teils an Piraten. In den USA entstand deshalb '
        'zusätzlich das grüne Gesicht „Mr. Yuk“.',
    aehnlich: ['totenkopf', 'radioaktiv', 'biogefahr'],
    such: ['chemie', 'warnung', 'schädel'],
    wiki: 'Gefahrensymbol',
    wikidata: 'Q900971',
    bild: Symbolbild(
      'Green Glass poison bottle Wellcome L0036279.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5e/Green_Glass_poison_bottle_Wellcome_L0036279.jpg/500px-Green_Glass_poison_bottle_Wellcome_L0036279.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY 4.0',
      zeigt: 'Alte Giftflasche, Wellcome Collection',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'GHS-pictogram-skull.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/58/GHS-pictogram-skull.svg/500px-GHS-pictogram-skull.svg.png',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'hochspannung',
    name: 'Hochspannungszeichen',
    weitere: ['Blitz im Dreieck'],
    gruppe: 'alltag',
    kultur: SymbolKultur.europa,
    herkunft: 'Seit Beginn der Stromversorgung',
    zeichen: '⚡',
    asset: 'assets/images/icons3d/lightning.webp',
    bedeutung:
        'Der Blitz im gelben Dreieck warnt vor gefährlicher elektrischer '
        'Spannung.',
    heute: 'An Masten und Schaltkästen.',
    wo: 'An Trafohäusern',
    aehnlich: ['blitz', 'radioaktiv'],
    such: ['strom', 'warnung', 'dreieck'],
    wiki: 'Elektrische Spannung',
    wikidata: 'Q25428',
    bild: Symbolbild(
      'High-voltage warning sign in Belgrade.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/da/High-voltage_warning_sign_in_Belgrade.jpg/500px-High-voltage_warning_sign_in_Belgrade.jpg',
      urheber: 'Андрей Романенко',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Warnschild in Belgrad',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'DIN 4844-2 Warnung vor gef el Spannung D-W008.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/70/DIN_4844-2_Warnung_vor_gef_el_Spannung_D-W008.svg/500px-DIN_4844-2_Warnung_vor_gef_el_Spannung_D-W008.svg.png',
      urheber: 'Torsten Henning',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'stoppschild',
    name: 'Stoppschild',
    gruppe: 'alltag',
    kultur: SymbolKultur.weltweit,
    herkunft: 'USA, 1915, achteckig seit 1923',
    zeichen: '🛑',
    asset: 'assets/images/icons3d/square_sign.webp',
    bedeutung:
        'Das Achteck erkennt man auch von hinten oder verschneit. Deshalb '
        'hat kein anderes Schild diese Form.',
    heute: 'Im Straßenverkehr.',
    wo: 'An Kreuzungen',
    aehnlich: ['farbe_rot', 'andreaskreuz'],
    such: ['verkehr', 'achteck', 'halt'],
    wiki: 'Stoppschild',
    wikidata: 'Q250429',
    bild: Symbolbild(
      'STOP sign.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f9/STOP_sign.jpg/500px-STOP_sign.jpg',
      urheber: 'Bidgee',
      lizenz: 'CC BY 3.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'rollstuhl',
    name: 'Rollstuhlzeichen',
    weitere: ['Barrierefrei'],
    gruppe: 'alltag',
    kultur: SymbolKultur.europa,
    herkunft: 'Susanne Koefoed, Dänemark, 1968',
    asset: 'assets/images/icons3d/cab_person.webp',
    bedeutung:
        'Das Zeichen weist auf Zugänge ohne Stufen hin. Anfangs hatte die '
        'Figur keinen Kopf, er kam kurz darauf dazu.',
    heute: 'An Parkplätzen, Toiletten und Aufzügen.',
    wo: 'In jeder Stadt',
    aehnlich: ['herz'],
    such: ['barrierefrei', 'zugang', 'behinderung'],
    wikidata: 'Q2326276',
    bild: Symbolbild(
      'VT State House Parking Sign 20060105.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5c/VT_State_House_Parking_Sign_20060105.jpg/500px-VT_State_House_Parking_Sign_20060105.jpg',
      urheber: 'Niranjan Arminius',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Parkplatzschild in den USA',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'MUTCD D9-6.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f2/MUTCD_D9-6.svg/500px-MUTCD_D9-6.svg.png',
      urheber: 'Ltljltlj ( talk · contribs )',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'notausgang',
    name: 'Rettungszeichen',
    weitere: ['Laufendes Männchen'],
    gruppe: 'alltag',
    kultur: SymbolKultur.japan,
    herkunft: 'Yukio Ota, Japan, um 1980',
    zeichen: '🏃',
    asset: 'assets/images/icons3d/cab_person.webp',
    bedeutung: 'Eine Figur läuft durch eine Tür ins Freie. Das Bild ist ohne '
        'Sprache verständlich.',
    heute: 'In Gebäuden weltweit.',
    wo: 'Über Notausgängen',
    aehnlich: ['rollstuhl', 'stoppschild'],
    such: ['flucht', 'grün', 'tür'],
    wiki: 'Rettungszeichen',
    wikidata: 'Q2146470',
    bild: Symbolbild(
      'Notausgang - 21.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/39/Notausgang_-_21.jpg/500px-Notausgang_-_21.jpg',
      urheber: 'RandomDuck5000',
      lizenz: 'CC BY-SA 4.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'at_zeichen',
    name: 'At-Zeichen',
    weitere: ['Klammeraffe'],
    gruppe: 'alltag',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Kaufmannsschrift des Mittelalters und der Neuzeit',
    zeichen: '@',
    bedeutung:
        'Händler schrieben es für „zu je“ vor Preisen. Ray Tomlinson wählte '
        'es 1971 für E-Mail-Adressen, weil es in keinem Namen vorkommt.',
    heute: 'In jeder E-Mail-Adresse.',
    wo: 'Auf Tastaturen',
    bekannt: 'In Italien heißt es „Schnecke“, in Tschechien „Rollmops“.',
    aehnlich: ['und_zeichen', 'dollarzeichen'],
    such: ['email', 'computer', 'schrift'],
    wiki: 'At-Zeichen',
    wikidata: 'Q10714',
    bild: Symbolbild(
      'Moma tife 02.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b0/Moma_tife_02.JPG/500px-Moma_tife_02.JPG',
      urheber: 'Jim.henderson',
      lizenz: 'CC0',
      zeigt: 'Das Zeichen in einer Ausstellung des Museum of Modern Art, New '
          'York',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'und_zeichen',
    name: 'Und-Zeichen',
    weitere: ['Kaufmanns-Und', 'Et-Zeichen'],
    gruppe: 'alltag',
    kultur: SymbolKultur.antike,
    herkunft: 'Rom, 1. Jahrhundert',
    zeichen: '&',
    bedeutung:
        'Das Zeichen ist aus den Buchstaben e und t entstanden, lateinisch '
        'für „und“.',
    heute: 'In Firmennamen.',
    wo: 'Auf Schildern und Tastaturen',
    bekannt: 'In manchen Schriften kann man E und t noch gut erkennen.',
    aehnlich: ['at_zeichen', 'omega'],
    such: ['schrift', 'firma', 'latein'],
    wiki: 'Et-Zeichen',
    wikidata: 'Q11213',
    bild: Symbolbild(
      'Esperluette en bois.JPG',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/f/f9/Esperluette_en_bois.JPG',
      urheber: 'Gilbert Bochenek',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Drucktype aus Holz, 21 Zentimeter hoch',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'strichcode',
    name: 'Strichcode',
    weitere: ['Barcode'],
    gruppe: 'alltag',
    kultur: SymbolKultur.amerika,
    herkunft: 'USA, erster Verkauf 1974',
    asset: 'assets/images/icons3d/numbers.webp',
    bedeutung:
        'Dicke und dünne Striche stehen für Ziffern, die eine Kasse lesen '
        'kann.',
    heute: 'Auf fast jeder Ware.',
    wo: 'Im Supermarkt',
    erzaehlt:
        'In jedem Code soll die Zahl 666 stecken. Deshalb streichen manche '
        'Hersteller ihn durch.',
    bekannt: 'Die drei längeren Striche links, in der Mitte und rechts trennen '
        'Abschnitte und bedeuten keine Ziffer. Nur zufällig ähneln sie der '
        'Sechs.',
    aehnlich: ['zahl_666', 'maschinenpunkte'],
    such: ['kasse', '666', 'ware'],
    wiki: 'Strichcode',
    wikidata: 'Q856',
    bild: Symbolbild(
      'Defect Double Printing Ghost Print.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8c/Defect_Double_Printing_Ghost_Print.jpg/500px-Defect_Double_Printing_Ghost_Print.jpg',
      urheber: 'Encik Tekateki',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Etikett einer Lebensmittelpackung',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'EAN-13-5901234123457.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a2/EAN-13-5901234123457.svg/500px-EAN-13-5901234123457.svg.png',
      urheber: 'Sakurambo',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'ein_aus',
    name: 'Ein-Aus-Zeichen',
    weitere: ['Power-Symbol'],
    gruppe: 'alltag',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Internationale Norm, 1970er Jahre',
    asset: 'assets/images/icons3d/cab_bulb.webp',
    bedeutung:
        'Ein Kreis steht für null, ein Strich für eins, aus und ein. Das '
        'Bereitschaftszeichen verbindet beide.',
    heute: 'An fast jedem Gerät.',
    wo: 'An Schaltern und Tasten',
    aehnlich: ['null', 'lemniskate'],
    such: ['strom', 'gerät', 'schalter'],
    wikidata: 'Q7236623',
    bild: Symbolbild(
      'Power button on a Lenovo T60 ThinkPad.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bf/Power_button_on_a_Lenovo_T60_ThinkPad.jpg/500px-Power_button_on_a_Lenovo_T60_ThinkPad.jpg',
      urheber: 'Joe Loong',
      lizenz: 'CC BY-SA 2.0',
      zeigt: 'Einschaltknopf eines Laptops',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'IEC5009 Standby Symbol.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b2/IEC5009_Standby_Symbol.svg/500px-IEC5009_Standby_Symbol.svg.png',
      urheber: 'User:Klork',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'regenbogen',
    name: 'Regenbogen',
    gruppe: 'alltag',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Bibel, Norden und Griechenland',
    zeichen: '🌈',
    asset: 'assets/images/icons3d/cab_rainbow_cloud.webp',
    bedeutung:
        'In der Bibel verspricht Gott Noah mit dem Bogen, keine Flut mehr '
        'zu schicken. Im Norden ist er die Brücke Bifröst, in Griechenland '
        'der Weg der Botin Iris.',
    heute: 'Als Zeichen für Hoffnung und Vielfalt.',
    wo: 'Am Himmel, auf Fahnen',
    erzaehlt: 'Am Ende soll ein Topf Gold stehen.',
    bekannt: 'Das Ende erreicht niemand: Jeder sieht seinen eigenen Bogen, der '
        'sich mit ihm bewegt.',
    aehnlich: ['regenbogenfahne', 'regenbogenschlange'],
    such: ['noah', 'hoffnung', 'bifröst'],
    wiki: 'Regenbogen',
    wikidata: 'Q1052',
    bild: Symbolbild(
      'Double-alaskan-rainbow.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5c/Double-alaskan-rainbow.jpg/500px-Double-alaskan-rainbow.jpg',
      urheber: 'Eric Rolph at English Wikipedia',
      lizenz: 'CC BY-SA 2.5',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'brauerstern',
    name: 'Brauerstern',
    weitere: ['Bierstern', 'Zoigl'],
    gruppe: 'alltag',
    kultur: SymbolKultur.europa,
    herkunft: 'Nürnberg und Oberpfalz, seit dem 14. Jahrhundert',
    zeichen: '✡',
    asset: 'assets/images/icons3d/hexagram.webp',
    bedeutung:
        'Der Sechsstern zeigte, wo es frisch gebrautes Bier gab. Er wird '
        'als Feuer, Wasser und Luft oder als Schutz vor Brand gedeutet.',
    heute: 'An Wirtshäusern, vor allem in der Oberpfalz.',
    wo: 'Auf Zunftschildern',
    bekannt: 'Mit dem Davidstern hat er keine gemeinsame Geschichte, es ist '
        'dieselbe Form.',
    aehnlich: ['hexagramm', 'davidstern'],
    such: ['bier', 'zunft', 'oberpfalz'],
    wiki: 'Brauerstern',
    wikidata: 'Q896038',
    bild: Symbolbild(
      'VLB 0180.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/79/VLB_0180.JPG/500px-VLB_0180.JPG',
      urheber: 'Dtuk',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'sechsstern_rosette',
    name: 'Sechsblättrige Rosette',
    weitere: ['Hexenzeichen', 'Alpenrose'],
    gruppe: 'alltag',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Orient, Europa, seit der Bronzezeit',
    bedeutung: 'Sechs Zirkelschläge ergeben eine Blüte. An Wiegen, Balken und '
        'Möbeln sollte sie schützen oder einfach schmücken.',
    heute: 'In Volkskunst der Alpen und der Basken.',
    wo: 'An Bauernhäusern und Ossuaren',
    aehnlich: ['samen_des_lebens', 'blume_des_lebens'],
    such: ['zirkel', 'volkskunst', 'schutz'],
    wiki: 'Rosette (Ornament)',
    wikidata: 'Q1277215',
    bild: Symbolbild(
      'Flickr - Nicholas T - Barn Style (2).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/82/Flickr_-_Nicholas_T_-_Barn_Style_%282%29.jpg/500px-Flickr_-_Nicholas_T_-_Barn_Style_%282%29.jpg',
      urheber: 'Nicholas A. Tonelli from Pennsylvania, USA',
      lizenz: 'CC BY 2.0',
      zeigt: 'Scheune in Pennsylvania, USA, mit Sternen und Rosetten',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Orna115-Rosetten.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ec/Orna115-Rosetten.png/500px-Orna115-Rosetten.png',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
];
