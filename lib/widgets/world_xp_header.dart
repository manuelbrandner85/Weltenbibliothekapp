// Level, points and days in a row of one world.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../services/gamification_service.dart';
import 'wb/wb_panel.dart';

class WorldXpHeader extends StatefulWidget {
  final String world;
  final Color accent;

  const WorldXpHeader({
    super.key,
    required this.world,
    required this.accent,
  });

  @override
  State<WorldXpHeader> createState() => _WorldXpHeaderState();
}

class _WorldXpHeaderState extends State<WorldXpHeader> {
  final _gam = GamificationService();
  PlayerProgress? _progress;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      // Streak beim Oeffnen pruefen/aktualisieren, dann Progress lesen.
      await _gam.checkAndUpdateStreak(widget.world);
    } catch (_) {/* best-effort */}
    if (!mounted) return;
    setState(() => _progress = _gam.getProgress(widget.world));
  }

  @override
  Widget build(BuildContext context) {
    final p = _progress;
    if (p == null) {
      return const SizedBox(height: 64);
    }
    final pct = p.progressToNext;
    final xpInLevel = p.totalXp - p.xpForCurrentLevel;
    final xpNeeded = p.xpForNextLevel - p.xpForCurrentLevel;

    return WBPanel(
      world: WBWorld.values.byName(widget.world),
      onTap: () => Navigator.of(context).pushNamed('/global_profile'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Stufe ${p.level}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            [
              '${p.totalXp} Punkte',
              if (p.streakDays > 1) '${p.streakDays} Tage in Folge',
            ].join(', '),
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 5,
              color: widget.accent,
              backgroundColor: const Color(0x1FFFFFFF),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Noch ${(xpNeeded - xpInLevel).clamp(0, xpNeeded)} Punkte bis '
            'Stufe ${p.level + 1}',
            style: const TextStyle(color: Colors.white60, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
