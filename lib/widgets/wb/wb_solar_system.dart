// The solar system as it stands on a given day, then in time-lapse.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'wb_remote_picture.dart';

/// Mean heliocentric longitude at J2000 and degrees per day.
const _planets = [
  ('planet_mercury', 252.25, 4.09234, 10.0),
  ('planet_venus', 181.98, 1.60214, 15.0),
  ('earth', 100.46, 0.98561, 16.0),
  ('planet_mars', 355.43, 0.52403, 13.0),
  ('planet_jupiter', 34.35, 0.08309, 30.0),
  ('saturn', 50.08, 0.03346, 38.0),
  ('planet_uranus', 314.05, 0.01173, 21.0),
  ('planet_neptune', 304.35, 0.00598, 21.0),
];

/// Longitude in degrees, 0 to 360, of planet [i] (0 is Mercury).
double planetLongitude(int i, double daysSinceJ2000) =>
    (_planets[i].$2 + _planets[i].$3 * daysSinceJ2000) % 360;

class WBSolarSystem extends StatelessWidget {
  const WBSolarSystem({super.key, required this.day, required this.clock});

  final DateTime day;

  /// Repeating controller; four days pass each second.
  final AnimationController clock;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final start = day.difference(DateTime.utc(2000, 1, 1, 12)).inMinutes / 1440;
    return Semantics(
      label: 'Sonnensystem mit acht Planeten',
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: LayoutBuilder(
            builder: (_, box) => AnimatedBuilder(
              animation: clock,
              builder: (_, __) {
                final ms = clock.lastElapsedDuration?.inMilliseconds ?? 0;
                return _system(box.biggest, start + (still ? 0 : ms / 250));
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _system(Size size, double days) {
    final c = size.center(Offset.zero);
    final w = math.min(size.width - 24, 620.0);
    final tilt = math.min(0.4, (size.height - 30) / (w * 0.94));
    double orbit(int i) => w * (0.12 + 0.05 * i);

    final bodies = <(double, Widget)>[
      (
        0,
        Positioned.fromRect(
          rect: Rect.fromCircle(center: c, radius: 25),
          child: const DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: Color(0x99FFB347), blurRadius: 26, spreadRadius: 3),
              ],
            ),
            child: _Picture('sun', 50),
          ),
        ),
      ),
    ];
    for (var i = 0; i < _planets.length; i++) {
      final a = planetLongitude(i, days) * math.pi / 180;
      // Seen from the north the planets run anticlockwise.
      final at = Offset(math.cos(a), -math.sin(a) * tilt) * orbit(i);
      final depth = -math.sin(a);
      final s = _planets[i].$4 * (1 + depth * 0.16);
      final toSun = Offset(-math.cos(a), math.sin(a)) * 0.6;
      bodies.add((
        depth,
        Positioned.fromRect(
          rect: Rect.fromCircle(center: c + at, radius: s / 2),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _Picture(_planets[i].$1, s),
              // Night side, away from the sun. Saturn keeps its rings free.
              if (_planets[i].$1 != 'saturn')
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: Alignment(toSun.dx, toSun.dy),
                      radius: 0.85,
                      colors: const [Color(0x00000000), Color(0xC7000000)],
                      stops: const [0.5, 1],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ));
    }
    bodies.sort((a, b) => a.$1.compareTo(b.$1));
    return Stack(
      children: [
        const Positioned.fill(child: _Stars()),
        Positioned.fill(
          child: CustomPaint(
            painter: _OrbitsPainter([
              for (var i = 0; i < _planets.length; i++)
                Size(orbit(i) * 2, orbit(i) * 2 * tilt),
            ]),
          ),
        ),
        for (final b in bodies) b.$2,
      ],
    );
  }
}

/// Photographed stars that fade out towards the page.
class _Stars extends StatelessWidget {
  const _Stars();

  @override
  Widget build(BuildContext context) => ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.white,
            Colors.white,
            Colors.transparent,
          ],
          stops: [0, 0.25, 0.75, 1],
        ).createShader(r),
        child: LayoutBuilder(
          builder: (_, box) => WBRemotePicture(
            'assets/craft/stars.webp',
            width: box.maxWidth,
            height: box.maxHeight,
            fit: BoxFit.cover,
            fallback: const SizedBox.shrink(),
          ),
        ),
      );
}

class _Picture extends StatelessWidget {
  const _Picture(this.name, this.size);

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => WBRemotePicture(
        'assets/images/icons3d/$name.webp',
        width: size,
        height: size,
        fallback: const DecoratedBox(
          decoration:
              BoxDecoration(shape: BoxShape.circle, color: Color(0xFF8C8577)),
        ),
      );
}

class _OrbitsPainter extends CustomPainter {
  const _OrbitsPainter(this.orbits);

  final List<Size> orbits;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0x2EFFFFFF);
    for (final o in orbits) {
      canvas.drawOval(
        Rect.fromCenter(
            center: size.center(Offset.zero), width: o.width, height: o.height),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_OrbitsPainter old) =>
      old.orbits.first != orbits.first || old.orbits.last != orbits.last;
}
