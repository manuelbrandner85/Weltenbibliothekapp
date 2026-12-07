/// 🧭 MEDIEN-KOMPASS — Quellen auf 2D-Achse positioniert.
///
/// X-Achse: politisch links (-1) ↔ rechts (+1)
/// Y-Achse: alternativ (-1) ↔ Establishment (+1)
/// Hervorgehoben = Medium kommt im Nachrichten-Abruf zum Thema vor
library;

import 'package:flutter/foundation.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import '../models/thread.dart';
import '../widgets/kb_design.dart';

class MediaCompassCard extends StatelessWidget {
  final List<MediaCompassPoint> points;
  final bool loading;

  /// Quellennamen aus dem Nachrichten-Abruf zum Thema.
  final Set<String> mentioned;

  const MediaCompassCard({
    super.key,
    required this.points,
    this.mentioned = const {},
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(tint: KbDesign.lensOfficial),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.explore, color: KbDesign.lensOfficial, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Medien-Kompass',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Wo stehen die Quellen?',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.45),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 14),
          if (!loading)
            KbDesign.estimateBanner(
              'Grobe redaktionelle Einordnung, keine Messung. Golden sind '
              'Medien, die gerade über dieses Thema berichten.',
            ),
          if (loading)
            _buildLoading()
          else
            AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: _CompassPainter(points: points, mentioned: mentioned),
              ),
            ),
          const SizedBox(height: 8),
          // Legende
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _legend('← Links', Colors.white60),
              _legend('Rechts →', Colors.white60),
              _legend('↑ Establishment', Colors.white60),
              _legend('Alternativ ↓', Colors.white60),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legend(String text, Color color) => Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          letterSpacing: 0,
        ),
      );

  Widget _buildLoading() => SizedBox(
        height: 200,
        child: Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: KbDesign.lensOfficial,
            ),
          ),
        ),
      );
}

class _CompassPainter extends CustomPainter {
  final List<MediaCompassPoint> points;
  final Set<String> mentioned;
  _CompassPainter({required this.points, required this.mentioned});

  bool _isMentioned(String name) =>
      mentioned.any((m) => m.startsWith(name) || name.startsWith(m));

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    const pad = 16.0;
    final maxR = (size.width / 2) - pad;

    // Grid background
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;
    // Konzentrische Ringe
    for (var i = 1; i <= 3; i++) {
      canvas.drawCircle(Offset(cx, cy), maxR * (i / 3), gridPaint);
    }
    // Achsen
    final axisPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(pad, cy), Offset(size.width - pad, cy), axisPaint);
    canvas.drawLine(Offset(cx, pad), Offset(cx, size.height - pad), axisPaint);

    // Quadranten-Tint
    final quadrants = [
      (
        Rect.fromLTWH(pad, pad, cx - pad, cy - pad),
        const Color(0xFF42A5F5)
      ), // links-establishment (blau)
      (
        Rect.fromLTWH(cx, pad, cx - pad, cy - pad),
        const Color(0xFF66BB6A)
      ), // rechts-establishment (grün)
      (
        Rect.fromLTWH(pad, cy, cx - pad, cy - pad),
        const Color(0xFFFF6E40)
      ), // links-alternativ (orange)
      (
        Rect.fromLTWH(cx, cy, cx - pad, cy - pad),
        const Color(0xFFAB47BC)
      ), // rechts-alternativ (purple)
    ];
    for (final (rect, color) in quadrants) {
      canvas.drawRect(
        rect,
        Paint()..color = color.withValues(alpha: 0.04),
      );
    }

    // Punkte zeichnen
    for (final p in points) {
      final px = cx + (p.xAxis * maxR);
      final py = cy - (p.yAxis * maxR);
      final active = _isMentioned(p.name);
      final radius = active ? 10.0 : 7.0;
      final color = active ? KbDesign.credGold : KbDesign.credSilver;

      // Glow
      canvas.drawCircle(
        Offset(px, py),
        radius + 4,
        Paint()..color = color.withValues(alpha: 0.25),
      );
      canvas.drawCircle(
        Offset(px, py),
        radius,
        Paint()..color = color.withValues(alpha: 0.95),
      );
      canvas.drawCircle(
        Offset(px, py),
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Colors.white.withValues(alpha: 0.7),
      );

      // Label
      final tp = TextPainter(
        text: TextSpan(
          text: p.name,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.85),
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final tx = (px + radius + 2).clamp(0.0, size.width - tp.width - 2);
      final ty = (py - tp.height / 2).clamp(0.0, size.height - tp.height);
      tp.paint(canvas, Offset(tx, ty));
    }
  }

  @override
  bool shouldRepaint(covariant _CompassPainter old) =>
      old.points != points || !setEquals(old.mentioned, mentioned);
}
