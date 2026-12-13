// Symbol-Lexikon, Gruppe „Ägypten“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleAegypten = <Symbolzeichen>[
  Symbolzeichen(
    id: 'ankh',
    name: 'Ankh',
    weitere: ['Henkelkreuz', 'Lebensschlüssel'],
    gruppe: 'aegypten',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Altes Ägypten, seit etwa 3000 v. Chr.',
    zeichen: '☥',
    asset: 'assets/images/icons3d/ankh.webp',
    bedeutung:
        'Die Hieroglyphe bedeutet „Leben“. Götter halten sie dem Pharao an '
        'die Nase und geben ihm so Lebensatem.',
    heute: 'Als Schmuck, in der Gothic-Szene und bei koptischen Christen.',
    wo: 'Auf Tempelwänden und Grabbeigaben',
    erzaehlt: 'Es soll der Grundriss einer geheimen Energiequelle sein.',
    bekannt: 'Was der Gegenstand darstellt, ist ungeklärt. Vorschläge sind ein '
        'Sandalenriemen oder ein Knoten. Ägyptische Christen übernahmen die '
        'Form als Henkelkreuz.',
    aehnlich: ['djed', 'was_zepter', 'isisknoten'],
    such: ['leben', 'hieroglyphe', 'kreuz'],
    wiki: 'Anch',
    wikidata: 'Q180439',
    bild: Symbolbild(
      'Flickr - archer10 (Dennis) - Egypt-5A-035.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/22/Flickr_-_archer10_%28Dennis%29_-_Egypt-5A-035.jpg/500px-Flickr_-_archer10_%28Dennis%29_-_Egypt-5A-035.jpg',
      urheber: 'Dennis G. Jarvis',
      lizenz: 'CC BY-SA 2.0',
      zeigt: 'Relief im Horus-Tempel von Edfu, Ägypten',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Ankh-Symbol.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9a/Ankh-Symbol.svg/500px-Ankh-Symbol.svg.png',
      urheber: 'HerrSerker at de.wikipedia',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'horusauge',
    name: 'Horusauge',
    weitere: ['Udjat-Auge'],
    gruppe: 'aegypten',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Altes Ägypten, seit dem Alten Reich',
    zeichen: '𓂀',
    asset: 'assets/images/icons3d/eye.webp',
    bedeutung:
        'Das Auge des Falkengottes wurde im Kampf gegen Seth verletzt und '
        'wieder geheilt. Udjat heißt „das Heile“. Es schützt Lebende und '
        'Tote.',
    heute: 'Als Schutzanhänger und auf Booten im Mittelmeer.',
    wo: 'Auf Amuletten, Särgen und Schmuck',
    erzaehlt:
        'Die Teile des Auges sollen für Bruchzahlen von 1/2 bis 1/64 stehen '
        'und zusammen absichtlich 63/64 ergeben.',
    bekannt: 'Diese Lesung stammt aus der frühen Ägyptologie. Neuere '
        'Untersuchungen zeigen, dass die alten Schreibungen der Hohlmaße '
        'anders aussahen.',
    aehnlich: ['auge_ra', 'auge_vorsehung', 'nazar'],
    such: ['auge', 'schutz', 'falke'],
    wiki: 'Horusauge',
    wikidata: 'Q211286',
    bild: Symbolbild(
      'Faience Wedjat-eye amulet MET DP121842edited.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/63/Faience_Wedjat-eye_amulet_MET_DP121842edited.jpg/500px-Faience_Wedjat-eye_amulet_MET_DP121842edited.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC0',
      zeigt: 'Ägyptisches Amulett aus Fayence',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'Eye of Horus bw.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a7/Eye_of_Horus_bw.svg/500px-Eye_of_Horus_bw.svg.png',
      urheber: 'Jeff Dahl',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'auge_ra',
    name: 'Auge des Re',
    weitere: ['Sonnenauge'],
    gruppe: 'aegypten',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Altes Ägypten',
    zeichen: '𓂀',
    asset: 'assets/images/icons3d/sun.webp',
    bedeutung:
        'Das Auge des Sonnengottes handelt als eigene Göttin, etwa Hathor '
        'oder Sachmet. Es straft die Feinde des Re und kehrt besänftigt '
        'zurück.',
    heute: 'In Schmuck und Popkultur, oft mit dem Horusauge verwechselt.',
    wo: 'Auf Kronen und Tempelreliefs',
    bekannt: 'Häufig wird das rechte Auge der Sonne und das linke dem Mond '
        'zugeordnet. Die Darstellungen halten sich nicht immer daran.',
    aehnlich: ['horusauge', 'uraeus', 'sonne'],
    such: ['sonne', 'sachmet', 'hathor'],
    wiki: 'Auge des Re',
    wikidata: 'Q760218',
    bild: Symbolbild(
      'Ancient Egypt Stone Statue of Sekhmet.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ad/Ancient_Egypt_Stone_Statue_of_Sekhmet.jpg/500px-Ancient_Egypt_Stone_Statue_of_Sekhmet.jpg',
      urheber: 'Gary Todd',
      lizenz: 'CC0',
      zeigt: 'Steinfigur der Göttin Sachmet, Louvre. Sie galt als Auge des Re',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Eye of Ra bw.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b2/Eye_of_Ra_bw.svg/500px-Eye_of_Ra_bw.svg.png',
      urheber: 'Jeff Dahl',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'skarabaeus',
    name: 'Skarabäus',
    weitere: ['Pillendreher'],
    gruppe: 'aegypten',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Altes Ägypten, Amulette seit dem späten 3. Jahrtausend v. Chr.',
    zeichen: '🪲',
    asset: 'assets/images/icons3d/cab_beetle.webp',
    bedeutung: 'Der Käfer rollt eine Kugel wie die Sonne über den Himmel. Er '
        'gehört zum Morgengott Chepri und steht für Werden und Neubeginn.',
    heute: 'Als Glücksbringer und Schmuck.',
    wo: 'Als Siegel, Amulett und Herzskarabäus in Mumienbinden',
    erzaehlt:
        'Skarabäen sollen Menschen bei lebendigem Leib fressen, wie im Film '
        '„Die Mumie“.',
    bekannt: 'Die Tiere leben von Dung. Der Film hat das erfunden.',
    aehnlich: ['sonne', 'ankh'],
    such: ['käfer', 'chepri', 'wiedergeburt'],
    wiki: 'Skarabäus',
    wikidata: 'Q2442735',
    bild: Symbolbild(
      'Egyptian - Scarab Amulet - Walters 4241 - Back.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4c/Egyptian_-_Scarab_Amulet_-_Walters_4241_-_Back.jpg/500px-Egyptian_-_Scarab_Amulet_-_Walters_4241_-_Back.jpg',
      urheber: 'Walters Art Museum',
      lizenz: 'Public domain',
      zeigt: 'Ägyptisches Skarabäus-Amulett, Walters Art Museum',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'djed',
    name: 'Djed-Pfeiler',
    weitere: ['Rückgrat des Osiris'],
    gruppe: 'aegypten',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Altes Ägypten, seit der Frühzeit',
    zeichen: '𓊽',
    bedeutung:
        'Der Pfeiler mit Querbalken bedeutet Dauer und Festigkeit. Später '
        'galt er als Rückgrat des Gottes Osiris, das beim Fest feierlich '
        'aufgerichtet wurde.',
    heute: 'In Schmuck und Esoterik.',
    wo: 'Auf Särgen, Amuletten und Tempelwänden',
    erzaehlt:
        'In Dendera sollen Djed-Pfeiler als Isolatoren einer elektrischen '
        'Lampe zu sehen sein.',
    bekannt: 'Die Inschriften neben den Bildern nennen eine Schlange, die aus '
        'einer Lotosblüte kommt. Reste von Stromleitungen fand man nie.',
    aehnlich: ['ankh', 'was_zepter'],
    such: ['osiris', 'säule', 'dendera'],
    wiki: 'Djed-Pfeiler',
    wikidata: 'Q622585',
    bild: Symbolbild(
      'Amulet depicting the djed pillar, faience - Museo Egizio, Turin C 1052 p01.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3a/Amulet_depicting_the_djed_pillar%2C_faience_-_Museo_Egizio%2C_Turin_C_1052_p01.jpg/500px-Amulet_depicting_the_djed_pillar%2C_faience_-_Museo_Egizio%2C_Turin_C_1052_p01.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC0',
      zeigt: 'Amulett aus Fayence, Ägyptisches Museum Turin',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'was_zepter',
    name: 'Was-Zepter',
    gruppe: 'aegypten',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Altes Ägypten',
    bedeutung:
        'Der Stab hat einen Tierkopf und ein gegabeltes Ende. Er steht für '
        'Macht und Herrschaft in der Hand von Göttern und Königen.',
    heute: 'In Museen und Popkultur.',
    wo: 'Auf Reliefs, oft zusammen mit Ankh und Djed',
    erzaehlt: 'Manche halten es für eine Stimmgabel oder ein Energiegerät.',
    bekannt:
        'Erhaltene Stücke sind aus Holz oder Fayence und wurden als Beigabe '
        'gefunden.',
    aehnlich: ['ankh', 'djed', 'krummstab'],
    such: ['stab', 'macht', 'seth'],
    wiki: 'Was-Zepter',
    wikidata: 'Q2341121',
    bild: Symbolbild(
      'Amulet depicting the was scepter, faience - Museo Egizio, Turin P 1285 p01.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/32/Amulet_depicting_the_was_scepter%2C_faience_-_Museo_Egizio%2C_Turin_P_1285_p01.jpg/500px-Amulet_depicting_the_was_scepter%2C_faience_-_Museo_Egizio%2C_Turin_P_1285_p01.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC0',
      zeigt: 'Amulett aus Fayence, Ägyptisches Museum Turin',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'isisknoten',
    name: 'Isisknoten',
    weitere: ['Tit', 'Isisblut'],
    gruppe: 'aegypten',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Altes Ägypten, vor allem Neues Reich',
    bedeutung:
        'Der Knoten ähnelt einem Ankh mit herabhängenden Armen. Er gehört '
        'zur Göttin Isis und schützt die Toten.',
    heute: 'In Schmuck.',
    wo: 'Als rotes Amulett am Hals von Mumien',
    bekannt: 'Das Totenbuch schreibt vor, das Amulett aus rotem Jaspis zu '
        'machen.',
    aehnlich: ['ankh', 'horusauge'],
    such: ['isis', 'amulett', 'knoten'],
    wiki: 'Isisknoten',
    wikidata: 'Q749371',
    bild: Symbolbild(
      'Red jasper amulet of tyet MET DP121806.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c4/Red_jasper_amulet_of_tyet_MET_DP121806.jpg/500px-Red_jasper_amulet_of_tyet_MET_DP121806.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC0',
      zeigt: 'Ägyptisches Amulett aus rotem Jaspis',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Tyet of Isis.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/23/Tyet_of_Isis.svg/500px-Tyet_of_Isis.svg.png',
      urheber: 'PharaohCrab',
      lizenz: 'CC0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'uraeus',
    name: 'Uräusschlange',
    weitere: ['Uräus'],
    gruppe: 'aegypten',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Altes Ägypten, seit dem Alten Reich',
    zeichen: '🐍',
    asset: 'assets/images/icons3d/cab_snake.webp',
    bedeutung:
        'Die aufgerichtete Kobra sitzt an der Stirn des Pharaos und speit '
        'Feuer gegen Feinde. Sie steht für königliche Macht und die Göttin '
        'Wadjet.',
    heute: 'In Museen und Schmuck.',
    wo: 'An der Totenmaske des Tutanchamun',
    erzaehlt: 'Die Schlange an der Stirn soll das „dritte Auge“ oder die '
        'Kundalini zeigen.',
    bekannt: 'Ägyptische Texte erklären sie als schützende Göttin. Eine '
        'Verbindung zum indischen Yoga ist nicht überliefert.',
    aehnlich: ['schlange', 'auge_ra', 'gefluegelte_sonne'],
    such: ['kobra', 'pharao', 'wadjet'],
    wiki: 'Uräusschlange (Symbol)',
    wikidata: 'Q756990',
    bild: Symbolbild(
      'Golden Uraes Cobra Tutankhamun\'s Throne.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/8/86/Golden_Uraes_Cobra_Tutankhamun%27s_Throne.jpg',
      urheber: 'GoShow',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Kobra am Thron des Tutanchamun',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'gefluegelte_sonne',
    name: 'Geflügelte Sonne',
    weitere: ['Flügelsonne'],
    gruppe: 'aegypten',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Ägypten, später auch Vorderasien und Persien',
    bedeutung:
        'Eine Sonnenscheibe mit ausgebreiteten Flügeln schützt Eingänge. '
        'Sie gehört zum Himmelsgott Horus von Edfu.',
    heute: 'In Schmuck und als Vorbild für Firmenzeichen.',
    wo: 'Über Tempeltoren',
    erzaehlt: 'Sie soll einen unbekannten Planeten „Nibiru“ zeigen.',
    bekannt:
        'Diese Deutung stammt von Zecharia Sitchin. Ägyptische Texte nennen '
        'das Bild Horus von Behdet.',
    aehnlich: ['faravahar', 'uraeus', 'sonne'],
    such: ['flügel', 'sonne', 'tempel'],
    wiki: 'Flügelsonne',
    wikidata: 'Q814461',
    bild: Symbolbild(
      'SenwosretI-WingedSunDiskAndDietyProcession MetropolitanMuseum.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/01/SenwosretI-WingedSunDiskAndDietyProcession_MetropolitanMuseum.png/500px-SenwosretI-WingedSunDiskAndDietyProcession_MetropolitanMuseum.png',
      urheber: 'Keith Schengili-Roberts',
      lizenz: 'CC BY-SA 2.5',
      zeigt:
          'Ägyptisches Relief aus der Zeit Sesostris’ I., Metropolitan Museum',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'lotus_aegypten',
    name: 'Ägyptischer Lotos',
    weitere: ['Blauer Lotos'],
    gruppe: 'aegypten',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Altes Ägypten',
    zeichen: '🪷',
    asset: 'assets/images/icons3d/lotus.webp',
    bedeutung: 'Die Seerose öffnet sich morgens und schließt sich wieder. Sie '
        'steht für die aufgehende Sonne, Geburt und Oberägypten.',
    heute: 'In Schmuck und Parfüm.',
    wo: 'An Säulen und Wandbildern',
    bekannt: 'Botanisch ist es eine Seerose, kein Lotos.',
    aehnlich: ['lotus', 'papyrus', 'sonne'],
    such: ['seerose', 'blume', 'schöpfung'],
    wiki: 'Nymphaea caerulea',
    wikidata: 'Q50897106',
    bild: Symbolbild(
      'Tile from the palace of Ramesses II; "Fish in a Canal" MET LC-35 1 104 EGDP028305.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e4/Tile_from_the_palace_of_Ramesses_II%3B_%22Fish_in_a_Canal%22_MET_LC-35_1_104_EGDP028305.jpg/500px-Tile_from_the_palace_of_Ramesses_II%3B_%22Fish_in_a_Canal%22_MET_LC-35_1_104_EGDP028305.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC0',
      zeigt: 'Kachel aus einem Palast Ramses’ II.',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'papyrus',
    name: 'Papyrusstaude',
    gruppe: 'aegypten',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Unterägypten',
    bedeutung: 'Die Staude des Nildeltas steht für Frische, Gedeihen und '
        'Unterägypten. Mit dem Lotos verknotet zeigt sie die Vereinigung '
        'beider Länder.',
    heute: 'In Museen und Andenken.',
    wo: 'An Tempelsäulen und Thronen',
    aehnlich: ['lotus_aegypten', 'krone_aegypten'],
    such: ['pflanze', 'nil', 'schrift'],
    wiki: 'Echter Papyrus',
    wikidata: 'Q158808',
    bild: Symbolbild(
      'Papyrus column (wadj) amulet MET 04.2.66 EGDP018785.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/48/Papyrus_column_%28wadj%29_amulet_MET_04.2.66_EGDP018785.jpg/500px-Papyrus_column_%28wadj%29_amulet_MET_04.2.66_EGDP018785.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC0',
      zeigt: 'Ägyptisches Amulett in Form einer Papyrussäule',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'krone_aegypten',
    name: 'Doppelkrone',
    weitere: ['Pschent', 'Rote und Weiße Krone'],
    gruppe: 'aegypten',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Altes Ägypten, seit etwa 3000 v. Chr.',
    bedeutung: 'Die weiße Krone stand für den Süden, die rote für den Norden. '
        'Zusammen getragen zeigen sie den König als Herrscher beider '
        'Länder.',
    heute: 'In Museen.',
    wo: 'Auf der Narmer-Palette und Königsstatuen',
    bekannt: 'Keine echte Krone dieser Art wurde je gefunden.',
    aehnlich: ['papyrus', 'uraeus', 'krone'],
    such: ['pharao', 'könig'],
    wikidata: 'Q1141649',
    bild: Symbolbild(
      'Narmer palette (obverse).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/57/Narmer_palette_%28obverse%29.jpg/500px-Narmer_palette_%28obverse%29.jpg',
      urheber: 'anonymous',
      lizenz: 'Public domain',
      zeigt: 'Narmer-Palette. Der König trägt hier die weiße Krone',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Double crown.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/06/Double_crown.svg/500px-Double_crown.svg.png',
      urheber: 'Jeff Dahl',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'krummstab',
    name: 'Krummstab und Geißel',
    weitere: ['Heka und Nechech'],
    gruppe: 'aegypten',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Altes Ägypten',
    bedeutung:
        'Der Hirtenstab steht für das Führen, die Geißel für Strenge oder '
        'Fruchtbarkeit. Pharaonen halten beide gekreuzt vor der Brust wie '
        'der Gott Osiris.',
    heute: 'In Museen.',
    wo: 'Auf dem Sarg des Tutanchamun',
    bekannt: 'Ob die „Geißel“ eine Peitsche oder ein Fliegenwedel war, ist '
        'offen. Der Bischofsstab hat eine eigene christliche Geschichte.',
    aehnlich: ['was_zepter', 'bischofsstab'],
    such: ['pharao', 'osiris', 'hirte'],
    wiki: 'Krummstab',
    wikidata: 'Q506002',
    bild: Symbolbild(
      'Crook, flail, and sekhem.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/ba/Crook%2C_flail%2C_and_sekhem.jpg/500px-Crook%2C_flail%2C_and_sekhem.jpg',
      urheber: 'A. Parrot',
      lizenz: 'CC0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'sphinx',
    name: 'Sphinx',
    gruppe: 'aegypten',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Ägypten, Große Sphinx von Gizeh, 26. Jahrhundert v. Chr.',
    bedeutung:
        'Ein Löwe mit Menschenkopf bewacht Gräber und Tempel. Er verbindet '
        'die Kraft des Tieres mit dem Verstand des Königs. Die griechische '
        'Sphinx ist dagegen eine Frau, die Rätsel stellt.',
    heute: 'Als Bild für das Rätselhafte.',
    wo: 'In Gizeh, vor Schlössern und Logenhäusern',
    erzaehlt:
        'Die Sphinx soll über 10.000 Jahre alt sein und eine geheime „Halle '
        'der Aufzeichnungen“ bergen.',
    bekannt:
        'Umgebung und Steinbruch verbinden sie mit König Chephren. Gefunden '
        'wurden kurze Gänge, aber keine Bibliothek.',
    aehnlich: ['pyramide', 'loewe'],
    such: ['löwe', 'gizeh', 'rätsel'],
    wiki: 'Sphinx (ägyptisch)',
    wikidata: 'Q6029519',
    bild: Symbolbild(
      'Sphinx Metropolitan.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/96/Sphinx_Metropolitan.jpg/500px-Sphinx_Metropolitan.jpg',
      urheber: 'Yucatan ( Юкатан )',
      lizenz: 'Public domain',
      zeigt: 'Sphinx im Metropolitan Museum',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'feder_maat',
    name: 'Feder der Maat',
    weitere: ['Straußenfeder'],
    gruppe: 'aegypten',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Altes Ägypten',
    zeichen: '🪶',
    bedeutung:
        'Die Straußenfeder steht für Wahrheit, Recht und Weltordnung. Beim '
        'Totengericht wird das Herz gegen sie gewogen.',
    heute: 'Zeichen in Rechtskunst und Schmuck.',
    wo: 'Im Totenbuch',
    aehnlich: ['waage_gerechtigkeit', 'ankh'],
    such: ['wahrheit', 'totengericht', 'herz'],
    wiki: 'Maat (ägyptische Mythologie)',
    wikidata: 'Q170471',
    bild: Symbolbild(
      'Relief of Maat, KV17, Tomb of Seti I, Museo Archeologico Nazionale Florence, MET Divine Egypt Dec 2025.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/27/Relief_of_Maat%2C_KV17%2C_Tomb_of_Seti_I%2C_Museo_Archeologico_Nazionale_Florence%2C_MET_Divine_Egypt_Dec_2025.jpg/500px-Relief_of_Maat%2C_KV17%2C_Tomb_of_Seti_I%2C_Museo_Archeologico_Nazionale_Florence%2C_MET_Divine_Egypt_Dec_2025.jpg',
      urheber: 'NeverBeGameOver',
      lizenz: 'CC BY 4.0',
      zeigt: 'Relief der Maat aus dem Grab Sethos’ I., Florenz',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'pyramide',
    name: 'Pyramide',
    gruppe: 'aegypten',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Altes Ägypten, seit etwa 2650 v. Chr.',
    zeichen: '🔺',
    asset: 'assets/images/icons3d/cab_pyramid.webp',
    bedeutung:
        'Die Pyramide ist das Grab des Königs und zugleich sein Aufstieg '
        'zum Himmel. Heute steht sie für Dauer, Rangordnung und Geheimnis.',
    heute: 'In Logos, auf Geldscheinen und in Schaubildern.',
    wo: 'In Gizeh und auf der Rückseite der Ein-Dollar-Note',
    erzaehlt: 'Sklaven oder Außerirdische sollen die Pyramiden gebaut haben.',
    bekannt: 'In Gizeh wurden Siedlung, Bäckereien und Gräber der Arbeiter '
        'gefunden. Papyri aus Wadi al-Dscharf beschreiben den Transport der '
        'Steine.',
    aehnlich: ['obelisk', 'pyramide_dollar', 'sphinx'],
    such: ['grab', 'gizeh', 'hierarchie'],
    wiki: 'Pyramide (Bauwerk)',
    wikidata: 'Q12516',
    bild: Symbolbild(
      'All Gizah Pyramids-2.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/18/All_Gizah_Pyramids-2.jpg/500px-All_Gizah_Pyramids-2.jpg',
      urheber: 'Ricardo Liberato',
      lizenz: 'CC BY-SA 2.0',
      zeigt: 'Die Pyramiden von Gizeh',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'obelisk',
    name: 'Obelisk',
    gruppe: 'aegypten',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Altes Ägypten, seit dem Alten Reich',
    bedeutung: 'Der hohe Stein mit vergoldeter Spitze fing die ersten '
        'Sonnenstrahlen ein und gehörte zum Sonnengott. Heute steht er für '
        'Ruhm und Gedenken.',
    heute: 'Als Denkmal und Grabstein.',
    wo: 'In Rom, Paris, London, Istanbul und als Washington Monument',
    erzaehlt: 'Obelisken in Rom, London und Washington sollen Zeichen eines '
        'geheimen Machtdreiecks sein.',
    bekannt: 'Rom holte seine Obelisken in der Antike, London bekam seinen als '
        'Geschenk aus Ägypten. Das Washington Monument ist ein Nachbau aus '
        'dem 19. Jahrhundert.',
    aehnlich: ['pyramide', 'sonne'],
    such: ['säule', 'sonne', 'denkmal'],
    wiki: 'Obelisk',
    wikidata: 'Q170980',
    bild: Symbolbild(
      'Templo de Karnak, Luxor, Egipto, 2022-04-03, DD 159.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/93/Templo_de_Karnak%2C_Luxor%2C_Egipto%2C_2022-04-03%2C_DD_159.jpg/500px-Templo_de_Karnak%2C_Luxor%2C_Egipto%2C_2022-04-03%2C_DD_159.jpg',
      urheber: 'Diego Delso',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Obelisk im Tempel von Karnak',
      foto: true,
      gross: true,
    ),
  ),
];
