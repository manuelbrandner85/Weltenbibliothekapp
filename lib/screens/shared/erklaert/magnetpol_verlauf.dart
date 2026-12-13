// Where the north magnetic pole was, with the model values of NOAA.

import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../widgets/wb/wb_craft.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'geld_rechner.dart' show ReglerZeile;

/// Year, latitude and longitude (east is positive).
const magnetpolOrte = <(int, double, double)>[
  (1590, 73.9, -111.8),
  (1600, 75.2, -111.6),
  (1610, 76.2, -111.0),
  (1620, 76.9, -110.7),
  (1630, 77.1, -110.7),
  (1640, 77.0, -110.5),
  (1650, 76.7, -110.4),
  (1660, 76.3, -110.7),
  (1670, 75.8, -111.1),
  (1680, 75.4, -111.5),
  (1690, 75.0, -112.2),
  (1700, 74.6, -113.3),
  (1710, 74.1, -114.5),
  (1720, 73.5, -114.6),
  (1730, 73.1, -114.6),
  (1740, 73.4, -114.6),
  (1750, 73.8, -114.2),
  (1760, 74.2, -112.6),
  (1770, 73.8, -109.3),
  (1780, 73.1, -106.3),
  (1790, 72.1, -103.7),
  (1800, 71.5, -101.8),
  (1810, 71.1, -100.0),
  (1820, 70.7, -98.7),
  (1830, 70.5, -98.1),
  (1840, 69.7, -96.9),
  (1850, 69.3, -96.8),
  (1860, 69.2, -96.8),
  (1870, 69.5, -97.0),
  (1880, 70.0, -97.3),
  (1890, 70.5, -97.4),
  (1900, 70.5, -96.2),
  (1910, 70.8, -96.7),
  (1920, 71.3, -97.4),
  (1930, 72.3, -98.7),
  (1940, 73.3, -99.9),
  (1950, 74.6, -100.9),
  (1960, 75.3, -101.0),
  (1970, 75.9, -101.0),
  (1980, 76.9, -101.7),
  (1990, 78.1, -103.7),
  (2000, 81.0, -109.6),
  (2010, 85.0, -132.8),
  (2020, 86.5, 162.9),
  (2025, 85.8, 138.1),
];

double _rad(double grad) => grad * math.pi / 180;

/// Kilometres between two places on the globe.
double abstandKm(double lat1, double lon1, double lat2, double lon2) {
  final h = math.pow(math.sin(_rad(lat2 - lat1) / 2), 2) +
      math.cos(_rad(lat1)) *
          math.cos(_rad(lat2)) *
          math.pow(math.sin(_rad(lon2 - lon1) / 2), 2);
  return 2 * 6371 * math.asin(math.sqrt(h));
}

/// Kilometres per year since the point before.
double polTempo(int i) {
  if (i == 0) return polTempo(1);
  final (j0, la0, lo0) = magnetpolOrte[i - 1];
  final (j1, la1, lo1) = magnetpolOrte[i];
  return abstandKm(la0, lo0, la1, lo1) / (j1 - j0);
}

class MagnetpolVerlauf extends StatefulWidget {
  const MagnetpolVerlauf({super.key});

  @override
  State<MagnetpolVerlauf> createState() => _MagnetpolVerlaufState();
}

class _MagnetpolVerlaufState extends State<MagnetpolVerlauf> {
  int _i = magnetpolOrte.length - 1;

  @override
  Widget build(BuildContext context) {
    final (jahr, lat, lon) = magnetpolOrte[_i];
    final zumPol = abstandKm(lat, lon, 90, 0).round();
    String grad(double v) => v.abs().toStringAsFixed(1).replaceAll('.', ',');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const WissenTitel('So schnell wandert der Nordpol der Kompassnadel'),
        Semantics(
          label: 'Kurve der Wanderung in Kilometern je Jahr von 1590 bis 2025',
          child: AspectRatio(
            aspectRatio: 1.5,
            child: WBBoard.slate(
              child: CustomPaint(painter: _PolKurve(_i), size: Size.infinite),
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text('Senkrecht: Kilometer je Jahr. Waagerecht: das Jahr.',
            style: TextStyle(color: Color(0xFFB9B6BE), fontSize: 14)),
        const SizedBox(height: 8),
        ReglerZeile(
          name: 'Jahr',
          wert: _i.toDouble(),
          min: 0,
          max: magnetpolOrte.length - 1.0,
          stufen: magnetpolOrte.length - 1,
          anzeige: '$jahr',
          onWert: (v) => setState(() => _i = v.round()),
        ),
        Text(
          'Im Jahr $jahr lag der magnetische Nordpol bei ${grad(lat)} Grad '
          'Nord und ${grad(lon)} Grad ${lon < 0 ? 'West' : 'Ost'}. Das sind '
          '$zumPol Kilometer bis zum geografischen Nordpol. Er wanderte etwa '
          '${polTempo(_i).round()} Kilometer im Jahr.',
          style:
              const TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
        ),
        const QuelleLink('NOAA, Wandering of the Geomagnetic Poles',
            'https://www.ncei.noaa.gov/products/wandering-geomagnetic-poles'),
      ],
    );
  }
}

class _PolKurve extends CustomPainter {
  const _PolKurve(this.wahl);
  final int wahl;

  @override
  void paint(Canvas canvas, Size size) {
    final feld = Rect.fromLTRB(38, 18, size.width - 18, size.height - 30);
    const hoch = 60.0;
    final von = magnetpolOrte.first.$1;
    final bis = magnetpolOrte.last.$1;
    Offset punkt(int i) => Offset(
          feld.left + (magnetpolOrte[i].$1 - von) / (bis - von) * feld.width,
          feld.bottom - polTempo(i) / hoch * feld.height,
        );
    const weiss = Color(0xFFE8E3D6);
    for (final v in const [0, 20, 40, 60]) {
      final y = feld.bottom - v / hoch * feld.height;
      canvas.drawLine(Offset(feld.left, y), Offset(feld.right, y),
          Paint()..color = const Color(0x40E8E3D6));
      craftText(canvas, '$v', Offset(20, y), color: weiss);
    }
    for (final j in const [1600, 1700, 1800, 1900, 2000]) {
      craftText(
          canvas,
          '$j',
          Offset(feld.left + (j - von) / (bis - von) * feld.width,
              feld.bottom + 14),
          color: weiss);
    }
    final weg = Path()..moveTo(punkt(0).dx, punkt(0).dy);
    for (var i = 1; i < magnetpolOrte.length; i++) {
      weg.lineTo(punkt(i).dx, punkt(i).dy);
    }
    craftRod(canvas, weg, 3.5);
    craftBall(canvas, Rect.fromCircle(center: punkt(wahl), radius: 8),
        const Color(0xFFB23A2E));
  }

  @override
  bool shouldRepaint(_PolKurve old) => old.wahl != wahl;
}
