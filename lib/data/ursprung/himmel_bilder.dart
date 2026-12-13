// Photos of planets, meteors and natural events with their source.

import '../akten/akten_modell.dart';

/// By the German name.
const planetenBilder = <String, AktenBild>{
  'Merkur': AktenBild(
    datei: 'ursprung/himmel/merkur.webp',
    breite: 960,
    hoehe: 960,
    text:
        'Merkur, aufgenommen von der Sonde Messenger.',
    herkunft: 'NASA/Johns Hopkins University Applied Physics Laboratory/Ari, '
        'gemeinfrei, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Mercury_in_true_color.jpg',
  ),
  'Venus': AktenBild(
    datei: 'ursprung/himmel/venus.webp',
    breite: 960,
    hoehe: 960,
    text:
        'Venus unter ihren dichten Wolken, aufgenommen von Mariner 10 im '
        'Jahr 1974.',
    herkunft: 'NASA/JPL-Caltech, gemeinfrei, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Venus_from_Mariner_10.jpg',
  ),
  'Mars': AktenBild(
    datei: 'ursprung/himmel/mars.webp',
    breite: 1216,
    hoehe: 1216,
    text:
        'Mars, aufgenommen von der Sonde Hope im August 2021.',
    herkunft: 'Kevin Gill, CC BY 2.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Mars_-_August_30_2021_-_Flic'
        'kr_-_Kevin_M._Gill.png',
  ),
  'Jupiter': AktenBild(
    datei: 'ursprung/himmel/jupiter.webp',
    breite: 1216,
    hoehe: 1101,
    text:
        'Jupiter mit dem Großen Roten Fleck, aufgenommen vom Hubble-Teleskop '
        '2024.',
    herkunft: 'NASA/STSCI (S.T.A.R.S), gemeinfrei, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Jupiter_OPAL_2024.png',
  ),
  'Saturn': AktenBild(
    datei: 'ursprung/himmel/saturn.webp',
    breite: 1216,
    hoehe: 486,
    text:
        'Saturn mit seinen Ringen, aufgenommen von der Sonde Cassini.',
    herkunft: 'NASA / JPL-Caltech / SSI / color composite by Gordan Ugarkov, '
        'gemeinfrei, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Saturn_global_view_from_Cass'
        'ini,_rings_open_Better_Colour.png',
  ),
  'Uranus': AktenBild(
    datei: 'ursprung/himmel/uranus.webp',
    breite: 830,
    hoehe: 830,
    text:
        'Uranus, aufgenommen von Voyager 2 im Jahr 1986.',
    herkunft: 'Ardenau4, CC0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Uranus_Voyager2_color_calibr'
        'ated.png',
  ),
  'Neptun': AktenBild(
    datei: 'ursprung/himmel/neptun.webp',
    breite: 960,
    hoehe: 960,
    text:
        'Neptun in echten Farben, aufgenommen von Voyager 2 im Jahr 1989.',
    herkunft: 'NASA / Voyager 2 / PDS / OPUS / Ardenau4, CC0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Neptune_Voyager2_color_calib'
        'rated.png',
  ),
};

/// By the name of the shower.
const sternschnuppenBilder = <String, AktenBild>{
  'Perseiden': AktenBild(
    datei: 'ursprung/himmel/perseiden.webp',
    breite: 1216,
    hoehe: 840,
    text:
        'Perseiden über der Mojave-Wüste, August 2021.',
    herkunft: 'Jim Vajda, CC BY 2.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Perseid_Meteor_Shower_at_Moj'
        'ave_National_Preserve_(51374983157)_(cropped).jpg',
  ),
  'Leoniden': AktenBild(
    datei: 'ursprung/himmel/leoniden.webp',
    breite: 838,
    hoehe: 1216,
    text:
        'Der Sternschnuppensturm der Leoniden vom 13. November 1833 in einem '
        'Holzstich.',
    herkunft: 'Edmund Weiß, gemeinfrei, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Leonid_Meteor_Storm_1833.jpg',
  ),
  'Geminiden': AktenBild(
    datei: 'ursprung/himmel/geminiden.webp',
    breite: 1216,
    hoehe: 811,
    text:
        'Geminiden in einer langen Belichtung.',
    herkunft: 'Asim Patel, CC BY-SA 3.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Geminids.jpg',
  ),
  'Eta-Aquariiden': AktenBild(
    datei: 'ursprung/himmel/aquariden.webp',
    breite: 808,
    hoehe: 1216,
    text:
        'Die Eta-Aquariden über der Wüste in Chile, zusammengesetzt aus '
        'vielen Aufnahmen einer Nacht.',
    herkunft: 'ESO/P. Horalek, CC BY 4.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Meteor_shower_in_the_Chilean'
        '_Desert_(annotated)_(potw2227b).jpg',
  ),
};

/// By the id of the kind.
const phaenomenBilder = <String, AktenBild>{
  'severeStorms': AktenBild(
    datei: 'ursprung/natur/hurrikan.webp',
    breite: 912,
    hoehe: 1216,
    text:
        'Der Hurrikan Florence im September 2018 vom Satelliten aus.',
    herkunft: 'NASA, gemeinfrei, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Florence_2018-09-11_1750Z.jp'
        'g',
  ),
  'seaLakeIce': AktenBild(
    datei: 'ursprung/natur/eisberg.webp',
    breite: 722,
    hoehe: 1216,
    text:
        'Im Juli 2017 bricht in der Antarktis ein riesiger Eisberg ab. Das '
        'Bild zeigt den Riss in der Polarnacht als helle Linie.',
    herkunft: 'NASA Goddard, gemeinfrei',
    url:
        'https://images.nasa.gov/details/GSFC_20171208_Archive_e000014',
  ),
  'volcanoes': AktenBild(
    datei: 'ursprung/natur/pinatubo.webp',
    breite: 823,
    hoehe: 1216,
    text:
        'Der Pinatubo auf den Philippinen am 12. Juni 1991.',
    herkunft: 'Richard P. Hoblitt, USGS, gemeinfrei, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Pinatubo_Ausbruch_1991.jpg',
  ),
  'drought': AktenBild(
    datei: 'ursprung/natur/leadmead.webp',
    breite: 1216,
    hoehe: 960,
    text:
        'Der Stausee Lake Mead in den USA im Jahr 2015. Der helle Rand '
        'zeigt, wo früher Wasser stand.',
    herkunft: 'NASA, METI, ASTER Science Team, gemeinfrei',
    url:
        'https://images.nasa.gov/details/PIA19731',
  ),
  'floods': AktenBild(
    datei: 'ursprung/natur/flut.webp',
    breite: 1216,
    hoehe: 1047,
    text:
        'Überschwemmung in Pakistan im August 2010. Pflanzen sind auf diesem '
        'Satellitenbild rot, das Wasser ist blau.',
    herkunft: 'NASA Goddard, gemeinfrei',
    url:
        'https://images.nasa.gov/details/GSFC_20171208_Archive_e001991',
  ),
  'earthquakes': AktenBild(
    datei: 'ursprung/natur/sanfrancisco.webp',
    breite: 1216,
    hoehe: 770,
    text:
        'San Francisco nach dem Erdbeben und dem großen Brand von 1906.',
    herkunft: 'Chadwick, H. D, gemeinfrei, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Post-and-Grant-Avenue-Look.j'
        'pg',
  ),
  'landslides': AktenBild(
    datei: 'ursprung/natur/rutschung.webp',
    breite: 1000,
    hoehe: 400,
    text:
        'Das Tal der Geysire auf Kamtschatka vor und nach dem großen '
        'Erdrutsch vom Juni 2007. Links sind die Pflanzen rot dargestellt. '
        'Rechts liegt die graue Erdmasse mitten im Tal, dahinter staut sich '
        'ein blauer See.',
    herkunft: 'NASA, METI, ASTER Science Team, gemeinfrei',
    url:
        'https://images.nasa.gov/details/PIA09603',
  ),
  'snow': AktenBild(
    datei: 'ursprung/natur/schnee.webp',
    breite: 1216,
    hoehe: 874,
    text:
        'Schnee auf den Pyrenäen und den Alpen, gesehen aus dem All.',
    herkunft: 'NASA Goddard, gemeinfrei',
    url:
        'https://images.nasa.gov/details/GSFC_20171208_Archive_e000772',
  ),
  'dustHaze': AktenBild(
    datei: 'ursprung/natur/staubsturm.webp',
    breite: 1216,
    hoehe: 1188,
    text:
        'Ein Farmer und seine Söhne im Staubsturm in Oklahoma, April 1936.',
    herkunft: 'Arthur Rothstein, gemeinfrei, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Farmer_walking_in_dust_storm'
        '_Cimarron_County_Oklahoma2.jpg',
  ),
  'tempExtremes': AktenBild(
    datei: 'ursprung/natur/hitze.webp',
    breite: 1216,
    hoehe: 1179,
    text:
        'Vier Städte früh am Morgen in der Hitzewelle Ende Juni 2019: Rom, '
        'Madrid, Paris und Mailand. Rot ist warm, blau ist kühl.',
    herkunft: 'NASA/JPL-Caltech, gemeinfrei',
    url:
        'https://images.nasa.gov/details/PIA23148',
  ),
  'waterColor': AktenBild(
    datei: 'ursprung/natur/algen.webp',
    breite: 1216,
    hoehe: 1210,
    text:
        'Algen färben das Meer um die schwedische Insel Gotland, gesehen von '
        'einem Satelliten.',
    herkunft: 'NASA, USGS, gemeinfrei',
    url:
        'https://images.nasa.gov/details/GSFC_20171208_Archive_e001928',
  ),
  'manmade': AktenBild(
    datei: 'ursprung/natur/oel.webp',
    breite: 1216,
    hoehe: 1143,
    text:
        'Der Ölteppich im Golf von Mexiko vor dem Mississippi-Delta im '
        'Frühjahr 2010.',
    herkunft: 'NASA Goddard, gemeinfrei',
    url:
        'https://images.nasa.gov/details/GSFC_20171208_Archive_e001877',
  ),
};

const finsternisBild = AktenBild(
  datei: 'ursprung/himmel/finsternis2017.webp',
  breite: 1216,
  hoehe: 942,
  text:
      'Der Diamantring bei der Sonnenfinsternis vom 21. August 2017 in '
      'Oregon.',
  herkunft: 'NASA/Aubrey Gemignani, gemeinfrei',
  url:
      'https://images.nasa.gov/details/NHQ201708210104',
);
