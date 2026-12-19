// Reveal of a stage of the hidden area (see geheimnis_stufen.dart): the
// photo of the stage comes out of the dark while light tears open over it,
// then the message and the points needed for the next stage. Plays once per
// stage; the 10-tap way into the area stays as it is.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'geheimnis_stufen.dart';

/// Full-screen reveal: darkness, a breathing light that tears open into
/// rings of light, sparks, then the message. Pops with true on "enter".
class EasterEggReveal extends StatefulWidget {
  const EasterEggReveal({super.key, required this.points, required this.stufe});
  final int points;
  final GeheimnisStufe stufe;

  @override
  State<EasterEggReveal> createState() => _EasterEggRevealState();
}

class _EasterEggRevealState extends State<EasterEggReveal>
    with TickerProviderStateMixin {
  late final AnimationController _open = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3200))
    ..forward();
  late final AnimationController _loop =
      AnimationController(vsync: this, duration: const Duration(seconds: 6))
        ..repeat();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduced motion: show the end state at once.
    if (MediaQuery.of(context).disableAnimations) {
      _open.value = 1;
      _loop.stop();
    }
  }

  @override
  void dispose() {
    _open.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return Scaffold(
      backgroundColor: Colors.black,
      body: AnimatedBuilder(
        animation: Listenable.merge([_open, _loop]),
        builder: (context, _) {
          final t = _open.value;
          final text =
              Curves.easeOut.transform(((t - 0.55) / 0.45).clamp(0.0, 1.0));
          final photo =
              Curves.easeOut.transform(((t - 0.2) / 0.6).clamp(0.0, 1.0));
          return Stack(fit: StackFit.expand, children: [
            Opacity(
              opacity: photo,
              child: Transform.scale(
                scale: 1.25 - 0.25 * photo,
                child: Image.asset(widget.stufe.bild,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink()),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x66000000),
                    Color(0x33000000),
                    Color(0xF2000000)
                  ],
                  stops: [0, 0.35, 0.75],
                ),
              ),
            ),
            Opacity(
              opacity: 1 - 0.65 * photo,
              child: CustomPaint(
                  painter:
                      _RiftPainter(open: t, spin: reduce ? 0 : _loop.value)),
            ),
            SafeArea(
              child: Opacity(
                opacity: text,
                child: Transform.translate(
                  offset: Offset(0, 24 * (1 - text)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      children: [
                        const Spacer(flex: 5),
                        Text('NEUE STUFE · AB ${widget.stufe.ab} PUNKTEN',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Color(0xFFFFE3A3),
                                fontSize: 14,
                                letterSpacing: 4,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 10),
                        Text(widget.stufe.name,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 30,
                                height: 1.15,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        Text(
                            'Du hast ${widget.points} Punkte gesammelt. '
                            '${widget.stufe.enthuellung}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                                height: 1.45)),
                        const SizedBox(height: 10),
                        Text(_naechste(widget.points),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Color(0xFFFFE3A3), fontSize: 14)),
                        const Spacer(flex: 2),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFFFD27A),
                              foregroundColor: Colors.black,
                              minimumSize: const Size.fromHeight(54),
                            ),
                            icon: const Icon(Icons.lock_open_rounded),
                            label: const Text('Jetzt ansehen',
                                style: TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.bold)),
                            onPressed: () => Navigator.of(context).pop(true),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Später',
                              style: TextStyle(color: Colors.white60)),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                            'Du findest alle Stufen jederzeit wieder: zehnmal '
                            'auf das Portal auf dem Startbildschirm tippen.',
                            textAlign: TextAlign.center,
                            style:
                                TextStyle(color: Colors.white38, fontSize: 12)),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ]);
        },
      ),
    );
  }
}

String _naechste(int points) {
  final next = naechsteStufe(points);
  return next == null
      ? 'Damit sind alle Stufen offen.'
      : 'Nächste Stufe: ${next.name}, noch ${next.ab - points} Punkte.';
}

/// Light tearing open in the dark: a warm core, rings of light and sparks
/// drifting outwards. Deterministic, so every frame is smooth.
class _RiftPainter extends CustomPainter {
  _RiftPainter({required this.open, required this.spin});
  final double open;
  final double spin;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.32);
    final maxR = size.longestSide * 0.75;
    final burst = Curves.easeOutExpo.transform(open.clamp(0.0, 1.0));

    // Glow of the core, breathing slightly.
    final breathe = 1 + 0.06 * math.sin(spin * math.pi * 2);
    final glowR = (60 + 220 * burst) * breathe;
    canvas.drawCircle(
      c,
      glowR,
      Paint()
        ..shader = RadialGradient(colors: [
          const Color(0xFFFFF4D6).withValues(alpha: 0.95 * burst),
          const Color(0xFFFFB347).withValues(alpha: 0.45 * burst),
          const Color(0xFF6B2FD9).withValues(alpha: 0.18 * burst),
          Colors.transparent,
        ], stops: const [
          0,
          0.25,
          0.6,
          1
        ]).createShader(Rect.fromCircle(center: c, radius: glowR)),
    );

    // Expanding rings.
    for (var i = 0; i < 4; i++) {
      final p = ((open * 1.4) - i * 0.18).clamp(0.0, 1.0);
      if (p <= 0) continue;
      final r = maxR * Curves.easeOutCubic.transform(p);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 * (1 - p) + 0.5
          ..color = const Color(0xFFFFD27A).withValues(alpha: 0.7 * (1 - p)),
      );
    }

    // Sparks.
    final rnd = math.Random(7);
    for (var i = 0; i < 140; i++) {
      final angle = rnd.nextDouble() * math.pi * 2 + spin * 0.6;
      final speed = 0.25 + rnd.nextDouble() * 0.75;
      final d = maxR * 0.6 * speed * burst + 30 * math.sin(spin * 6 + i);
      final pos = c + Offset(math.cos(angle) * d, math.sin(angle) * d);
      final a = (burst * (1 - speed * 0.6)).clamp(0.0, 1.0);
      canvas.drawCircle(
        pos,
        0.8 + rnd.nextDouble() * 1.8,
        Paint()
          ..color = Color.lerp(const Color(0xFFFFF1C9), const Color(0xFFB98CFF),
                  rnd.nextDouble())!
              .withValues(alpha: a),
      );
    }
  }

  @override
  bool shouldRepaint(_RiftPainter old) => old.open != open || old.spin != spin;
}
