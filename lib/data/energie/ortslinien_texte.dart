// What the lines on the map are said to mean, in the way of Astro*Carto*
// Graphy: the planet names the theme, the angle the part of life. The wording
// is our own short form of these two rules.

import '../../services/energie/ortslinien_rechnung.dart';

const ortslinienQuellen = <String, String>{
  'Wikipedia: Jim Lewis (englisch)':
      'https://en.wikipedia.org/wiki/Jim_Lewis_(astrologer)',
  'Wikipedia: Locational astrology (englisch)':
      'https://en.wikipedia.org/wiki/Locational_astrology',
};

/// Part of life an angle stands for.
const ortslinienAchsen = <Achse, String>{
  Achse.ac: 'wie du auftrittst und gesehen wirst',
  Achse.dc: 'welchen Menschen du begegnest',
  Achse.mc: 'Beruf, Aufgabe und Ruf',
  Achse.ic: 'Zuhause, Familie und Wurzeln',
};

/// Meaning by [Ortslinie.id].
const ortslinienTexte = <String, String>{
  'sun.ac': 'Hier sollst du dich lebendig fühlen und leicht zeigen, wer du '
      'bist. Andere nehmen dich schnell wahr.',
  'sun.dc': 'Hier sollst du Menschen treffen, die selbst viel Kraft haben und '
      'dir helfen, dich klarer zu sehen.',
  'sun.mc': 'Hier soll deine Arbeit sichtbar werden. Die Linie gilt als gut '
      'für alles, wofür du mit deinem Namen stehst.',
  'sun.ic': 'Hier sollst du bei dir selbst ankommen. Die Linie steht für ein '
      'Zuhause, das dir Kraft gibt, und für deine Herkunft.',
  'moon.ac': 'Hier sollst du alles stärker fühlen und offener zeigen, was in '
      'dir vorgeht. Andere suchen deine Nähe.',
  'moon.dc': 'Hier sollst du Menschen finden, die sich kümmern oder um die du '
      'dich kümmerst. Es wird schnell vertraut.',
  'moon.mc': 'Hier sollst du mit Fürsorge nach außen wirken, etwa in '
      'Berufen, in denen es um Menschen geht.',
  'moon.ic': 'Die klassische Linie für ein Zuhause. Hier sollst du dich '
      'geborgen fühlen und zur Ruhe kommen.',
  'mercury.ac': 'Hier sollst du leicht ins Gespräch kommen, schnell lernen '
      'und viel unterwegs sein.',
  'mercury.dc': 'Hier sollst du kluge, redselige Menschen treffen. Gut für '
      'Austausch und gemeinsame Pläne.',
  'mercury.mc': 'Hier sollen Schreiben, Reden, Lehren und Handeln gut laufen.',
  'mercury.ic': 'Hier soll es zu Hause lebhaft werden, mit vielen Büchern, '
      'Gesprächen und Gedanken über die Familie.',
  'venus.ac': 'Hier sollst du anziehend wirken und dich im eigenen Körper '
      'wohlfühlen.',
  'venus.dc': 'Die bekannteste Liebeslinie. Hier sollen Zuneigung und gute '
      'Freundschaften leicht entstehen.',
  'venus.mc': 'Hier sollst du beliebt sein und mit Schönem Erfolg haben, '
      'etwa mit Kunst, Musik oder Gestaltung.',
  'venus.ic': 'Hier soll ein schönes, friedliches Zuhause gelingen, in das '
      'du gern Menschen einlädst.',
  'mars.ac': 'Hier sollst du viel Antrieb haben und mutig loslegen. Achte '
      'darauf, nicht vorschnell zu streiten.',
  'mars.dc': 'Hier sollst du auf starke, fordernde Menschen treffen. Das '
      'kann knistern und auch krachen.',
  'mars.mc': 'Hier sollst du ehrgeizig arbeiten und dich durchsetzen, auch '
      'gegen Widerstand.',
  'mars.ic': 'Hier soll zu Hause viel in Bewegung sein. Gut zum Bauen und '
      'Anpacken, weniger zum Ausruhen.',
  'jupiter.ac': 'Hier sollst du zuversichtlich sein und offene Türen finden. '
      'Eine beliebte Linie für Reisen.',
  'jupiter.dc': 'Hier sollst du großzügige Menschen treffen, die dich '
      'weiterbringen.',
  'jupiter.mc': 'Hier sollen Beruf und Ansehen wachsen. Viele suchen diese '
      'Linie für einen Neuanfang bei der Arbeit.',
  'jupiter.ic': 'Hier soll es zu Hause weit und gastfreundlich sein, mit '
      'viel Platz für alle.',
  'saturn.ac': 'Hier sollst du ernster und reifer wirken. Es kann sich '
      'schwer anfühlen, gibt aber Halt und Ausdauer.',
  'saturn.dc': 'Hier sollen Beziehungen verbindlich werden. Du triffst eher '
      'ältere oder ernste Menschen.',
  'saturn.mc': 'Hier soll harte Arbeit nötig sein, und was du baust, hält '
      'lange.',
  'saturn.ic': 'Hier sollst du dich mit deiner Herkunft auseinandersetzen. '
      'Das kann einsam sein und dich doch fest verwurzeln.',
  'uranus.ac': 'Hier sollst du dich frei fühlen und anders sein als sonst. '
      'Gut zum Ausprobieren, unruhig auf Dauer.',
  'uranus.dc': 'Hier sollst du ungewöhnliche Menschen kennenlernen. '
      'Begegnungen kommen und gehen plötzlich.',
  'uranus.mc': 'Hier soll dein Weg überraschend abbiegen, gut für neue Ideen '
      'und eigene Projekte.',
  'uranus.ic': 'Hier soll das Zuhause oft wechseln oder ungewöhnlich sein.',
  'neptune.ac': 'Hier sollst du feinfühlig und verträumt sein. Gut für Kunst '
      'und Stille, schwieriger für klare Grenzen.',
  'neptune.dc': 'Hier sollst du dich leicht verzaubern lassen. Schau genau '
      'hin, wem du vertraust.',
  'neptune.mc': 'Hier sollen kreative, helfende oder spirituelle Aufgaben zu '
      'dir passen. Der Weg selbst bleibt oft im Nebel.',
  'neptune.ic': 'Hier sollst du nach innen gehen, träumen und dich '
      'zurückziehen, gern am Wasser.',
  'pluto.ac': 'Hier sollst du eindringlich wirken und dich gründlich '
      'verändern. Eher ein Ort für einen Wandel als für Urlaub.',
  'pluto.dc': 'Hier sollen Begegnungen tief gehen. Achte darauf, dass '
      'niemand über den anderen bestimmt.',
  'pluto.mc': 'Hier soll es um Einfluss und große Aufgaben gehen. Die Linie '
      'fordert viel.',
  'pluto.ic': 'Hier sollst du an alte Familienthemen rühren und etwas '
      'Altes loslassen können.',
};

/// What somebody may be looking for, and the lines that are said to help.
class LinienWunsch {
  const LinienWunsch(this.name, this.linien);
  final String name;
  final List<String> linien;
}

const ortslinienWuensche = <LinienWunsch>[
  LinienWunsch('Liebe', ['venus.dc', 'venus.ac', 'moon.dc']),
  LinienWunsch('Zuhause', ['moon.ic', 'venus.ic', 'sun.ic', 'jupiter.ic']),
  LinienWunsch('Beruf', ['sun.mc', 'jupiter.mc', 'venus.mc', 'mercury.mc']),
  LinienWunsch('Reise', ['jupiter.ac', 'sun.ac', 'uranus.ac', 'venus.ac']),
  LinienWunsch('Stille', ['neptune.ic', 'neptune.ac', 'moon.ic']),
];

/// Larger cities around the world, coordinates of the centre.
const ortslinienStaedte = <LinienOrt>[
  LinienOrt('Berlin', 52.52, 13.41),
  LinienOrt('München', 48.14, 11.58),
  LinienOrt('Hamburg', 53.55, 9.99),
  LinienOrt('Köln', 50.94, 6.96),
  LinienOrt('Wien', 48.21, 16.37),
  LinienOrt('Zürich', 47.38, 8.54),
  LinienOrt('Paris', 48.86, 2.35),
  LinienOrt('London', 51.51, -0.13),
  LinienOrt('Dublin', 53.35, -6.26),
  LinienOrt('Edinburgh', 55.95, -3.19),
  LinienOrt('Reykjavík', 64.15, -21.94),
  LinienOrt('Oslo', 59.91, 10.75),
  LinienOrt('Stockholm', 59.33, 18.07),
  LinienOrt('Helsinki', 60.17, 24.94),
  LinienOrt('Kopenhagen', 55.68, 12.57),
  LinienOrt('Amsterdam', 52.37, 4.90),
  LinienOrt('Lissabon', 38.72, -9.14),
  LinienOrt('Madrid', 40.42, -3.70),
  LinienOrt('Barcelona', 41.39, 2.17),
  LinienOrt('Palma', 39.57, 2.65),
  LinienOrt('Rom', 41.90, 12.50),
  LinienOrt('Neapel', 40.85, 14.27),
  LinienOrt('Athen', 37.98, 23.73),
  LinienOrt('Istanbul', 41.01, 28.98),
  LinienOrt('Prag', 50.08, 14.44),
  LinienOrt('Krakau', 50.06, 19.94),
  LinienOrt('Budapest', 47.50, 19.04),
  LinienOrt('Bukarest', 44.43, 26.10),
  LinienOrt('Kiew', 50.45, 30.52),
  LinienOrt('Tiflis', 41.72, 44.83),
  LinienOrt('Marrakesch', 31.63, -7.99),
  LinienOrt('Las Palmas', 28.12, -15.43),
  LinienOrt('Tunis', 36.81, 10.18),
  LinienOrt('Kairo', 30.04, 31.24),
  LinienOrt('Jerusalem', 31.78, 35.22),
  LinienOrt('Dakar', 14.69, -17.45),
  LinienOrt('Accra', 5.60, -0.19),
  LinienOrt('Nairobi', -1.29, 36.82),
  LinienOrt('Sansibar', -6.17, 39.20),
  LinienOrt('Windhoek', -22.57, 17.08),
  LinienOrt('Kapstadt', -33.92, 18.42),
  LinienOrt('Antananarivo', -18.88, 47.51),
  LinienOrt('Dubai', 25.20, 55.27),
  LinienOrt('Samarkand', 39.65, 66.96),
  LinienOrt('Delhi', 28.61, 77.21),
  LinienOrt('Varanasi', 25.32, 82.97),
  LinienOrt('Mumbai', 19.08, 72.88),
  LinienOrt('Kathmandu', 27.72, 85.32),
  LinienOrt('Colombo', 6.93, 79.86),
  LinienOrt('Bangkok', 13.76, 100.50),
  LinienOrt('Singapur', 1.35, 103.82),
  LinienOrt('Denpasar auf Bali', -8.65, 115.22),
  LinienOrt('Hanoi', 21.03, 105.85),
  LinienOrt('Peking', 39.90, 116.40),
  LinienOrt('Ulaanbaatar', 47.89, 106.91),
  LinienOrt('Seoul', 37.57, 126.98),
  LinienOrt('Kyoto', 35.01, 135.77),
  LinienOrt('Tokio', 35.68, 139.69),
  LinienOrt('Perth', -31.95, 115.86),
  LinienOrt('Alice Springs', -23.70, 133.88),
  LinienOrt('Sydney', -33.87, 151.21),
  LinienOrt('Wellington', -41.29, 174.78),
  LinienOrt('Suva', -18.14, 178.44),
  LinienOrt('Honolulu', 21.31, -157.86),
  LinienOrt('Papeete', -17.54, -149.57),
  LinienOrt('Anchorage', 61.22, -149.90),
  LinienOrt('Vancouver', 49.28, -123.12),
  LinienOrt('San Francisco', 37.77, -122.42),
  LinienOrt('Santa Fe', 35.69, -105.94),
  LinienOrt('Denver', 39.74, -104.99),
  LinienOrt('Chicago', 41.88, -87.63),
  LinienOrt('New Orleans', 29.95, -90.07),
  LinienOrt('New York', 40.71, -74.01),
  LinienOrt('Montreal', 45.50, -73.57),
  LinienOrt('Miami', 25.76, -80.19),
  LinienOrt('Mexiko-Stadt', 19.43, -99.13),
  LinienOrt('Havanna', 23.11, -82.37),
  LinienOrt('San José in Costa Rica', 9.93, -84.08),
  LinienOrt('Bogotá', 4.71, -74.07),
  LinienOrt('Quito', -0.18, -78.47),
  LinienOrt('Cusco', -13.53, -71.97),
  LinienOrt('La Paz', -16.50, -68.15),
  LinienOrt('Rio de Janeiro', -22.91, -43.17),
  LinienOrt('Salvador da Bahia', -12.97, -38.50),
  LinienOrt('Buenos Aires', -34.60, -58.38),
  LinienOrt('Santiago de Chile', -33.45, -70.67),
  LinienOrt('Ushuaia', -54.80, -68.30),
];
