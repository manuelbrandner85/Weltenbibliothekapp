// Physics behind the simulator: history and entanglement.

import '../akten/akten_modell.dart';
import '../erklaert/erklaert_modell.dart';

/// What the simulation shows, told with something from daily life.
const quantenAlltag = <String>[
  'Stell dir zwei Steine vor, die du nebeneinander in einen See wirfst. Wo '
  'sich die Ringe treffen, türmen sie sich auf oder heben sich auf. Genau '
  'das macht hier das Licht. Unten siehst du, wo es auf dem Schirm hell wird '
  'und wo es dunkel bleibt.',
  'Denk an eine Gitarrensaite. Sie ist an beiden Enden fest und kann nur in '
  'ganzen Bögen schwingen: einer, zwei, drei. So geht es auch einem '
  'Teilchen, das eingesperrt ist. Wo der Bogen groß ist, triffst du es am '
  'ehesten an.',
  'Roll eine Kugel gegen einen Hügel. Ist sie zu langsam, rollt sie zurück. '
  'Ein Elektron kann trotzdem auf der anderen Seite auftauchen. Je dünner '
  'der Berg, desto öfter gelingt es. Die Welle wird im Berg kleiner, aber '
  'sie hört nicht auf.',
  'Fotografiere ein fahrendes Rad. Mit kurzer Belichtung siehst du genau, wo '
  'es ist, aber nicht, wie schnell es fährt. Mit langer Belichtung siehst du '
  'den Streifen seiner Bewegung, aber keinen genauen Ort. Beides zugleich '
  'geht nicht. Das Bild hilft beim Vorstellen. Bei den kleinsten Teilchen '
  'liegt es nicht an der Kamera, sondern an ihnen selbst.',
];

const physikBereich = ErklaertBereich(
  id: 'physik',
  titel: 'Verstehen, was dahintersteckt',
  kurz: 'Die Geschichte der Quanten und das Rätsel der Verschränkung',
  einleitung: 'Die Simulationen zeigen dir, was passiert. Hier liest du, wie '
      'Menschen darauf gekommen sind und was Verschränkung wirklich kann.',
  foto: 'assets/images/tools/ursprung_quanten.webp',
  themen: [
    ErklaertThema(
      id: 'wie_es_anfing',
      titel: 'Wie die Quanten entdeckt wurden',
      kurz: 'Vom Doppelspalt 1807 bis zum berühmten Foto von 1927',
      titelbild: AktenBild(
        datei: 'ursprung/solvay.webp',
        breite: 1216,
        hoehe: 880,
        text:
            'Das Treffen in Brüssel im Oktober 1927. Vorne in der Mitte '
            'sitzt Albert Einstein, links Marie Curie, hinten rechts steht '
            'Werner Heisenberg.',
        herkunft: 'Benjamin Couprie, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Solvay_conference_1927.j'
            'pg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Ein Mann und zwei Löcher',
          'Thomas Young war Arzt in London. Er ließ Licht durch zwei kleine '
          'Öffnungen fallen und sah dahinter keine zwei Flecken, sondern '
          'viele Streifen. So etwas kannte man von Wasserwellen, die sich '
          'kreuzen. 1807 druckte er seine Zeichnung dazu. Für ihn war damit '
          'klar, dass Licht eine Welle ist.',
          quellen: [
            AktenQuelle(
                'Thomas Young: A Course of Lectures, 1807, bei archive.org',
                'https://archive.org/details/lecturescourseof02younrich'),
          ],
          bilder: [
            AktenBild(
              datei: 'ursprung/young.webp',
              breite: 532,
              hoehe: 382,
              text:
                  'Thomas Youngs Zeichnung von 1807: Licht fällt durch zwei '
                  'feine Spalte. Dahinter laufen helle und dunkle Streifen '
                  'auseinander.',
              herkunft: 'Thomas Young (Life time: 1773-1829), gemeinfrei, '
                  'Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Young-Thomas-Lectu'
                  'res1807-Plate_XXX-fig442-dbl_slit.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Licht kommt in Päckchen',
          'Im Jahr 1900 wollte Max Planck erklären, warum glühende Körper '
          'erst rot und dann weiß leuchten. Seine Rechnung ging nur auf, '
          'wenn Energie in kleinen festen Portionen abgegeben wird. Er '
          'nannte sie Quanten. Albert Einstein zeigte 1905, dass auch Licht '
          'selbst aus solchen Portionen besteht. Licht verhält sich also wie '
          'eine Welle und kommt trotzdem in einzelnen Päckchen an.',
          quellen: [
            AktenQuelle(
                'Nobelpreis 1918 für Max Planck',
                'https://www.nobelprize.org/prizes/physics/1918/summary/'),
            AktenQuelle(
                'Nobelpreis 1921 für Albert Einstein',
                'https://www.nobelprize.org/prizes/physics/1921/summary/'),
          ],
        ),
        AktenAbschnitt(
          'Ein Nebel statt einer Bahn',
          'Werner Heisenberg war 25, als er 1927 beschrieb, dass Ort und '
          'Bewegung eines Teilchens nie zugleich ganz genau feststehen. Das '
          'liegt nicht an schlechten Messgeräten. Es gehört zur Natur der '
          'kleinsten Dinge. Ein Elektron läuft deshalb nicht auf einer Bahn '
          'um den Atomkern wie ein Planet. Man kann nur sagen, wo es '
          'wahrscheinlich anzutreffen ist.',
          quellen: [
            AktenQuelle(
                'Nobelpreis 1932 für Werner Heisenberg',
                'https://www.nobelprize.org/prizes/physics/1932/summary/'),
          ],
          bilder: [
            AktenBild(
              datei: 'ursprung/heisenberg.webp',
              breite: 497,
              hoehe: 789,
              text:
                  'Werner Heisenberg um 1933.',
              herkunft: 'CC BY-SA 3.0 de, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Bundesarchiv_Bild1'
                  '83-R57262,_Werner_Heisenberg.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Das Treffen von 1927',
          'Im Oktober 1927 kamen 29 Forscher in Brüssel zusammen. 17 von '
          'ihnen hatten einen Nobelpreis oder bekamen später einen. Marie '
          'Curie war die einzige Frau. Einstein und Niels Bohr stritten '
          'tagelang. Einstein wollte nicht glauben, dass in der Natur echter '
          'Zufall herrscht. Bohr hielt dagegen. Bis heute rechnet die Physik '
          'so, wie Bohr und seine Mitstreiter es vorschlugen. Was es über '
          'die Welt bedeutet, darüber wird weiter gestritten.',
          quellen: [
            AktenQuelle(
                'Solvay-Institute in Brüssel über die Konferenzen',
                'https://www.solvayinstitutes.be/'),
          ],
        ),
      ],
      verweise: [
        Verweis(
            'Einstein und die Relativität',
            'erklaert',
            'wissenschaft/relativitaet'),
        Verweis(
            'Was ist Zeit?',
            'erklaert',
            'wissenschaft/zeit'),
      ],
      frage: 'Einstein sagte, Gott würfle nicht. Was denkst du: Gibt es echten '
          'Zufall?',
    ),
    ErklaertThema(
      id: 'verschraenkung',
      titel: 'Verschränkung: verbunden über jede Entfernung',
      kurz: 'Was zwei Teilchen gemeinsam haben und warum daraus kein Telefon '
          'wird',
      abschnitte: [
        AktenAbschnitt(
          'Ein Paar Handschuhe, nur seltsamer',
          'Stell dir vor, du packst ein Paar Handschuhe in zwei Schachteln '
          'und schickst eine nach Japan. Öffnest du deine und findest den '
          'linken, weißt du sofort, dass in Japan der rechte liegt. Das ist '
          'noch nichts Besonderes. Bei zwei verschränkten Teilchen steht '
          'vorher aber noch gar nicht fest, welches links und welches rechts '
          'ist. Erst beim Messen zeigt es sich, und trotzdem passen beide '
          'Ergebnisse immer zusammen.',
        ),
        AktenAbschnitt(
          'Nachgemessen',
          'John Bell fand 1964 eine Rechnung, mit der man prüfen kann, ob '
          'die Ergebnisse heimlich schon vorher feststanden. Alain Aspect, '
          'John Clauser und Anton Zeilinger haben das in vielen Versuchen '
          'gemessen. Die Antwort war nein, jedenfalls nicht auf die einfache '
          'Art wie beim Handschuh. 2022 bekamen sie dafür den Nobelpreis. '
          'Ein chinesischer Satellit hat verschränkte Lichtteilchen an zwei '
          'Orte geschickt, die rund 1.200 Kilometer auseinanderliegen.',
          quellen: [
            AktenQuelle(
                'Nobelpreis 2022 für Aspect, Clauser und Zeilinger',
                'https://www.nobelprize.org/prizes/physics/2022/summary/'),
            AktenQuelle(
                'Yin und andere 2017: Verschränkung über 1.200 Kilometer',
                'https://arxiv.org/abs/1707.01339'),
          ],
        ),
        AktenAbschnitt(
          'Warum man damit nicht telefonieren kann',
          'Oft heißt es, Verschränkung beweise Gedankenübertragung oder '
          'Nachrichten schneller als das Licht. Das gibt sie nicht her. Wer '
          'sein Teilchen misst, bekommt ein zufälliges Ergebnis und kann es '
          'nicht aussuchen. Erst wenn beide Seiten ihre Listen vergleichen, '
          'sehen sie die Übereinstimmung. Und dafür brauchen sie ein ganz '
          'gewöhnliches Gespräch.',
          quellen: [
            AktenQuelle(
                'Österreichische Akademie der Wissenschaften: Quantenphysik '
                'in Wien',
                'https://www.oeaw.ac.at/iqoqi-wien'),
          ],
        ),
        AktenAbschnitt(
          'Wozu es trotzdem gut ist',
          'Mit verschränkten Teilchen lassen sich geheime Schlüssel '
          'erzeugen. Hört jemand mit, verändert er die Messung und fällt '
          'auf. Auch Quantencomputer brauchen Verschränkung. Einen Beleg '
          'dafür, dass zwei Menschen auf diese Weise verbunden sind, gibt es '
          'nicht. Als Bild für Nähe über große Entfernung nutzen es viele '
          'trotzdem gern.',
        ),
      ],
      verweise: [
        Verweis(
            'Akte: Leben wir in einer Simulation?',
            'akte',
            'bewusstsein/bewusstsein_simulation'),
        Verweis(
            'Was ein Quantencomputer kann',
            'erklaert',
            'wissenschaft/quanten'),
        Verweis(
            'Chaos: Wenn ein Hauch alles ändert',
            'erklaert',
            'wissenschaft/chaos'),
      ],
      frage: 'Kennst du das Gefühl, mit jemandem verbunden zu sein, der weit '
          'weg ist? Was macht es aus?',
    ),
  ],
);
