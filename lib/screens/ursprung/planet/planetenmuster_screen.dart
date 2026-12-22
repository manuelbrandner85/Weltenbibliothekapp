// The curve a planet draws around the earth, computed from its period and
// distance (NASA Planetary Fact Sheet) with circular orbits.

import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'sternenhimmel_daten.dart';

class PlanetenMuster {
  const PlanetenMuster(this.name, this.abstand, this.umlauf, this.jahre,
      this.schleifen, this.text);
  final String name;

  /// Distance from the sun, earth = 1.
  final double abstand;

  /// Days for one orbit.
  final double umlauf;

  /// Years until the figure is nearly closed.
  final int jahre;

  /// Loops in that time.
  final int schleifen;
  final String text;

  static const double _jahr = 365.256;

  /// Days between two meetings with the earth.
  double get begegnung => 1 / (1 / umlauf - 1 / _jahr).abs();

  /// Place seen from the earth after [tage] days, starting at a meeting.
  Offset ort(double tage) {
    final p = 2 * math.pi * tage / umlauf;
    final e = 2 * math.pi * tage / _jahr;
    return Offset(abstand * math.cos(p) - math.cos(e),
        math.sin(e) - abstand * math.sin(p));
  }
}

const planetenMuster = <PlanetenMuster>[
  PlanetenMuster(
      'Venus',
      0.723,
      224.7,
      8,
      5,
      'In acht Jahren überholt die Venus die Erde fünfmal auf der inneren '
          'Bahn. Danach steht sie fast genau wieder dort, wo sie begann. So '
          'entsteht eine Blume mit fünf Blättern. Verbindest du die fünf '
          'Punkte der größten Nähe der Reihe nach, siehst du einen '
          'Fünfstern.\n\nSchon vor rund 3.600 Jahren schrieben Gelehrte in '
          'Babylon auf Tontafeln, wann die Venus auftaucht und verschwindet. '
          'Auch die Maya zählten fünf Venusrunden auf acht Jahre.'),
  PlanetenMuster(
      'Merkur',
      0.387,
      87.97,
      7,
      22,
      'Merkur ist der schnellste Planet. In sieben Jahren begegnet er der '
          'Erde zweiundzwanzigmal. Deshalb liegen seine Schleifen dicht '
          'beieinander wie Spitze.'),
  PlanetenMuster(
      'Mars',
      1.524,
      686.98,
      15,
      7,
      'Mars zieht außen um uns herum. Alle zwei Jahre und zwei Monate holt '
          'die Erde ihn ein. Dann scheint er am Himmel ein paar Wochen '
          'rückwärts zu laufen. Im Bild sind das die kleinen Schleifen in der '
          'Nähe der Erde. An ihnen erkannte Johannes Kepler, dass die Bahnen '
          'keine Kreise sind.'),
  PlanetenMuster(
      'Jupiter',
      5.203,
      4331,
      12,
      11,
      'Jupiter braucht fast zwölf Jahre für eine Runde. Jedes Jahr kommt eine '
          'Schleife dazu, am Ende sind es elf.'),
];

class PlanetenMusterScreen extends StatefulWidget {
  const PlanetenMusterScreen({super.key});

  @override
  State<PlanetenMusterScreen> createState() => _PlanetenMusterScreenState();
}

class _PlanetenMusterScreenState extends State<PlanetenMusterScreen> {
  PlanetenMuster _p = planetenMuster.first;
  double _teil = 1;

  @override
  Widget build(BuildContext context) {
    const text = TextStyle(color: Colors.white70, fontSize: 16, height: 1.55);
    final jahre = (_p.jahre * _teil).toStringAsFixed(1).replaceAll('.', ',');
    return WBSubPage(
      world: WBWorld.ursprung,
      title: 'Muster der Planeten',
      children: [
        const Text(
            'Die Erde steht hier still in der Mitte. Die Linie zeigt, wo der '
            'Planet von uns aus gesehen über die Jahre steht. Zieh den Regler '
            'und sieh zu, wie das Muster wächst.',
            style: text),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final p in planetenMuster)
            ChoiceChip(
              label: Text(p.name),
              selected: identical(p, _p),
              onSelected: (_) => setState(() {
                _p = p;
                _teil = 1;
              }),
            ),
        ]),
        const SizedBox(height: 12),
        Semantics(
          image: true,
          label: 'Bahn des Planeten ${_p.name} um die Erde nach $jahre Jahren',
          // Gold line on a photographed slate, as on an old drawing table.
          child: AspectRatio(
            aspectRatio: 1,
            child: WBBoard.slate(
              child: CustomPaint(
                  painter: _MusterPainter(_p, _teil),
                  child: const SizedBox.expand()),
            ),
          ),
        ),
        Slider(
          value: _teil,
          min: 0.02,
          label: '$jahre Jahre',
          semanticFormatterCallback: (_) => '$jahre Jahre',
          onChanged: (v) => setState(() => _teil = v),
        ),
        Text('$jahre von ${_p.jahre} Jahren',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 16)),
        const SizedBox(height: 14),
        Text(_p.text, style: text),
        const SizedBox(height: 14),
        const Text(
            'Wir haben die Linie aus Umlaufzeit und Abstand berechnet und die '
            'Bahnen vereinfacht als Kreise genommen. In Wirklichkeit sind sie '
            'leicht oval, und das Muster verschiebt sich langsam.',
            style: TextStyle(color: Colors.white60, fontSize: 14, height: 1.5)),
        const QuelleLink(kFactSheetSource, kFactSheetUrl),
        const QuelleLink('Wikipedia über die Venus-Tafeln des Ammi-saduqa',
            'https://de.wikipedia.org/wiki/Venus-Tafeln_des_Ammi-saduqa'),
      ],
    );
  }
}

class _MusterPainter extends CustomPainter {
  const _MusterPainter(this.p, this.teil);
  final PlanetenMuster p;
  final double teil;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final s = size.shortestSide / 2 * 0.94 / (1 + p.abstand);
    final ende = p.jahre * PlanetenMuster._jahr * teil;
    Offset punkt(double t) => c + p.ort(t) * s;
    final n = math.max(2, (p.jahre * 160 * teil).round());
    final weg = Path()..moveTo(punkt(0).dx, punkt(0).dy);
    for (var i = 1; i <= n; i++) {
      final o = punkt(ende * i / n);
      weg.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(
        weg,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0xFFE2B866));

    if (p.name == 'Venus') {
      final nah = [
        for (var i = 0; i <= 5; i++)
          if (i * p.begegnung <= ende + 5) punkt(i * p.begegnung),
      ];
      final stern = Paint()
        ..strokeWidth = 1
        ..color = Colors.white54;
      for (var i = 1; i < nah.length; i++) {
        canvas.drawLine(nah[i - 1], nah[i], stern);
      }
      for (final o in nah) {
        canvas.drawCircle(o, 3, Paint()..color = Colors.white);
      }
    }
    canvas
      ..drawCircle(c, 5, Paint()..color = const Color(0xFF6FA8DC))
      ..drawCircle(punkt(ende), 5, Paint()..color = const Color(0xFFFFE3A8));
  }

  @override
  bool shouldRepaint(_MusterPainter old) => old.p != p || old.teil != teil;
}
