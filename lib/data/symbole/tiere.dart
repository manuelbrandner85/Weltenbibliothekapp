// Symbol-Lexikon, Gruppe „Tiere als Symbole“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleTiere = <Symbolzeichen>[
  Symbolzeichen(
    id: 'schlange',
    name: 'Schlange',
    gruppe: 'tiere',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Alte Kulturen weltweit',
    zeichen: '🐍',
    asset: 'assets/images/icons3d/cab_snake.webp',
    bedeutung:
        'Weil sie sich häutet, steht sie für Erneuerung, wegen ihres Gifts '
        'für Gefahr. In der Bibel verführt sie, in Griechenland heilt sie.',
    heute: 'In Medizin, Religion und Mode.',
    wo: 'An Apotheken und in Paradiesbildern',
    aehnlich: ['ouroboros', 'aeskulapstab', 'uraeus'],
    such: ['häutung', 'gift', 'paradies'],
    wiki: 'Schlangen',
    wikidata: 'Q2102',
    bild: Symbolbild(
      'Snakes Diversity.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f5/Snakes_Diversity.jpg/500px-Snakes_Diversity.jpg',
      urheber:
          'Termininja Victorrocha ( File:Crotalus cerastes mesquite springs CA-2.jpg ) Erik',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'drache',
    name: 'Drache',
    gruppe: 'tiere',
    kultur: SymbolKultur.europa,
    herkunft: 'Europa, Orient und Bibel',
    zeichen: '🐲',
    asset: 'assets/images/icons3d/cab_dragon.webp',
    bedeutung: 'In Europa hütet der Drache Schätze und speit Feuer, Helden '
        'besiegen ihn. Er steht für Chaos und das Böse, in Wales für das '
        'Land selbst.',
    heute: 'In Sagen, Fantasy und auf der Flagge von Wales.',
    wo: 'Am Ishtar-Tor und in Georgskirchen',
    bekannt: 'Funde großer Knochen könnten solche Vorstellungen genährt haben. '
        'Das Vorbild des Klagenfurter Lindwurms war der Schädel eines '
        'Wollnashorns.',
    aehnlich: ['drache_china', 'drachenorden', 'schlange'],
    such: ['feuer', 'georg', 'schatz'],
    wiki: 'Drache (Mythologie)',
    wikidata: 'Q7559',
    bild: Symbolbild(
      'Pergamonmuseum Ishtartor 02.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/ce/Pergamonmuseum_Ishtartor_02.jpg/500px-Pergamonmuseum_Ishtartor_02.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY-SA 2.5',
      zeigt: 'Ischtar-Tor, Pergamonmuseum Berlin',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'phoenix',
    name: 'Phönix',
    gruppe: 'tiere',
    kultur: SymbolKultur.antike,
    herkunft: 'Ägyptischer Benu, griechische Überlieferung seit Herodot',
    zeichen: '🔥',
    asset: 'assets/images/icons3d/fire.webp',
    bedeutung:
        'Der Vogel verbrennt und entsteht neu aus der Asche. Er steht für '
        'Auferstehung und Neubeginn.',
    heute: 'Als Stadtwappen nach Bränden und in Filmen.',
    wo: 'In Wappen von San Francisco und Atlanta',
    aehnlich: ['fenghuang', 'simurgh', 'pelikan'],
    such: ['feuer', 'asche', 'wiedergeburt'],
    wiki: 'Phönix (Mythologie)',
    wikidata: 'Q48444',
    bild: Symbolbild(
      'Phoenix detail from Aberdeen Bestiary.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/61/Phoenix_detail_from_Aberdeen_Bestiary.jpg/500px-Phoenix_detail_from_Aberdeen_Bestiary.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      zeigt: 'Bestiarium von Aberdeen',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'wolf',
    name: 'Wolf',
    gruppe: 'tiere',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Rom, Germanen und viele andere Völker',
    zeichen: '🐺',
    asset: 'assets/images/icons3d/cab_wolf.webp',
    bedeutung: 'Der Wolf steht für Wildheit und Gefahr, aber auch für Mut und '
        'Familie. Eine Wölfin säugte Romulus und Remus.',
    heute: 'In Märchen, Wappen und Tätowierungen.',
    wo: 'In Rom, auf Flaggen von Turkvölkern',
    erzaehlt: 'Im Rudel soll ein „Alphawolf“ mit Gewalt herrschen.',
    bekannt: 'Das beobachtete man in Gefangenschaft. Frei lebende Rudel sind '
        'Familien, geführt von den Eltern.',
    aehnlich: ['odins_raben', 'wolfsangel', 'extrem_graue_woelfe'],
    such: ['rudel', 'rom', 'märchen'],
    wiki: 'Wolf',
    wikidata: 'Q18498',
    bild: Symbolbild(
      'The Capitoline Wolf, Musei Capitolini, Rome (13840968834).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ac/The_Capitoline_Wolf%2C_Musei_Capitolini%2C_Rome_%2813840968834%29.jpg/500px-The_Capitoline_Wolf%2C_Musei_Capitolini%2C_Rome_%2813840968834%29.jpg',
      urheber: 'Carole Raddato from FRANKFURT, Germany',
      lizenz: 'CC BY-SA 2.0',
      zeigt: 'Kapitolinische Wölfin, Rom',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'rabe',
    name: 'Rabe',
    gruppe: 'tiere',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Norden, Bibel und Nordwestküste Amerikas',
    zeichen: '🐦',
    asset: 'assets/images/icons3d/cab_raven.webp',
    bedeutung:
        'Der Rabe gilt als klug und als Vorbote. Bei den Haida stahl er das '
        'Licht, bei Odin bringt er Nachrichten.',
    heute: 'In Wappen, Gedichten und Märchen.',
    wo: 'Im Tower von London',
    erzaehlt: 'Verlassen die Raben den Tower, geht England unter.',
    bekannt:
        'Die Geschichte wird Karl II. zugeschrieben, ist aber erst seit dem '
        '19. und 20. Jahrhundert belegt. Raben lösen Aufgaben, für die man '
        'Planung braucht.',
    aehnlich: ['odins_raben', 'totempfahl', 'schwan'],
    such: ['tower', 'klugheit', 'tod'],
    wiki: 'Kolkrabe',
    wikidata: 'Q25357',
    bild: Symbolbild(
      'Tower of London raven.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/73/Tower_of_London_raven.jpg/500px-Tower_of_London_raven.jpg',
      urheber: 'Tyler Brenot',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Rabe am Tower in London',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'katze',
    name: 'Katze',
    weitere: ['Schwarze Katze'],
    gruppe: 'tiere',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Ägypten und europäischer Volksglaube',
    zeichen: '🐈',
    asset: 'assets/images/icons3d/cab_cat.webp',
    bedeutung:
        'In Ägypten gehörte sie der Göttin Bastet. In Europa galt sie als '
        'Begleiterin von Hexen. In Japan bringt sie Glück.',
    heute: 'In Aberglauben, Kunst und Internet.',
    wo: 'In Museen und Wohnzimmern',
    erzaehlt: 'Schwarze Katzen von links bringen Unglück.',
    bekannt: 'In Großbritannien und Japan gelten schwarze Katzen dagegen als '
        'Glücksbringer.',
    aehnlich: ['neko', 'hexenbesen'],
    such: ['bastet', 'hexe', 'glück'],
    wiki: 'Hauskatze',
    wikidata: 'Q146',
    bild: Symbolbild(
      'Gayer-Anderson Cat 01.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3f/Gayer-Anderson_Cat_01.jpg/500px-Gayer-Anderson_Cat_01.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY 2.5',
      zeigt: 'Ägyptische Bronzekatze, British Museum',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'stier_tier',
    name: 'Stier',
    weitere: ['Goldenes Kalb'],
    gruppe: 'tiere',
    kultur: SymbolKultur.orient,
    herkunft: 'Alter Orient, Kreta und Ägypten',
    asset: 'assets/images/icons3d/zodiac_taurus.webp',
    bedeutung: 'Der Stier steht für Kraft und Fruchtbarkeit. In Kreta sprangen '
        'Menschen über ihn, in Ägypten verehrte man den Apis-Stier.',
    heute: 'In Kampfarenen, Börsen und Logos.',
    wo: 'In Knossos und vor der Wall Street',
    aehnlich: ['stier', 'kuh_indien', 'bulle_baer'],
    such: ['apis', 'kreta', 'kraft'],
    wiki: 'Stierkult (ägyptische Mythologie)',
    wikidata: 'Q1427313',
    bild: Symbolbild(
      'Bull leaping minoan fresco archmus Heraklion.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ae/Bull_leaping_minoan_fresco_archmus_Heraklion.jpg/500px-Bull_leaping_minoan_fresco_archmus_Heraklion.jpg',
      urheber: 'Jebulon',
      lizenz: 'CC0',
      zeigt: 'Stiersprung, Fresko aus Kreta, Museum Heraklion',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'pferd',
    name: 'Pferd',
    weitere: ['Ross'],
    gruppe: 'tiere',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Steppenvölker, Europa und Asien',
    zeichen: '🐎',
    asset: 'assets/images/icons3d/cab_horse.webp',
    bedeutung:
        'Das Pferd steht für Freiheit, Schnelligkeit und Adel. In vielen '
        'Sagen trägt es die Seele oder zieht den Sonnenwagen.',
    heute: 'In Wappen, etwa von Niedersachsen, und Marken.',
    wo: 'Auf Denkmälern',
    erzaehlt:
        'Die erhobenen Hufe eines Reiterdenkmals sollen verraten, wie der '
        'Reiter starb.',
    bekannt: 'Das ist keine feste Regel, viele Denkmäler widersprechen ihr.',
    aehnlich: ['ehwaz', 'hufeisen', 'einhorn'],
    such: ['reiter', 'freiheit', 'sonnenwagen'],
    wiki: 'Hauspferd',
    wikidata: 'Q726',
    bild: Symbolbild(
      'White horse from air.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f5/White_horse_from_air.jpg/500px-White_horse_from_air.jpg',
      urheber: 'Dan Huby',
      lizenz: 'Public domain',
      zeigt: 'Weißes Pferd von Uffington, England, aus der Luft',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'hirsch',
    name: 'Hirsch',
    gruppe: 'tiere',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Nordeuropa, Steppe und Christentum',
    zeichen: '🦌',
    asset: 'assets/images/icons3d/cab_deer.webp',
    bedeutung:
        'Das Geweih fällt ab und wächst neu. Der Hirsch steht deshalb für '
        'Wiederkehr. Dem heiligen Hubertus erschien einer mit Kreuz.',
    heute: 'Bei Jägern und in Wappen.',
    wo: 'Auf Likörflaschen, an Forsthäusern und auf Höhlenbildern',
    aehnlich: ['cernunnos', 'san_eland'],
    such: ['geweih', 'hubertus', 'wald'],
    wiki: 'Rothirsch',
    wikidata: 'Q79794',
    bild: Symbolbild(
      'Medieval conical seal matrix, stag (impression) (FindID 155584).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1d/Medieval_conical_seal_matrix%2C_stag_%28impression%29_%28FindID_155584%29.jpg/500px-Medieval_conical_seal_matrix%2C_stag_%28impression%29_%28FindID_155584%29.jpg',
      urheber: 'Winchester Museum Service, Robert Webley',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Abdruck eines mittelalterlichen Siegels, England',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'baer',
    name: 'Bär',
    gruppe: 'tiere',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Nordeuropa, Sibirien und Nordamerika',
    zeichen: '🐻',
    asset: 'assets/images/icons3d/cab_bear.webp',
    bedeutung:
        'Der Bär schläft im Winter und kommt im Frühling wieder. Er steht '
        'für Kraft und Mutterschaft.',
    heute: 'In Wappen von Bern und Berlin.',
    wo: 'In Wappen und Kinderzimmern',
    bekannt:
        'Das deutsche Wort bedeutet wohl „der Braune“. Vermutlich mied man '
        'den eigentlichen Namen aus Scheu.',
    aehnlich: ['baer_berlin', 'totempfahl'],
    such: ['kraft', 'winterschlaf', 'name'],
    wiki: 'Braunbär',
    wikidata: 'Q36341',
    bild: Symbolbild(
      'Kamchatka Brown Bear near Dvuhyurtochnoe on 2015-07-23.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5d/Kamchatka_Brown_Bear_near_Dvuhyurtochnoe_on_2015-07-23.jpg/500px-Kamchatka_Brown_Bear_near_Dvuhyurtochnoe_on_2015-07-23.jpg',
      urheber: 'Robert F. Tobler',
      lizenz: 'CC BY-SA 4.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'biene',
    name: 'Biene',
    gruppe: 'tiere',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Ägypten, Griechenland und Frankreich',
    zeichen: '🐝',
    asset: 'assets/images/icons3d/cab_bee.webp',
    bedeutung:
        'Die Biene steht für Fleiß, Ordnung und Seele. In Ägypten gehörte '
        'sie zum Titel des Königs, Napoleon wählte sie statt der Lilie.',
    heute: 'In Wappen und beim Naturschutz.',
    wo: 'In Hieroglyphen und auf dem Krönungsmantel Napoleons',
    bekannt: 'Napoleon griff goldene Bienen aus dem Grab des Merowingerkönigs '
        'Childerich auf. Manche Forscher halten sie für Zikaden.',
    aehnlich: ['bienenkorb', 'skarabaeus'],
    such: ['fleiß', 'napoleon', 'honig'],
    wiki: 'Westliche Honigbiene',
    wikidata: 'Q30034',
    bild: Symbolbild(
      'Archaeological Museum of Heraklion – Bee pendant.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7d/Archaeological_Museum_of_Heraklion_%E2%80%93_Bee_pendant.jpg/500px-Archaeological_Museum_of_Heraklion_%E2%80%93_Bee_pendant.jpg',
      urheber: 'Cayambe',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Goldanhänger aus Malia, Kreta, 1800 bis 1700 v. Chr.',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'schmetterling',
    name: 'Schmetterling',
    gruppe: 'tiere',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Griechenland, Mexiko und Japan',
    zeichen: '🦋',
    asset: 'assets/images/icons3d/cab_butterfly.webp',
    bedeutung:
        'Aus der Raupe wird ein Falter. Im Griechischen heißt er wie die '
        'Seele: psyche. Er steht für Verwandlung.',
    heute: 'Auf Grabsteinen und Tätowierungen.',
    wo: 'In Kunst und Trauerkarten',
    erzaehlt:
        'Monarchfalter-Tätowierungen sollen auf ein geheimes Programm zur '
        'Gedankenkontrolle hinweisen.',
    bekannt:
        '„Monarch“ ist eine Erzählung aus den 1990er Jahren. Belegt ist das '
        'CIA-Programm MKULTRA, das 1975 öffentlich untersucht wurde. Ein '
        'Teilprojekt mit Schmetterlingen ist darin nicht nachgewiesen.',
    aehnlich: ['phoenix', 'skarabaeus'],
    such: ['seele', 'verwandlung', 'monarch'],
    wiki: 'Schmetterlinge',
    wikidata: 'Q28319',
    bild: Symbolbild(
      'Mignon Vanitas (detail) 01.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ae/Mignon_Vanitas_%28detail%29_01.jpg/500px-Mignon_Vanitas_%28detail%29_01.jpg',
      urheber: 'Abraham Mignon',
      lizenz: 'Public domain',
      zeigt: 'Ausschnitt aus einem Vanitas-Bild von Abraham Mignon',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'spinne',
    name: 'Spinne',
    weitere: ['Spinnennetz'],
    gruppe: 'tiere',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Griechenland, Westafrika und Nordamerika',
    zeichen: '🕷',
    asset: 'assets/images/icons3d/cab_spider.webp',
    bedeutung:
        'Die Spinne steht für Geschick, Schicksal und Geduld. In Westafrika '
        'ist Anansi ein schlauer Erzähler.',
    heute: 'In Märchen, Comics und zu Halloween.',
    wo: 'In Kunst wie „Maman“ von Louise Bourgeois',
    aehnlich: ['traumfaenger', 'nro_krake'],
    such: ['netz', 'anansi', 'schicksal'],
    wiki: 'Webspinnen',
    wikidata: 'Q1357',
    bild: Symbolbild(
      'Líneas de Nazca, Nazca, Perú, 2015-07-29, DD 54.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/42/L%C3%ADneas_de_Nazca%2C_Nazca%2C_Per%C3%BA%2C_2015-07-29%2C_DD_54.JPG/500px-L%C3%ADneas_de_Nazca%2C_Nazca%2C_Per%C3%BA%2C_2015-07-29%2C_DD_54.JPG',
      urheber: 'Diego Delso',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Spinne der Nazca-Linien, Peru',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'elefant',
    name: 'Elefant',
    gruppe: 'tiere',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Indien und Afrika',
    zeichen: '🐘',
    asset: 'assets/images/icons3d/cab_elephant.webp',
    bedeutung:
        'Der Elefant steht für Gedächtnis, Kraft und Ruhe. In Indien trägt '
        'er Götter und Könige.',
    heute: 'Wappentier der Republikaner in den USA.',
    wo: 'In Tempeln, Märchen und auf Schmuck',
    erzaehlt: 'Elefanten sollen zum Sterben auf einen Friedhof gehen.',
    bekannt: 'Dafür fand man keinen Beleg. Sie bleiben aber bei toten '
        'Artgenossen stehen und berühren die Knochen.',
    aehnlich: ['ganesha', 'kuh_indien'],
    such: ['gedächtnis', 'glück', 'kraft'],
    wiki: 'Elefanten',
    wikidata: 'Q2372824',
    bild: Symbolbild(
      'Serengeti Elefantenherde1.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5b/Serengeti_Elefantenherde1.jpg/500px-Serengeti_Elefantenherde1.jpg',
      urheber: 'Ikiwaner',
      lizenz: 'GFDL 1.2',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'hase',
    name: 'Hase',
    weitere: ['Osterhase', 'Dreihasenfenster'],
    gruppe: 'tiere',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Europa und Ostasien',
    zeichen: '🐇',
    asset: 'assets/images/icons3d/cab_rabbit.webp',
    bedeutung:
        'Der Hase steht für Fruchtbarkeit und Frühling. In China lebt er im '
        'Mond. Drei Hasen mit nur drei Ohren laufen im Kreis und haben doch '
        'jeder zwei.',
    heute: 'Zu Ostern.',
    wo: 'Im Paderborner Dom',
    erzaehlt: 'Der Osterhase soll von einer germanischen Göttin Ostara kommen.',
    bekannt: 'Beda nennt nur eine Göttin Eostre, von Hasen schreibt er nichts. '
        'Der Osterhase ist erst seit dem 17. Jahrhundert belegt.',
    aehnlich: ['ostereier', 'weisses_kaninchen', 'playboy_hase'],
    such: ['ostern', 'paderborn', 'mond'],
    wiki: 'Paderborner Dom',
    wikidata: 'Q447201',
    bild: Symbolbild(
      'Paderborn Dom asv2024-05 img05.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/90/Paderborn_Dom_asv2024-05_img05.jpg/500px-Paderborn_Dom_asv2024-05_img05.jpg',
      urheber: 'A.Savin',
      lizenz: 'FAL',
      zeigt: 'Dreihasenfenster am Paderborner Dom',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'schwan',
    name: 'Schwan',
    gruppe: 'tiere',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Griechenland, Norden und Indien',
    bedeutung: 'Der Schwan steht für Schönheit, Treue und Verwandlung. Zeus '
        'näherte sich Leda als Schwan.',
    heute: 'In Märchen, Ballett und auf lutherischen Kirchen.',
    wo: 'In Norddeutschland auf Kirchtürmen',
    erzaehlt: 'Vor dem Tod soll er besonders schön singen.',
    bekannt:
        'Der „Schwanengesang“ ist eine antike Erzählung. Singschwäne rufen '
        'tatsächlich melodisch, aber nicht vor dem Tod.',
    aehnlich: ['rabe', 'lutherrose'],
    such: ['treue', 'lohengrin', 'gesang'],
    wiki: 'Höckerschwan',
    wikidata: 'Q25402',
    bild: Symbolbild(
      'Mute.swan.cygnets.750pix.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8f/Mute.swan.cygnets.750pix.jpg/500px-Mute.swan.cygnets.750pix.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'einhorn',
    name: 'Einhorn',
    gruppe: 'tiere',
    kultur: SymbolKultur.europa,
    herkunft: 'Griechische Berichte über Indien, Mittelalter',
    zeichen: '🦄',
    asset: 'assets/images/icons3d/cab_unicorn.webp',
    bedeutung:
        'Das scheue Tier lässt sich nur von einer Jungfrau fangen. Es steht '
        'für Reinheit und in der Kirche für Christus.',
    heute: 'Wappentier Schottlands und Liebling der Kinder.',
    wo: 'In Wappen und auf Wandteppichen in Paris',
    erzaehlt: 'Das Horn soll Gift erkennen.',
    bekannt: 'Verkauft wurde der Stoßzahn des Narwals, zu Preisen wie Gold.',
    aehnlich: ['qilin', 'pferd'],
    such: ['reinheit', 'schottland', 'narwal'],
    wiki: 'Einhorn',
    wikidata: 'Q7246',
    bild: Symbolbild(
      'San Giovanni Evangelista in Ravenna, unicorn.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2b/San_Giovanni_Evangelista_in_Ravenna%2C_unicorn.jpg/500px-San_Giovanni_Evangelista_in_Ravenna%2C_unicorn.jpg',
      urheber:
          'Watchduck You can name the author as "T. Piesk", "Tilman Piesk" or "Watchduck".',
      lizenz: 'Public domain',
      zeigt: 'Mosaik in San Giovanni Evangelista, Ravenna',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'meerjungfrau',
    name: 'Meerjungfrau',
    weitere: ['Sirene', 'Nixe'],
    gruppe: 'tiere',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Syrien, Griechenland und europäische Küsten',
    bedeutung:
        'Halb Frau, halb Fisch lockt sie Seeleute. Sie steht für Sehnsucht '
        'und Gefahr.',
    heute: 'Wappen Warschaus und Wahrzeichen Kopenhagens.',
    wo: 'An Kirchen, Häfen und in Märchen',
    erzaehlt: 'Seeleute sollen Seekühe für Meerjungfrauen gehalten haben.',
    bekannt:
        'Kolumbus schrieb 1493, er habe drei gesehen, sie seien aber nicht '
        'so schön wie gemalt. Vermutlich waren es Seekühe.',
    aehnlich: ['starbucks', 'fische'],
    such: ['meer', 'nixe', 'warschau'],
    wiki: 'Meerjungfrau',
    wikidata: 'Q182559',
    bild: Symbolbild(
      'St Laurence mermaid misericord.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7f/St_Laurence_mermaid_misericord.JPG/500px-St_Laurence_mermaid_misericord.JPG',
      urheber: 'Charlesdrakew',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Geschnitzter Kirchensitz in Ludlow, England',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'schildkroete',
    name: 'Schildkröte',
    weitere: ['Weltenschildkröte'],
    gruppe: 'tiere',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Indien, China und Nordamerika',
    zeichen: '🐢',
    asset: 'assets/images/icons3d/cab_turtle.webp',
    bedeutung: 'In mehreren Kulturen trägt sie die Welt. Sie steht für Alter, '
        'Geduld und Halt.',
    heute: 'Als Glückszeichen.',
    wo: 'In Tempeln und Schöpfungsgeschichten',
    bekannt: 'Viele Völker im Nordosten Amerikas nennen den Kontinent '
        '„Schildkröteninsel“.',
    aehnlich: ['elefant', 'langlebigkeit'],
    such: ['geduld', 'schöpfung', 'alter'],
    wikidata: 'Q8036370',
    bild: Symbolbild(
      'PSM V10 D562 The hindoo earth.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c0/PSM_V10_D562_The_hindoo_earth.jpg/500px-PSM_V10_D562_The_hindoo_earth.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'hahn',
    name: 'Hahn',
    weitere: ['Wetterhahn'],
    gruppe: 'tiere',
    kultur: SymbolKultur.europa,
    herkunft: 'Antike, Christentum und Frankreich',
    bedeutung: 'Er kräht, wenn der Tag kommt, und steht für Wachsamkeit. Auf '
        'Kirchtürmen erinnert er an Petrus, der Jesus dreimal verleugnete.',
    heute: 'Wahrzeichen Frankreichs.',
    wo: 'Auf Kirchtürmen und Trikots',
    bekannt: 'Auf Lateinisch heißt gallus „Hahn“ und „Gallier“. Aus diesem '
        'Wortspiel wurde das Zeichen Frankreichs.',
    aehnlich: ['kreuz_umgekehrt', 'sonne'],
    such: ['wachsamkeit', 'frankreich', 'kirchturm'],
    wiki: 'Hahn (Wappentier)',
    wikidata: 'Q688973',
    bild: Symbolbild(
      'Hallstadt St. Kilian Wetterhahn-20210720-RM-102230.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e1/Hallstadt_St._Kilian_Wetterhahn-20210720-RM-102230.jpg/500px-Hallstadt_St._Kilian_Wetterhahn-20210720-RM-102230.jpg',
      urheber: 'Ermell',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Wetterhahn auf einem Kirchturm',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'DEU Hähnlein COA.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0c/DEU_H%C3%A4hnlein_COA.svg/500px-DEU_H%C3%A4hnlein_COA.svg.png',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'skorpion_tier',
    name: 'Skorpion (Tier)',
    weitere: ['Serket'],
    gruppe: 'tiere',
    kultur: SymbolKultur.aegypten,
    herkunft: 'Ägypten und Mesopotamien',
    zeichen: '🦂',
    asset: 'assets/images/icons3d/cab_scorpion.webp',
    bedeutung: 'Der giftige Skorpion gehörte der Göttin Serket, die vor seinem '
        'Stich schützte. Er steht für Gefahr und Abwehr.',
    heute: 'In Schmuck und Tätowierungen.',
    wo: 'Auf ägyptischen Särgen',
    erzaehlt: 'Von Feuer umringt soll er sich selbst erstechen.',
    bekannt:
        'Gegen das eigene Gift sind Skorpione weitgehend unempfindlich. Was '
        'man sah, sind Krämpfe durch die Hitze.',
    aehnlich: ['skorpion', 'uraeus'],
    such: ['gift', 'ägypten', 'wüste'],
    wiki: 'Selket',
    wikidata: 'Q207636',
    bild: Symbolbild(
      'Ägyptisches Museum Kairo 2016-03-29 Tutanchamun Grabschatz 02.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/80/%C3%84gyptisches_Museum_Kairo_2016-03-29_Tutanchamun_Grabschatz_02.jpg/500px-%C3%84gyptisches_Museum_Kairo_2016-03-29_Tutanchamun_Grabschatz_02.jpg',
      urheber: 'Djehouty',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Göttin Selket aus dem Grab Tutanchamuns',
      foto: true,
      gross: true,
    ),
  ),
];
