// Old and real pictures for the origin cards of the Spirit tools, from
// Wikimedia Commons.

import 'akten/akten_modell.dart';

const handkarteBild = AktenBild(
  datei: 'werkzeuge/hand_karte.webp',
  breite: 721,
  hoehe: 1100,
  text: 'Eine rechte Hand mit den Linien, wie sie Handleser benennen. Alter '
      'Kupferstich.',
  herkunft: 'Francis Hermann van Houe, gemeinfrei',
  url:
      'https://commons.wikimedia.org/wiki/File:Plate_XXII-_Palmistry_chart_of_right_hand_-_DPLA_-_2e7beac1623e708c1e7a59732d068151.jpg',
);

/// Key as in [ueberlieferungen].
const werkzeugBilder = <String, List<AktenBild>>{
  'kabbala': [
    AktenBild(
      datei: 'werkzeuge/kabbala_1516.webp',
      breite: 673,
      hoehe: 891,
      text: 'Ein Gelehrter hält den Baum des Lebens mit seinen zehn '
          'Kreisen, den Sephiroth. Titelbild von „Portae Lucis“, den '
          '„Pforten des Lichts“, gedruckt 1516 in Augsburg. Es ist eines '
          'der ältesten gedruckten Bilder des Baums.',
      herkunft: 'Leonhard Beck (um 1480-1542), gemeinfrei',
      url: 'https://commons.wikimedia.org/wiki/File:Tree_of_life.png',
    ),
    AktenBild(
      datei: 'werkzeuge/kabbala_adam.webp',
      breite: 807,
      hoehe: 1100,
      text: 'Der Urmensch Adam Kadmon und die Bäume, die aus ihm '
          'hervorgehen. Tafel aus „Kabbala denudata“ von Christian Knorr '
          'von Rosenroth, 17. Jahrhundert.',
      herkunft: 'Wellcome Collection, CC BY 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Christian_Knorr_von_Rosenroth%2C_Kabbala_denudata._Wellcome_L0007909.jpg',
    ),
  ],
  'hermetik': [
    AktenBild(
      datei: 'werkzeuge/hermetik_siena.webp',
      breite: 891,
      hoehe: 887,
      text: 'Hermes Trismegistos übergibt sein Wissen. Bild aus Marmor im '
          'Fußboden des Doms von Siena, 1488. Die Schrift unten nennt ihn '
          'einen Zeitgenossen des Moses.',
      herkunft: 'Giovanni di Stefano, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Hermes_Trismegistus_Sienna_Cathedral_Mosaic.jpg',
    ),
    AktenBild(
      datei: 'werkzeuge/hermetik_smaragd.webp',
      breite: 891,
      hoehe: 695,
      text: 'Die Smaragdtafel als Felsen, beschrieben auf Latein und '
          'Deutsch. Kupferstich aus Heinrich Khunraths „Amphitheatrum '
          'sapientiae aeternae“, 1606.',
      herkunft: 'Heinrich Khunrath, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Smaragdtafel_-_Amphitheatrum_sapientiae_aeternae.jpg',
    ),
    AktenBild(
      datei: 'werkzeuge/hermetik_labor.webp',
      breite: 787,
      hoehe: 801,
      text: 'Links das Zelt zum Beten, rechts das Labor, dazwischen '
          'Musikinstrumente: So sah Khunrath die Arbeit des Alchemisten. '
          'Stich von 1595.',
      herkunft: 'Hans Vredeman de Vries, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Amphitheatrum_sapientiae_aeternae_-_Alchemist%27s_Laboratory.jpg',
    ),
  ],
  'frequenzen': [
    AktenBild(
      datei: 'werkzeuge/klang_kircher.webp',
      breite: 747,
      hoehe: 1100,
      text: 'Die Musik thront über der Weltkugel, Engel singen oben im '
          'Himmel. Unten links sitzt Pythagoras, in der Höhle klingen die '
          'Hämmer der Schmiede. Titelbild der „Musurgia Universalis“, '
          '1650.',
      herkunft: 'Athanasius Kircher (1602-1680), gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Frontispiece%2Cvolume_one_of_%22Musurgia_Universalis%22_by_Athanasius_Kircher%2C_1650.png',
    ),
  ],
  'geometrie': [
    AktenBild(
      datei: 'werkzeuge/formen_kepler.webp',
      breite: 962,
      hoehe: 1100,
      text: 'Johannes Kepler setzte die fünf platonischen Körper ineinander '
          'und suchte darin die Abstände der Planeten. Tafel aus '
          '„Mysterium Cosmographicum“, zuerst 1596.',
      herkunft: 'Johannes Kepler (1571-1630), gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Mysterium_Cosmographicum_solar_system_model.jpg',
    ),
    AktenBild(
      datei: 'werkzeuge/formen_leonardo.webp',
      breite: 1072,
      hoehe: 1100,
      text: 'Ein Oktaeder mit abgeschnittenen Ecken, als offenes Gerüst '
          'gezeichnet. Leonardo da Vinci schuf die Vorlagen für Luca '
          'Paciolis Buch „De divina proportione“, gedruckt 1509.',
      herkunft: 'Leonardo da Vinci (1452-1519), gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:De_divina_proportione_-_Illustration_23.jpg',
    ),
    AktenBild(
      datei: 'werkzeuge/formen_jamnitzer.webp',
      breite: 1100,
      hoehe: 707,
      text: 'Sternkörper auf kleinen Sockeln. Der Nürnberger Goldschmied '
          'Wenzel Jamnitzer ließ sie 1568 in Kupfer stechen.',
      herkunft: 'Jost Amman nach Wenzel Jamnitzer, gemeinfrei (CC0)',
      url:
          'https://commons.wikimedia.org/wiki/File:Perspectiva_Corporum_Regularium_MET_DP239933.jpg',
    ),
    AktenBild(
      datei: 'werkzeuge/formen_haeckel.webp',
      breite: 775,
      hoehe: 1100,
      text: 'Formen, die im Meer von selbst wachsen: Skelette winziger '
          'Strahlentierchen. Tafel aus Ernst Haeckels „Kunstformen der '
          'Natur“, 1904.',
      herkunft: 'Ernst Haeckel (1834-1919), gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Haeckel_Stephoidea_edit.jpg',
    ),
    AktenBild(
      datei: 'werkzeuge/formen_merkaba.webp',
      breite: 990,
      hoehe: 737,
      text: 'Der Prophet Ezechiel sieht den himmlischen Wagen mit den '
          'Rädern. Aus dieser Erzählung stammt die Merkaba. Kupferstich '
          'aus den „Icones Biblicae“, vor 1650.',
      herkunft: 'Matthäus Merian (1593-1650), gemeinfrei',
      url: 'https://commons.wikimedia.org/wiki/File:Ezekiel-Vision-Merkaba.jpg',
    ),
  ],
  'handlinien': [
    handkarteBild,
    AktenBild(
      datei: 'werkzeuge/hand_buch.webp',
      breite: 701,
      hoehe: 1100,
      text: 'Ein Mann lässt sich die Hand lesen. Holzschnitt aus „Die Kunst '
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
      text: 'So stellte sich Charles Webster Leadbeater die Aura eines '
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
      text: '„Der Nachtmahr“ von Johann Heinrich Füssli, 1781. Auf der '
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
      text: 'Der Narr aus dem Visconti-Sforza-Tarot, um 1450. Diese Karten '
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
      text: 'Eine der ältesten Darstellungen eines Schamanen in Europa, von '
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
      text: 'Der Steinkreis Nine Ladies in England. Neun Steine aus der '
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
