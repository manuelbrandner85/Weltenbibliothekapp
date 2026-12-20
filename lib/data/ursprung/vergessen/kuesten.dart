// Coast maps of sunken places. The pictures were computed beforehand from
// the global sea level curve of Lambeck et al. 2014 and the ETOPO 2022 heights.

import 'fund.dart';

class KuestenStand {
  const KuestenStand(this.datei, this.vorJahren, this.meter);

  /// Part of the file name.
  final String datei;

  /// Years before today.
  final int vorJahren;

  /// Sea level against today, in metres.
  final double meter;
}

const kuestenStaende = <KuestenStand>[
  KuestenStand('20', 20000, -130),
  KuestenStand('16', 16000, -113.7),
  KuestenStand('14_5', 14500, -97),
  KuestenStand('14', 14000, -77),
  KuestenStand('12', 12000, -57),
  KuestenStand('11', 11000, -51),
  KuestenStand('10_5', 10500, -43.5),
  KuestenStand('10', 10000, -36),
  KuestenStand('9_5', 9500, -28.5),
  KuestenStand('9', 9000, -21),
  KuestenStand('8_5', 8500, -13.5),
  KuestenStand('8', 8000, -8.3),
  KuestenStand('7', 7000, -5),
  KuestenStand('6', 6000, -3.2),
  KuestenStand('4', 4000, -1),
  KuestenStand('0', 0, 0),
];

class KuestenKarte {
  const KuestenKarte(this.datei, this.breite, this.hoehe, this.start,
      [this.hinweis = '']);
  final String datei;
  final double breite;
  final double hoehe;

  /// Index into [kuestenStaende] the map opens with.
  final int start;

  /// What this map cannot show at this place.
  final String hinweis;

  String pfad(int i) => 'versunken/${datei}_${kuestenStaende[i].datei}.webp';
}

/// Key is the id of the place in versunkeneOrte.
const kuestenKarten = <String, KuestenKarte>{
  'doggerland': KuestenKarte(
      'dogger',
      825,
      899,
      7,
      'Vor 20.000 bis 16.000 Jahren lag ein Teil dieses Gebiets unter oder '
          'neben dem Eis. Das Eis ist nicht eingezeichnet.'),
  'atlit': KuestenKarte('atlit', 837, 899, 9),
  'pavlopetri': KuestenKarte(
      'pavlopetri',
      900,
      810,
      13,
      'Die Stadt sank zum Teil, weil sich der Boden senkte. Das zeigt die '
          'Karte nicht.'),
  'heraklion': KuestenKarte(
      'heraklion',
      900,
      672,
      0,
      'Die Stadt versank, weil der weiche Boden nachgab. Das Meer stieg in '
          'dieser Zeit kaum noch. Die Karte zeigt nur die Küste der '
          'Eiszeit.'),
  'dwarka': KuestenKarte('dwarka', 900, 618, 7),
  'yonaguni': KuestenKarte('yonaguni', 900, 618, 0),
  'portroyal': KuestenKarte(
      'portroyal',
      900,
      675,
      0,
      'Port Royal versank 1692 in wenigen Minuten bei einem Erdbeben. Das '
          'Meer war daran nicht schuld. Die Karte zeigt nur die Küste der '
          'Eiszeit.'),
};

const kuestenQuellen = <FundQuelle>[
  FundQuelle('Meeresspiegel: Lambeck und andere, PNAS 2014',
      'https://openresearch-repository.anu.edu.au/items/bacd8ad9-b17e-4143-9909-981eb02cf51e'),
  FundQuelle('Höhen und Tiefen: ETOPO 2022, NOAA, gemeinfrei',
      'https://www.ncei.noaa.gov/products/etopo-global-relief-model'),
];
