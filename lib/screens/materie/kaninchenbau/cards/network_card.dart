/// Netzwerk-Karte: ECHTER Wikidata-Beziehungs-Graph mit beschrifteten Kanten.
///
/// Layout: Cluster-Anordnung — Knoten gleichen Beziehungstyps gruppieren sich
/// in Sektoren. Jede Kante trägt ihr deutsches Beziehungs-Label
/// (z.B. „Mitglied", „Vorsitz", „Ehepartner").
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:math' as math;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import '../models/thread.dart';
import '../services/kaninchenbau_service.dart';
import '../widgets/kb_design.dart';
import '../widgets/kb_result_list.dart';
import '../widgets/network_3d_view.dart';
import '../../../../utils/wb_network_image.dart';
import '../../../../widgets/wb_empty_text.dart';

class NetworkCard extends StatefulWidget {
  final List<NetworkNode> nodes;
  final List<NetworkEdge> edges;
  final bool loading;
  final void Function(String label) onTapNode;
  // 2026-06-07 Phase C+D: optionales Thema fuer Quellen-Toggle.
  // Wenn gesetzt, kann der User zwischen Wikidata, eigenen Notizen und
  // Saved-Threads umschalten. Bleibt der Toggle versteckt.
  final String? topic;

  /// Wikidata hat nicht geantwortet.
  final bool failed;
  final VoidCallback? onRetry;

  const NetworkCard({
    super.key,
    required this.nodes,
    this.edges = const [],
    required this.loading,
    required this.onTapNode,
    this.topic,
    this.failed = false,
    this.onRetry,
  });

  @override
  State<NetworkCard> createState() => _NetworkCardState();
}

class _NetworkCardState extends State<NetworkCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath;

  // 2026-06-07: Quellen-Modus. 'wd' (Wikidata, default), 'kg' (eigene
  // Notizen), 'st' (Saved-Threads), 'all' (zusammengefuehrt).
  String _sourceMode = 'wd';
  bool _extraLoading = false;
  List<NetworkNode>? _extraNodes;
  List<NetworkEdge>? _extraEdges;
  final _kbService = KaninchenbauService();

  // Effektive Nodes/Edges fuer Rendering: Original (Wikidata) bzw.
  // _extra* wenn Modus != 'wd'.
  List<NetworkNode> get _effectiveNodes =>
      _sourceMode == 'wd' ? widget.nodes : (_extraNodes ?? widget.nodes);
  List<NetworkEdge> get _effectiveEdges =>
      _sourceMode == 'wd' ? widget.edges : (_extraEdges ?? widget.edges);

  /// Höchstens 16 Knoten im Bild, sonst ist nichts mehr lesbar. Alle stehen
  /// in der Liste darunter. Eigene Notizen und Threads haben Vorrang.
  List<NetworkNode> get _drawnNodes {
    final all = _effectiveNodes;
    if (all.length <= 17) return all;
    final own = all.where((n) => n.id.startsWith('g')).take(8).toList();
    final rest = all.where((n) => !n.id.startsWith('g')).take(17 - own.length);
    return [...rest, ...own];
  }

  Future<void> _loadSource(String mode) async {
    final topic = widget.topic?.trim() ?? '';
    if (topic.isEmpty || mode == 'wd') {
      setState(() {
        _sourceMode = 'wd';
        _extraNodes = null;
        _extraEdges = null;
      });
      return;
    }
    setState(() {
      _sourceMode = mode;
      _extraLoading = true;
    });
    NetworkGraph result;
    try {
      switch (mode) {
        case 'kg':
          result = await _kbService.fetchOwnKnowledgeGraph(topic);
          break;
        case 'st':
          result = await _kbService.fetchSavedThreadsAsGraph(topic);
          break;
        case 'all':
          final wd = NetworkGraph(nodes: widget.nodes, edges: widget.edges);
          final kg = await _kbService.fetchOwnKnowledgeGraph(topic);
          final st = await _kbService.fetchSavedThreadsAsGraph(topic);
          result = _kbService.mergeGraphs([wd, kg, st]);
          break;
        default:
          result = NetworkGraph(nodes: widget.nodes, edges: widget.edges);
      }
    } catch (_) {
      result = const NetworkGraph(nodes: [], edges: []);
    }
    if (!mounted) return;
    setState(() {
      _extraLoading = false;
      _extraNodes = result.nodes;
      _extraEdges = result.edges;
    });
  }

  @override
  void initState() {
    super.initState();
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  /// Gruppiert Outer-Nodes nach Beziehungs-Label (basierend auf edges).
  /// Returnt: { 'Mitglied': [n1, n3], 'Vorsitz': [n2], … }
  Map<String, List<NetworkNode>> _clusterByRelation(List<NetworkNode> nodes) {
    final clusters = <String, List<NetworkNode>>{};
    final edgeByTo = <String, NetworkEdge>{};
    for (final e in _effectiveEdges) {
      edgeByTo[e.toId] = e; // letzte Edge pro Knoten gewinnt
    }
    for (final n in nodes.where((n) => n.id != 'center')) {
      final edge = edgeByTo[n.id];
      final key = edge?.label ?? 'verwandt';
      clusters.putIfAbsent(key, () => []).add(n);
    }
    return clusters;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.hub, color: KbDesign.neonRedSoft, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Netzwerk',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (_effectiveNodes.length > 1)
                InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => Network3DView(
                          nodes: _drawnNodes,
                          edges: _effectiveEdges,
                          onTapNode: widget.onTapNode,
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: WBBoxDecoration(
                      world: WBWorld.materie,
                      borderRadius: BorderRadius.circular(8),
                      color: KbDesign.neonRed.withValues(alpha: 0.18),
                      border: Border.all(
                        color: KbDesign.neonRed.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.threed_rotation,
                            size: 12, color: KbDesign.neonRedSoft),
                        const SizedBox(width: 4),
                        Text(
                          '3D',
                          style: TextStyle(
                            color: KbDesign.neonRedSoft,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              Text(
                '${math.max(0, _effectiveNodes.length - 1)} Verbindungen',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _sourceCaption(),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.45),
              fontSize: 14,
            ),
          ),
          // 2026-06-07: Quellen-Toggle nur wenn topic gesetzt + nicht ladend.
          if (widget.topic != null && widget.topic!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _sourceToggleRow(),
          ],
          const SizedBox(height: 14),
          SizedBox(
            height: 320,
            child: (widget.loading || _extraLoading)
                ? _buildLoading()
                : _effectiveNodes.length <= 1
                    ? _buildEmpty()
                    : AnimatedBuilder(
                        animation: _breath,
                        builder: (_, __) => _buildGraph(_breath.value),
                      ),
          ),
          if (!widget.loading &&
              !_extraLoading &&
              _effectiveEdges.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildLegend(),
            KbResultList(
              items: _effectiveNodes.where((n) => n.id != 'center').toList(),
              first: 0,
              builder: _buildRow,
              empty: const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRow(NetworkNode n) => ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        onTap: () {
          HapticFeedback.mediumImpact();
          widget.onTapNode(n.label);
        },
        title: Text(n.label,
            style: const TextStyle(color: Colors.white, fontSize: 14)),
        subtitle: Text(
            _effectiveEdges
                .where((e) => e.toId == n.id)
                .map((e) => e.label)
                .join(', '),
            style: const TextStyle(color: Colors.white70, fontSize: 14)),
      );

  Widget _buildEmpty() => Center(
        child: widget.failed && _sourceMode == 'wd'
            ? KbUnavailable(onRetry: widget.onRetry)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.hub,
                      color: Colors.white.withValues(alpha: 0.18), size: 36),
                  const SizedBox(height: 10),
                  WBEmptyText(
                    'Keine Verbindungen gefunden',
                    style:
                        TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Vielleicht hilft ein genauerer Name',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.25),
                        fontSize: 14),
                  ),
                ],
              ),
      );

  Widget _buildLoading() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: KbDesign.neonRedSoft,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Verbindungen werden geladen …',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4), fontSize: 14),
            ),
          ],
        ),
      );

  String _sourceCaption() {
    switch (_sourceMode) {
      case 'kg':
        return 'Eigener Knowledge-Graph (Notizen)';
      case 'st':
        return 'Eigene Recherche-Threads';
      case 'all':
        return 'Alles vereint (Wikidata + Notizen + Threads)';
      default:
        return 'Echte Wikidata-Beziehungen';
    }
  }

  Widget _sourceToggleRow() {
    Widget chip(String label, String mode) {
      final active = _sourceMode == mode;
      return InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          _loadSource(mode);
        },
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: WBBoxDecoration(
            world: WBWorld.materie,
            color: active
                ? KbDesign.neonRed.withValues(alpha: 0.22)
                : Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
                color: active
                    ? KbDesign.neonRed.withValues(alpha: 0.6)
                    : Colors.white.withValues(alpha: 0.1)),
          ),
          child: Text(label,
              style: TextStyle(
                  color: active ? KbDesign.neonRedSoft : Colors.white60,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5)),
        ),
      );
    }

    return Wrap(spacing: 4, runSpacing: 4, children: [
      chip('Wikidata', 'wd'),
      chip('Notizen', 'kg'),
      chip('Threads', 'st'),
      chip('Alle', 'all'),
    ]);
  }

  Widget _buildGraph(double t) {
    return LayoutBuilder(
      builder: (_, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;
        final centerX = w / 2;
        final centerY = h / 2;

        final renderNodes = _drawnNodes;
        final renderEdges = _effectiveEdges;
        final center = renderNodes.firstWhere(
          (n) => n.id == 'center',
          orElse: () => renderNodes.first,
        );

        // Cluster nach Beziehungstyp
        final clusters = _clusterByRelation(renderNodes);
        final clusterKeys = clusters.keys.toList();
        final radius = math.min(w, h) * 0.36;

        // Berechne Position für jeden Knoten basierend auf Cluster
        // Jeder Cluster bekommt einen Sektor des Kreises (z.B. 90°)
        final positions = <String, Offset>{}; // nodeId → pos
        final positionAngles = <String, double>{};
        var nodeCounter = 0;
        final totalOuter = renderNodes.length - 1;

        for (var ci = 0; ci < clusterKeys.length; ci++) {
          final key = clusterKeys[ci];
          final clusterNodes = clusters[key]!;
          // Sektor-Mitte: ci/clusterKeys * 2π
          final sectorCenter =
              (ci / clusterKeys.length) * 2 * math.pi + t * math.pi * 0.05;
          // Spreize Knoten innerhalb des Sektors
          final sectorWidth = (2 * math.pi / clusterKeys.length) *
              0.7; // 70% des Sektors nutzen
          for (var ni = 0; ni < clusterNodes.length; ni++) {
            final n = clusterNodes[ni];
            final innerOffset = clusterNodes.length == 1
                ? 0.0
                : (ni / (clusterNodes.length - 1) - 0.5) * sectorWidth;
            final angle = sectorCenter + innerOffset;
            final wobble = 3 * math.sin((t * 2 * math.pi) + nodeCounter);
            final r = radius + wobble;
            positions[n.id] = Offset(
              centerX + r * math.cos(angle),
              centerY + r * math.sin(angle),
            );
            positionAngles[n.id] = angle;
            nodeCounter++;
          }
        }

        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // Edges mit Labels
            CustomPaint(
              painter: _LabeledEdgePainter(
                centerX: centerX,
                centerY: centerY,
                positions: positions,
                edges: renderEdges,
                breath: t,
              ),
              size: Size(w, h),
            ),
            // Center
            Positioned(
              left: centerX - 38,
              top: centerY - 38,
              child: _NodeBadge(
                label: center.label,
                type: center.type,
                imageUrl: center.imageUrl,
                isCenter: true,
                onTap: () {
                  HapticFeedback.mediumImpact();
                  widget.onTapNode(center.label);
                },
              ),
            ),
            // Outer nodes
            for (final n in renderNodes.where((n) => n.id != 'center'))
              if (positions[n.id] != null)
                Positioned(
                  left: positions[n.id]!.dx - 32,
                  top: positions[n.id]!.dy - 32,
                  child: _NodeBadge(
                    label: n.label,
                    type: n.type,
                    imageUrl: n.imageUrl,
                    isCenter: false,
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      widget.onTapNode(n.label);
                    },
                  ),
                ),
            // Cluster-Sektor-Beschriftungen am Rand
            for (var ci = 0; ci < clusterKeys.length; ci++)
              if (totalOuter > 0)
                Builder(builder: (_) {
                  final angle = (ci / clusterKeys.length) * 2 * math.pi +
                      t * math.pi * 0.05;
                  final labelRadius = radius + 38;
                  final lx = centerX + labelRadius * math.cos(angle);
                  final ly = centerY + labelRadius * math.sin(angle);
                  return Positioned(
                    left: lx - 50,
                    top: ly - 9,
                    child: SizedBox(
                      width: 100,
                      child: Text(
                        clusterKeys[ci],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: KbDesign.neonRedSoft.withValues(alpha: 0.85),
                          fontSize: 12,
                          letterSpacing: 0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );
                }),
          ],
        );
      },
    );
  }

  Widget _buildLegend() {
    final clusters = _clusterByRelation(_effectiveNodes);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: clusters.entries.map((e) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: WBBoxDecoration(
            world: WBWorld.materie,
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: KbDesign.neonRed.withValues(alpha: 0.2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: KbDesign.neonRedSoft,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                '${e.key} (${e.value.length})',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _NodeBadge extends StatelessWidget {
  final String label;
  final String type;
  // 2026-06-07: optional Wikidata-P18-Bild (Commons-Thumb). Wenn null,
  // wird ein Twemoji-Type-Icon vom jsdelivr-CDN gezogen.
  final String? imageUrl;
  final bool isCenter;
  final VoidCallback onTap;

  const _NodeBadge({
    required this.label,
    required this.type,
    required this.isCenter,
    required this.onTap,
    this.imageUrl,
  });

  // Twemoji-CDN fuer Typ-Icons (free, github.com/twitter/twemoji via jsdelivr).
  // Codepoints sind Unicode-Hex ohne "U+".
  String _twemojiForType(String type) {
    String cp;
    switch (type) {
      case 'person':
        cp = '1f464'; // 👤
        break;
      case 'company':
        cp = '1f3e2'; // 🏢
        break;
      case 'org':
        cp = '1f3db'; // 🏛
        break;
      case 'place':
        cp = '1f5fa'; // 🗺
        break;
      default:
        cp = '1f4ad'; // 💭
    }
    return 'https://cdn.jsdelivr.net/gh/twitter/twemoji@latest/assets/72x72/$cp.png';
  }

  @override
  Widget build(BuildContext context) {
    final size = isCenter ? 76.0 : 64.0;
    final color = _typeColor(type);
    // Foto bevorzugen, sonst Twemoji-Typ-Icon.
    final pictureUrl = imageUrl ?? _twemojiForType(type);
    final isPhoto = imageUrl != null;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withValues(alpha: 0.9),
                  color.withValues(alpha: 0.4),
                ],
              ),
              border: Border.all(
                color: isCenter
                    ? Colors.white.withValues(alpha: 0.85)
                    : color.withValues(alpha: 0.7),
                width: isCenter ? 2.5 : 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.5),
                  blurRadius: isCenter ? 24 : 14,
                  spreadRadius: isCenter ? 2 : 0,
                ),
              ],
            ),
            child: ClipOval(
              child: Padding(
                // Foto fuellt den Kreis; Twemoji bleibt mit Inset zentriert.
                padding: EdgeInsets.all(isPhoto ? 0 : (isCenter ? 14 : 12)),
                child: Image(
                  image: wbNetworkImage(pictureUrl),
                  fit: isPhoto ? BoxFit.cover : BoxFit.contain,
                  errorBuilder: (_, __, ___) => Center(
                    child: Text(
                      label.isEmpty ? '?' : label.characters.first,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  loadingBuilder: (_, child, p) {
                    if (p == null) return child;
                    return Center(
                      child: SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          // Label als Pille unter dem Kreis -- vorher war es im Kreis ueber
          // dem Bild und wurde unleserlich, sobald wir Fotos zeigen.
          Container(
            constraints: BoxConstraints(maxWidth: size + 14),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: WBBoxDecoration(
              world: WBWorld.materie,
              color: Colors.black.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(8),
              border:
                  Border.all(color: color.withValues(alpha: 0.5), width: 0.8),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: isCenter ? 10 : 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'person':
        return const Color(0xFFEC407A);
      case 'company':
        return const Color(0xFF42A5F5);
      case 'org':
        return const Color(0xFFFFB74D);
      case 'place':
        return const Color(0xFF66BB6A);
      default:
        return const Color(0xFFAB47BC);
    }
  }
}

/// Zeichnet Kanten zwischen Center und outer Nodes.
/// Jede Kante hat einen Beziehungs-Label-Hintergrund auf der Mitte.
class _LabeledEdgePainter extends CustomPainter {
  final double centerX;
  final double centerY;
  final Map<String, Offset> positions;
  final List<NetworkEdge> edges;
  final double breath;

  _LabeledEdgePainter({
    required this.centerX,
    required this.centerY,
    required this.positions,
    required this.edges,
    required this.breath,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerOff = Offset(centerX, centerY);
    final paint = Paint()
      ..color = KbDesign.neonRed.withValues(alpha: 0.32)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    // Group by toId um doppelte Linien zu vermeiden (eine Edge pro Knoten)
    final drawn = <String, NetworkEdge>{};
    for (final e in edges) {
      drawn[e.toId] = e;
    }

    for (final entry in drawn.entries) {
      final pos = positions[entry.key];
      if (pos == null) continue;

      // Glow-Linie
      final glowPaint = Paint()
        ..color = KbDesign.neonRed.withValues(alpha: 0.12)
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawLine(centerOff, pos, glowPaint);

      // Haupt-Linie
      canvas.drawLine(centerOff, pos, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LabeledEdgePainter old) =>
      old.breath != breath || old.edges != edges || old.positions != positions;
}
