// Meanings of everyday signs, each with the tradition that gave it. Taken
// from the pages named here, nothing added.

import '../akten/akten_modell.dart';

/// Kinds of signs somebody can note.
enum ZeichenArt {
  zahl('Zahl'),
  tier('Tier'),
  feder('Feder'),
  lied('Lied'),
  begegnung('Begegnung'),
  traum('Traum'),
  fund('Fund'),
  himmel('Himmel'),
  anderes('Anderes');

  const ZeichenArt(this.titel);

  /// Shown to the user.
  final String titel;
}

class ZeichenDeutung {
  const ZeichenDeutung(
      this.name, this.art, this.woher, this.text, this.frage, this.seite,
      {this.deutsch = false});

  final String name;
  final ZeichenArt art;

  /// Tradition that says so.
  final String woher;
  final String text;

  /// A question to think about.
  final String frage;

  /// Title of the Wikipedia article.
  final String seite;
  final bool deutsch;

  AktenQuelle get quelle => AktenQuelle(
      'Wikipedia: ${seite.replaceAll('_', ' ')}',
      'https://${deutsch ? 'de' : 'en'}.wikipedia.org/wiki/$seite');
}

const zeichenLexikon = [
  // Numbers
  ZeichenDeutung(
      '11:11',
      ZeichenArt.zahl,
      'Neuere Numerologie',
      'In der heutigen Numerologie steht 11:11 für Synchronizität und die Nähe '
          'einer geistigen Welt. Alt ist diese Deutung nicht. Kritiker sagen: '
          'Wir schauen ständig auf die Uhr und merken uns nur diese Minute.',
      'Woran hast du genau in diesem Moment gedacht?',
      '11:11_(numerology)'),
  ZeichenDeutung(
      '111, 222, 444 und andere',
      ZeichenArt.zahl,
      'Engelzahlen, seit 2004',
      'Die Engelzahlen beschrieben Doreen Virtue und Lynnette Brown 2004 in einem '
          'Buch. Virtue hat sich später öffentlich davon losgesagt. Viele '
          'nutzen die Zahlen trotzdem weiter als kleinen Weckruf.',
      'Was würdest du gern von jemandem hören, der es gut mit dir meint?',
      'Angel_numbers'),
  ZeichenDeutung(
      'Schnapszahl',
      ZeichenArt.zahl,
      'Deutscher Brauch',
      'Gleiche Ziffern in einer Reihe heißen bei uns Schnapszahl. Sie gelten als '
          'etwas Besonderes und geben gern Anlass für ein Glas auf den Zufall.',
      'Mit wem möchtest du diesen Moment teilen?',
      'Schnapszahl',
      deutsch: true),
  ZeichenDeutung(
      '7',
      ZeichenArt.zahl,
      'Westliche Kultur',
      'Sieben gilt im Westen oft als Glückszahl. Die sieben Wandelsterne des '
          'Altertums gaben der Woche ihre sieben Tage.',
      'Was geht gerade zu Ende, was beginnt neu?',
      '7'),
  ZeichenDeutung(
      '8 und 888',
      ZeichenArt.zahl,
      'China',
      'Acht klingt im Chinesischen ähnlich wie das Wort für Wohlstand. Dreimal '
          'die Acht verstärkt das Glück. In der christlichen Zahlendeutung '
          'steht 888 für Jesus.',
      'Was bedeutet Fülle für dich, außer Geld?',
      '888_(number)'),
  ZeichenDeutung(
      '4',
      ZeichenArt.zahl,
      'Ostasien',
      'In China klingt die Vier fast wie das Wort für Tod. Deshalb wird sie in '
          'Ostasien vielerorts gemieden, zum Beispiel bei Stockwerken.',
      'Welche Angst hast du übernommen, ohne sie zu prüfen?',
      'Tetraphobia'),
  ZeichenDeutung(
      '13',
      ZeichenArt.zahl,
      'Europa',
      'Dreizehn gilt vielen als Unglückszahl. Oft wird das mit dem letzten '
          'Abendmahl erklärt, bei dem Judas der Dreizehnte war, oder mit Loki '
          'an der Tafel der Götter.',
      'Was wäre, wenn heute alles gut geht?',
      'Triskaidekaphobia'),
  ZeichenDeutung(
      '666',
      ZeichenArt.zahl,
      'Offenbarung des Johannes',
      'Im 13. Kapitel der Offenbarung ist 666 die Zahl des Tieres. Viele '
          'Forscher lesen darin einen verschlüsselten Namen aus jener Zeit.',
      'Was macht dir Angst, nur weil andere davor warnen?',
      '666_(number)'),

  // Animals
  ZeichenDeutung(
      'Elster',
      ZeichenArt.tier,
      'England und Ostasien',
      'In England zählt man Elstern: Eine bringt Kummer, zwei bringen Freude. In '
          'China und Korea ist die Elster dagegen eine Glücksbotin.',
      'Welche Nachricht erwartest du?',
      'Magpie'),
  ZeichenDeutung(
      'Rabe',
      ZeichenArt.tier,
      'Nordische Sage',
      'Hugin und Munin, Gedanke und Erinnerung, fliegen über die Welt und '
          'berichten Odin. In Teilen Europas galt der Rabe später als dunkles '
          'Vorzeichen.',
      'Was weißt du schon, willst es aber nicht hören?',
      'Common_raven'),
  ZeichenDeutung(
      'Eule',
      ZeichenArt.tier,
      'Je nach Land verschieden',
      'Bei den Kikuyu in Kenia kündigte die Eule den Tod an, in Japan gilt sie als '
          'Glückstier. In Indien trägt sie die Göttin Lakshmi.',
      'Was siehst du im Dunkeln klarer als am Tag?',
      'Owl'),
  ZeichenDeutung(
      'Steinkauz',
      ZeichenArt.tier,
      'Antikes Griechenland',
      'Der kleine Kauz war der Vogel der Athene und stand für Weisheit. Er war '
          'auf den Münzen Athens zu sehen.',
      'Wen könntest du um Rat fragen?',
      'Steinkauz',
      deutsch: true),
  ZeichenDeutung(
      'Kranich',
      ZeichenArt.tier,
      'Viele Kulturen',
      'Mit seinem Tanz ist der Kranich seit alter Zeit ein besonderer Vogel, von '
          'Indien über Griechenland bis Japan und Nordamerika.',
      'Wann hast du zuletzt aus Freude getanzt?',
      'Crane_(bird)'),
  ZeichenDeutung(
      'Schwalbe',
      ZeichenArt.tier,
      'Seefahrt',
      'Für Seeleute war die Schwalbe ein gutes Zeichen. Sie lebt an Land. Wer sie '
          'sah, wusste, dass die Küste nah ist.',
      'Welchem Ziel bist du näher, als du denkst?',
      'Swallow'),
  ZeichenDeutung(
      'Taube',
      ZeichenArt.tier,
      'Judentum und Christentum',
      'Die Taube brachte Noah den Ölzweig. Im Christentum steht sie für den '
          'Heiligen Geist, heute weltweit für den Frieden.',
      'Mit wem möchtest du Frieden schließen?',
      'Doves_as_symbols'),
  ZeichenDeutung(
      'Storch',
      ZeichenArt.tier,
      'Deutscher Volksglaube',
      'Der Storch bringt die Kinder, sagte man. Wer sich eines wünschte, legte ihm '
          'Süßes auf die Fensterbank. Ein Nest auf dem Dach sollte das Haus '
          'schützen.',
      'Was möchte in deinem Leben ankommen?',
      'White_stork'),
  ZeichenDeutung(
      'Eisvogel',
      ZeichenArt.tier,
      'Griechische Sage',
      'Alkyone wurde nach dem Tod ihres Mannes in einen Eisvogel verwandelt. An '
          'den Tagen, an denen sie brütet, ruht das Meer.',
      'Wo darf es bei dir gerade still werden?',
      'Kingfisher'),
  ZeichenDeutung(
      'Pfau',
      ZeichenArt.tier,
      'Griechische Antike',
      'Der Pfau gehörte zu Hera. Man glaubte, sein Fleisch verwese nicht. So wurde '
          'er ein Zeichen der Unsterblichkeit.',
      'Was an dir versteckst du, obwohl es schön ist?',
      'Peafowl'),
  ZeichenDeutung(
      'Kolibri',
      ZeichenArt.tier,
      'Azteken',
      'Die Azteken trugen Kolibris als Talisman. Sie standen für Kraft, Tatendrang '
          'und Mut.',
      'Wofür brennst du gerade?',
      'Hummingbird'),
  ZeichenDeutung(
      'Schmetterling',
      ZeichenArt.tier,
      'Japan und Mittelamerika',
      'In Japan kann ein Schmetterling die Seele eines Menschen sein. Fliegt er '
          'ins Zimmer, kommt jemand zu Besuch, den du liebst. In Mittelamerika '
          'sah man in ihm gefallene Krieger.',
      'An wen hast du sofort gedacht?',
      'Butterfly'),
  ZeichenDeutung(
      'Libelle',
      ZeichenArt.tier,
      'Japan und Navajo',
      'In Japan steht die Libelle für Mut, Stärke und Glück, bei den Navajo für '
          'reines Wasser. In Europa war sie vielen unheimlich.',
      'Was darf wieder klar werden?',
      'Dragonfly'),
  ZeichenDeutung(
      'Marienkäfer',
      ZeichenArt.tier,
      'Europa',
      'Der Käfer trägt den Namen Marias und gilt als Glücksbringer. In der '
          'Provence hieß es: Landet er auf einem Mann, heiratet er bald.',
      'Worüber freust du dich heute im Kleinen?',
      'Marienkäfer',
      deutsch: true),
  ZeichenDeutung(
      'Spinne',
      ZeichenArt.tier,
      'Westafrika und Karibik',
      'Spinnen stehen in manchen Kulturen für Geduld. In Westafrika erzählt man '
          'sich von Anansi, dem listigen Spinnenwesen.',
      'Woran webst du schon lange?',
      'Spider'),
  ZeichenDeutung(
      'Biene',
      ZeichenArt.tier,
      'Europäischer Brauch',
      'Früher sagte man den Bienen, wenn in der Familie jemand geboren wurde oder '
          'starb. Sonst, hieß es, werden sie unglücklich.',
      'Wem hast du etwas Wichtiges noch nicht gesagt?',
      'Bee_(mythology)'),
  ZeichenDeutung(
      'Grille',
      ZeichenArt.tier,
      'China und Deutschland',
      'Eine Grille im Haus bringt Glück, glaubte man bei uns wie in China. In '
          'Brasilien kündigt ihr Zirpen manchmal Regen oder Geld an.',
      'Was macht dein Zuhause zu deinem Zuhause?',
      'Cricket_(insect)'),
  ZeichenDeutung(
      'Skarabäus',
      ZeichenArt.tier,
      'Altes Ägypten',
      'Der Käfer gehörte zu Chepri, der Sonne am Morgen. Er stand für das Werden '
          'und den neuen Tag.',
      'Womit darfst du morgen neu anfangen?',
      'Scarab_(artifact)'),
  ZeichenDeutung(
      'Schwarze Katze',
      ZeichenArt.tier,
      'Je nach Land verschieden',
      'In Großbritannien und Japan bringt sie Glück. In Deutschland kommt es auf '
          'die Richtung an: Von links nach rechts ist es ein gutes Zeichen.',
      'Welches Vorurteil könntest du heute ablegen?',
      'Black_cat'),
  ZeichenDeutung(
      'Reh oder Hirsch',
      ZeichenArt.tier,
      'Keltische Sagen',
      'Der Hirsch verbindet mit der Anderswelt. Wer ihm folgt, gerät in den alten '
          'Geschichten oft an einen Ort, den er nicht gesucht hat.',
      'Wohin zieht es dich, ohne dass du weißt, warum?',
      'Deer_in_mythology'),
  ZeichenDeutung(
      'Hase',
      ZeichenArt.tier,
      'Mondsagen und Wales',
      'Viele Völker verbinden den Hasen mit dem Mond. In Wales beschützt ihn die '
          'heilige Melangell.',
      'Wovor läufst du davon, und musst du das noch?',
      'Hare'),
  ZeichenDeutung(
      'Fuchs',
      ZeichenArt.tier,
      'China, Japan, Korea',
      'In Ostasien erzählt man von Fuchsgeistern: klug, mächtig und zu Streichen '
          'aufgelegt. Oft nehmen sie menschliche Gestalt an.',
      'Wo hilft dir heute Klugheit mehr als Kraft?',
      'Fox_spirit'),
  ZeichenDeutung(
      'Wolf',
      ZeichenArt.tier,
      'Rom und Norden',
      'Eine Wölfin nährte Romulus und Remus. Im Norden fürchtete man den '
          'Fenriswolf. Bei den Tschetschenen steht er für Freiheit.',
      'Wer gehört zu deinem Rudel?',
      'Wolves_in_folklore,_religion_and_mythology'),
  ZeichenDeutung(
      'Schlange',
      ZeichenArt.tier,
      'Alter Orient',
      'Weil sie ihre Haut abstreift, galt die Schlange als Zeichen der '
          'Erneuerung. Auch Weisheit und Schutz schrieb man ihr zu.',
      'Welche alte Haut passt nicht mehr?',
      'Snake_worship'),
  ZeichenDeutung(
      'Weißes Pferd',
      ZeichenArt.tier,
      'Viele Mythen',
      'Weiße Pferde ziehen den Sonnenwagen oder tragen Helden und Heilige. Fast '
          'überall sind sie etwas Besonderes.',
      'Was würdest du tun, wenn du dich trautest?',
      'White_horse_(mythology)'),

  // Feathers, finds, sky
  ZeichenDeutung(
      'Feder',
      ZeichenArt.feder,
      'Altes Ägypten und Nordamerika',
      'In Ägypten wog man das Herz der Toten gegen die Feder der Maat, der '
          'Wahrheit. Adlerfedern sind vielen Völkern Nordamerikas heilig.',
      'Was macht dir das Herz schwer, was macht es leicht?',
      'Feather'),
  ZeichenDeutung(
      'Weiße Feder',
      ZeichenArt.feder,
      'Bild der Maat',
      'Heute sagen viele, eine weiße Feder komme von einem Engel. Eine alte Quelle '
          'dafür haben wir nicht gefunden. Sehr alt ist die Feder der Maat: Sie '
          'steht für Wahrheit und Gleichgewicht.',
      'Wer war dir in diesem Moment nah?',
      'Maat'),
  ZeichenDeutung(
      'Vierblättriges Kleeblatt',
      ZeichenArt.fund,
      'Europa',
      'Seit Jahrhunderten gilt es als Glücksbringer. Die meisten Kleepflanzen '
          'haben drei Blätter, vier sind selten.',
      'Was ist in deinem Leben selten und kostbar?',
      'Four-leaf_clover'),
  ZeichenDeutung(
      'Münze',
      ZeichenArt.fund,
      'England und USA',
      'Wer einen Penny findet und aufhebt, hat den ganzen Tag Glück, sagt ein '
          'englischer Reim.',
      'Was hast du heute geschenkt bekommen?',
      'Penny'),
  ZeichenDeutung(
      'Hufeisen',
      ZeichenArt.fund,
      'Europäischer Volksglaube',
      'Eisen sollte böse Geister abwehren. Ein gefundenes Hufeisen zählt mehr als '
          'ein gekauftes. Ob die Öffnung nach oben oder unten gehört, darüber '
          'streitet man bis heute.',
      'Was gibt dir Schutz?',
      'Hufeisen',
      deutsch: true),
  ZeichenDeutung(
      'Rosmarin',
      ZeichenArt.fund,
      'Europa',
      'Rosmarin steht für das Erinnern. Man legte ihn Toten ins Grab, und Ophelia '
          'verschenkt ihn in Shakespeares Hamlet.',
      'An wen möchtest du heute denken?',
      'Rosemary'),
  ZeichenDeutung(
      'Regenbogen',
      ZeichenArt.himmel,
      'Bibel und alte Sagen',
      'In der Bibel ist er das Zeichen des Bundes mit Noah. Im Norden führt die '
          'Brücke Bifröst zu den Göttern, in Griechenland eilt Iris darüber.',
      'Womit möchtest du dich versöhnen?',
      'Rainbows_in_mythology'),
  ZeichenDeutung(
      'Sternschnuppe',
      ZeichenArt.himmel,
      'Volksglaube vieler Länder',
      'Wer eine sieht, hat einen Wunsch frei. Du darfst ihn nur niemandem '
          'verraten.',
      'Was war dein erster Wunsch, bevor du überlegt hast?',
      'Sternschnuppe',
      deutsch: true),

  // Meetings, songs, dreams, body
  ZeichenDeutung(
      'Der Mensch, an den du gerade dachtest',
      ZeichenArt.begegnung,
      'C. G. Jung',
      'Jung nannte es Synchronizität: Ein inneres Bild und ein Ereignis draußen '
          'treffen zusammen, ohne dass eines das andere verursacht, und du '
          'spürst einen Sinn darin.',
      'Was verbindet euch gerade?',
      'Synchronicity'),
  ZeichenDeutung(
      'Der rote Faden',
      ZeichenArt.begegnung,
      'China und Japan',
      'Der Alte unter dem Mond knüpft schon bei der Geburt einen roten Faden '
          'zwischen Menschen, die zusammengehören. In China bindet er ihn um '
          'die Knöchel, in Japan um die Finger.',
      'Wer kommt immer wieder in dein Leben zurück?',
      'Red_thread_of_fate'),
  ZeichenDeutung(
      'Schornsteinfeger',
      ZeichenArt.begegnung,
      'Weit verbreitet',
      'Wer ihn berührt, hat Glück. Er schützte die Häuser früher vor Feuer, daher '
          'kommt wohl sein guter Ruf.',
      'Was in dir möchte einmal durchgefegt werden?',
      'Schornsteinfeger',
      deutsch: true),
  ZeichenDeutung(
      'Ein Satz im Vorbeigehen',
      ZeichenArt.begegnung,
      'Griechische Antike',
      'Zufällig gehörte Worte galten den Griechen als Vorzeichen. Dieses Deuten '
          'hieß Kledonomantie.',
      'Warum hast du genau diesen Satz gehört?',
      'Cledonism'),
  ZeichenDeutung(
      'Das Lied im richtigen Moment',
      ZeichenArt.lied,
      'Griechische Antike und Psychologie',
      'Schon die Griechen hörten in zufälligen Worten eine Botschaft. Die '
          'Psychologie erklärt es auch anders: Was uns beschäftigt, fällt uns '
          'überall auf.',
      'Welche Zeile ist hängen geblieben?',
      'Frequency_illusion'),
  ZeichenDeutung(
      'Die aufgeschlagene Buchseite',
      ZeichenArt.fund,
      'Alter Brauch',
      'Man stellt eine Frage, schlägt ein Buch auf und liest, worauf der Finger '
          'zeigt. Früher nahm man dafür die Bibel oder Vergil.',
      'Was sagt dir der Satz, bevor du ihn erklärst?',
      'Bibliomancy'),
  ZeichenDeutung(
      'Traum, der wahr wurde',
      ZeichenArt.traum,
      'Bibel und Antike',
      'Josef deutete die Träume des Pharaos, Jakob sah die Himmelsleiter. Im '
          'Tempel des Asklepios schlief man, um im Traum Heilung zu finden.',
      'Was hat der Traum dir gezeigt, das du schon ahntest?',
      'Oneiromancy'),
  ZeichenDeutung(
      'Déjà-vu',
      ZeichenArt.anderes,
      'Psychologie',
      'Etwa zwei von drei Menschen kennen das Gefühl, etwas schon erlebt zu haben. '
          'Forscher sehen darin das Gedächtnis bei der Arbeit. Das Wort ist '
          'französisch und heißt: schon gesehen.',
      'Was war in diesem Moment besonders vertraut?',
      'Déjà_vu'),
  ZeichenDeutung(
      'Niesen',
      ZeichenArt.anderes,
      'Griechenland und Ostasien',
      'Den Griechen galt ein Niesen im rechten Moment als Zustimmung der Götter. '
          'In Ostasien sagt man: Jemand spricht über dich.',
      'Wozu möchtest du heute Ja sagen?',
      'Sneeze'),
];

/// Best entry for what somebody typed, or null. "ein Schwarm Elstern" finds
/// "Elster"; short words must match as a whole.
ZeichenDeutung? deutungZu(String was, {ZeichenArt? art}) {
  final t = was.trim().toLowerCase();
  if (t.isEmpty) return null;
  bool passt(ZeichenDeutung d) => art == null || d.art == art;
  for (final d in zeichenLexikon) {
    if (d.name.toLowerCase() == t) return d;
  }
  if (zahlDeutung(t) case final z? when art == null || art == ZeichenArt.zahl) {
    return z;
  }
  ZeichenDeutung? best;
  for (final d in zeichenLexikon) {
    final n = d.name.toLowerCase();
    if (d.art == ZeichenArt.zahl || !passt(d) || !t.contains(n)) continue;
    if (best == null || n.length > best.name.length) best = d;
  }
  return best;
}

/// Entry for a number or time like "4", "22:22" or "333".
ZeichenDeutung? zahlDeutung(String was) {
  final z = was.replaceAll(RegExp('[^0-9]'), '');
  if (z.isEmpty || was.contains(RegExp('[a-zäöüß]'))) return null;
  ZeichenDeutung mit(String name) =>
      zeichenLexikon.firstWhere((d) => d.name == name);
  if (z == '1111') return mit('11:11');
  if (z == '666') return mit('666');
  if (z == '8' || z == '888') return mit('8 und 888');
  if (z == '7' || z == '4' || z == '13') return mit(z);
  if (z.length >= 2 && z.split('').toSet().length == 1) {
    return mit(z.length == 3 ? '111, 222, 444 und andere' : 'Schnapszahl');
  }
  return null;
}
