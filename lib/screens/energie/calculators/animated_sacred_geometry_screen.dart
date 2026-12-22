// Animated sacred geometry: shapes draw themselves and can be turned.
// 3D mode: FreeCAD-exact solids rendered in Blender (tools/freecad,
// tools/blender) shown as drag-to-spin turntables, incl. the five
// platonic solids which only exist in 3D.

import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:math' as math;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../widgets/cinematic/wb_turntable.dart';
import '../../../widgets/ursprung/merkaba_herkunft.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../geometry_gaze.dart';
import '../../../widgets/restriction_gate.dart';

class AnimatedSacredGeometryScreen extends StatefulWidget {
  const AnimatedSacredGeometryScreen({super.key, this.eingebettet = false});

  /// Inside the tabs of "Heilige Geometrie": the buttons of the title bar
  /// stand in a row above the picture.
  final bool eingebettet;

  @override
  State<AnimatedSacredGeometryScreen> createState() =>
      _AnimatedSacredGeometryScreenState();
}

class _AnimatedSacredGeometryScreenState
    extends State<AnimatedSacredGeometryScreen> with TickerProviderStateMixin {
  static const _bg = Color(0xFF070608);
  static const _accent = Color(0xFF9E38FF);

  late AnimationController _draw;
  late AnimationController _rotate;

  _Pattern _current = _Pattern.flowerOfLife;
  bool _autoRotate = false;
  double _userRotation = 0;
  bool _show3D = true;
  final GlobalKey _picture = GlobalKey();

  bool get _in3D => _current.atlas != null && (_show3D || !_current.has2D);

  @override
  void initState() {
    super.initState();
    _draw = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..forward();
    _rotate = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    );
  }

  @override
  void dispose() {
    _draw.dispose();
    _rotate.dispose();
    super.dispose();
  }

  void _select(_Pattern p) {
    setState(() => _current = p);
    _draw
      ..reset()
      ..forward();
  }

  void _gaze() => openShapeGaze(
        context,
        shape: _current.shape,
        title: _current.title,
        source: 'Animierte Geometrie',
        picture: _in3D
            ? _turntable(250)
            : CustomPaint(
                size: const Size.square(260),
                painter: _GeometryPainter(
                  pattern: _current,
                  progress: 1,
                  rotation: 0,
                  color: _accent,
                ),
              ),
      );

  Widget _turntable(double size) => WBTurntable(
        key: ValueKey(_current.atlas),
        atlas: _current.atlas!,
        frames: 36,
        columns: 6,
        size: size,
        secondsPerTurn: 28,
        semanticLabel: '3D-Modell ${_current.title}',
        placeholder: const Center(
          child: CircularProgressIndicator(color: _accent),
        ),
      );

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg,
      appBar: widget.eingebettet
          ? null
          : AppBar(
              flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
              backgroundColor: _accent,
              title: const Text('Heilige Geometrie'),
              actions: _actions(),
            ),
      body: Column(
        children: [
          if (widget.eingebettet)
            Align(
              alignment: Alignment.centerRight,
              child: IconTheme(
                data: const IconThemeData(color: Colors.white70),
                child:
                    Row(mainAxisSize: MainAxisSize.min, children: _actions()),
              ),
            ),
          Expanded(child: _body(context)),
        ],
      ),
    );
  }

  List<Widget> _actions() => [
          if (_current.atlas != null && _current.has2D)
            IconButton(
              icon: Icon(_in3D ? Icons.gesture : Icons.view_in_ar),
              tooltip: _in3D ? '2D-Zeichnung zeigen' : '3D-Ansicht zeigen',
              onPressed: () => setState(() => _show3D = !_show3D),
            ),
          if (!_in3D) ...[
            IconButton(
              icon: Icon(_autoRotate ? Icons.pause : Icons.rotate_right),
              tooltip: _autoRotate ? 'Rotation stoppen' : 'Auto-Rotation',
              onPressed: () {
                setState(() => _autoRotate = !_autoRotate);
                if (_autoRotate) {
                  _rotate.repeat();
                } else {
                  _rotate.stop();
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Neu zeichnen',
              onPressed: () => _draw
                ..reset()
                ..forward(),
            ),
          ],
        ];

  Widget _body(BuildContext context) {
    return Column(
        children: [
          Expanded(
            flex: 3,
            child: RepaintBoundary(
              key: _picture,
              child: ColoredBox(
                color: _bg,
                child: _in3D
                    ? LayoutBuilder(
                        builder: (_, c) => Center(
                          child: _turntable(
                              math.min(c.maxWidth, c.maxHeight) * 0.94),
                        ),
                      )
                    : GestureDetector(
                        onPanUpdate: (d) {
                          setState(() => _userRotation += d.delta.dx / 100);
                        },
                        child: AnimatedBuilder(
                          animation: Listenable.merge([_draw, _rotate]),
                          builder: (_, __) {
                            return WBBoard.slate(
                                child: CustomPaint(
                              size: Size.infinite,
                              painter: _GeometryPainter(
                                pattern: _current,
                                progress: _draw.value,
                                rotation: _userRotation +
                                    (_autoRotate
                                        ? _rotate.value * 2 * math.pi
                                        : 0),
                                color: _accent,
                              ),
                            ));
                          },
                        ),
                      ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            decoration: const BoxDecoration(
              color: Color(0xFF1C1720),
              border: Border(top: BorderSide(color: _accent, width: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_current.title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(_current.meaning,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 14, height: 1.4),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis),
                if (_current == _Pattern.merkaba)
                  TextButton(
                    style: TextButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        padding: EdgeInsets.zero),
                    onPressed: _merkabaHerkunft,
                    child: const Text('Woher der Name Merkaba kommt'),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: _gaze,
                        child: const Text('2 Minuten schauen und atmen'),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Bild speichern oder teilen',
                      icon: const Icon(Icons.share_rounded,
                          color: Colors.white70),
                      onPressed: () =>
                          shareShape(context, _picture, _current.title),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            height: 62 + MediaQuery.textScalerOf(context).scale(26),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _Pattern.values.length,
              itemBuilder: (_, i) {
                final p = _Pattern.values[i];
                final selected = p == _current;
                return GestureDetector(
                  onTap: () => _select(p),
                  child: Container(
                    width: 92,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: selected
                          ? _accent.withValues(alpha: 0.3)
                          : const Color(0xFF1E1922),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color:
                            selected ? _accent : _accent.withValues(alpha: 0.2),
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        WBEmojiIcon(p.emoji, size: 22),
                        const SizedBox(height: 4),
                        Text(p.shortLabel,
                            style: TextStyle(
                              color: selected ? Colors.white : Colors.white70,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
    );
  }

  void _merkabaHerkunft() => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => WBSubPage(
            world: WBWorld.energie,
            title: 'Merkaba',
            children: const [MerkabaHerkunft()],
          ),
        ),
      );
}

enum _Pattern {
  flowerOfLife,
  vesicaPiscis,
  metatronCube,
  sriYantra,
  merkaba,
  torus,
  goldenSpiral,
  hexagram,
  tetrahedron,
  hexahedron,
  octahedron,
  icosahedron,
  dodecahedron;

  /// Pre-rendered 3D turntable, if any.
  String? get atlas {
    final n = switch (this) {
      _Pattern.flowerOfLife => 'flower_of_life',
      _Pattern.metatronCube => 'metatron',
      _Pattern.merkaba => 'merkaba',
      _Pattern.torus => 'torus',
      _Pattern.tetrahedron => 'tetrahedron',
      _Pattern.hexahedron => 'cube',
      _Pattern.octahedron => 'octahedron',
      _Pattern.icosahedron => 'icosahedron',
      _Pattern.dodecahedron => 'dodecahedron',
      _ => null,
    };
    return n == null ? null : 'assets/models/turntables/sacred_$n.webp';
  }

  /// Key of the closing words.
  String get shape => switch (this) {
        _Pattern.flowerOfLife => 'flower',
        _Pattern.vesicaPiscis => 'vesica',
        _Pattern.metatronCube => 'metatron',
        _Pattern.sriYantra => 'sri',
        _Pattern.goldenSpiral => 'spiral',
        _Pattern.hexahedron => 'cube',
        _ => name,
      };

  /// Platonic solids exist only as 3D models.
  bool get has2D => index < _Pattern.tetrahedron.index;

  String get title => switch (this) {
        _Pattern.flowerOfLife => 'Blume des Lebens',
        _Pattern.vesicaPiscis => 'Vesica Piscis',
        _Pattern.metatronCube => 'Metatrons Würfel',
        _Pattern.sriYantra => 'Sri Yantra',
        _Pattern.merkaba => 'Merkaba',
        _Pattern.torus => 'Torus',
        _Pattern.goldenSpiral => 'Goldene Spirale',
        _Pattern.hexagram => 'Davidstern',
        _Pattern.tetrahedron => 'Tetraeder',
        _Pattern.hexahedron => 'Hexaeder (Würfel)',
        _Pattern.octahedron => 'Oktaeder',
        _Pattern.icosahedron => 'Ikosaeder',
        _Pattern.dodecahedron => 'Dodekaeder',
      };

  String get meaning => switch (this) {
        _Pattern.flowerOfLife =>
          '19 verschränkte Kreise · enthält alle Platonischen Körper. Symbol der Schöpfung.',
        _Pattern.vesicaPiscis =>
          'Zwei sich überlappende Kreise · die Mandorla, das Tor zwischen Welten.',
        _Pattern.metatronCube =>
          '13 Kreise aus der Blume des Lebens · alle 5 Platonischen Körper enthalten.',
        _Pattern.sriYantra =>
          '9 verschränkte Dreiecke · Tantra-Diagramm der Schöpfung.',
        _Pattern.merkaba =>
          'Zwei verschränkte Tetraeder · Lichtkörper-Fahrzeug.',
        _Pattern.torus =>
          'Selbst-zirkulierende Energie · Magnetfeld, Herzfeld, Apfelform.',
        _Pattern.goldenSpiral =>
          'Fibonacci-Spirale nach Phi (1.618) · universelles Wachstumsprinzip.',
        _Pattern.hexagram =>
          'Zwei ineinander verflochtene Dreiecke · Vereinigung Himmel/Erde, männlich/weiblich.',
        _Pattern.tetrahedron =>
          'Element Feuer · 4 gleichseitige Dreiecke. Wille, Wandlung, Aufstieg.',
        _Pattern.hexahedron =>
          'Element Erde · 6 Quadrate. Stabilität, Erdung, Manifestation.',
        _Pattern.octahedron =>
          'Element Luft · 8 Dreiecke. Gleichgewicht, Herz, Integration.',
        _Pattern.icosahedron =>
          'Element Wasser · 20 Dreiecke. Fluss, Gefühl, Wandel.',
        _Pattern.dodecahedron =>
          'Element Äther · 12 Fünfecke. Kosmos, Bewusstsein, Einheit.',
      };

  String get emoji => switch (this) {
        _Pattern.flowerOfLife => '🌸',
        _Pattern.vesicaPiscis => '👁️',
        _Pattern.metatronCube => '🕯️',
        _Pattern.sriYantra => '🔯',
        _Pattern.merkaba => '🔺',
        _Pattern.torus => '♾️',
        _Pattern.goldenSpiral => '🌀',
        _Pattern.hexagram => '✡️',
        _Pattern.tetrahedron => '🔥',
        _Pattern.hexahedron => '🌍',
        _Pattern.octahedron => '💨',
        _Pattern.icosahedron => '💧',
        _Pattern.dodecahedron => '✨',
      };

  String get shortLabel => switch (this) {
        _Pattern.flowerOfLife => 'Blume',
        _Pattern.vesicaPiscis => 'Vesica',
        _Pattern.metatronCube => 'Metatron',
        _Pattern.sriYantra => 'Sri Yantra',
        _Pattern.merkaba => 'Merkaba',
        _Pattern.torus => 'Torus',
        _Pattern.goldenSpiral => 'Spirale',
        _Pattern.hexagram => 'Hexagram',
        _Pattern.tetrahedron => 'Tetraeder',
        _Pattern.hexahedron => 'Würfel',
        _Pattern.octahedron => 'Oktaeder',
        _Pattern.icosahedron => 'Ikosaeder',
        _Pattern.dodecahedron => 'Dodekaeder',
      };
}

class _GeometryPainter extends CustomPainter {
  final _Pattern pattern;
  final double progress;
  final double rotation;
  final Color color;

  _GeometryPainter({
    required this.pattern,
    required this.progress,
    required this.rotation,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 3.2;
    final wire = Path();
    switch (pattern) {
      case _Pattern.tetrahedron:
      case _Pattern.hexahedron:
      case _Pattern.octahedron:
      case _Pattern.icosahedron:
      case _Pattern.dodecahedron:
        break; // 3D-only, rendered by WBTurntable
      case _Pattern.flowerOfLife:
        _drawFlowerOfLife(wire, center, radius / 2);
        break;
      case _Pattern.vesicaPiscis:
        _drawVesicaPiscis(wire, center, radius);
        break;
      case _Pattern.metatronCube:
        _drawMetatronCube(wire, center, radius);
        break;
      case _Pattern.sriYantra:
        _drawSriYantra(wire, center, radius);
        break;
      case _Pattern.merkaba:
        _drawMerkaba(wire, center, radius);
        break;
      case _Pattern.torus:
        _drawTorus(wire, center, radius);
        break;
      case _Pattern.goldenSpiral:
        _drawGoldenSpiral(wire, center, radius);
        break;
      case _Pattern.hexagram:
        _drawHexagram(wire, center, radius);
        break;
    }
    // The path turns, not the canvas: the light stays where it is.
    craftRod(
      canvas,
      wire
          .shift(-center)
          .transform(Matrix4.rotationZ(rotation).storage)
          .shift(center),
      pattern == _Pattern.metatronCube || pattern == _Pattern.torus ? 2 : 3.5,
    );
  }

  void _drawArcPart(Path wire, Offset c, double r, double startAngle,
      double sweepAngle, double prog) {
    final actualSweep = sweepAngle * prog.clamp(0.0, 1.0);
    if (actualSweep <= 0) return;
    final rect = Rect.fromCircle(center: c, radius: r);
    wire.addArc(rect, startAngle, actualSweep);
  }

  void _drawCircle(Path wire, Offset c, double r, double prog) {
    _drawArcPart(wire, c, r, -math.pi / 2, 2 * math.pi, prog);
  }

  void _drawFlowerOfLife(Path wire, Offset c, double r) {
    // 19 circles: centre, first ring of 6, outer ring of 12.
    final circles = <Offset>[
      c,
      for (var i = 0; i < 6; i++) c + Offset.fromDirection(i * math.pi / 3, r),
      for (var i = 0; i < 12; i++)
        c +
            Offset.fromDirection(
                i * math.pi / 6, i.isEven ? 2 * r : r * math.sqrt(3)),
    ];
    final perCircleProgress = 1.0 / circles.length;
    for (var i = 0; i < circles.length; i++) {
      final localProg = ((progress - i * perCircleProgress) / perCircleProgress)
          .clamp(0.0, 1.0);
      _drawCircle(wire, circles[i], r, localProg);
    }
  }

  void _drawVesicaPiscis(Path wire, Offset c, double r) {
    final left = Offset(c.dx - r / 2, c.dy);
    final right = Offset(c.dx + r / 2, c.dy);
    _drawCircle(wire, left, r, math.min(1.0, progress * 2));
    _drawCircle(
        wire, right, r, math.max(0, math.min(1.0, (progress - 0.5) * 2)));
  }

  void _drawMetatronCube(Path wire, Offset c, double r) {
    final points = <Offset>[];
    points.add(c);
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      points.add(
          Offset(c.dx + r * 0.6 * math.cos(a), c.dy + r * 0.6 * math.sin(a)));
    }
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3 - math.pi / 6;
      points.add(Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a)));
    }
    // Verbindungslinien
    final lines = <(int, int)>[];
    for (var i = 0; i < points.length; i++) {
      for (var j = i + 1; j < points.length; j++) {
        lines.add((i, j));
      }
    }
    final perLine = 1.0 / lines.length;
    for (var i = 0; i < lines.length; i++) {
      final lp = ((progress - i * perLine) / perLine).clamp(0.0, 1.0);
      if (lp <= 0) continue;
      final from = points[lines[i].$1];
      final to = points[lines[i].$2];
      final endX = from.dx + (to.dx - from.dx) * lp;
      final endY = from.dy + (to.dy - from.dy) * lp;
      wire
        ..moveTo(from.dx, from.dy)
        ..lineTo(endX, endY);
    }
  }

  void _drawSriYantra(Path wire, Offset c, double r) {
    // Vereinfacht: 4 Aufwärts + 5 Abwärts-Dreiecke um zentralen Punkt.
    const triangles = 9;
    const perTri = 1.0 / triangles;
    for (var i = 0; i < triangles; i++) {
      final tp = ((progress - i * perTri) / perTri).clamp(0.0, 1.0);
      if (tp <= 0) continue;
      final scale = 1.0 - i * 0.08;
      final up = i.isEven;
      final path = Path();
      final size = r * scale;
      if (up) {
        path.moveTo(c.dx, c.dy - size);
        path.lineTo(c.dx - size * math.sqrt(3) / 2, c.dy + size / 2);
        path.lineTo(c.dx + size * math.sqrt(3) / 2, c.dy + size / 2);
        path.close();
      } else {
        path.moveTo(c.dx, c.dy + size);
        path.lineTo(c.dx - size * math.sqrt(3) / 2, c.dy - size / 2);
        path.lineTo(c.dx + size * math.sqrt(3) / 2, c.dy - size / 2);
        path.close();
      }
      final metrics = path.computeMetrics();
      for (final m in metrics) {
        final extract = m.extractPath(0, m.length * tp);
        wire.addPath(extract, Offset.zero);
      }
    }
  }

  void _drawMerkaba(Path wire, Offset c, double r) {
    // 2 verschränkte Dreiecke
    final ups = ['up', 'down'];
    for (var i = 0; i < 2; i++) {
      final tp = ((progress - i * 0.5) / 0.5).clamp(0.0, 1.0);
      if (tp <= 0) continue;
      final up = ups[i] == 'up';
      final path = Path();
      if (up) {
        path.moveTo(c.dx, c.dy - r);
        path.lineTo(c.dx - r * math.sqrt(3) / 2, c.dy + r / 2);
        path.lineTo(c.dx + r * math.sqrt(3) / 2, c.dy + r / 2);
        path.close();
      } else {
        path.moveTo(c.dx, c.dy + r);
        path.lineTo(c.dx - r * math.sqrt(3) / 2, c.dy - r / 2);
        path.lineTo(c.dx + r * math.sqrt(3) / 2, c.dy - r / 2);
        path.close();
      }
      final metrics = path.computeMetrics();
      for (final m in metrics) {
        final extract = m.extractPath(0, m.length * tp);
        wire.addPath(extract, Offset.zero);
      }
    }
  }

  void _drawTorus(Path wire, Offset c, double r) {
    // Mehrere konzentrische Ellipsen aus verschiedenen Winkeln
    const ringCount = 16;
    const perRing = 1.0 / ringCount;
    for (var i = 0; i < ringCount; i++) {
      final rp = ((progress - i * perRing) / perRing).clamp(0.0, 1.0);
      if (rp <= 0) continue;
      final rect =
          Rect.fromCenter(center: Offset.zero, width: r * 2, height: r * 0.6);
      wire.addPath(
        (Path()..addArc(rect, 0, 2 * math.pi * rp))
            .transform(Matrix4.rotationZ(i * math.pi / ringCount).storage),
        c,
      );
    }
  }

  void _drawGoldenSpiral(Path wire, Offset c, double r) {
    final phi = (1 + math.sqrt(5)) / 2;
    final path = Path();
    const maxT = 4 * math.pi;
    final t = maxT * progress;
    final scale = r / 30;
    path.moveTo(c.dx, c.dy);
    for (double i = 0; i <= t; i += 0.05) {
      final rr = scale * math.pow(phi, i / (math.pi / 2));
      final x = c.dx + rr * math.cos(i);
      final y = c.dy + rr * math.sin(i);
      path.lineTo(x, y);
    }
    wire.addPath(path, Offset.zero);
  }

  void _drawHexagram(Path wire, Offset c, double r) {
    const triangles = 2;
    for (var i = 0; i < triangles; i++) {
      final tp = ((progress - i * 0.5) / 0.5).clamp(0.0, 1.0);
      if (tp <= 0) continue;
      final up = i == 0;
      final path = Path();
      if (up) {
        path.moveTo(c.dx, c.dy - r);
        path.lineTo(c.dx - r * math.sqrt(3) / 2, c.dy + r / 2);
        path.lineTo(c.dx + r * math.sqrt(3) / 2, c.dy + r / 2);
        path.close();
      } else {
        path.moveTo(c.dx, c.dy + r);
        path.lineTo(c.dx - r * math.sqrt(3) / 2, c.dy - r / 2);
        path.lineTo(c.dx + r * math.sqrt(3) / 2, c.dy - r / 2);
        path.close();
      }
      final metrics = path.computeMetrics();
      for (final m in metrics) {
        final extract = m.extractPath(0, m.length * tp);
        wire.addPath(extract, Offset.zero);
      }
    }
  }

  @override
  bool shouldRepaint(_GeometryPainter old) =>
      old.progress != progress ||
      old.rotation != rotation ||
      old.pattern != pattern;
}
