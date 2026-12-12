// Own schematic drawings to tap. None of them copies a film picture, a cover,
// a logo or a character, and none marks what somebody claims to see.

import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/versteckte_botschaften/faelle.dart';
import '../../../data/versteckte_botschaften/modelle.dart';

const _gold = Color(0xFFEBBE3A);
const _sub = TextStyle(color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4);
const _nachtOben = Color(0xFF0B1020);
const _nachtUnten = Color(0xFF232A40);

/// The drawing for [bild] with its controls and caption.
class BotschaftZeichnung extends StatelessWidget {
  const BotschaftZeichnung(this.bild, {super.key});
  final BotschaftBild bild;

  @override
  Widget build(BuildContext context) => switch (bild) {
        BotschaftBild.hochhaus => const _Zoom(
            maler: _Hochhaus.new,
            fern: 'Im Vorbeiflug: viele Fenster, eins davon mit Bild.',
            nah:
                'Von Nahem: ein Fenster mit einem Rahmen. Wir lassen ihn leer.',
            knopfNah: 'Fenster ansehen',
            knopfFern: 'Zurück zum Haus',
          ),
        BotschaftBild.schloss => const _Zoom(
            maler: _Schloss.new,
            fern: 'So klein steht ein Schloss im Hintergrund einer Hülle.',
            nah: 'Vergrößert: Türme mit spitzen Dächern. Es ist unser eigenes '
                'Schloss, nicht das von der Hülle.',
            knopfNah: 'Größer ansehen',
            knopfFern: 'Wieder klein',
          ),
        BotschaftBild.kiste => const _Zoom(
            maler: _Kiste.new,
            fern: 'Eine Kiste am Steg, vom Dampfer aus gesehen.',
            nah: 'Von Nahem: Winkel und Zirkel, die bekanntesten Zeichen der '
                'Freimaurer.',
            knopfNah: 'Näher heran',
            knopfFern: 'Zurück zum Dampfer',
          ),
        BotschaftBild.filmstreifen => const _Filmstreifen(),
        BotschaftBild.staub => const _Staub(),
        BotschaftBild.sehtafel => const _Sehtafel(),
        BotschaftBild.tuerschild => const _Tueren(),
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
  const _Knopf(this.label, this.onTap, {this.icon = Icons.touch_app});
  final String label;
  final VoidCallback? onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) => TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: _gold,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          minimumSize: const Size(48, 48),
        ),
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label, style: const TextStyle(fontSize: 15)),
      );
}

// ---------------------------------------------------------------- zoom

class _Zoom extends StatefulWidget {
  const _Zoom({
    required this.maler,
    required this.fern,
    required this.nah,
    required this.knopfNah,
    required this.knopfFern,
  });

  final CustomPainter Function(double t) maler;
  final String fern;
  final String nah;
  final String knopfNah;
  final String knopfFern;

  @override
  State<_Zoom> createState() => _ZoomState();
}

class _ZoomState extends State<_Zoom> {
  bool _nah = false;

  void _toggle() => setState(() => _nah = !_nah);

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    return _Rahmen(
      text: _nah ? widget.nah : widget.fern,
      unten: _Knopf(_nah ? widget.knopfFern : widget.knopfNah, _toggle,
          icon: _nah ? Icons.refresh : Icons.zoom_in),
      child: GestureDetector(
        onTap: _toggle,
        excludeFromSemantics: true,
        child: AspectRatio(
          aspectRatio: 16 / 11,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: _nah ? 1 : 0),
            duration: still ? Duration.zero : const Duration(milliseconds: 650),
            curve: Curves.easeInOutCubic,
            builder: (_, t, __) => CustomPaint(
              painter: widget.maler(t),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

void _himmel(Canvas canvas, Size size) {
  final rect = Offset.zero & size;
  canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_nachtOben, _nachtUnten],
        ).createShader(rect));
  final random = math.Random(7);
  for (var i = 0; i < 60; i++) {
    canvas.drawCircle(
        Offset(random.nextDouble() * size.width,
            random.nextDouble() * size.height * 0.6),
        0.4 + random.nextDouble() * 0.7,
        Paint()
          ..color =
              Colors.white.withValues(alpha: 0.2 + random.nextDouble() * 0.45));
  }
}

/// Moves the view from the whole picture towards [focus] as [t] goes to 1.
void _naeher(Canvas canvas, Size size, Offset focus, double scale, double t) {
  final s = 1 + (scale - 1) * t;
  final c = Offset.lerp(size.center(Offset.zero), focus, t)!;
  canvas
    ..translate(size.width / 2, size.height / 2)
    ..scale(s)
    ..translate(-c.dx, -c.dy);
}

class _Hochhaus extends CustomPainter {
  const _Hochhaus(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    _himmel(canvas, size);
    final w = size.width, h = size.height;
    final random = math.Random(3);

    // Silhouettes in the distance.
    for (var x = -0.02; x < 1; x += 0.09) {
      final top = h * (0.45 + random.nextDouble() * 0.3);
      canvas.drawRect(Rect.fromLTRB(x * w, top, (x + 0.08) * w, h),
          Paint()..color = const Color(0xFF151B2D));
    }

    canvas.save();
    final house = Rect.fromLTRB(w * 0.3, h * 0.06, w * 0.7, h * 1.1);
    const cols = 7, rows = 9;
    final cell = Size(house.width / cols, house.height / rows);
    final target = Rect.fromLTWH(house.left + 4 * cell.width,
        house.top + 3 * cell.height, cell.width, cell.height);
    _naeher(canvas, size, target.center, 6, t);

    canvas.drawRect(
        house,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFF4A3F3B), Color(0xFF2C2626)],
          ).createShader(house));
    canvas.drawRect(
        Rect.fromLTRB(house.left - w * 0.01, house.top - h * 0.02,
            house.right + w * 0.01, house.top + h * 0.012),
        Paint()..color = const Color(0xFF5A4D47));

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final box = Rect.fromLTWH(
          house.left + (c + 0.24) * cell.width,
          house.top + (r + 0.2) * cell.height,
          cell.width * 0.52,
          cell.height * 0.6,
        );
        final special = r == 3 && c == 4;
        final lit = special || random.nextDouble() < 0.35;
        canvas.drawRect(box.inflate(cell.width * 0.035),
            Paint()..color = const Color(0xFF1B1717));
        canvas.drawRect(
            box,
            Paint()
              ..color =
                  lit ? const Color(0xFFC79A55) : const Color(0xFF1C2231));
        if (special) {
          // The picture frame stays empty on purpose.
          final frame = Rect.fromCenter(
              center: box.center,
              width: box.width * 0.46,
              height: box.height * 0.5);
          canvas.drawRect(frame, Paint()..color = const Color(0xFFE9DFC9));
          canvas.drawRect(
              frame,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = box.width * 0.05
                ..color = const Color(0xFF5B3D1E));
        } else {
          canvas.drawLine(
              box.topCenter,
              box.bottomCenter,
              Paint()
                ..strokeWidth = box.width * 0.05
                ..color = const Color(0xFF1B1717));
        }
        canvas.drawRect(
            Rect.fromLTWH(box.left - cell.width * 0.06, box.bottom,
                box.width + cell.width * 0.12, cell.height * 0.05),
            Paint()..color = const Color(0xFF6A5B54));
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Hochhaus old) => old.t != t;
}

class _Schloss extends CustomPainter {
  const _Schloss(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final all = Offset.zero & size;
    canvas.clipRect(all);
    canvas.drawRect(
        all,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1B2740), Color(0xFF7A5B4B), Color(0xFFC08B57)],
            stops: [0, 0.62, 1],
          ).createShader(all));

    final horizon = h * 0.8;
    final s = 0.16 + 0.84 * t;
    canvas.save();
    canvas.translate(w / 2, horizon);
    canvas.scale(s);

    // x, width and height of each tower, as parts of the picture.
    const towers = [
      [-0.30, 0.050, 0.30],
      [-0.235, 0.060, 0.42],
      [-0.17, 0.045, 0.34],
      [-0.115, 0.065, 0.52],
      [-0.045, 0.050, 0.46],
      [0.02, 0.080, 0.60],
      [0.085, 0.045, 0.44],
      [0.145, 0.060, 0.50],
      [0.21, 0.050, 0.33],
      [0.275, 0.055, 0.40],
    ];
    final body = Rect.fromLTRB(-w * 0.33, -h * 0.2, w * 0.33, h * 0.02);
    for (final p in towers) {
      final tw = p[1] * w, th = p[2] * h, x = p[0] * w;
      final wall = Rect.fromLTWH(x - tw / 2, -th, tw, th);
      canvas.drawRect(
          wall,
          Paint()
            ..shader = const LinearGradient(
              colors: [Color(0xFFD9B98A), Color(0xFF8A6A50)],
            ).createShader(wall));
      final roof = Path()
        ..moveTo(x - tw * 0.68, -th)
        ..lineTo(x, -th - tw * 1.9)
        ..lineTo(x + tw * 0.68, -th)
        ..close();
      canvas.drawPath(roof, Paint()..color = const Color(0xFF38506B));
      canvas.drawPath(
          Path()
            ..moveTo(x, -th - tw * 1.9)
            ..lineTo(x + tw * 0.68, -th)
            ..lineTo(x + tw * 0.1, -th)
            ..close(),
          Paint()..color = const Color(0xFF273A50));
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(
                  center: Offset(x, -th + tw * 0.9),
                  width: tw * 0.22,
                  height: tw * 0.5),
              Radius.circular(tw * 0.11)),
          Paint()..color = const Color(0xFF3A2C25));
    }
    canvas.drawRect(
        body,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFCBA97B), Color(0xFF7A5D47)],
          ).createShader(body));
    for (var i = 0; i < 22; i += 2) {
      canvas.drawRect(
          Rect.fromLTWH(body.left + i * body.width / 22, body.top - h * 0.02,
              body.width / 22, h * 0.021),
          Paint()..color = const Color(0xFFB08F67));
    }
    canvas.drawRRect(
        RRect.fromRectAndCorners(
            Rect.fromCenter(
                center: Offset(0, -h * 0.04),
                width: w * 0.07,
                height: h * 0.12),
            topLeft: Radius.circular(w * 0.035),
            topRight: Radius.circular(w * 0.035)),
        Paint()..color = const Color(0xFF32251F));
    canvas.restore();

    canvas.drawRect(Rect.fromLTRB(0, horizon, w, h),
        Paint()..color = const Color(0xFF1D3244));
    for (var i = 0; i < 9; i++) {
      final y = horizon + (h - horizon) * (i + 0.6) / 9;
      canvas.drawLine(
          Offset(w * (0.08 + 0.05 * (i % 4)), y),
          Offset(w * (0.92 - 0.06 * (i % 3)), y),
          Paint()
            ..strokeWidth = 1
            ..color = const Color(0x33E7B77C));
    }
  }

  @override
  bool shouldRepaint(_Schloss old) => old.t != t;
}

class _Kiste extends CustomPainter {
  const _Kiste(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.clipRect(Offset.zero & size);
    _himmel(canvas, size);
    final water = Rect.fromLTRB(0, h * 0.55, w, h);
    canvas.drawRect(water, Paint()..color = const Color(0xFF18303A));
    for (var i = 0; i < 10; i++) {
      canvas.drawLine(
          Offset(w * (0.05 + 0.07 * (i % 5)), h * (0.6 + 0.038 * i)),
          Offset(w * (0.45 + 0.1 * (i % 5)), h * (0.6 + 0.038 * i)),
          Paint()
            ..strokeWidth = 1
            ..color = const Color(0x22FFFFFF));
    }

    canvas.save();
    final box = Rect.fromLTWH(w * 0.54, h * 0.42, w * 0.17, h * 0.22);
    _naeher(canvas, size, box.center, 3.6, t);

    // Landing stage; the crate stands flat on its planks.
    for (final x in [0.44, 0.6, 0.76, 0.92]) {
      canvas.drawRect(Rect.fromLTWH(w * x, h * 0.64, w * 0.018, h * 0.2),
          Paint()..color = const Color(0xFF3A2C22));
    }
    canvas.drawRect(Rect.fromLTRB(w * 0.4, h * 0.635, w * 1.1, h * 0.675),
        Paint()..color = const Color(0xFF6A5341));
    canvas.drawRect(Rect.fromLTRB(w * 0.4, h * 0.665, w * 1.1, h * 0.675),
        Paint()..color = const Color(0xFF45352A));

    canvas.drawRect(
        box,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFA8713F), Color(0xFF6E4525)],
          ).createShader(box));
    final line = Paint()
      ..strokeWidth = box.width * 0.012
      ..color = const Color(0xFF4A2E18);
    for (var i = 1; i < 4; i++) {
      final y = box.top + box.height * i / 4;
      canvas.drawLine(Offset(box.left, y), Offset(box.right, y), line);
    }
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = box.width * 0.07
      ..color = const Color(0xFF8A5930);
    canvas.drawRect(box.deflate(box.width * 0.035), rim);
    for (final o in [
      box.topLeft + Offset(box.width * 0.035, box.width * 0.035),
      box.topRight + Offset(-box.width * 0.035, box.width * 0.035),
      box.bottomLeft + Offset(box.width * 0.035, -box.width * 0.035),
      box.bottomRight + Offset(-box.width * 0.035, -box.width * 0.035),
    ]) {
      canvas.drawCircle(
          o, box.width * 0.013, Paint()..color = const Color(0xFF2E2018));
    }

    // Square and compasses, burnt into the wood.
    final m = box.center;
    final u = box.width * 0.27;
    final burn = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square
      ..strokeWidth = box.width * 0.045
      ..color = const Color(0xFF2A1A0E);
    canvas.drawPath(
        Path()
          ..moveTo(m.dx - u, m.dy + u * 0.15)
          ..lineTo(m.dx, m.dy + u * 0.95)
          ..lineTo(m.dx + u, m.dy + u * 0.15),
        burn);
    final leg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = box.width * 0.032
      ..color = const Color(0xFF2A1A0E);
    canvas.drawLine(
        Offset(m.dx, m.dy - u), Offset(m.dx - u * 0.72, m.dy + u * 0.7), leg);
    canvas.drawLine(
        Offset(m.dx, m.dy - u), Offset(m.dx + u * 0.72, m.dy + u * 0.7), leg);
    canvas.drawCircle(Offset(m.dx, m.dy - u), box.width * 0.04,
        Paint()..color = const Color(0xFF2A1A0E));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Kiste old) => old.t != t;
}

// ---------------------------------------------------------------- film strip

class _Filmstreifen extends StatefulWidget {
  const _Filmstreifen();

  @override
  State<_Filmstreifen> createState() => _FilmstreifenState();
}

class _FilmstreifenState extends State<_Filmstreifen> {
  bool _ganz = false;

  @override
  Widget build(BuildContext context) => _Rahmen(
        text: _ganz
            ? 'Der ganze Film: 5.500 Punkte, jeder steht für 20 Einzelbilder. '
                'Nur der goldene Punkt enthält die beiden Bilder.'
            : 'Ein Stück Film. Die beiden goldenen Bilder folgen nicht direkt '
                'aufeinander. Jedes ist nur einen Wimpernschlag lang zu sehen.',
        unten: _Knopf(_ganz ? 'Ein Stück ansehen' : 'Ganzen Film ansehen',
            () => setState(() => _ganz = !_ganz)),
        child: GestureDetector(
          excludeFromSemantics: true,
          onTap: () => setState(() => _ganz = !_ganz),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: CustomPaint(
              painter: _ganz ? const _AlleBilder() : const _Streifen(),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
}

class _Streifen extends CustomPainter {
  const _Streifen();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xFF1A1B1F));
    final h = size.height, w = size.width;
    final strip = Rect.fromLTRB(0, h * 0.24, w, h * 0.76);
    canvas.drawRect(strip, Paint()..color = const Color(0xFF060607));
    const n = 7;
    final fw = w / n;
    final hole = Paint()..color = const Color(0xFF34363D);
    for (var i = 0; i < n * 3; i++) {
      final x = (i + 0.5) * w / (n * 3);
      for (final y in [strip.top + h * 0.045, strip.bottom - h * 0.045]) {
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromCenter(
                    center: Offset(x, y), width: fw * 0.14, height: h * 0.04),
                const Radius.circular(2)),
            hole);
      }
    }
    for (var i = 0; i < n; i++) {
      final frame = Rect.fromLTRB(i * fw + fw * 0.06, strip.top + h * 0.09,
          (i + 1) * fw - fw * 0.06, strip.bottom - h * 0.09);
      final gold = i == 2 || i == 4;
      canvas.drawRect(
          frame,
          Paint()
            ..color = gold ? const Color(0xFF4B3D14) : const Color(0xFF26304A));
      if (gold) {
        canvas.drawRect(
            frame,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = _gold);
      }
    }
  }

  @override
  bool shouldRepaint(_Streifen old) => false;
}

class _AlleBilder extends CustomPainter {
  const _AlleBilder();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xFF0D0E12));
    const cols = 100, rows = 55, hit = 1430;
    final dx = size.width / cols, dy = size.height / rows;
    Offset at(int i) => Offset((i % cols + 0.5) * dx, (i ~/ cols + 0.5) * dy);
    canvas.drawPoints(
        PointMode.points,
        [for (var i = 0; i < cols * rows; i++) at(i)],
        Paint()
          ..strokeWidth = math.min(dx, dy) * 0.5
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF4C5570));
    canvas.drawCircle(at(hit), math.min(dx, dy) * 0.8, Paint()..color = _gold);
  }

  @override
  bool shouldRepaint(_AlleBilder old) => false;
}

// ---------------------------------------------------------------- dust

class _Staub extends StatefulWidget {
  const _Staub();

  @override
  State<_Staub> createState() => _StaubState();
}

class _StaubState extends State<_Staub> {
  int _lesart = 0;

  @override
  Widget build(BuildContext context) {
    const namen = ['Nur Staub', 'Lesart SEX', 'Lesart SFX'];
    const texte = [
      'Derselbe Staub in allen drei Ansichten. Was siehst du?',
      'Mit dieser Linie liest du das Wort, das 1995 in der Zeitung stand.',
      'Mit dieser Linie liest du das Kürzel für Spezialeffekte, das die '
          'Zeichner nennen.',
    ];
    return _Rahmen(
      text: texte[_lesart],
      unten: Wrap(spacing: 14, children: [
        for (var i = 0; i < 3; i++)
          Semantics(
            selected: _lesart == i,
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: _lesart == i ? _gold : Colors.white70,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: const Size(48, 48),
              ),
              onPressed: () => setState(() => _lesart = i),
              child: Text(namen[i],
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight:
                          _lesart == i ? FontWeight.w600 : FontWeight.w400)),
            ),
          ),
      ]),
      child: GestureDetector(
        excludeFromSemantics: true,
        onTap: () => setState(() => _lesart = (_lesart + 1) % 3),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: CustomPaint(
            painter: _StaubMaler(_lesart),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _StaubMaler extends CustomPainter {
  const _StaubMaler(this.lesart);
  final int lesart;

  // Strokes in parts of the picture.
  static const _s = [
    [0.33, 0.33], [0.28, 0.28], [0.22, 0.30], [0.20, 0.38], [0.25, 0.46], //
    [0.31, 0.53], [0.32, 0.62], [0.27, 0.69], [0.20, 0.66],
  ];
  static const _stamm = [
    [0.43, 0.67],
    [0.44, 0.30]
  ];
  static const _oben = [
    [0.44, 0.30],
    [0.55, 0.27]
  ];
  static const _mitte = [
    [0.435, 0.48],
    [0.53, 0.46]
  ];
  static const _unten = [
    [0.43, 0.67],
    [0.54, 0.66]
  ];
  static const _x1 = [
    [0.64, 0.28],
    [0.79, 0.68]
  ];
  static const _x2 = [
    [0.79, 0.27],
    [0.63, 0.69]
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    _himmel(canvas, size);
    final random = math.Random(21);
    double wolke() =>
        (random.nextDouble() + random.nextDouble() + random.nextDouble()) /
            1.5 -
        1;

    void staub(
        List<List<double>> line, int count, double spread, double alpha) {
      for (var i = 0; i < count; i++) {
        final p = random.nextDouble() * (line.length - 1);
        final a = line[p.floor()],
            b = line[math.min(p.floor() + 1, line.length - 1)];
        final f = p - p.floor();
        final o = Offset(
          (a[0] + (b[0] - a[0]) * f) * size.width +
              wolke() * spread * size.width,
          (a[1] + (b[1] - a[1]) * f) * size.height +
              wolke() * spread * size.width,
        );
        canvas.drawCircle(
            o,
            0.5 + random.nextDouble() * 1.1,
            Paint()
              ..color = const Color(0xFFE8DCC4).withValues(
                  alpha: alpha * (0.35 + random.nextDouble() * 0.65)));
      }
    }

    staub(const [
      [0.08, 0.5],
      [0.5, 0.42],
      [0.94, 0.52]
    ], 1100, 0.17, 0.6);
    staub(_s, 330, 0.05, 0.75);
    staub(_stamm, 170, 0.046, 0.75);
    staub(_oben, 85, 0.046, 0.7);
    staub(_mitte, 75, 0.046, 0.7);
    // Thin enough that both readings stay possible.
    staub(_unten, 40, 0.05, 0.6);
    staub(_x1, 170, 0.046, 0.75);
    staub(_x2, 170, 0.046, 0.75);

    if (lesart == 0) return;
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2.5
      ..color = _gold;
    for (final line in [
      _s, _stamm, _oben, _mitte, _x1, _x2, //
      if (lesart == 1) _unten,
    ]) {
      final path = Path()
        ..moveTo(line.first[0] * size.width, line.first[1] * size.height);
      for (final p in line.skip(1)) {
        path.lineTo(p[0] * size.width, p[1] * size.height);
      }
      canvas.drawPath(path, pen);
    }
  }

  @override
  bool shouldRepaint(_StaubMaler old) => old.lesart != lesart;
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
    const tafel = ['A', 'S K', 'A B O', 'U T I L', 'L U M I N', 'A T I'];
    const worte = ['ASK', 'ABOUT', 'ILLUMINATI'];
    final zeilen = _lesen ? worte : tafel;
    return _Rahmen(
      text: _lesen
          ? 'Dieselben Buchstaben in der richtigen Trennung: „Ask about '
              'Illuminati“, frag nach den Illuminaten.'
          : 'Auf den ersten Blick einzelne Buchstaben wie beim Augenarzt. Wie '
              'sie in der Serie genau stehen, zeigen wir nicht.',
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

// ---------------------------------------------------------------- doors

class _Tueren extends StatefulWidget {
  const _Tueren();

  @override
  State<_Tueren> createState() => _TuerenState();
}

class _TuerenState extends State<_Tueren> {
  int _nummer = 33;

  @override
  Widget build(BuildContext context) {
    Widget schild(int n) => Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: () => setState(() => _nummer = n),
            child: Align(
              alignment: const Alignment(0, -0.12),
              child: Text('$n',
                  style: TextStyle(
                      color: _nummer == n ? _gold : const Color(0xFFD8CDB8),
                      fontSize: 20,
                      fontWeight: FontWeight.w600)),
            ),
          ),
        );
    return _Rahmen(
      text: _nummer == 33
          ? 'Royal Street 33: der Club. Sein Name ist die Hausnummer, sagt '
              'Disney. Andere denken an den 33. Grad.'
          : 'Royal Street 31: nebenan liegt das Restaurant Blue Bayou, offen '
              'für alle Gäste.',
      unten: Wrap(spacing: 14, children: [
        _Knopf('Tür 31', () => setState(() => _nummer = 31)),
        _Knopf('Tür 33', () => setState(() => _nummer = 33)),
      ]),
      child: AspectRatio(
        aspectRatio: 16 / 11,
        child: CustomPaint(
          painter: _TuerenMaler(_nummer),
          child: ExcludeSemantics(
            child: Row(children: [schild(31), schild(33)]),
          ),
        ),
      ),
    );
  }
}

class _TuerenMaler extends CustomPainter {
  const _TuerenMaler(this.nummer);
  final int nummer;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final all = Offset.zero & size;
    canvas.clipRect(all);
    canvas.drawRect(
        all,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3B3430), Color(0xFF26211F)],
          ).createShader(all));
    canvas.drawRect(Rect.fromLTRB(0, h * 0.92, w, h),
        Paint()..color = const Color(0xFF15120F));

    for (var i = 0; i < 2; i++) {
      final cx = w * (0.25 + 0.5 * i);
      final active = nummer == (i == 0 ? 31 : 33);
      final door =
          Rect.fromLTRB(cx - w * 0.14, h * 0.14, cx + w * 0.14, h * 0.92);
      if (active) {
        final glow = Rect.fromCircle(center: door.center, radius: w * 0.34);
        canvas.drawRect(
            glow,
            Paint()
              ..shader = const RadialGradient(
                colors: [Color(0x55EBBE3A), Color(0x00EBBE3A)],
              ).createShader(glow));
      }
      canvas.drawRect(
          door.inflate(w * 0.02), Paint()..color = const Color(0xFF5A4A3C));
      canvas.drawRect(
          door,
          Paint()
            ..color =
                i == 0 ? const Color(0xFF3F2A22) : const Color(0xFF2C4045));
      final panel = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0x55000000);
      for (final r in [
        Rect.fromLTRB(
            door.left + w * 0.03, h * 0.2, door.right - w * 0.03, h * 0.34),
        Rect.fromLTRB(
            door.left + w * 0.03, h * 0.56, door.right - w * 0.03, h * 0.86),
      ]) {
        canvas.drawRect(r, panel);
      }
      // Plain oval plate, not the sign of the club.
      final plate = Rect.fromCenter(
          center: Offset(cx, h * 0.445), width: w * 0.14, height: h * 0.17);
      canvas.drawOval(plate, Paint()..color = const Color(0xFF1B1715));
      canvas.drawOval(
          plate,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = active ? _gold : const Color(0xFF8C7B62));
      canvas.drawCircle(Offset(door.right - w * 0.025, h * 0.6), w * 0.008,
          Paint()..color = const Color(0xFFB99A5B));
    }
  }

  @override
  bool shouldRepaint(_TuerenMaler old) => old.nummer != nummer;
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
