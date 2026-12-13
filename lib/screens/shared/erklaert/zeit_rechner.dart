// How far a moving clock falls behind, after the special theory of relativity.

import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../widgets/welten/wissen_bausteine.dart';
import 'geld_rechner.dart' show ReglerZeile;

const lichtKmProSekunde = 299792.458;

/// Seconds a clock loses in one year on the road, from the view of the earth.
double nachgangProJahr(double kmProSekunde) {
  final b = kmProSekunde / lichtKmProSekunde;
  const jahr = 365.25 * 86400;
  // Exact for small speeds too, where 1 - sqrt(1 - b²) would lose all digits.
  final b2 = b * b;
  return jahr * b2 / (1 + math.sqrt(1 - b2));
}

String dauerText(double s) {
  String z(double v) =>
      v.toStringAsFixed(v < 10 ? 1 : 0).replaceAll('.', ',');
  if (s < 1e-3) return '${z(s * 1e6)} Millionstel Sekunden';
  if (s < 1) return '${z(s * 1000)} Tausendstel Sekunden';
  if (s < 120) return '${z(s)} Sekunden';
  if (s < 7200) return '${z(s / 60)} Minuten';
  if (s < 172800) return '${z(s / 3600)} Stunden';
  return '${z(s / 86400)} Tage';
}

class ZeitRechner extends StatefulWidget {
  const ZeitRechner({super.key});

  @override
  State<ZeitRechner> createState() => _ZeitRechnerState();
}

class _ZeitRechnerState extends State<ZeitRechner> {
  static const _reisen = [
    ('Im Flugzeug', 0.25),
    ('Auf der Raumstation', 7.66),
    ('Mit der schnellsten Raumsonde', 192.0),
    ('Mit einem Zehntel der Lichtgeschwindigkeit', 29979.2458),
    ('Mit der Hälfte der Lichtgeschwindigkeit', 149896.229),
    ('Mit 99 Prozent der Lichtgeschwindigkeit', 296794.53342),
  ];
  double _wahl = 1;

  @override
  Widget build(BuildContext context) {
    final (name, tempo) = _reisen[_wahl.round()];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const WissenTitel('Wie viel jünger bleibst du?'),
        ReglerZeile(
          name: 'Deine Reise',
          wert: _wahl,
          min: 0,
          max: _reisen.length - 1.0,
          stufen: _reisen.length - 1,
          anzeige: name,
          onWert: (v) => setState(() => _wahl = v),
        ),
        Text(
          'Vergeht auf der Erde ein Jahr, dann geht deine Uhr um '
          '${dauerText(nachgangProJahr(tempo))} nach.',
          style: const TextStyle(
              color: Color(0xFFEBBE3A),
              fontSize: 18,
              height: 1.4,
              fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        const Text(
          'Gerechnet nur mit der Geschwindigkeit. In der Höhe ist auch die '
          'Schwerkraft schwächer, und dadurch geht eine Uhr wieder etwas '
          'schneller.',
          style: TextStyle(color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4),
        ),
      ],
    );
  }
}
