// Power animals for the shamanic tools: traits people gave them, how the
// animal lives, and what is told about it, with the people named. Own words.
// Checked against the linked pages.

class Krafttier {
  const Krafttier({
    required this.name,
    required this.latein,
    required this.eigenschaften,
    required this.natur,
    required this.naturUrl,
    required this.sage,
    required this.sageTitel,
    required this.sageUrl,
    required this.frage,
  });

  final String name;
  final String latein;
  final List<String> eigenschaften;
  final String natur;
  final String naturUrl;
  final String sage;
  final String sageTitel;
  final String sageUrl;
  final String frage;
}

/// Animals whose name, traits or stories contain [text], all without one.
List<Krafttier> krafttiereMit(String text) {
  final wort = text.trim().toLowerCase();
  if (wort.isEmpty) return krafttiere;
  return [
    for (final t in krafttiere)
      if (t.name.toLowerCase().contains(wort) ||
          t.eigenschaften.any((e) => e.toLowerCase().contains(wort)) ||
          t.sage.toLowerCase().contains(wort))
        t
  ];
}

const krafttiere = <Krafttier>[
  Krafttier(
    name: 'Adler',
    latein: 'Aquila chrysaetos',
    eigenschaften: ['Überblick', 'Mut', 'Würde'],
    natur:
        'Der Steinadler hat eine Flügelspannweite von mehr als zwei Metern. '
        'Ein Paar bleibt oft viele Jahre zusammen und benutzt denselben '
        'Horst.',
    naturUrl: 'https://de.wikipedia.org/wiki/Aquila_chrysaetos',
    sage:
        'Bei den Griechen trug der Adler die Blitze des Zeus. Die Azteken '
        'gründeten ihre Hauptstadt dort, wo ein Adler auf einem Kaktus saß.',
    sageTitel: 'Tenochtitlan',
    sageUrl: 'https://de.wikipedia.org/wiki/Tenochtitlan',
    frage: 'Was siehst du klarer, wenn du Abstand nimmst?',
  ),
  Krafttier(
    name: 'Ameise',
    latein: 'Formica rufa',
    eigenschaften: ['Zusammenarbeit', 'Ausdauer', 'Plan'],
    natur:
        'Waldameisen tragen ein Vielfaches ihres eigenen Gewichts. Ihr '
        'Haufen hält im Inneren immer etwa die gleiche Wärme.',
    naturUrl: 'https://de.wikipedia.org/wiki/Formica_rufa',
    sage:
        'Nach einer griechischen Sage machte Zeus aus Ameisen Menschen, die '
        'Myrmidonen. Nach einer Erzählung der Hopi retteten die Ameisenleute '
        'die Menschen in unterirdischen Räumen.',
    sageTitel: 'Myrmidonen',
    sageUrl: 'https://de.wikipedia.org/wiki/Myrmidonen',
    frage: 'Wobei würdest du gern Hilfe annehmen?',
  ),
  Krafttier(
    name: 'Biber',
    latein: 'Castor fiber',
    eigenschaften: ['Fleiß', 'Geduld', 'Heimat'],
    natur:
        'Biber fällen Bäume mit ihren Zähnen und stauen Bäche auf. In ihren '
        'Teichen leben später Frösche, Libellen und Fische.',
    naturUrl: 'https://de.wikipedia.org/wiki/Castor_fiber',
    sage:
        'Viele Erzählungen aus Nordamerika machen den Biber zum Baumeister '
        'der Landschaft. Bei den Blackfoot gab es lange ein Verbot, ihn zu '
        'jagen, bis der Pelzhandel kam.',
    sageTitel: 'Blackfoot Confederacy',
    sageUrl: 'https://en.wikipedia.org/wiki/Blackfoot_Confederacy',
    frage: 'Was baust du gerade, und für wen?',
  ),
  Krafttier(
    name: 'Biene',
    latein: 'Apis mellifera',
    eigenschaften: ['Gemeinschaft', 'Fleiß', 'Süße'],
    natur:
        'Honigbienen zeigen einander mit einem Tanz, wo Blüten stehen. Eine '
        'einzelne Biene sammelt in ihrem Leben nur etwa einen Teelöffel '
        'Honig.',
    naturUrl: 'https://de.wikipedia.org/wiki/Apis_mellifera',
    sage:
        'In Ägypten entstanden die Bienen nach einem alten Text aus den '
        'Tränen des Sonnengottes Re. Bei den Griechen fütterten Bienen den '
        'kleinen Zeus mit Honig.',
    sageTitel: 'Bees in mythology',
    sageUrl: 'https://en.wikipedia.org/wiki/Bees_in_mythology',
    frage: 'Was trägst du zum Ganzen bei?',
  ),
  Krafttier(
    name: 'Bison',
    latein: 'Bison bison',
    eigenschaften: ['Dankbarkeit', 'Fülle', 'Standhaftigkeit'],
    natur:
        'Einst zogen viele Millionen Bisons durch die Prärie. Um 1890 lebten '
        'nur noch wenige hundert, heute sind es wieder viele tausend.',
    naturUrl: 'https://de.wikipedia.org/wiki/Bison_bison',
    sage:
        'Den Lakota brachte die Weiße Büffelkalbfrau die heilige Pfeife. Im '
        'Fortgehen verwandelte sie sich in ein weißes Bisonkalb.',
    sageTitel: 'White Buffalo Calf Woman',
    sageUrl: 'https://en.wikipedia.org/wiki/White_Buffalo_Calf_Woman',
    frage: 'Wofür bist du heute dankbar?',
  ),
  Krafttier(
    name: 'Bär',
    latein: 'Ursus arctos',
    eigenschaften: ['Kraft', 'Ruhe', 'Schutz'],
    natur:
        'Braunbären fressen vor allem Pflanzen, Beeren und Insekten. Im '
        'Winter ruhen sie monatelang, ohne zu fressen. In dieser Zeit kommen '
        'die winzigen Jungen zur Welt.',
    naturUrl: 'https://de.wikipedia.org/wiki/Ursus_arctos',
    sage:
        'Für die Ainu im Norden Japans war der Bär ein Gott, der die '
        'Menschen besucht. Die Griechen sahen in der Großen Bärin am Himmel '
        'die verwandelte Nymphe Kallisto.',
    sageTitel: 'Iomante',
    sageUrl: 'https://en.wikipedia.org/wiki/Iomante',
    frage: 'Wann gönnst du dir eine echte Pause?',
  ),
  Krafttier(
    name: 'Dachs',
    latein: 'Meles meles',
    eigenschaften: ['Beständigkeit', 'Ordnung', 'Tiefe'],
    natur:
        'Dachsbauten werden über viele Jahrzehnte weitervererbt und haben '
        'eigene Schlafkammern. Dachse tragen regelmäßig frisches Laub hinein.',
    naturUrl: 'https://de.wikipedia.org/wiki/Meles_meles',
    sage:
        'Im deutschen Volksglauben sagt der Dachs am 2. Februar das Wetter '
        'voraus. In Amerika wurde daraus das Murmeltier.',
    sageTitel: 'Groundhog Day',
    sageUrl: 'https://en.wikipedia.org/wiki/Groundhog_Day',
    frage: 'Was gibt deinem Zuhause Halt?',
  ),
  Krafttier(
    name: 'Delfin',
    latein: 'Tursiops truncatus',
    eigenschaften: ['Spiel', 'Atem', 'Verbundenheit'],
    natur:
        'Delfine rufen einander mit eigenen Pfiffen, fast wie mit Namen. '
        'Beim Schlafen ruht immer nur eine Hälfte ihres Gehirns.',
    naturUrl: 'https://de.wikipedia.org/wiki/Tursiops_truncatus',
    sage:
        'Der griechische Sänger Arion wurde nach der Sage von einem Delfin '
        'ans Ufer getragen.',
    sageTitel: 'Arion von Lesbos',
    sageUrl: 'https://de.wikipedia.org/wiki/Arion_von_Lesbos',
    frage: 'Mit wem kannst du unbeschwert sein?',
  ),
  Krafttier(
    name: 'Eichhörnchen',
    latein: 'Sciurus vulgaris',
    eigenschaften: ['Vorsorge', 'Schnelligkeit', 'Humor'],
    natur:
        'Eichhörnchen vergraben im Herbst tausende Nüsse. Einige vergessen '
        'sie, und daraus wachsen Bäume.',
    naturUrl: 'https://de.wikipedia.org/wiki/Sciurus_vulgaris',
    sage:
        'Ratatöskr läuft am Weltenbaum auf und ab und trägt Schimpfworte '
        'zwischen dem Adler oben und dem Drachen unten.',
    sageTitel: 'Ratatöskr',
    sageUrl: 'https://de.wikipedia.org/wiki/Ratat%C3%B6skr',
    frage: 'Was möchtest du für später aufheben?',
  ),
  Krafttier(
    name: 'Eidechse',
    latein: 'Lacerta viridis',
    eigenschaften: ['Sonne', 'Träume', 'Loslassen'],
    natur:
        'In Gefahr wirft eine Eidechse ihren Schwanz ab, und er wächst nach. '
        'Ohne Sonne wird sie nicht richtig wach.',
    naturUrl: 'https://de.wikipedia.org/wiki/Lacerta_viridis',
    sage:
        'In Australien erzählen Aborigines von Tarrotarro, dem '
        'Eidechsenwesen, das die Menschen in Mann und Frau teilte und sie '
        'das Malen lehrte.',
    sageTitel: 'Lizard',
    sageUrl: 'https://en.wikipedia.org/wiki/Lizard',
    frage: 'Was kannst du loslassen, um frei zu sein?',
  ),
  Krafttier(
    name: 'Eisbär',
    latein: 'Ursus maritimus',
    eigenschaften: ['Stärke', 'Alleinsein', 'Überleben'],
    natur:
        'Unter dem weißen Fell ist die Haut des Eisbären schwarz. Er braucht '
        'das Meereis, um Robben zu jagen, und es wird immer weniger.',
    naturUrl: 'https://de.wikipedia.org/wiki/Ursus_maritimus',
    sage:
        'Bei den Inuit gilt Nanuk als Herr der Bären. Er entscheidet, ob ein '
        'Jäger Erfolg hat.',
    sageTitel: 'Nanook',
    sageUrl: 'https://en.wikipedia.org/wiki/Nanook',
    frage: 'Was brauchst du wirklich zum Leben?',
  ),
  Krafttier(
    name: 'Eisvogel',
    latein: 'Alcedo atthis',
    eigenschaften: ['Stille', 'Glück', 'genauer Blick'],
    natur:
        'Der Eisvogel stößt kopfüber ins Wasser und fängt kleine Fische. '
        'Seine Röhre gräbt er in steile Ufer.',
    naturUrl: 'https://de.wikipedia.org/wiki/Alcedo_atthis',
    sage:
        'Die Griechen erzählten von Alkyone, die in einen Eisvogel '
        'verwandelt wurde. Für ihre Brut schweigen im Winter einige Tage '
        'lang die Winde.',
    sageTitel: 'Halkyonische Tage',
    sageUrl: 'https://de.wikipedia.org/wiki/Halkyonische_Tage',
    frage: 'Wo findest du deine stillen Tage?',
  ),
  Krafttier(
    name: 'Elefant',
    latein: 'Loxodonta africana',
    eigenschaften: ['Erinnerung', 'Familie', 'Geduld'],
    natur:
        'Eine alte Kuh führt die Herde und kennt die Wasserstellen. An den '
        'Knochen toter Artgenossen bleiben Elefanten oft lange stehen.',
    naturUrl: 'https://de.wikipedia.org/wiki/Loxodonta_africana',
    sage:
        'Der indische Gott Ganesha hat einen Elefantenkopf. Indra, der König '
        'der Götter, reitet auf dem weißen Elefanten Airavata.',
    sageTitel: 'Ganesha',
    sageUrl: 'https://de.wikipedia.org/wiki/Ganesha',
    frage: 'Welche Erinnerung gibt dir Kraft?',
  ),
  Krafttier(
    name: 'Ente',
    latein: 'Anas platyrhynchos',
    eigenschaften: ['Gelassenheit', 'Anpassung', 'Fürsorge'],
    natur:
        'Stockenten sind im Wasser, an Land und in der Luft zu Hause. Sie '
        'fetten ihr Gefieder ein, deshalb perlt das Wasser ab.',
    naturUrl: 'https://de.wikipedia.org/wiki/Anas_platyrhynchos',
    sage:
        'Im finnischen Kalevala legt eine Ente ihre Eier auf das Knie der '
        'Luftgöttin Ilmatar. Aus den zerbrochenen Schalen entstehen Erde und '
        'Himmel.',
    sageTitel: 'Ilmatar',
    sageUrl: 'https://de.wikipedia.org/wiki/Ilmatar',
    frage: 'Was darf heute an dir abperlen?',
  ),
  Krafttier(
    name: 'Esel',
    latein: 'Equus asinus',
    eigenschaften: ['Geduld', 'Bescheidenheit', 'eigener Wille'],
    natur:
        'Esel bleiben bei Gefahr stehen und denken nach. Deshalb hält man '
        'sie zu Unrecht für stur.',
    naturUrl: 'https://de.wikipedia.org/wiki/Equus_asinus',
    sage:
        'In der Bibel sieht die Eselin des Bileam den Engel vor ihrem Herrn '
        'und beginnt zu sprechen.',
    sageTitel: 'Bileam',
    sageUrl: 'https://de.wikipedia.org/wiki/Bileam',
    frage: 'Wann ist Stehenbleiben klüger als Weitergehen?',
  ),
  Krafttier(
    name: 'Eule',
    latein: 'Strix aluco',
    eigenschaften: ['Stille', 'Weisheit', 'Nacht'],
    natur:
        'Der Waldkauz fliegt fast lautlos, weil der Rand seiner Federn weich '
        'gefranst ist. Er kann den Kopf sehr weit nach hinten drehen.',
    naturUrl: 'https://de.wikipedia.org/wiki/Strix_aluco',
    sage:
        'In Athen gehörte die Eule zu Athene und war auf den Münzen zu '
        'sehen. Die Navajo hören in ihrem Ruf eine Warnung.',
    sageTitel: 'Eule der Minerva',
    sageUrl: 'https://de.wikipedia.org/wiki/Eule_der_Minerva',
    frage: 'Was erkennst du erst, wenn es still wird?',
  ),
  Krafttier(
    name: 'Falke',
    latein: 'Falco peregrinus',
    eigenschaften: ['Tempo', 'Ziel', 'Weitblick'],
    natur:
        'Wanderfalken sind im Sturzflug die schnellsten Tiere der Welt. Sie '
        'erreichen dabei über dreihundert Stundenkilometer.',
    naturUrl: 'https://de.wikipedia.org/wiki/Falco_peregrinus',
    sage:
        'Der ägyptische Gott Horus trägt einen Falkenkopf. In der Edda leiht '
        'Freya anderen Göttern ihr Falkenkleid.',
    sageTitel: 'Horus',
    sageUrl: 'https://de.wikipedia.org/wiki/Horus',
    frage: 'Was ist gerade dein wichtigstes Ziel?',
  ),
  Krafttier(
    name: 'Fischotter',
    latein: 'Lutra lutra',
    eigenschaften: ['Spiel', 'Neugier', 'Leichtigkeit'],
    natur:
        'Fischotter haben das dichteste Fell unter den heimischen Tieren, so '
        'dringt kein Wasser ein. Junge Otter müssen das Schwimmen erst '
        'lernen.',
    naturUrl: 'https://de.wikipedia.org/wiki/Lutra_lutra',
    sage:
        'Bei den Zoroastriern im alten Persien stand der Otter unter '
        'besonderem Schutz. Ihn zu töten galt als schweres Vergehen.',
    sageTitel: 'Otter',
    sageUrl: 'https://en.wikipedia.org/wiki/Otter',
    frage: 'Wann hast du zuletzt einfach gespielt?',
  ),
  Krafttier(
    name: 'Fledermaus',
    latein: 'Myotis myotis',
    eigenschaften: ['Gespür', 'Neuanfang', 'Nacht'],
    natur:
        'Fledermäuse rufen im Ultraschall und hören am Echo, wo ein Insekt '
        'fliegt. Sie sind die einzigen Säugetiere, die richtig fliegen '
        'können.',
    naturUrl: 'https://de.wikipedia.org/wiki/Myotis_myotis',
    sage:
        'In China gilt die Fledermaus als Glückszeichen, weil ihr Name so '
        'klingt wie das Wort für Glück. Die Maya kannten den Fledermausgott '
        'Camazotz.',
    sageTitel: 'Cama Zotz',
    sageUrl: 'https://de.wikipedia.org/wiki/Cama_Zotz',
    frage: 'Worauf hörst du, wenn du nichts sehen kannst?',
  ),
  Krafttier(
    name: 'Frosch',
    latein: 'Hyla arborea',
    eigenschaften: ['Reinigung', 'Wandel', 'Regen'],
    natur:
        'Laubfrösche klettern mit Haftscheiben an den Zehen. Aus der '
        'Kaulquappe wird in wenigen Wochen ein Tier, das an Land lebt.',
    naturUrl: 'https://de.wikipedia.org/wiki/Hyla_arborea',
    sage:
        'Die ägyptische Göttin Heket hat einen Froschkopf und hilft bei der '
        'Geburt. In vielen Märchen wird aus einem Frosch ein Königssohn.',
    sageTitel: 'Heket',
    sageUrl: 'https://de.wikipedia.org/wiki/Heket',
    frage: 'Was an dir hat sich verwandelt, ohne dass du es gemerkt hast?',
  ),
  Krafttier(
    name: 'Fuchs',
    latein: 'Vulpes vulpes',
    eigenschaften: ['Klugheit', 'Anpassung', 'Stille'],
    natur:
        'Füchse leben im Wald und mitten in der Stadt. Sie hören eine Maus '
        'unter dem Schnee und springen dann von oben auf sie.',
    naturUrl: 'https://de.wikipedia.org/wiki/Vulpes_vulpes',
    sage:
        'In Japan sind weiße Füchse die Boten der Gottheit Inari. Im '
        'Mittelalter erzählte man in Europa von Reineke Fuchs, der alle '
        'überlistet.',
    sageTitel: 'Inari',
    sageUrl: 'https://de.wikipedia.org/wiki/Inari_(Kami)',
    frage: 'Wo hilft dir Klugheit mehr als Kraft?',
  ),
  Krafttier(
    name: 'Gans',
    latein: 'Anser anser',
    eigenschaften: ['Zusammenhalt', 'Wachsamkeit', 'Reise'],
    natur:
        'Graugänse wechseln sich beim Fliegen an der Spitze ab. Küken laufen '
        'dem ersten Wesen nach, das sie sehen.',
    naturUrl: 'https://de.wikipedia.org/wiki/Anser_anser',
    sage:
        'In Rom sollen die Gänse der Juno mit ihrem Geschrei das Kapitol vor '
        'den Galliern gerettet haben.',
    sageTitel: 'Juno',
    sageUrl: 'https://de.wikipedia.org/wiki/Juno_(Mythologie)',
    frage: 'Wen kannst du heute ein Stück ablösen?',
  ),
  Krafttier(
    name: 'Hahn',
    latein: 'Gallus gallus domesticus',
    eigenschaften: ['Wachheit', 'Mut', 'neuer Tag'],
    natur:
        'Hähne krähen schon vor Sonnenaufgang, denn sie haben eine innere '
        'Uhr. Der Ranghöchste beginnt.',
    naturUrl: 'https://de.wikipedia.org/wiki/Gallus_gallus_domesticus',
    sage:
        'In der Edda weckt der Hahn Gullinkambi die Götter. In Japan lockte '
        'das Krähen der Hähne die Sonnengöttin Amaterasu aus ihrer Höhle.',
    sageTitel: 'Gullinkambi',
    sageUrl: 'https://de.wikipedia.org/wiki/Gullinkambi',
    frage: 'Wofür möchtest du aufwachen?',
  ),
  Krafttier(
    name: 'Hase',
    latein: 'Lepus europaeus',
    eigenschaften: ['Wachheit', 'Fruchtbarkeit', 'Tempo'],
    natur:
        'Feldhasen laufen bis zu siebzig Stundenkilometer schnell und '
        'schlagen dabei Haken. Sie graben keinen Bau, sondern liegen in '
        'einer flachen Mulde.',
    naturUrl: 'https://de.wikipedia.org/wiki/Lepus_europaeus',
    sage:
        'In China und im alten Mexiko sah man einen Hasen im Mond. Bei den '
        'Anishinabe verwandelt sich der Held Nanabozho gern in einen Hasen.',
    sageTitel: 'Moon rabbit',
    sageUrl: 'https://en.wikipedia.org/wiki/Moon_rabbit',
    frage: 'Wovor läufst du weg, und wohin läufst du gern?',
  ),
  Krafttier(
    name: 'Hirsch',
    latein: 'Cervus elaphus',
    eigenschaften: ['Würde', 'Erneuerung', 'Wachheit'],
    natur:
        'Rothirsche werfen ihr Geweih jedes Jahr ab. In wenigen Monaten '
        'wächst ein neues, oft größeres.',
    naturUrl: 'https://de.wikipedia.org/wiki/Cervus_elaphus',
    sage:
        'Vier Hirsche fressen in der Edda an den Knospen des Weltenbaums. '
        'Der keltische Gott Cernunnos trägt ein Geweih.',
    sageTitel: 'Cernunnos',
    sageUrl: 'https://de.wikipedia.org/wiki/Cernunnos',
    frage: 'Was darf abfallen, damit Neues wachsen kann?',
  ),
  Krafttier(
    name: 'Hund',
    latein: 'Canis familiaris',
    eigenschaften: ['Treue', 'Begleitung', 'Freude'],
    natur:
        'Der Hund ist das älteste Haustier des Menschen. Er folgt unserem '
        'Fingerzeig oft besser als ein Schimpanse.',
    naturUrl: 'https://de.wikipedia.org/wiki/Canis_familiaris',
    sage:
        'Im alten Mexiko begleitete ein Hund die Toten über den Fluss in die '
        'Unterwelt. Bei den Griechen bewacht Kerberos das Totenreich.',
    sageTitel: 'Xoloitzcuintle',
    sageUrl: 'https://en.wikipedia.org/wiki/Xoloitzcuintle',
    frage: 'Auf wen kannst du dich verlassen?',
  ),
  Krafttier(
    name: 'Igel',
    latein: 'Erinaceus europaeus',
    eigenschaften: ['Schutz', 'Grenzen', 'Bescheidenheit'],
    natur:
        'Ein Igel trägt mehrere tausend Stacheln. Im Winterschlaf schlägt '
        'sein Herz nur noch wenige Male in der Minute.',
    naturUrl: 'https://de.wikipedia.org/wiki/Erinaceus_europaeus',
    sage:
        'Der griechische Dichter Archilochos schrieb: Der Fuchs weiß vieles, '
        'der Igel nur eines, aber etwas Großes.',
    sageTitel: 'The Hedgehog and the Fox',
    sageUrl: 'https://en.wikipedia.org/wiki/The_Hedgehog_and_the_Fox',
    frage: 'Wo brauchst du eine klare Grenze?',
  ),
  Krafttier(
    name: 'Jaguar',
    latein: 'Panthera onca',
    eigenschaften: ['Kraft', 'Nacht', 'Furchtlosigkeit'],
    natur:
        'Der Jaguar hat für seine Größe einen besonders kräftigen Biss und '
        'knackt sogar Schildkrötenpanzer. Er jagt auch im Wasser.',
    naturUrl: 'https://de.wikipedia.org/wiki/Panthera_onca',
    sage:
        'Schon die Olmeken in Mexiko schufen Figuren, halb Mensch und halb '
        'Jaguar. Dem aztekischen Gott Tezcatlipoca war er heilig.',
    sageTitel: 'Werejaguar',
    sageUrl: 'https://en.wikipedia.org/wiki/Werejaguar',
    frage: 'Was verliert seinen Schrecken, wenn du hinschaust?',
  ),
  Krafttier(
    name: 'Katze',
    latein: 'Felis catus',
    eigenschaften: ['Eigensinn', 'Anmut', 'Gelassenheit'],
    natur:
        'Hauskatzen stammen von der nordafrikanischen Falbkatze ab. Sie '
        'kamen zu den Menschen, weil in den Kornspeichern Mäuse waren.',
    naturUrl: 'https://de.wikipedia.org/wiki/Felis_catus',
    sage:
        'In Ägypten gehörte die Katze zur Göttin Bastet. Zwei Katzen ziehen '
        'in der Edda den Wagen der Freya.',
    sageTitel: 'Bastet',
    sageUrl: 'https://de.wikipedia.org/wiki/Bastet',
    frage: 'Wo möchtest du mehr nach deinem eigenen Kopf leben?',
  ),
  Krafttier(
    name: 'Kojote',
    latein: 'Canis latrans',
    eigenschaften: ['Humor', 'Überraschung', 'Lernen aus Fehlern'],
    natur:
        'Kojoten leben in der Wüste, in den Bergen und in Großstädten. '
        'Manchmal jagen sie gemeinsam mit einem Dachs.',
    naturUrl: 'https://de.wikipedia.org/wiki/Canis_latrans',
    sage:
        'In Geschichten der Navajo und vieler anderer Völker im Westen '
        'Nordamerikas ist Kojote ein Trickser. Er bringt Unordnung und '
        'manchmal auch das Feuer.',
    sageTitel: 'Coyote',
    sageUrl: 'https://en.wikipedia.org/wiki/Coyote_(mythology)',
    frage: 'Über welchen Fehler kannst du heute lachen?',
  ),
  Krafttier(
    name: 'Kolibri',
    latein: 'Trochilidae',
    eigenschaften: ['Freude', 'Leichtigkeit', 'Ausdauer'],
    natur:
        'Kolibris können auf der Stelle und sogar rückwärts fliegen. Ihr '
        'Herz schlägt bis zu tausendmal in der Minute.',
    naturUrl: 'https://de.wikipedia.org/wiki/Trochilidae',
    sage:
        'Der Name des aztekischen Gottes Huitzilopochtli enthält das Wort '
        'für Kolibri. Gefallene Krieger kehrten nach aztekischem Glauben als '
        'Kolibris zurück.',
    sageTitel: 'Huitzilopochtli',
    sageUrl: 'https://de.wikipedia.org/wiki/Huitzilopochtli',
    frage: 'Wo findest du heute etwas Süßes?',
  ),
  Krafttier(
    name: 'Kondor',
    latein: 'Vultur gryphus',
    eigenschaften: ['Weite', 'Übergang', 'Würde'],
    natur:
        'Andenkondore segeln stundenlang, ohne mit den Flügeln zu schlagen. '
        'Sie werden oft älter als fünfzig Jahre.',
    naturUrl: 'https://de.wikipedia.org/wiki/Vultur_gryphus',
    sage:
        'In den Anden gehörte der Kondor zur Sonne und galt als Herr der '
        'oberen Welt.',
    sageTitel: 'Andean condor',
    sageUrl: 'https://en.wikipedia.org/wiki/Andean_condor',
    frage: 'Was trägt dich, ohne dass du dich anstrengst?',
  ),
  Krafttier(
    name: 'Krake',
    latein: 'Octopus vulgaris',
    eigenschaften: ['Einfallsreichtum', 'Anpassung', 'Neugier'],
    natur:
        'Kraken haben drei Herzen und blaues Blut. Sie lösen Rätsel, öffnen '
        'Gläser und ändern in einem Augenblick ihre Farbe.',
    naturUrl: 'https://de.wikipedia.org/wiki/Octopus_vulgaris',
    sage:
        'In Hawaii ist der Krake eine Gestalt des Gottes Kanaloa. Im Norden '
        'erzählten Seeleute von einem Kraken, so groß wie eine Insel.',
    sageTitel: 'Kanaloa',
    sageUrl: 'https://en.wikipedia.org/wiki/Kanaloa',
    frage: 'Welche ungewöhnliche Lösung hast du noch nicht versucht?',
  ),
  Krafttier(
    name: 'Kranich',
    latein: 'Grus grus',
    eigenschaften: ['Glück', 'langes Leben', 'Tanz'],
    natur:
        'Kraniche tanzen miteinander, springen und werfen Zweige in die '
        'Luft. Auf dem Zug fliegen sie in langen Keilen.',
    naturUrl: 'https://de.wikipedia.org/wiki/Grus_grus',
    sage:
        'In Japan heißt es, wer tausend Kraniche aus Papier faltet, hat '
        'einen Wunsch frei. In Schillers Ballade verraten Kraniche die '
        'Mörder des Ibykus.',
    sageTitel: 'Die Kraniche des Ibykus',
    sageUrl: 'https://de.wikipedia.org/wiki/Die_Kraniche_des_Ibykus',
    frage: 'Was würdest du gern feiern?',
  ),
  Krafttier(
    name: 'Krokodil',
    latein: 'Crocodylus niloticus',
    eigenschaften: ['Urkraft', 'Geduld', 'Schutz'],
    natur:
        'Nilkrokodile tragen ihre Jungen vorsichtig im Maul zum Wasser. Ihre '
        'Vorfahren lebten schon zur Zeit der Dinosaurier.',
    naturUrl: 'https://de.wikipedia.org/wiki/Crocodylus_niloticus',
    sage:
        'Der ägyptische Gott Sobek hat einen Krokodilkopf. In seinem Tempel '
        'in Kom Ombo fand man viele einbalsamierte Tiere.',
    sageTitel: 'Sobek',
    sageUrl: 'https://de.wikipedia.org/wiki/Sobek_(%C3%A4gyptische_Mythologie)',
    frage: 'Wo hilft dir ruhiges Abwarten?',
  ),
  Krafttier(
    name: 'Kröte',
    latein: 'Bufo bufo',
    eigenschaften: ['Fülle', 'Erdnähe', 'verborgener Wert'],
    natur:
        'Erdkröten wandern im Frühling zu dem Teich, in dem sie geschlüpft '
        'sind. Helfer tragen sie oft über die Straße.',
    naturUrl: 'https://de.wikipedia.org/wiki/Bufo_bufo',
    sage:
        'In China wohnt eine dreibeinige Kröte im Mond. Im Alpenraum brachte '
        'man Kröten aus Wachs oder Eisen in Wallfahrtskirchen.',
    sageTitel: 'Jin Chan',
    sageUrl: 'https://en.wikipedia.org/wiki/Jin_Chan',
    frage: 'Was ist wertvoll, obwohl es nicht schön aussieht?',
  ),
  Krafttier(
    name: 'Kuh',
    latein: 'Bos taurus',
    eigenschaften: ['Fürsorge', 'Ruhe', 'Nahrung'],
    natur:
        'Kühe bleiben gern bei vertrauten Tieren und werden unruhig, wenn '
        'man sie trennt. Wiederkäuen dauert viele Stunden am Tag.',
    naturUrl: 'https://de.wikipedia.org/wiki/Bos_taurus',
    sage:
        'In der Edda leckt die Kuh Audhumla den ersten Gott aus dem Eis. In '
        'Indien ist die Kuh vielen Hindus heilig.',
    sageTitel: 'Audhumbla',
    sageUrl: 'https://de.wikipedia.org/wiki/Audhumbla',
    frage: 'Was nährt dich?',
  ),
  Krafttier(
    name: 'Lachs',
    latein: 'Salmo salar',
    eigenschaften: ['Heimkehr', 'Ausdauer', 'Wissen'],
    natur:
        'Lachse schwimmen aus dem Meer zurück in den Bach ihrer Geburt. Sie '
        'finden ihn am Geruch.',
    naturUrl: 'https://de.wikipedia.org/wiki/Salmo_salar',
    sage:
        'In Irland isst der junge Finn vom Lachs der Weisheit und weiß '
        'danach alles. An der Nordwestküste Amerikas begrüßen viele Völker '
        'den ersten Lachs des Jahres mit einem Fest.',
    sageTitel: 'Salmon of Knowledge',
    sageUrl: 'https://en.wikipedia.org/wiki/Salmon_of_Knowledge',
    frage: 'Wohin zieht es dich zurück?',
  ),
  Krafttier(
    name: 'Libelle',
    latein: 'Anax imperator',
    eigenschaften: ['Klarheit', 'Wendigkeit', 'Reife'],
    natur:
        'Libellen leben jahrelang als Larven im Wasser und nur wenige Wochen '
        'in der Luft. Sie können in der Luft stehen und rückwärts fliegen.',
    naturUrl: 'https://de.wikipedia.org/wiki/Anax_imperator',
    sage:
        'Ein alter Name Japans lautet Akitsushima. Man kann ihn als Insel '
        'der Libellen lesen.',
    sageTitel: 'Names of Japan',
    sageUrl: 'https://en.wikipedia.org/wiki/Names_of_Japan',
    frage: 'Was ist lange gereift und darf sich jetzt zeigen?',
  ),
  Krafttier(
    name: 'Luchs',
    latein: 'Lynx lynx',
    eigenschaften: ['Geduld', 'scharfer Blick', 'Verschwiegenheit'],
    natur:
        'Luchse jagen allein und schleichen sich dicht an. In Deutschland '
        'leben heute wieder einige in Harz, Bayerischem Wald und Pfälzerwald.',
    naturUrl: 'https://de.wikipedia.org/wiki/Lynx_lynx',
    sage:
        'Der griechische Held Lynkeus hatte so scharfe Augen, dass er durch '
        'die Erde sehen konnte. Er bekam den Namen des Luchses.',
    sageTitel: 'Lynkeus',
    sageUrl: 'https://de.wikipedia.org/wiki/Lynkeus_(Sohn_des_Aphareus)',
    frage: 'Was übersehen die anderen, das du bemerkst?',
  ),
  Krafttier(
    name: 'Löwe',
    latein: 'Panthera leo',
    eigenschaften: ['Mut', 'Würde', 'Herz'],
    natur:
        'Löwen sind die einzigen Großkatzen, die in Rudeln leben. Sie ruhen '
        'bis zu zwanzig Stunden am Tag.',
    naturUrl: 'https://de.wikipedia.org/wiki/Panthera_leo',
    sage:
        'In Ägypten hat die Göttin Sachmet einen Löwenkopf. Herakles erlegte '
        'den Löwen von Nemea und trug danach sein Fell.',
    sageTitel: 'Sachmet',
    sageUrl: 'https://de.wikipedia.org/wiki/Sachmet',
    frage: 'Wofür lohnt es sich, mutig zu sein?',
  ),
  Krafttier(
    name: 'Marienkäfer',
    latein: 'Coccinella septempunctata',
    eigenschaften: ['Glück', 'Schutz', 'kleine Freude'],
    natur:
        'Ein Marienkäfer frisst am Tag bis zu fünfzig Blattläuse. Die Zahl '
        'der Punkte zeigt die Art an und nicht das Alter.',
    naturUrl: 'https://de.wikipedia.org/wiki/Coccinella_septempunctata',
    sage:
        'Sein Name kommt von der Jungfrau Maria. In Schweden heißt er Marias '
        'Schlüsselmagd.',
    sageTitel: 'Marienkäfer',
    sageUrl: 'https://de.wikipedia.org/wiki/Marienk%C3%A4fer',
    frage: 'Welches kleine Glück hattest du heute schon?',
  ),
  Krafttier(
    name: 'Maus',
    latein: 'Mus musculus',
    eigenschaften: ['Aufmerksamkeit', 'Bescheidenheit', 'Überleben'],
    natur:
        'Mäuse singen in Tönen, die für uns zu hoch sind. Mit ihren '
        'Tasthaaren finden sie auch im Dunkeln jeden Weg.',
    naturUrl: 'https://de.wikipedia.org/wiki/Mus_musculus',
    sage:
        'In einer Fabel des Äsop befreit eine Maus einen Löwen aus dem Netz, '
        'weil er sie zuvor verschont hat.',
    sageTitel: 'Der Löwe und die Maus',
    sageUrl: 'https://de.wikipedia.org/wiki/Der_L%C3%B6we_und_die_Maus',
    frage: 'Welche kleine Tat könnte heute viel bewirken?',
  ),
  Krafttier(
    name: 'Pfau',
    latein: 'Pavo cristatus',
    eigenschaften: ['Schönheit', 'Selbstachtung', 'Schutz'],
    natur:
        'Der Hahn wirft seine langen Schmuckfedern jedes Jahr nach der Balz '
        'ab. Das Blau ist keine Farbe, es entsteht durch feinste Strukturen '
        'im Licht.',
    naturUrl: 'https://de.wikipedia.org/wiki/Pavo_cristatus',
    sage:
        'Die Augen in den Federn stammen nach griechischer Sage vom '
        'hundertäugigen Riesen Argos. In Indien reitet der Kriegsgott Skanda '
        'auf einem Pfau.',
    sageTitel: 'Argus Panoptes',
    sageUrl: 'https://en.wikipedia.org/wiki/Argus_Panoptes',
    frage: 'Was darfst du ruhig zeigen?',
  ),
  Krafttier(
    name: 'Pferd',
    latein: 'Equus ferus caballus',
    eigenschaften: ['Freiheit', 'Kraft', 'Aufbruch'],
    natur:
        'Pferde schlafen meist im Stehen und nur kurz. In der Herde passt '
        'immer ein Tier auf.',
    naturUrl: 'https://de.wikipedia.org/wiki/Equus_ferus_caballus',
    sage:
        'Bei den Griechen trug das geflügelte Pferd Pegasus den Helden '
        'Bellerophon. Im keltischen Gallien verehrte man die Pferdegöttin '
        'Epona, später sogar in der römischen Reiterei.',
    sageTitel: 'Epona',
    sageUrl: 'https://de.wikipedia.org/wiki/Epona_(Mythologie)',
    frage: 'Wohin würdest du gern aufbrechen?',
  ),
  Krafttier(
    name: 'Rabe',
    latein: 'Corvus corax',
    eigenschaften: ['Wissen', 'Erinnerung', 'Witz'],
    natur:
        'Kolkraben planen voraus und verstecken Futter, wenn niemand '
        'zusieht. Sie können Stimmen und Geräusche nachahmen.',
    naturUrl: 'https://de.wikipedia.org/wiki/Corvus_corax',
    sage:
        'Bei den Haida und Tlingit holte der Rabe das Licht in die Welt. '
        'Odins Raben heißen Hugin und Munin.',
    sageTitel: 'Ravens in Native American mythology',
    sageUrl: 'https://en.wikipedia.org/wiki/Ravens_in_Native_American_mythology',
    frage: 'Was weißt du längst und hast es noch nicht gesagt?',
  ),
  Krafttier(
    name: 'Reh',
    latein: 'Capreolus capreolus',
    eigenschaften: ['Sanftheit', 'Vorsicht', 'Feingefühl'],
    natur:
        'Rehkitze liegen still im hohen Gras und riechen fast nach nichts. '
        'So findet der Fuchs sie schwer. Wer ein Kitz findet, soll es nicht '
        'anfassen.',
    naturUrl: 'https://de.wikipedia.org/wiki/Capreolus_capreolus',
    sage:
        'Im Märchen der Brüder Grimm trinkt ein Junge aus einer verzauberten '
        'Quelle und wird zum Reh. Seine Schwester bindet ihm ihr goldenes '
        'Strumpfband um und bleibt bei ihm.',
    sageTitel: 'Brüderchen und Schwesterchen',
    sageUrl: 'https://de.wikipedia.org/wiki/Br%C3%BCderchen_und_Schwesterchen',
    frage: 'Wo darfst du sanfter sein?',
  ),
  Krafttier(
    name: 'Reiher',
    latein: 'Ardea cinerea',
    eigenschaften: ['Geduld', 'Stille', 'Selbstständigkeit'],
    natur:
        'Graureiher stehen lange völlig still im flachen Wasser. Dann stoßen '
        'sie blitzschnell zu.',
    naturUrl: 'https://de.wikipedia.org/wiki/Ardea_cinerea',
    sage:
        'In Ägypten war ein Reiher das Zeichen für den Benu. Dieser Vogel '
        'saß bei der Schöpfung auf dem ersten Hügel.',
    sageTitel: 'Benu',
    sageUrl: 'https://de.wikipedia.org/wiki/Benu',
    frage: 'Worauf lohnt es sich zu warten?',
  ),
  Krafttier(
    name: 'Rentier',
    latein: 'Rangifer tarandus',
    eigenschaften: ['Ausdauer', 'Wanderung', 'Gemeinschaft'],
    natur:
        'Bei den Rentieren tragen auch die Weibchen ein Geweih. Ihre Augen '
        'wechseln im Winter die Farbe von Gold zu Blau.',
    naturUrl: 'https://de.wikipedia.org/wiki/Rangifer_tarandus',
    sage:
        'Für die Samen und die Nenzen ist das Rentier die Grundlage des '
        'Lebens. Auf alten Trommeln der Samen sind viele Rentiere gemalt.',
    sageTitel: 'Sámi drum',
    sageUrl: 'https://en.wikipedia.org/wiki/S%C3%A1mi_drum',
    frage: 'Mit wem bist du gemeinsam unterwegs?',
  ),
  Krafttier(
    name: 'Robbe',
    latein: 'Phoca vitulina',
    eigenschaften: ['Gefühl', 'Fantasie', 'Wechsel der Welten'],
    natur:
        'Seehunde ruhen gern auf Sandbänken und jagen tauchend nach Fischen. '
        'Junge Tiere können schon kurz nach der Geburt schwimmen.',
    naturUrl: 'https://de.wikipedia.org/wiki/Phoca_vitulina',
    sage:
        'In Geschichten aus Schottland und von den Färöern legen Robben ihr '
        'Fell ab und werden zu Menschen. Man nennt sie dort Selkies.',
    sageTitel: 'Selkie',
    sageUrl: 'https://de.wikipedia.org/wiki/Selkie',
    frage: 'In welcher Welt bist du ganz du selbst?',
  ),
  Krafttier(
    name: 'Rotkehlchen',
    latein: 'Erithacus rubecula',
    eigenschaften: ['Zuversicht', 'Nähe', 'Stimme'],
    natur:
        'Rotkehlchen singen auch im Winter, Männchen und Weibchen. Im Garten '
        'kommen sie oft ganz nah heran.',
    naturUrl: 'https://de.wikipedia.org/wiki/Erithacus_rubecula',
    sage:
        'Eine alte christliche Legende erzählt, dass es Jesus am Kreuz einen '
        'Dorn aus der Krone zog und seitdem die rote Brust trägt.',
    sageTitel: 'Rotkehlchen',
    sageUrl: 'https://de.wikipedia.org/wiki/Rotkehlchen',
    frage: 'Wem möchtest du heute etwas Freundliches sagen?',
  ),
  Krafttier(
    name: 'Salamander',
    latein: 'Salamandra salamandra',
    eigenschaften: ['Wandlung', 'Widerstand', 'Feuer'],
    natur:
        'Feuersalamander kommen bei Regen aus ihren Verstecken. Ihre gelbe '
        'Farbe warnt vor einem Gift in der Haut.',
    naturUrl: 'https://de.wikipedia.org/wiki/Salamandra_salamandra',
    sage:
        'Schon in der Antike glaubte man, dass er im Feuer leben kann. '
        'Paracelsus machte ihn zum Geist des Feuers.',
    sageTitel: 'Feuersalamander',
    sageUrl: 'https://de.wikipedia.org/wiki/Feuersalamander',
    frage: 'Was hast du überstanden, das dich stärker gemacht hat?',
  ),
  Krafttier(
    name: 'Schildkröte',
    latein: 'Aldabrachelys gigantea',
    eigenschaften: ['Ruhe', 'Beständigkeit', 'langes Leben'],
    natur:
        'Riesenschildkröten können weit über hundert Jahre alt werden. Ihr '
        'Panzer ist mit der Wirbelsäule verwachsen, sie können ihn nicht '
        'ablegen.',
    naturUrl: 'https://de.wikipedia.org/wiki/Aldabrachelys_gigantea',
    sage:
        'Bei den Irokesen und den Lenape ruht die Erde auf dem Rücken einer '
        'Schildkröte. In Indien stützte Vishnu als Schildkröte den Berg, mit '
        'dem das Milchmeer gequirlt wurde.',
    sageTitel: 'World Turtle',
    sageUrl: 'https://en.wikipedia.org/wiki/World_Turtle',
    frage: 'Wo tut dir Langsamkeit gut?',
  ),
  Krafttier(
    name: 'Schlange',
    latein: 'Natrix natrix',
    eigenschaften: ['Wandel', 'Heilung', 'Lebenskraft'],
    natur:
        'Ringelnattern sind ungiftig und schwimmen gut. Mehrmals im Jahr '
        'streifen sie ihre Haut in einem Stück ab.',
    naturUrl: 'https://de.wikipedia.org/wiki/Natrix_natrix',
    sage:
        'Um den Stab des griechischen Heilgottes Asklepios windet sich eine '
        'Schlange. Bei vielen Völkern Australiens formte die '
        'Regenbogenschlange Flüsse und Täler.',
    sageTitel: 'Äskulapstab',
    sageUrl: 'https://de.wikipedia.org/wiki/%C3%84skulapstab',
    frage: 'Welche alte Haut wird dir zu eng?',
  ),
  Krafttier(
    name: 'Schmetterling',
    latein: 'Papilio machaon',
    eigenschaften: ['Verwandlung', 'Leichtigkeit', 'Seele'],
    natur:
        'In der Puppe löst sich der Körper der Raupe zu großen Teilen auf '
        'und baut sich neu. Der Schwalbenschwanz schmeckt mit den Füßen.',
    naturUrl: 'https://de.wikipedia.org/wiki/Papilio_machaon',
    sage:
        'Das griechische Wort Psyche bedeutet Seele und auch Schmetterling. '
        'Der chinesische Denker Zhuangzi träumte, er sei einer, und wusste '
        'danach nicht, wer wen träumt.',
    sageTitel: 'Zhuangzi',
    sageUrl: 'https://de.wikipedia.org/wiki/Zhuangzi',
    frage: 'Was möchte sich in dir verwandeln?',
  ),
  Krafttier(
    name: 'Schwalbe',
    latein: 'Hirundo rustica',
    eigenschaften: ['Frühling', 'Glück', 'Heimkehr'],
    natur:
        'Rauchschwalben überwintern in Afrika und finden jedes Jahr zu ihrem '
        'Stall zurück. Sie schlafen und fressen unterwegs kaum.',
    naturUrl: 'https://de.wikipedia.org/wiki/Hirundo_rustica',
    sage:
        'Auf der Insel Rhodos zogen Kinder schon in der Antike im Frühling '
        'mit einem Schwalbenlied von Haus zu Haus.',
    sageTitel: 'Swallow song of Rhodes',
    sageUrl: 'https://en.wikipedia.org/wiki/Swallow_song_of_Rhodes',
    frage: 'Was fängt gerade neu an?',
  ),
  Krafttier(
    name: 'Schwan',
    latein: 'Cygnus olor',
    eigenschaften: ['Anmut', 'Reinheit', 'Verwandlung'],
    natur:
        'Höckerschwäne gehören zu den schwersten Vögeln, die fliegen können. '
        'Paare bleiben oft viele Jahre zusammen.',
    naturUrl: 'https://de.wikipedia.org/wiki/Cygnus_olor',
    sage:
        'Zeus kam als Schwan zu Leda. In der Edda fliegen Walküren mit '
        'Schwanenkleidern.',
    sageTitel: 'Leda',
    sageUrl: 'https://de.wikipedia.org/wiki/Leda_(Mythologie)',
    frage: 'Was an dir ist schöner, als du glaubst?',
  ),
  Krafttier(
    name: 'Skorpion',
    latein: 'Scorpiones',
    eigenschaften: ['Schutz', 'Grenze', 'Tiefe'],
    natur:
        'Skorpione leuchten unter ultraviolettem Licht grün. Die Mutter '
        'trägt ihre Jungen auf dem Rücken.',
    naturUrl: 'https://de.wikipedia.org/wiki/Scorpiones',
    sage:
        'Die ägyptische Göttin Serket trägt einen Skorpion auf dem Kopf und '
        'schützt vor seinem Stich. Am Himmel jagt der Skorpion den Jäger '
        'Orion.',
    sageTitel: 'Selket',
    sageUrl: 'https://de.wikipedia.org/wiki/Selket',
    frage: 'Wo darfst du dich schützen, ohne anzugreifen?',
  ),
  Krafttier(
    name: 'Specht',
    latein: 'Dendrocopos major',
    eigenschaften: ['Ausdauer', 'Rhythmus', 'Heilung des Waldes'],
    natur:
        'Buntspechte trommeln zehn bis fünfzehn Schläge in weniger als zwei '
        'Sekunden. Ihre alten Höhlen benutzen später Meisen, Siebenschläfer '
        'und Fledermäuse.',
    naturUrl: 'https://de.wikipedia.org/wiki/Dendrocopos_major',
    sage:
        'Der Specht war der heilige Vogel des römischen Gottes Mars. Er soll '
        'Romulus und Remus gefüttert haben.',
    sageTitel: 'Romulus und Remus',
    sageUrl: 'https://de.wikipedia.org/wiki/Romulus_und_Remus',
    frage: 'An welcher Stelle lohnt es sich, dranzubleiben?',
  ),
  Krafttier(
    name: 'Spinne',
    latein: 'Araneus diadematus',
    eigenschaften: ['Geduld', 'Schöpfung', 'Verbindung'],
    natur:
        'Gartenkreuzspinnen bauen ihr Netz oft jede Nacht neu und fressen '
        'das alte vorher auf. Ihr Faden ist fester als ein gleich dicker '
        'Stahldraht.',
    naturUrl: 'https://de.wikipedia.org/wiki/Araneus_diadematus',
    sage:
        'Bei den Navajo lehrte die Spinnenfrau das Weben. In Ghana erzählt '
        'man von Anansi, der sich alle Geschichten der Welt verdiente.',
    sageTitel: 'Anansi',
    sageUrl: 'https://de.wikipedia.org/wiki/Anansi',
    frage: 'Welcher Faden in deinem Leben braucht Geduld?',
  ),
  Krafttier(
    name: 'Storch',
    latein: 'Ciconia ciconia',
    eigenschaften: ['Heimkehr', 'Familie', 'Vertrauen'],
    natur:
        'Weißstörche ziehen bis ins südliche Afrika und kehren oft zum '
        'selben Nest zurück. Sie haben kaum Stimme und klappern mit dem '
        'Schnabel.',
    naturUrl: 'https://de.wikipedia.org/wiki/Ciconia_ciconia',
    sage:
        'Schon die Griechen hielten Störche für ein Vorbild, weil junge '
        'Tiere angeblich ihre alten Eltern versorgen.',
    sageTitel: 'Weißstorch',
    sageUrl: 'https://de.wikipedia.org/wiki/Wei%C3%9Fstorch',
    frage: 'Wohin kehrst du immer wieder gern zurück?',
  ),
  Krafttier(
    name: 'Taube',
    latein: 'Streptopelia turtur',
    eigenschaften: ['Frieden', 'Liebe', 'Verbindung'],
    natur:
        'Turteltauben gurren leise und ziehen im Winter nach Afrika. In '
        'Deutschland sind sie selten geworden.',
    naturUrl: 'https://de.wikipedia.org/wiki/Streptopelia_turtur',
    sage:
        'In der Bibel bringt eine Taube Noah den Ölzweig. Vor ihren Wagen '
        'spannt Aphrodite bei manchen Dichtern Tauben.',
    sageTitel: 'Friedenstaube',
    sageUrl: 'https://de.wikipedia.org/wiki/Friedenstaube',
    frage: 'Mit wem möchtest du Frieden schließen?',
  ),
  Krafttier(
    name: 'Tiger',
    latein: 'Panthera tigris',
    eigenschaften: ['Stärke', 'Alleinsein', 'Entschlossenheit'],
    natur:
        'Jeder Tiger hat ein eigenes Streifenmuster, so wie wir einen '
        'Fingerabdruck haben. Anders als viele Katzen schwimmt er gern.',
    naturUrl: 'https://de.wikipedia.org/wiki/Panthera_tigris',
    sage:
        'In China ist der Weiße Tiger der Wächter des Westens. Die indische '
        'Göttin Durga reitet auf einem Tiger oder einem Löwen.',
    sageTitel: 'Weißer Tiger',
    sageUrl:
        ''
        'https://de.wikipedia.org/wiki/Wei%C3%9Fer_Tiger_(chinesische_Sternenkonstellation)',
    frage: 'Wann tut dir Alleinsein gut?',
  ),
  Krafttier(
    name: 'Wal',
    latein: 'Megaptera novaeangliae',
    eigenschaften: ['Tiefe', 'Gesang', 'Weite'],
    natur:
        'Buckelwale singen stundenlang, und ihre Lieder verändern sich mit '
        'den Jahren. Sie ziehen jedes Jahr tausende Kilometer weit.',
    naturUrl: 'https://de.wikipedia.org/wiki/Megaptera_novaeangliae',
    sage:
        'Bei den Maori kam der Ahne Paikea auf dem Rücken eines Wals nach '
        'Neuseeland. In der Bibel verschluckt ein großer Fisch den Propheten '
        'Jona.',
    sageTitel: 'Paikea',
    sageUrl: 'https://en.wikipedia.org/wiki/Paikea',
    frage: 'Welches Lied trägst du in dir?',
  ),
  Krafttier(
    name: 'Waschbär',
    latein: 'Procyon lotor',
    eigenschaften: ['Neugier', 'Geschick', 'Verkleidung'],
    natur:
        'Waschbären fühlen mit den Vorderpfoten fast so genau wie wir mit '
        'den Fingern. In Deutschland leben sie, seit man 1934 einige am '
        'Edersee aussetzte.',
    naturUrl: 'https://de.wikipedia.org/wiki/Procyon_lotor',
    sage:
        'Sein englischer Name stammt aus der Sprache der Powhatan und '
        'bedeutet etwa: der mit den Händen reibt.',
    sageTitel: 'Raccoon',
    sageUrl: 'https://en.wikipedia.org/wiki/Raccoon',
    frage: 'Was möchtest du einfach einmal ausprobieren?',
  ),
  Krafttier(
    name: 'Wiedehopf',
    latein: 'Upupa epops',
    eigenschaften: ['Suche', 'Weisheit', 'Botschaft'],
    natur:
        'Wiedehopfe stochern mit ihrem langen Schnabel nach Grillen. Werden '
        'sie unruhig, stellen sie ihre Federhaube auf.',
    naturUrl: 'https://de.wikipedia.org/wiki/Upupa_epops',
    sage:
        'Im Koran bringt der Wiedehopf König Salomo Nachricht von der '
        'Königin von Saba. Beim persischen Dichter Attar führt er die Vögel '
        'zum König Simurgh.',
    sageTitel: 'Wiedehopf',
    sageUrl: 'https://de.wikipedia.org/wiki/Wiedehopf',
    frage: 'Wonach suchst du wirklich?',
  ),
  Krafttier(
    name: 'Wildschwein',
    latein: 'Sus scrofa',
    eigenschaften: ['Mut', 'Schutz der Familie', 'Erdkraft'],
    natur:
        'Wildschweine wühlen den Boden auf und finden Würmer, Eicheln und '
        'Wurzeln. Eine Rotte wird von einer erfahrenen Bache geführt.',
    naturUrl: 'https://de.wikipedia.org/wiki/Sus_scrofa',
    sage:
        'Der goldene Eber Gullinborsti zieht den Wagen des Gottes Freyr. In '
        'Indien hob Vishnu als Eber die Erde aus dem Meer.',
    sageTitel: 'Gullinborsti',
    sageUrl: 'https://de.wikipedia.org/wiki/Gullinborsti',
    frage: 'Für wen würdest du dich einsetzen?',
  ),
  Krafttier(
    name: 'Wolf',
    latein: 'Canis lupus',
    eigenschaften: ['Treue', 'Instinkt', 'Freiheit'],
    natur:
        'Wölfe leben in Familien aus Eltern und ihren Jungen. Sie laufen in '
        'einer Nacht oft mehr als zwanzig Kilometer. Den Menschen meiden sie '
        'meist.',
    naturUrl: 'https://de.wikipedia.org/wiki/Canis_lupus',
    sage:
        'In Rom erzählte man, dass eine Wölfin Romulus und Remus säugte. '
        'Viele Turkvölker führen ihre Herkunft auf eine Wölfin zurück.',
    sageTitel: 'Kapitolinische Wölfin',
    sageUrl: 'https://de.wikipedia.org/wiki/Kapitolinische_W%C3%B6lfin',
    frage: 'Wer gehört zu deinem Rudel?',
  ),
];
