// What the numbers mean, in short everyday sentences. One source for the
// numerology page and the PDF.

import '../services/spirit_calculations/numerology_engine.dart';

/// Label and sentence, shown one below the other.
typedef NumberSections = List<(String, String)>;

/// Master numbers without a text of their own count as their base number.
T? _of<T>(Map<int, T> texts, int n) =>
    texts[n] ?? texts[NumerologyEngine.reduceMaster(n)];

// Core, strength, stumbling block, relationship, work.
const _lifePath = {
  1: (
    'Du fängst lieber selbst an, als zu warten.',
    'Du entscheidest, wenn andere noch zögern.',
    'Um Hilfe zu bitten fällt dir schwer.',
    'Frag nach, bevor du für euch beide entscheidest.',
    'Aufgaben, die du dir selbst einteilen kannst.',
  ),
  2: (
    'Du spürst, was zwischen Menschen los ist.',
    'Du findest Worte, mit denen beide Seiten leben können.',
    'Du wartest, bis andere merken, was du willst.',
    'Sprich Kleinigkeiten an, solange sie klein sind.',
    'Zusammenarbeit, Beratung und alles, was Feingefühl braucht.',
  ),
  3: (
    'Du denkst in Bildern, Geschichten und Einfällen.',
    'Wo du bist, wird es schnell leichter.',
    'Du fängst viel an und machst wenig fertig.',
    'Zeig auch die Tage, an denen dir nicht zum Lachen ist.',
    'Schreiben, Reden, Gestalten und Erklären.',
  ),
  4: (
    'Du willst wissen, woran du bist.',
    'Was du aufbaust, hält.',
    'Du bleibst bei einem Plan, auch wenn er nicht mehr passt.',
    'Du zeigst Zuneigung durch das, was du tust. Sag sie auch einmal laut.',
    'Planen, Bauen, Rechnen und alles, was Sorgfalt braucht.',
  ),
  5: (
    'Du brauchst Luft, Bewegung und neue Eindrücke.',
    'Du findest dich schnell zurecht, auch wenn es anders kommt als gedacht.',
    'Du gehst manchmal, kurz bevor es gut wird.',
    'Sag früh, wie viel Freiraum du brauchst.',
    'Unterwegs sein, Verkaufen, Vermitteln und wechselnde Aufgaben.',
  ),
  6: (
    'Du merkst früh, wenn es jemandem nicht gut geht.',
    'Auf dich ist Verlass.',
    'Du sagst Ja, obwohl du müde bist.',
    'Sag, was du selbst brauchst.',
    'Aufgaben, bei denen Menschen zählen.',
  ),
  7: (
    'Du willst verstehen, was hinter den Dingen steckt.',
    'Du siehst Zusammenhänge, die andere übersehen.',
    'Du grübelst lange und behältst das Ergebnis für dich.',
    'Sag Bescheid, wenn du allein sein willst. Sonst wirkt es wie Abstand.',
    'Forschen, Prüfen, Schreiben und ruhiges Arbeiten.',
  ),
  8: (
    'Du willst, dass am Ende etwas dabei herauskommt.',
    'Du behältst auch unter Druck den Überblick.',
    'Du misst dich an Leistung und vergisst die Pause.',
    'Zu Hause musst du nichts leiten. Hör erst einmal zu.',
    'Verantwortung, Verhandeln und große Vorhaben.',
  ),
  9: (
    'Dir ist wichtig, dass es gerecht zugeht.',
    'Du verstehst auch Menschen, die ganz anders leben als du.',
    'Du hältst an Dingen fest, die längst vorbei sind.',
    'Die Menschen neben dir brauchen dich genauso wie die große Sache.',
    'Helfen, Lehren, Kunst und Arbeit mit vielen Menschen.',
  ),
  11: (
    'Du nimmst Stimmungen auf, bevor jemand etwas sagt.',
    'Deine Worte machen anderen Mut.',
    'Zu viele Eindrücke machen dich unruhig.',
    'Erzähl, was in dir vorgeht. Andere können es nicht erraten.',
    'Beraten, Schreiben, Musik und alles, was Ideen braucht.',
  ),
  22: (
    'Du denkst groß und fängst trotzdem beim ersten Stein an.',
    'Du bringst Menschen und Mittel für ein Vorhaben zusammen.',
    'Dein eigener Anspruch kann dich lähmen.',
    'Plan gemeinsame Zeit genauso fest ein wie die Arbeit.',
    'Vorhaben, die vielen nützen und lange halten.',
  ),
  33: (
    'Andere vertrauen dir schnell ihre Sorgen an.',
    'Du erklärst geduldig und lebst vor, was du sagst.',
    'Du trägst Sorgen, die nicht deine sind.',
    'Lass dich auch selbst einmal auffangen.',
    'Unterrichten, Begleiten und Pflegen.',
  ),
};

NumberSections lifePathSections(int n) {
  final t = _of(_lifePath, n);
  return t == null
      ? const []
      : [
          ('Kern', t.$1),
          ('Stärke', t.$2),
          ('Stolperstein', t.$3),
          ('Beziehung', t.$4),
          ('Beruf', t.$5),
        ];
}

// Wish, what does you good, what makes you dissatisfied.
const _soul = {
  1: (
    'Selbst bestimmen, wohin es geht.',
    'Eine Sache, die nur dir gehört.',
    'Wenn andere über deinen Kopf hinweg entscheiden.',
  ),
  2: (
    'Menschen, bei denen du ganz du selbst sein kannst.',
    'Ein langes Gespräch zu zweit.',
    'Streit, der nicht geklärt wird.',
  ),
  3: (
    'Zeigen, was in dir steckt.',
    'Etwas gestalten, ohne dass es perfekt sein muss.',
    'Wenn niemand zuhört.',
  ),
  4: (
    'Festen Boden unter den Füßen.',
    'Ein aufgeräumter Raum und ein klarer Wochenplan.',
    'Ständige Änderungen in letzter Minute.',
  ),
  5: (
    'Viel erleben und frei wählen können.',
    'Ein Tag ohne Plan.',
    'Wenn jede Woche gleich aussieht.',
  ),
  6: (
    'Ein Zuhause, in dem es allen gut geht.',
    'Mit Menschen, die du magst, am Tisch sitzen.',
    'Wenn deine Mühe selbstverständlich wird.',
  ),
  7: (
    'Verstehen, worum es wirklich geht.',
    'Stille, ein gutes Buch oder ein Weg durch den Wald.',
    'Lärm und Gespräche ohne Inhalt.',
  ),
  8: (
    'Etwas erreichen, auf das du stolz bist.',
    'Ein Ziel, bei dem du siehst, wie weit du schon bist.',
    'Wenn niemand deine gute Arbeit sieht.',
  ),
  9: (
    'Dass dein Tun für andere einen Unterschied macht.',
    'Jemandem helfen, ohne etwas dafür zu erwarten.',
    'Gleichgültigkeit.',
  ),
  11: (
    'Einen Sinn in dem, was du tust.',
    'Ruhige Zeit, in der sich deine Eindrücke ordnen.',
    'Hektische Tage ohne Tiefgang.',
  ),
  22: (
    'Etwas schaffen, das bleibt.',
    'Ein großes Ziel in kleinen Schritten.',
    'Gute Ideen, die in der Schublade enden.',
  ),
  33: (
    'Anderen Geborgenheit geben.',
    'Zeit mit Menschen, die auch nach dir fragen.',
    'Wenn du helfen willst und nicht kannst.',
  ),
};

NumberSections soulSections(int n) {
  final t = _of(_soul, n);
  return t == null
      ? const []
      : [
          ('Das wünschst du dir', t.$1),
          ('Das tut dir gut', t.$2),
          ('Das macht dich unzufrieden', t.$3),
        ];
}

// Talent, where it helps, what to watch.
const _expression = {
  1: (
    'Du bringst Dinge ins Rollen.',
    'Wenn keiner anfängt oder ein neuer Weg gebraucht wird.',
    'Nimm auch die mit, die langsamer sind.',
  ),
  2: (
    'Du vermittelst und hörst heraus, was jemand wirklich meint.',
    'Im Team, in der Familie und bei Streit.',
    'Auch wer vermittelt, darf eine eigene Meinung haben.',
  ),
  3: (
    'Du findest Worte, Bilder oder Töne, die hängen bleiben.',
    'Beim Erzählen, Gestalten und Begeistern.',
    'Such dir eine Idee aus und bring sie zu Ende.',
  ),
  4: (
    'Du machst aus Durcheinander einen Plan.',
    'Bei allem, was zuverlässig laufen soll.',
    'Fertig ist oft besser als perfekt.',
  ),
  5: (
    'Du kommst mit fast jedem ins Gespräch.',
    'Wenn sich schnell etwas ändert.',
    'Sag nur zu, was du auch halten willst.',
  ),
  6: (
    'Bei dir fühlen sich Menschen gut aufgehoben.',
    'In der Familie, in Gruppen und wenn jemand Trost braucht.',
    'Rat hilft am meisten, wenn jemand danach fragt.',
  ),
  7: (
    'Du gehst einer Frage nach, bis sie geklärt ist.',
    'Bei Fehlersuche, Recherche und schwierigen Themen.',
    'Teile auch Gedanken, die noch nicht fertig sind.',
  ),
  8: (
    'Du erkennst, was sich lohnt, und setzt es um.',
    'Bei Organisation, Geldfragen und Verhandlungen.',
    'Gib Aufgaben ab und lass sie dann wirklich los.',
  ),
  9: (
    'Du siehst das Ganze und bringst verschiedene Menschen zusammen.',
    'In Vereinen, Projekten und überall, wo viele mitreden.',
    'Fang im Kleinen an, nicht bei der ganzen Welt.',
  ),
  11: (
    'Du bringst andere dazu, neu über etwas nachzudenken.',
    'Beim Beraten, Schreiben und Gestalten.',
    'Schreib Einfälle sofort auf, sonst sind sie weg.',
  ),
  22: (
    'Du machst aus einer großen Idee einen Bauplan.',
    'Bei Vorhaben, für die es viele Hände braucht.',
    'Zerleg das Ziel in Wochen, nicht in Jahre.',
  ),
  33: (
    'Du erklärst so, dass sich niemand dumm fühlt.',
    'Beim Unterrichten, Begleiten und Zuhören.',
    'Plan nach dem Helfen eine Pause für dich ein.',
  ),
};

NumberSections expressionSections(int n) {
  final t = _of(_expression, n);
  return t == null
      ? const []
      : [
          ('Dein Talent', t.$1),
          ('Hier hilft es', t.$2),
          ('Achte darauf', t.$3),
        ];
}

// How others see you first (after "Du wirkst"), what they overlook, a tip.
const _personality = {
  1: (
    'selbstsicher und klar',
    'Auch du zweifelst manchmal.',
    'Stell eine Frage, bevor du etwas vorschlägst.',
  ),
  2: (
    'freundlich und zugänglich',
    'Du hast eine klare Meinung.',
    'Sag sie früh im Gespräch.',
  ),
  3: (
    'lebhaft und unterhaltsam',
    'Du kannst sehr ernst sein.',
    'Erzähl auch einmal, was dich beschäftigt.',
  ),
  4: (
    'ruhig und verlässlich',
    'Du hast Humor.',
    'Zeig ihn auch Menschen, die du noch nicht lange kennst.',
  ),
  5: (
    'neugierig und beweglich',
    'Wenn es zählt, bleibst du.',
    'Halt eine kleine Zusage genau ein. Das bleibt hängen.',
  ),
  6: (
    'warm und hilfsbereit',
    'Du brauchst selbst auch Unterstützung.',
    'Bitte jemanden um einen kleinen Gefallen.',
  ),
  7: (
    'zurückhaltend und klug',
    'Du magst Menschen, nur nicht zu viele auf einmal.',
    'Ein Lächeln am Anfang nimmt den Abstand.',
  ),
  8: (
    'stark und kompetent',
    'Kritik trifft dich mehr, als man sieht.',
    'Erzähl auch von etwas, das nicht geklappt hat.',
  ),
  9: (
    'offen und verständnisvoll',
    'Deine eigenen Sorgen behältst du meist für dich.',
    'Sprich nicht nur über die Welt, sondern auch über dich.',
  ),
  11: (
    'aufmerksam und ein wenig geheimnisvoll',
    'Viele Menschen auf einmal strengen dich an.',
    'Geh rechtzeitig, statt bis zum Schluss zu bleiben.',
  ),
  22: (
    'gelassen und tatkräftig',
    'Auch dir wird es manchmal zu viel.',
    'Sag früh, wo du Hilfe brauchst.',
  ),
  33: (
    'geduldig und herzlich',
    'Auch deine Geduld hat Grenzen.',
    'Ein freundliches Nein ist erlaubt.',
  ),
};

NumberSections personalitySections(int n) {
  final t = _of(_personality, n);
  return t == null
      ? const []
      : [
          ('Der erste Eindruck', 'Du wirkst ${t.$1}.'),
          ('Das übersehen viele', t.$2),
          ('Tipp', t.$3),
        ];
}

// Title, good for, better later, step.
const _years = [
  (
    'Etwas Neues beginnen',
    'eine neue Aufgabe, einen Kurs oder ein eigenes Vorhaben.',
    'Altes noch einmal aufwärmen.',
    'Schreib drei Dinge auf, die du beginnen willst, und wähl eins davon aus.',
  ),
  (
    'Geduld und Miteinander',
    'Freundschaften, Partnerschaft und Zusammenarbeit.',
    'Alleingänge und schnelle Entscheidungen.',
    'Triff dich mit einem Menschen, den du zu lange nicht gesehen hast.',
  ),
  (
    'Zeigen, was du kannst',
    'Kreatives, Feste und neue Bekanntschaften.',
    'dich monatelang zurückziehen.',
    'Mach etwas fertig und zeig es jemandem.',
  ),
  (
    'Ordnung schaffen',
    'Papiere, Wohnung, feste Gewohnheiten und Sparen.',
    'große Sprünge ohne Plan.',
    'Nimm dir eine offene Sache vor und schließ sie ab.',
  ),
  (
    'Etwas verändern',
    'Reisen, neue Menschen und neue Wege.',
    'dich für viele Jahre festlegen.',
    'Probier etwas aus, das du noch nie gemacht hast.',
  ),
  (
    'Familie und Zuhause',
    'Wohnung, Familie, Freunde und Versöhnung.',
    'alles allein tragen.',
    'Lad jemanden zu dir ein oder ruf einen Menschen an, der dir nah ist.',
  ),
  (
    'Zur Ruhe kommen',
    'Lernen, Lesen, Natur und Nachdenken.',
    'einen vollen Kalender.',
    'Halte dir einen Abend in der Woche frei.',
  ),
  (
    'Ernten und entscheiden',
    'Beruf, Geldfragen und wichtige Gespräche.',
    'Dinge einfach laufen lassen.',
    'Bereite das eine Gespräch vor, das du bisher verschoben hast.',
  ),
  (
    'Abschließen',
    'Aufräumen, Verzeihen und Fertigmachen.',
    'ganz neue große Vorhaben.',
    'Trenn dich von drei Dingen, die du nicht mehr brauchst.',
  ),
];

String yearTitle(int n) => n >= 1 && n <= 9 ? _years[n - 1].$1 : '';

NumberSections yearSections(int n) {
  if (n < 1 || n > 9) return const [];
  final y = _years[n - 1];
  return [
    ('Darum geht es', '${y.$1}.'),
    ('Gut für', _upper(y.$2)),
    ('Eher später', _upper(y.$3)),
    ('Ein Schritt', y.$4),
  ];
}

String _upper(String s) => s[0].toUpperCase() + s.substring(1);

// Theme and step.
const _months = [
  ('Anfangen', 'Starte eine Sache, auch wenn sie noch klein ist.'),
  ('Miteinander', 'Nimm dir Zeit für Gespräche. Was nicht eilt, darf warten.'),
  ('Kreativ sein', 'Mach etwas, das Spaß macht, und lad andere dazu ein.'),
  ('Ordnen', 'Räum einen Bereich auf: Schrank, Papiere oder Kalender.'),
  ('Abwechslung', 'Plan einen Ausflug oder ändere eine Gewohnheit.'),
  (
    'Zuhause',
    'Kümmere dich um dein Zuhause und um Menschen, die dir nah sind.'
  ),
  ('Ruhe', 'Sag eine Verabredung weniger zu und lies oder lerne etwas.'),
  ('Arbeit und Geld', 'Kläre eine Geldfrage oder zeig, was du geleistet hast.'),
  ('Abschließen', 'Bring Angefangenes zu Ende, bevor du Neues beginnst.'),
];

/// Theme and step of a personal month. Both empty outside 1 to 9.
(String, String) monthTexts(int n) =>
    n >= 1 && n <= 9 ? _months[n - 1] : const ('', '');

// Title, what it is about, question for looking back, step.
const _cycles = [
  (
    'Eigene Wege',
    'Es geht darum, selbst zu entscheiden.',
    'Wann hast du in dieser Zeit deinen eigenen Kopf durchgesetzt?',
    'Entscheide eine Sache allein, die du sonst absprichst.',
  ),
  (
    'Miteinander',
    'Beziehungen prägen diese Zeit am stärksten.',
    'Wer war dir in dieser Zeit am nächsten?',
    'Sag einem Menschen, was er dir bedeutet.',
  ),
  (
    'Ausdruck',
    'Du zeigst dich, lernst Leute kennen und probierst dich aus.',
    'Was hast du damals gern gemacht und später aufgehört?',
    'Nimm dir eine Stunde für etwas Kreatives.',
  ),
  (
    'Aufbauen',
    'Arbeit, Ordnung und Ausdauer stehen im Vordergrund.',
    'Welche Gewohnheit von damals hilft dir bis heute?',
    'Erledige eine Woche lang jeden Tag zur gleichen Zeit eine kleine Aufgabe.',
  ),
  (
    'Veränderung',
    'Orte, Menschen oder Aufgaben wechseln öfter.',
    'Welcher Wechsel war im Nachhinein gut?',
    'Geh an einen Ort, den du noch nicht kennst.',
  ),
  (
    'Füreinander',
    'Du kümmerst dich, und andere verlassen sich auf dich.',
    'Für wen warst du in dieser Zeit da?',
    'Gib eine Aufgabe ab, die auch jemand anders kann.',
  ),
  (
    'Nachdenken',
    'Du suchst Antworten und brauchst mehr Zeit für dich.',
    'Welches Buch oder welcher Mensch hat damals dein Denken verändert?',
    'Geh eine halbe Stunde allein spazieren, ohne Kopfhörer.',
  ),
  (
    'Etwas erreichen',
    'Leistung, Geld und Verantwortung nehmen viel Raum ein.',
    'Worauf bist du aus dieser Zeit stolz?',
    'Schreib auf, was für dich genug wäre.',
  ),
  (
    'Weitergeben',
    'Du bringst Dinge zu Ende und denkst an mehr als nur an dich.',
    'Was hast du damals losgelassen, und was kam danach?',
    'Zeig jemandem etwas, das du gut kannst.',
  ),
];

const _pinnacles = [
  (
    'Auf eigenen Füßen',
    'Wichtige Entscheidungen triffst du in diesen Jahren selbst.',
    'Welche Entscheidung von damals würdest du wieder so treffen?',
    'Nimm dir eine Entscheidung vor und leg den Tag fest, an dem sie fällt.',
  ),
  (
    'Gemeinsam',
    'Du kommst weiter, wenn du mit anderen zusammenarbeitest.',
    'Wer hat dir in dieser Zeit geholfen?',
    'Frag jemanden, ob ihr eine Aufgabe zusammen macht.',
  ),
  (
    'Sichtbar werden',
    'Was du sagst, schreibst oder gestaltest, bekommt mehr Raum.',
    'Was hast du in dieser Zeit geschaffen?',
    'Zeig jemandem etwas, das du selbst gemacht hast.',
  ),
  (
    'Etwas Festes bauen',
    'Vieles bekommt eine feste Form: Arbeit, Wohnung, Beziehungen.',
    'Was von damals trägt dich noch heute?',
    'Such dir ein Ziel für ein Jahr und trag den ersten Schritt in den '
        'Kalender ein.',
  ),
  (
    'In Bewegung',
    'Vieles ändert sich. Wer beweglich bleibt, hat es leichter.',
    'Was wäre ohne den Wechsel nie passiert?',
    'Ändere eine Kleinigkeit, die dich schon lange stört.',
  ),
  (
    'Für andere da sein',
    'Familie, Freunde oder eine Gruppe brauchen dich.',
    'Wofür haben dir Menschen in dieser Zeit gedankt?',
    'Plan diese Woche zwei Stunden ein, die nur dir gehören.',
  ),
  (
    'In die Tiefe gehen',
    'Lernen, Stille und eigene Fragen sind wichtiger als Tempo.',
    'Welche Frage hat dich damals beschäftigt?',
    'Lies heute zehn Minuten über etwas, das dich wirklich interessiert.',
  ),
  (
    'Verantwortung',
    'Du entscheidest über mehr: im Beruf, bei Geld oder für andere.',
    'Was hast du damals über Geld oder Einfluss gelernt?',
    'Schreib auf, was im letzten Monat hereinkam und was hinausging.',
  ),
  (
    'Großzügig werden',
    'Du bringst Altes zu Ende und siehst das Ganze.',
    'Wovon hast du dich damals verabschiedet?',
    'Verschenk etwas, das jemand anders besser brauchen kann.',
  ),
];

String cycleTitle(int n) => n >= 1 && n <= 9 ? _cycles[n - 1].$1 : '';

String pinnacleTitle(int n) => n >= 1 && n <= 9 ? _pinnacles[n - 1].$1 : '';

/// A stretch of life from [start] until [end] (null: open end), seen from [age].
/// Past ones ask a question, the current one offers a step.
NumberSections _phase(
  (String, String, String, String) t,
  int start,
  int? end,
  int age,
) =>
    [
      if (end != null && age >= end)
        ('Liegt hinter dir', t.$2)
      else if (age >= start)
        ('Hier stehst du gerade', t.$2)
      else
        ('Kommt noch', t.$2),
      if (end != null && age >= end)
        ('Blick zurück', t.$3)
      else if (age >= start)
        ('Ein Schritt', t.$4),
    ];

NumberSections cycleSections(int n, int start, int? end, int age) =>
    n >= 1 && n <= 9 ? _phase(_cycles[n - 1], start, end, age) : const [];

NumberSections pinnacleSections(int n, int start, int? end, int age) =>
    n >= 1 && n <= 9 ? _phase(_pinnacles[n - 1], start, end, age) : const [];

// Title, what it is about, exercise. Index 0 to 8.
const _challenges = [
  (
    'Freie Wahl',
    'Hier gibt die Numerologie kein Thema vor. Du setzt es selbst.',
    'Schreib auf, was du gerade lernen willst. Ein Satz reicht.',
  ),
  (
    'Für dich einstehen',
    'Andere reden gern mit, wenn es um dein Leben geht.',
    'Sag heute einmal freundlich Nein.',
  ),
  (
    'Nicht alles persönlich nehmen',
    'Ein falsches Wort beschäftigt dich lange.',
    'Frag nach, wie es gemeint war, statt zu grübeln.',
  ),
  (
    'Den Mund aufmachen',
    'Du behältst Wichtiges oft für dich.',
    'Sprich einen Gedanken aus, den du sonst für dich behältst.',
  ),
  (
    'Dranbleiben',
    'Anfangen fällt dir leicht, weitermachen nicht immer.',
    'Such dir eine Aufgabe von zehn Minuten und mach sie eine Woche lang '
        'jeden Tag.',
  ),
  (
    'Gut mit Veränderung umgehen',
    'Mal hältst du zu lange fest, mal bist du zu schnell weg.',
    'Schlaf vor einer Veränderung zwei Nächte darüber. Dann entscheide.',
  ),
  (
    'Grenzen setzen',
    'Du übernimmst mehr, als du tragen kannst.',
    'Gib eine Aufgabe zurück, die nicht deine ist.',
  ),
  (
    'Vertrauen',
    'Du prüfst genau und lässt wenige Menschen nah an dich heran.',
    'Erzähl einem Menschen, dem du vertraust, etwas Persönliches.',
  ),
  (
    'Mit Geld und Einfluss umgehen',
    'Erfolg ist dir sehr wichtig oder eher unangenehm.',
    'Schreib auf, wofür dir Geld wirklich wichtig ist.',
  ),
];

String challengeTitle(int n) => n >= 0 && n <= 8 ? _challenges[n].$1 : '';

NumberSections challengeSections(int n) => n >= 0 && n <= 8
    ? [('Darum geht es', _challenges[n].$2), ('Übung', _challenges[n].$3)]
    : const [];

// Title, gift, what to watch, step.
const _masters = {
  11: (
    'Feines Gespür',
    'Du merkst Stimmungen und Zusammenhänge oft früher als andere.',
    'Viele Eindrücke machen müde. Schlaf und Bewegung helfen.',
    'Schreib heute einen Einfall auf, statt ihn gleich wieder zu verwerfen.',
  ),
  22: (
    'Große Ideen umsetzen',
    'Du kannst weit denken und trotzdem praktisch bleiben.',
    'Ein großes Ziel kann lähmen. Schau nur auf den nächsten Schritt.',
    'Nimm eine große Idee und schreib den kleinsten ersten Schritt dazu.',
  ),
  33: (
    'Wissen und Wärme weitergeben',
    'Menschen lernen gern von dir, weil du geduldig bist.',
    'Du musst dich nicht aufopfern, um wichtig zu sein.',
    'Erklär jemandem etwas, das du gut kannst, und mach danach eine Pause.',
  ),
};

String masterTitle(int n) => _masters[n]?.$1 ?? '';

NumberSections masterSections(int n) {
  final t = _masters[n];
  return t == null
      ? const []
      : [
          ('Deine Gabe', t.$2),
          ('Achte darauf', t.$3),
          ('Ein Schritt', t.$4),
          (
            'Grundzahl',
            'Die $n ist eine verstärkte ${NumerologyEngine.reduceMaster(n)}. '
                'Beide Bedeutungen gehören zu dir.',
          ),
        ];
}

// ── your numbers together ──

const _traits = [
  'will selbst entscheiden',
  'sucht Nähe',
  'will sich zeigen',
  'mag feste Abläufe',
  'mag Abwechslung',
  'kümmert sich gern',
  'braucht Ruhe',
  'will Ergebnisse sehen',
  'denkt an alle',
];

/// What life path and soul number do to each other, and what helps. The key is
/// the smaller number times ten plus the larger one.
const _together = {
  11: (
    'Das ist viel eigener Wille.',
    'Frag auch einmal nach Rat, bevor du dich entscheidest.',
  ),
  12: (
    'Du willst vorangehen und dabei niemanden verlieren.',
    'Sag zuerst, was du vorhast, und frag dann, wer mitkommt.',
  ),
  13: (
    'Das passt: Du hast Ideen und den Mut, sie zu zeigen.',
    'Such dir eine aus, bevor die nächste kommt.',
  ),
  14: (
    'Du willst schnell los und es trotzdem ordentlich machen.',
    'Schreib den Plan auf eine halbe Seite und fang dann an.',
  ),
  15: (
    'Das passt, und beides drängt nach vorn.',
    'Halte dir jede Woche einen Abend frei, an dem nichts passieren muss.',
  ),
  16: (
    'Du willst frei sein und trotzdem gebraucht werden.',
    'Trenn es: feste Zeiten für andere und feste Zeiten für dich.',
  ),
  17: (
    'Du handelst gern und denkst gern lange nach.',
    'Gib dem Nachdenken ein Ende: einen Tag, an dem du entscheidest.',
  ),
  18: (
    'Das ist viel Antrieb in eine Richtung.',
    'Lass dir von jemandem ehrlich sagen, wann du zu schnell wirst.',
  ),
  19: (
    'Du willst deinen eigenen Weg gehen, und er soll anderen nützen.',
    'Frag dich bei neuen Vorhaben: Wem hilft das außer mir?',
  ),
  22: (
    'Dir liegt sehr viel an anderen Menschen.',
    'Üb kleine Entscheidungen, bei denen du niemanden fragst.',
  ),
  23: (
    'Das passt: Du bist gern unter Menschen.',
    'Erzähl nicht nur Lustiges, sondern auch, was dich bewegt.',
  ),
  24: (
    'Das passt: Beides sucht Verlässlichkeit.',
    'Mach mit Menschen, die dir wichtig sind, feste Zeiten aus.',
  ),
  25: (
    'Du willst nah sein und trotzdem weg können.',
    'Sag beim Gehen, wann du wiederkommst.',
  ),
  26: (
    'Das passt, aber es geht schnell nur noch um andere.',
    'Frag dich abends, was du heute für dich getan hast.',
  ),
  27: (
    'Du brauchst Menschen und brauchst Abstand von ihnen.',
    'Kündige deine Auszeit an, dann fühlt sich niemand weggeschickt.',
  ),
  28: (
    'Du willst Erfolg, aber nicht auf Kosten der Stimmung.',
    'Sprich Ärger früh an. Das hilft der Sache und den Menschen.',
  ),
  29: (
    'Das passt: Du hast für fast jeden ein offenes Ohr.',
    'Such dir aus, wem du zuhörst. Für alle reicht die Kraft nicht.',
  ),
  33: (
    'Dir fällt ständig etwas Neues ein.',
    'Such dir jemanden, der dich ans Fertigmachen erinnert.',
  ),
  34: (
    'Einfälle und feste Abläufe kommen sich manchmal in die Quere.',
    'Sammle Ideen in einem Heft und schau an einem festen Tag hinein.',
  ),
  35: (
    'Das passt: Langweilig wird es mit dir nicht.',
    'Mach eine Sache ganz fertig, bevor du drei neue beginnst.',
  ),
  36: (
    'Das passt: Du machst es anderen gern schön.',
    'Mach auch etwas Schönes, das nur für dich ist.',
  ),
  37: (
    'Du gehst gern hinaus und ziehst dich dann zurück.',
    'Plan nach einem vollen Tag einen ruhigen ein.',
  ),
  38: (
    'Du willst Spaß haben und etwas erreichen.',
    'Verbinde beides: Gib einem kreativen Vorhaben einen Termin.',
  ),
  39: (
    'Das passt: Du kannst andere für eine gute Sache begeistern.',
    'Fang mit einer kleinen Aktion an.',
  ),
  44: (
    'Ordnung gibt dir Halt.',
    'Lass jede Woche eine Sache ungeplant.',
  ),
  45: (
    'Das reibt sich manchmal.',
    'Lass den Morgen immer gleich und halte dir den Abend frei.',
  ),
  46: (
    'Das passt: Auf dich können sich alle verlassen.',
    'Verlass dich auch einmal auf andere.',
  ),
  47: (
    'Das passt: Du arbeitest gründlich und in Ruhe.',
    'Zeig deine Arbeit, bevor sie perfekt ist.',
  ),
  48: (
    'Das passt: Du hältst durch, bis etwas fertig ist.',
    'Trag Pausen genauso ein wie Termine.',
  ),
  49: (
    'Du willst das Große und brauchst das Überschaubare.',
    'Mach aus einem großen Anliegen eine Aufgabe für diese Woche.',
  ),
  55: (
    'Stillstand hältst du schwer aus.',
    'Behalte eine feste Gewohnheit, egal wo du bist.',
  ),
  56: (
    'Es zieht dich hinaus, und zu Hause wirst du gebraucht.',
    'Nimm die Menschen, die du magst, auf kleine Ausflüge mit.',
  ),
  57: (
    'Du willst viel erleben und es danach in Ruhe verstehen.',
    'Schreib nach einem vollen Tag drei Sätze auf.',
  ),
  58: (
    'Du willst frei sein und etwas aufbauen.',
    'Leg das Ziel fest und lass den Weg offen.',
  ),
  59: (
    'Das passt: Du bist neugierig auf Menschen.',
    'Halte Kontakt zu denen, die dich beeindruckt haben.',
  ),
  66: (
    'Du bist viel für andere da.',
    'Sag einmal in der Woche Nein.',
  ),
  67: (
    'Andere brauchen dich, und du brauchst Stille.',
    'Nimm dir zuerst deine ruhige Stunde. Danach hilfst du lieber.',
  ),
  68: (
    'Arbeit und Zuhause wollen beide viel von dir.',
    'Leg eine Uhrzeit fest, ab der die Arbeit ruht.',
  ),
  69: (
    'Das passt: Helfen liegt dir.',
    'Bring eine Zusage zu Ende, bevor du die nächste gibst.',
  ),
  77: (
    'Du kommst gut mit dir allein aus.',
    'Verabrede dich einmal in der Woche fest mit jemandem.',
  ),
  78: (
    'Du willst verstehen und du willst vorankommen.',
    'Frag dich beim Nachforschen, was du damit entscheiden willst.',
  ),
  79: (
    'Das passt: Du denkst tief und meinst es gut.',
    'Sprich mit jemandem darüber, statt es nur zu denken.',
  ),
  88: (
    'Leistung ist dir sehr wichtig.',
    'Mach einmal in der Woche etwas, das nichts bringen muss.',
  ),
  89: (
    'Du willst Erfolg, der auch anderen nützt.',
    'Leg fest, wie viel Zeit du im Monat verschenken willst.',
  ),
  99: (
    'Das Wohl anderer liegt dir sehr am Herzen.',
    'Hilf zuerst dort, wo du die Menschen kennst.',
  ),
};

/// The four core numbers read together. Empty if a number is missing, for
/// example for a name without Latin letters.
NumberSections togetherSections(
    int lifePath, int soul, int expression, int personality) {
  final a = NumerologyEngine.reduceMaster(lifePath);
  final b = NumerologyEngine.reduceMaster(soul);
  final pair = _together[a < b ? a * 10 + b : b * 10 + a];
  final talent = _of(_expression, expression);
  final look = _of(_personality, personality);
  if (pair == null || talent == null || look == null) return const [];
  return [
    (
      'Dein Weg und dein Wunsch',
      a == b
          ? 'Deine Lebenszahl $lifePath und deine Seelenzahl $soul sagen '
              'dasselbe: Beides ${_traits[a - 1]}. ${pair.$1}'
          : 'Deine Lebenszahl $lifePath ${_traits[a - 1]}. Deine Seelenzahl '
              '$soul ${_traits[b - 1]}. ${pair.$1}',
    ),
    ('Was hilft', pair.$2),
    ('Das bringst du mit', talent.$1),
    ('So wirkst du zuerst', 'Auf andere wirkst du ${look.$1}. ${look.$2}'),
  ];
}
