part of '../livekit_group_call_screen.dart';

class _AnimatedBackground extends StatelessWidget {
  final String world;
  final Animation<double> animation;
  final Color accent;
  final RoomTheme theme;

  const _AnimatedBackground({
    required this.world,
    required this.animation,
    required this.accent,
    this.theme = RoomTheme.standard,
  });

  @override
  Widget build(BuildContext context) {
    if (theme == RoomTheme.standard) return LivePicture.room(world);
    final t = animation.value;
    CustomPainter painter;

    switch (theme) {
      case RoomTheme.netzwerk:
        painter = _NetzwerkPainter(t, accent);
      case RoomTheme.kosmos:
        painter = _KosmosPainter(t, accent);
      case RoomTheme.mandala:
        painter = _MandalaPainter(t, accent);
      case RoomTheme.kristall:
        painter = _KristallPainter(t, accent);
      case RoomTheme.standard:
      case RoomTheme.muster:
        if (world == 'materie') {
          painter = _MateriePainter(t, accent);
        } else if (world == 'vorhang') {
          painter = _VorhangPainter(t, accent);
        } else if (world == 'ursprung') {
          painter = _UrsprungPainter(t, accent);
        } else {
          painter = _EnergiePainter(t, accent);
        }
    }

    return CustomPaint(painter: painter);
  }
}

/// Materie — strukturiertes Hexagon-Grid mit pulsierenden Knotenpunkten.
/// Symbolisiert die feste, strukturierte Natur der materiellen Welt.
class _MateriePainter extends CustomPainter {
  final double t;
  final Color accent;

  _MateriePainter(this.t, this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = accent.withValues(alpha: 0.06);

    // Hexagon-Grid (subtil)
    const hexRadius = 60.0;
    final hexHeight = hexRadius * math.sqrt(3);
    final cols = (size.width / (hexRadius * 1.5)).ceil() + 1;
    final rows = (size.height / hexHeight).ceil() + 1;

    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        final x = col * hexRadius * 1.5;
        final y = row * hexHeight + (col.isOdd ? hexHeight / 2 : 0);
        _drawHex(canvas, paint, Offset(x, y), hexRadius);
      }
    }

    // Pulsierende Glow-Punkte an Knotenpunkten
    final pulsePaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 5; i++) {
      final phase = (t + i * 0.2) % 1.0;
      final angle = i * math.pi * 2 / 5 + t * math.pi * 0.3;
      final x = size.width * 0.5 + math.cos(angle) * size.width * 0.35;
      final y = size.height * 0.45 + math.sin(angle) * size.height * 0.25;
      final radius = 80.0 + 40.0 * phase;
      pulsePaint.shader = RadialGradient(
        colors: [
          accent.withValues(alpha: 0.10 * (1 - phase)),
          accent.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: Offset(x, y), radius: radius));
      canvas.drawCircle(Offset(x, y), radius, pulsePaint);
    }
  }

  void _drawHex(Canvas canvas, Paint paint, Offset center, double radius) {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final angle = math.pi / 3 * i;
      final px = center.dx + radius * math.cos(angle);
      final py = center.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(px, py);
      } else {
        path.lineTo(px, py);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _MateriePainter old) => old.t != t;
}

/// Energie — fließende Aurora-Wellen.
/// Symbolisiert die fließende, sich wandelnde Natur der Energie.
class _EnergiePainter extends CustomPainter {
  final double t;
  final Color accent;

  _EnergiePainter(this.t, this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    // Mehrere überlagerte Sinus-Wellen erzeugen den Aurora-Effekt
    for (int wave = 0; wave < 4; wave++) {
      final path = Path();
      final waveY = size.height * (0.3 + wave * 0.15);
      final amplitude = 40.0 + wave * 15.0;
      final frequency = 0.005 + wave * 0.001;
      final phase = t * math.pi * 2 + wave * math.pi / 3;

      path.moveTo(0, waveY);
      for (double x = 0; x <= size.width; x += 4) {
        final y = waveY + math.sin(x * frequency + phase) * amplitude;
        path.lineTo(x, y);
      }

      // Aurora-Gradient: oben farbig, fließt nach unten aus
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 80.0 + wave * 20.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40)
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: 0.04 + wave * 0.005),
            accent.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromLTWH(0, waveY - 60, size.width, 120));
      canvas.drawPath(path, paint);
    }

    // Schwebende Licht-Partikel (Aura-Effekt)
    final particlePaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 15; i++) {
      final seed = i * 0.137;
      final angle = (seed + t * 0.2) * math.pi * 2;
      final radiusPercent = 0.2 + ((i * 7) % 60) / 100;
      final x = size.width * 0.5 + math.cos(angle) * size.width * radiusPercent;
      final y = size.height * 0.5 +
          math.sin(angle * 1.3) * size.height * radiusPercent;
      final particleSize = 1.5 + math.sin(t * math.pi * 2 + i) * 0.8;
      particlePaint.color = accent.withValues(alpha: 0.4);
      canvas.drawCircle(Offset(x, y), particleSize, particlePaint);
      // Glow
      particlePaint.color = accent.withValues(alpha: 0.15);
      canvas.drawCircle(Offset(x, y), particleSize * 3, particlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _EnergiePainter old) => old.t != t;
}

// ─── B10.6: Raumstimmung-Painter ─────────────────────────────────────────────

/// Materie — dichtes Datennetz mit pulsierenden blauen Knotenpunkten.
class _NetzwerkPainter extends CustomPainter {
  final double t;
  final Color accent;
  _NetzwerkPainter(this.t, this.accent);

  static const _nodes = <Offset>[
    Offset(0.15, 0.12),
    Offset(0.45, 0.08),
    Offset(0.80, 0.18),
    Offset(0.10, 0.38),
    Offset(0.35, 0.35),
    Offset(0.65, 0.30),
    Offset(0.88, 0.42),
    Offset(0.20, 0.60),
    Offset(0.50, 0.58),
    Offset(0.75, 0.62),
    Offset(0.12, 0.80),
    Offset(0.40, 0.82),
    Offset(0.70, 0.88),
    Offset(0.90, 0.75),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = accent.withValues(alpha: 0.12);

    // Verbindungslinien zwischen nahen Knoten
    for (int i = 0; i < _nodes.length; i++) {
      for (int j = i + 1; j < _nodes.length; j++) {
        final a = Offset(_nodes[i].dx * size.width, _nodes[i].dy * size.height);
        final b = Offset(_nodes[j].dx * size.width, _nodes[j].dy * size.height);
        final dist = (a - b).distance;
        if (dist < size.width * 0.38) {
          linePaint.color =
              accent.withValues(alpha: 0.09 * (1 - dist / (size.width * 0.38)));
          canvas.drawLine(a, b, linePaint);
        }
      }
    }

    // Pulsierende Knoten mit animiertem Glow
    for (int i = 0; i < _nodes.length; i++) {
      final cx = _nodes[i].dx * size.width;
      final cy = _nodes[i].dy * size.height;
      final phase = (t + i * 0.07) % 1.0;
      final glowR = 40.0 + 20.0 * phase;
      final glowPaint = Paint()
        ..style = PaintingStyle.fill
        ..shader = RadialGradient(colors: [
          accent.withValues(alpha: 0.18 * (1 - phase)),
          accent.withValues(alpha: 0),
        ]).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: glowR));
      canvas.drawCircle(Offset(cx, cy), glowR, glowPaint);

      // Kern-Dot
      final dotPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = accent.withValues(alpha: 0.55);
      canvas.drawCircle(Offset(cx, cy), 2.5, dotPaint);
    }

    // Datenstrom-Partikel entlang einer Linie
    final streamPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = accent.withValues(alpha: 0.65);
    for (int i = 0; i < 6; i++) {
      final frac = (t + i / 6.0) % 1.0;
      final startIdx = i % _nodes.length;
      final endIdx = (i + 3) % _nodes.length;
      final sx = _nodes[startIdx].dx * size.width;
      final sy = _nodes[startIdx].dy * size.height;
      final ex = _nodes[endIdx].dx * size.width;
      final ey = _nodes[endIdx].dy * size.height;
      final px = sx + (ex - sx) * frac;
      final py = sy + (ey - sy) * frac;
      canvas.drawCircle(Offset(px, py), 2.0, streamPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _NetzwerkPainter old) => old.t != t;
}

/// Materie — tiefer Weltraum mit rotem Nebel und Sternfeld.
class _KosmosPainter extends CustomPainter {
  final double t;
  final Color accent;
  _KosmosPainter(this.t, this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    // Sternenfeld (statisch, seed-basiert)
    final starPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 80; i++) {
      final seed = i * 0.137;
      final x = ((seed * 137.7 + 0.5) % 1.0) * size.width;
      final y = ((seed * 97.3 + 0.3) % 1.0) * size.height;
      final brightness = 0.2 + ((i * 31) % 60) / 150.0;
      final twinkle = brightness + 0.15 * math.sin(t * math.pi * 2 + i);
      starPaint.color = Colors.white.withValues(alpha: twinkle.clamp(0.0, 0.9));
      canvas.drawCircle(Offset(x, y), 0.8 + (i % 3) * 0.4, starPaint);
    }

    // Roter Nebel-Glow (2 überlagerte Wolken)
    for (int w = 0; w < 2; w++) {
      final cx = size.width * (0.3 + w * 0.4);
      final cy = size.height * (0.4 + w * 0.15);
      final r = size.width * (0.35 + w * 0.10);
      final phase = (t + w * 0.4) % 1.0;
      final nebulaPaint = Paint()
        ..style = PaintingStyle.fill
        ..shader = RadialGradient(colors: [
          accent.withValues(alpha: 0.10 + 0.04 * math.sin(phase * math.pi * 2)),
          accent.withValues(alpha: 0.03),
          accent.withValues(alpha: 0),
        ]).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));
      canvas.drawCircle(Offset(cx, cy), r, nebulaPaint);
    }

    // Heller Kern (Zentralstern)
    final corePaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = RadialGradient(colors: [
        accent.withValues(alpha: 0.28),
        accent.withValues(alpha: 0),
      ]).createShader(Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.45),
          radius: size.width * 0.18));
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.45),
        size.width * 0.18, corePaint);
  }

  @override
  bool shouldRepaint(covariant _KosmosPainter old) => old.t != t;
}

/// Energie — rotierendes Mandala-Muster aus geometrischen Linien.
class _MandalaPainter extends CustomPainter {
  final double t;
  final Color accent;
  _MandalaPainter(this.t, this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final maxR = size.width * 0.45;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    // 3 rotierende Ringe mit je 12 Speichen
    for (int ring = 0; ring < 3; ring++) {
      final r = maxR * (0.35 + ring * 0.22);
      final rotation =
          t * math.pi * (ring.isEven ? 0.4 : -0.3) + ring * math.pi / 6;
      final alpha = 0.08 + ring * 0.03;
      paint.color = accent.withValues(alpha: alpha);

      // Kreisbogen
      canvas.drawCircle(Offset(cx, cy), r, paint);

      // Speichen
      for (int spoke = 0; spoke < 12; spoke++) {
        final angle = rotation + spoke * math.pi * 2 / 12;
        final innerR = r * 0.35;
        canvas.drawLine(
          Offset(cx + math.cos(angle) * innerR, cy + math.sin(angle) * innerR),
          Offset(cx + math.cos(angle) * r, cy + math.sin(angle) * r),
          paint,
        );
      }
    }

    // Leuchtender Kern
    final corePaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = RadialGradient(colors: [
        accent.withValues(alpha: 0.22 + 0.08 * math.sin(t * math.pi * 2)),
        accent.withValues(alpha: 0),
      ]).createShader(
          Rect.fromCircle(center: Offset(cx, cy), radius: maxR * 0.15));
    canvas.drawCircle(Offset(cx, cy), maxR * 0.15, corePaint);

    // Äußerer Glow-Ring
    final glowPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = RadialGradient(colors: [
        accent.withValues(alpha: 0),
        accent.withValues(alpha: 0.05),
        accent.withValues(alpha: 0),
      ], stops: const [
        0.6,
        0.8,
        1.0
      ]).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: maxR));
    canvas.drawCircle(Offset(cx, cy), maxR, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _MandalaPainter old) => old.t != t;
}

/// Energie — schwebende Licht-Kristall-Scherben mit Prisma-Effekt.
class _KristallPainter extends CustomPainter {
  final double t;
  final Color accent;
  _KristallPainter(this.t, this.accent);

  // 10 Kristall-Scherben mit festen Seed-Positionen.
  // dart2js stolpert über const List<Record> → final genutzt.
  static final List<(double, double, double)> _seeds =
      <(double, double, double)>[
    (0.15, 0.20, 0.0),
    (0.45, 0.12, 0.2),
    (0.78, 0.25, 0.4),
    (0.08, 0.55, 0.6),
    (0.35, 0.65, 0.8),
    (0.62, 0.50, 0.1),
    (0.88, 0.60, 0.3),
    (0.25, 0.82, 0.5),
    (0.58, 0.85, 0.7),
    (0.82, 0.88, 0.9),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;

    for (int i = 0; i < _seeds.length; i++) {
      final (sx, sy, phase0) = _seeds[i];
      final phase = (t * 0.7 + phase0) % 1.0;
      final floatY = math.sin(phase * math.pi * 2) * 12;
      final cx = sx * size.width;
      final cy = sy * size.height + floatY;
      final scale = 12.0 + (i % 3) * 8.0;
      final rotation = t * math.pi * (i.isEven ? 0.15 : -0.10) + i;

      // Kristall-Hexagon
      final path = Path();
      for (int v = 0; v < 6; v++) {
        final angle = rotation + v * math.pi / 3;
        final px = cx + math.cos(angle) * scale;
        final py = cy + math.sin(angle) * scale;
        if (v == 0) {
          path.moveTo(px, py);
        } else {
          path.lineTo(px, py);
        }
      }
      path.close();

      final alpha = 0.05 + 0.04 * math.sin(phase * math.pi * 2 + i);
      paint.color = accent.withValues(alpha: alpha);
      canvas.drawPath(path, paint);

      strokePaint.color = accent.withValues(alpha: alpha * 3.5);
      canvas.drawPath(path, strokePaint);

      // Innerer Glanz-Punkt
      final glowPaint = Paint()
        ..style = PaintingStyle.fill
        ..shader = RadialGradient(colors: [
          Colors.white.withValues(alpha: 0.30 * (1 - phase)),
          accent.withValues(alpha: 0),
        ]).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: scale));
      canvas.drawCircle(Offset(cx, cy), scale * 0.4, glowPaint);
    }

    // Sanfter Hintergrund-Glow in der Mitte
    final bgGlow = Paint()
      ..style = PaintingStyle.fill
      ..shader = RadialGradient(colors: [
        accent.withValues(alpha: 0.06),
        accent.withValues(alpha: 0),
      ]).createShader(Rect.fromCircle(
          center: Offset(size.width / 2, size.height / 2),
          radius: size.width * 0.55));
    canvas.drawCircle(
        Offset(size.width / 2, size.height / 2), size.width * 0.55, bgGlow);
  }

  @override
  bool shouldRepaint(covariant _KristallPainter old) => old.t != t;
}

/// Vorhang -- gold constellation map with mystic glyph traces.
/// Symbolises the hidden knowledge behind the veil.
class _VorhangPainter extends CustomPainter {
  final double t;
  final Color accent;
  _VorhangPainter(this.t, this.accent);

  static final List<Offset> _stars = [
    const Offset(0.08, 0.12),
    const Offset(0.22, 0.05),
    const Offset(0.40, 0.18),
    const Offset(0.60, 0.08),
    const Offset(0.78, 0.15),
    const Offset(0.92, 0.22),
    const Offset(0.15, 0.35),
    const Offset(0.35, 0.42),
    const Offset(0.55, 0.30),
    const Offset(0.75, 0.40),
    const Offset(0.88, 0.55),
    const Offset(0.05, 0.60),
    const Offset(0.25, 0.65),
    const Offset(0.48, 0.58),
    const Offset(0.68, 0.72),
    const Offset(0.85, 0.68),
    const Offset(0.12, 0.80),
    const Offset(0.35, 0.85),
    const Offset(0.58, 0.88),
    const Offset(0.80, 0.82),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    // Constellation lines between nearby stars
    for (int i = 0; i < _stars.length; i++) {
      for (int j = i + 1; j < _stars.length; j++) {
        final a = Offset(_stars[i].dx * size.width, _stars[i].dy * size.height);
        final b = Offset(_stars[j].dx * size.width, _stars[j].dy * size.height);
        final dist = (a - b).distance;
        if (dist < size.width * 0.28) {
          final fade = 1.0 - dist / (size.width * 0.28);
          linePaint.color = accent.withValues(alpha: 0.06 * fade);
          canvas.drawLine(a, b, linePaint);
        }
      }
    }

    // Twinkling star points
    final starPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < _stars.length; i++) {
      final phase = (t + i * 0.05) % 1.0;
      final twinkle = 0.3 + 0.5 * math.sin(phase * math.pi * 2);
      final sx = _stars[i].dx * size.width;
      final sy = _stars[i].dy * size.height;
      final r = 1.2 + (i % 3) * 0.6;

      // Glow
      starPaint.shader = RadialGradient(colors: [
        accent.withValues(alpha: twinkle * 0.6),
        accent.withValues(alpha: 0),
      ]).createShader(Rect.fromCircle(center: Offset(sx, sy), radius: r * 4));
      canvas.drawCircle(Offset(sx, sy), r * 4, starPaint);
      // Core
      starPaint.shader = null;
      starPaint.color = accent.withValues(alpha: twinkle * 0.85);
      canvas.drawCircle(Offset(sx, sy), r, starPaint);
    }

    // Drifting golden mote particles
    final motePaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 12; i++) {
      final seed = i * 0.137;
      final angle = (seed + t * 0.12) * math.pi * 2;
      final rx = 0.30 + ((i * 11) % 40) / 100;
      final ry = 0.25 + ((i * 7) % 40) / 100;
      final x = size.width * 0.5 + math.cos(angle) * size.width * rx;
      final y = size.height * 0.45 + math.sin(angle * 1.4) * size.height * ry;
      final alpha = 0.20 + 0.25 * math.sin(t * math.pi * 2 + i);
      motePaint.color = accent.withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, y), 1.2, motePaint);
    }

    // Central mystic glow
    final corePaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = RadialGradient(colors: [
        accent.withValues(alpha: 0.08 + 0.04 * math.sin(t * math.pi * 2)),
        accent.withValues(alpha: 0),
      ]).createShader(Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.45),
          radius: size.width * 0.40));
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.45),
        size.width * 0.40, corePaint);
  }

  @override
  bool shouldRepaint(covariant _VorhangPainter old) => old.t != t;
}

/// Ursprung -- bioluminescent forest/cosmos with cyan organic waves.
/// Symbolises the primal living planet and cosmic origins.
class _UrsprungPainter extends CustomPainter {
  final double t;
  final Color accent;
  _UrsprungPainter(this.t, this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    // Starfield background
    final starPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 60; i++) {
      final seed = i * 0.137;
      final x = ((seed * 113.7 + 0.5) % 1.0) * size.width;
      final y = ((seed * 97.3 + 0.3) % 1.0) * size.height;
      final twinkle = 0.15 + 0.20 * math.sin(t * math.pi * 2 + i * 0.7);
      starPaint.color = Colors.white.withValues(alpha: twinkle);
      canvas.drawCircle(Offset(x, y), 0.7 + (i % 2) * 0.5, starPaint);
    }

    // Organic bioluminescent waves from bottom
    for (int wave = 0; wave < 3; wave++) {
      final path = Path();
      final baseY = size.height * (0.65 + wave * 0.12);
      final amplitude = 20.0 + wave * 10.0;
      final freq = 0.006 + wave * 0.002;
      final phase = t * math.pi * 2 + wave * math.pi / 2;

      path.moveTo(0, baseY);
      for (double x = 0; x <= size.width; x += 4) {
        final y = baseY + math.sin(x * freq + phase) * amplitude;
        path.lineTo(x, y);
      }

      final wavePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 60.0 + wave * 20.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30)
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: 0.05 + wave * 0.015),
            accent.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromLTWH(0, baseY - 50, size.width, 100));
      canvas.drawPath(path, wavePaint);
    }

    // Floating bioluminescent orbs
    final orbPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 8; i++) {
      final seed = i * 0.137;
      final angle = (seed * 2.5 + t * 0.15) * math.pi;
      final rx = 0.20 + ((i * 9) % 50) / 100;
      final ry = 0.15 + ((i * 7) % 40) / 100;
      final x = size.width * 0.5 + math.cos(angle) * size.width * rx;
      final y = size.height * 0.6 + math.sin(angle * 0.8) * size.height * ry;
      final orbR = 30.0 + (i % 3) * 12.0;
      final alpha = 0.06 + 0.04 * math.sin(t * math.pi * 2 + i);
      orbPaint.shader = RadialGradient(colors: [
        accent.withValues(alpha: alpha),
        accent.withValues(alpha: 0),
      ]).createShader(Rect.fromCircle(center: Offset(x, y), radius: orbR));
      canvas.drawCircle(Offset(x, y), orbR, orbPaint);
    }

    // Cosmic core glow (planet from space)
    final corePaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = RadialGradient(colors: [
        accent.withValues(alpha: 0.10 + 0.05 * math.sin(t * math.pi * 2)),
        accent.withValues(alpha: 0.03),
        accent.withValues(alpha: 0),
      ], stops: const [
        0.0,
        0.5,
        1.0
      ]).createShader(Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.38),
          radius: size.width * 0.38));
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.38),
        size.width * 0.38, corePaint);
  }

  @override
  bool shouldRepaint(covariant _UrsprungPainter old) => old.t != t;
}
