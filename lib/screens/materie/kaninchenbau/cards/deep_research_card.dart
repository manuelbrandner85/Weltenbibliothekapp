/// 🔬 TIEFEN-RECHERCHE-CARD — Multi-Source-Aggregat in einer Karte.
///
/// Aggregiert in einem einzigen Worker-Call:
///   • Deutsche Wikipedia (Volltext-Zusammenfassung + Bild)
///   • arXiv (Pre-Prints)
///   • GDELT 2.0 (deutsche Nachrichten letzte 7 Tage)
///   • Europeana (EU-Kulturarchiv, 50M+ Objekte)
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/kaninchenbau_service.dart';
import '../services/kb_result.dart';
import '../widgets/kb_design.dart';
import '../widgets/kb_result_list.dart';
import '../../../../utils/wb_network_image.dart';
import '../../../../widgets/wb_empty_text.dart';
import 'package:weltenbibliothek/utils/link_helfer.dart';

class DeepResearchCard extends StatefulWidget {
  final String topic;
  const DeepResearchCard({super.key, required this.topic});

  @override
  State<DeepResearchCard> createState() => _DeepResearchCardState();
}

class _DeepResearchCardState extends State<DeepResearchCard> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  int _activeTab = 0; // 0 wiki, 1 news, 2 arxiv, 3 europeana

  static const _accent = Color(0xFF1970FF);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(DeepResearchCard old) {
    super.didUpdateWidget(old);
    if (old.topic != widget.topic) {
      setState(() {
        _data = null;
        _loading = true;
        _activeTab = 0;
      });
      _load();
    }
  }

  Future<void> _load({bool refresh = false}) async {
    final topic = widget.topic;
    Map<String, dynamic>? data;
    try {
      data = await KaninchenbauService().fetchDeep(topic, refresh: refresh);
    } catch (e) {
      debugPrint('Tiefen-Recherche: $e');
    }
    if (!mounted || topic != widget.topic) return;
    setState(() {
      _data = data;
      _loading = false;
    });
  }

  void _retry() {
    setState(() => _loading = true);
    _load(refresh: true);
  }

  bool _failed(String source) => kbTexts(_data!['failed']).contains(source);

  /// Anzahl für den Reiter, "–" wenn die Quelle nicht geantwortet hat.
  String _count(String source, String key) {
    final n = (_data![key] as List? ?? const []).length;
    if (n == 0 && _failed(source)) return '–';
    final totals = _data!['totals'];
    final total = totals is Map ? kbInt(totals[key]) : null;
    return '${total != null && total > n ? total : n}';
  }

  Widget _list(String source, String key, String empty,
      Widget Function(Map<String, dynamic> m) row) {
    final items = _data![key] as List? ?? const [];
    if (items.isEmpty && _failed(source)) {
      return KbUnavailable(onRetry: _retry);
    }
    return KbResultList<dynamic>(
      key: ValueKey(key),
      items: items,
      builder: (raw) => row(raw as Map<String, dynamic>),
      empty: _emptyBox(empty),
    );
  }

  Future<void> _open(String url) async {
    HapticFeedback.lightImpact();
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (await kannOeffnen(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(tint: _accent, opacity: 0.12),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              const Icon(Icons.travel_explore,
                  color: Color(0xFF9D7FD1), size: 18),
              const SizedBox(width: 8),
              const Text(
                'Tiefen-Recherche',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (_loading)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                      color: _accent, strokeWidth: 1.5),
                )
              else if (_data != null)
                Text(
                  _totalCount(),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 14,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Wikipedia DE · arXiv · GDELT-News · Europeana',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),

          if (_loading)
            const _SkeletonBlock()
          else if (_data == null)
            _buildEmpty()
          else ...[
            _buildTabBar(),
            const SizedBox(height: 14),
            _buildContent(),
          ],
        ],
      ),
    );
  }

  String _totalCount() {
    if (_data == null) return '';
    final n = (_data!['arxiv'] as List? ?? []).length +
        (_data!['gdelt_news_de'] as List? ?? []).length +
        (_data!['europeana'] as List? ?? []).length +
        (_data!['wikipedia_de'] != null ? 1 : 0);
    return '$n Treffer';
  }

  Widget _buildEmpty() => KbUnavailable(onRetry: _retry);

  Widget _buildTabBar() {
    final tabs = [
      (
        'Wikipedia',
        _data!['wikipedia_de'] != null
            ? '1'
            : _failed('Wikipedia')
                ? '–'
                : '0'
      ),
      ('GDELT-News', _count('GDELT', 'gdelt_news_de')),
      ('arXiv', _count('arXiv', 'arxiv')),
      ('Europeana', _count('Europeana', 'europeana')),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(tabs.length, (i) {
          final active = _activeTab == i;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _activeTab = i);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: WBBoxDecoration(
                  world: WBWorld.materie,
                  color: active
                      ? _accent.withValues(alpha: 0.2)
                      : Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: active
                          ? _accent.withValues(alpha: 0.6)
                          : Colors.white.withValues(alpha: 0.06)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      tabs[i].$1,
                      style: TextStyle(
                        color: active ? Colors.white : Colors.white60,
                        fontSize: 14,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1),
                      decoration: WBBoxDecoration(
                        world: WBWorld.materie,
                        color: active
                            ? _accent.withValues(alpha: 0.4)
                            : Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        tabs[i].$2,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildContent() {
    switch (_activeTab) {
      case 0:
        return _buildWikipedia();
      case 1:
        return _buildGdelt();
      case 2:
        return _buildArxiv();
      case 3:
        return _buildEuropeana();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildWikipedia() {
    final w = _data!['wikipedia_de'] as Map<String, dynamic>?;
    if (w == null) {
      return _failed('Wikipedia')
          ? KbUnavailable(onRetry: _retry)
          : _emptyBox('Kein Wikipedia-Eintrag (DE) gefunden.');
    }
    return InkWell(
      onTap: w['url'] != null ? () => _open(w['url'] as String) : null,
      borderRadius: BorderRadius.circular(KbDesign.radiusSm),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          color: Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(KbDesign.radiusSm),
          border: Border.all(color: _accent.withValues(alpha: 0.18)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (w['thumbnail'] != null)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image(
                    image: wbNetworkImage(w['thumbnail'] as String),
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (w['title'] ?? widget.topic).toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    (w['extract'] ?? '').toString(),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.open_in_new, color: Color(0xFF9D7FD1), size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildGdelt() {
    return _list(
        'GDELT', 'gdelt_news_de', 'Keine deutschen Nachrichten gefunden.', (m) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: InkWell(
          onTap: m['url'] != null ? () => _open(m['url'] as String) : null,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: WBBoxDecoration(
              world: WBWorld.materie,
              color: Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: WBBoxDecoration(
                    world: WBWorld.materie,
                    color: _accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    (m['domain'] ?? '?').toString(),
                    style: const TextStyle(
                      color: Color(0xFF9D7FD1),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    (m['title'] ?? '').toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildArxiv() {
    return _list('arXiv', 'arxiv', 'Keine arXiv-Publikationen gefunden.', (m) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          onTap: m['url'] != null ? () => _open(m['url'] as String) : null,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: WBBoxDecoration(
              world: WBWorld.materie,
              color: Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (m['title'] ?? '').toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (m['summary'] != null) ...[
                  const SizedBox(height: 4),
                  KbExpandableText(
                    kbText(m['summaryFull'] ?? m['summary']),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildEuropeana() {
    return _list(
        'Europeana', 'europeana', 'Keine Europeana-Kulturobjekte gefunden.',
        (m) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: InkWell(
          onTap: m['url'] != null ? () => _open(m['url'] as String) : null,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: WBBoxDecoration(
              world: WBWorld.materie,
              color: Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (m['title'] ?? '').toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (m['provider'] != null || m['year'] != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          [m['provider'], m['year']]
                              .where((e) => e != null)
                              .join(' · '),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _emptyBox(String text) => Padding(
        padding: const EdgeInsets.all(16),
        child: WBEmptyText(
          text,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        ),
      );
}

class _SkeletonBlock extends StatefulWidget {
  const _SkeletonBlock();

  @override
  State<_SkeletonBlock> createState() => _SkeletonBlockState();
}

class _SkeletonBlockState extends State<_SkeletonBlock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1100))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Column(
        children: List.generate(
          3,
          (_) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            height: 56,
            decoration: WBBoxDecoration(
              world: WBWorld.materie,
              color: Colors.white.withValues(alpha: 0.04 + 0.04 * _ctrl.value),
              borderRadius: BorderRadius.circular(KbDesign.radiusSm),
            ),
          ),
        ),
      ),
    );
  }
}
