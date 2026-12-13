// Ursprung core tool: "Zeitleiste der Menschheitsursprünge".
// Interactive vertical timeline of creation myths, early cultures and open
// questions. Tap an entry for details and cross-world references.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/ursprung_timeline_service.dart';
import '../../services/haptic_service.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../widgets/wb_empty_text.dart';

class UrsprungTimelineScreen extends StatefulWidget {
  const UrsprungTimelineScreen({super.key, this.slug});

  /// Entry that opens right away, for example from the search.
  final String? slug;

  @override
  State<UrsprungTimelineScreen> createState() => _UrsprungTimelineScreenState();
}

class _UrsprungTimelineScreenState extends State<UrsprungTimelineScreen> {
  static const _cyan = Color(0xFF00E9BB);
  static const _bgDeep = Color(0xFF090705);
  static const _surface = Color(0xFF0E0A08);

  // Category accent colors.
  static const Map<String, Color> _categoryColors = {
    'schoepfungsmythos': Color(0xFFFFD700),
    'urkultur': _cyan,
    'offene_frage': Color(0xFFB388FF),
  };

  List<UrsprungTimelineEntry> _all = [];
  String? _activeCategory;
  bool _loading = true;
  late String? _slug = widget.slug;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await UrsprungTimelineService.instance.fetch();
    if (!mounted) return;
    setState(() {
      _all = items;
      _loading = false;
    });
    final slug = _slug;
    _slug = null;
    for (final e in items) {
      if (e.slug != slug) continue;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openDetail(e);
      });
      return;
    }
  }

  List<UrsprungTimelineEntry> get _filtered {
    if (_activeCategory == null) return _all;
    return _all.where((e) => e.category == _activeCategory).toList();
  }

  Color _colorFor(String category) => _categoryColors[category] ?? _cyan;

  void _openDetail(UrsprungTimelineEntry entry) {
    HapticService.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _TimelineDetailSheet(
        entry: entry,
        accent: _colorFor(entry.category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.ursprung,
      backgroundColor: _bgDeep,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.ursprung),
        backgroundColor: _bgDeep,
        elevation: 0,
        iconTheme: const IconThemeData(color: _cyan),
        title: Text(
          'Zeitleiste',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w300,
            fontSize: 16,
            letterSpacing: 0,
            color: Colors.white,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildIntro(),
          _buildCategoryChips(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildIntro() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Text(
        'Von kosmischen Anfängen über die ersten Hochkulturen bis zu den '
        'grossen offenen Fragen der Menschheit.',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.55),
          fontSize: 14,
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    const cats = UrsprungTimelineService.categoryLabels;
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          _chip(null, 'Alle', _cyan),
          for (final entry in cats.entries)
            _chip(entry.key, entry.value, _colorFor(entry.key)),
        ],
      ),
    );
  }

  Widget _chip(String? value, String label, Color color) {
    final active = _activeCategory == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: active,
        onSelected: (_) => setState(() => _activeCategory = value),
        backgroundColor: _surface,
        selectedColor: color.withValues(alpha: 0.25),
        labelStyle: TextStyle(
          color: active ? color : Colors.white.withValues(alpha: 0.7),
          fontWeight: active ? FontWeight.w700 : FontWeight.w400,
          fontSize: 14,
        ),
        side: BorderSide(
          color: active
              ? color.withValues(alpha: 0.6)
              : color.withValues(alpha: 0.15),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const WBLoading(world: WBWorld.ursprung);
    }
    final items = _filtered;
    if (items.isEmpty) {
      return Center(
        child: WBEmptyText(
          'Keine Einträge gefunden.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      itemCount: items.length,
      itemBuilder: (_, i) =>
          _buildTimelineNode(items[i], i == items.length - 1),
    );
  }

  Widget _buildTimelineNode(UrsprungTimelineEntry entry, bool isLast) {
    final color = _colorFor(entry.category);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline rail: node dot + connecting line.
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: WBStoneBall(color: color, size: 18),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: color.withValues(alpha: 0.25),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          // Content card.
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildNodeCard(entry, color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNodeCard(UrsprungTimelineEntry entry, Color color) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openDetail(entry),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            world: WBWorld.ursprung,
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_surface, color.withValues(alpha: 0.06)],
            ),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (entry.yearLabel != null)
                    Expanded(
                      child: Text(
                        entry.yearLabel!,
                        style: TextStyle(
                          color: color.withValues(alpha: 0.9),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: WBBoxDecoration(
                      world: WBWorld.ursprung,
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      UrsprungTimelineService.categoryLabels[entry.category] ??
                          entry.category,
                      style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                entry.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (entry.summary != null) ...[
                const SizedBox(height: 4),
                Text(
                  entry.summary!,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'Mehr erfahren',
                    style: TextStyle(
                      color: color.withValues(alpha: 0.8),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Icon(Icons.chevron_right,
                      color: color.withValues(alpha: 0.8), size: 16),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Detail bottom sheet: full description + cross-world references.
class _TimelineDetailSheet extends StatelessWidget {
  final UrsprungTimelineEntry entry;
  final Color accent;
  const _TimelineDetailSheet({required this.entry, required this.accent});

  static const _surface = Color(0xFF0E0A08);

  static const Map<String, Color> _worldColors = {
    'materie': Color(0xFF1970FF),
    'energie': Color(0xFF9E38FF),
    'vorhang': Color(0xFFEBBE3A),
    'ursprung': Color(0xFF00E9BB),
  };
  static const Map<String, String> _worldLabels = {
    'materie': 'Materie',
    'energie': 'Energie',
    'vorhang': 'Vorhang',
    'ursprung': 'Ursprung',
  };

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, controller) => Container(
        decoration: const WBBoxDecoration(
          world: WBWorld.ursprung,
          color: _surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: WBBoxDecoration(
                  world: WBWorld.ursprung,
                  color: accent.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (entry.era != null || entry.yearLabel != null)
              Text(
                [entry.era, entry.yearLabel]
                    .where((e) => e != null && e.isNotEmpty)
                    .join('  ·  '),
                style: TextStyle(
                  color: accent.withValues(alpha: 0.9),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
            const SizedBox(height: 8),
            Text(
              entry.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: WBBoxDecoration(
                world: WBWorld.ursprung,
                color: accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                UrsprungTimelineService.categoryLabels[entry.category] ??
                    entry.category,
                style: TextStyle(
                  color: accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0,
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (entry.details != null && entry.details!.isNotEmpty) ...[
              Text(
                entry.details!,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.78),
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 22),
            ] else if (entry.summary != null) ...[
              Text(
                entry.summary!,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.78),
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 22),
            ],
            if (entry.crossWorldRefs.isNotEmpty) ...[
              Text(
                'Querverweise in die Welten',
                style: TextStyle(
                  color: accent,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 10),
              for (final ref in entry.crossWorldRefs.entries)
                _crossRef(ref.key, ref.value),
            ],
          ],
        ),
      ),
    );
  }

  Widget _crossRef(String worldKey, String text) {
    final color = _worldColors[worldKey] ?? const Color(0xFF00E9BB);
    final label = _worldLabels[worldKey] ?? worldKey;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
        world: WBWorld.ursprung,
        borderRadius: BorderRadius.circular(12),
        color: color.withValues(alpha: 0.08),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: WBBoxDecoration(
              world: WBWorld.ursprung,
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
