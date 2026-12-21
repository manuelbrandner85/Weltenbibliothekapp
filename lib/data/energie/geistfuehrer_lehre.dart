// What different traditions say about guides, from the pages named here.

import '../akten/akten_modell.dart';

class FuehrerLehre {
  const FuehrerLehre(this.titel, this.text, this.quellen);
  final String titel;
  final String text;
  final List<AktenQuelle> quellen;
}

const _wiki = 'https://en.wikipedia.org/wiki/';

const fuehrerLehren = [
  FuehrerLehre(
    'Schutzengel in Bibel und Kirche',
    'Im Buch Tobit begleitet der Erzengel Raphael den jungen Tobias auf seiner '
        'Reise, ohne sich zu erkennen zu geben. Psalm 91 spricht davon, dass '
        'Gott seinen Engeln befiehlt, dich auf allen Wegen zu behüten.\n\n'
        'Honorius von Autun lehrte im 12. Jahrhundert, jede Seele bekomme mit '
        'der Verbindung zum Körper ihren eigenen Engel. Thomas von Aquin '
        'verglich das Leben mit einer unsicheren Straße: Solange jemand '
        'unterwegs ist, hat er einen Engel als Wächter. In der jüdischen '
        'Überlieferung begleitet Lailah, der Engel der Nacht, einen Menschen '
        'von der Empfängnis bis über den Tod hinaus.',
    [
      AktenQuelle('Wikipedia: Guardian angel', '${_wiki}Guardian_angel'),
      AktenQuelle('Wikipedia: Schutzengel',
          'https://de.wikipedia.org/wiki/Schutzengel'),
    ],
  ),
  FuehrerLehre(
    'Arumburinga: der Doppelgänger bei den Arrernte',
    'Baldwin Spencer und Francis Gillen lebten Ende des 19. Jahrhunderts bei '
        'den Arrernte in Zentralaustralien. Sie berichten: Wenn ein '
        'Geistwesen in eine Frau eingeht und als Kind geboren wird, bleibt '
        'sein Doppel zurück, der Arumburinga. Er kann dem Menschen folgen, ihn '
        'auf die Jagd begleiten und wacht im Großen und Ganzen über ihn, aber '
        'nicht ununterbrochen.\n\n'
        'Das ist der Blick zweier Fremder aus jener Zeit. Es gibt in '
        'Australien sehr viele Völker mit eigenen Lehren. Manches davon ist '
        'geheim und gehört nur den Eingeweihten.',
    [
      AktenQuelle(
          'Spencer und Gillen, The Native Tribes of Central Australia, '
              'Kapitel 15, gemeinfrei',
          'https://sacred-texts.com/book/the-native-tribes-of-central-australia/'
              'chapter-xv-the-iruntarinia-and-arumburinga-or-spirit-individuals'),
      AktenQuelle(
          'Wikipedia: Aboriginal religion and mythology',
          '${_wiki}Australian_Aboriginal_religion_and_mythology'),
    ],
  ),
  FuehrerLehre(
    'Schutzgeister in Sibirien',
    'Die Ethnologin Maria Czaplicka sammelte vor dem Ersten Weltkrieg '
        'Berichte über sibirische Schamanen. Wer den Ruf annimmt, nimmt '
        'danach mehrere Geister an oder wenigstens einen, als Beschützer oder '
        'Diener. Durch sie kommt der Schamane mit der ganzen Geisterwelt in '
        'Verbindung. Der Ruf kann sich durch ein Tier, eine Pflanze oder einen '
        'anderen Gegenstand der Natur zeigen.\n\n'
        'Gesucht hat das kaum jemand freiwillig. Viele Berichte erzählen von '
        'Krankheit und Widerstand, bevor jemand den Ruf annahm.',
    [
      AktenQuelle(
          'M. A. Czaplicka, Shamanism in Siberia: Die Berufung, gemeinfrei',
          'https://sacred-texts.com/book/shamanism-in-siberia/'
              'a-the-shaman-s-vocation'),
    ],
  ),
  FuehrerLehre(
    'Geistführer im Spiritismus',
    'Allan Kardec veröffentlichte 1857 in Paris das „Buch der Geister“. Darin '
        'steht: Jeder hat einen eigenen schützenden Geist, auch Schutzengel '
        'genannt, der über ihn wacht. Für den Geist selbst ist das eine '
        'Aufgabe, an der er wächst.\n\n'
        'Es gab Widerspruch aus den eigenen Reihen. Das Medium E. W. Wallis '
        'warnte, die Vorstellung eines Führers könne Menschen klein machen. '
        'Wer jede Entscheidung abgibt, verliert die eigene Kraft.',
    [
      AktenQuelle(
          'Wikipedia: The Spirits’ Book', '${_wiki}The_Spirits%27_Book'),
      AktenQuelle('Wikipedia: Spirit guide', '${_wiki}Spirit_guide'),
    ],
  ),
  FuehrerLehre(
    'Ahnen in Westafrika',
    'In manchen Überlieferungen Westafrikas bleiben die Ahnen als „lebende '
        'Tote“ nah. Sie nehmen mitfühlend Anteil am Alltag ihrer Nachkommen. '
        'Der Führer ist hier kein fremdes Wesen, sondern Familie.',
    [AktenQuelle('Wikipedia: Spirit guide', '${_wiki}Spirit_guide')],
  ),
  FuehrerLehre(
    'Philemon: der Begleiter von C. G. Jung',
    '1913 sah der Psychiater Carl Gustav Jung im Traum einen alten Mann mit '
        'den Flügeln eines Eisvogels und den Hörnern eines Stiers. In der Hand '
        'hielt er einen Schlüsselbund. Jung malte ihn. In denselben Tagen fand '
        'er in seinem Garten einen toten Eisvogel, einen Vogel, den man bei '
        'Zürich selten sieht.\n\n'
        'Er nannte den Alten Philemon und sprach beim Gehen im Garten mit ihm. '
        'Für Jung war er überlegene Einsicht, eine Art Lehrer. Er habe Dinge '
        'gesagt, die Jung selbst nie gedacht hatte. Jung sah in ihm eine '
        'Gestalt der eigenen Seele, und trotzdem wirklich.',
    [
      AktenQuelle('Philemon Foundation: Who is Philemon?',
          'https://philemonfoundation.org/about-philemon/who-is-philemon/'),
      AktenQuelle('Wikipedia: The Red Book (Jung)',
          '${_wiki}The_Red_Book_(Jung)'),
    ],
  ),
];
