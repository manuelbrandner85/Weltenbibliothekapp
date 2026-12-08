// Everyday scenes for "Durchschaut?" and words that hint at a trick.

/// One way to influence people.
class Trick {
  const Trick(this.name, this.explain, this.answers, this.hints);

  final String name;
  final String explain;

  /// Three calm answers.
  final List<String> answers;

  /// Pieces of words in a message that may point to this trick.
  final List<String> hints;
}

const tricks = {
  'lob': Trick(
    'Lob mit Absicht',
    'Erst kommt ein Lob, dann die Bitte. Nach einem Lob fällt ein Nein schwerer.',
    [
      'Danke, das freut mich. Diesmal schaffe ich es nicht.',
      'Danke. Ich helfe dir gern beim Anfang, den Rest machst du.',
      'Das klingt nett. Was genau brauchst du von mir?',
    ],
    [
      'nur du kannst',
      'du bist die einzige',
      'du bist der einzige',
      'so viel besser als',
      'ausgewählt',
      'ganz besonderer kunde',
      'exklusiv für sie',
      'exklusiv für dich',
    ],
  ),
  'zeitdruck': Trick(
    'Zeitdruck',
    'Wer sich beeilen muss, denkt weniger nach und vergleicht nicht.',
    [
      'Ich entscheide morgen. Wenn es dann weg ist, ist das in Ordnung.',
      'Geben Sie mir das Angebot bitte schriftlich mit.',
      'Unter Zeitdruck sage ich immer erst einmal nein.',
    ],
    [
      'nur heute',
      'nur noch heute',
      'sofort',
      'letzte chance',
      'innerhalb von 24',
      'läuft ab',
      'läuft heute',
      'endet heute',
      'jetzt handeln',
      'umgehend',
      'beeil',
      'schnell sein',
    ],
  ),
  'schuld': Trick(
    'Schuldgefühl',
    'Alte Hilfe wird zur Rechnung. Du sollst zustimmen, um dich nicht schlecht zu fühlen.',
    [
      'Ich bin dir dankbar. Und heute geht es trotzdem nicht.',
      'Ich merke, dass du enttäuscht bist. Mein Nein bleibt.',
      'Lass uns über die Bitte reden, nicht über früher.',
    ],
    [
      'nach allem, was',
      'nach allem was',
      'enttäuscht von dir',
      'im stich',
      'wegen dir',
      'deinetwegen',
      'wenn du mich lieben',
      'undankbar',
    ],
  ),
  'gruppe': Trick(
    'Gruppendruck',
    'Niemand möchte allein dastehen. Dass viele etwas tun, macht es aber nicht richtig.',
    [
      'Macht ihr gern. Ich lasse es heute.',
      'Ich muss nicht dabei sein, um dazuzugehören.',
      'Ich überlege es mir in Ruhe und sage dir Bescheid.',
    ],
    [
      'alle machen',
      'alle anderen',
      'jeder weiß',
      'tausende kunden',
      'tausende haben',
      'millionen menschen',
      'nur du nicht',
    ],
  ),
  'angst': Trick(
    'Angst machen',
    'Wer Angst hat, tut schnell, was verlangt wird. Banken und Polizei fragen nie am Telefon nach Geheimzahl oder Überweisungen.',
    [
      'Ich lege jetzt auf und rufe meine Bank selbst an.',
      'Zahlen und Passwörter gebe ich nicht weiter.',
      'Ich spreche erst mit jemandem, dem ich vertraue.',
    ],
    [
      'gesperrt',
      'sperrung',
      'mahnung',
      'inkasso',
      'haftbefehl',
      'polizei',
      'gefahr',
      'verlieren sie',
      'verlierst du',
      'verdächtig',
      'konto verifizieren',
    ],
  ),
  'amt': Trick(
    'Wichtig auftreten',
    'Ein Titel, eine Mappe oder ein ernster Ton wirken wie ein Beweis. Sie sind keiner.',
    [
      'Zeigen Sie mir bitte Ihren Ausweis. Ich rufe kurz beim Amt an.',
      'Bitte schicken Sie mir einen Brief, dann melde ich mich.',
      'Ohne Termin lasse ich niemanden herein.',
    ],
    [
      'vom amt',
      'im auftrag',
      'experten bestätigen',
      'experten sagen',
      'ärzte empfehlen',
      'wissenschaftlich bewiesen',
      'behörde',
      'offizielle mitteilung',
      'microsoft',
    ],
  ),
  'kleinebitte': Trick(
    'Erst klein, dann groß',
    'Wer einmal ja gesagt hat, sagt leichter noch einmal ja. Darum kommt die kleine Bitte zuerst.',
    [
      'Die Unterschrift gern. Spenden möchte ich heute nicht.',
      'Das ist jetzt eine andere Frage. Da sage ich nein.',
      'Ich schaue es mir zu Hause an und entscheide dann.',
    ],
    [
      'nur kurz',
      'nur eine kleine',
      'nur einen klick',
      'dauert nur eine minute',
      'nur noch schnell',
      'kostenlos testen',
      'probeabo',
    ],
  ),
  'geschenk': Trick(
    'Geschenk mit Erwartung',
    'Nach einem Geschenk möchten wir etwas zurückgeben. Das ist nett von uns, aber keine Pflicht.',
    [
      'Danke, sehr lecker. Heute kaufe ich nichts.',
      'Vielen Dank. Ich komme wieder, wenn ich etwas brauche.',
      'Ein Geschenk nehme ich gern, wenn nichts daran hängt.',
    ],
    ['geschenk', 'gratis', 'gewonnen', 'gutschein', 'umsonst', 'prämie'],
  ),
  'verdrehen': Trick(
    'Verdrehen',
    'Was du selbst erlebt hast, wird abgestritten. Passiert das oft, zweifelst du irgendwann an dir.',
    [
      'Ich habe es anders in Erinnerung, und dabei bleibe ich.',
      'Wir müssen uns darin nicht einig sein.',
      'Lass uns so etwas ab jetzt kurz aufschreiben.',
    ],
    [
      'bildest dir',
      'bildest du dir',
      'nie gesagt',
      'bist zu empfindlich',
      'übertreibst',
      'stell dich nicht so an',
      'war nur spaß',
    ],
  ),
  'falschewahl': Trick(
    'Falsche Wahl',
    'Du bekommst zwei Möglichkeiten, und beide passen dem anderen. Die dritte wird nicht erwähnt.',
    [
      'Weder noch. Am Wochenende habe ich frei.',
      'Es gibt noch eine dritte Möglichkeit. Reden wir darüber?',
      'Bevor ich wähle: Muss es überhaupt sein?',
    ],
    [
      'entweder du',
      'entweder sie',
      'wenn du nicht für',
      'du hast die wahl',
      'sonst ist es aus',
    ],
  ),
  'ehrlich': Trick(
    'Kein Trick',
    'Eine offene Bitte: Du erfährst alles, und ein Nein ist erlaubt. So geht es auch.',
    [
      'Ja, ich komme gern.',
      'Samstag geht nicht. Am Sonntag könnte ich zwei Stunden.',
      'Diesmal schaffe ich es nicht. Viel Erfolg beim Umzug!',
    ],
    [],
  ),
  'knapp': Trick(
    'Künstlich knapp',
    'Was selten wirkt, wollen wir mehr. Oft stimmt die Zahl gar nicht oder bleibt tagelang gleich.',
    [
      'Ich schaue erst, was es woanders kostet.',
      'Wenn es weg ist, finde ich etwas anderes.',
      'Ich schlafe eine Nacht darüber.',
    ],
    [
      'nur noch 1',
      'nur noch 2',
      'nur noch 3',
      'nur noch wenige',
      'solange der vorrat',
      'fast ausverkauft',
      'limitiert',
      'letzte plätze',
    ],
  ),
};

class TrickScene {
  const TrickScene(this.title, this.picture, this.text, this.trick, this.wrong);

  final String title;

  /// File name in assets/live/ without "scene_" and ".webp".
  final String picture;
  final String text;

  /// Key in [tricks]; [wrong] are the other choices.
  final String trick;
  final List<String> wrong;

  String get asset => 'assets/live/scene_$picture.webp';

  /// The right answer stands at a different place in each scene.
  List<String> get choices =>
      [...wrong]..insert(title.length % (wrong.length + 1), trick);
}

const trickScenes = [
  TrickScene(
      'Im Büro',
      'lob',
      '„Du kannst das so viel besser als ich. Machst du meinen Bericht auch noch?“',
      'lob',
      ['zeitdruck', 'ehrlich']),
  TrickScene(
      'Im Autohaus',
      'zeitdruck',
      '„Der Preis gilt nur noch heute. Morgen ist der Wagen weg.“',
      'zeitdruck',
      ['geschenk', 'amt']),
  TrickScene(
      'Am Küchentisch',
      'schuld',
      '„Nach allem, was ich für dich getan habe, sagst du jetzt nein?“',
      'schuld',
      ['lob', 'verdrehen']),
  TrickScene('In der Kneipe', 'gruppe', '„Alle machen mit. Nur du nicht.“',
      'gruppe', ['angst', 'kleinebitte']),
  TrickScene(
      'Ein Anruf',
      'angst',
      '„Hier ist Ihre Bank. Ihr Konto wird gerade leer geräumt. Lesen Sie mir schnell Ihre Geheimzahl vor!“',
      'angst',
      ['ehrlich', 'lob']),
  TrickScene(
      'An der Wohnungstür',
      'amt',
      '„Guten Tag, ich bin vom Amt. Ich muss kurz in Ihre Wohnung.“',
      'amt',
      ['schuld', 'ehrlich']),
  TrickScene(
      'In der Fußgängerzone',
      'kleinebitte',
      '„Nur eine Unterschrift für den Tierschutz. Danke! Und jetzt noch 10 Euro im Monat?“',
      'kleinebitte',
      ['angst', 'amt']),
  TrickScene(
      'Auf dem Markt',
      'geschenk',
      '„Probieren Sie, das schenke ich Ihnen. Und, wie viel darf ich abschneiden?“',
      'geschenk',
      ['gruppe', 'zeitdruck']),
  TrickScene(
      'Auf dem Sofa',
      'verdrehen',
      '„Das habe ich nie gesagt. Du bildest dir das ein.“',
      'verdrehen',
      ['gruppe', 'geschenk']),
  TrickScene(
      'Beim Chef',
      'falschewahl',
      '„Möchten Sie lieber Samstag oder Sonntag arbeiten?“',
      'falschewahl',
      ['schuld', 'lob']),
  TrickScene(
      'Beim Umzug',
      'umzug',
      '„Ich ziehe am Samstag um. Hilfst du mir? Wenn es nicht passt, ist das kein Problem.“',
      'ehrlich',
      ['schuld', 'gruppe']),
  TrickScene(
      'Im Internet',
      'knapp',
      '„Nur noch 1 Zimmer frei! 14 Personen sehen sich dieses Hotel gerade an.“',
      'knapp',
      ['ehrlich', 'kleinebitte']),
];

/// Tricks a text may contain, found by typical words. Not a proof.
List<Trick> possibleTricks(String text) {
  final t = text.toLowerCase();
  return [
    for (final trick in tricks.values)
      if (trick.hints.any(t.contains)) trick,
  ];
}

/// One question per day, the same for everybody.
const dayQuestions = [
  'Welcher Ort in der Natur tut dir gut?',
  'Was hast du heute zum ersten Mal bemerkt?',
  'Welches Geräusch beruhigt dich?',
  'Was würdest du gern noch lernen?',
  'Wann warst du zuletzt richtig erstaunt?',
  'Welcher Geruch erinnert dich an früher?',
  'Wofür bist du heute dankbar?',
  'Was machst du, wenn du abschalten möchtest?',
  'Welches Tier beobachtest du am liebsten?',
  'Was hat dir jemand beigebracht, das du nie vergisst?',
  'Wo hast du zuletzt einen Sternenhimmel gesehen?',
  'Was gibt dir morgens Schwung?',
  'Welche Jahreszeit passt zu dir, und warum?',
  'Was möchtest du öfter tun?',
  'Welche kleine Sache hat dich heute gefreut?',
  'Was war dein schönster Spaziergang?',
  'Welche Frage beschäftigt dich gerade?',
  'Was würdest du einem Kind über die Welt erzählen?',
  'Wann fühlst du dich ganz wach?',
  'Was brauchst du heute weniger?',
  'Was brauchst du heute mehr?',
];

String dayQuestion(DateTime day) => dayQuestions[
    DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay %
        dayQuestions.length];
