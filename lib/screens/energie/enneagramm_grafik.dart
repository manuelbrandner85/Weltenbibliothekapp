// Bars for the nine Enneagram types: this run in gold, the last run as a
// thin outline behind it.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/enneagramm_verlauf.dart';

class EnneagrammGrafik extends StatelessWidget {
  const EnneagrammGrafik({super.key, required this.jetzt, this.vorher});

  final List<int> jetzt;
  final List<int>? vorher;

  @override
  Widget build(BuildContext context) {
    final v = vorher;
    final beschreibung = StringBuffer('Punkte je Typ. ');
    for (var i = 0; i < 9; i++) {
      beschreibung.write('Typ ${i + 1}: ${jetzt[i]}');
      if (v != null) beschreibung.write(', letztes Mal ${v[i]}');
      beschreibung.write('. ');
    }
    return Semantics(
      label: beschreibung.toString(),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 190,
              width: double.infinity,
              child: CustomPaint(painter: _Balken(jetzt, v)),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 16, runSpacing: 4, children: [
              _legende(const Color(0xFFEBBE3A), 'Jetzt', voll: true),
              if (v != null)
                _legende(Colors.white70, 'Letztes Mal', voll: false),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _legende(Color c, String text, {required bool voll}) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: voll ? c : Colors.transparent,
              border: Border.all(color: c, width: 1.5),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 6),
          Text(text,
              style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      );
}

class _Balken extends CustomPainter {
  _Balken(this.jetzt, this.vorher);

  final List<int> jetzt;
  final List<int>? vorher;

  @override
  void paint(Canvas canvas, Size size) {
    const unten = 22.0;
    final hoehe = size.height - unten - 16;
    final breite = size.width / 9;
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var s = 0; s <= enneagrammHoechstwert; s += 4) {
      final y = 16 + hoehe * (1 - s / enneagrammHoechstwert);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final gold = Paint()..color = const Color(0xFFEBBE3A);
    final alt = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final v = vorher;
    for (var i = 0; i < 9; i++) {
      final x = i * breite + breite * 0.2;
      final w = breite * 0.6;
      final h = hoehe * jetzt[i] / enneagrammHoechstwert;
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x, 16 + hoehe - h, w, h), const Radius.circular(4)),
          gold);
      if (v != null) {
        final hv = hoehe * v[i] / enneagrammHoechstwert;
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(x - 3, 16 + hoehe - hv, w + 6, hv),
                const Radius.circular(4)),
            alt);
      }
      _text(canvas, '${jetzt[i]}', Offset(x + w / 2, 16 + hoehe - h - 15),
          const TextStyle(color: Colors.white, fontSize: 11));
      _text(
          canvas,
          '${i + 1}',
          Offset(x + w / 2, size.height - unten + 4),
          const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w600));
    }
  }

  void _text(Canvas canvas, String s, Offset mitte, TextStyle style) {
    final tp = TextPainter(
        text: TextSpan(text: s, style: style), textDirection: TextDirection.ltr)
      ..layout();
    tp.paint(canvas, Offset(mitte.dx - tp.width / 2, mitte.dy));
  }

  @override
  bool shouldRepaint(_Balken old) => old.jetzt != jetzt || old.vorher != vorher;
}
