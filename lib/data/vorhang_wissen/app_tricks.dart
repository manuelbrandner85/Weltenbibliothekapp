// Tricks in apps and shops: what they do, how to notice them and what the law
// says. The exercises themselves are rebuilt in
// lib/screens/vorhang/wissen/app_tricks_screen.dart.

class AppTrick {
  const AppTrick({
    required this.id,
    required this.titel,
    required this.auftrag,
    required this.trick,
    required this.abwehr,
    required this.recht,
    required this.quellen,
  });

  final String id;
  final String titel;

  /// What to try in the exercise.
  final String auftrag;

  /// How it works.
  final String trick;

  /// What helps.
  final String abwehr;
  final String recht;
  final List<(String, String)> quellen;
}

const _dsa = (
  'EU-Verordnung 2022/2065 (Gesetz über digitale Dienste), Artikel 25',
  'https://eur-lex.europa.eu/eli/reg/2022/2065/oj/deu'
);
const _wiki = (
  'Wikipedia, Dark Pattern',
  'https://de.wikipedia.org/wiki/Dark_Pattern'
);
const _wikiEn = (
  'Wikipedia, Dark pattern (englisch)',
  'https://en.wikipedia.org/wiki/Dark_pattern'
);

const appTricks = <AppTrick>[
  AppTrick(
    id: 'cookies',
    titel: 'Das Cookie-Banner',
    auftrag: 'Lehne alles ab, was sich ablehnen lässt.',
    trick: 'Zustimmen geht mit einem Tipp auf eine große Fläche. Ablehnen '
        'versteckt sich hinter kleiner grauer Schrift, und dahinter sind die '
        'Schalter schon eingeschaltet. Die meisten geben vorher auf.',
    abwehr: 'Suche zuerst nach „Ablehnen“, „Einstellungen“ oder „Nur '
        'notwendige“. Schau dann, welche Schalter schon an sind.',
    recht: 'Wer Daten auf deinem Gerät speichern oder auslesen will, braucht '
        'dafür in der Regel deine Einwilligung (§ 25 TDDDG). Und ein Widerruf '
        'muss so einfach sein wie die Zustimmung (Artikel 7 Absatz 3 DSGVO).',
    quellen: [
      (
        '§ 25 TDDDG',
        'https://www.gesetze-im-internet.de/ttdsg/__25.html'
      ),
      ('Artikel 7 DSGVO', 'https://dsgvo-gesetz.de/art-7-dsgvo/'),
      _wiki,
    ],
  ),
  AppTrick(
    id: 'countdown',
    titel: 'Der falsche Countdown',
    auftrag: 'Kaufe nichts. Warte, was bei null passiert.',
    trick: 'Die Uhr läuft ab und fängt einfach wieder von vorn an. Auch „nur '
        'noch 2 da“ ist hier eine erfundene Zahl. Zeitdruck soll verhindern, '
        'dass du vergleichst.',
    abwehr: 'Lade die Seite neu oder komm am nächsten Tag wieder. Ein echtes '
        'Angebot hat ein Datum.',
    recht: 'Eine falsche Behauptung, ein Angebot gelte nur noch sehr kurze '
        'Zeit, ist immer unzulässig. Das steht in Nummer 7 der schwarzen Liste '
        'im Gesetz gegen den unlauteren Wettbewerb. In Großbritannien gab '
        'das Rabattportal Wowcher der Behörde wegen solcher Uhren Zusagen ab.',
    quellen: [
      (
        'Gesetz gegen den unlauteren Wettbewerb, Anhang Nr. 7',
        'https://www.gesetze-im-internet.de/uwg_2004/anhang.html'
      ),
      _wikiEn,
    ],
  ),
  AppTrick(
    id: 'abmelden',
    titel: 'Die versteckte Kündigung',
    auftrag: 'Kündige das Probe-Abo. Wir zählen deine Tipps.',
    trick: 'Hinein geht es mit einem Tipp, hinaus nur über viele Umwege. '
        'Fachleute nennen das „Roach Motel“, Kakerlakenfalle. Unterwegs '
        'wechseln die Knöpfe ihre Farbe, damit du den falschen triffst.',
    abwehr: 'Lies auf jeder Seite beide Knöpfe. Suche im Menü ganz unten nach '
        '„Verträge hier kündigen“.',
    recht: 'Wer in Deutschland online Verträge mit laufender Zahlung '
        'abschließen lässt, muss eine Schaltfläche „Verträge hier kündigen“ '
        'anbieten und danach „jetzt kündigen“ (§ 312k BGB). Auch Artikel 25 des '
        'Gesetzes über digitale Dienste nennt die Kündigung, die schwerer ist '
        'als die Anmeldung. Die EU-Kommission kann dazu Leitlinien '
        'herausgeben. In den USA einigte sich Amazon '
        '2025 wegen seines Abos Prime auf 2,5 Milliarden Dollar, ohne eine '
        'Schuld einzuräumen.',
    quellen: [
      ('§ 312k BGB', 'https://www.gesetze-im-internet.de/bgb/__312k.html'),
      _dsa,
      _wikiEn,
    ],
  ),
  AppTrick(
    id: 'schuldgefuehl',
    titel: 'Der Schuldgefühl-Knopf',
    auftrag: 'Sag Nein und bleib dabei.',
    trick: 'Der Nein-Knopf beschreibt dich als dumm, geizig oder herzlos. Auf '
        'Englisch heißt das Confirmshaming. Fragt das Fenster immer wieder, '
        'kommt noch Zermürbung dazu.',
    abwehr: 'Übersetze den Knopf in ein Wort: Ja oder Nein. Mehr ist es nicht.',
    recht: 'Artikel 25 verbietet Online-Plattformen Oberflächen, die täuschen, '
        'manipulieren oder freie Entscheidungen erheblich behindern. '
        'Wiederholtes Nachfragen nach einer schon getroffenen Wahl wird dort '
        'eigens erwähnt. Kleine Unternehmen sind ausgenommen.',
    quellen: [_dsa, _wikiEn],
  ),
  AppTrick(
    id: 'endlos',
    titel: 'Das Endlos-Scrollen',
    auftrag: 'Scrolle, solange du magst. Tippe dann auf „Schluss“ und schätze.',
    trick: 'Früher endete eine Seite, und du hast kurz überlegt. Beim '
        'Endlos-Scrollen fehlt dieser Moment. Es kommt immer noch etwas.',
    abwehr: 'Setz dir vorher ein Ende: eine Uhrzeit oder eine Zahl von '
        'Beiträgen. Schalte das automatische Abspielen aus.',
    recht: 'Artikel 25 nennt das Endlos-Scrollen nicht mit Namen. Er verbietet '
        'Plattformen aber allgemein, freie Entscheidungen erheblich zu '
        'behindern. Ob das hier zutrifft, ist eine Frage des Einzelfalls.',
    quellen: [_dsa, _wiki],
  ),
];

/// Posts for the endless list, made up for the exercise.
const endlosBeitraege = [
  'Diese Katze öffnet den Kühlschrank',
  'Zehn Dinge, die du falsch faltest',
  'Was dann geschah, überrascht alle',
  'Mein Frühstück in 12 Sekunden',
  'Nur Genies sehen den Fehler',
  'Er räumt auf und findet das hier',
  'Teil 2 kommt gleich',
  'Das denkt dein Hund wirklich',
  'Warte bis zum Ende',
  'Teil 3 ist noch besser',
];
