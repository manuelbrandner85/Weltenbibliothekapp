// Texts of the guided meditations. The recordings in assets/audio/guided
// (<key>_<step>.mp3) speak exactly these sentences.

class GuidedStep {
  const GuidedStep(this.title, this.text);
  final String title;
  final String text;
}

class GuidedSession {
  const GuidedSession({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.stepSeconds,
    required this.steps,
  });

  final String key;
  final String title;
  final String subtitle;
  final int stepSeconds;
  final List<GuidedStep> steps;

  int get minutes => (steps.length * stepSeconds / 60).round();

  String recording(int step) =>
      'assets/audio/guided/${key}_${(step + 1).toString().padLeft(2, '0')}.mp3';
}

const List<GuidedSession> guidedMeditations = [
  GuidedSession(
    key: 'atem',
    title: 'Atem beobachten',
    subtitle: 'Ankommen und dem Atem folgen',
    stepSeconds: 60,
    steps: [
      GuidedStep(
        'Ankommen',
        'Setz dich aufrecht hin. Schließe sanft die Augen. Und bring deine Aufmerksamkeit zu deinem natürlichen Atem.',
      ),
      GuidedStep(
        'Beobachten',
        'Beobachte einfach, ohne zu steuern. Wo spürst du den Atem am deutlichsten? An der Nase, in der Brust, oder im Bauch?',
      ),
      GuidedStep(
        'Gedanken ziehen lassen',
        'Wenn Gedanken auftauchen, dann sieh sie wie Wolken am Himmel. Und kehre sanft zum Atem zurück.',
      ),
      GuidedStep(
        'Innere Worte',
        'Beim Einatmen sagst du innerlich: Ich atme ein. Beim Ausatmen: Ich atme aus.',
      ),
      GuidedStep(
        'Länger ausatmen',
        'Lass das Ausatmen jetzt etwas länger werden, ganz ohne Druck. Mit jedem Ausatmen darf dein Körper ruhiger werden.',
      ),
      GuidedStep(
        'Nur der Atem',
        'Lass nun auch die Worte los. Es gibt nur noch den Atem selbst.',
      ),
      GuidedStep(
        'Zurückkommen',
        'Komm langsam zurück. Bewege Finger und Zehen. Und öffne die Augen, wenn du so weit bist.',
      ),
    ],
  ),
  GuidedSession(
    key: 'herz',
    title: 'Herzensgüte',
    subtitle: 'Gute Wünsche für dich und andere',
    stepSeconds: 80,
    steps: [
      GuidedStep(
        'Für dich',
        'Leg eine Hand auf dein Herz, und spüre die Wärme. Sag innerlich: Möge ich glücklich sein. Möge ich gesund sein. Möge ich in Frieden sein.',
      ),
      GuidedStep(
        'Für einen lieben Menschen',
        'Denk nun an einen Menschen, den du liebst. Schick ihm dieselben Wünsche: Mögest du glücklich sein. Mögest du gesund sein. Mögest du in Frieden sein.',
      ),
      GuidedStep(
        'Für einen fremden Menschen',
        'Wähle jetzt jemanden, den du nur flüchtig kennst. Auch für diesen Menschen: Mögest du glücklich sein. Mögest du gesund sein. Mögest du in Frieden sein.',
      ),
      GuidedStep(
        'Für einen schwierigen Menschen',
        'Nun jemand, mit dem es gerade schwierig ist. Wenn es dir schwerfällt, dann atme etwas tiefer. Versuch es trotzdem: Mögest auch du glücklich sein.',
      ),
      GuidedStep(
        'Für alle',
        'Weite den Wunsch auf alle Wesen aus. Möge alles, was atmet, glücklich sein. Möge jeder Mensch sicher sein.',
      ),
      GuidedStep(
        'Ruhen',
        'Komm zurück zu dir. Spüre dein Herz. Und ruhe einen Moment darin.',
      ),
    ],
  ),
  GuidedSession(
    key: 'berg',
    title: 'Der Berg',
    subtitle: 'Stabil bleiben, was auch kommt',
    stepSeconds: 70,
    steps: [
      GuidedStep(
        'Sitzen wie ein Berg',
        'Setz dich aufrecht hin. Stell dir vor, du bist ein Berg. Groß, alt und ruhig.',
      ),
      GuidedStep(
        'Das Fundament',
        'Deine Basis ist breit, und tief mit der Erde verbunden. Nichts bringt sie ins Wanken.',
      ),
      GuidedStep(
        'Das Wetter',
        'An deinen Hängen wechseln die Jahreszeiten. Wolken ziehen vorbei, manchmal auch ein Sturm. Der Berg bleibt.',
      ),
      GuidedStep(
        'Du bist der Berg',
        'Auch in dir ziehen Stimmungen und Gedanken vorüber, wie das Wetter. Du bist nicht das Wetter. Du bist der Berg.',
      ),
      GuidedStep(
        'Mitnehmen',
        'Spüre wieder, wie du hier sitzt. Und nimm diese Ruhe mit in deinen Tag.',
      ),
    ],
  ),
  GuidedSession(
    key: 'vergebung',
    title: 'Vergebung',
    subtitle: 'Eine alte Last ablegen',
    stepSeconds: 80,
    steps: [
      GuidedStep(
        'Ein Mensch',
        'Atme tief ein, und wieder aus. Denk an einen Menschen, dem du gerade nicht offen begegnen kannst.',
      ),
      GuidedStep(
        'Der Körper',
        'Erinnere dich an die Situation, nur so weit, wie es dir guttut. Spüre deinen Körper. Wo wird er eng?',
      ),
      GuidedStep(
        'Anerkennen',
        'Sag innerlich: Ich erkenne den Schmerz an. Ich achte, was ich gefühlt habe.',
      ),
      GuidedStep(
        'Loslassen',
        'Und nun: Das Festhalten kostet mich Kraft. Ich darf diese Last ablegen. Nicht für den anderen. Für mich.',
      ),
      GuidedStep(
        'Frieden',
        'Sag innerlich: Ich vergebe, weil ich Frieden verdiene. So viel, wie heute möglich ist.',
      ),
      GuidedStep(
        'Der Faden',
        'Atme aus, was sich lösen möchte. Stell dir vor, wie sich ein Faden zwischen euch ganz sanft löst.',
      ),
      GuidedStep(
        'Zurückkommen',
        'Komm langsam zurück. Bewege dich ein wenig, und trink einen Schluck Wasser. Für heute ist es genug.',
      ),
    ],
  ),
  GuidedSession(
    key: 'dank',
    title: 'Dankbarkeit',
    subtitle: 'Sehen, was schon da ist',
    stepSeconds: 60,
    steps: [
      GuidedStep(
        'Herzschlag',
        'Leg eine Hand auf dein Herz. Und spüre, wie es schlägt.',
      ),
      GuidedStep(
        'Drei Dinge',
        'Nenne innerlich drei Dinge, für die du heute dankbar bist. Sie dürfen ganz klein sein. Spüre, was dabei in dir geschieht.',
      ),
      GuidedStep(
        'Ein Mensch',
        'Erinnere dich an einen Menschen, der dich in letzter Zeit berührt hat. Schick ihm in Gedanken deinen Dank.',
      ),
      GuidedStep(
        'Dein Körper',
        'Spüre Dankbarkeit für deinen eigenen Körper. Für jeden Atemzug, und jede Bewegung, die er heute geschafft hat.',
      ),
      GuidedStep(
        'Weitergeben',
        'Lass die Dankbarkeit mit dem Ausatmen in den Raum fließen. Und komm langsam wieder an.',
      ),
    ],
  ),
];

const GuidedSession guidedBodyScan = GuidedSession(
  key: 'koerper',
  title: 'Körperreise',
  subtitle: 'Von den Füßen bis zum Scheitel',
  stepSeconds: 30,
  steps: [
    GuidedStep(
      'Linker Fuß',
      'Lenke deine Aufmerksamkeit zum linken Fuß. Spüre die Sohle, die Zehen, die Ferse. Beobachte einfach, was da ist.',
    ),
    GuidedStep(
      'Rechter Fuß',
      'Und nun zum rechten Fuß, mit derselben sanften Aufmerksamkeit. Was bemerkst du, was du sonst übergehst?',
    ),
    GuidedStep(
      'Linkes Bein',
      'Wandere hinauf in das linke Bein. Unterschenkel, Knie, Oberschenkel. Lass den Atem durch das ganze Bein fließen.',
    ),
    GuidedStep(
      'Rechtes Bein',
      'Jetzt das rechte Bein. Spüre, wie es aufliegt. Ist es schwer oder leicht? Warm oder kühl?',
    ),
    GuidedStep(
      'Becken und Hüften',
      'Das Becken und die Hüften. Hier halten wir oft Spannung fest. Lass den Atem etwas länger verweilen.',
    ),
    GuidedStep(
      'Unterer Rücken',
      'Der untere Rücken. Beobachte ihn, ohne zu urteilen. Und werde mit jedem Ausatmen ein wenig weicher.',
    ),
    GuidedStep(
      'Bauch',
      'Der Bauch. Leg eine Hand darauf, wenn du magst. Spüre, wie er sich hebt, und wieder senkt.',
    ),
    GuidedStep(
      'Brustkorb',
      'Der Brustkorb. Beim Einatmen wird er weit, beim Ausatmen sinkt er. Vielleicht spürst du auch dein Herz.',
    ),
    GuidedStep(
      'Oberer Rücken',
      'Der obere Rücken, zwischen den Schulterblättern. Du siehst diese Stelle selten. Und doch trägt sie dich jeden Tag.',
    ),
    GuidedStep(
      'Schultern',
      'Die Schultern. Lass sie ein kleines Stück tiefer sinken. Was haben sie heute alles getragen?',
    ),
    GuidedStep(
      'Linker Arm',
      'Der linke Arm. Vom Oberarm über den Ellbogen, bis hinunter zur Hand.',
    ),
    GuidedStep(
      'Rechter Arm',
      'Der rechte Arm. Spüre die Finger, einen nach dem anderen. Kribbelt etwas?',
    ),
    GuidedStep(
      'Hände',
      'Beide Hände zugleich. Sie haben heute viel getan. Lass sie jetzt schwer werden.',
    ),
    GuidedStep(
      'Nacken',
      'Der Nacken. Lass den Kiefer locker werden, und die Zunge ganz weich im Mund liegen.',
    ),
    GuidedStep(
      'Gesicht',
      'Das Gesicht. Lass die Stirn glatt werden, und die Wangen weich.',
    ),
    GuidedStep(
      'Augen',
      'Die Augen, hinter den geschlossenen Lidern. Lass sie einfach ruhen.',
    ),
    GuidedStep(
      'Kopf und Stirn',
      'Die Stirn, die Schläfen, der ganze Kopf. Wenn Gedanken auftauchen, dann lass sie weiterziehen.',
    ),
    GuidedStep(
      'Scheitel',
      'Der Scheitel. Stell dir vor, wie ein sanftes Licht von oben in deinen Körper fließt.',
    ),
    GuidedStep(
      'Ganzer Körper',
      'Spüre nun deinen ganzen Körper auf einmal. Wie er atmet. Ganz von selbst.',
    ),
    GuidedStep(
      'Abschluss',
      'Danke deinem Körper, dass er dich heute getragen hat. Bewege langsam Finger und Zehen. Und öffne die Augen, wenn du so weit bist.',
    ),
  ],
);
