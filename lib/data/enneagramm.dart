// Enneagram: 36 own statements, nine types, wings and the line of growth.

class EnneagrammTyp {
  const EnneagrammTyp({
    required this.name,
    required this.kern,
    required this.staerke,
    required this.falle,
    required this.schritt,
    required this.frage,
    required this.wachstum,
    required this.aussagen,
  });

  final String name;
  final String kern;
  final String staerke;
  final String falle;

  /// One small thing for today.
  final String schritt;
  final String frage;

  /// Type (1 to 9) whose strength helps this one to grow.
  final int wachstum;

  /// Four statements for the questionnaire.
  final List<String> aussagen;
}

/// Type 1 first.
const enneagrammTypen = <EnneagrammTyp>[
  EnneagrammTyp(
    name: 'Gewissenhaft',
    kern: 'Du willst, dass Dinge richtig sind. Du siehst sofort, was besser '
        'sein könnte, auch bei dir selbst.',
    staerke: 'Du bist ehrlich, zuverlässig und arbeitest sorgfältig.',
    falle: 'Deine innere Stimme ist oft streng. Dann wird aus Sorgfalt Ärger.',
    schritt: 'Lass heute eine Sache absichtlich gut genug sein.',
    frage: 'Was wäre heute leichter, wenn es nicht perfekt sein müsste?',
    wachstum: 7,
    aussagen: [
      'Fehler fallen mir sofort auf, auch kleine.',
      'Ich räume erst auf, bevor ich mich ausruhen kann.',
      'Wenn jemand gegen Regeln verstößt, ärgert mich das lange.',
      'Ich verlange von mir mehr als von anderen.',
    ],
  ),
  EnneagrammTyp(
    name: 'Hilfsbereit',
    kern: 'Du spürst, was andere brauchen, und bist gern für sie da.',
    staerke: 'Du bist warm, großzügig und baust schnell Nähe auf.',
    falle: 'Du vergisst dich selbst und bist enttäuscht, wenn niemand '
        'zurückgibt.',
    schritt: 'Bitte heute jemanden um etwas, ohne dich zu entschuldigen.',
    frage: 'Was brauchst du selbst, und wem hast du es noch nicht gesagt?',
    wachstum: 4,
    aussagen: [
      'Ich merke oft vor den anderen, was sie brauchen.',
      'Um etwas für mich zu bitten, fällt mir schwer.',
      'Es tut mir weh, wenn meine Hilfe nicht gesehen wird.',
      'Ich sage Ja, obwohl ich eigentlich keine Zeit habe.',
    ],
  ),
  EnneagrammTyp(
    name: 'Zielstrebig',
    kern: 'Du willst etwas schaffen und zeigst gern, was du kannst.',
    staerke: 'Du steckst andere mit deiner Tatkraft an und bleibst dran.',
    falle: 'Du verwechselst leicht, was du leistest, mit dem, was du bist.',
    schritt: 'Mach heute eine halbe Stunde lang etwas, das niemand sieht und '
        'nichts bringt.',
    frage: 'Wer bist du an einem Tag, an dem du nichts geleistet hast?',
    wachstum: 6,
    aussagen: [
      'Ich habe fast immer ein Ziel vor Augen.',
      'Ich passe mich an, damit ich gut ankomme.',
      'Nichts zu tun macht mich schnell unruhig.',
      'Ein Erfolg zählt für mich erst, wenn ihn jemand bemerkt.',
    ],
  ),
  EnneagrammTyp(
    name: 'Tief und eigen',
    kern: 'Du fühlst stark und suchst das Echte. Gewöhnliches genügt dir '
        'selten.',
    staerke: 'Du hast Sinn für Schönheit und kannst auch Schweres aushalten.',
    falle: 'Du schaust auf das, was fehlt, und fühlst dich dadurch allein.',
    schritt: 'Schreib heute drei Dinge auf, die schon da sind.',
    frage: 'Was in deinem Leben ist schon so, wie du es dir gewünscht hast?',
    wachstum: 1,
    aussagen: [
      'Ich fühle mich oft anders als die Menschen um mich herum.',
      'Traurige Musik tut mir manchmal gut.',
      'Ich sehne mich häufig nach etwas, das gerade nicht da ist.',
      'Oberflächliche Gespräche erschöpfen mich.',
    ],
  ),
  EnneagrammTyp(
    name: 'Beobachtend',
    kern: 'Du willst verstehen, wie etwas funktioniert, und brauchst dafür '
        'Ruhe.',
    staerke: 'Du denkst klar, weißt viel und bleibst sachlich.',
    falle: 'Du ziehst dich zurück und schaust zu, statt mitzumachen.',
    schritt: 'Erzähl heute jemandem, was du fühlst, und nicht nur, was du '
        'denkst.',
    frage: 'Wo schaust du zu, obwohl du gern dabei wärst?',
    wachstum: 8,
    aussagen: [
      'Nach einem Treffen mit vielen Leuten brauche ich Zeit für mich.',
      'Ich lese mich lange ein, bevor ich etwas anfange.',
      'Über Gefühle spreche ich lieber später als sofort.',
      'Ich teile meine Zeit und Kraft sehr genau ein.',
    ],
  ),
  EnneagrammTyp(
    name: 'Treu und wachsam',
    kern: 'Du denkst an das, was schiefgehen kann, und passt auf die anderen '
        'auf.',
    staerke: 'Du bist verlässlich, mutig für andere und gut vorbereitet.',
    falle: 'Du zweifelst lange und traust deinem eigenen Urteil zu wenig.',
    schritt: 'Triff heute eine kleine Entscheidung, ohne jemanden zu fragen.',
    frage: 'Welche deiner Sorgen ist zuletzt nicht eingetroffen?',
    wachstum: 9,
    aussagen: [
      'Ich überlege mir vorher, was alles passieren könnte.',
      'Bevor ich jemandem vertraue, prüfe ich ihn eine Weile.',
      'Ich halte zu meinen Leuten, auch wenn es schwierig wird.',
      'Wichtige Entscheidungen bespreche ich mit mehreren Menschen.',
    ],
  ),
  EnneagrammTyp(
    name: 'Voller Ideen',
    kern: 'Du siehst überall Möglichkeiten und freust dich auf das Nächste.',
    staerke: 'Du bist fröhlich, neugierig und bringst Schwung mit.',
    falle: 'Du läufst vor Schwerem weg und machst zu viel zugleich.',
    schritt: 'Bring heute eine angefangene Sache zu Ende.',
    frage: 'Welchem Gefühl gehst du gerade aus dem Weg?',
    wachstum: 5,
    aussagen: [
      'Ich plane schon das Nächste, während das Erste noch läuft.',
      'Wenn es schwer wird, suche ich mir schnell etwas Schönes.',
      'Ich halte mir gern mehrere Möglichkeiten offen.',
      'Langeweile ist für mich kaum auszuhalten.',
    ],
  ),
  EnneagrammTyp(
    name: 'Stark und direkt',
    kern: 'Du nimmst die Dinge in die Hand und sagst, was du denkst.',
    staerke: 'Du schützt Schwächere und gibst nicht auf.',
    falle: 'Du zeigst ungern, dass dich etwas verletzt, und wirst laut.',
    schritt: 'Sag heute jemandem, was dir nahegeht.',
    frage: 'Bei wem darfst du auch einmal schwach sein?',
    wachstum: 2,
    aussagen: [
      'Ich sage direkt, was ich denke, auch wenn es unbequem ist.',
      'Ungerechtigkeit macht mich wütend, und ich greife ein.',
      'Ich bestimme lieber selbst, als dass andere über mich bestimmen.',
      'Dass mich etwas verletzt hat, zeige ich kaum jemandem.',
    ],
  ),
  EnneagrammTyp(
    name: 'Friedliebend',
    kern: 'Du magst es, wenn alle gut miteinander auskommen, und verstehst '
        'jede Seite.',
    staerke: 'Du bist geduldig, ausgleichend und bringst Ruhe in einen Raum.',
    falle: 'Du schiebst auf, was dir wichtig ist, um Streit zu vermeiden.',
    schritt: 'Sag heute einmal zuerst, was du möchtest.',
    frage: 'Was willst du eigentlich, wenn niemand sonst im Raum ist?',
    wachstum: 3,
    aussagen: [
      'Ich gebe lieber nach, als mich zu streiten.',
      'Bei einem Streit verstehe ich meistens beide Seiten.',
      'Was mir selbst wichtig ist, schiebe ich oft auf.',
      'Auf die Frage, was ich will, weiß ich oft keine Antwort.',
    ],
  ),
];

/// The answers from 0 (passt nicht) to 3 (passt genau).
const enneagrammAntworten = ['Passt nicht', 'Ein wenig', 'Oft', 'Genau so'];

/// Order on screen: every type once, then the next round.
String enneagrammAussage(int i) => enneagrammTypen[i % 9].aussagen[i ~/ 9];
