// Inventions that were kept secret and published decades later, with the
// original drawings (US patents, free of copyright, via Google Patents).

import '../../services/original_werk.dart';
import '../akten/akten_modell.dart';
import 'verborgen_modell.dart';

const _g = 'https://patentimages.storage.googleapis.com';
const _frei = 'US-Patentamt über Google Patents, gemeinfrei';

const geheimeErfindungen = <VerborgenFall>[
  VerborgenFall(
    id: 'patent_friedman',
    titel: 'Die Maschine des William Friedman',
    zeit: 'angemeldet 1933, erteilt 2000',
    kurz: 'Der beste Codeknacker der USA wartete 67 Jahre auf sein Patent und '
        'erlebte es nicht mehr.',
    belegt: 'William Friedman meldete am 25. Juli 1933 und am 23. Oktober 1936 '
        'zwei Chiffriergeräte an. Ihre Idee steckte in der SIGABA, der '
        'wichtigsten Schlüsselmaschine der USA im Zweiten Weltkrieg. Eine '
        'freigegebene Liste der NSA führt beide Anmeldungen als vertraulich. '
        'Die Patente erschienen am 1. August und am 10. Oktober 2000.',
    originale: [
      OriginalWerk(
        titel: 'Patent 6.097.812, Chiffriersystem',
        herkunft: _frei,
        url: 'https://patents.google.com/patent/US6097812A/en',
        satz: 'Angemeldet 1933, erteilt im Jahr 2000.',
        seiten: [
          OriginalSeite(
              '$_g/cc/da/68/0a74f04c940fc4/US6097812-drawings-page-2.png',
              label: 'Zeichnung 1'),
          OriginalSeite(
              '$_g/c1/1a/ac/7abb0bfef24052/US6097812-drawings-page-3.png',
              label: 'Zeichnung 2'),
        ],
      ),
      OriginalWerk(
        titel: 'Patent 6.130.946, Chiffriergeräte',
        herkunft: _frei,
        url: 'https://patents.google.com/patent/US6130946A/en',
        satz: 'Angemeldet 1936, erteilt im Jahr 2000.',
        seiten: [
          OriginalSeite(
              '$_g/3c/5f/59/613320d9fb1778/US6130946-drawings-page-2.png',
              label: 'Zeichnung 1'),
          OriginalSeite(
              '$_g/75/90/82/4f114a03a24625/US6130946-drawings-page-3.png',
              label: 'Zeichnung 2'),
          OriginalSeite(
              '$_g/6f/b3/20/3cc53e4790da09/US6130946-drawings-page-4.png',
              label: 'Zeichnung 3'),
        ],
      ),
    ],
    quellen: [
      AktenQuelle('NSA, freigegebene Liste der geheimen Anmeldungen',
          'https://www.nsa.gov/Portals/75/documents/news-features/declassified-documents/friedman-documents/patent-equipment/FOLDER_076/41709289074860.pdf'),
    ],
  ),
  VerborgenFall(
    id: 'patent_sigaba',
    titel: 'SIGABA',
    zeit: 'angemeldet 1944, erteilt 2001',
    kurz: 'Die Schlüsselmaschine, die im Krieg nach heutigem Wissen niemand '
        'brach.',
    belegt: 'Laurance Safford und Donald Seiler meldeten ihre Steuerung für '
        'die Walzen am 15. Dezember 1944 an. Das Patent erschien erst am 16. '
        'Januar 2001. Da war der Krieg 55 Jahre vorbei.',
    originale: [
      OriginalWerk(
        titel: 'Patent 6.175.625',
        herkunft: _frei,
        url: 'https://patents.google.com/patent/US6175625B1/en',
        satz: 'Die Walzen und ihre Steuerung.',
        seiten: [
          OriginalSeite(
              '$_g/6a/33/a5/2aea7ca92f9268/US6175625-drawings-page-2.png',
              label: 'Zeichnung 1'),
          OriginalSeite(
              '$_g/a4/91/fc/7595dd2339946c/US6175625-drawings-page-3.png',
              label: 'Zeichnung 2'),
          OriginalSeite(
              '$_g/a5/0b/ba/4ee2b58c446e4b/US6175625-drawings-page-4.png',
              label: 'Zeichnung 3'),
          OriginalSeite(
              '$_g/95/b2/d6/55ce99080b906a/US6175625-drawings-page-5.png',
              label: 'Zeichnung 4'),
        ],
      ),
    ],
    quellen: [
      AktenQuelle('Google Patents, US 6.175.625',
          'https://patents.google.com/patent/US6175625B1/en'),
      AktenQuelle('Wikipedia, SIGABA (englisch)',
          'https://en.wikipedia.org/wiki/SIGABA'),
    ],
  ),
  VerborgenFall(
    id: 'patent_sigsaly',
    titel: 'SIGSALY, das geheime Telefon',
    zeit: 'angemeldet 1941, erteilt 1976',
    kurz: 'Darüber sprachen Churchill und sein Stab mit Washington. Erst '
        '1976 durfte die Öffentlichkeit davon erfahren.',
    belegt: 'Die Anlage zerlegte eine Stimme in Zahlen und mischte sie mit '
        'Rauschen von einer Schallplatte. Nur wer dieselbe Platte zur selben '
        'Zeit abspielte, verstand das Gespräch. Über 3.000 geheime '
        'Besprechungen liefen so. Entwickelt wurde sie in den '
        'Bell-Laboratorien. Laut NSA blieb alles bis 1976 geheim. Am 29. Juni '
        'jenes Jahres erschienen die Patente, 35 Jahre nach der Anmeldung.',
    originale: [
      OriginalWerk(
        titel: 'Patent 3.967.067, geheime Telefonie',
        herkunft: _frei,
        url: 'https://patents.google.com/patent/US3967067A/en',
        satz: 'Angemeldet von Ralph Potter am 24. September 1941.',
        seiten: [
          OriginalSeite(
              '$_g/83/8f/a4/23a676529416d3/US3967067-drawings-page-2.png',
              label: 'Zeichnung 1'),
          OriginalSeite(
              '$_g/7f/24/65/607d4ff96287e2/US3967067-drawings-page-3.png',
              label: 'Zeichnung 2'),
          OriginalSeite(
              '$_g/e8/24/01/8a1221b935eae3/US3967067-drawings-page-4.png',
              label: 'Zeichnung 3'),
        ],
      ),
      OriginalWerk(
        titel: 'Patent 3.967.066, geheime Telefonie',
        herkunft: _frei,
        url: 'https://patents.google.com/patent/US3967066A/en',
        satz: 'Angemeldet von Robert Mathes am selben Tag.',
        seiten: [
          OriginalSeite(
              '$_g/83/07/c1/08cf1562e01445/US3967066-drawings-page-2.png',
              label: 'Zeichnung 1'),
          OriginalSeite(
              '$_g/33/bf/14/11ed64f6c518ae/US3967066-drawings-page-3.png',
              label: 'Zeichnung 2'),
          OriginalSeite(
              '$_g/b8/3d/85/4c5153457e2c6d/US3967066-drawings-page-4.png',
              label: 'Zeichnung 3'),
          OriginalSeite(
              '$_g/48/4d/13/1cca73aa501071/US3967066-drawings-page-5.png',
              label: 'Zeichnung 4'),
        ],
      ),
    ],
    quellen: [
      AktenQuelle('NSA, SIGSALY (PDF, englisch)',
          'https://media.defense.gov/2021/Jul/13/2002761542/-1/-1/0/SIGSALY.PDF'),
    ],
  ),
  VerborgenFall(
    id: 'patent_reaktor',
    titel: 'Das Patent auf den Atomreaktor',
    zeit: 'angemeldet 1944, erteilt 1955',
    kurz: 'Enrico Fermi und Leo Szilard ließen sich den Reaktor patentieren. '
        'Lesen durfte es elf Jahre lang niemand.',
    belegt: 'Die Anmeldung stammt vom 19. Dezember 1944, als die Atombombe '
        'noch im Bau war. Das Patent gehörte der US-Regierung und wurde unter '
        'Verschluss gehalten. Erst als der Inhalt freigegeben war, erschien '
        'es, am 17. Mai 1955. Der Historiker Alex Wellerstein hat den Weg der '
        'geheimen Atompatente in den Akten nachgezeichnet.',
    originale: [
      OriginalWerk(
        titel: 'Patent 2.708.656, Neutronenreaktor',
        herkunft: _frei,
        url: 'https://patents.google.com/patent/US2708656A/en',
        satz: 'So zeichneten Fermi und Szilard den ersten Reaktor.',
        seiten: [
          OriginalSeite(
              '$_g/5a/65/54/9c25064f29a294/US2708656-drawings-page-1.png',
              label: 'Zeichnung 1'),
          OriginalSeite(
              '$_g/10/fc/e1/a9951d38ae7e83/US2708656-drawings-page-2.png',
              label: 'Zeichnung 2'),
          OriginalSeite(
              '$_g/75/62/4a/25b82ecd117be4/US2708656-drawings-page-3.png',
              label: 'Zeichnung 3'),
          OriginalSeite(
              '$_g/74/69/17/963e968633d014/US2708656-drawings-page-4.png',
              label: 'Zeichnung 4'),
        ],
      ),
    ],
    quellen: [
      AktenQuelle('Alex Wellerstein, Restricted Data (englisch)',
          'https://blog.nuclearsecrecy.com/?p=1098'),
      AktenQuelle('Brief der Atomenergiekommission, 23.5.1955',
          'https://library.ucsd.edu/dc/object/bb4540814d/_1.pdf/download'),
    ],
  ),
  VerborgenFall(
    id: 'patent_szilard',
    titel: 'Die Kettenreaktion',
    zeit: 'angemeldet 1934, veröffentlicht 1949',
    kurz: 'Leo Szilard ahnte, was er da erfand, und bat selbst um '
        'Geheimhaltung.',
    belegt: 'Im Juni 1934 meldete Szilard in London ein Patent an, das die '
        'nukleare Kettenreaktion beschrieb. 1936 wurde es angenommen. Auf '
        'seinen Wunsch blieb die Schrift nach Paragraf 30 des britischen '
        'Patentgesetzes unveröffentlicht. Sie erschien erst im September '
        '1949, vier Jahre nach Hiroshima.',
    quellen: [
      AktenQuelle('Alex Wellerstein, Restricted Data (englisch)',
          'https://blog.nuclearsecrecy.com/?p=5110'),
    ],
  ),
  VerborgenFall(
    id: 'patent_heute',
    titel: 'Und heute?',
    zeit: 'Stand Ende September 2024',
    kurz: '6.471 Erfindungen liegen allein in den USA unter Verschluss.',
    erzaehlt: 'Unter den geheimen Patenten seien Motoren ohne Treibstoff und '
        'Heilmittel, die man der Welt vorenthalte.',
    belegt: 'Die Zahl ist amtlich: 6.471 Anordnungen zur Geheimhaltung galten '
        'Ende des Haushaltsjahres 2024, 356 davon waren neu. Worum es in den '
        'einzelnen Anmeldungen geht, ist nicht öffentlich. Die Fälle, die '
        'später freikamen und hier stehen, betrafen Verschlüsselung, Funk und '
        'Atomtechnik.',
    quellen: [
      AktenQuelle('Federation of American Scientists, Statistik (englisch)',
          'https://sgp.fas.org/othergov/invention/stats.html'),
    ],
  ),
];
