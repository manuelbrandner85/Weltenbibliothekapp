// Start page of the two learning worlds, Vorhang and Ursprung.

import 'package:flutter/material.dart';

import '../../services/gamification_service.dart';
import '../../services/mentor_service.dart';
import '../../widgets/daily_path_widget.dart';
import '../../widgets/daily_practice_card.dart';
import '../../widgets/daily_revelation_card.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../ursprung/mentor_session_screen.dart';
import 'world_learn_screen.dart';

class WorldLearnHome extends StatefulWidget {
  const WorldLearnHome({
    super.key,
    required this.world,
    required this.today,
    required this.practices,
    required this.mentor,
    required this.mentorLabel,
    required this.mentorSub,
    required this.learnPhoto,
    required this.learnSub,
    required this.ways,
    this.learnFooter,
  });

  final WBWorld world;
  final Principle today;
  final List<String> practices;
  final MentorPersonality mentor;
  final String mentorLabel;
  final String mentorSub;
  final String learnPhoto;
  final String learnSub;

  /// The three ways after "Lernen".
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
    _load();
    _countDay();
  }

  Future<void> _countDay() async {
    try {
      await GamificationService().checkAndUpdateStreak(widget.world.name);
    } catch (_) {
      // Counted again at the next visit.
    }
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
      searchHint: 'Was möchtest du nachschlagen?',
      onRefresh: _load,
      todayTitle: widget.today.title,
      todayText: widget.today.body,
      links: [
        WBTodayLink(
          icon: Icons.wb_sunny_outlined,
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
        if (next != null)
          WBTodayLink(
            icon: Icons.play_circle_outline_rounded,
            label: 'Weiterlernen',
            sub: moduleTitle(next),
            onTap: () => _go(worldLesson(widget.world, moduleCode(next))),
          ),
        WBTodayLink(
          icon: Icons.forum_outlined,
          label: widget.mentorLabel,
          sub: widget.mentorSub,
          onTap: () => _go(
            MentorSessionScreen(
              personality: widget.mentor,
              world: widget.world.name,
            ),
          ),
        ),
      ],
      ways: [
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
