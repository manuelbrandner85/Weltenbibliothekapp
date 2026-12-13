// Old and real pictures for the origin cards of the Spirit tools, from
// Wikimedia Commons.

import 'akten/akten_modell.dart';

const handkarteBild = AktenBild(
  datei: 'werkzeuge/hand_karte.webp',
  breite: 721,
  hoehe: 1100,
  text:
      'Eine rechte Hand mit den Linien, wie sie Handleser benennen. Alter '
      'Kupferstich.',
  herkunft: 'Francis Hermann van Houe, gemeinfrei',
  url:
      'https://commons.wikimedia.org/wiki/File:Plate_XXII-_Palmistry_chart_of_right_hand_-_DPLA_-_2e7beac1623e708c1e7a59732d068151.jpg',
);

/// Key as in [ueberlieferungen].
const werkzeugBilder = <String, List<AktenBild>>{
  'handlinien': [
    handkarteBild,
    AktenBild(
      datei: 'werkzeuge/hand_buch.webp',
      breite: 701,
      hoehe: 1100,
      text:
          'Ein Mann lässt sich die Hand lesen. Holzschnitt aus „Die Kunst '
          'der Chiromantzey“ von Johannes Indagine, deutsch zuerst 1523.',
      herkunft: 'unbekannt, CC BY 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Die_Kunst_der_Chiromantzey._Wellcome_L0019819.jpg',
    ),
    AktenBild(
      datei: 'werkzeuge/hand_1648.webp',
      breite: 839,
      hoehe: 1100,
      text: 'Drei Hände aus einer englischen Handschrift zum Handlesen, 1648.',
      herkunft: 'unbekannt, CC BY 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Illustration_of_3_hands_in_Chyromancy_Wellcome_L0068571.jpg',
    ),
  ],
  'aura': [
    AktenBild(
      datei: 'werkzeuge/aura_mensch.webp',
      breite: 500,
      hoehe: 929,
      text:
          'So stellte sich Charles Webster Leadbeater die Aura eines '
          'gewöhnlichen Menschen vor. Tafel aus seinem Buch „Man Visible and '
          'Invisible“.',
      herkunft: 'Charles Webster Leadbeater (1847-1934), gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:LeadbeaterMentalDurchschnitt.jpg',
    ),
    AktenBild(
      datei: 'werkzeuge/aura_farben.webp',
      breite: 500,
      hoehe: 720,
      text: 'Leadbeaters Farbtafel. Jeder Farbe ordnete er ein Gefühl zu.',
      herkunft: 'Charles Webster Leadbeater (1847-1934), gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:LeadbeaterFarbtafelGef%C3%BChle.jpg',
    ),
  ],
  'traum': [
    AktenBild(
      datei: 'werkzeuge/traum_fuessli.webp',
      breite: 960,
      hoehe: 771,
      text:
          '„Der Nachtmahr“ von Johann Heinrich Füssli, 1781. Auf der '
          'Schläferin hockt ein Alb, von ihm hat der Albtraum seinen Namen.',
      herkunft: 'Henry Fuseli, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Johann_Heinrich_F%C3%BCssli_-_The_Nightmare_55.5.A-d1-2019-04-15.jpg',
    ),
  ],
  'tarot': [
    AktenBild(
      datei: 'werkzeuge/tarot_narr.webp',
      breite: 330,
      hoehe: 656,
      text:
          'Der Narr aus dem Visconti-Sforza-Tarot, um 1450. Diese Karten '
          'wurden für den Hof in Mailand von Hand gemalt.',
      herkunft: 'Bonifacio Bembo, Antonio Cicognara, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Visconti-sforza-00-fool.jpg',
    ),
  ],
  'schamanen': [
    AktenBild(
      datei: 'werkzeuge/schamane_witsen.webp',
      breite: 500,
      hoehe: 264,
      text:
          'Eine der ältesten Darstellungen eines Schamanen in Europa, von '
          'Nicolaas Witsen, Ende des 17. Jahrhunderts.',
      herkunft: 'unbekannt, gemeinfrei',
      url: 'https://commons.wikimedia.org/wiki/File:Witsen%27s_Shaman.JPG',
    ),
  ],
  'enneagramm': [
    AktenBild(
      datei: 'werkzeuge/nine.webp',
      breite: 960,
      hoehe: 640,
      text:
          'Der Steinkreis Nine Ladies in England. Neun Steine aus der '
          'Bronzezeit stehen hier im Kreis, wie die neun Punkte des '
          'Enneagramms.',
      herkunft: 'PaleCloudedWhite, CC BY-SA 4.0',
      url: 'https://commons.wikimedia.org/wiki/File:Nine_Ladies_02.jpg',
    ),
  ],
  'ikigai': [
    AktenBild(
      datei: 'werkzeuge/garten.webp',
      breite: 960,
      hoehe: 720,
      text: 'Der Garten des Tempels Sanzen-in bei Kyoto.',
      herkunft: 'Motokoka, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Japanese_garden,_Sanzen-in_02.jpg',
    ),
  ],
  'astralreise': [
    AktenBild(
      datei: 'werkzeuge/himmel.webp',
      breite: 733,
      hoehe: 1100,
      text: 'Die Milchstraße über einer Hütte.',
      herkunft: 'Robin Férand, CC BY 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Milky_Way_Above_The_Cabin_(222906659).jpeg',
    ),
  ],
};
