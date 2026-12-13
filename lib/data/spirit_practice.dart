// Texts and small matching rules of the Spirit practices. Works offline.

import 'mantras_extended.dart';

// ── Keywords ────────────────────────────────────────────────────────────────

final _notLetter = RegExp('[^a-zäöüß]+');

/// How many words of [text] fit to [keys]. A key with * fits to the beginning
/// of a word ("angst*": "Angstgefühl"), any other key only to the whole word.
int keywordHits(String text, List<String> keys) => text
    .toLowerCase()
    .split(_notLetter)
    .where((w) =>
        w.isNotEmpty &&
        keys.any((k) => k.endsWith('*')
            ? w.startsWith(k.substring(0, k.length - 1))
            : w == k))
    .length;

/// The places in [keys] that fit to [text], best first.
List<int> _matching(String text, List<List<String>> keys) {
  final hits = [for (final k in keys) keywordHits(text, k)];
  return [
    for (var i = 0; i < keys.length; i++)
      if (hits[i] > 0) i
  ]..sort((a, b) => hits[a] != hits[b] ? hits[b] - hits[a] : a - b);
}

// ── Days ────────────────────────────────────────────────────────────────────

/// "2026-12-07"
String dayKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Calendar days from [a] to [b], not disturbed by summer time.
int daysBetween(DateTime a, DateTime b) => DateTime.utc(b.year, b.month, b.day)
    .difference(DateTime.utc(a.year, a.month, a.day))
    .inDays;

/// Days in a row up to today, or up to yesterday while today is still open.
int practiceStreak(Iterable<String> days, DateTime now) {
  final done = days.toSet();
  var day = DateTime(now.year, now.month, now.day);
  if (!done.contains(dayKey(day))) {
    day = DateTime(day.year, day.month, day.day - 1);
  }
  var n = 0;
  while (done.contains(dayKey(day))) {
    n++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return n;
}

String daysText(int n) => n == 1 ? '1 Tag' : '$n Tage';

// ── Closing words ───────────────────────────────────────────────────────────

class PracticeWords {
  const PracticeWords(this.meaning, this.today, [this.question]);
  final String meaning;
  final String today;
  final String? question;
}

/// After a guided session, by its key.
const Map<String, PracticeWords> guidedWords = {
  'atem': PracticeWords(
    'Du hast geübt, beim Atem zu bleiben. Dass Gedanken dazwischenkommen, '
        'gehört dazu. Das Zurückkommen ist die Übung.',
    'Nimm vor der nächsten Nachricht, die du öffnest, drei ruhige Atemzüge.',
    'Wo hast du deinen Atem am deutlichsten gespürt?',
  ),
  'herz': PracticeWords(
    'Du hast dir und anderen etwas Gutes gewünscht. Solche Wünsche machen es '
        'leichter, freundlich zu bleiben.',
    'Schick einem Menschen, an den du gedacht hast, eine kurze Nachricht.',
    'Bei wem fiel dir der gute Wunsch leicht, bei wem schwer?',
  ),
  'berg': PracticeWords(
    'Du hast geübt, ruhig zu bleiben, während sich um dich herum etwas ändert.',
    'Stell heute einmal beide Füße fest auf den Boden, bevor du antwortest.',
    'Wo brauchst du diese Standfestigkeit gerade?',
  ),
  'vergebung': PracticeWords(
    'Du hast dir etwas Schweres angeschaut. Vergeben heißt nicht gutheißen, '
        'und es muss nicht heute fertig sein.',
    'Schreib einen Satz auf, den du nicht abschickst.',
    'Was darf heute ein kleines Stück leichter werden?',
  ),
  'dank': PracticeWords(
    'Du hast auf das geschaut, was schon da ist. Das übersieht man im Alltag '
        'schnell.',
    'Sag heute einem Menschen für etwas Bestimmtes danke.',
    'Wofür bist du heute dankbar?',
  ),
  'einschlafen': PracticeWords(
    'Du hast dem Tag ein Ende gesetzt. Auch wer nur ruhig daliegt, erholt sich.',
    'Leg das Handy heute eine halbe Stunde vor dem Schlafen weg.',
    'Was möchtest du morgen nicht mehr mit ins Bett nehmen?',
  ),
  'morgen': PracticeWords(
    'Du hast den Tag selbst begonnen, statt gleich loszurennen.',
    'Schreib die eine Sache auf einen Zettel und leg ihn dorthin, wo du ihn siehst.',
    'Was soll heute Abend gut gewesen sein?',
  ),
  'pause': PracticeWords(
    'Drei Minuten reichen oft, um wieder klar zu denken.',
    'Stell dir für morgen eine feste Uhrzeit für diese Pause.',
    'Woran merkst du, dass du eine Pause brauchst?',
  ),
  'gehen': PracticeWords(
    'Du hast beim Gehen geübt, bei einer Sache zu bleiben.',
    'Geh heute einen bekannten Weg ohne Handy.',
    'Was ist dir unterwegs aufgefallen, das sonst untergeht?',
  ),
  'hoeren': PracticeWords(
    'Du hast zugehört, ohne gleich zu urteilen. Das hilft auch in Gesprächen.',
    'Lass heute jemanden ganz ausreden, bevor du antwortest.',
    'Welches Geräusch hättest du sonst nie bemerkt?',
  ),
  'wurzeln': PracticeWords(
    'Du hast dir in Gedanken festen Boden verschafft. Das hilft, wenn vieles zugleich auf dich einprasselt.',
    'Geh heute ein paar Schritte barfuß, wenn es möglich ist.',
    'Was gibt dir in deinem Leben Halt?',
  ),
  'kerze': PracticeWords(
    'Du hast den Blick an einer Stelle ruhen lassen. Im Yoga heißt diese Übung Trataka.',
    'Zünde heute beim Essen eine Kerze an und lass das Handy im Nebenraum.',
    'Wie lange blieb dein Blick bei der Flamme, bevor die Gedanken kamen?',
  ),
  'see': PracticeWords(
    'Du hast geübt zu warten, statt gegen die Unruhe zu kämpfen.',
    'Schlaf eine Nacht über die Frage, die dich gerade umtreibt.',
    'Was hast du auf dem Grund des Sees gesehen?',
  ),
  'schwer': PracticeWords(
    'Du hast hingeschaut, statt es wegzuschieben. Das kostet Kraft.',
    'Ruf heute einen Menschen an, dem du vertraust. Die Telefonseelsorge erreichst du Tag und Nacht kostenlos unter 0800 1110111.',
    'Was hat dir früher schon einmal geholfen?',
  ),
  'abend': PracticeWords(
    'Wer den Tag kurz anschaut, nimmt ihn seltener mit ins Bett.',
    'Schreib den einen guten Moment in dein Tagebuch.',
    'Für welchen Moment von heute bist du dankbar?',
  ),
  'entscheidung': PracticeWords(
    'Du hast beide Wege einmal ausprobiert, ohne einen zu gehen.',
    'Schreib zu jedem Weg auf, was du noch nicht weißt, und frag nach.',
    'Bei welchem Bild konntest du leichter atmen?',
  ),
  'sterne': PracticeWords(
    'Du hast deine Sorgen neben etwas sehr Großes gestellt.',
    'Geh heute Abend kurz vor die Tür und such drei Sterne.',
    'Was wird kleiner, wenn du es von weit weg ansiehst?',
  ),
  'koerper': PracticeWords(
    'Du hast deinem Körper einmal in Ruhe zugehört. Oft merkt man erst so, '
        'wo man anspannt.',
    'Lockere heute dreimal bewusst Kiefer und Schultern.',
    'Welche Stelle in deinem Körper wollte am meisten Aufmerksamkeit?',
  ),
};

/// After an exercise of "Erdung", by its name.
const Map<String, PracticeWords> groundingWords = {
  'Barfuß laufen': PracticeWords(
    'Deine Füße haben heute mehr gespürt als sonst. Das holt die '
        'Aufmerksamkeit aus dem Kopf in den Körper.',
    'Zieh zu Hause für eine Viertelstunde die Schuhe aus.',
  ),
  '4-7-8 Atemübung': PracticeWords(
    'Du hast länger aus- als eingeatmet. Viele Menschen werden dabei ruhiger.',
    'Mach vor dem Einschlafen noch einmal vier Runden.',
  ),
  'Baum-Meditation': PracticeWords(
    'Du hast dich an etwas angelehnt, das schon lange dort steht. Anlehnen '
        'ist erlaubt.',
    'Such dir einen Baum auf deinem Weg aus, den du wieder besuchst.',
  ),
  'Körper-Scan': PracticeWords(
    'Du weißt jetzt besser, wo du gerade fest und wo du locker bist.',
    'Gib der angespanntesten Stelle heute etwas Wärme oder Bewegung.',
  ),
  'Natur-Atemzug': PracticeWords(
    'Du hast gerochen und geatmet, statt zu grübeln. So kommst du schnell im '
        'Moment an.',
    'Öffne heute Abend das Fenster und atme zehnmal ruhig.',
  ),
  'Stein-Meditation': PracticeWords(
    'Etwas Schweres in der Hand gibt deiner Aufmerksamkeit einen festen Ort.',
    'Steck den Stein in deine Jacke und fass ihn heute dreimal an.',
  ),
  'Wasser-Erdung': PracticeWords(
    'Das Wasser hat dich ganz in deine Füße gebracht.',
    'Trockne deine Füße gut ab und zieh warme Socken an.',
  ),
  '5-4-3-2-1-Übung': PracticeWords(
    'Du hast deine Sinne der Reihe nach benutzt. Dabei wird Grübeln oft '
        'leiser.',
    'Merk dir die Reihenfolge, damit du sie unterwegs ohne Handy kannst.',
  ),
  'Waldbaden': PracticeWords(
    'Du bist ohne Ziel gegangen. Das ist selten und tut gut.',
    'Such dir schon jetzt einen Tag für den nächsten Waldgang aus.',
  ),
  'Hände in die Erde': PracticeWords(
    'Du hast mit den Händen gearbeitet und siehst, was du geschafft hast.',
    'Gib deiner Pflanze einen Platz, an dem du sie jeden Tag siehst.',
  ),
};

// ── Frequencies ─────────────────────────────────────────────────────────────

class FrequencyGoal {
  const FrequencyGoal(this.label, this.presetId, this.habit, this.today);
  final String label;
  final String presetId;

  /// What people use the tone for, not what it does.
  final String habit;
  final String today;
}

const List<FrequencyGoal> frequencyGoals = [
  FrequencyGoal('Ruhe', 'planet_earth', 'Viele hören das zum Ruhigwerden.',
      'Setz dich hin, leg das Handy weg und hör fünf Minuten nur zu.'),
  FrequencyGoal(
      'Schlaf',
      'solfeggio_174',
      'Viele hören das leise beim Einschlafen.',
      'Stell den Ton leise und lass ihn nach 20 Minuten von selbst ausgehen.'),
  FrequencyGoal('Fokus', 'binaural_beta', 'Viele hören das beim Arbeiten.',
      'Nimm dir für 20 Minuten genau eine Aufgabe vor.'),
  FrequencyGoal(
      'Meditation',
      'binaural_theta',
      'Viele hören das beim Meditieren.',
      'Setz dich für 10 Minuten hin und zähl deine Atemzüge bis zehn.'),
  FrequencyGoal(
      'Loslassen',
      'solfeggio_396',
      'Viele hören das, wenn sie etwas loslassen möchten.',
      'Schreib auf einen Zettel, was du heute nicht mehr mitnimmst.'),
  FrequencyGoal(
      'Neuanfang',
      'solfeggio_417',
      'Viele hören das, wenn etwas Neues beginnt.',
      'Mach heute den kleinsten ersten Schritt, der dir einfällt.'),
  FrequencyGoal(
      'Liebe',
      'solfeggio_528',
      'Viele hören das, wenn sie an liebe Menschen denken.',
      'Sag heute jemandem, was du an ihm magst.'),
];

// ── Mantras ─────────────────────────────────────────────────────────────────

/// Chosen on another page; Mantra-Praxis takes it once at its start.
MantraEntry? mantraToPractice;

class MantraTheme {
  const MantraTheme(this.label, this.mantraId, this.meaning, this.today);
  final String label;
  final String mantraId;
  final String meaning;
  final String today;
}

const _durga = MantraEntry(
  id: 'om-dum',
  sanskrit: 'ॐ दुं दुर्गायै नमः',
  translit: 'Om Dum Durgayei Namaha',
  pronunciation: 'Om Dum Dur-ga-jei Na-ma-ha',
  simpleTranslation: 'Verneigung vor Durga',
  beginnerExplanation: 'Durga steht in Indien für Mut und Schutz. Sprich das '
      'Mantra im Stehen, laut und in deinem eigenen Tempo.',
  effects: ['Mut', 'Schutz'],
  situations: ['Vor einer schwierigen Aufgabe'],
  recommendedReps: 27,
);

const List<MantraTheme> mantraThemes = [
  MantraTheme(
      'Ruhe',
      'shanti',
      'Shanti heißt Frieden. Du sagst es dreimal und lässt jedes Mal etwas '
          'mehr los.',
      'Sprich es neunmal leise, beim Ausatmen.'),
  MantraTheme(
      'Schlaf',
      'soham',
      'So Ham folgt deinem Atem. Du musst nichts tun und darfst dabei '
          'einschlafen.',
      'Denk im Bett beim Einatmen „So“ und beim Ausatmen „Ham“.'),
  MantraTheme(
      'Schutz',
      'om-tare',
      'Tara steht in Tibet für schnelle Hilfe. Das Mantra erinnert dich, dass '
          'du um Hilfe bitten darfst.',
      'Sprich es neunmal, bevor du aus dem Haus gehst.'),
  MantraTheme(
      'Neuanfang',
      'ganapati',
      'Ganesha steht für einen guten Anfang. Das Mantra gibt deinem Beginn '
          'einen festen Moment.',
      'Sprich es neunmal und fang dann sofort mit dem ersten Schritt an.'),
  MantraTheme(
      'Mut',
      'om-dum',
      'Durga steht für Mut. Mut heißt, den Schritt zu tun, auch wenn das Herz '
          'klopft.',
      'Stell dich aufrecht hin und sprich es neunmal laut.'),
  MantraTheme(
      'Liebe',
      'manipadme',
      'Dieses Mantra steht für Mitgefühl, mit anderen und mit dir selbst.',
      'Denk bei jeder Wiederholung an einen Menschen, einmal auch an dich.'),
  MantraTheme(
      'Loslassen',
      'omnamahshivaya',
      'Shiva steht für Wandel. Etwas darf enden, damit Platz entsteht.',
      'Sprich es neunmal und wirf danach eine Sache weg, die du nicht mehr '
          'brauchst.'),
  MantraTheme(
      'Klarheit',
      'gayatri',
      'Das Gayatri-Mantra bittet um Licht für den Geist. Es passt gut zum '
          'Morgen.',
      'Lies die Aussprache laut mit und übe heute nur den ersten Teil.'),
  MantraTheme(
      'Selbstvertrauen',
      'sat-nam',
      'Sat Nam erinnert dich daran, echt zu sein, statt perfekt.',
      'Sprich es neunmal vor dem Spiegel.'),
  MantraTheme(
      'Dankbarkeit',
      'om-shrim',
      'Lakshmi steht für Fülle. Das Mantra lenkt den Blick auf das, was schon '
          'da ist.',
      'Nenn nach jeder dritten Wiederholung etwas, wofür du dankbar bist.'),
  MantraTheme('Freude', 'wahe-guru', 'Wahe Guru ist ein Ausruf des Staunens.',
      'Sprich es draußen neunmal und such dabei etwas Schönes.'),
];

MantraEntry mantraOf(MantraTheme theme) =>
    [...mantraLibrary, _durga].firstWhere((m) => m.id == theme.mantraId);

// ── Affirmations ────────────────────────────────────────────────────────────

class AffirmationTopic {
  const AffirmationTopic(this.label, this.keys, this.sentences, this.today);

  /// Follows "Dein Thema ist gerade:".
  final String label;
  final List<String> keys;
  final List<String> sentences;
  final String today;
}

const List<AffirmationTopic> affirmationTopics = [
  AffirmationTopic(
      'Angst oder Sorge',
      [
        'angst*', 'ängst*', 'sorge*', 'panik*', 'furcht*', 'fürcht*',
        'nervös*', //
        'unsicher*',
      ],
      [
        'Ich darf Angst haben und trotzdem einen kleinen Schritt gehen.',
        'Ich atme aus und spüre den Boden unter mir.',
        'Ich muss heute nicht alles lösen.',
        'Ich darf um Hilfe bitten.',
      ],
      'Schreib deine Sorge in einem Satz auf und darunter, was du davon '
          'beeinflussen kannst.'),
  AffirmationTopic(
      'Stress',
      [
        'stress*', 'gestresst*', 'überforder*', 'druck', 'hektik',
        'hektisch*', //
        'zuviel', 'erschöpf*', 'müde', 'burnout*', 'termin*',
      ],
      [
        'Ich mache eins nach dem anderen.',
        'Ich darf eine Pause machen, bevor alles fertig ist.',
        'Ich sage heute zu einer Sache Nein.',
        'Ich bin mehr als meine Aufgabenliste.',
      ],
      'Streich eine Sache von deiner Liste, die bis morgen warten kann.'),
  AffirmationTopic(
      'Schlaf und Grübeln',
      [
        'schlaf*', 'einschlaf*', 'nacht', 'nachts', 'grübel*', 'grübl*',
        'wach', //
        'gedankenkarussell',
      ],
      [
        'Ich darf diesen Tag jetzt ablegen.',
        'Ich muss nicht schlafen, ich darf einfach ruhen.',
        'Ich lasse meine Gedanken vorbeiziehen wie Wolken.',
        'Ich bin für heute fertig.',
      ],
      'Leg einen Zettel neben das Bett und schreib auf, was bis morgen warten '
          'darf.'),
  AffirmationTopic(
      'Streit oder Wut',
      [
        'streit*', 'gestritten', 'konflikt*', 'wut', 'wütend*', 'ärger*', //
        'zorn*', 'sauer', 'beleidigt',
      ],
      [
        'Ich darf wütend sein und trotzdem fair bleiben.',
        'Ich höre zu, bevor ich antworte.',
        'Ich sage, was ich brauche, ohne anzugreifen.',
        'Ich muss nicht recht haben, um ruhig zu werden.',
      ],
      'Schreib einen Satz, der mit „Ich wünsche mir“ beginnt, und sag ihn, '
          'wenn du ruhig bist.'),
  AffirmationTopic(
      'Trauer oder Abschied',
      [
        'trauer*', 'traurig*', 'verlust*', 'verloren', 'gestorben', 'tod', //
        'abschied*', 'trennung*', 'getrennt', 'liebeskummer', 'vermiss*',
      ],
      [
        'Ich darf traurig sein, so lange es dauert.',
        'Ich trage die Liebe weiter, auch wenn sich etwas verändert hat.',
        'Ich muss heute nicht stark sein.',
        'Ich darf auch wieder lachen.',
      ],
      'Erzähl heute einem Menschen eine schöne Erinnerung.'),
  AffirmationTopic(
      'Einsamkeit',
      [
        'einsam*', 'allein', 'alleine', 'niemand', 'freunde',
        'ausgeschlossen', //
      ],
      [
        'Ich bin es wert, dass sich jemand bei mir meldet.',
        'Ich darf den ersten Schritt machen.',
        'Ich bin mir selbst gute Gesellschaft.',
        'Ich lasse heute einen Menschen ein Stück näher.',
      ],
      'Schreib einem Menschen, von dem du lange nichts gehört hast.'),
  AffirmationTopic(
      'Zweifel an dir',
      [
        'selbstzweifel*', 'zweifel*', 'zweifl*', 'wertlos*', 'hässlich*', //
        'versag*', 'schäm*', 'scham', 'schuldgefühl*', 'selbstwert*', 'dumm',
      ],
      [
        'Ich bin gut genug, auch an Tagen wie heute.',
        'Ich spreche mit mir wie mit einem guten Freund.',
        'Ich darf Fehler machen und daraus lernen.',
        'Ich habe schon mehr geschafft, als ich mir oft zutraue.',
      ],
      'Schreib drei Dinge auf, die du diese Woche gut gemacht hast.'),
  AffirmationTopic(
      'Arbeit oder Prüfung',
      [
        'arbeit*', 'job*', 'chef*', 'kolleg*', 'prüfung*', 'schule*', 'uni', //
        'test', 'bewerbung*', 'vorstellungsgespräch*', 'studium', 'lernen',
        'konzentr*', 'präsentation*',
      ],
      [
        'Ich bin vorbereitet und darf nachfragen.',
        'Ich beginne mit dem Wichtigsten.',
        'Ich zeige, was ich kann, mehr muss ich heute nicht.',
        'Ich bleibe ruhig, auch wenn mir kurz nichts einfällt.',
      ],
      'Stell dir einen Wecker auf 20 Minuten und fang mit dem ersten Teil '
          'an.'),
  AffirmationTopic(
      'Geld',
      [
        'geld*', 'schulden', 'miete', 'rechnung*', 'bezahlen', 'pleite', //
        'finanz*',
      ],
      [
        'Ich schaue meine Zahlen ruhig an.',
        'Ich darf um Rat fragen.',
        'Ich bin mehr wert als mein Kontostand.',
        'Ich treffe heute eine kluge kleine Entscheidung.',
      ],
      'Öffne heute einen Brief oder eine Rechnung, die du vor dir '
          'herschiebst.'),
  AffirmationTopic(
      'Krankheit oder Schmerz',
      [
        'krank*', 'schmerz*', 'operation*', 'arzt', 'ärztin', 'diagnose*', //
        'gesund*', 'therapie*',
      ],
      [
        'Ich darf mir heute mehr Ruhe geben.',
        'Ich bin geduldig mit meinem Körper.',
        'Ich darf Hilfe annehmen.',
        'Ich bin mehr als meine Krankheit.',
      ],
      'Schreib die Fragen auf, die du beim nächsten Arzttermin stellen '
          'willst.'),
  AffirmationTopic(
      'Neuanfang',
      [
        'neuanfang*', 'neu', 'neue', 'neuer', 'neues', 'neuen', 'umzug*', //
        'beginn*', 'anfang*', 'veränder*', 'entscheid*', 'kündig*',
      ],
      [
        'Ich darf neu anfangen, auch ohne fertigen Plan.',
        'Ich nehme mit, was mir guttut.',
        'Ich gehe einen Schritt, dann den nächsten.',
        'Ich vertraue meiner Entscheidung.',
      ],
      'Mach heute einen ersten Schritt, der nicht länger als zehn Minuten '
          'dauert.'),
  AffirmationTopic(
      'Familie oder Partnerschaft',
      [
        'familie*', 'kind', 'kinder*', 'mutter*', 'vater*', 'eltern*', //
        'partner*', 'beziehung*', 'ehe', 'mann', 'frau', 'freund', 'freundin',
        'tochter', 'sohn', 'schwester', 'bruder',
      ],
      [
        'Ich darf lieben und trotzdem Grenzen haben.',
        'Ich muss nicht für alle alles sein.',
        'Ich nehme mir Zeit für ein echtes Gespräch.',
        'Ich sehe heute, was der andere gut macht.',
      ],
      'Nimm dir heute zehn Minuten ohne Handy für einen Menschen, der dir '
          'wichtig ist.'),
];

/// Fitting topics for what the user typed, best first.
List<AffirmationTopic> affirmationsFor(String text) => [
      for (final i
          in _matching(text, [for (final t in affirmationTopics) t.keys]))
        affirmationTopics[i]
    ];

/// Words that call for a person to talk to, not for a sentence to repeat.
bool needsHelpNow(String text) {
  final t = text.toLowerCase().split(_notLetter).join(' ');
  return keywordHits(t, const [
            'suizid*', 'selbstmord*', 'umbringen', 'umzubringen', //
            'selbstverletz*', 'ritzen',
          ]) >
          0 ||
      const [
        'nicht mehr leben', 'will sterben', 'sterben will', //
        'möchte sterben', 'sterben möchte', 'leben beenden',
        'das leben nehmen', 'mir etwas antun', 'mir was antun',
      ].any(t.contains);
}

const String helpNowText =
    'Das klingt sehr schwer. Sprich bitte jetzt mit einem Menschen. Die '
    'Telefonseelsorge ist Tag und Nacht kostenlos da: in Deutschland '
    '0800 1110111, in Österreich 142. In der Schweiz erreichst du die '
    'Dargebotene Hand unter 143. In akuter Gefahr ruf 112 an.';

// ── Bind rune ───────────────────────────────────────────────────────────────

class RuneWish {
  const RuneWish(this.label, this.keys, this.runes, this.today);
  final String label;
  final List<String> keys;

  /// Names of two runes, the stronger match first.
  final List<String> runes;
  final String today;
}

const List<RuneWish> runeWishes = [
  RuneWish(
      'Schutz',
      [
        'schutz*', 'schütz*', 'beschütz*', 'sicher*', 'angst*', 'behüt*', //
        'gefahr*',
      ],
      ['Algiz', 'Thurisaz'],
      'Sag heute einmal klar Nein, wo du Nein meinst.'),
  RuneWish(
      'Reise',
      [
        'reise*', 'fahrt*', 'urlaub*', 'weg', 'unterwegs', 'umzug*', 'flug*', //
      ],
      ['Raidho', 'Ehwaz'],
      'Bereite heute einen Teil deines Weges vor.'),
  RuneWish(
      'Liebe',
      [
        'liebe*', 'partner*', 'beziehung*', 'ehe', 'hochzeit*', //
        'freundschaft*', 'versöhn*',
      ],
      ['Gebo', 'Wunjo'],
      'Schenk heute jemandem zehn Minuten echte Zeit.'),
  RuneWish(
      'Mut',
      [
        'mut', 'mutig*', 'stark*', 'stärke', 'selbstvertrauen', 'gerecht*', //
        'durchsetz*', 'prüfung*',
      ],
      ['Tiwaz', 'Uruz'],
      'Tu heute eine kleine Sache, die du aufschiebst.'),
  RuneWish(
      'Geld und Wohlstand',
      [
        'geld*', 'reich*', 'wohlstand*', 'fülle', 'verdienst*', 'finanz*', //
      ],
      ['Fehu', 'Jera'],
      'Schreib heute auf, wofür du Geld ausgibst.'),
  RuneWish(
      'Arbeit und Erfolg',
      [
        'arbeit*', 'job*', 'beruf*', 'erfolg*', 'ziel*', 'sieg*', 'gewinn*', //
      ],
      ['Sowilo', 'Fehu'],
      'Nimm dir heute die eine Aufgabe vor, die am meisten zählt.'),
  RuneWish(
      'Gesundheit und Kraft',
      [
        'gesund*', 'heil*', 'kraft*', 'energie*', 'krank*', 'erhol*', //
      ],
      ['Uruz', 'Berkano'],
      'Geh heute eine Viertelstunde an die Luft.'),
  RuneWish(
      'Neuanfang',
      [
        'neuanfang*', 'neu', 'neue', 'neuer', 'neues', 'neuen', 'anfang*', //
        'beginn*', 'veränder*', 'wandel*', 'loslass*',
      ],
      ['Dagaz', 'Berkano'],
      'Räum heute etwas weg, das zum Alten gehört.'),
  RuneWish(
      'Ruhe und Geduld',
      [
        'ruhe', 'ruhig*', 'geduld*', 'gelassen*', 'frieden*', 'schlaf*', //
        'stress*',
      ],
      ['Isa', 'Ingwaz'],
      'Setz dich heute fünf Minuten hin, ohne etwas zu tun.'),
  RuneWish(
      'Klarheit',
      [
        'klar*', 'entscheid*', 'wissen', 'lernen', 'verstehen', 'idee*', //
        'kreativ*', 'intuition*',
      ],
      ['Kenaz', 'Ansuz'],
      'Schreib deine Frage auf und lass sie bis morgen liegen.'),
  RuneWish(
      'Familie und Zuhause',
      [
        'familie*', 'heim*', 'zuhause', 'haus*', 'wohnung*', 'kind',
        'kinder*', //
        'ahnen*', 'eltern*',
      ],
      ['Othala', 'Mannaz'],
      'Ruf heute jemanden aus deiner Familie an.'),
  RuneWish(
      'Freude',
      [
        'freude*', 'glück*', 'froh*', 'lachen', 'harmonie*', //
      ],
      ['Wunjo', 'Sowilo'],
      'Mach heute eine Sache, nur weil sie dir Spaß macht.'),
];

/// Two runes for one matching wish, three for more. Empty without a match.
List<String> runesForWish(String wish) {
  final found = _matching(wish, [for (final w in runeWishes) w.keys]);
  return {for (final i in found) ...runeWishes[i].runes}
      .take(found.length > 1 ? 3 : 2)
      .toList();
}

/// The wish that fits best to [runes], null if none shares a rune.
RuneWish? wishOfRunes(Iterable<String> runes) {
  int fit(RuneWish w) => w.runes.where(runes.contains).length;
  final best = runeWishes.reduce((a, b) => fit(b) > fit(a) ? b : a);
  return fit(best) == 0 ? null : best;
}

// ── Galdr ───────────────────────────────────────────────────────────────────

/// Rune sounds written so that a German voice speaks long vowels.
const Map<String, String> galdrSpoken = {
  'Fehu': 'Feh, huh',
  'Uruz': 'Uh, ruhs',
  'Thurisaz': 'Tuh, rih, sahs',
  'Ansuz': 'Ahn, suhs',
  'Raidho': 'Rai, doh',
  'Kenaz': 'Keh, nahs',
  'Gebo': 'Geh, boh',
  'Wunjo': 'Wunn, joh',
  'Hagalaz': 'Hah, gah, lahs',
  'Nauthiz': 'Nau, tihs',
  'Isa': 'Ih, sah',
  'Jera': 'Jeh, rah',
  'Eihwaz': 'Ei, wahs',
  'Perthro': 'Pehr, troh',
  'Algiz': 'Ahl, gihs',
  'Sowilo': 'Soh, wih, loh',
  'Tiwaz': 'Tih, wahs',
  'Berkano': 'Behr, kah, noh',
  'Ehwaz': 'Eh, wahs',
  'Mannaz': 'Mann, nahs',
  'Laguz': 'Lah, guhs',
  'Ingwaz': 'Ing, wahs',
  'Dagaz': 'Dah, gahs',
  'Othala': 'Oh, tah, lah',
};

// ── Yoga ────────────────────────────────────────────────────────────────────

class YogaGoal {
  const YogaGoal(this.label, this.poses, this.flow, this.words);
  final String label;

  /// German names from the list of poses.
  final List<String> poses;

  /// Short sequence, easy poses only.
  final List<String> flow;
  final PracticeWords words;
}

/// Poses that are done on both sides.
const Set<String> yogaBothSides = {
  'Baum-Haltung',
  'Krieger 1',
  'Krieger 2',
  'Tiefer Ausfallschritt',
  'Liegende Drehung',
};

const List<YogaGoal> yogaGoals = [
  YogaGoal(
      'Ruhe',
      [
        'Kind-Haltung', 'Leichenstellung', 'Stehende Vorbeuge', //
        'Sitzende Vorbeuge', 'Beine an der Wand', 'Schneidersitz',
        'Liegende Drehung', 'Glückliches Baby', 'Schmetterling', 'Katze-Kuh',
      ],
      [
        'Katze-Kuh', 'Kind-Haltung', 'Sitzende Vorbeuge', 'Liegende Drehung', //
        'Leichenstellung',
      ],
      PracticeWords(
        'Du hast deinem Körper gezeigt, dass er langsamer werden darf.',
        'Lass das Handy nach der Übung noch zehn Minuten liegen.',
        'Woran merkst du gerade, dass du ruhiger bist?',
      )),
  YogaGoal(
      'Wach werden',
      [
        'Berg-Haltung', 'Herabschauender Hund', 'Krieger 1', 'Krieger 2', //
        'Stehende Vorbeuge', 'Katze-Kuh', 'Kobra', 'Dreieck', 'Stuhl',
        'Tiefer Ausfallschritt',
      ],
      [
        'Berg-Haltung', 'Katze-Kuh', 'Herabschauender Hund', 'Krieger 1', //
        'Stehende Vorbeuge', 'Berg-Haltung',
      ],
      PracticeWords(
        'Dein Körper hat sich bewegt, bevor der Kopf losgelegt hat.',
        'Trink ein Glas Wasser und fang mit dem Wichtigsten an.',
      )),
  YogaGoal(
      'Rücken',
      [
        'Katze-Kuh', 'Kobra', 'Kind-Haltung', 'Schulterbrücke',
        'Heuschrecke', //
        'Liegende Drehung', 'Glückliches Baby', 'Herabschauender Hund',
        'Sitzende Vorbeuge', 'Drehsitz', 'Bogen', 'Stuhl',
      ],
      [
        'Katze-Kuh', 'Kobra', 'Kind-Haltung', 'Schulterbrücke', //
        'Liegende Drehung', 'Leichenstellung',
      ],
      PracticeWords(
        'Du hast deine Wirbelsäule in mehrere Richtungen bewegt. Beim Sitzen '
            'kommt das zu kurz.',
        'Steh heute jede Stunde einmal auf und streck dich.',
      )),
  YogaGoal(
      'Kraft',
      [
        'Brett', 'Seitstütz', 'Boot', 'Krieger 1', 'Krieger 2', 'Krieger 3', //
        'Stuhl', 'Heuschrecke', 'Krähe', 'Schulterbrücke',
        'Gestreckte Seitwinkelhaltung', 'Bogen', 'Schulterstand',
      ],
      [
        'Berg-Haltung', 'Stuhl', 'Krieger 2', 'Brett', 'Schulterbrücke', //
        'Kind-Haltung',
      ],
      PracticeWords(
        'Du hast gehalten, auch als es anstrengend wurde.',
        'Nimm heute einmal die Treppe und spür deine Beine.',
      )),
  YogaGoal(
      'Balance',
      [
        'Berg-Haltung', 'Baum-Haltung', 'Krieger 3', 'Adler', 'Tänzer',
        'Krähe', //
        'Krieger 2',
      ],
      [
        'Berg-Haltung', 'Baum-Haltung', 'Krieger 2', 'Berg-Haltung', //
      ],
      PracticeWords(
        'Wackeln gehört zur Balance. Du hast dich jedes Mal neu gefunden.',
        'Steh beim Zähneputzen abwechselnd auf einem Bein.',
        'Was bringt dich gerade aus dem Gleichgewicht?',
      )),
  YogaGoal(
      'Hüfte',
      [
        'Schmetterling', 'Taube', 'Tiefe Hocke', 'Tiefer Ausfallschritt', //
        'Glückliches Baby', 'Adler', 'Lotus-Sitz', 'Kopf-Knie-Haltung',
        'Schneidersitz',
      ],
      [
        'Katze-Kuh', 'Tiefer Ausfallschritt', 'Schmetterling', //
        'Glückliches Baby', 'Leichenstellung',
      ],
      PracticeWords(
        'Du hast deinen Hüften Raum gegeben. Vom vielen Sitzen werden sie '
            'eng.',
        'Setz dich heute einmal zehn Minuten auf den Boden statt aufs Sofa.',
      )),
];

// ── Transformation ──────────────────────────────────────────────────────────

class CheckInNote {
  const CheckInNote(this.meaning, this.today, this.tool);
  final String meaning;
  final String today;
  final String tool;
}

/// Name, step for today, tool.
const Map<String, List<String>> _areas = {
  'body': [
    'Körper',
    'Geh heute zehn Minuten spazieren oder streck dich durch.',
    'Yoga Asanas',
  ],
  'mind': [
    'Geist',
    'Mach heute zehn Minuten nichts, ohne Bildschirm.',
    'Meditation',
  ],
  'soul': [
    'Seele',
    'Tu heute eine Viertelstunde etwas, das dich freut.',
    'Mantras',
  ],
  'relations': [
    'Beziehungen',
    'Melde dich heute bei einem Menschen, der dir guttut.',
    'Affirmationen',
  ],
  'purpose': [
    'Berufung',
    'Schreib auf, welche Aufgabe dir diese Woche Sinn gegeben hat.',
    'Affirmationen',
  ],
};

/// One sentence and one step for a check-in with values from 1 to 10.
CheckInNote checkInNote(Map<String, int> now, [Map<String, int>? before]) {
  int value(String code) => now[code] ?? 5;
  final low = _areas.keys.reduce((a, b) => value(b) < value(a) ? b : a);
  final high = _areas.keys.reduce((a, b) => value(b) > value(a) ? b : a);
  final String meaning;
  if (value(low) == value(high)) {
    meaning = 'Alle fünf Bereiche stehen bei ${value(low)} von 10. Keiner '
        'drängt gerade mehr als die anderen.';
  } else {
    final last = before?[low];
    final change = last == null || last == value(low)
        ? ''
        : last < value(low)
            ? ' Er ist aber schon besser als beim letzten Mal.'
            : ' Beim letzten Mal stand er höher.';
    meaning = 'Am besten steht bei dir ${_areas[high]![0]} (${value(high)} '
        'von 10). Der Bereich ${_areas[low]![0]} braucht gerade am meisten '
        'Zuwendung (${value(low)} von 10).$change';
  }
  return CheckInNote(meaning, _areas[low]![1], _areas[low]![2]);
}

// ── Shamanic journey ────────────────────────────────────────────────────────

/// Drum beats per minute, as in the drum library, and the call back.
const Map<String, int> journeyBpm = {'lower': 180, 'middle': 210, 'upper': 240};
const int returnBpm = 300;

const _return =
    'Die Trommel wird schneller. Sie ruft dich zurück. Bedanke dich bei '
    'allem, was dir begegnet ist. Geh denselben Weg zurück, den du gekommen '
    'bist, in deinem eigenen Tempo. Spür wieder den Boden unter dir. Beweg '
    'deine Finger und deine Zehen. Atme tief ein. Wenn der Gong klingt, '
    'öffnest du die Augen.';

/// Five parts per world: entrance, way, meeting, message, return.
const Map<String, List<String>> builtInJourneys = {
  'lower': [
    'Leg dich bequem hin und schließe die Augen. Hör auf die Trommel. Stell '
        'dir einen Ort in der Natur vor, den du magst. Dort steht ein großer '
        'alter Baum. Zwischen seinen Wurzeln siehst du eine Öffnung, gerade '
        'groß genug für dich. Es riecht nach Erde. Wenn du bereit bist, geh '
        'hinein.',
    'Ein weicher Gang führt dich nach unten. Deine Hände streifen die Wurzeln '
        'an der Wand. Mit jedem Trommelschlag gehst du einen Schritt. Vor dir '
        'wird es heller. Du trittst hinaus in eine weite Landschaft. Schau '
        'dich um. Was wächst hier? Welche Tageszeit ist es? Was hörst du?',
    'In der Ferne bewegt sich etwas. Ein Tier kommt auf dich zu, ruhig und '
        'freundlich. Nimm das erste, das dir in den Sinn kommt, es muss kein '
        'großes sein. Schau, wie es sich bewegt. Schau in seine Augen. Frag '
        'es, ob es dich heute begleiten möchte. Geh ein Stück neben ihm her.',
    'Bleibt an einer ruhigen Stelle stehen. Stell jetzt deine Frage, leise in '
        'dir. Warte. Die Antwort kann ein Wort sein, ein Bild, eine Bewegung '
        'oder ein Gefühl. Du musst sie nicht sofort verstehen. Vielleicht '
        'zeigt dir das Tier etwas. Merk dir, was du siehst.',
    _return,
  ],
  'middle': [
    'Leg dich bequem hin und schließe die Augen. Hör auf die Trommel. Stell '
        'dir vor, du stehst vor deiner eigenen Haustür. Alles ist wie immer, '
        'nur stiller. Die Luft ist klar. Du gehst los, ohne Eile.',
    'Du gehst einen Weg, den du kennst. Heute siehst du mehr als sonst. Schau '
        'auf die Häuser, die Bäume, den Himmel. Mit jedem Trommelschlag gehst '
        'du einen Schritt. An einer Stelle zweigt ein Pfad ab, der dir noch '
        'nie aufgefallen ist. Folge ihm. Wohin führt er?',
    'Am Ende des Pfades steht eine Bank. Dort sitzt ein Mensch, der viel '
        'erlebt hat und freundlich schaut. Vielleicht kennst du ihn, '
        'vielleicht nicht. Er rückt ein Stück zur Seite. Setz dich zu ihm. '
        'Spür, wie es ist, einfach neben ihm zu sitzen.',
    'Erzähl ihm, was dich gerade beschäftigt, leise in dir. Er hört zu und '
        'unterbricht dich nicht. Dann sagt er einen einzigen Satz oder zeigt '
        'auf etwas. Was ist es? Lass dir Zeit. Wenn nichts kommt, ist auch '
        'die Stille eine Antwort.',
    _return,
  ],
  'upper': [
    'Leg dich bequem hin und schließe die Augen. Hör auf die Trommel. Stell '
        'dir einen hohen Berg vor, früh am Morgen. Ein sicherer Weg führt '
        'nach oben. Die Luft ist frisch. Du fühlst dich leicht. Wenn du '
        'bereit bist, geh los.',
    'Mit jedem Trommelschlag steigst du höher. Nebel zieht um dich, weich und '
        'hell. Dann trittst du aus den Wolken hinaus. Über dir ist weiter '
        'Himmel, unter dir liegt alles ganz klein. Schau dich um. Welche '
        'Farben siehst du? Wie klingt es hier oben?',
    'Auf der Höhe wartet jemand auf dich. Es kann ein Lehrer sein, ein Ahne '
        'oder nur ein warmes Licht. Du bist willkommen. Du musst nichts '
        'leisten und nichts erklären. Schau, ob du ein Gesicht erkennst oder '
        'nur eine Stimmung spürst.',
    'Stell jetzt deine Frage, leise in dir. Von hier oben siehst du dein '
        'Leben mit etwas Abstand. Was sieht von hier aus klein aus? Was ist '
        'wirklich wichtig? Vielleicht bekommst du ein Wort oder einen '
        'Gegenstand geschenkt. Nimm das Geschenk an und schau es dir an.',
    _return,
  ],
};

const Map<String, PracticeWords> journeyWords = {
  'lower': PracticeWords(
    'Du warst in der unteren Welt, dort geht es um Kraft und Instinkt. Das '
        'Tier und die Bilder kommen aus dir. Nimm ernst, was dich berührt '
        'hat.',
    'Trink ein Glas Wasser, iss etwas und such ein Bild von dem Tier, das du '
        'gesehen hast.',
    'Welches Tier kam zu dir, und was kann es besonders gut?',
  ),
  'middle': PracticeWords(
    'Du warst in der mittleren Welt, dort geht es um deinen Alltag. Was du '
        'gesehen oder gehört hast, passt oft zu etwas ganz Konkretem.',
    'Trink ein Glas Wasser und setz davon heute den kleinsten Teil um.',
    'Welcher Satz oder welches Bild ist dir geblieben?',
  ),
  'upper': PracticeWords(
    'Du warst in der oberen Welt, dort geht es um Überblick. Was von oben '
        'klein aussah, darf auch im Alltag kleiner werden.',
    'Trink ein Glas Wasser und streich eine Sorge von deiner Liste, die von '
        'oben klein war.',
    'Was war von dort oben wirklich wichtig?',
  ),
};

// ── Sacred geometry ─────────────────────────────────────────────────────────

const Map<String, PracticeWords> shapeWords = {
  'vesica': PracticeWords(
      'Zwei Kreise teilen sich eine Mitte. Es geht um Begegnung: Du bleibst '
          'du, und der andere bleibt der andere.',
      'Frag heute jemanden, wie es ihm geht, und hör zwei Minuten nur zu.',
      'Mit wem wünschst du dir mehr gemeinsame Mitte?'),
  'seed': PracticeWords(
      'Sechs Kreise wachsen um einen herum. Es geht um Anfänge: Alles Große '
          'beginnt mit einem kleinen ersten Kreis.',
      'Fang heute eine Sache an, die in fünf Minuten erledigt ist.',
      'Was möchtest du wachsen lassen?'),
  'egg': PracticeWords(
      'Die Kreise liegen dicht beieinander wie etwas, das noch geschützt ist. '
          'Es geht um Pläne, die noch Ruhe brauchen.',
      'Schreib eine Idee auf und zeig sie heute noch niemandem.',
      'Was darf bei dir noch reifen?'),
  'flower': PracticeWords(
      'Jeder Kreis hält die anderen. Es geht um Verbundenheit: Du bist Teil '
          'von etwas, das größer ist als dein Tag.',
      'Bedanke dich heute bei einem Menschen für etwas Kleines.',
      'Wer trägt dich gerade mit?'),
  'fruit': PracticeWords(
      'Aus vielen Kreisen bleiben dreizehn übrig. Es geht um das, was bei dir '
          'schon reif ist.',
      'Nenn dir heute drei Dinge, die dir in diesem Jahr gelungen sind.',
      'Was kannst du jetzt ernten?'),
  'metatron': PracticeWords(
      'Jeder Punkt ist mit jedem verbunden. Es geht um Überblick: Die Dinge '
          'in deinem Leben hängen zusammen.',
      'Schreib drei Themen auf, die dich beschäftigen, und verbinde zwei davon '
          'mit einer Linie.',
      'Was hängt bei dir zusammen?'),
  'sri': PracticeWords(
      'Alle Dreiecke führen zu einem Punkt in der Mitte. Es geht um '
          'Sammlung: Vieles darf sein, eines ist die Mitte.',
      'Wähl eine Sache, die heute wirklich zählt, und mach sie zuerst.',
      'Was ist gerade deine Mitte?'),
  'merkaba': PracticeWords(
      'Eine Spitze zeigt nach oben, eine nach unten. Es geht um Gleichgewicht '
          'zwischen Träumen und Boden.',
      'Nimm einen Wunsch und schreib den kleinsten praktischen Schritt dazu.',
      'Brauchst du gerade mehr Weite oder mehr Boden?'),
  'torus': PracticeWords(
      'Der Ring fließt nach außen und wieder zurück. Es geht um Geben und '
          'Nehmen.',
      'Gib heute etwas Kleines, und nimm auch einmal Hilfe an.',
      'Was kommt bei dir zu kurz, Geben oder Nehmen?'),
  'spiral': PracticeWords(
      'Die Spirale wird Runde für Runde weiter. Es geht um Wachstum: Du '
          'kommst an alten Themen vorbei, aber nicht an derselben Stelle.',
      'Denk an ein altes Thema und such eine Sache, die du heute besser machst '
          'als früher.',
      'Wo bist du gewachsen?'),
  'hexagram': PracticeWords(
      'Zwei Dreiecke greifen ineinander. Es geht um Gegensätze, die zusammen '
          'ein Ganzes ergeben.',
      'Such in einer Meinung, die du nicht teilst, einen Punkt, der stimmt.',
      'Welche zwei Seiten in dir gehören zusammen?'),
  'tetrahedron': PracticeWords(
      'Das Tetraeder steht für Feuer. Es geht um deinen Willen und um das, '
          'was du anpacken möchtest.',
      'Erledige heute das, was du am längsten aufschiebst, für zehn Minuten.',
      'Wofür brennst du?'),
  'cube': PracticeWords(
      'Der Würfel steht für Erde. Es geht um Halt und um das, worauf du dich '
          'verlassen kannst.',
      'Räum heute eine kleine Ecke auf, die du jeden Tag siehst.',
      'Was gibt dir Halt?'),
  'octahedron': PracticeWords(
      'Das Oktaeder steht für Luft. Es geht um Ausgleich und einen freien '
          'Kopf.',
      'Öffne ein Fenster und atme zehnmal langsam aus.',
      'Was möchtest du leichter nehmen?'),
  'icosahedron': PracticeWords(
      'Das Ikosaeder steht für Wasser. Es geht um Gefühle, die kommen und '
          'wieder gehen dürfen.',
      'Trink langsam ein Glas Wasser und benenn dabei dein Gefühl mit einem '
          'Wort.',
      'Welches Gefühl ist gerade da?'),
  'dodecahedron': PracticeWords(
      'Das Dodekaeder steht für das große Ganze. Es geht um Abstand: Von '
          'weiter weg wirkt manches kleiner.',
      'Schau heute eine Minute in den Himmel und lass den Tag kurz warten.',
      'Was sieht mit etwas Abstand anders aus?'),
};
