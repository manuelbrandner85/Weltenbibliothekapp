// Drawings to tap for what no picture can show: timelines, the route of the
// journey and the letters of the eye chart read as words.

import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/versteckte_botschaften/faelle.dart';
import '../../../data/versteckte_botschaften/modelle.dart';

const _gold = Color(0xFFEBBE3A);
const _sub = TextStyle(color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4);

/// The drawing for [bild] with its controls and caption.
class BotschaftZeichnung extends StatelessWidget {
  const BotschaftZeichnung(this.bild, {super.key});
  final BotschaftBild bild;

  @override
  Widget build(BuildContext context) => switch (bild) {
        BotschaftBild.sehtafel => const _Sehtafel(),
        BotschaftBild.rueckruf => const _Stationen(
            titel: 'Vom Kinostart bis zum Rückruf',
            stationen: rueckrufStationen,
          ),
        BotschaftBild.geruecht => const _Stationen(
            titel: 'So wanderte die Geschichte durchs Land',
            stationen: geruechtStationen,
          ),
        BotschaftBild.reise => const _Stationen(
            titel: 'Die Reise auf der Karte',
            stationen: reiseStationen,
            karte: true,
          ),
      };
}

/// Frame, caption and the line that says what this is.
class _Rahmen extends StatelessWidget {
  const _Rahmen({required this.child, required this.text, this.unten});
  final Widget child;
  final String text;
  final Widget? unten;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(borderRadius: BorderRadius.circular(14), child: child),
          const SizedBox(height: 10),
          Semantics(
            liveRegion: true,
            child: Text(text,
                style: const TextStyle(
                    color: Colors.white, fontSize: 15, height: 1.4)),
          ),
          if (unten != null) ...[const SizedBox(height: 6), unten!],
          const SizedBox(height: 4),
          const Text('Schematische Zeichnung, kein Originalbild.', style: _sub),
        ]),
      );
}

class _Knopf extends StatelessWidget {
  const _Knopf(this.label, this.onTap);
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: _gold,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          minimumSize: const Size(48, 48),
        ),
        onPressed: onTap,
        icon: const Icon(Icons.touch_app, size: 18),
        label: Text(label, style: const TextStyle(fontSize: 15)),
      );
}

// ---------------------------------------------------------------- eye chart

class _Sehtafel extends StatefulWidget {
  const _Sehtafel();

  @override
  State<_Sehtafel> createState() => _SehtafelState();
}

class _SehtafelState extends State<_Sehtafel> {
  bool _lesen = false;

  @override
  Widget build(BuildContext context) {
    // Line breaks as on the chart in the first picture.
    const tafel = ['A', 'S K A', 'B O U T', 'I L L U M', 'I N A T I'];
    const worte = ['ASK', 'ABOUT', 'ILLUMINATI'];
    final zeilen = _lesen ? worte : tafel;
    return _Rahmen(
      text: _lesen
          ? 'Dieselben Buchstaben in der richtigen Trennung: „Ask about '
              'Illuminati“, frag nach den Illuminaten.'
          : 'Die Zeilen der Tafel aus dem ersten Bild, groß abgeschrieben.',
      unten: _Knopf(_lesen ? 'Wieder als Tafel' : 'Als Wörter lesen',
          () => setState(() => _lesen = !_lesen)),
      child: GestureDetector(
        excludeFromSemantics: true,
        onTap: () => setState(() => _lesen = !_lesen),
        child: Container(
          width: double.infinity,
          height: 300,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          color: const Color(0xFFEDE7DA),
          child: ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                for (var i = 0; i < zeilen.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text(
                      zeilen[i],
                      style: TextStyle(
                        color: const Color(0xFF1B1A18),
                        fontSize: _lesen ? 40 : 58 - i * 7.0,
                        height: 1.1,
                        letterSpacing: 3,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- stations

class _Stationen extends StatefulWidget {
  const _Stationen({
    required this.titel,
    required this.stationen,
    this.karte = false,
  });
  final String titel;
  final List<BotschaftStation> stationen;
  final bool karte;

  @override
  State<_Stationen> createState() => _StationenState();
}

class _StationenState extends State<_Stationen> {
  int _i = 0;

  List<Offset> _punkte(Size size) {
    if (widget.karte) return [for (final p in _reise) _lage(p, size)];
    final n = widget.stationen.length;
    return [
      for (var i = 0; i < n; i++)
        Offset(
          size.width * (0.07 + 0.86 * i / (n - 1)),
          size.height * (0.5 + 0.2 * math.sin(i * 1.7)),
        ),
    ];
  }

  void _tap(Offset at, Size size) {
    final points = _punkte(size);
    var best = 0;
    for (var i = 1; i < points.length; i++) {
      if ((points[i] - at).distance < (points[best] - at).distance) best = i;
    }
    setState(() => _i = best);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.stationen[_i];
    final n = widget.stationen.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.titel,
          style: const TextStyle(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      _Rahmen(
        text: '${s.wann}. ${s.text}',
        unten: Row(children: [
          IconButton(
            tooltip: 'Zurück',
            onPressed: _i == 0 ? null : () => setState(() => _i--),
            icon: Icon(Icons.chevron_left,
                color: _i == 0 ? Colors.white24 : _gold),
          ),
          Text('${_i + 1} von $n', style: _sub),
          IconButton(
            tooltip: 'Weiter',
            onPressed: _i == n - 1 ? null : () => setState(() => _i++),
            icon: Icon(Icons.chevron_right,
                color: _i == n - 1 ? Colors.white24 : _gold),
          ),
        ]),
        child: AspectRatio(
          aspectRatio: widget.karte ? 1 : 16 / 7,
          child: LayoutBuilder(builder: (_, box) {
            final size = box.biggest;
            return GestureDetector(
              excludeFromSemantics: true,
              onTapDown: (d) => _tap(d.localPosition, size),
              child: CustomPaint(
                painter: _StationenMaler(_punkte(size), _i, widget.karte),
                child: const SizedBox.expand(),
              ),
            );
          }),
        ),
      ),
    ]);
  }
}

// Longitude and latitude. The last point lies at sea: the way home by ship.
const _reise = [
  [-43.2, -22.9],
  [-58.4, -34.6],
  [-68.1, -16.5],
  [-77.0, -12.0],
  [-70.7, -33.4],
  [-80.0, -22.0],
];

// Coast of South America, roughly, clockwise from Panama.
const _kueste = [
  [-77.5, 8.5], [-75.5, 10.6], [-71.8, 12.2], [-68.5, 11.2], [-62.0, 10.6], //
  [-60.0, 8.4], [-57.2, 6.0], [-52.0, 4.8], [-50.0, 1.0], [-44.5, -2.3],
  [-40.0, -2.9], [-35.4, -5.2], [-34.8, -8.0], [-37.2, -11.3], [-39.0, -14.5],
  [-39.2, -17.8], [-41.0, -22.0], [-44.6, -23.2], [-48.4, -25.8],
  [-48.7, -28.5], [-52.2, -32.6], [-54.9, -35.0], [-58.2, -34.2],
  [-56.8, -36.6], [-58.0, -38.3], [-62.2, -39.0], [-65.0, -41.0],
  [-63.8, -42.6], [-67.4, -46.0], [-65.8, -47.8], [-69.0, -50.8],
  [-68.3, -52.6], [-65.4, -54.8], [-69.0, -55.4], [-73.5, -52.5],
  [-75.4, -48.0], [-73.6, -42.0], [-73.4, -37.4], [-71.6, -33.0],
  [-70.9, -27.5], [-70.2, -19.5], [-75.8, -14.8], [-77.2, -12.0],
  [-79.8, -7.2], [-81.2, -4.6], [-80.2, -2.6], [-80.0, 0.8], [-77.4, 3.8],
];

Offset _lage(List<double> p, Size size) {
  const west = -94.0, nord = 15.0, grad = 73.0;
  // Narrower in longitude so that the shape looks right at 20 degrees south.
  return Offset(
    size.width * (0.5 + (p[0] - west - 37) * 0.94 / grad),
    size.height * (nord - p[1]) / grad,
  );
}

class _StationenMaler extends CustomPainter {
  const _StationenMaler(this.punkte, this.aktiv, this.karte);
  final List<Offset> punkte;
  final int aktiv;
  final bool karte;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..color = karte ? const Color(0xFF10202B) : const Color(0xFF15161A));
    if (karte) {
      final land = Path()
        ..addPolygon([for (final p in _kueste) _lage(p, size)], true);
      canvas.drawPath(land, Paint()..color = const Color(0xFF3B4238));
      canvas.drawPath(
          land,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = 1.2
            ..color = const Color(0xFF7E8A74));
    }
    for (var i = 1; i < punkte.length; i++) {
      canvas.drawLine(
          punkte[i - 1],
          punkte[i],
          Paint()
            ..strokeWidth = i <= aktiv ? 2.5 : 1.5
            ..color = i <= aktiv ? _gold : Colors.white24);
    }
    for (var i = 0; i < punkte.length; i++) {
      final on = i == aktiv;
      if (on) {
        canvas.drawCircle(
            punkte[i], 13, Paint()..color = const Color(0x44EBBE3A));
      }
      canvas.drawCircle(
          punkte[i], on ? 7 : 5, Paint()..color = const Color(0xFF15161A));
      canvas.drawCircle(punkte[i], on ? 6 : 4,
          Paint()..color = i <= aktiv ? _gold : const Color(0xFFB9B6BE));
    }
  }

  @override
  bool shouldRepaint(_StationenMaler old) =>
      old.aktiv != aktiv || old.punkte.first != punkte.first;
}
