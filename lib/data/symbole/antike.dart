// Symbol-Lexikon, Gruppe „Griechenland und Rom“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleAntike = <Symbolzeichen>[
  Symbolzeichen(
    id: 'hermesstab',
    name: 'Hermesstab',
    weitere: ['Caduceus', 'Merkurstab'],
    gruppe: 'antike',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechenland, Vorbilder in Mesopotamien',
    bedeutung:
        'Zwei Schlangen winden sich um einen geflügelten Stab. Er gehört '
        'dem Götterboten Hermes und steht für Handel, Verhandlung und '
        'sicheren Weg.',
    heute: 'Zeichen des Handels, in den USA auch der Medizin.',
    wo: 'An Börsen, Handelskammern und Apotheken',
    bekannt:
        'Medizinisches Zeichen ist eigentlich der Äskulapstab mit nur einer '
        'Schlange. Die Verwechslung verbreitete sich, als das Sanitätskorps '
        'der US-Armee 1902 den Hermesstab übernahm.',
    aehnlich: ['aeskulapstab', 'merkur', 'schlange'],
    such: ['schlangen', 'handel', 'bote'],
    wiki: 'Hermesstab',
    wikidata: 'Q238577',
    bild: Symbolbild(
      'Bronze finial of a kerykeion (herald\'s staff) MET DP21009.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/ff/Bronze_finial_of_a_kerykeion_%28herald%27s_staff%29_MET_DP21009.jpg/500px-Bronze_finial_of_a_kerykeion_%28herald%27s_staff%29_MET_DP21009.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC0',
      zeigt: 'Griechische Bronzespitze eines Heroldsstabs',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Caduceus.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/57/Caduceus.svg/500px-Caduceus.svg.png',
      urheber: 'Original: Rama Vector: Eliot Lash',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'aeskulapstab',
    name: 'Äskulapstab',
    weitere: ['Asklepiosstab'],
    gruppe: 'antike',
    kultur: SymbolKultur.antike,
    herkunft:
        'Griechenland, Kult des Asklepios, seit etwa 5. Jahrhundert v. Chr.',
    zeichen: '⚕',
    asset: 'assets/images/icons3d/asclepius.webp',
    bedeutung:
        'Eine Schlange windet sich um den Stab des Heilgottes Asklepios. '
        'Weil sie sich häutet, steht sie für Erneuerung und Heilung.',
    heute: 'Zeichen von Ärzten, Rettungsdienst und '
        'Weltgesundheitsorganisation.',
    wo: 'An Praxen, Rettungswagen und Apotheken',
    erzaehlt: 'Der Stab soll einen Wurm zeigen, der auf ein Holz gewickelt aus '
        'der Haut gezogen wird.',
    bekannt:
        'Diese Behandlung des Medinawurms gab es. Antike Bilder zeigen aber '
        'deutlich eine Schlange, und im Heiligtum von Epidauros lebten '
        'zahme Schlangen.',
    aehnlich: ['hermesstab', 'schlange', 'schale_hygieia'],
    such: ['medizin', 'arzt', 'heilung'],
    wiki: 'Äskulapstab',
    wikidata: 'Q223377',
    bild: Symbolbild(
      'Statuette of Asclepius from Epidaurus (2nd – 1st cent. B.C.) at the National Archaeological Museum of Athens on 22 July 2018.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/99/Statuette_of_Asclepius_from_Epidaurus_%282nd_%E2%80%93_1st_cent._B.C.%29_at_the_National_Archaeological_Museum_of_Athens_on_22_July_2018.jpg/500px-Statuette_of_Asclepius_from_Epidaurus_%282nd_%E2%80%93_1st_cent._B.C.%29_at_the_National_Archaeological_Museum_of_Athens_on_22_July_2018.jpg',
      urheber: 'George E. Koronaios',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Statuette des Asklepios aus Epidauros, 150 bis 100 v. Chr.',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Esclapius stick 1.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f2/Esclapius_stick_1.svg/500px-Esclapius_stick_1.svg.png',
      urheber: 'Luigi Chiesa',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'schale_hygieia',
    name: 'Schale der Hygieia',
    weitere: ['Apothekenschlange'],
    gruppe: 'antike',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechenland, als Apothekenzeichen seit dem 18. Jahrhundert',
    bedeutung:
        'Eine Schlange trinkt aus der Schale der Göttin der Gesundheit. Von '
        'Hygieia kommt das Wort Hygiene.',
    heute: 'Zeichen der Apotheken in vielen Ländern.',
    wo: 'An Apotheken',
    bekannt: 'Das deutsche rote A enthält ebenfalls Kelch und Schlange.',
    aehnlich: ['aeskulapstab'],
    such: ['apotheke', 'gesundheit'],
    wiki: 'Hygieia',
    wikidata: 'Q202257',
    bild: Symbolbild(
      'Asclepios und Hygieia, Silbermünze Korinth.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/05/Asclepios_und_Hygieia%2C_Silberm%C3%BCnze_Korinth.JPG/500px-Asclepios_und_Hygieia%2C_Silberm%C3%BCnze_Korinth.JPG',
      urheber: 'HJunghans',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Silbermünze aus Korinth mit Asklepios und Hygieia',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'dreizack',
    name: 'Dreizack',
    weitere: ['Trident'],
    gruppe: 'antike',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechenland, Waffe des Poseidon',
    zeichen: '🔱',
    asset: 'assets/images/icons3d/trident.webp',
    bedeutung: 'Mit dem Dreizack wühlt Poseidon das Meer auf. Er steht für '
        'Herrschaft über das Wasser.',
    heute: 'Im Staatswappen von Barbados und als Form im Wappen der Ukraine.',
    wo: 'An Brunnen und auf Münzen',
    bekannt: 'Das ukrainische Zeichen geht auf die Großfürsten von Kiew zurück '
        'und nicht auf Poseidon.',
    aehnlich: ['neptun', 'trishula', 'ukraine_tryzub'],
    such: ['meer', 'poseidon', 'neptun'],
    wiki: 'Dreizack',
    wikidata: 'Q271628',
    bild: Symbolbild(
      'Neptune statue, Bristol.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dd/Neptune_statue%2C_Bristol.jpg/500px-Neptune_statue%2C_Bristol.jpg',
      urheber: 'The wub',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Neptun-Statue in Bristol',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'blitz',
    name: 'Blitzbündel',
    weitere: ['Donnerkeil'],
    gruppe: 'antike',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechenland und Vorderer Orient',
    zeichen: '⚡',
    asset: 'assets/images/icons3d/lightning.webp',
    bedeutung:
        'Der Blitz ist die Waffe des Zeus. Er steht für plötzliche Macht '
        'und göttliches Urteil.',
    heute: 'Zeichen für Strom, Spannung und Schnelligkeit.',
    wo: 'Auf Münzen, an Strommasten und auf Ladekabeln',
    bekannt:
        'Der verdoppelte Blitz in Runenform war Abzeichen der SS und ist in '
        'Deutschland verboten.',
    aehnlich: ['thorshammer', 'vajra', 'hochspannung'],
    such: ['zeus', 'donner', 'strom'],
    wiki: 'Donnerkeil (Mythologie)',
    wikidata: 'Q3079833',
    bild: Symbolbild(
      'Jupiter Smyrna Louvre Ma13, Ausschnitt.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/86/Jupiter_Smyrna_Louvre_Ma13%2C_Ausschnitt.jpg/500px-Jupiter_Smyrna_Louvre_Ma13%2C_Ausschnitt.jpg',
      urheber: 'Marie-Lan Nguyen',
      lizenz: 'Public domain',
      zeigt: 'Jupiter aus Smyrna, Louvre',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'lorbeerkranz',
    name: 'Lorbeerkranz',
    weitere: ['Siegerkranz'],
    gruppe: 'antike',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechenland und Rom',
    bedeutung: 'Der Lorbeer gehört zu Apollon. Sieger der Spiele in Delphi und '
        'römische Feldherren im Triumph trugen ihn. Er steht für Ruhm.',
    heute: 'Auf Medaillen, Münzen und Auszeichnungen.',
    wo: 'In Wappen und auf Urkunden',
    bekannt: 'In Olympia bekam der Sieger einen Kranz vom Ölbaum, nicht aus '
        'Lorbeer. Das Wort „Laureat“ kommt vom Lorbeer.',
    aehnlich: ['oelzweig', 'krone'],
    such: ['sieg', 'ruhm', 'apollon'],
    wiki: 'Lorbeerkranz',
    wikidata: 'Q734844',
    bild: Symbolbild(
      'Silver cinerary vessel and gold laurel wreath (3rd – 2nd cent. B.C.) at the National Archaeological Museum of Athens on 16 May 2018.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4a/Silver_cinerary_vessel_and_gold_laurel_wreath_%283rd_%E2%80%93_2nd_cent._B.C.%29_at_the_National_Archaeological_Museum_of_Athens_on_16_May_2018.jpg/500px-Silver_cinerary_vessel_and_gold_laurel_wreath_%283rd_%E2%80%93_2nd_cent._B.C.%29_at_the_National_Archaeological_Museum_of_Athens_on_16_May_2018.jpg',
      urheber: 'George E. Koronaios',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Goldener Lorbeerkranz und Silbergefäß aus einem Grab in '
          'Thessalien, 3. bis 2. Jahrhundert v. Chr.',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'eule',
    name: 'Eule',
    weitere: ['Steinkauz der Athene'],
    gruppe: 'antike',
    kultur: SymbolKultur.antike,
    herkunft: 'Athen, Münzen seit dem 6. Jahrhundert v. Chr.',
    zeichen: '🦉',
    asset: 'assets/images/icons3d/cab_owl.webp',
    bedeutung:
        'Die Eule begleitet die Göttin Athene und steht für Weisheit. In '
        'anderen Gegenden gilt ihr Ruf als Zeichen des Todes.',
    heute: 'Zeichen für Bildung, Verlage und Universitäten.',
    wo: 'Auf Athener Münzen, der griechischen Ein-Euro-Münze und an '
        'Bibliotheken',
    erzaehlt:
        'Auf der Ein-Dollar-Note soll eine winzige Eule versteckt sein, und '
        'im Bohemian Grove soll sie den Gott Moloch darstellen.',
    bekannt: 'Der winzige Schnörkel auf dem Schein gehört zum spinnwebartigen '
        'Linienmuster, eine Eule bestätigt die Druckerei nicht. Der '
        'Bohemian Club führt die Eule als Wappentier für Weisheit. Moloch '
        'wird in alten Quellen nicht als Eule beschrieben.',
    aehnlich: ['bohemian_grove', 'pyramide_dollar'],
    such: ['weisheit', 'athene', 'moloch', 'dollar'],
    wiki: 'Eulen',
    wikidata: 'Q25222',
    bild: Symbolbild(
      'Athens, tetradrachm, 86-84 BC, Weber 3526.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/af/Athens%2C_tetradrachm%2C_86-84_BC%2C_Weber_3526.png/500px-Athens%2C_tetradrachm%2C_86-84_BC%2C_Weber_3526.png',
      urheber: 'Hermann Weber 1823-1918',
      lizenz: 'Public domain',
      zeigt: 'Silbermünze aus Athen, 86 bis 84 v. Chr.',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'maeander',
    name: 'Mäander',
    weitere: ['Griechisches Band'],
    gruppe: 'antike',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechenland, Blüte um 900 bis 700 v. Chr.',
    bedeutung:
        'Ein Band knickt in rechten Winkeln immer wieder um. Benannt ist es '
        'nach einem gewundenen Fluss in Kleinasien. Es wird als '
        'Unendlichkeit gelesen.',
    heute: 'An Gebäuden, Vasen und im Logo von Versace.',
    wo: 'An Tempeln, Teppichen und Porzellan',
    aehnlich: ['labyrinth', 'lemniskate', 'swastika'],
    such: ['muster', 'ornament', 'fluss'],
    wiki: 'Mäander (Ornamentik)',
    wikidata: 'Q898879',
    bild: Symbolbild(
      'Cretan relief pithos - palmettes and meander - Ηράκλειο ΑΜ Π 18713 - 02.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cc/Cretan_relief_pithos_-_palmettes_and_meander_-_%CE%97%CF%81%CE%AC%CE%BA%CE%BB%CE%B5%CE%B9%CE%BF_%CE%91%CE%9C_%CE%A0_18713_-_02.jpg/500px-Cretan_relief_pithos_-_palmettes_and_meander_-_%CE%97%CF%81%CE%AC%CE%BA%CE%BB%CE%B5%CE%B9%CE%BF_%CE%91%CE%9C_%CE%A0_18713_-_02.jpg',
      urheber: 'ArchaiOptix',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Verziertes Vorratsgefäß aus Kreta, Museum Heraklion',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Meander3.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a1/Meander3.png/500px-Meander3.png',
      urheber: 'Andrikkos',
      lizenz: 'CC BY-SA 3.0',
    ),
  ),
  Symbolzeichen(
    id: 'fuellhorn',
    name: 'Füllhorn',
    weitere: ['Cornucopia'],
    gruppe: 'antike',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechenland und Rom',
    bedeutung: 'Aus dem Horn quellen Früchte, Blumen oder Münzen. Es steht für '
        'Reichtum, der nie endet. Der Sage nach stammt es von der Ziege '
        'Amaltheia, die Zeus nährte.',
    heute: 'In Wappen von Peru, Kolumbien und Panama.',
    wo: 'Auf Münzen und an Rathäusern',
    aehnlich: ['lorbeerkranz', 'glueckscent'],
    such: ['reichtum', 'überfluss', 'horn'],
    wiki: 'Füllhorn',
    wikidata: 'Q332682',
    bild: Symbolbild(
      'Double schekel, Tyros, 104-103 BC - Bode-Museum - DSC02586.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5f/Double_schekel%2C_Tyros%2C_104-103_BC_-_Bode-Museum_-_DSC02586.JPG/500px-Double_schekel%2C_Tyros%2C_104-103_BC_-_Bode-Museum_-_DSC02586.JPG',
      urheber: 'Daderot',
      lizenz: 'Public domain',
      zeigt: 'Antike Münze mit Füllhorn, Bode-Museum Berlin',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Cornucopia (PSF).png',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/8/8e/Cornucopia_%28PSF%29.png',
      urheber: 'Pearson Scott Foresman',
      lizenz: 'Public domain',
    ),
  ),
  Symbolzeichen(
    id: 'janus',
    name: 'Januskopf',
    weitere: ['Doppelgesicht'],
    gruppe: 'antike',
    kultur: SymbolKultur.antike,
    herkunft: 'Rom',
    bedeutung:
        'Der Gott mit zwei Gesichtern schaut zugleich zurück und voraus. Er '
        'ist Gott der Türen, Anfänge und Enden. Nach ihm heißt der Januar.',
    heute: 'Redewendung für etwas Zwiespältiges.',
    wo: 'Auf römischen Münzen',
    bekannt: 'Das Tor seines Heiligtums stand in Kriegszeiten offen und im '
        'Frieden geschlossen.',
    aehnlich: ['masken', 'schluessel'],
    such: ['tür', 'anfang', 'januar'],
    wiki: 'Janus (Mythologie)',
    wikidata: 'Q167685',
    bild: Symbolbild(
      'Janus-Vatican.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f4/Janus-Vatican.JPG/500px-Janus-Vatican.JPG',
      urheber: 'Fubar Obfusco',
      lizenz: 'Public domain',
      zeigt: 'Januskopf in den Vatikanischen Museen',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'faszes',
    name: 'Fasces',
    weitere: ['Liktorenbündel'],
    gruppe: 'antike',
    kultur: SymbolKultur.antike,
    herkunft: 'Rom, etruskische Wurzeln',
    bedeutung: 'Ein Rutenbündel mit Beil trugen die Liktoren vor hohen Beamten '
        'her. Es steht für Amtsgewalt und für Stärke durch Zusammenhalt.',
    heute: 'Auf Staatszeichen der USA, Frankreichs und des Kantons St. Gallen.',
    wo: 'Im Sitzungssaal des US-Repräsentantenhauses',
    bekannt:
        'Mussolinis Bewegung nahm das Bündel als Parteizeichen, davon kommt '
        'das Wort Faschismus. Die älteren Verwendungen haben damit nichts '
        'zu tun.',
    aehnlich: ['adler', 'krone'],
    such: ['rom', 'beil', 'amtsgewalt'],
    wiki: 'Fasces',
    wikidata: 'Q328712',
    bild: Symbolbild(
      'Relief from Iulia Concordia depicting three lictors, National Museum of Concordia, Portogruaro, Italy.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c4/Relief_from_Iulia_Concordia_depicting_three_lictors%2C_National_Museum_of_Concordia%2C_Portogruaro%2C_Italy.jpg/500px-Relief_from_Iulia_Concordia_depicting_three_lictors%2C_National_Museum_of_Concordia%2C_Portogruaro%2C_Italy.jpg',
      urheber: 'Following Hadrian',
      lizenz: 'CC BY-SA 2.0',
      zeigt: 'Römisches Relief mit drei Liktoren aus Iulia Concordia, Italien',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'gorgoneion',
    name: 'Medusenhaupt',
    weitere: ['Gorgoneion'],
    gruppe: 'antike',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechenland, seit dem 8. Jahrhundert v. Chr.',
    bedeutung:
        'Der Kopf mit Schlangenhaar schreckt Böses ab. Athene trägt ihn auf '
        'ihrem Schild.',
    heute: 'Im Logo von Versace und in der Flagge Siziliens.',
    wo: 'An Tempeln, Schilden und Öfen',
    aehnlich: ['nazar', 'triskele_sizilien', 'schlange'],
    such: ['medusa', 'abwehr', 'schlangenhaar'],
    wiki: 'Gorgoneion',
    wikidata: 'Q1161687',
    bild: Symbolbild(
      'Pompeii - Casa dei Vettii - Gorgo.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/46/Pompeii_-_Casa_dei_Vettii_-_Gorgo.jpg/500px-Pompeii_-_Casa_dei_Vettii_-_Gorgo.jpg',
      urheber: 'WolfgangRieger',
      lizenz: 'Public domain',
      zeigt: 'Wandmalerei im Haus der Vettier, Pompeji',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'omega',
    name: 'Alpha und Omega',
    gruppe: 'antike',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechisches Alphabet, christlich seit der Offenbarung',
    zeichen: 'Ω',
    bedeutung:
        'Erster und letzter Buchstabe stehen für Anfang und Ende. In der '
        'Offenbarung sagt Gott, er sei das Alpha und das Omega.',
    heute: 'Auf Osterkerzen und Grabsteinen.',
    wo: 'In Kirchen und Katakomben',
    aehnlich: ['chi_rho', 'ouroboros'],
    such: ['anfang', 'ende', 'griechisch'],
    wiki: 'Alpha und Omega',
    wikidata: 'Q217342',
    bild: Symbolbild(
      'Christogram with Alpha and Omega - Sant\'Apollinare in Classe - Ravenna 2016.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8a/Christogram_with_Alpha_and_Omega_-_Sant%27Apollinare_in_Classe_-_Ravenna_2016.jpg/500px-Christogram_with_Alpha_and_Omega_-_Sant%27Apollinare_in_Classe_-_Ravenna_2016.jpg',
      urheber: 'José Luiz',
      lizenz: 'CC BY-SA 4.0',
      zeigt:
          'Christusmonogramm mit Alpha und Omega, Sant’Apollinare in Classe, '
          'Ravenna',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Alpha-omega symbol.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8f/Alpha-omega_symbol.svg/500px-Alpha-omega_symbol.svg.png',
      urheber: 'Lahminewski Lab',
      lizenz: 'CC0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'triskele_sizilien',
    name: 'Trinacria',
    weitere: ['Dreibein Siziliens'],
    gruppe: 'antike',
    kultur: SymbolKultur.antike,
    herkunft: 'Sizilien, Münzen seit dem 4. Jahrhundert v. Chr.',
    bedeutung:
        'Drei Beine kreisen um ein Medusenhaupt. Sie stehen für die drei '
        'Spitzen der Insel Sizilien.',
    heute: 'Auf der Flagge Siziliens; die Isle of Man führt drei gepanzerte '
        'Beine.',
    wo: 'Auf Keramik und Flaggen',
    aehnlich: ['triskele', 'gorgoneion'],
    such: ['sizilien', 'beine', 'insel'],
    wiki: 'Triskele',
    wikidata: 'Q183534',
    bild: Symbolbild(
      'Syrakosai - 305-295 BC - silver tetradrachm - head of Kore - Nike decorating tropaion - Berlin MK AM 18203186.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d9/Syrakosai_-_305-295_BC_-_silver_tetradrachm_-_head_of_Kore_-_Nike_decorating_tropaion_-_Berlin_MK_AM_18203186.jpg/500px-Syrakosai_-_305-295_BC_-_silver_tetradrachm_-_head_of_Kore_-_Nike_decorating_tropaion_-_Berlin_MK_AM_18203186.jpg',
      urheber: 'ArchaiOptix',
      lizenz: 'CC BY-SA 4.0',
      zeigt:
          'Silbermünze aus Syrakus, um 305 bis 295 v. Chr. Die Triskele steht '
          'klein am rechten Rand',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Flag of Sicily (revised).svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/ba/Flag_of_Sicily_%28revised%29.svg/500px-Flag_of_Sicily_%28revised%29.svg.png',
      urheber: 'Angelo Romano',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'masken',
    name: 'Lachende und weinende Maske',
    weitere: ['Theatermasken'],
    gruppe: 'antike',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechisches Theater, 5. Jahrhundert v. Chr.',
    zeichen: '🎭',
    asset: 'assets/images/icons3d/cab_masks.webp',
    bedeutung: 'Die lachende Maske steht für die Komödie, die weinende für die '
        'Tragödie. Zugehörig sind die Musen Thalia und Melpomene.',
    heute: 'Zeichen für Theater.',
    wo: 'An Schauspielhäusern und in Programmen',
    aehnlich: ['janus'],
    such: ['theater', 'komödie', 'tragödie'],
    wiki: 'Maske',
    wikidata: 'Q161524',
    bild: Symbolbild(
      'Theatre mask mosaic MAN Napoli Inv9994.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6f/Theatre_mask_mosaic_MAN_Napoli_Inv9994.jpg/500px-Theatre_mask_mosaic_MAN_Napoli_Inv9994.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      zeigt: 'Römisches Mosaik, Nationalmuseum Neapel',
      foto: true,
      gross: true,
    ),
  ),
];
