// Rooms and things for the own altar. Every size is a real one in metres, so
// all things on the table fit together.

class AltarRaum {
  const AltarRaum(this.id, this.name, this.tisch);

  final String id;
  final String name;

  /// Corners of the empty table top in the picture, in parts of its width and
  /// height: back left, back right, front right, front left. They may lie
  /// outside of the picture.
  final List<double> tisch;

  String get bild => 'pages:energie/altar/raum_$id.webp';
}

/// All pictures of rooms have this shape (height divided by width).
const altarSeiten = 1216 / 960;

/// Size of the table tops in metres.
const altarTischBreite = .9;
const altarTischTiefe = .5;

const altarRaeume = [
  AltarRaum('fenster', 'Zimmer am Fenster',
      [.17, .645, .83, .645, 1.03, .845, -.03, .845]),
  AltarRaum('gewoelbe', 'Steingewölbe',
      [.18, .675, .82, .675, 1.01, .895, -.01, .895]),
  AltarRaum(
      'garten', 'Wintergarten', [.19, .655, .81, .655, 1.02, .865, -.02, .865]),
];

AltarRaum altarRaum(String id) =>
    altarRaeume.firstWhere((r) => r.id == id, orElse: () => altarRaeume.first);

enum AltarArt {
  kerze('Stumpenkerze', .16, wachs: [.2, .97]),
  leuchter('Kerze im Leuchter', .3, wachs: [.12, .62]),
  schale('Messingschale', .09),
  kristall('Bergkristall', .13),
  steine('Flusssteine', .08),
  blumen('Blumen', .32, fuss: .34),
  figur('Holzfigur', .24),
  muschel('Muschel', .09),
  tuch('Tuch', 0),
  foto('Eigenes Foto', .19);

  const AltarArt(this.titel, this.hoehe,
      {this.wachs = const [], this.fuss = .88});
  final String titel;

  /// Real height in metres.
  final double hoehe;

  /// The part of the picture that becomes shorter while burning, from top to
  /// bottom. Empty for things that do not burn.
  final List<double> wachs;

  /// Width of the part that touches the table, in parts of the whole width.
  final double fuss;

  bool get brennt => wachs.isNotEmpty;
  bool get liegt => this == AltarArt.tuch;
  bool get hatBild => this != AltarArt.tuch && this != AltarArt.foto;
  String get bild => 'pages:energie/altar/$name.webp';
}

/// The cloth is one photo of white linen, dyed by the app.
const altarStoffe = <String, int>{
  'Leinen': 0xFFF2E9DA,
  'Weinrot': 0xFF7C2432,
  'Nachtblau': 0xFF2C3A66,
  'Moosgrün': 0xFF4D6143,
  'Violett': 0xFF5D4380,
};

const altarLeinen = 'pages:energie/altar/leinen.webp';
const altarFlamme = 'pages:energie/altar/flamme.webp';

/// Real burning times in minutes.
const altarBrenndauer = <int, String>{
  15: '15 Minuten',
  60: '1 Stunde',
  180: '3 Stunden',
  720: '12 Stunden',
};

/// Name, text and source.
const altarHerkunft = [
  (
    'Lararium, altes Rom',
    'Im römischen Haus stand ein kleiner Schrein für die Laren, die '
        'Schutzgeister des Hauses. Er war meist im Atrium, später oft in der '
        'Küche.',
    'https://de.wikipedia.org/wiki/Lararium'
  ),
  (
    'Butsudan, Japan',
    'Viele buddhistische Familien haben einen Schrein mit Flügeltüren. Darin '
        'stehen ein Bild oder eine Figur Buddhas und Fotos der Verstorbenen. '
        'Man bringt ihnen Reis oder Tee.',
    'https://de.wikipedia.org/wiki/Butsudan'
  ),
  (
    'Herrgottswinkel, Alpenraum',
    'In katholischen Häusern schmückt man seit dem 16. Jahrhundert eine Ecke '
        'mit Kreuz, Bildern, Blumen und geweihten Kerzen.',
    'https://de.wikipedia.org/wiki/Herrgottswinkel'
  ),
];
