// Texts of the signs from other parts of the world: China, the Maya, the
// tree circle, India, Nine Star Ki and Feng Shui. No text here frightens.

/// What a sign says about a person and one small thing to do today.
class ZeichenText {
  const ZeichenText(this.sinn, this.heute);
  final String sinn;
  final String heute;
}

/// Ratte to Schwein, same order as tierzeichen.
const tierTexte = [
  ZeichenText(
      'Du siehst schnell, wo etwas zu holen ist, und findest auch im '
          'Durcheinander einen Weg.',
      'Schreib eine Idee auf, die dir heute nebenbei kommt, bevor sie weg '
          'ist.'),
  ZeichenText(
      'Auf dich ist Verlass. Du gehst ruhig Schritt für Schritt und bleibst '
          'dran, wenn andere längst aufhören.',
      'Mach heute eine angefangene Sache fertig und freu dich bewusst '
          'darüber.'),
  ZeichenText(
      'Du gehst mutig voran und stellst dich gern vor andere, wenn es eng '
          'wird.',
      'Sag heute einmal laut, was du für richtig hältst.'),
  ZeichenText(
      'Du hast ein feines Gespür und schaffst Orte, an denen sich andere '
          'wohlfühlen.',
      'Mach dir heute einen Platz schön und setz dich zehn Minuten hin.'),
  ZeichenText(
      'Du denkst groß und steckst andere mit deiner Begeisterung an.',
      'Erzähl heute einem Menschen von einem Plan, der dir viel bedeutet.'),
  ZeichenText(
      'Du beobachtest genau, denkst nach und triffst dann oft den Kern.',
      'Vertrau heute einmal deinem ersten Gefühl und prüf abends, ob es '
          'stimmte.'),
  ZeichenText(
      'Du brauchst Bewegung und Freiheit. Mit dir kommt Schwung in einen '
          'Raum.',
      'Geh heute eine Runde raus, ohne Ziel und ohne Handy in der Hand.'),
  ZeichenText(
      'Du bist sanft und hast Sinn für Schönes. Andere fühlen sich bei dir '
          'nicht bewertet.',
      'Tu heute etwas mit den Händen: kochen, malen, pflanzen oder nähen.'),
  ZeichenText(
      'Du lernst schnell, bringst andere gern zum Lachen und findest '
          'Lösungen, an die keiner dachte.',
      'Lös heute ein kleines Problem auf einem ganz neuen Weg.'),
  ZeichenText(
      'Du bist ehrlich und genau und stehst zu dem, was du sagst.',
      'Lob heute jemanden für eine Sache, die sonst keiner bemerkt.'),
  ZeichenText(
      'Du bist treu und merkst schnell, wenn etwas ungerecht ist.',
      'Melde dich heute bei einem Menschen, der lange nichts von dir gehört '
          'hat.'),
  ZeichenText(
      'Du gönnst dir und anderen etwas Gutes und glaubst an das Gute im '
          'Menschen.',
      'Iss heute etwas, das du magst, langsam und ohne etwas nebenbei.'),
];

/// What each of the five elements adds.
const elementTexte = {
  'Holz': 'Holz steht für Wachsen: Du willst dich entwickeln und Neues '
      'anfangen.',
  'Feuer': 'Feuer steht für Wärme: Du zeigst, was dich begeistert.',
  'Erde': 'Erde steht für Halt: Du gibst anderen Ruhe und denkst praktisch.',
  'Metall': 'Metall steht für Klarheit: Du sagst, was zählt, und lässt das '
      'Übrige weg.',
  'Wasser': 'Wasser steht für Tiefe: Du fühlst viel und findest einen Weg um '
      'Hindernisse herum.',
};

/// Imix to Ahau, same order as mayaTage: image, meaning, step.
class MayaText {
  const MayaText(this.bild, this.sinn, this.heute);
  final String bild;
  final String sinn;
  final String heute;
}

const mayaTexte = [
  MayaText('Krokodil und Urmeer', 'Du nährst, was gerade erst entsteht.',
      'Kümmere dich heute um etwas, das noch ganz klein ist.'),
  MayaText('Wind und Atem', 'Du bringst Worte und frische Luft in eine Sache.',
      'Atme zehnmal ruhig aus, bevor du heute etwas Wichtiges sagst.'),
  MayaText('Nacht und Haus', 'Du gehst nach innen und findest dort Ruhe.',
      'Mach heute Abend eine Stunde früher das Licht aus.'),
  MayaText('Mais und Samen', 'Du trägst viele Möglichkeiten in dir.',
      'Wähl eine Möglichkeit aus und tu heute den ersten Schritt.'),
  MayaText('Schlange', 'Du spürst mit dem Körper, was gut für dich ist.',
      'Streck dich heute dreimal und achte darauf, wo es spannt.'),
  MayaText(
      'Wandel',
      'Du kannst Altes gehen lassen, damit Platz für Neues wird.',
      'Gib heute ein Ding weg, das du nicht mehr brauchst.'),
  MayaText('Hirsch und Hand', 'Du packst an und stehst fest auf der Erde.',
      'Mach heute etwas mit deinen Händen fertig.'),
  MayaText('Stern und Hase', 'Du siehst das Schöne und bringst Freude mit.',
      'Schau heute Abend einmal bewusst in den Himmel.'),
  MayaText('Wasser und Gabe', 'Du fühlst mit und gibst gern etwas zurück.',
      'Bedank dich heute bei jemandem, ohne etwas zu erwarten.'),
  MayaText('Hund', 'Du bist treu und begleitest andere auf ihrem Weg.',
      'Geh heute mit jemandem ein Stück, wirklich oder am Telefon.'),
  MayaText('Affe und Faden', 'Du verbindest Dinge spielerisch miteinander.',
      'Mach heute etwas nur, weil es Spaß macht.'),
  MayaText('Weg und Gras', 'Du gehst deinen Weg auch dann, wenn er lang ist.',
      'Geh heute einen Weg zu Fuß, den du sonst fährst.'),
  MayaText('Maisrohr und Stab', 'Du gibst anderen Halt und stehst gerade.',
      'Richte dich heute bewusst auf, wenn du durch eine Tür gehst.'),
  MayaText('Jaguar', 'Du hast stille Kraft und vertraust deinem Gespür.',
      'Setz dich heute fünf Minuten ins Dunkle und hör nur zu.'),
  MayaText('Adler', 'Du siehst das Ganze von oben.',
      'Schau dir heute ein Problem an, als wäre es das eines Freundes.'),
  MayaText('Eule und Wachs', 'Du lernst aus dem, was war, und verzeihst.',
      'Schreib heute auf, was du aus einem Fehler gelernt hast.'),
  MayaText('Erde', 'Du bringst Dinge in Bewegung und denkst weiter.',
      'Stell heute ein Möbelstück oder eine Gewohnheit um.'),
  MayaText('Feuerstein und Spiegel', 'Du siehst klar und sagst die Wahrheit.',
      'Sag heute etwas Ehrliches auf freundliche Art.'),
  MayaText('Regen', 'Du wäschst Altes weg und gibst neue Kraft.',
      'Räum heute eine Schublade ganz leer und fang neu an.'),
  MayaText('Sonne', 'Du wärmst andere und bringst etwas zum Abschluss.',
      'Geh heute in die Sonne oder ans Fenster und genieß das Licht.'),
];

/// One tree with its days. A range runs from (month * 100 + day) to the same
/// kind of number, both included; it may cross the turn of the year.
class BaumZeichen {
  const BaumZeichen(this.name, this.tage, this.sinn, this.heute,
      {this.anderswo = ''});
  final String name;
  final List<List<int>> tage;
  final String sinn;
  final String heute;

  /// Name of the same days in other lists.
  final String anderswo;
}

const baumkreis = [
  BaumZeichen(
    'Apfelbaum',
    [
      [1223, 101],
      [625, 704],
    ],
    'Du bist herzlich und freust dich an einfachen Dingen.',
    'Iss heute einen Apfel ganz langsam.',
  ),
  BaumZeichen(
    'Tanne',
    [
      [102, 111],
      [705, 714],
    ],
    'Du hast Geschmack und brauchst ab und zu Abstand.',
    'Nimm dir heute eine halbe Stunde nur für dich.',
  ),
  BaumZeichen(
    'Ulme',
    [
      [112, 124],
      [715, 725],
    ],
    'Du bist großzügig und packst gern mit an.',
    'Hilf heute jemandem bei einer Kleinigkeit.',
  ),
  BaumZeichen(
    'Zypresse',
    [
      [125, 203],
      [726, 803],
    ],
    'Du bist treu und kommst mit wenig gut zurecht.',
    'Lass heute eine Sache weg, die du nicht brauchst.',
  ),
  BaumZeichen(
    'Pappel',
    [
      [204, 208],
      [501, 514],
      [804, 813],
    ],
    'Du bist feinfühlig und denkst viel nach.',
    'Schreib heute einen Gedanken auf, statt ihn weiter zu drehen.',
  ),
  BaumZeichen(
    'Zürgelbaum',
    [
      [209, 218],
      [814, 823],
    ],
    'Du bist zuversichtlich und passt dich gut an.',
    'Probier heute etwas Ungewohntes.',
    anderswo: 'Zeder',
  ),
  BaumZeichen(
    'Kiefer',
    [
      [219, 229],
      [824, 902],
    ],
    'Du bist tatkräftig und machst es dir und anderen gern gemütlich.',
    'Lade heute jemanden auf einen Tee ein.',
  ),
  BaumZeichen(
    'Weide',
    [
      [301, 310],
      [903, 912],
    ],
    'Du bist träumerisch und biegsam und richtest dich immer wieder auf.',
    'Hör heute ein Lied, das dich berührt.',
  ),
  BaumZeichen(
    'Linde',
    [
      [311, 320],
      [913, 922],
    ],
    'Du suchst Frieden und hörst gut zu.',
    'Frag heute jemanden, wie es ihm wirklich geht.',
  ),
  BaumZeichen(
    'Eiche',
    [
      [321, 321],
    ],
    'Du bist standhaft und mutig.',
    'Bleib heute bei einer Entscheidung, die du schon getroffen hast.',
  ),
  BaumZeichen(
    'Haselnuss',
    [
      [322, 331],
      [924, 1003],
    ],
    'Du bist verständnisvoll und merkst, was andere brauchen.',
    'Überrasch heute jemanden mit etwas Kleinem.',
  ),
  BaumZeichen(
    'Eberesche',
    [
      [401, 410],
      [1004, 1013],
    ],
    'Du bringst Farbe und gute Laune mit.',
    'Zieh heute etwas an, das dich froh macht.',
  ),
  BaumZeichen(
    'Ahorn',
    [
      [411, 420],
      [1014, 1023],
    ],
    'Du bist eigenständig und neugierig.',
    'Lern heute eine Sache, die du noch nicht wusstest.',
  ),
  BaumZeichen(
    'Walnussbaum',
    [
      [421, 430],
      [1024, 1111],
    ],
    'Du hast viel Leidenschaft und ganz eigene Ideen.',
    'Sag heute ja zu einer Idee, die andere seltsam finden.',
  ),
  BaumZeichen(
    'Kastanie',
    [
      [515, 524],
      [1112, 1121],
    ],
    'Du bist gerecht und ehrlich.',
    'Sprich heute freundlich an, was dich stört.',
  ),
  BaumZeichen(
    'Esche',
    [
      [525, 603],
      [1122, 1201],
    ],
    'Du bist lebhaft und gehst deinen eigenen Weg.',
    'Entscheide heute eine Sache ohne Rat.',
  ),
  BaumZeichen(
    'Hainbuche',
    [
      [604, 613],
      [1202, 1211],
    ],
    'Du magst klare Formen und bist verlässlich.',
    'Bring heute eine kleine Ecke in Ordnung.',
  ),
  BaumZeichen(
    'Erle',
    [
      [614, 623],
      [1212, 1221],
    ],
    'Du bist eigenwillig und warm und hängst an deinen Menschen.',
    'Sag heute einem Menschen, dass du ihn gern hast.',
    anderswo: 'Feigenbaum',
  ),
  BaumZeichen(
    'Birke',
    [
      [624, 624],
    ],
    'Du bist freundlich, leicht und bescheiden.',
    'Öffne heute das Fenster und atme zehnmal tief durch.',
  ),
  BaumZeichen(
    'Eibe',
    [
      [923, 923],
    ],
    'Du bist ausgeglichen und denkst in langen Zeiten.',
    'Plan heute etwas, das erst in einem Jahr fertig sein muss.',
    anderswo: 'Ölbaum',
  ),
  BaumZeichen(
    'Buche',
    [
      [1222, 1222],
    ],
    'Du hast Sinn für Form und planst gern gut.',
    'Schreib heute drei Dinge auf, die dir diese Woche wichtig sind.',
  ),
];

BaumZeichen baumFuer(DateTime birth) {
  final day = birth.month * 100 + birth.day;
  return baumkreis.firstWhere((b) => b.tage.any((t) => t[0] <= t[1]
      ? day >= t[0] && day <= t[1]
      : day >= t[0] || day <= t[1]));
}

class NakshatraText {
  const NakshatraText(this.name, this.bild, this.sinn);
  final String name;
  final String bild;
  final String sinn;
}

/// Ashwini to Revati.
const nakshatraTexte = [
  NakshatraText('Ashwini', 'ein Pferdekopf',
      'Du fängst schnell an und hilfst gern sofort.'),
  NakshatraText(
      'Bharani', 'der Schoß', 'Du trägst viel und bringst Neues zur Welt.'),
  NakshatraText('Krittika', 'Klinge und Flamme',
      'Du trennst klar, was wichtig ist und was nicht.'),
  NakshatraText(
      'Rohini', 'ein Wagen', 'Du lässt wachsen und liebst das Schöne.'),
  NakshatraText('Mrigashira', 'ein Hirschkopf',
      'Du suchst und fragst und bist gern unterwegs.'),
  NakshatraText('Ardra', 'ein Tropfen',
      'Du fühlst stark und wirst nach jedem Regen klarer.'),
  NakshatraText('Punarvasu', 'ein Köcher',
      'Du findest immer wieder zurück und fängst neu an.'),
  NakshatraText(
      'Pushya', 'eine Blüte', 'Du nährst andere und gibst ihnen Halt.'),
  NakshatraText('Ashlesha', 'eine Schlange',
      'Du spürst, was zwischen den Zeilen steht.'),
  NakshatraText('Magha', 'ein Thron',
      'Du ehrst, woher du kommst, und trägst Verantwortung.'),
  NakshatraText('Purva Phalguni', 'eine Hängematte',
      'Du genießt und bringst andere zum Entspannen.'),
  NakshatraText(
      'Uttara Phalguni', 'ein Bett', 'Du bist verlässlich für deine Freunde.'),
  NakshatraText('Hasta', 'eine Hand',
      'Du bist geschickt und findest einen praktischen Weg.'),
  NakshatraText('Chitra', 'eine Perle',
      'Du gestaltest gern und siehst, was glänzen kann.'),
  NakshatraText('Svati', 'ein Trieb im Wind',
      'Du brauchst Freiheit und bleibst biegsam.'),
  NakshatraText('Vishakha', 'ein Torbogen',
      'Du hast ein Ziel und gehst durch viele Türen dorthin.'),
  NakshatraText('Anuradha', 'ein Lotos',
      'Du schließt Freundschaften, die lange halten.'),
  NakshatraText('Jyeshtha', 'ein Ohrring',
      'Du schützt andere und gibst deine Erfahrung weiter.'),
  NakshatraText('Mula', 'ein Bündel Wurzeln',
      'Du gehst den Dingen auf den Grund.'),
  NakshatraText('Purva Ashadha', 'ein Fächer',
      'Du gibst nicht schnell auf und steckst andere an.'),
  NakshatraText('Uttara Ashadha', 'ein Stoßzahn',
      'Du hältst durch und bleibst dabei anständig.'),
  NakshatraText(
      'Shravana', 'ein Ohr', 'Du hörst gut zu und lernst durch Hören.'),
  NakshatraText('Dhanishta', 'eine Trommel',
      'Du findest schnell einen gemeinsamen Takt mit anderen.'),
  NakshatraText('Shatabhisha', 'ein leerer Kreis',
      'Du denkst eigenständig und brauchst Raum für dich.'),
  NakshatraText('Purva Bhadrapada', 'zwei Gesichter',
      'Du kennst zwei Seiten an dir und brennst für deine Überzeugungen.'),
  NakshatraText('Uttara Bhadrapada', 'Zwillinge',
      'Du bist ruhig und tief und überlegst, bevor du sprichst.'),
  NakshatraText('Revati', 'ein Fisch',
      'Du begleitest andere sanft und sorgst dafür, dass alle ankommen.'),
];

/// By the name in dashaHerrscher.
const phasenTexte = {
  'Ketu': ZeichenText(
      'In dieser Zeit wird vieles einfacher. Du schaust nach innen und '
          'brauchst weniger Dinge um dich.',
      'Lass heute eine Verpflichtung aus, die nur Gewohnheit ist.'),
  'Venus': ZeichenText(
      'In dieser Zeit geht es um Liebe, Schönes und ein gutes Miteinander.',
      'Verabrede dich heute mit einem Menschen, der dir guttut.'),
  'Sonne': ZeichenText(
      'In dieser Zeit geht es um dich: zeigen, was du kannst, und dafür '
          'einstehen.',
      'Sag heute deutlich, was du selbst gemacht hast.'),
  'Mond': ZeichenText(
      'In dieser Zeit zählen Gefühl, Zuhause und vertraute Menschen.',
      'Schreib heute auf, wie es dir wirklich geht.'),
  'Mars': ZeichenText(
      'In dieser Zeit hast du Antrieb und willst etwas schaffen.',
      'Pack heute zuerst die Aufgabe an, die am schwersten aussieht.'),
  'Rahu': ZeichenText(
      'In dieser Zeit zieht dich Neues an. Du probierst aus, was du noch '
          'nicht kennst.',
      'Frag dich heute bei einem Wunsch: Will ich das, oder wollen es '
          'andere?'),
  'Jupiter': ZeichenText(
      'In dieser Zeit wächst du: durch Lernen, Reisen und gute Lehrer.',
      'Lies oder hör heute zehn Minuten etwas, das dich weiterbringt.'),
  'Saturn': ZeichenText(
      'In dieser Zeit baust du etwas auf, das lange hält. Geduld lohnt sich '
          'jetzt besonders.',
      'Mach heute einen kleinen Schritt an einer Sache, die Jahre dauern '
          'darf.'),
  'Merkur': ZeichenText(
      'In dieser Zeit geht es um Denken, Reden, Schreiben und Kontakte.',
      'Schreib heute die Nachricht, die du schon lange schreiben willst.'),
};

/// Numbers 1 to 9 of Nine Star Ki.
const sternNamen = [
  'Wasser',
  'Erde',
  'Holz, der Donner',
  'Holz, der Wind',
  'Erde, die Mitte',
  'Metall, der Himmel',
  'Metall, der See',
  'Erde, der Berg',
  'Feuer',
];

const sternTexte = [
  ZeichenText('Du gehst tief und findest leise deinen Weg.',
      'Trink heute ein Glas Wasser in Ruhe und schau dabei aus dem Fenster.'),
  ZeichenText('Du sorgst für andere und hältst Dinge am Laufen.',
      'Nimm heute auch einmal Hilfe an.'),
  ZeichenText('Du bist spontan und fängst gern an.',
      'Beginne heute etwas, ohne es vorher fertig zu planen.'),
  ZeichenText('Du bist beweglich und vermittelst zwischen Menschen.',
      'Bring heute zwei Menschen zusammen, die sich mögen könnten.'),
  ZeichenText('Du stehst gern in der Mitte und hältst viel aus.',
      'Gib heute eine Aufgabe ab.'),
  ZeichenText('Du denkst klar und übernimmst gern Verantwortung.',
      'Triff heute eine Entscheidung und lass sie stehen.'),
  ZeichenText('Du bringst Freude und ein Lächeln mit.',
      'Lach heute mit jemandem, ohne auf die Uhr zu sehen.'),
  ZeichenText('Du bist ruhig und ausdauernd und denkst erst nach.',
      'Setz dich heute fünf Minuten still hin.'),
  ZeichenText('Du strahlst und siehst schnell, worum es geht.',
      'Zeig heute jemandem, was dich begeistert.'),
];

/// What the four supporting directions are good for, same order as
/// kuaRichtungen.
class RichtungText {
  const RichtungText(this.name, this.wofuer);
  final String name;
  final String wofuer;
}

const richtungTexte = [
  RichtungText('Sheng Qi', 'Arbeiten, Lernen und neue Pläne'),
  RichtungText('Tian Yi', 'Erholen und Kraft sammeln'),
  RichtungText('Yan Nian', 'Gespräche und Nähe'),
  RichtungText('Fu Wei', 'Ruhe und Meditation'),
];
