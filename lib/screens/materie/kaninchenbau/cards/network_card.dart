/// Netzwerk-Karte: ECHTER Wikidata-Beziehungs-Graph mit beschrifteten Kanten.
///
/// Layout: Cluster-Anordnung — Knoten gleichen Beziehungstyps gruppieren sich
/// in Sektoren. Jede Kante trägt ihr deutsches Beziehungs-Label
/// (z.B. „Mitglied", „Vorsitz", „Ehepartner").
library;

import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:math' as math;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import '../models/thread.dart';
import '../services/kaninchenbau_service.dart';
import '../widgets/kb_design.dart';
import '../widgets/kb_result_list.dart';
import '../widgets/network_3d_view.dart';
import '../../../../widgets/visualisierung/wb_photo_network.dart';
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

class _NetworkCardState extends State<NetworkCard> {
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
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: WBPhotoNetwork(
                          nodes: [
                            for (final n in _drawnNodes)
                              WBNetNode(
                                id: n.id,
                                label: n.label,
                                color: _networkTypeColor(n.type),
                                fallbackPhoto: _networkTypePhoto(n.type),
                                imageUrl: n.imageUrl,
                                weight: n.id == 'center' ? 1 : n.weight,
                              ),
                          ],
                          edges: [
                            for (final e in _effectiveEdges)
                              WBNetEdge(e.fromId, e.toId, label: e.label),
                          ],
                          onTap: (id) {
                            for (final n in _drawnNodes) {
                              if (n.id == id) widget.onTapNode(n.label);
                            }
                          },
                        ),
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
        return 'Belegte Beziehungen aus Wikidata und dem Firmenregister GLEIF';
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

Color _networkTypeColor(String type) => switch (type) {
      'person' => const Color(0xFFEC407A),
      'company' => const Color(0xFF42A5F5),
      'org' => const Color(0xFFFFB74D),
      'place' => const Color(0xFF66BB6A),
      _ => const Color(0xFFB53FD6),
    };

String _networkTypePhoto(String type) => switch (type) {
      'person' => 'assets/images/tools/materie_personen.webp',
      'company' => 'assets/images/tools/materie_wirtschaft.webp',
      'org' => 'assets/images/tools/materie_netz.webp',
      'place' => 'assets/images/tools/materie_laender.webp',
      _ => 'assets/images/tools/materie_studien.webp',
    };
