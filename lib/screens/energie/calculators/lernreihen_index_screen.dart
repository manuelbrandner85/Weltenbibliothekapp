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

/// Storage keys of the learning series, for links from other tools.
abstract final class Lernreihe {
  static const chakren = 'lr_chakra_7';
  static const hermetik = 'lr_hermetic_7';
  static const schamanen = 'lr_shamanic_7';
  static const ahnen = 'lr_ancestral_7';
  static const numerologie = 'lr_numerology_9';
  static const erdung = 'lr_earthing_10';
  static const archetypen = 'lr_archetypes_12';
  static const olymp = 'lr_olympian_12';
  static const geometrie = 'lr_geometry_12';
  static const meditation = 'lr_meditation_21';
  static const mantras = 'lr_mantras_21';
  static const affirmationen = 'lr_affirmations_21';
  static const kabbala = 'lr_kabbalah_22';
  static const tarot = 'lr_tarot_22';
  static const runen = 'lr_runes_24';
  static const yoga = 'lr_yoga_30';
  static const iging = 'lr_iching_64';
}

/// The series with this storage key, null if there is none.
LearningModule? lernreiheModul(String reihe) {
  for (final m in LearningModuleService.instance.modules) {
    if (m.storageKey == reihe) return m;
  }
  return null;
}

/// Opens one series directly, e.g. `oeffneLernreihe(context, Lernreihe.tarot)`.
/// Returns false if there is no series with this key.
Future<bool> oeffneLernreihe(BuildContext context, String reihe) async {
  final m = lernreiheModul(reihe);
  if (m == null) return false;
  await Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => LessonSeriesScreen(
        title: m.title,
        emoji: m.emoji,
        accent: m.accent,
        storageKey: m.storageKey,
        entries: m.entries,
        tradition: m.description,
      ),
    ),
  );
  return true;
}

/// A button "Lernreihe: …" that opens one series, for the end of a tool.
class LernreiheLink extends StatelessWidget {
  const LernreiheLink({super.key, required this.reihe, this.farbe});

  /// One of the keys in [Lernreihe].
  final String reihe;
  final Color? farbe;

  @override
  Widget build(BuildContext context) {
    final m = lernreiheModul(reihe);
    if (m == null) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: farbe ?? const Color(0xFFBB85FF),
          minimumSize: const Size(0, 44),
        ),
        onPressed: () => oeffneLernreihe(context, reihe),
        icon: const Icon(Icons.school_outlined, size: 20),
        label: Text('Lernreihe: ${m.title} (${m.lessonCount} Tage)'),
      ),
    );
  }
}

class LernreihenIndexScreen extends StatefulWidget {
  const LernreihenIndexScreen({super.key, this.reihe});

  /// Opens this series (a key of [Lernreihe]) right away; back leads to the
  /// list of all series.
  final String? reihe;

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
    final reihe = widget.reihe;
    if (reihe != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await oeffneLernreihe(context, reihe);
        if (mounted) _load();
      });
    }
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
        title: const Text('Lernreihen',
            maxLines: 1, overflow: TextOverflow.ellipsis),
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
