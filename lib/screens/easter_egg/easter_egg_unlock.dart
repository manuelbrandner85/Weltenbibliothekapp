// Automatic unlock of the hidden portal (easter egg) for people who use the
// app a lot: once the points total (counted by the server, see
// PointsService) reaches [easterEggPoints], a full-screen reveal plays once
// and opens the hidden menu. The 10-tap way into the menu stays as it is.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Points needed (level 6 in UserLevel: 100 + 200 + 300 + 400 + 500).
const easterEggPoints = 1500;
const _kShown = 'easter_egg_auto_unlocked';

/// True when the reveal should play now.
bool easterEggDue(int total, bool alreadyShown) =>
    !alreadyShown && total >= easterEggPoints;

/// Remembers the reveal; returns true only the first time.
Future<bool> claimEasterEggReveal(int total) async {
  final prefs = await SharedPreferences.getInstance();
  if (!easterEggDue(total, prefs.getBool(_kShown) ?? false)) return false;
  await prefs.setBool(_kShown, true);
  return true;
}

/// Full-screen reveal: darkness, a breathing light that tears open into
/// rings of light, sparks, then the message. Pops with true on "enter".
class EasterEggReveal extends StatefulWidget {
  const EasterEggReveal({super.key, required this.points});
  final int points;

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
          return Stack(fit: StackFit.expand, children: [
            CustomPaint(
                painter: _RiftPainter(open: t, spin: reduce ? 0 : _loop.value)),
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
                        const Text('DAS GEHEIME PORTAL',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Color(0xFFFFE3A3),
                                fontSize: 14,
                                letterSpacing: 4,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 10),
                        const Text('hat sich für dich geöffnet',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 30,
                                height: 1.15,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        Text(
                            'Du hast ${widget.points} Punkte gesammelt und '
                            'gehörst zu den Neugierigsten der Weltenbibliothek. '
                            'Dafür steht dir ab jetzt der verborgene Bereich '
                            'offen.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                                height: 1.45)),
                        const Spacer(flex: 2),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFFFD27A),
                              foregroundColor: Colors.black,
                              minimumSize: const Size.fromHeight(54),
                              textStyle: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.bold),
                            ),
                            icon: const Icon(Icons.lock_open_rounded),
                            label: const Text('Portal betreten'),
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
                            'Du findest den Bereich jederzeit wieder: zehnmal '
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
