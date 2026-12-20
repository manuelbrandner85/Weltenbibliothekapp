// 📚 LERNREIHEN-INDEX
//
// Zentraler Einstiegspunkt für alle tagesweisen Lernpfade im Spirit-Tab.
// Listet alle Reihen mit Fortschrittsbalken aus SharedPreferences.
//
// The module catalog and progress live in LearningModuleService; the cards
// are rendered by the reusable LearningModuleCard widget. The layout adapts
// to the available width (single-column list on phones, multi-column grid on
// tablets / wide screens).

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/learning_module_service.dart';
import '../../../widgets/learning_module_card.dart';
import '../../../widgets/lesson_series_screen.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/restriction_gate.dart';

class LernreihenIndexScreen extends StatefulWidget {
  const LernreihenIndexScreen({super.key});

  @override
  State<LernreihenIndexScreen> createState() => _LernreihenIndexScreenState();
}

class _LernreihenIndexScreenState extends State<LernreihenIndexScreen> {
  static const _bg = Color(0xFF070608);
  static const _surface = Color(0xFF100D12);

  final LearningModuleService _service = LearningModuleService.instance;

  Map<String, int> _progress = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final progress = await _service.loadProgress();
    if (mounted) {
      setState(() {
        _progress = progress;
        _loading = false;
      });
    }
  }

  void _openModule(LearningModule m) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LessonSeriesScreen(
          title: m.title,
          emoji: m.emoji,
          accent: m.accent,
          storageKey: m.storageKey,
          entries: m.entries,
          tradition: m.description,
        ),
      ),
    ).then((_) => _load());
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final modules = _service.modules;
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: const Color(0xFF1B171F),
        title: const Row(
          children: [
            Text('📚', style: TextStyle(fontSize: 20)),
            SizedBox(width: 10),
            Text(
              'Lernreihen',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
      ),
      body: _loading
          ? const WBLoading(world: WBWorld.energie)
          : LayoutBuilder(
              builder: (context, constraints) {
                // Responsive: one card per ~440px of width, capped at 3 columns.
                final columns = (constraints.maxWidth / 440).floor().clamp(
                      1,
                      3,
                    );
                // Grow the fixed cell height with the user's font scale so the
                // card content never overflows under larger accessibility text.
                final cellExtent = MediaQuery.textScalerOf(
                  context,
                ).scale(148).clamp(148.0, 260.0);
                return CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      sliver: SliverToBoxAdapter(child: _buildIntro()),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisExtent: cellExtent,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        delegate: SliverChildBuilderDelegate((context, i) {
                          final m = modules[i];
                          return LearningModuleCard(
                            module: m,
                            progress: _service.progressFor(m, _progress),
                            onTap: () => _openModule(m),
                          );
                        }, childCount: modules.length),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildIntro() {
    final totalEntries = _service.totalLessons;
    final completed = _service.completedLessons(_progress);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: const LinearGradient(colors: [Color(0xFF1B171F), _surface]),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Jeden Tag ein kleiner Text',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Eine Reihe dauert zwischen 7 und 64 Tagen. Lies die Lektion, '
            'probier die Übung und beantworte die Frage, wenn du magst. Deine '
            'Antworten bleiben auf diesem Gerät.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '$completed / $totalEntries Lektionen abgeschlossen',
            style: const TextStyle(
              color: Color(0xFF4DB6AC),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
