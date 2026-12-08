// Long personal reading from name and date of birth: past, present, future.

import '../services/spirit_calculations/numerology_engine.dart';

/// Childhood, from the month of birth.
const _childhood = [
  'Du hast früh gelernt, dich auf dich selbst zu verlassen. Vielleicht musstest du Dinge allein schaffen, bei denen andere Kinder an die Hand genommen wurden. Nach außen warst du stark. Innen hast du manchmal darauf gewartet, dass jemand fragt, wie es dir wirklich geht.',
  'Als Kind hast du Stimmungen gespürt, bevor jemand ein Wort sagte. Du wusstest, wann es besser war, leise zu sein. Oft hast du versucht, dass es allen gut geht, und dabei gelernt, deine eigenen Wünsche hinten anzustellen.',
  'In dir war früh viel Lebendigkeit: Geschichten, Lachen, Fragen. Es gab aber auch Momente, in denen jemand dir gezeigt hat, dass du zu laut oder zu viel bist. Seitdem bringst du andere manchmal zum Lachen, wenn dir selbst gar nicht danach ist.',
  'Du hast früh Verantwortung gespürt. Pflichten, Regeln oder Sorgen der Erwachsenen waren dir näher, als man dachte. Du warst das Kind, auf das Verlass war. Einfach nur unbeschwert zu sein, kam dabei manchmal zu kurz.',
  'Deine frühen Jahre waren bewegt. Es gab Wechsel, Unruhe oder Menschen, die kamen und gingen. Du hast gelernt, dich schnell einzustellen. Ein Teil von dir hält seitdem immer Ausschau nach der nächsten Tür.',
  'Familie war für dich früh ein großes Thema, im Schönen wie im Schweren. Du hast dich gekümmert, getröstet oder vermittelt, obwohl du selbst noch klein warst. Gebraucht zu werden fühlte sich für dich an wie geliebt zu werden.',
  'Du warst ein Kind mit einer eigenen inneren Welt. Du hast beobachtet, nachgedacht und vieles für dich behalten. Manchmal hast du dich zwischen anderen fremd gefühlt, als würdest du etwas sehen, das sie nicht sehen.',
  'Du hast früh verstanden, dass Leistung zählt. Lob gab es eher für das, was du geschafft hast, als dafür, dass du einfach da warst. Daraus ist deine Kraft gewachsen, und auch die leise Frage, ob du ohne Erfolg genauso viel wert bist.',
  'Du hast früh mitgefühlt, auch mit Menschen, die es dir nicht leicht gemacht haben. Ein Abschied oder ein Verlust hat dich vielleicht älter gemacht, als du warst. Seitdem weißt du, dass nichts selbstverständlich ist.',
];

/// Old sore point, from the first challenge (0 to 8).
const _wound = [
  'Dein wunder Punkt ist nicht ein einzelnes Erlebnis, sondern die Qual der Wahl. Du konntest vieles und hast dich oft gefragt, was davon wirklich deins ist. Manche Gelegenheit hast du ziehen lassen und denkst heute noch daran.',
  'Es gab eine Zeit, in der du dich nicht getraut hast, für dich einzustehen. Jemand war lauter, stärker oder wichtiger. Der Satz, den du damals nicht gesagt hast, meldet sich bis heute, wenn dich jemand übergeht.',
  'Worte treffen dich tiefer, als du zeigst. Es gibt eine Bemerkung von früher, die andere längst vergessen haben und du nicht. Seitdem prüfst du manchmal zu genau, ob dich jemand ablehnt.',
  'Irgendwann hast du etwas von dir gezeigt, das dir wichtig war, und es wurde belächelt oder übersehen. Danach hast du einen Teil von dir weggelegt. Er ist nicht verschwunden. Er wartet.',
  'Du hast dich lange eingeengt gefühlt, von Pflichten oder von Erwartungen, die nie ganz deine waren. Manchmal hast du durchgehalten, obwohl du längst müde warst. Aufhören fühlte sich an wie Versagen.',
  'Du hast erlebt, dass sich etwas ändert, gerade als du dich sicher gefühlt hast. Seitdem gehst du lieber selbst einen Schritt zurück, bevor es ein anderer tut. Das schützt dich, und es macht manchmal einsam.',
  'Du hast viel gegeben und wenig zurückbekommen. Nicht immer, aber bei Menschen, bei denen es wehtat. Du hast daraus gemacht: Dann gebe ich eben noch mehr. Heute darfst du das anders entscheiden.',
  'Vertrauen hat dich etwas gekostet. Jemand hat nicht gehalten, was du geglaubt hast. Seitdem lässt du Menschen nah heran, aber selten ganz hinein. Den letzten Raum schließt du ab.',
  'Es gab Zeiten, in denen Geld, Macht oder Anerkennung zwischen dir und anderen standen. Du hast dir geschworen, nie wieder klein oder abhängig zu sein. Dieser Schwur trägt dich, und er lässt dich selten ausruhen.',
];

/// Deepest wish and love, from the soul number.
const _secret = [
  'Tief in dir willst du, dass jemand deinen Weg sieht und nicht nur das Ergebnis. Du bittest ungern um Hilfe. In der Liebe brauchst du einen Menschen, der neben dir geht, ohne dich zu lenken, und der merkt, wann deine Stärke nur noch Haltung ist.',
  'Tief in dir sehnst du dich danach, nicht stark sein zu müssen. Du willst verstanden werden, ohne dich zu erklären. In der Liebe gibst du schnell nach, um Nähe zu behalten. Dabei wünschst du dir jemanden, der fragt: Und was willst du?',
  'Tief in dir willst du gehört werden, nicht nur unterhalten. Hinter deiner Leichtigkeit liegt mehr Gefühl, als die meisten ahnen. In der Liebe brauchst du jemanden, der mit dir lacht und der auch bleibt, wenn du still wirst.',
  'Tief in dir wünschst du dir einen Ort, der bleibt. Du zeigst Liebe durch Taten: reparieren, da sein, pünktlich sein. Die großen Worte fallen dir schwerer. Es verletzt dich, wenn niemand bemerkt, was du im Stillen alles trägst.',
  'Tief in dir hast du Angst, etwas Wichtiges zu verpassen, und noch mehr Angst, dich selbst zu verlieren. Du liebst stark, aber nicht auf engem Raum. Du brauchst jemanden, zu dem du freiwillig zurückkommst, weil niemand die Tür abschließt.',
  'Tief in dir willst du gebraucht werden, und manchmal bist du müde davon. Du spürst, was andere brauchen, bevor sie es wissen. Nachts fragst du dich, wer sich eigentlich um dich kümmert. In der Liebe darfst du lernen, anzunehmen.',
  'Tief in dir suchst du etwas, das du kaum in Worte fassen kannst: Wahrheit, Ruhe, einen Sinn hinter allem. Du brauchst viel Zeit allein, und manche verstehen das als Kälte. Wer dich liebt, darf neben dir schweigen.',
  'Tief in dir willst du zeigen, dass du es kannst, vor allem einem Menschen, dessen Anerkennung du nie ganz bekommen hast. In der Liebe beschützt du und planst du. Weich zu sein fällt dir schwer, und genau danach sehnst du dich.',
  'Tief in dir trägst du mehr Mitgefühl, als gut für dich ist. Du hältst an Menschen fest, weil du siehst, wer sie sein könnten. In der Liebe hast du schon verziehen, was andere nie verziehen hätten. Auch dein Herz darf Grenzen haben.',
];

/// What others see, from the personality number.
const _mask = [
  'Andere sehen jemanden, der weiß, was er will. Kaum jemand ahnt, wie oft du innerlich zweifelst und trotzdem losgehst.',
  'Andere sehen deine ruhige, freundliche Art. Kaum jemand ahnt, wie viel du wahrnimmst und wie lange dich ein schiefer Blick beschäftigt.',
  'Andere sehen gute Laune und schnelle Worte. Kaum jemand ahnt, dass du nach einem vollen Abend lange brauchst, um wieder bei dir zu sein.',
  'Andere sehen jemanden, der alles im Griff hat. Kaum jemand ahnt, wie viel Kraft dich diese Ordnung kostet.',
  'Andere sehen jemanden, der überall zurechtkommt. Kaum jemand ahnt, dass du dich manchmal fragst, wo du eigentlich hingehörst.',
  'Andere sehen Wärme und einen Menschen, zu dem man kommen kann. Kaum jemand ahnt, dass du selbst selten anrufst, wenn es dir schlecht geht.',
  'Andere sehen Abstand und einen klugen, wachen Blick. Kaum jemand ahnt, wie zart du bist, wenn du jemandem vertraust.',
  'Andere sehen Stärke und Auftreten. Kaum jemand ahnt, dass du dir selten erlaubst, schwach zu sein, nicht einmal allein.',
  'Andere sehen jemanden, der schon viel erlebt hat und wenig verurteilt. Kaum jemand ahnt, wie viel Abschied du in dir trägst.',
];

/// What remains, from the life path.
const _path = [
  'Durch dein Leben zieht sich ein Faden: Immer wieder stehst du an einem Punkt, an dem niemand dir sagen kann, wie es geht. Das ist kein Pech. Du bist jemand, der Wege macht, die es vorher nicht gab. Du musst sie nur nicht alle allein gehen.',
  'Durch dein Leben zieht sich ein Faden: Menschen kommen mit dem zu dir, was sie sonst niemandem sagen. Du hältst zusammen, was sonst zerbrechen würde. Deine Aufgabe ist, dich selbst dabei nicht zu vergessen.',
  'Durch dein Leben zieht sich ein Faden: Was du ausdrückst, heilt, dich und andere. Immer wenn du dich zurückgehalten hast, wurde es eng in dir. Sprich, schreib, singe, zeig dich, auch wenn es nicht perfekt ist.',
  'Durch dein Leben zieht sich ein Faden: Dir wurde wenig geschenkt, und was steht, hast du gebaut. Darauf darfst du stolz sein. Deine Aufgabe ist, auch einmal im fertigen Haus zu sitzen und nicht gleich das nächste anzufangen.',
  'Durch dein Leben zieht sich ein Faden: Veränderung findet dich, auch wenn du sie nicht rufst. Jeder Bruch hat dich freier gemacht. Deine Aufgabe ist, zu unterscheiden, wann du aufbrichst und wann du nur wegläufst.',
  'Durch dein Leben zieht sich ein Faden: Liebe und Verantwortung. Viele stehen heute besser da, weil du da warst. Deine Aufgabe ist, zu helfen, ohne dich zu verlieren, und andere auch ihre eigenen Fehler machen zu lassen.',
  'Durch dein Leben zieht sich ein Faden: Du gibst dich nicht mit der ersten Antwort zufrieden. Deine stillen Zeiten waren deine wichtigsten. Deine Aufgabe ist, dem zu trauen, was du längst weißt, und es mit jemandem zu teilen.',
  'Durch dein Leben zieht sich ein Faden: Du fällst und stehst stärker wieder auf. Du kannst führen und aus wenig viel machen. Deine Aufgabe ist, Erfolg so zu leben, dass Menschen an deinem Tisch sitzen und nicht nur Zahlen.',
  'Durch dein Leben zieht sich ein Faden: Du musstest oft loslassen, früher und öfter als andere. Daraus ist eine Weisheit gewachsen, die man dir anmerkt. Deine Aufgabe ist, dir selbst so zu verzeihen, wie du anderen verzeihst.',
];

/// Phases of life: short name, now, next.
const _phase = [
  (
    'Selbstständigkeit',
    'Du stehst in einer Zeit, in der du dich selbst neu findest. Alte Rollen passen nicht mehr. Du spürst, dass eine Entscheidung ansteht, die dir niemand abnimmt.',
    'Dann rückst du selbst in den Mittelpunkt. Du wirst dich trauen, etwas Eigenes anzufangen, das du heute noch für zu groß hältst.'
  ),
  (
    'Nähe und Geduld',
    'Du stehst in einer Zeit der Beziehungen. Vieles wächst langsam und unter der Oberfläche. Du merkst gerade sehr genau, wer dir guttut und wer dich Kraft kostet.',
    'Dann werden Menschen wichtiger als Pläne. Eine Verbindung kann tiefer werden, und du lernst, dich anzulehnen.'
  ),
  (
    'Ausdruck und Freude',
    'Du stehst in einer Zeit, in der etwas aus dir heraus will. Wenn du dich leer fühlst, dann oft, weil du zu lange nur funktioniert hast.',
    'Dann wird es leichter. Freude, Freunde und etwas Schöpferisches bekommen wieder Platz, und ein vergessenes Talent kann zurückkommen.'
  ),
  (
    'Arbeit und Aufbau',
    'Du stehst in einer Zeit des Aufbauens. Es ist anstrengend, und der Lohn lässt sich Zeit. Was du jetzt sorgfältig legst, trägt dich viele Jahre.',
    'Dann baust du etwas, das bleibt: ein Zuhause, einen Beruf oder eine sichere Grundlage. Es kostet Mühe, und es hält.'
  ),
  (
    'Wandel und Freiheit',
    'Du stehst in einer Zeit des Wandels. Etwas in dir ist schon aufgebrochen, auch wenn außen noch alles gleich aussieht. Die Unruhe, die du spürst, hat einen Grund.',
    'Dann kommt Bewegung: neue Orte, neue Menschen oder ein anderer Alltag. Was dich heute festhält, wird sich lockern.'
  ),
  (
    'Familie und Verantwortung',
    'Du stehst in einer Zeit, in der andere dich brauchen. Zuhause, Familie und Verpflichtungen nehmen viel Raum ein. Du trägst gerade mehr, als du erzählst.',
    'Dann geht es um dein Zuhause und die Menschen, die dazugehören. Altes in der Familie kann heilen, wenn du den ersten Schritt machst.'
  ),
  (
    'Rückzug und Suche',
    'Du stehst in einer Zeit der Suche. Manches, was früher wichtig war, lässt dich kalt. Du stellst dir Fragen, die du kaum jemandem erzählst.',
    'Dann wirst du ruhiger und klarer. Du wirst weniger Menschen brauchen und die richtigen behalten.'
  ),
  (
    'Kraft und Erfolg',
    'Du stehst in einer Zeit, in der es um Kraft und Geld, Einfluss und Entscheidungen geht. Du kannst jetzt viel bewegen. Achte darauf, dass du dabei nicht hart wirst, vor allem gegen dich.',
    'Dann kannst du ernten, wofür du lange gearbeitet hast. Man wird dir mehr zutrauen, und du dir auch.'
  ),
  (
    'Abschluss und Loslassen',
    'Du stehst in einer Zeit des Loslassens. Etwas geht zu Ende, ein Abschnitt, eine Rolle oder eine Hoffnung. Es tut weh, und es macht Platz.',
    'Dann schließt sich ein Kreis. Du wirst etwas verabschieden, das dich lange beschwert hat, und danach freier atmen.'
  ),
];

/// The personal year, from January to December.
const _year = [
  'ein Neuanfang. Was du jetzt beginnst, begleitet dich lange',
  'ein Jahr der Geduld. Was du gesät hast, wächst, auch wenn du noch nichts siehst',
  'ein Jahr, in dem du dich zeigen darfst und wieder unter Menschen kommst',
  'ein Jahr der Ordnung. Aufräumen, klären, dranbleiben',
  'ein Jahr der Bewegung. Es kommt anders als geplant, und das ist oft gut so',
  'ein Jahr für Liebe, Familie und klare Worte zu Hause',
  'ein Jahr nach innen. Ruhe bringt dich weiter als Tempo',
  'ein Jahr der Ernte, gerade bei Arbeit und Geld',
  'ein Jahr des Abschlusses. Was nicht mehr passt, darf gehen',
];

/// The reading. Parts about the name are left out without a usable name.
List<(String, String)> soulReading({
  required String firstName,
  required String lastName,
  required DateTime birthDate,
  DateTime? today,
}) {
  final now = today ?? DateTime.now();
  final first = firstName.trim();
  int one(int n) => NumerologyEngine.reduceMaster(n);
  var age = now.year - birthDate.year;
  if (now.month < birthDate.month ||
      (now.month == birthDate.month && now.day < birthDate.day)) {
    age--;
  }
  final soul = one(NumerologyEngine.calculateSoulNumber(first, lastName));
  final mask =
      one(NumerologyEngine.calculatePersonalityNumber(first, lastName));
  final path = one(NumerologyEngine.calculateLifePath(birthDate));
  final phases = NumerologyEngine.calculatePinnacleCycles(birthDate);
  final at = phases.lastIndexWhere((p) => (p['startAge'] as int) <= age);
  (String, String, String) phase(int i) =>
      _phase[(phases[i]['number'] as int) - 1];
  int start(int i) => phases[i]['startAge'] as int;
  final wound =
      NumerologyEngine.calculateChallenges(birthDate).first['number'] as int;
  final thisYear = one(NumerologyEngine.calculatePersonalYear(birthDate, now));
  final hello = first.isEmpty ? '' : '$first, ';

  return [
    if (soul > 0)
      (
        'Was du selten zeigst',
        '${hello}hier geht es um dich, so wie du bist, '
            'wenn niemand zusieht. ${_secret[soul - 1]}'
      ),
    if (mask > 0) ('Was andere sehen', _mask[mask - 1]),
    (
      'Deine Vergangenheit',
      '${_childhood[one(birthDate.month) - 1]}\n\n${_wound[wound]}'
          '${at > 0 ? '\n\nUm das Jahr ${birthDate.year + start(at)}, mit '
              'etwa ${start(at)} Jahren, hat sich deine Richtung verändert. '
              'Vorher stand über allem: ${phase(at - 1).$1}. Seitdem heißt '
              'dein Thema: ${phase(at).$1}. Denk einmal zurück, was damals '
              'zu Ende ging und wer in dein Leben kam.' : ''}',
    ),
    (
      'Deine Gegenwart',
      '${phase(at < 0 ? 0 : at).$2}\n\n${now.year} ist für dich '
          '${_year[thisYear - 1]}.',
    ),
    (
      'Deine Zukunft',
      '${now.year + 1} wird für dich ${_year[thisYear % 9]}.\n\n'
          '${at < 3 ? 'Der nächste große Wechsel kommt um das Jahr '
              '${birthDate.year + start((at < 0 ? 0 : at) + 1)}. '
              '${phase((at < 0 ? 0 : at) + 1).$3}' : 'Die großen Wechsel '
              'liegen hinter dir. Was jetzt kommt, ist die Vertiefung. '
              '${phase(3).$3}'}',
    ),
    ('Der rote Faden', _path[path - 1]),
  ];
}
