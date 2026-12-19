// Shared drawing board of a live room. Lines are kept as points from 0 to 1,
// so every phone draws the same picture at its own size. Who may speak may
// draw; the leader can clear the board.
library;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../config/wb_design.dart';
import '../../services/live_stage.dart';
import '../../services/live_stage_service.dart';

class LiveWhiteboard extends StatefulWidget {
  const LiveWhiteboard({super.key, required this.stage, required this.world});
  final LiveStageService stage;
  final String world;

  @override
  State<LiveWhiteboard> createState() => _LiveWhiteboardState();
}

class _LiveWhiteboardState extends State<LiveWhiteboard> {
  /// Index into [boardColors].
  int _color = 0;
  double _width = 4;
  final List<double> _current = [];
  Size _size = Size.zero;

  void _add(Offset p) {
    if (_size.isEmpty) return;
    _current
      ..add((p.dx / _size.width).clamp(0.0, 1.0).toDouble())
      ..add((p.dy / _size.height).clamp(0.0, 1.0).toDouble());
    setState(() {});
  }

  void _finish() {
    if (_current.length >= 4) {
      final msg = widget.stage.addStroke(List.of(_current), _color, _width);
      if (msg != null) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
        );
      }
    }
    setState(_current.clear);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.stage,
        builder: (context, _) {
          final stage = widget.stage;
          final accent = WbDesign.accent(widget.world);
          final mayDraw = stage.mayDraw;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: Row(
                  children: [
                    for (var c = 0; c < boardColors.length; c++)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Semantics(
                          button: true,
                          selected: c == _color,
                          label: 'Farbe',
                          child: InkResponse(
                            onTap: () => setState(() => _color = c),
                            radius: 24,
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: Color(boardColors[c]),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: c == _color
                                      ? Colors.white
                                      : Colors.white24,
                                  width: c == _color ? 3 : 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    const Spacer(),
                    IconButton(
                      tooltip: _width > 4 ? 'Dünner Stift' : 'Dicker Stift',
                      onPressed: () =>
                          setState(() => _width = _width > 4 ? 4 : 9),
                      icon: Icon(Icons.gesture,
                          color: _width > 4 ? accent : Colors.white70),
                    ),
                    IconButton(
                      tooltip: 'Letzte eigene Linie zurück',
                      onPressed: stage.undoStroke,
                      icon:
                          const Icon(Icons.undo_rounded, color: Colors.white70),
                    ),
                    if (stage.isLeader)
                      IconButton(
                        tooltip: 'Tafel für alle leeren',
                        onPressed: () {
                          final m = stage.clearBoard();
                          if (m != null) {
                            ScaffoldMessenger.maybeOf(context)
                                ?.showSnackBar(SnackBar(content: Text(m)));
                          }
                        },
                        icon: const Icon(Icons.delete_sweep_rounded,
                            color: Colors.white70),
                      ),
                  ],
                ),
              ),
              if (!mayDraw)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'Zeichnen dürfen gerade die Leute auf der Bühne. Du siehst mit.',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 13),
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LayoutBuilder(builder: (context, box) {
                      _size = Size(box.maxWidth, box.maxHeight);
                      return Semantics(
                        label: 'Gemeinsame Tafel mit '
                            '${stage.strokes.length} Linien',
                        child: GestureDetector(
                          onPanStart: mayDraw
                              ? (d) {
                                  _current.clear();
                                  _add(d.localPosition);
                                }
                              : null,
                          onPanUpdate:
                              mayDraw ? (d) => _add(d.localPosition) : null,
                          onPanEnd: mayDraw ? (_) => _finish() : null,
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: BoardPainter(
                              stage.strokes,
                              current: _current,
                              color: _color,
                              width: _width,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ],
          );
        },
      );
}

/// Paints a slate board: dark, slightly lit in the middle, chalk lines.
class BoardPainter extends CustomPainter {
  BoardPainter(this.strokes,
      {this.current = const [], this.color = 0, this.width = 4});

  final List<BoardStroke> strokes;
  final List<double> current;

  /// Index into [boardColors].
  final int color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.2),
          radius: 1.1,
          colors: [Color(0xFF26302C), Color(0xFF151B19)],
        ).createShader(rect),
    );
    for (final s in strokes) {
      _line(canvas, size, s.points, s.color, s.width);
    }
    if (current.length >= 4) _line(canvas, size, current, color, width);
  }

  void _line(Canvas canvas, Size size, List<double> pts, int c, double w) {
    final col = Color(boardColors[c.clamp(0, boardColors.length - 1)]);
    final path = Path()..moveTo(pts[0] * size.width, pts[1] * size.height);
    for (var i = 2; i + 1 < pts.length; i += 2) {
      path.lineTo(pts[i] * size.width, pts[i + 1] * size.height);
    }
    // Soft chalk glow under a crisp line.
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = w * 1.8
          ..color = col.withValues(alpha: 0.18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = w
          ..color = col.withValues(alpha: 0.92));
  }

  @override
  bool shouldRepaint(covariant BoardPainter old) => true;
}
