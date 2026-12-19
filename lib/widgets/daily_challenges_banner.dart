// Daily-Challenges-Banner -- "Aufgaben für heute" im Portal-Home.
//
// Zeigt die Tagesaufgaben aus DailyChallengesService (dasselbe System, das
// der Tap auf die Überschrift öffnet) als horizontale Karten-Reihe mit
// Fortschritt. Die Reihe zeichnet sich neu, sobald eine Aufgabe weiterkommt.
// Tap auf die Überschrift oder eine Karte öffnet alle Aufgaben; die
// Recherche-Aufgabe führt direkt in die Welt, in der man recherchiert.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../services/daily_challenges_service.dart';

class DailyChallengesBanner extends StatefulWidget {
  final void Function(String world)? onWorldTap;
  const DailyChallengesBanner({super.key, this.onWorldTap});

  @override
  State<DailyChallengesBanner> createState() => _DailyChallengesBannerState();
}

class _DailyChallengesBannerState extends State<DailyChallengesBanner> {
  final _service = DailyChallengesService();
  bool _ready = false;

  static const _colors = {
    ChallengeCategory.search: Color(0xFF1970FF),
    ChallengeCategory.read: Color(0xFFEBBE3A),
    ChallengeCategory.community: Color(0xFF9E38FF),
    ChallengeCategory.streak: Color(0xFFFF6B35),
  };

  @override
  void initState() {
    super.initState();
    _service.changes.addListener(_changed);
    _load();
  }

  @override
  void dispose() {
    _service.changes.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    try {
      await _service.ready();
    } catch (_) {
      // Without saved data the row stays hidden; nothing to report here.
    }
    if (mounted) setState(() => _ready = true);
  }

  void _open(DailyChallenge c) {
    final world = c.category == ChallengeCategory.search ? 'materie' : null;
    final go = widget.onWorldTap;
    if (world != null && go != null && !c.isCompleted) {
      go(world);
    } else {
      Navigator.pushNamed(context, '/daily_challenges');
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _service.todaysChallenges;
    if (!_ready || items.isEmpty) return const SizedBox.shrink();
    final done = items.where((c) => c.isCompleted).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 0, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 16, bottom: 8),
            child: Semantics(
              button: true,
              label: 'Aufgaben für heute, $done von ${items.length} geschafft',
              child: InkWell(
                onTap: () => Navigator.pushNamed(context, '/daily_challenges'),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Row(children: [
                    const Icon(Icons.checklist,
                        size: 16, color: Colors.white70),
                    const SizedBox(width: 6),
                    Text(
                      'Aufgaben für heute',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: WBBoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$done / ${items.length}',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12),
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.chevron_right,
                        size: 18, color: Colors.white54),
                  ]),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 112,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              padding: const EdgeInsets.only(right: 16),
              itemBuilder: (_, i) {
                final c = items[i];
                return _ChallengeCard(
                  challenge: c,
                  color: _colors[c.category] ?? Colors.white,
                  onTap: () => _open(c),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  final DailyChallenge challenge;
  final Color color;
  final VoidCallback onTap;

  const _ChallengeCard({
    required this.challenge,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = challenge;
    final progress =
        c.targetValue > 0 ? (c.currentProgress / c.targetValue) : 0.0;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Semantics(
        button: true,
        label: '${c.title}: ${c.description}. '
            '${c.isCompleted ? 'Geschafft' : '${c.currentProgress} von ${c.targetValue}'}, '
            '${c.bonusXp} Punkte',
        excludeSemantics: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 200,
              padding: const EdgeInsets.all(12),
              decoration: WBBoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withValues(alpha: c.isCompleted ? 0.30 : 0.20),
                    color.withValues(alpha: 0.05),
                  ],
                ),
                border: Border.all(color: color.withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        c.category.label,
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                        ),
                      ),
                      const Spacer(),
                      if (c.isCompleted)
                        Icon(Icons.check_circle_rounded, size: 16, color: color)
                      else
                        Text(
                          '+${c.bonusXp} Punkte',
                          style: TextStyle(
                            color: color,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                  Text(
                    c.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                  Text(
                    c.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: progress.clamp(0.0, 1.0),
                            minHeight: 5,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.10),
                            valueColor: AlwaysStoppedAnimation(color),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${c.currentProgress}/${c.targetValue}',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
