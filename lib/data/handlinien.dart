// The four main lines of the palm. The readings are those of Cheiro
// ("Palmistry for All", Project Gutenberg 20480), in our own words. What he
// read about illness and length of life is left out on purpose.

class HandMerkmal {
  const HandMerkmal(this.form, this.deutung);

  /// What you see on your hand.
  final String form;

  /// What Cheiro read in it.
  final String deutung;
}

class Handlinie {
  const Handlinie({
    required this.id,
    required this.name,
    required this.verlauf,
    required this.thema,
    required this.merkmale,
    required this.frage,
  });

  final String id;
  final String name;

  /// How to find it.
  final String verlauf;
  final String thema;
  final List<HandMerkmal> merkmale;
  final String frage;
}

const cheiroUrl = 'https://www.gutenberg.org/ebooks/20480';

const handlinien = <Handlinie>[
  Handlinie(
    id: 'herz',
    name: 'Herzlinie',
    verlauf: 'Die oberste der drei großen Querlinien. Sie läuft unter den '
        'Fingern entlang bis zur Kante unter dem kleinen Finger.',
    thema: 'Gefühl und Zuneigung',
    merkmale: [
      HandMerkmal(
          'Sie reicht bis unter den Zeigefinger',
          'Wer so eine Linie hat, liebt treu und hat hohe Ansprüche an sich '
              'und an andere.'),
      HandMerkmal(
          'Sie endet zwischen Zeigefinger und Mittelfinger',
          'Das steht für ruhige, tiefe Gefühle. Man zeigt sie wenig, tut für '
              'die eigenen Menschen aber sehr viel.'),
      HandMerkmal(
          'Sie endet unter dem Mittelfinger',
          'Das gilt als Zeichen für jemanden, der zurückhaltend ist und genau '
              'weiß, was er will.'),
    ],
    frage: 'Wem möchtest du öfter zeigen, dass du ihn magst?',
  ),
  Handlinie(
    id: 'kopf',
    name: 'Kopflinie',
    verlauf: 'Die mittlere Linie. Sie beginnt zwischen Daumen und Zeigefinger '
        'und läuft quer durch die Hand.',
    thema: 'Denken und Entscheiden',
    merkmale: [
      HandMerkmal(
          'Sie läuft gerade quer durch die Hand',
          'Das steht für praktisches Denken und dafür, dass man einen Plan '
              'auch durchzieht.'),
      HandMerkmal('Sie biegt sich nach unten',
          'Das gilt als Zeichen für Fantasie und einen Sinn für Kunst.'),
      HandMerkmal(
          'Sie teilt sich am Ende in zwei Äste',
          'Man sieht oft beide Seiten einer Sache. Cheiro riet solchen '
              'Menschen, ihrem ersten Einfall zu folgen.'),
      HandMerkmal(
          'Am Anfang liegt ein Abstand zur Lebenslinie',
          'Das steht für einen unabhängigen Kopf und schnelle '
              'Entscheidungen.'),
    ],
    frage: 'Welche Entscheidung schiebst du gerade vor dir her?',
  ),
  Handlinie(
    id: 'leben',
    name: 'Lebenslinie',
    verlauf: 'Sie läuft im Bogen um den Daumenballen bis zum Handgelenk. Über '
        'die Länge deines Lebens sagt sie nichts.',
    thema: 'Kraft und Antrieb',
    merkmale: [
      HandMerkmal('Sie beginnt hoch, nah am Zeigefinger',
          'Das steht für Ehrgeiz und dafür, dass man sich gut im Griff hat.'),
      HandMerkmal('Sie beginnt tiefer, nah am Daumen',
          'Das gilt als Zeichen für ein Temperament, das schnell hochkocht.'),
      HandMerkmal(
          'Kleine Linien steigen von ihr nach oben',
          'Jede davon steht für eine Zeit, in der man sich besonders '
              'angestrengt hat.'),
    ],
    frage: 'Wofür hast du gerade viel Kraft, und wofür fehlt sie dir?',
  ),
  Handlinie(
    id: 'schicksal',
    name: 'Schicksalslinie',
    verlauf: 'Sie läuft senkrecht durch die Mitte der Hand auf den '
        'Mittelfinger zu. Nicht jede Hand hat sie.',
    thema: 'Dein eigener Weg',
    merkmale: [
      HandMerkmal(
          'Sie beginnt an der Lebenslinie',
          'Wer so eine Linie hat, verdankt seinen Erfolg der eigenen '
              'Anstrengung.'),
      HandMerkmal('Sie beginnt in der Mitte am Handgelenk',
          'Das gilt als Zeichen für einen geraden Weg mit viel Glück.'),
      HandMerkmal(
          'Sie beginnt am Handballen unter dem kleinen Finger',
          'Das steht für ein bewegtes Leben, in dem andere Menschen viel '
              'mitentscheiden.'),
      HandMerkmal(
          'Ich sehe keine',
          'Cheiro schrieb, manche Menschen bauten ihr Schicksal von Tag zu '
              'Tag selbst.'),
    ],
    frage: 'Was hast du in deinem Leben ganz allein entschieden?',
  ),
];
