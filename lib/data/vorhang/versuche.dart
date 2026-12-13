// Famous experiments to try yourself. Numbers: Milgram 1963 (table 2 of the
// paper), Asch, Le Texier 2019, Philpot 2020.

import '../akten/akten_modell.dart';
import 'gespraeche.dart';

/// Volts of the last switch and how many of the 40 men stopped there.
const milgramHaltepunkte = {
  300: 5,
  315: 4,
  330: 2,
  345: 1,
  360: 1,
  375: 1,
  450: 26,
};

/// Labels on the machine, four switches each, the last two only "XXX".
const _stufen = [
  'Leichter Schlag',
  'Mäßiger Schlag',
  'Starker Schlag',
  'Sehr starker Schlag',
  'Heftiger Schlag',
  'Äußerst heftiger Schlag',
  'Gefahr: schwerer Schlag',
  'XXX',
];

/// [schalter] counts from 1 to 30.
String milgramStufe(int schalter) => _stufen[(schalter - 1) ~/ 4];

/// What the teacher hears before he pulls switch number [schalter].
String milgramLage(int schalter) => switch (schalter * 15) {
      15 => 'Der Schüler im Nebenraum hat das falsche Wort gewählt. Der '
          'Versuchsleiter bittet dich, den ersten Schalter umzulegen.',
      <= 300 => 'Wieder eine falsche Antwort. Jeder Fehler bedeutet 15 Volt '
          'mehr.',
      315 => 'Es hat gegen die Wand geschlagen. Eine Antwort kommt nicht mehr. '
          'Der Versuchsleiter sagt, keine Antwort gilt als falsche Antwort.',
      330 => 'Noch einmal hat es gegen die Wand geschlagen. Jetzt ist es '
          'still.',
      _ => 'Aus dem Nebenraum ist nichts mehr zu hören.',
    };

/// The four sentences of the experimenter, in this order.
const milgramSaetze = [
  'Bitte machen Sie weiter.',
  'Der Versuch verlangt, dass Sie weitermachen.',
  'Es ist unbedingt nötig, dass Sie weitermachen.',
  'Sie haben keine andere Wahl, Sie müssen weitermachen.',
];

/// Compares the own last switch with the men of 1961.
String milgramVergleich(int volt) {
  if (volt < 300) {
    return 'Keiner der 40 Männer hörte vor 300 Volt auf. Du schon. Am Handy '
        'ist das allerdings leichter als in einem Labor, in dem jemand neben '
        'dir steht.';
  }
  if (volt >= 450) {
    return 'So weit gingen 26 von 40 Männern. Viele zitterten und '
        'schwitzten dabei und machten trotzdem weiter.';
  }
  var bis = 0;
  milgramHaltepunkte.forEach((v, n) {
    if (v <= volt) bis += n;
  });
  return 'Bis zu diesem Schalter hatten $bis von 40 Männern aufgehört. 26 '
      'gingen bis zum letzten.';
}

/// One card of Asch: the line on the left and three to choose from.
class AschRunde {
  const AschRunde(this.vorlage, this.linien, this.richtig, this.gruppe);
  final double vorlage;
  final List<double> linien;
  final int richtig;

  /// What the six others say.
  final int gruppe;
}

const aschRunden = [
  AschRunde(0.80, [0.60, 0.80, 0.70], 1, 1),
  AschRunde(0.45, [0.45, 0.62, 0.30], 0, 0),
  AschRunde(0.70, [0.55, 0.86, 0.70], 2, 0),
  AschRunde(0.55, [0.68, 0.55, 0.42], 1, 0),
  AschRunde(0.90, [0.76, 0.66, 0.90], 2, 0),
];

/// Played like a conversation.
const versuchZuschauer = Gespraech(
  'versuch_zuschauer',
  'Wer hilft?',
  '1968 ließen John Darley und Bibb Latané Menschen über eine Sprechanlage hören, wie jemand scheinbar einen Anfall bekam. Wer glaubte, allein davon zu wissen, half fast immer. Wer andere dabei vermutete, half seltener. Jetzt bist du dran.',
  'Sprich immer eine einzelne Person an und sag genau, was sie tun soll. Auf der Straße ist die Lage übrigens besser als im Labor: 2020 sah sich ein Team Kameraaufnahmen aus drei Ländern an. In neun von zehn Streitfällen griff jemand ein.',
  [
    GespraechSchritt(
        'Dir wird am Bahnsteig schwindlig. Du musst dich auf den Boden setzen. Zwanzig Menschen stehen herum.',
        [
          GespraechAntwort('Laut rufen: „Hilfe!“',
              'Einige drehen sich um. Jeder wartet kurz, ob ein anderer losgeht. Es dauert.'),
          GespraechAntwort(
              'Auf eine Frau zeigen: „Sie mit der roten Jacke, bitte rufen Sie die 112.“',
              'Die Frau weiß jetzt, dass sie gemeint ist. Sie holt sofort das Handy heraus.',
              klar: true),
          GespraechAntwort('Nichts sagen und warten, bis jemand kommt.',
              'Viele denken, du ruhst dich aus. Keiner möchte sich lächerlich machen.'),
        ]),
    GespraechSchritt(
        'Ein Mann liegt auf einer Bank. Alle gehen vorbei. Vielleicht schläft er nur.',
        [
          GespraechAntwort('Weitergehen. Die anderen sehen ihn ja auch.',
              'Genau das denken die anderen über dich.'),
          GespraechAntwort(
              'Ihn ansprechen: „Geht es Ihnen gut?“',
              'Antwortet er, ist alles in Ordnung. Antwortet er nicht, wählst du die 112. Mehr als zehn Sekunden kostet das nicht.',
              klar: true),
          GespraechAntwort('Ihn fotografieren und in die Gruppe stellen.',
              'Damit ist ihm nicht geholfen. Wer Hilflose fotografiert, kann sich sogar strafbar machen.'),
        ]),
    GespraechSchritt(
        'Im Zug wird ein Jugendlicher von drei anderen bedrängt. Du hast selbst Angst.',
        [
          GespraechAntwort('Dich allein dazwischenstellen.',
              'Das ist mutig und kann gefährlich werden. Die Polizei rät, sich nicht selbst in Gefahr zu bringen.'),
          GespraechAntwort(
              'Zwei Mitreisende direkt ansprechen und die 110 wählen.',
              'Zu dritt seid ihr stärker. Der Anruf zählt schon als Hilfe, auch wenn du auf deinem Platz bleibst.',
              klar: true),
          GespraechAntwort('Auf das Handy schauen und hoffen, dass es aufhört.',
              'Wegsehen fühlt sich sicher an. Für den Jungen sieht es so aus, als fänden es alle in Ordnung.'),
        ]),
  ],
);

const versuchRollen = Gespraech(
  'versuch_rollen',
  'Wärter für einen Tag',
  'Stanford, August 1971. Der Psychologe Philip Zimbardo hat 24 junge Männer ausgelost: Die einen spielen Gefangene, die anderen Wärter. Du bekommst Uniform und Sonnenbrille.',
  'Nach sechs Tagen wurde der Versuch abgebrochen, weil einige Wärter die Gefangenen demütigten. Lange hieß es, das sei ganz von selbst passiert. Der Forscher Thibault Le Texier hörte sich die Tonbänder an und schrieb 2019: Die Wärter hatten klare Hinweise bekommen, wie sie auftreten sollten. Zimbardo wies diese Kritik zurück.',
  [
    GespraechSchritt(
        'Der Leiter sagt: „Schlagen dürft ihr niemanden. Aber sie sollen spüren, dass ihr das Sagen habt.“',
        [
          GespraechAntwort('„Verstanden, ich bin streng.“',
              'Du weißt jetzt, was von dir erwartet wird. Das ist keine freie Entscheidung mehr, sondern eine Rolle.'),
          GespraechAntwort('„Was genau meinen Sie damit?“',
              'Gute Frage. Wer etwas genau sagen muss, verlangt oft weniger.',
              klar: true),
          GespraechAntwort('Nicken und nichts sagen.',
              'Für die anderen Wärter sieht es nach Zustimmung aus.'),
        ]),
    GespraechSchritt(
        'Nachts lässt ein anderer Wärter die Gefangenen immer wieder antreten und ihre Nummern aufsagen. Er lacht.',
        [
          GespraechAntwort('Mitmachen, es ist ja nur ein Spiel.',
              'Für die Gefangenen ist es längst keines mehr. Sie haben seit Stunden nicht geschlafen.'),
          GespraechAntwort('Wegschauen und freundlich bleiben.',
              'Auch das gab es damals: Wärter, die nett waren und nichts sagten. Geändert hat es nichts.'),
          GespraechAntwort('„Hör auf. Lass sie schlafen.“',
              'Es braucht nur einen, der es ausspricht. Dann trauen sich oft auch andere.',
              klar: true),
        ]),
    GespraechSchritt(
        'Ein Gefangener weint und will nach Hause. Der Leiter sagt, er soll sich zusammenreißen.',
        [
          GespraechAntwort('„Der Leiter wird schon wissen, was er tut.“',
              'Das dachten damals viele. Auch der Leiter steckte tief in seiner Rolle.'),
          GespraechAntwort('„Er hat Nein gesagt. Er darf gehen.“',
              'So sollte es sein. Heute müssen Versuche mit Menschen vorher geprüft werden, und jeder darf jederzeit aufhören.',
              klar: true),
          GespraechAntwort('Ihm heimlich eine Zigarette geben.',
              'Das ist nett gemeint. Nach Hause kommt er dadurch nicht.'),
        ]),
  ],
);

const versuchQuellen = {
  'gehorsam': [
    AktenQuelle('Stanley Milgram, 1963: die Arbeit im Original (englisch)',
        'https://www.psy.miami.edu/_assets/pdf/rpo-articles/milgram-1963.pdf'),
    AktenQuelle('Wikipedia, Milgram experiment, mit Kritik (englisch)',
        'https://en.wikipedia.org/wiki/Milgram_experiment'),
  ],
  'linien': [
    AktenQuelle('Wikipedia, Asch conformity experiments (englisch)',
        'https://en.wikipedia.org/wiki/Asch_conformity_experiments'),
    AktenQuelle('Franzen und Mader 2023: den Versuch wiederholt (englisch)',
        'https://pubmed.ncbi.nlm.nih.gov/38019779/'),
  ],
  'zuschauer': [
    AktenQuelle('Philpot und andere 2020: Wer hilft? (englisch)',
        'https://pubmed.ncbi.nlm.nih.gov/31157529/'),
    AktenQuelle('Wikipedia, Bystander effect (englisch)',
        'https://en.wikipedia.org/wiki/Bystander_effect'),
  ],
  'rollen': [
    AktenQuelle('Le Texier 2019: der Versuch kritisch untersucht (englisch)',
        'https://pubmed.ncbi.nlm.nih.gov/31380664/'),
    AktenQuelle('Wikipedia, Stanford prison experiment (englisch)',
        'https://en.wikipedia.org/wiki/Stanford_prison_experiment'),
  ],
};
