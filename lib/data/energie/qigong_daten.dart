// The Eight Brocades and a short sequence of Yang-style figures, the
// programmes built from them, and where they come from.

import '../akten/akten_modell.dart';

enum QigongReihe {
  brokate('Acht Brokate'),
  taichi('Tai Chi'),
  beides('Beides');

  const QigongReihe(this.label);
  final String label;
}

class QigongUebung {
  const QigongUebung({
    required this.id,
    required this.name,
    required this.anleitung,
    required this.schritte,
    required this.lehre,
    this.bild,
    this.ein = 4,
    this.aus = 5,
    this.achtung,
  });

  final String id;
  final String name;

  /// Short enough to be read out at the start of the step.
  final String anleitung;

  /// The movement one by one, for the page to learn it.
  final List<String> schritte;

  /// What the tradition says it is good for.
  final String lehre;

  /// Key of a real photo in `qigongBilder`, or null: then the words must do.
  final String? bild;

  /// Seconds of breathing in and out.
  final int ein;
  final int aus;
  final String? achtung;
}

const achtBrokate = <QigongUebung>[
  QigongUebung(
    id: 'himmel',
    name: 'Den Himmel stützen',
    anleitung: 'Verschränk die Finger vor dem Bauch. Einatmend hebst du die '
        'Hände über den Kopf und drehst die Handflächen nach oben. Ausatmend '
        'senkst du die Arme seitlich.',
    schritte: [
      'Stell dich schulterbreit hin, die Knie sind weich.',
      'Verschränk die Finger vor dem Unterbauch, die Handflächen zeigen nach '
          'oben.',
      'Einatmen: Heb die Hände bis über den Kopf. Auf Höhe der Brust drehst '
          'du die Handflächen nach außen.',
      'Streck dich lang. Die Schultern bleiben tief.',
      'Ausatmen: Lös die Finger und senk die Arme seitlich.',
    ],
    lehre: 'Die Überlieferung ordnet diese Übung dem Dreifachen Erwärmer zu, '
        'also Brust, Bauch und Becken zusammen.',
    bild: 'b1_himmel',
  ),
  QigongUebung(
    id: 'bogen',
    name: 'Den Bogen spannen',
    anleitung: 'Tritt weit zur Seite und beug die Knie. Einatmend spannst du '
        'einen Bogen: Ein Arm streckt sich zur Seite, der andere zieht die '
        'Sehne zur Schulter. Ausatmend lässt du los und wechselst.',
    schritte: [
      'Tritt breit zur Seite und beug beide Knie wie beim Reiten.',
      'Kreuz die Unterarme vor der Brust.',
      'Einatmen: Streck einen Arm zur Seite, der Zeigefinger zeigt nach oben. '
          'Die andere Hand zieht zur Schulter, als hielte sie eine Sehne.',
      'Schau über den Zeigefinger in die Ferne.',
      'Ausatmen: Öffne die Hände und komm zur Mitte. Danach die andere '
          'Seite.',
    ],
    lehre: 'Sie soll die Taille, die Nieren und die Beine kräftigen.',
    bild: 'b2_bogen',
    achtung: 'Beug die Knie nur so weit, wie es bequem geht.',
  ),
  QigongUebung(
    id: 'trennen',
    name: 'Himmel und Erde trennen',
    anleitung: 'Einatmend hebst du eine Hand über den Kopf, die Handfläche '
        'nach oben. Die andere drückt neben der Hüfte nach unten. Ausatmend '
        'kommen beide zur Mitte. Dann wechselst du.',
    schritte: [
      'Steh schulterbreit, die Hände liegen vor dem Bauch.',
      'Einatmen: Eine Hand steigt nach oben und dreht sich zum Himmel.',
      'Die andere drückt zur gleichen Zeit neben der Hüfte zur Erde.',
      'Spür die Dehnung in der Seite.',
      'Ausatmen: Beide Hände kommen vor den Bauch. Danach die andere Seite.',
    ],
    lehre: 'Sie wird Magen und Milz zugeordnet.',
    bild: 'b3_trennen',
  ),
  QigongUebung(
    id: 'eule',
    name: 'Nach hinten schauen',
    anleitung: 'Lass die Arme locker hängen. Einatmend drehst du den Kopf '
        'langsam zur Seite, als schautest du hinter dich. Ausatmend kommst du '
        'zur Mitte. Dann die andere Seite.',
    schritte: [
      'Steh aufrecht, die Arme hängen neben dem Körper.',
      'Einatmen: Dreh die Handflächen nach außen und den Kopf langsam zur '
          'Seite.',
      'Die Hüfte bleibt vorne. Nur Kopf und Schultern öffnen sich.',
      'Ausatmen: Komm zur Mitte und lass die Schultern sinken.',
    ],
    lehre: 'Der alte Name sagt, sie hilft gegen fünf Anstrengungen und sieben '
        'Betrübnisse. Manche nennen sie die weise Eule.',
    bild: 'b4_eule',
    achtung: 'Dreh ohne Schwung und nur so weit, wie es nicht zieht.',
  ),
  QigongUebung(
    id: 'wiegen',
    name: 'Den Oberkörper wiegen',
    anleitung: 'Steh breit, die Knie gebeugt, die Hände auf den Schenkeln. '
        'Einatmend richtest du dich auf. Ausatmend neigst du den Oberkörper '
        'und wiegst ihn im Bogen zur anderen Seite.',
    schritte: [
      'Tritt breit und beug die Knie. Leg die Hände auf die Oberschenkel.',
      'Einatmen: Richte dich lang auf.',
      'Ausatmen: Neig dich zu einer Seite und wandere in einem flachen Bogen '
          'über vorne zur anderen.',
      'Das Becken schwingt sanft gegen die Richtung.',
    ],
    lehre: 'Nach der Lehre vertreibt sie die Hitze aus dem Herzen, also '
        'Unruhe und Reizbarkeit.',
    bild: 'b5_wiegen',
    achtung: 'Bei Schwindel oder hohem Blutdruck bleibst du mit dem Kopf über '
        'der Hüfte.',
  ),
  QigongUebung(
    id: 'beugen',
    name: 'Nach vorne beugen',
    anleitung: 'Einatmend streckst du die Arme nach oben. Ausatmend streichst '
        'du mit den Händen über Rücken und Beine nach unten, so weit es '
        'bequem geht. Einatmend kommst du langsam hoch.',
    schritte: [
      'Einatmen: Streck beide Arme nach oben.',
      'Leg die Hände an den unteren Rücken.',
      'Ausatmen: Streich über Gesäß und Beine nach unten. Beug dabei die '
          'Knie, wenn du willst.',
      'Berühr die Füße oder bleib an den Schienbeinen.',
      'Einatmen: Roll dich Wirbel für Wirbel wieder auf.',
    ],
    lehre: 'Sie soll Nieren und Hüfte stärken.',
    bild: 'b6_beugen',
    ein: 5,
    aus: 6,
    achtung: 'Nach einem Bandscheibenvorfall oder bei Schwindel beugst du dich '
        'nur bis zu den Knien.',
  ),
  QigongUebung(
    id: 'faeuste',
    name: 'Die Fäuste ballen',
    anleitung: 'Steh breit, die Fäuste an der Hüfte, die Augen weit offen. '
        'Ausatmend streckst du langsam eine Faust nach vorne. Einatmend '
        'öffnest du die Hand und ziehst sie zurück.',
    schritte: [
      'Tritt breit und beug die Knie. Die Fäuste liegen an der Hüfte, der '
          'Daumen innen.',
      'Einatmen: Sammle dich und mach die Augen weit auf.',
      'Ausatmen: Streck eine Faust langsam nach vorne, ohne Schwung.',
      'Öffne die Hand, dreh sie, greif und zieh sie einatmend zurück.',
      'Danach die andere Seite.',
    ],
    lehre: 'Sie soll Qi und Muskelkraft wecken.',
    bild: 'b7_faeuste',
  ),
  QigongUebung(
    id: 'fersen',
    name: 'Auf den Zehen stehen',
    anleitung: 'Einatmend hebst du die Fersen und wächst nach oben. Ausatmend '
        'lässt du sie weich sinken. Spür das leichte Rütteln in den Beinen '
        'und im Rücken.',
    schritte: [
      'Stell die Füße zusammen, die Arme hängen.',
      'Einatmen: Heb die Fersen. Der Kopf zieht nach oben.',
      'Halte kurz das Gleichgewicht.',
      'Ausatmen: Lass die Fersen sinken, am Ende mit einem kleinen, weichen '
          'Plumps.',
    ],
    lehre: 'Der alte Name sagt: Sieben Mal rütteln, und hundert Krankheiten '
        'verschwinden. So sprach man früher. Nimm es als Bild für das '
        'Lockern.',
    bild: 'b8_fersen',
    ein: 3,
    aus: 4,
    achtung: 'Halt dich an einer Stuhllehne fest, wenn du unsicher stehst.',
  ),
];

const taichiFolge = <QigongUebung>[
  QigongUebung(
    id: 'beginn',
    name: 'Beginn',
    anleitung: 'Steh schulterbreit. Einatmend steigen die Arme vor dir bis '
        'zur Schulter, als trüge sie Wasser. Ausatmend sinken sie, und die '
        'Knie geben nach.',
    schritte: [
      'Setz den linken Fuß schulterbreit zur Seite.',
      'Einatmen: Die Arme steigen vor dir bis auf Schulterhöhe.',
      'Ausatmen: Die Hände sinken bis zur Hüfte, die Knie beugen sich '
          'leicht.',
    ],
    lehre: 'Die Form öffnet sich. Ab jetzt bleibt alles in Bewegung.',
  ),
  QigongUebung(
    id: 'maehne',
    name: 'Die Mähne des Wildpferds teilen',
    anleitung: 'Halte einen Ball vor der Brust. Mach einen Schritt nach vorne '
        'und teile die Hände: Eine steigt bis zur Augenhöhe, die andere sinkt '
        'zur Hüfte. Dann die andere Seite.',
    schritte: [
      'Einatmen: Das Gewicht geht auf ein Bein. Die Hände halten einen '
          'großen Ball.',
      'Mach mit dem freien Bein einen Schritt, die Ferse zuerst.',
      'Ausatmen: Das Gewicht wandert nach vorne, die Hände trennen sich '
          'schräg.',
      'Danach dasselbe auf der anderen Seite.',
    ],
    lehre: 'Die Bewegung kommt aus der Taille, die Arme folgen.',
  ),
  QigongUebung(
    id: 'kranich',
    name: 'Der weiße Kranich',
    anleitung: 'Das Gewicht ruht hinten, der vordere Fuß berührt nur mit den '
        'Zehen den Boden. Eine Hand steigt neben die Stirn, die andere sinkt '
        'zur Hüfte. Atme ruhig.',
    schritte: [
      'Setz das Gewicht auf das hintere Bein.',
      'Stell den vorderen Fuß nur mit den Zehen auf.',
      'Einatmen: Eine Hand steigt bis neben die Stirn.',
      'Ausatmen: Die andere sinkt neben die Hüfte. Bleib aufrecht.',
    ],
    lehre: 'Übt, das Gewicht klar auf ein Bein zu geben.',
  ),
  QigongUebung(
    id: 'knie',
    name: 'Das Knie streifen',
    anleitung: 'Mach einen Schritt nach vorne. Eine Hand streift am Knie '
        'vorbei, die andere schiebt vom Ohr nach vorne. Einatmen beim '
        'Ausholen, ausatmen beim Schieben.',
    schritte: [
      'Einatmen: Eine Hand geht in weitem Bogen bis zum Ohr.',
      'Mach einen Schritt nach vorne.',
      'Ausatmen: Die untere Hand streift über das Knie zur Seite, die obere '
          'schiebt nach vorne.',
      'Danach die andere Seite.',
    ],
    lehre: 'Schieben ohne Kraft. Der Arm bleibt immer ein wenig gebeugt.',
  ),
  QigongUebung(
    id: 'peitsche',
    name: 'Die einfache Peitsche',
    anleitung: 'Dreh dich langsam zur Seite. Eine Hand hängt wie ein Haken '
        'hinter dir, die andere schiebt nach vorne. Das vordere Knie ist '
        'gebeugt, der Rücken gerade.',
    schritte: [
      'Einatmen: Dreh dich mit der Taille zur Seite.',
      'Leg die Fingerspitzen einer Hand zusammen, sie hängen wie ein Haken.',
      'Mach mit dem anderen Bein einen Schritt zur Seite.',
      'Ausatmen: Die freie Hand schiebt sanft nach vorne.',
    ],
    lehre: 'Die bekannteste Haltung des Yang-Stils. Ein altes Foto zeigt Yang '
        'Chengfu darin.',
    bild: 'yang',
  ),
  QigongUebung(
    id: 'wolken',
    name: 'Wolkenhände',
    anleitung: 'Steh breit. Die Hände ziehen im Wechsel große Kreise vor dem '
        'Körper, wie Wolken. Die Taille dreht mit, der Blick folgt der oberen '
        'Hand.',
    schritte: [
      'Steh breit mit weichen Knien.',
      'Einatmen: Eine Hand steigt vor dem Gesicht vorbei zur Seite.',
      'Ausatmen: Sie sinkt, und die andere steigt.',
      'Das Gewicht wandert mit. Wenn du magst, geh dabei kleine Schritte zur '
          'Seite.',
    ],
    lehre: 'Viele üben nur diese eine Figur, weil sie so beruhigt.',
  ),
  QigongUebung(
    id: 'hahn',
    name: 'Der goldene Hahn',
    anleitung: 'Verlager das Gewicht auf ein Bein. Einatmend hebst du das '
        'andere Knie und die Hand derselben Seite. Ausatmend setzt du den Fuß '
        'ab und wechselst.',
    schritte: [
      'Verlager das Gewicht ganz auf ein Bein.',
      'Einatmen: Heb das andere Knie. Die Hand derselben Seite steigt mit.',
      'Ausatmen: Setz den Fuß leise ab und wechsle.',
    ],
    lehre: 'Übt das Gleichgewicht.',
    achtung: 'Stell dich neben eine Wand oder einen Stuhl. Es reicht, wenn '
        'nur die Ferse abhebt.',
    bild: 'hahn',
  ),
  QigongUebung(
    id: 'abschluss',
    name: 'Hände kreuzen und Abschluss',
    anleitung: 'Einatmend führst du die Arme im Kreis nach oben und kreuzt '
        'die Hände vor der Brust. Ausatmend sinken sie nach unten. Bleib still '
        'stehen und spür nach.',
    schritte: [
      'Einatmen: Die Arme beschreiben einen großen Kreis.',
      'Kreuz die Handgelenke vor der Brust.',
      'Ausatmen: Die Hände trennen sich und sinken neben die Beine.',
      'Stell die Füße zusammen und bleib einen Moment still.',
    ],
    lehre: 'Die Form schließt sich, wo sie begonnen hat.',
  ),
];

List<QigongUebung> uebungenVon(QigongReihe r) => switch (r) {
      QigongReihe.brokate => achtBrokate,
      QigongReihe.taichi => taichiFolge,
      QigongReihe.beides => const [...achtBrokate, ...taichiFolge],
    };

const qigongMinuten = [5, 10, 20];

/// Standing still before and after the movements.
const qigongStille = 30;

/// Seconds for one exercise so that everything fits into the time, as whole
/// breaths. At least three breaths, so nobody has to hurry.
int qigongSekunden(QigongUebung u, int minuten, int anzahl) {
  final zug = u.ein + u.aus;
  final platz = (minuten * 60 - 2 * qigongStille) / anzahl;
  final runden = (platz / zug).round();
  return zug * (runden < 3 ? 3 : runden);
}

/// Exercises of a programme. Both rows together do not fit into five minutes,
/// so the short programme takes half of each and closes the form.
List<QigongUebung> qigongProgramm(QigongReihe reihe, int minuten) {
  if (reihe == QigongReihe.beides && minuten < 10) {
    return [...achtBrokate.take(4), ...taichiFolge.take(3), taichiFolge.last];
  }
  return uebungenVon(reihe);
}

class QigongKapitel {
  const QigongKapitel(this.titel, this.text, this.quellen, {this.bild});
  final String titel;
  final String text;
  final List<AktenQuelle> quellen;

  /// Key in qigongBilder.
  final String? bild;
}

const qigongWissen = <QigongKapitel>[
  QigongKapitel(
    'Eine Übungstafel aus dem Grab',
    'In einem Grab in Mawangdui lag eine bemalte Seide aus dem 2. Jahrhundert '
        'vor Christus. Sie zeigt 44 Menschen, die den Atem führen und den '
        'Körper dehnen.',
    [
      AktenQuelle('Wikipedia: Qigong', 'https://de.wikipedia.org/wiki/Qigong'),
    ],
    bild: 'daoyintu',
  ),
  QigongKapitel(
    'Die Acht Brokate',
    'Ba Duan Jin heißt Acht Stücke Brokat, so kostbar wie Seide sollten die '
        'Übungen sein. Schriftlich sind sie seit dem 12. Jahrhundert bekannt. '
        'Eine Legende schreibt sie dem General Yue Fei zu, der damit seine '
        'Soldaten stärkte. Es gibt sie im Stehen und im Sitzen.',
    [
      AktenQuelle(
          'Wikipedia: Baduanjin', 'https://de.wikipedia.org/wiki/Baduanjin'),
      AktenQuelle('Wikipedia: Baduanjin (englisch)',
          'https://en.wikipedia.org/wiki/Baduanjin_qigong'),
    ],
  ),
  QigongKapitel(
    'Tai Chi im Yang-Stil',
    'Yang Luchan lernte im 19. Jahrhundert bei der Familie Chen und begründete '
        'den Yang-Stil. Sein Enkel Yang Chengfu machte ihn bekannt. 1956 '
        'stellten fünf Meister unter Li Tianji daraus eine kurze Form mit 24 '
        'Bildern zusammen. Die Folge hier ist eine kleine Auswahl daraus, nicht '
        'die ganze Form. Eine Lehrerin oder ein Lehrer kann deine Haltung '
        'sehen und verbessern, eine App kann das nicht.',
    [
      AktenQuelle(
          'Wikipedia: Taijiquan', 'https://de.wikipedia.org/wiki/Taijiquan'),
      AktenQuelle('Wikipedia: 24er-Form (englisch)',
          'https://en.wikipedia.org/wiki/24-form_tai_chi'),
    ],
    bild: 'yang',
  ),
  QigongKapitel(
    'Was Studien fanden',
    'Eine Auswertung von 19 Studien zu den Acht Brokaten fand Vorteile bei '
        'Schlaf, Gleichgewicht, Griffkraft, Beweglichkeit und Blutdruck. Für '
        'Kraft in den Beinen, Ausdauer und Lunge braucht es mehr Studien.\n\n'
        'Bei Tai Chi ist der Schutz vor Stürzen gut untersucht: In 8 Studien '
        'mit 2677 älteren Menschen stürzten 20 Prozent weniger. Eine '
        'amerikanische Leitlinie von 2019 empfiehlt Tai Chi bei Arthrose in '
        'Knie und Hüfte.',
    [
      AktenQuelle('PubMed: Auswertung zu Baduanjin 2017 (englisch)',
          'https://pubmed.ncbi.nlm.nih.gov/28367223/'),
      AktenQuelle(
          'NCCIH: Tai Chi (englisch)',
          'https://www.nccih.nih.gov/health/'
              'tai-chi-what-you-need-to-know'),
      AktenQuelle(
          'NCCIH: Qigong (englisch)',
          'https://www.nccih.nih.gov/health/'
              'qigong-what-you-need-to-know'),
    ],
  ),
];
