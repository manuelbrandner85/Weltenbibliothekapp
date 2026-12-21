// Original photos for the cases of earlier lives, from Wikimedia Commons.

import '../akten/akten_modell.dart';

/// Key: id of the case, or 'forschung' for the part about research.
const lebensFallBilder = <String, AktenBild>{
  'forschung': AktenBild(
    datei: 'energie/fruehere_leben/stevenson_1952.webp',
    breite: 500,
    hoehe: 648,
    text: 'Ian Stevenson, 1952 in der Fachzeitschrift Postgraduate Medicine '
        'abgebildet',
    herkunft: 'Postgraduate Medicine 1952, Fotograf unbekannt, gemeinfrei, '
        'Wikimedia Commons',
    url: 'https://commons.wikimedia.org/wiki/'
        'File:Ian_Stevenson_(Postgraduate_Medicine,_1952).jpg',
  ),
  'dorothy_eady': AktenBild(
    datei: 'energie/fruehere_leben/abydos.webp',
    breite: 1280,
    hoehe: 853,
    text: 'Reliefblöcke vor dem Tempel Sethos I. in Abydos',
    herkunft: 'Panegyrics of Granovetter, CC BY-SA 2.0, Wikimedia Commons',
    url: 'https://commons.wikimedia.org/wiki/'
        'File:26848-_blocks_and_facade_outside_Seti_I%27s_temple_at_Abydos.jpg',
  ),
};
