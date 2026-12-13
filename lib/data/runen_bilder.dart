// Real finds with runes, pictures from Wikimedia Commons.

import 'akten/akten_modell.dart';

const runenFunde = <AktenBild>[
  AktenBild(
    datei: 'werkzeuge/runen_kylver.webp',
    breite: 960,
    hoehe: 768,
    text:
        'Der Stein von Kylver auf Gotland, um 400. Auf ihm stehen die 24 '
        'Runen des älteren Alphabets in fester Reihenfolge.',
    herkunft: 'Helena Bonnevier, CC BY-SA 4.0',
    url:
        'https://commons.wikimedia.org/wiki/File:Kylverstenen_-_Historiska_museet_-_DIG_61030.jpg',
  ),
  AktenBild(
    datei: 'werkzeuge/runen_vadstena.webp',
    breite: 960,
    hoehe: 640,
    text:
        'Das Goldblech von Vadstena in Schweden, um 500. Am Rand stehen die '
        'Runen des älteren Alphabets in ihrer festen Reihenfolge.',
    herkunft: 'Ulf Bruxe, Statens historiska museum, CC BY-SA 2.5',
    url:
        'https://commons.wikimedia.org/wiki/File:Guldbrakteat_fr%C3%A5n_trakten_av_Vadstena.jpg',
  ),
  AktenBild(
    datei: 'werkzeuge/runen_hoerner.webp',
    breite: 960,
    hoehe: 640,
    text:
        'Die Goldhörner von Gallehus als Nachbildung in Kopenhagen. Auf dem '
        'kürzeren steht: Ich, Hlewagast, Holts Sohn, machte das Horn. Die '
        'echten Hörner wurden 1802 gestohlen und eingeschmolzen.',
    herkunft: 'Lestat (Jan Mehlich), CC BY-SA 3.0',
    url:
        'https://commons.wikimedia.org/wiki/File:Copenhagen_-_Nationalmuseet_-_Golden_horns_of_Gallehus.JPG',
  ),
];

/// Objects on which two or more runes share a stave.
const echteBinderunen = <AktenBild>[
  AktenBild(
    datei: 'werkzeuge/binde_jaersberg.webp',
    breite: 825,
    hoehe: 1100,
    text:
        'Der Stein von Järsberg in Schweden, 6. Jahrhundert. In seiner '
        'Inschrift teilen sich mehrere Runenpaare einen Stab.',
    herkunft: 'D.O.G.A, CC BY-SA 3.0',
    url: 'https://commons.wikimedia.org/wiki/File:J%C3%A4rsbergsstenen_2.JPG',
  ),
];

const runenGedichtBild = AktenBild(
  datei: 'werkzeuge/runen_gedicht.webp',
  breite: 670,
  hoehe: 972,
  text: 'Das altenglische Runengedicht im Druck von George Hickes, 1705.',
  herkunft: 'Humfrey Wanley und George Hickes, gemeinfrei',
  url: 'https://commons.wikimedia.org/wiki/File:Anglo-rune-poem.gif',
);

const odinAmBaumBild = AktenBild(
  datei: 'werkzeuge/runen_odin.webp',
  breite: 500,
  hoehe: 1011,
  text: 'Odin hängt am Weltenbaum. Zeichnung von Lorenz Frølich, 1895.',
  herkunft: 'Lorenz Frølich, gemeinfrei',
  url:
      'https://commons.wikimedia.org/wiki/File:The_Sacrifice_of_Odin_by_Fr%C3%B8lich.jpg',
);
