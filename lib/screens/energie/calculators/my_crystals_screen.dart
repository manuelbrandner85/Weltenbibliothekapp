// Meine Kristalle: own stones and which of them fits today.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/crystal_library.dart';
import '../../../services/crystal_match.dart';
import '../../../services/my_crystals.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import 'crystal_ritual_screen.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/crystal_widgets.dart';
import '../../../widgets/spirit_choice.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/restriction_gate.dart';

class MyCrystalsScreen extends StatefulWidget {
  const MyCrystalsScreen({super.key, this.eingebettet = false});

  /// Inside the tabs of "Kristalle": without its own title bar.
  final bool eingebettet;

  @override
  State<MyCrystalsScreen> createState() => _MyCrystalsScreenState();
}

class _MyCrystalsScreenState extends State<MyCrystalsScreen> {
  List<CrystalEntry> _mine = [];
  bool _loading = true;
  CrystalGoal? _goal;
  static const _gold = Color(0xFFBB85FF);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final mine = await loadMyCrystals();
    if (!mounted) return;
    setState(() {
      _mine = mine;
      _loading = false;
    });
  }

  Future<void> _set(CrystalEntry c, bool mine) async {
    await setMyCrystal(c, mine);
    await _load();
  }

  Future<void> _add() async {
    final c = await pickCrystal(context, 'Welchen Stein hast du?');
    if (c != null) await _set(c, true);
  }

  Map<String, int> get _byChakra {
    final map = <String, int>{};
    for (final c in _mine) {
      final k = c.chakra ?? 'Sonstige';
      map[k] = (map[k] ?? 0) + 1;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF070608),
      extendBodyBehindAppBar: !widget.eingebettet,
      appBar: widget.eingebettet
          ? null
          : WBGlassAppBar(
              title: 'Meine Kristalle',
              world: WBWorld.energie,
              actions: [
                IconButton(
                  tooltip: 'Stein hinzufügen',
                  icon: const Icon(Icons.add, color: Colors.white),
                  onPressed: _add,
                ),
              ],
            ),
      body: Stack(
        children: [
          const IgnorePointer(
              child: WBAmbientParticles(world: WBWorld.energie, count: 24)),
          const WBVignette(),
          SafeArea(
            child: _loading
                ? const WBLoading(world: WBWorld.energie)
                : _mine.isEmpty
                    ? _empty()
                    : ListView(
                        padding: EdgeInsets.fromLTRB(
                            20, widget.eingebettet ? 12 : 60, 20, 24),
                        children: [
                          ..._today(),
                          const SizedBox(height: 14),
                          _addButton(),
                          const SizedBox(height: 14),
                          _stats(),
                          const SizedBox(height: 14),
                          ..._mine.map((c) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _crystalCard(c),
                              )),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  void _open(CrystalEntry c) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CrystalRitualScreen(crystal: c)),
      ).then((_) => _load());

  Widget _addButton() => OutlinedButton.icon(
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('Stein hinzufügen'),
      );

  List<Widget> _today() {
    final goal = _goal;
    final fitting =
        goal == null ? <CrystalEntry>[] : rankCrystals(goal, from: _mine);
    return [
      WBPanel(
        world: WBWorld.energie,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Was brauchst du heute?',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SpiritChoice(
              labels: [for (final g in crystalGoals) g.name],
              selected: goal?.name,
              onSelected: (name) => setState(
                  () => _goal = crystalGoals.firstWhere((g) => g.name == name)),
            ),
          ],
        ),
      ),
      if (fitting.isNotEmpty) ...[
        const SizedBox(height: 10),
        CrystalPanel(
          crystal: fitting.first,
          text: [
            crystalWhy(fitting.first, goal!),
            if (fitting.first.howToUse.isNotEmpty)
              'So nutzt du ihn: ${fitting.first.howToUse}',
          ].join('\n\n'),
          onTap: () => _open(fitting.first),
        ),
      ],
      if (goal != null) ...[
        const SizedBox(height: 10),
        SpiritForYou(
          meaning: fitting.isEmpty
              ? 'Von deinen Steinen steht keiner besonders für ${goal.name}. '
                  'Nimm den, den du am liebsten in der Hand hast.'
              : 'Aus deiner Sammlung passt heute ${fitting.first.name}. '
                  'Er erinnert dich an: ${goal.name}.',
          today: goal.step,
          question: goal.question,
          source: 'Meine Kristalle',
          tool: fitting.isEmpty ? 'Kristall-Finder' : null,
        ),
      ],
    ];
  }

  Widget _empty() {
    return Center(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(40),
        children: [
          Icon(Icons.bookmark_outline_rounded,
              size: 80, color: Colors.white.withValues(alpha: 0.2)),
          const SizedBox(height: 18),
          const Text(
              'Noch keine Kristalle gespeichert.\n\n'
              'Füge die Steine hinzu, die du zu Hause hast. Dann siehst du '
              'hier jeden Tag, welcher davon passt.',
              textAlign: TextAlign.center,
              style:
                  TextStyle(color: Colors.white60, fontSize: 14, height: 1.55)),
          const SizedBox(height: 18),
          _addButton(),
        ],
      ),
    );
  }

  Widget _stats() {
    final byChakra = _byChakra;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _gold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _gold.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.collections_bookmark_rounded,
                color: _gold, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                  '${_mine.length} '
                  '${_mine.length == 1 ? 'Kristall' : 'Kristalle'} '
                  'in deiner Sammlung',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800)),
            ),
          ]),
          if (byChakra.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: byChakra.entries
                  .map((e) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: WBBoxDecoration(
                          world: WBWorld.energie,
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text('${e.key}: ${e.value}',
                            style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                      ))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _crystalCard(CrystalEntry c) {
    return GestureDetector(
      onTap: () => _open(c),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: LinearGradient(colors: [
                c.displayColor.withValues(alpha: 0.18),
                Colors.white.withValues(alpha: 0.03),
              ]),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.displayColor.withValues(alpha: 0.4)),
            ),
            child: Row(children: [
              CrystalPicture(c, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800)),
                    Text(
                      [c.chakra, c.element].where((e) => e != null).join(' · '),
                      style: TextStyle(
                          color: c.displayColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(c.spiritualEffect,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14, height: 1.4)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Aus der Sammlung nehmen',
                icon: const Icon(Icons.delete_outline_rounded,
                    color: Colors.white60, size: 18),
                onPressed: () => _set(c, false),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
