// Where the sigils come from. Austin Osman Spare described the method in
// "The Book of Pleasure" (1913); only one short sentence of it is quoted.

class SigillenStation {
  const SigillenStation(this.wann, this.text, this.quelle, this.url);
  final String wann;
  final String text;
  final String quelle;
  final String url;
}

const _wikiSigil = 'https://en.wikipedia.org/wiki/Sigil';
const _wikiBuch = 'https://en.wikipedia.org/wiki/The_Book_of_Pleasure';
const sigillenBuchUrl = 'https://archive.org/download/andrew.chumbleyazoetia/'
    'Book%20of%20Pleasure.pdf';

const sigillenZitat =
    'Sigils are made by combining the letters of the alphabet simplified.';
const sigillenZitatDeutsch =
    'Sigillen entstehen, indem man die Buchstaben des Alphabets vereinfacht '
    'und verbindet. (Unsere Übersetzung)';

const sigillenGeschichte = <SigillenStation>[
  SigillenStation(
      'Mittelalter',
      'Das Wort kommt vom lateinischen sigillum, Siegel. In alten '
          'Zauberbüchern sind Sigillen die Zeichen von Engeln und Geistern.',
      'Wikipedia: Sigil (englisch)',
      _wikiSigil),
  SigillenStation(
      '1913',
      'Der englische Maler Austin Osman Spare gibt „The Book of Pleasure“ '
          'selbst heraus. Bei ihm steht das Zeichen nicht mehr für einen Geist, '
          'sondern für einen eigenen Wunsch.',
      'Wikipedia: The Book of Pleasure (englisch)',
      _wikiBuch),
  SigillenStation(
      'Ab den 1970er-Jahren',
      'Die Chaosmagie macht Spares Weg bekannt. Üblich wird, doppelte '
          'Buchstaben zu streichen und aus dem Rest ein Zeichen zu bauen.',
      'Wikipedia: Sigil (englisch)',
      _wikiSigil),
];
