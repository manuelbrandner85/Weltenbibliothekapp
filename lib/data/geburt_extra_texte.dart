// Texts for Lilith, Chiron, the moon phase at birth, the yearly horoscope,
// the Lo Shu square and the comparison of names. Signs run from Widder to
// Fische.

const lilithErklaerung =
    'Lilith ist kein Himmelskörper. Es ist der Punkt, an dem der Mond auf '
    'seiner Bahn am weitesten von der Erde weg ist. Wir rechnen mit der '
    'mittleren Bahn. Manche Programme nehmen die schwankende Bahn und kommen '
    'auf einen anderen Grad.';

const lilithQuelle = 'https://de.wikipedia.org/wiki/Lilith_(Astrologie)';

const _lilith = [
  'deine Wut und dein Nein',
  'das, was dir allein gehört',
  'deine ehrliche Meinung',
  'deine Gefühle, auch die unbequemen',
  'deinen Wunsch, gesehen zu werden',
  'dein Recht, auch einmal unvollkommen zu sein',
  'deine eigenen Wünsche in einer Beziehung',
  'deine Leidenschaft und deine Geheimnisse',
  'deine eigene Wahrheit',
  'deinen Ehrgeiz',
  'dein Anderssein',
  'deine Träume und dein feines Gespür',
];

/// [signs] holds two entries if the point changes its sign on the birthday.
String lilithText(List<int> signs) =>
    'Astrologen lesen hier, was du nicht verhandeln willst: '
    '${signs.map((s) => _lilith[s]).join(', oder ')}. Steh ruhig dazu.';

const chironErklaerung =
    'Chiron ist ein kleiner Himmelskörper, der zwischen Saturn und Uranus '
    'seine Runden zieht. Er wurde 1977 entdeckt und nach dem heilkundigen '
    'Kentauren der Griechen benannt. Für eine Runde braucht er etwa 50 Jahre.';

const chironQuelle = 'https://de.wikipedia.org/wiki/(2060)_Chiron';

const _chiron = [
  'ob du so sein darfst, wie du bist',
  'ob du genug wert bist',
  'ob man dir zuhört',
  'ob du geborgen bist',
  'ob du dich zeigen darfst',
  'ob du gut genug arbeitest',
  'ob dich jemand wirklich will',
  'ob du jemandem ganz vertrauen kannst',
  'ob dein Leben einen Sinn hat',
  'ob du ernst genommen wirst',
  'ob du mit deiner Eigenart dazugehörst',
  'ob deine Empfindsamkeit in Ordnung ist',
];

String chironText(List<int> signs) =>
    'Astrologen lesen hier eine alte Frage an dich: '
    '${signs.map((s) => _chiron[s]).join(', oder ')}. Weil du sie kennst, '
    'kannst du andere darin gut verstehen.';

/// By the phase key of moon_calculator.dart.
const geburtsmondTexte = {
  'new_moon': 'Du kamst zur Welt, als der Mond kaum zu sehen war. Man sagt: '
      'Du folgst deinem Gefühl und fängst gern an, ohne lange zu fragen.',
  'waxing_crescent': 'Der Mond war eine schmale, wachsende Sichel. Man sagt: '
      'Du gehst neugierig los und lässt Altes Schritt für Schritt hinter dir.',
  'first_quarter': 'Der Mond war halb voll und nahm zu. Man sagt: Du packst '
      'an und wächst an Dingen, die nicht gleich klappen.',
  'waxing_gibbous': 'Der Mond war fast voll. Man sagt: Du willst verstehen '
      'und machst gute Dinge noch ein wenig besser.',
  'full_moon': 'Der Mond war voll und hell. Man sagt: Du brauchst ein '
      'Gegenüber und siehst dich selbst am besten im Gespräch.',
  'waning_gibbous': 'Der volle Mond nahm gerade wieder ab. Man sagt: Du gibst '
      'gern weiter, was du gelernt hast.',
  'last_quarter': 'Der Mond war halb voll und nahm ab. Man sagt: Du prüfst '
      'alte Regeln und gehst dann deinen eigenen Weg.',
  'waning_crescent': 'Der Mond war eine schmale, abnehmende Sichel. Man sagt: '
      'Du schließt Dinge ab und spürst früh, was kommt.',
};

/// Mood of the year by the ascendant of the solar return.
const jahrAszendent = [
  'Es wird ein Jahr zum Anfangen. Du willst voran und entscheidest schneller.',
  'Es wird ein ruhiges Jahr. Du baust auf, was bleiben soll, und genießt mehr.',
  'Es wird ein Jahr voller Gespräche, Wege und neuer Fragen.',
  'Es wird ein Jahr für Zuhause, Familie und dein Gefühl.',
  'Es wird ein herzliches Jahr. Du zeigst dich und traust dir mehr zu.',
  'Es wird ein Jahr zum Ordnen. Kleine gute Gewohnheiten bringen dich weit.',
  'Es wird ein Jahr der Begegnungen. Zu zweit gelingt dir vieles leichter.',
  'Es wird ein Jahr, das in die Tiefe geht. Du willst es genau wissen.',
  'Es wird ein weites Jahr. Reisen, Lernen und Hoffnung ziehen dich an.',
  'Es wird ein Jahr mit klaren Zielen. Geduld bringt dich voran.',
  'Es wird ein freies Jahr. Du machst manches anders als bisher.',
  'Es wird ein sanftes Jahr. Träume, Musik und Mitgefühl bekommen Platz.',
];

/// What feels good in the year by the moon of the solar return, after
/// "Gut tut dir ...".
const jahrMond = [
  'Bewegung und schnelles Loslegen',
  'Ruhe, gutes Essen und Natur',
  'Reden, Lesen und Abwechslung',
  'Zeit mit vertrauten Menschen',
  'Freude, Spiel und ein ehrliches Lob',
  'Ordnung und ein guter Alltag',
  'Harmonie und Zeit zu zweit',
  'Tiefe, Ehrlichkeit und auch mal Alleinsein',
  'Weite, Reisen und viel Lachen',
  'ein klares Ziel und Verlässlichkeit',
  'Freiheit und Zeit mit Freunden',
  'Musik, Stille und Träumen',
];

/// Where the year shines: house of the sun, 1 to 12.
const jahrSonnenhaus = [
  'bei dir selbst und deinem Auftreten',
  'bei Geld und allem, was dir wertvoll ist',
  'bei Gesprächen, Lernen und deinem nahen Umfeld',
  'bei Zuhause und Familie',
  'bei Freude, Liebe und allem, was du gern erschaffst',
  'bei Arbeit, Alltag und guten Gewohnheiten',
  'bei deinen engsten Beziehungen',
  'bei Vertrauen und dem, was du mit anderen teilst',
  'bei Reisen, Lernen und großen Fragen',
  'bei Beruf und dem, wofür man dich kennt',
  'bei Freundschaften und gemeinsamen Zielen',
  'bei Rückzug, Ruhe und deinem inneren Leben',
];

const jahrSchritt = [
  'Schreib heute einen Satz auf: Dieses Jahr zeige ich mehr von …',
  'Schau dir heute an, wofür du zuletzt gern Geld ausgegeben hast.',
  'Ruf heute jemanden an, statt zu schreiben.',
  'Mach heute einen Platz in deiner Wohnung schöner.',
  'Nimm dir heute eine halbe Stunde für etwas, das nur Freude macht.',
  'Such dir heute eine kleine Gewohnheit aus, die du morgen wiederholst.',
  'Frag heute einen Menschen, der dir nah ist, was er sich wünscht.',
  'Sprich heute eine Sache an, die du sonst für dich behältst.',
  'Such dir heute ein Ziel für einen Ausflug aus.',
  'Schreib heute ein Ziel für dieses Jahr auf, nur eins.',
  'Schreib heute einem Freund, den du lange nicht gesehen hast.',
  'Setz dich heute zehn Minuten an einen stillen Ort.',
];

/// What the digits 1 to 9 stand for in the Lo Shu square.
const loShuThemen = [
  'Ausdruck',
  'Feingefühl',
  'Fantasie',
  'Ordnung',
  'Freiheit',
  'Zuhause',
  'Erfahrung',
  'Genauigkeit',
  'Überblick',
];

/// Same order as loShuLinien.
const loShuStaerken = [
  'Kopf: Du denkst klar und merkst dir viel.',
  'Gefühl: Du spürst, was dich und andere bewegt.',
  'Tatkraft: Du setzt Dinge praktisch um.',
  'Planen: Du ordnest deine Ideen gut.',
  'Wille: Du bleibst dran, auch wenn es dauert.',
  'Handeln: Du kommst schnell vom Wort zur Tat.',
  'Gleichgewicht: Kopf, Herz und Hand arbeiten zusammen.',
  'Geduld: Du wartest auf den richtigen Moment.',
];

const loShuUebungen = [
  'Üb das Denken spielerisch: Lös heute ein Rätsel.',
  'Üb das Fühlen: Schreib heute drei Wörter auf, wie es dir geht.',
  'Üb das Tun: Mach heute eine Sache sofort, statt sie aufzuschreiben.',
  'Üb das Planen: Schreib heute Abend auf, was morgen zuerst kommt.',
  'Üb das Dranbleiben: Mach heute eine Sache fertig, auch wenn sie klein ist.',
  'Üb das Handeln: Sag heute bei einer Sache einfach ja.',
  'Üb das Gleichgewicht: Nimm dir heute Zeit für Kopf, Herz und Hand.',
  'Üb die Geduld: Warte heute mit einer Antwort eine Stunde.',
];

/// What a name number from 1 to 9 sounds like.
const namensKlang = [
  'eigenständig und klar',
  'sanft und verbindend',
  'fröhlich und lebendig',
  'verlässlich und geordnet',
  'frei und beweglich',
  'warm und fürsorglich',
  'ruhig und nachdenklich',
  'stark und zielbewusst',
  'offen und großherzig',
];

/// One small thing to try with a name of that number.
const namensSchritt = [
  'Sprich ihn heute einmal laut und ohne Eile aus.',
  'Lass ihn heute von jemandem aussprechen, der dir nah ist.',
  'Schreib ihn heute groß und bunt auf ein Blatt.',
  'Unterschreib heute fünfmal damit und spür, wie es sich anfühlt.',
  'Sprich ihn heute draußen beim Gehen aus.',
  'Frag heute deine Familie, was sie damit verbindet.',
  'Schlaf eine Nacht darüber und lies ihn morgen noch einmal.',
  'Schreib ihn heute so auf, wie er auf einem Türschild stehen würde.',
  'Erzähl heute jemandem, warum er dir gefällt.',
];
