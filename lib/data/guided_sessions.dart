// Texts of the guided meditations. The recordings (voice_lines.dart)
// speak exactly these sentences.

import 'voice_lines.dart';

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

  String recording(int step) => voiceFile(steps[step].text);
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
  GuidedSession(
    key: 'einschlafen',
    title: 'Einschlafen',
    subtitle: 'Den Tag ablegen und müde werden',
    stepSeconds: 75,
    steps: [
      GuidedStep(
        'Hinlegen',
        'Leg dich so hin, dass nichts drückt. Deck dich zu. Für heute musst du nichts mehr tun.',
      ),
      GuidedStep(
        'Schwer werden',
        'Spüre, wie die Matratze dich trägt. Lass die Beine schwer werden. Dann die Arme. Und dann den Kopf.',
      ),
      GuidedStep(
        'Der Atem',
        'Atme ruhig ein, und etwas länger wieder aus. Mit jedem Ausatmen sinkst du ein kleines Stück tiefer.',
      ),
      GuidedStep(
        'Der Tag',
        'Was heute offen geblieben ist, darf bis morgen warten. Leg es in Gedanken auf einen Stuhl neben dem Bett.',
      ),
      GuidedStep(
        'Ein ruhiger Ort',
        'Stell dir einen Ort vor, an dem du gern bist. Es ist Abend dort, und ganz still. Schau dich in Ruhe um.',
      ),
      GuidedStep(
        'Treiben lassen',
        'Du musst nicht einschlafen. Es reicht, hier zu liegen und auszuruhen. Der Schlaf kommt von allein.',
      ),
      GuidedStep(
        'Gute Nacht',
        'Ich werde jetzt still. Schlaf gut.',
      ),
    ],
  ),
  GuidedSession(
    key: 'morgen',
    title: 'Guten Morgen',
    subtitle: 'Wach und freundlich in den Tag',
    stepSeconds: 50,
    steps: [
      GuidedStep(
        'Aufwachen',
        'Guten Morgen. Bleib noch einen Moment sitzen, bevor der Tag losgeht.',
      ),
      GuidedStep(
        'Strecken',
        'Streck die Arme nach oben, so weit es angenehm ist. Gähne, wenn dir danach ist. Und lass die Arme wieder sinken.',
      ),
      GuidedStep(
        'Frische Luft',
        'Atme dreimal tief ein, und hörbar wieder aus. Stell dir vor, du machst innen ein Fenster auf.',
      ),
      GuidedStep(
        'Wie geht es dir?',
        'Frag dich kurz: Wie geht es mir heute? Nimm die erste Antwort, die kommt. Sie muss nicht schön sein.',
      ),
      GuidedStep(
        'Eine Sache',
        'Überleg dir eine einzige Sache, die heute gut werden soll. Eine kleine genügt.',
      ),
      GuidedStep(
        'Los',
        'Stell beide Füße auf den Boden. Und steh auf, wenn du so weit bist. Hab einen guten Tag.',
      ),
    ],
  ),
  GuidedSession(
    key: 'pause',
    title: 'Drei Minuten Pause',
    subtitle: 'Kurz durchatmen, mitten am Tag',
    stepSeconds: 45,
    steps: [
      GuidedStep(
        'Anhalten',
        'Halt kurz an. Leg aus der Hand, was du gerade hältst.',
      ),
      GuidedStep(
        'Schultern',
        'Zieh die Schultern hoch bis zu den Ohren. Halt sie dort. Und lass sie fallen.',
      ),
      GuidedStep(
        'Vier Atemzüge',
        'Atme jetzt viermal langsam aus. Ganz langsam. Das Einatmen kommt von selbst.',
      ),
      GuidedStep(
        'Weiter',
        'Schau dich einmal im Raum um. Such dir etwas Schönes. Und dann geh in Ruhe weiter.',
      ),
    ],
  ),
  GuidedSession(
    key: 'gehen',
    title: 'Achtsam gehen',
    subtitle: 'Schritt für Schritt, drinnen oder draußen',
    stepSeconds: 75,
    steps: [
      GuidedStep(
        'Stehen',
        'Such dir eine freie Strecke, zehn Schritte reichen. Lass die Augen offen. Steh erst einmal einfach da.',
      ),
      GuidedStep(
        'Der erste Schritt',
        'Heb langsam einen Fuß. Schieb ihn nach vorn. Und setz ihn wieder auf. Mehr ist es nicht.',
      ),
      GuidedStep(
        'Die Füße',
        'Spüre, wie der Fuß abrollt. Erst die Ferse, dann der Ballen, dann die Zehen.',
      ),
      GuidedStep(
        'Umdrehen',
        'Am Ende der Strecke bleib kurz stehen. Dreh dich langsam um. Und geh wieder zurück.',
      ),
      GuidedStep(
        'Die Umgebung',
        'Was hörst du beim Gehen? Was riechst du? Lass es kommen, ohne stehen zu bleiben.',
      ),
      GuidedStep(
        'Dein eigenes Tempo',
        'Geh nun so schnell, wie es sich für dich richtig anfühlt. Du musst nirgendwo ankommen.',
      ),
      GuidedStep(
        'Stehen bleiben',
        'Bleib noch einmal stehen. Spüre den Boden unter dir. Und nimm das Gehen mit in den Tag.',
      ),
    ],
  ),
  GuidedSession(
    key: 'hoeren',
    title: 'Nur hören',
    subtitle: 'Geräusche kommen und gehen lassen',
    stepSeconds: 70,
    steps: [
      GuidedStep(
        'Still werden',
        'Setz dich bequem hin, und schließ die Augen. Heute brauchst du nur deine Ohren.',
      ),
      GuidedStep(
        'Weit weg',
        'Horch ganz weit hinaus. Was ist das entfernteste Geräusch, das du hören kannst?',
      ),
      GuidedStep(
        'Ganz nah',
        'Und jetzt komm näher. Was hörst du hier im Raum? Vielleicht ein Summen, oder eine Uhr.',
      ),
      GuidedStep(
        'Ohne Namen',
        'Versuch, die Geräusche nicht zu benennen. Hör nur, ob sie hoch sind oder tief, kurz oder lang.',
      ),
      GuidedStep(
        'Die Stille dazwischen',
        'Zwischen zwei Geräuschen ist eine Pause. Achte einmal nur auf diese Pausen.',
      ),
      GuidedStep(
        'Zurückkommen',
        'Spüre wieder deinen Körper. Und öffne die Augen. Die Welt klingt jetzt vielleicht ein wenig anders.',
      ),
    ],
  ),
  GuidedSession(
    key: 'wurzeln',
    title: 'Wurzeln',
    subtitle: 'Festen Boden spüren',
    stepSeconds: 70,
    steps: [
      GuidedStep(
        'Die Füße',
        'Stell beide Füße flach auf den Boden. Drück sie einmal kurz nach unten. Und lass wieder locker.',
      ),
      GuidedStep(
        'Wurzeln wachsen',
        'Stell dir vor, aus deinen Sohlen wachsen Wurzeln. Sie suchen sich langsam ihren Weg in die Erde.',
      ),
      GuidedStep(
        'Tiefer',
        'Sie wachsen durch dunkle, kühle Erde. An Steinen vorbei. Bis sie ganz fest sitzen.',
      ),
      GuidedStep(
        'Halt',
        'Nun zieh einmal sanft daran. Sie halten. Du kannst dich bewegen wie ein Baum im Wind, und bleibst doch stehen.',
      ),
      GuidedStep(
        'Kraft holen',
        'Mit jedem Einatmen steigt etwas Kraft durch die Wurzeln nach oben. In die Beine, in den Bauch, in die Brust.',
      ),
      GuidedStep(
        'Mitnehmen',
        'Öffne langsam die Augen. Der Boden ist noch da. Er trägt dich auch beim nächsten Schritt.',
      ),
    ],
  ),
  GuidedSession(
    key: 'kerze',
    title: 'Kerzenlicht',
    subtitle: 'Den Blick zur Ruhe bringen',
    stepSeconds: 60,
    steps: [
      GuidedStep(
        'Die Kerze',
        'Stell eine Kerze etwa einen Meter vor dich hin, weg von allem, was brennen kann. Und zünde sie an.',
      ),
      GuidedStep(
        'Schauen',
        'Schau in Ruhe auf die Flamme. Blinzle, wann immer du willst. Du musst nichts erzwingen.',
      ),
      GuidedStep(
        'Farben',
        'Welche Farben siehst du? Unten am Docht ist es dunkler, fast blau. Nach oben wird es hell.',
      ),
      GuidedStep(
        'Augen zu',
        'Schließ nun die Augen. Vielleicht siehst du die Flamme noch als hellen Fleck. Schau ihm nach, bis er verblasst.',
      ),
      GuidedStep(
        'Noch einmal',
        'Öffne die Augen, und schau wieder auf die Flamme. Und dann schließ sie noch einmal.',
      ),
      GuidedStep(
        'Ausmachen',
        'Bedank dich bei dem kleinen Licht. Und puste die Kerze aus, bevor du aufstehst.',
      ),
    ],
  ),
  GuidedSession(
    key: 'see',
    title: 'Der stille See',
    subtitle: 'Wellen dürfen sich legen',
    stepSeconds: 70,
    steps: [
      GuidedStep(
        'Am Ufer',
        'Stell dir vor, du sitzt an einem See, hoch in den Bergen. Das Wasser ist klar und kalt.',
      ),
      GuidedStep(
        'Wind',
        'Ein Wind zieht über das Wasser. Es kräuselt sich, und du siehst nur noch kleine Wellen.',
      ),
      GuidedStep(
        'Deine Wellen',
        'So ist es manchmal auch in dir. Vieles bewegt sich gleichzeitig. Das darf so sein.',
      ),
      GuidedStep(
        'Ruhe',
        'Der Wind lässt nach. Du musst das Wasser nicht glatt streichen. Es wird von allein ruhig.',
      ),
      GuidedStep(
        'Der Grund',
        'Nun ist der See ganz still. Du kannst bis auf den Grund sehen. Was liegt dort?',
      ),
      GuidedStep(
        'Zurück',
        'Nimm das Bild mit. Wenn es später wieder stürmt, denk an die Stille unten am Grund.',
      ),
    ],
  ),
  GuidedSession(
    key: 'schwer',
    title: 'Wenn es schwer ist',
    subtitle: 'Freundlich mit dir an schlechten Tagen',
    stepSeconds: 75,
    steps: [
      GuidedStep(
        'Da sein',
        'Heute ist es schwer. Gut, dass du dir einen Moment nimmst. Du musst hier nichts leisten.',
      ),
      GuidedStep(
        'Benennen',
        'Gib dem, was du fühlst, einen Namen. Traurig, wütend, müde, einsam. Ein Wort genügt.',
      ),
      GuidedStep(
        'Wo im Körper?',
        'Wo spürst du es? Im Hals, in der Brust, im Bauch? Leg deine Hand dorthin.',
      ),
      GuidedStep(
        'Wie ein guter Freund',
        'Was würdest du einem guten Freund sagen, dem es genauso geht? Sag es jetzt dir selbst.',
      ),
      GuidedStep(
        'Atmen',
        'Atme in deine Hand hinein. Das Gefühl darf da sein. Und es wird sich wieder verändern.',
      ),
      GuidedStep(
        'Ein kleiner Schritt',
        'Was tut dir in der nächsten Stunde gut? Ein Glas Wasser, frische Luft, ein Anruf. Such dir eins aus.',
      ),
      GuidedStep(
        'Nicht allein',
        'Und wenn es zu viel wird, sprich mit jemandem. Du musst das nicht allein tragen.',
      ),
    ],
  ),
  GuidedSession(
    key: 'abend',
    title: 'Rückblick am Abend',
    subtitle: 'Den Tag noch einmal ansehen',
    stepSeconds: 65,
    steps: [
      GuidedStep(
        'Ankommen',
        'Der Tag ist fast vorbei. Setz dich hin, und lass die Schultern sinken.',
      ),
      GuidedStep(
        'Rückwärts',
        'Geh den Tag in Gedanken rückwärts durch. Vom Abend zum Mittag, und vom Mittag zum Morgen.',
      ),
      GuidedStep(
        'Ein guter Moment',
        'Bei welchem Moment möchtest du kurz stehen bleiben? Schau ihn dir noch einmal in Ruhe an.',
      ),
      GuidedStep(
        'Was schwierig war',
        'War auch etwas schwierig? Schau kurz hin. Was würdest du beim nächsten Mal anders machen?',
      ),
      GuidedStep(
        'Abschließen',
        'Dann klapp den Tag zu wie ein Buch. Du hast getan, was heute möglich war.',
      ),
      GuidedStep(
        'Feierabend',
        'Atme noch einmal tief aus. Jetzt beginnt der Feierabend.',
      ),
    ],
  ),
  GuidedSession(
    key: 'entscheidung',
    title: 'Vor einer Entscheidung',
    subtitle: 'Kopf und Bauch zusammen fragen',
    stepSeconds: 75,
    steps: [
      GuidedStep(
        'Die Frage',
        'Denk an die Entscheidung, die vor dir liegt. Fass sie in einen kurzen Satz.',
      ),
      GuidedStep(
        'Der erste Weg',
        'Stell dir vor, du hast dich für den ersten Weg entschieden. Es ist ein Jahr später. Wie sieht dein Morgen aus?',
      ),
      GuidedStep(
        'Der Körper',
        'Was macht dein Körper bei diesem Bild? Wird er weit, oder wird er eng?',
      ),
      GuidedStep(
        'Der zweite Weg',
        'Nun der andere Weg. Wieder ein Jahr später. Wie sieht hier dein Morgen aus?',
      ),
      GuidedStep(
        'Vergleichen',
        'Und was spürst du jetzt? Nimm es nur wahr. Du musst noch nichts beschließen.',
      ),
      GuidedStep(
        'Abwarten',
        'Das Gefühl ist ein Hinweis, kein Befehl. Schau dir auch die Fakten an. Und schlaf eine Nacht darüber.',
      ),
    ],
  ),
  GuidedSession(
    key: 'sterne',
    title: 'Unter den Sternen',
    subtitle: 'Weit werden und klein sein dürfen',
    stepSeconds: 75,
    steps: [
      GuidedStep(
        'Die Nacht',
        'Stell dir vor, du liegst auf einer Wiese. Es ist eine warme Nacht. Über dir ist nur der Himmel.',
      ),
      GuidedStep(
        'Die ersten Sterne',
        'Erst siehst du ein paar helle Sterne. Dann gewöhnen sich die Augen, und es werden immer mehr.',
      ),
      GuidedStep(
        'Altes Licht',
        'Manches von diesem Licht war viele hundert Jahre unterwegs. Und heute Nacht kommt es bei dir an.',
      ),
      GuidedStep(
        'Klein sein',
        'Vor diesem Himmel ist jede Sorge klein. Du darfst auch einmal klein sein. Das kann leicht machen.',
      ),
      GuidedStep(
        'Sternenstaub',
        'Das Eisen in deinem Blut entstand einst in Sternen. Du liegst nicht nur unter dem Himmel. Du gehörst dazu.',
      ),
      GuidedStep(
        'Heimkommen',
        'Spüre wieder das Gras unter dir. Und dann den Stuhl, oder das Bett. Komm langsam zurück.',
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
