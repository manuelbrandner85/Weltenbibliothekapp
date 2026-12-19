// Start page of the two learning worlds, Vorhang and Ursprung.

import 'package:flutter/material.dart';

import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/daily_path_widget.dart';
import '../../widgets/daily_practice_card.dart';
import '../../widgets/daily_revelation_card.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_world_home.dart';
import 'world_learn_screen.dart';

class WorldLearnHome extends StatefulWidget {
  const WorldLearnHome({
    super.key,
    required this.world,
    required this.today,
    required this.practices,
    required this.learnPhoto,
    required this.learnSub,
    required this.ways,
    this.searchHint = 'Was möchtest du nachschlagen?',
    this.links = const [],
    this.leadWays = const [],
    this.learnFooter,
  });

  final WBWorld world;
  final Principle today;
  final List<String> practices;
  final String learnPhoto;
  final String learnSub;

  /// Hint in the search field at the top.
  final String searchHint;

  /// Links under "Heute" after "Dein Tag".
  final List<WBTodayLink> links;

  /// Ways before "Lernen", for example Bibliothek and Recherche.
  final List<WBWay> leadWays;

  /// The ways after "Lernen".
  final List<WBWay> ways;
  final Widget? learnFooter;

  @override
  State<WorldLearnHome> createState() => _WorldLearnHomeState();
}

class _WorldLearnHomeState extends State<WorldLearnHome> {
  WorldModule? _next;

  @override
  void initState() {
    super.initState();
    // The run of days counts only finished lessons and practices (see
    // GamificationService.checkAndUpdateStreak), not opening this page.
    _load();
  }

  Future<void> _load() async {
    try {
      final modules = await WorldModules.load(widget.world);
      if (mounted) setState(() => _next = modules.next);
    } catch (_) {
      // The page "Lernen" reports the problem and offers a retry.
    }
  }

  Future<void> _go(Widget screen) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
    if (mounted) await _load();
  }

  void _learn() =>
      _go(WorldLearnScreen(world: widget.world, footer: widget.learnFooter));

  @override
  Widget build(BuildContext context) {
    final next = _next;
    return WBWorldHome(
      world: widget.world,
      searchHint: widget.searchHint,
      onRefresh: _load,
      todayTitle: widget.today.title,
      todayText: widget.today.body,
      links: [
        WBTodayLink(
          icon: Icons.wb_sunny,
          label: 'Dein Tag',
          sub: 'Aufgabe, Wetter und kleine Übungen',
          onTap: () => _go(
            WBSubPage(
              world: widget.world,
              title: 'Dein Tag',
              children: [
                DailyRevelationCard(
                    world: widget.world, principle: widget.today),
                const SizedBox(height: 14),
                DailyPracticeCard(
                  world: widget.world,
                  practices: widget.practices,
                ),
                const SizedBox(height: 14),
                DailyPathWidget(world: widget.world),
              ],
            ),
          ),
        ),
        ...widget.links,
        if (next != null)
          WBTodayLink(
            icon: Icons.play_circle_outline_rounded,
            label: 'Weiterlernen',
            sub: moduleTitle(next),
            onTap: () => _go(worldLesson(widget.world, moduleCode(next))),
          ),
      ],
      ways: [
        ...widget.leadWays,
        WBWay(
          photo: widget.learnPhoto,
          icon: Icons.menu_book_rounded,
          label: 'Lernen',
          sub: widget.learnSub,
          onTap: _learn,
        ),
        ...widget.ways,
      ],
    );
  }
}

/// A tab of a world as a page of its own, for a start page shown without
/// its world screen (search results, preview pictures).
class WorldTabPage extends StatelessWidget {
  const WorldTabPage({
    super.key,
    required this.world,
    required this.title,
    required this.child,
  });

  final WBWorld world;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => WBScaffold(
        world: world,
        appBar: WBGlassAppBar(world: world, title: title),
        body: child,
      );
}
