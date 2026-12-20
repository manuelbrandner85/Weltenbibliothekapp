// A calm, photo based network view.
//
// The layout is computed once per data set (seeded, so the same data always
// gives the same picture) and then stays still. Nothing moves on rebuilds,
// taps or filter changes that keep the same nodes. The whole graph is placed
// inside its own canvas with padding, so no node is ever cut off.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../utils/wb_network_image.dart';
import '../wb/wb_craft.dart';

/// One node of a [WBPhotoNetwork].
class WBNetNode {
  const WBNetNode({
    required this.id,
    required this.label,
    required this.color,
    required this.fallbackPhoto,
    this.imageUrl,
    this.weight = 0.5,
  });

  final String id;
  final String label;
  final Color color;

  /// Bundled photo shown when [imageUrl] is missing or fails.
  final String fallbackPhoto;
  final String? imageUrl;

  /// 0..1, bigger nodes for more important entries.
  final double weight;
}

/// One connection of a [WBPhotoNetwork].
class WBNetEdge {
  const WBNetEdge(this.from, this.to, {this.label = ''});
  final String from;
  final String to;
  final String label;
}

/// Places nodes with a deterministic force layout. Pure function, tested.
Map<String, Offset> wbNetworkLayout(
  List<String> ids,
  List<WBNetEdge> edges, {
  required double width,
  required double height,
  double padding = 90,
}) {
  final n = ids.length;
  if (n == 0) return {};
  final index = {for (var i = 0; i < n; i++) ids[i]: i};
  // Seed from the data, so the same network always looks the same.
  var seed = n * 31;
  for (final id in ids) {
    seed = (seed * 17 + id.hashCode) & 0x7fffffff;
  }
  final rnd = math.Random(seed);
  final w = width - 2 * padding;
  final h = height - 2 * padding;
  final pos = List.generate(
      n, (_) => Offset(rnd.nextDouble() * w, rnd.nextDouble() * h));
  if (n == 1) return {ids.first: Offset(width / 2, height / 2)};

  final links = <List<int>>[];
  for (final e in edges) {
    final a = index[e.from];
    final b = index[e.to];
    if (a != null && b != null && a != b) links.add([a, b]);
  }
  final k = math.sqrt(w * h / n);
  var temp = math.max(w, h) / 8;
  final iterations = n > 150 ? 160 : 300;
  for (var it = 0; it < iterations; it++) {
    final disp = List<Offset>.filled(n, Offset.zero);
    for (var i = 0; i < n; i++) {
      for (var j = i + 1; j < n; j++) {
        var d = pos[i] - pos[j];
        var dist = d.distance;
        if (dist < 0.01) {
          d = Offset(rnd.nextDouble() - 0.5, rnd.nextDouble() - 0.5);
          dist = d.distance;
        }
        final f = (k * k / dist) / dist;
        disp[i] += d * f;
        disp[j] -= d * f;
      }
    }
    for (final l in links) {
      final d = pos[l[0]] - pos[l[1]];
      final dist = math.max(d.distance, 0.01);
      final f = (dist * dist / k) / dist;
      disp[l[0]] -= d * f;
      disp[l[1]] += d * f;
    }
    final center = Offset(w / 2, h / 2);
    for (var i = 0; i < n; i++) {
      // Light pull to the middle keeps loose nodes from drifting away.
      disp[i] += (center - pos[i]) * 0.02;
      final len = disp[i].distance;
      if (len > 0) {
        pos[i] += disp[i] / len * math.min(len, temp);
      }
    }
    temp *= 0.985;
  }
  // Stretch to fill the canvas, then add the padding.
  var minX = double.infinity, minY = double.infinity;
  var maxX = -double.infinity, maxY = -double.infinity;
  for (final p in pos) {
    minX = math.min(minX, p.dx);
    minY = math.min(minY, p.dy);
    maxX = math.max(maxX, p.dx);
    maxY = math.max(maxY, p.dy);
  }
  final sx = maxX - minX < 1 ? 1.0 : w / (maxX - minX);
  final sy = maxY - minY < 1 ? 1.0 : h / (maxY - minY);
  for (var i = 0; i < n; i++) {
    pos[i] = Offset((pos[i].dx - minX) * sx, (pos[i].dy - minY) * sy);
  }
  _spread(pos, w, h);
  return {
    for (var i = 0; i < n; i++) ids[i]: pos[i].translate(padding, padding),
  };
}

/// Canvas for [n] nodes: small enough that names stay readable on a phone,
/// big enough that every node keeps its distance.
Size wbNetworkCanvas(int n) {
  final side = math.max(480.0, 190 + math.sqrt(n) * 150);
  return Size(side, side * 1.25);
}

/// Room one node needs with its name, see [_WBPhotoNetworkState._placed].
const wbNetNodeRoom = Size(138, 122);

/// Pushes nodes apart until no name lies on another one. Small separate
/// groups would otherwise end up as a pile.
void _spread(List<Offset> pos, double w, double h) {
  for (var round = 0; round < 600; round++) {
    var moved = false;
    for (var i = 0; i < pos.length; i++) {
      for (var j = i + 1; j < pos.length; j++) {
        final d = pos[j] - pos[i];
        final ox = wbNetNodeRoom.width - d.dx.abs();
        final oy = wbNetNodeRoom.height - d.dy.abs();
        if (ox <= 0.5 || oy <= 0.5) continue;
        moved = true;
        // Now and then the longer way: nodes at the rim get unstuck.
        final other = round > 40 && (round + i + j) % 4 == 0;
        final push = (ox < oy) != other
            ? Offset((d.dx < 0 ? -ox : ox) / 2, 0)
            : Offset(0, (d.dy < 0 ? -oy : oy) / 2);
        pos[i] -= push;
        pos[j] += push;
        for (final k in [i, j]) {
          pos[k] = Offset(pos[k].dx.clamp(0.0, w), pos[k].dy.clamp(0.0, h));
        }
      }
    }
    if (!moved) return;
  }
}

/// Shows a network as photo nodes on a dark photographic desk.
class WBPhotoNetwork extends StatefulWidget {
  const WBPhotoNetwork({
    super.key,
    required this.nodes,
    required this.edges,
    required this.onTap,
    this.background = 'assets/images/tools/materie_schreibtisch.webp',
    this.selectedId,
    this.minFit = 0.2,
  });

  final List<WBNetNode> nodes;
  final List<WBNetEdge> edges;
  final void Function(String id) onTap;
  final String background;
  final String? selectedId;

  /// Smallest size at the start. Bigger than the view needs: names stay
  /// readable and the net is dragged, starting at its biggest node.
  final double minFit;

  @override
  State<WBPhotoNetwork> createState() => _WBPhotoNetworkState();
}

class _WBPhotoNetworkState extends State<WBPhotoNetwork> {
  final _view = TransformationController();
  Map<String, Offset> _pos = const {};
  Size _canvas = Size.zero;
  String _signature = '';
  Size _fittedFor = Size.zero;

  String _sig() {
    final ids = widget.nodes.map((n) => n.id).toList()..sort();
    final es = widget.edges.map((e) => '${e.from}>${e.to}').toList()..sort();
    return '${ids.join(',')}|${es.join(',')}';
  }

  void _layoutIfNeeded() {
    final sig = _sig();
    if (sig == _signature) return;
    _signature = sig;
    _canvas = wbNetworkCanvas(widget.nodes.length);
    _pos = wbNetworkLayout(
      widget.nodes.map((e) => e.id).toList(),
      widget.edges,
      width: _canvas.width,
      height: _canvas.height,
    );
    _fittedFor = Size.zero;
  }

  void _fit(Size viewport) {
    if (_fittedFor == viewport || viewport.isEmpty) return;
    _fittedFor = viewport;
    final s = math
        .min(viewport.width / _canvas.width, viewport.height / _canvas.height)
        .clamp(widget.minFit, 1.0);
    final main = widget.nodes.isEmpty
        ? null
        : widget.nodes.reduce((a, b) => b.weight > a.weight ? b : a);
    final at =
        _pos[widget.selectedId ?? main?.id] ?? _canvas.center(Offset.zero);
    // Centred when it fits, otherwise around [at] without empty edges.
    double start(double view, double net, double p) =>
        net <= view ? (view - net) / 2 : (view / 2 - p).clamp(view - net, 0.0);
    final dx = start(viewport.width, _canvas.width * s, at.dx * s);
    final dy = start(viewport.height, _canvas.height * s, at.dy * s);
    _view.value = Matrix4.diagonal3Values(s, s, 1)
      ..setTranslationRaw(dx, dy, 0);
  }

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _layoutIfNeeded();
    final byId = {for (final n in widget.nodes) n.id: n};
    return LayoutBuilder(builder: (context, box) {
      _fit(Size(box.maxWidth, box.maxHeight));
      return ClipRect(
        child: Stack(children: [
          // Photographic background, fills the view, never moves.
          Positioned.fill(
            child: Image.asset(
              widget.background,
              fit: BoxFit.cover,
              color: Colors.black.withValues(alpha: 0.62),
              colorBlendMode: BlendMode.darken,
              errorBuilder: (_, __, ___) =>
                  const ColoredBox(color: Color(0xFF0E1116)),
            ),
          ),
          InteractiveViewer(
            transformationController: _view,
            constrained: false,
            boundaryMargin: const EdgeInsets.all(400),
            minScale: 0.15,
            maxScale: 3,
            child: RepaintBoundary(
              child: SizedBox(
                width: _canvas.width,
                height: _canvas.height,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                    child: WBCraftReady(
                      child: CustomPaint(
                        painter: _EdgePainter(
                          pos: _pos,
                          edges: widget.edges,
                          colors: {
                            for (final n in widget.nodes) n.id: n.color,
                          },
                          selected: widget.selectedId,
                        ),
                      ),
                    ),
                  ),
                  for (final e in _pos.entries)
                    if (byId[e.key] != null) _placed(byId[e.key]!, e.value),
                ]),
              ),
            ),
          ),
        ]),
      );
    });
  }

  Widget _placed(WBNetNode n, Offset at) {
    final d = 46.0 + n.weight.clamp(0.0, 1.0) * 34.0;
    const labelW = 130.0;
    final selected = n.id == widget.selectedId;
    return Positioned(
      left: at.dx - labelW / 2,
      top: at.dy - d / 2,
      width: labelW,
      child: Semantics(
        button: true,
        label: n.label,
        child: GestureDetector(
          onTap: () => widget.onTap(n.id),
          behavior: HitTestBehavior.opaque,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            _PhotoDisc(node: n, size: d, selected: selected),
            const SizedBox(height: 6),
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xE6101318),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.10), width: 0.6),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x80000000),
                      blurRadius: 6,
                      offset: Offset(0, 2)),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                child: Text(
                  n.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: 12 + n.weight.clamp(0.0, 1.0) * 1.5,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Round photo with a rim like a pinned print, soft contact shadow below.
class _PhotoDisc extends StatelessWidget {
  const _PhotoDisc(
      {required this.node, required this.size, required this.selected});
  final WBNetNode node;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final fallback = Image.asset(node.fallbackPhoto,
        fit: BoxFit.cover,
        width: size,
        height: size,
        errorBuilder: (_, __, ___) => ColoredBox(color: node.color));
    final url = node.imageUrl;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected
              ? Colors.white
              : Color.lerp(node.color, Colors.white, 0.25)!,
          width: selected ? 3 : 2,
        ),
        boxShadow: const [
          BoxShadow(
              color: Color(0x99000000), blurRadius: 10, offset: Offset(0, 5)),
          BoxShadow(
              color: Color(0x55000000), blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: ClipOval(
        child: Stack(fit: StackFit.expand, children: [
          if (url == null || url.isEmpty)
            fallback
          else
            Image(
              image: wbNetworkImage(url),
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => fallback,
            ),
          // Light from top left, like a real print under a desk lamp.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0x22FFFFFF),
                  Color(0x00000000),
                  Color(0x55000000)
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Edges as taut coloured wire with its shadow on the desk.
class _EdgePainter extends CustomPainter {
  _EdgePainter({
    required this.pos,
    required this.edges,
    required this.colors,
    required this.selected,
  });

  final Map<String, Offset> pos;
  final List<WBNetEdge> edges;
  final Map<String, Color> colors;
  final String? selected;

  @override
  void paint(Canvas canvas, Size size) {
    for (final e in edges) {
      final a = pos[e.from];
      final b = pos[e.to];
      if (a == null || b == null) continue;
      final hot = selected != null && (e.from == selected || e.to == selected);
      craftRod(
        canvas,
        Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy),
        hot ? 3.4 : 2,
        tint: colors[e.from] ?? Colors.white,
        step: 80,
      );
    }
  }

  @override
  bool shouldRepaint(_EdgePainter old) =>
      old.pos != pos || old.edges != edges || old.selected != selected;
}
