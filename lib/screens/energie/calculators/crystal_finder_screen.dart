// Crystal-Finder: 3-Fragen-Wizard liefert Top-3 Kristall-Empfehlungen.
// Bereich K2.

import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/crystal_library.dart';
import '../../../services/crystal_match.dart';
import '../../../services/my_crystals.dart';
import '../../../services/streak_tracking_service.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import 'crystal_ritual_screen.dart';
import '../../../widgets/crystal_widgets.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/restriction_gate.dart';

class CrystalFinderScreen extends StatefulWidget {
  const CrystalFinderScreen({super.key, this.eingebettet = false});

  /// Inside the tabs of "Kristalle": without its own title bar.
  final bool eingebettet;

  @override
  State<CrystalFinderScreen> createState() => _CrystalFinderScreenState();
}

class _CrystalFinderScreenState extends State<CrystalFinderScreen> {
  int _step = 0;
  CrystalGoal? _goal;
  String? _chakra;
  String? _element;
  int _page = 0;

  static const _accent = Color(0xFF9E38FF);

  static const _chakras = <(String, Color)>[
    ('Wurzel', Color(0xFFE53935)),
    ('Sakral', Color(0xFFFF6D00)),
    ('Solarplexus', Color(0xFFFFD600)),
    ('Herz', Color(0xFF43A047)),
    ('Hals', Color(0xFF0086FC)),
    ('Stirn', Color(0xFF6433C6)),
    ('Krone', Color(0xFF9D1FBE)),
  ];

  static const _elements = <(String, String)>[
    ('Erde', '🌍'),
    ('Wasser', '💧'),
    ('Feuer', '🔥'),
    ('Luft', '🌬️'),
    ('Äther', '✨'),
  ];

  /// Names of the stones in "Meine Kristalle".
  Set<String> _mine = {};

  @override
  void initState() {
    super.initState();
    StreakTrackingService().trackToolUsage('crystal_finder');
    _loadMine();
  }

  Future<void> _loadMine() async {
    try {
      final mine = await loadMyCrystals();
      if (mounted) setState(() => _mine = {for (final c in mine) c.name});
    } catch (_) {
      // Without the collection the button simply offers to add.
    }
  }

  /// One tap: the found stone goes into "Meine Kristalle".
  Future<void> _toggleMine(CrystalEntry c) async {
    final add = !_mine.contains(c.name);
    try {
      await setMyCrystal(c, add);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Das ließ sich nicht speichern. Bitte versuch es '
              'noch einmal.')));
      return;
    }
    if (!mounted) return;
    setState(() {
      if (add) {
        _mine.add(c.name);
      } else {
        _mine.remove(c.name);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(add
            ? '${c.name} steht jetzt in „Meine Kristalle“.'
            : '${c.name} ist nicht mehr in „Meine Kristalle“.')));
  }

  void _next() {
    if (_step < 3) setState(() => _step++);
  }

  void _reset() {
    setState(() {
      _step = 0;
      _goal = null;
      _page = 0;
      _chakra = null;
      _element = null;
    });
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
          : const WBGlassAppBar(
              title: 'Kristall-Finder',
              world: WBWorld.energie,
            ),
      body: Stack(
        children: [
          const IgnorePointer(
              child: WBAmbientParticles(world: WBWorld.energie, count: 24)),
          const WBVignette(),
          SafeArea(
            child: Padding(
              padding:
                  EdgeInsets.fromLTRB(20, widget.eingebettet ? 12 : 60, 20, 24),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _buildStep(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep() {
    if (_step == 0) return _intentionStep();
    if (_step == 1) return _chakraStep();
    if (_step == 2) return _elementStep();
    return _resultsStep();
  }

  Widget _intentionStep() {
    return Column(
      key: const ValueKey('int'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _progress(0),
        const SizedBox(height: 16),
        const Text('Was suchst du gerade?',
            style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5)),
        const SizedBox(height: 6),
        const Text('Wähle das Thema, das gerade am stärksten klopft.',
            style: TextStyle(color: Colors.white60, fontSize: 14)),
        const SizedBox(height: 20),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.35,
            ),
            itemCount: crystalGoals.length,
            itemBuilder: (_, i) {
              final goal = crystalGoals[i];
              final sel = _goal == goal;
              return GestureDetector(
                onTap: () => setState(() => _goal = goal),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(12),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: sel
                        ? _accent.withValues(alpha: 0.25)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color:
                          sel ? _accent : Colors.white.withValues(alpha: 0.1),
                      width: sel ? 1.6 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WBEmojiIcon(goal.emoji, size: 22),
                      const SizedBox(height: 4),
                      Text(goal.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Expanded(
                        child: Text(goal.hint,
                            overflow: TextOverflow.fade,
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 14)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _goal != null ? _next : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Weiter',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
          ),
        ),
      ],
    );
  }

  Widget _chakraStep() {
    return Column(
      key: const ValueKey('chakra'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _progress(1),
        const SizedBox(height: 16),
        const Text('Welcher Bereich braucht Aufmerksamkeit?',
            style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5)),
        const SizedBox(height: 6),
        const Text('Du kannst auch überspringen, wenn unklar.',
            style: TextStyle(color: Colors.white60, fontSize: 14)),
        const SizedBox(height: 20),
        Expanded(
          child: ListView.builder(
            itemCount: _chakras.length,
            itemBuilder: (_, i) {
              final (name, color) = _chakras[i];
              final sel = _chakra == name;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _chakra = sel ? null : name),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.all(14),
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: sel
                          ? color.withValues(alpha: 0.2)
                          : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color:
                            sel ? color : Colors.white.withValues(alpha: 0.1),
                        width: sel ? 1.6 : 1,
                      ),
                    ),
                    child: Row(children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700)),
                      const Spacer(),
                      if (sel) Icon(Icons.check_circle, color: color, size: 18),
                    ]),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                _chakra = null;
                _next();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white70,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Überspringen'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton(
              onPressed: _next,
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Weiter',
                  style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        ]),
      ],
    );
  }

  Widget _elementStep() {
    return Column(
      key: const ValueKey('elem'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _progress(2),
        const SizedBox(height: 16),
        const Text('Welche Energie zieht dich gerade?',
            style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5)),
        const SizedBox(height: 6),
        const Text('Optional. Hilft die Empfehlung zu verfeinern.',
            style: TextStyle(color: Colors.white60, fontSize: 14)),
        const SizedBox(height: 20),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.4,
            ),
            itemCount: _elements.length,
            itemBuilder: (_, i) {
              final (name, emoji) = _elements[i];
              final sel = _element == name;
              return GestureDetector(
                onTap: () => setState(() => _element = sel ? null : name),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: sel
                        ? _accent.withValues(alpha: 0.25)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color:
                          sel ? _accent : Colors.white.withValues(alpha: 0.1),
                      width: sel ? 1.6 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      WBEmojiIcon(emoji, size: 30),
                      const SizedBox(height: 6),
                      Text(name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              _step++;
              setState(() {});
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Empfehlungen zeigen',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
          ),
        ),
      ],
    );
  }

  Widget _resultsStep() {
    final goal = _goal!;
    final all = rankCrystals(goal, chakra: _chakra, element: _element);
    final pages = (all.length / 3).ceil();
    final first = _page % pages * 3;
    final results = all.skip(first).take(3).toList();
    final best = results.first;
    int points(CrystalEntry c) =>
        crystalFitPoints(c, goal, chakra: _chakra, element: _element);
    // Equal stones are said openly instead of hidden in the order.
    String? tie(int i) {
      final at = first + i;
      if (at == 0) return null;
      final before = all[at - 1];
      if (points(before) != points(all[at])) return null;
      var top = at - 1;
      while (top > 0 && points(all[top - 1]) == points(all[at])) {
        top--;
      }
      return 'Passt genauso gut wie Platz ${top + 1}. Bei Gleichstand stehen '
          'die Steine nach dem Alphabet.';
    }

    return ListView(
      key: const ValueKey('result'),
      children: [
        Row(children: [
          IconButton(
            tooltip: 'Neu anfangen',
            icon: const Icon(Icons.refresh_rounded, color: Colors.white60),
            onPressed: _reset,
          ),
          const SizedBox(width: 4),
          const Expanded(
            child: Text('Deine Empfehlungen',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900)),
          ),
        ]),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 4, children: [
          _chip(goal.name),
          if (_chakra != null) _chip(_chakra!),
          if (_element != null) _chip(_element!),
        ]),
        const SizedBox(height: 14),
        _resultCard(best, first + 1, tie: tie(0)),
        const SizedBox(height: 10),
        SpiritForYou(
          meaning: 'Du suchst ${goal.name}. ${crystalWhy(best, goal)}',
          today: goal.step,
          question: goal.question,
          source: 'Kristall-Finder',
          tool: 'Meine Kristalle',
        ),
        for (var i = 1; i < results.length; i++) ...[
          const SizedBox(height: 10),
          _resultCard(results[i], first + i + 1, tie: tie(i)),
        ],
        if (pages > 1)
          TextButton.icon(
            style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
            onPressed: () => setState(() => _page++),
            icon: const Icon(Icons.refresh),
            label: const Text('Andere passende Steine'),
          ),
      ],
    );
  }

  Widget _chip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: _accent.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _accent.withValues(alpha: 0.5)),
        ),
        child: Text(text,
            style: const TextStyle(
                color: Color(0xFFBB85FF),
                fontSize: 14,
                fontWeight: FontWeight.w700)),
      );

  Widget _resultCard(CrystalEntry c, int rank, {String? tie}) {
    final mine = _mine.contains(c.name);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CrystalRitualScreen(crystal: c)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: LinearGradient(
                colors: [
                  c.displayColor.withValues(alpha: 0.22),
                  Colors.white.withValues(alpha: 0.04),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.displayColor.withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: WBCoinDecoration(c.displayColor),
                    child: Text('$rank',
                        style: const TextStyle(
                            color: WBCoinDecoration.ink,
                            fontSize: 14,
                            fontWeight: FontWeight.w900)),
                  ),
                  const SizedBox(width: 10),
                  CrystalPicture(c, size: 44),
                  const SizedBox(width: 8),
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
                          [c.chakra, c.element]
                              .where((e) => e != null)
                              .join(' · '),
                          style: TextStyle(
                              color: c.displayColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ]),
                if (tie != null) ...[
                  const SizedBox(height: 8),
                  Text(tie,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 14, height: 1.4)),
                ],
                const SizedBox(height: 10),
                Text(c.spiritualEffect,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 14, height: 1.5)),
                if (c.howToUse.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.lightbulb_outline_rounded,
                            color: Color(0xFFBB85FF), size: 14),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(c.howToUse,
                              style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  height: 1.4)),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFBB85FF),
                        minimumSize: const Size(0, 44)),
                    onPressed: () => _toggleMine(c),
                    icon: Icon(
                        mine ? Icons.check_circle : Icons.add_circle_outline,
                        size: 18),
                    label: Text(mine
                        ? 'In „Meine Kristalle“'
                        : 'Zu „Meine Kristalle“ legen'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _progress(int current) {
    return Row(
        children: List.generate(3, (i) {
      final active = i <= current;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Container(
            height: 4,
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: active ? _accent : Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      );
    }));
  }
}
