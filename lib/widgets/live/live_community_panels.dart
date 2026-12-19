// Panel and stage bar for the community parts of a live: shared goal,
// loyalty level and the leaderboard of taking part (LiveCommunityService).
import 'package:flutter/material.dart';

import '../../config/wb_design.dart';
import '../../services/live_community_service.dart';
import '../../services/live_tools_service.dart';

const _hint = TextStyle(color: Colors.white54, fontSize: 13, height: 1.35);
const _head =
    TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15);

class LiveCommunityPanel extends StatefulWidget {
  const LiveCommunityPanel(
      {super.key, required this.community, required this.world});

  final LiveCommunityService community;
  final String world;

  @override
  State<LiveCommunityPanel> createState() => _LiveCommunityPanelState();
}

class _LiveCommunityPanelState extends State<LiveCommunityPanel> {
  final _goalText = TextEditingController();
  int _target = goalTargets[1];

  @override
  void dispose() {
    _goalText.dispose();
    super.dispose();
  }

  String _name(String id) => id == widget.community.localIdentity
      ? 'Du'
      : LiveToolsService.instance.nameOf(id);

  @override
  Widget build(BuildContext context) {
    final accent = WbDesign.accent(widget.world);
    return ListenableBuilder(
      listenable:
          Listenable.merge([widget.community, LiveToolsService.instance]),
      builder: (context, _) {
        final c = widget.community;
        final goal = c.goal;
        final mins = c.myMinutes;
        final level = c.myLevel;
        final next = nextLoyalty(mins);
        final board = c.leaderboard.take(10).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
          children: [
            // ── Shared goal ──
            const Text('Gemeinsames Ziel', style: _head),
            const SizedBox(height: 4),
            const Text(
                'Jedes Herz im Live zählt mit. Kostet nichts, es geht nur ums '
                'gemeinsame Mitmachen.',
                style: _hint),
            const SizedBox(height: 10),
            if (goal != null)
              LiveGoalCard(goal: goal, accent: accent)
            else
              Text(
                  c.isLeader
                      ? 'Noch kein Ziel gesetzt.'
                      : 'Wer das Live leitet, kann ein Ziel setzen.',
                  style: _hint),
            if (c.isLeader) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _goalText,
                maxLength: maxGoalText,
                style: const TextStyle(color: Colors.white, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'z. B. Gemeinsam 100 Herzen für Göbekli Tepe',
                  hintStyle: const TextStyle(color: Colors.white38),
                  counterText: '',
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.06),
                  isDense: true,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final t in goalTargets)
                  ChoiceChip(
                    label: Text('$t Herzen'),
                    selected: _target == t,
                    selectedColor: accent.withValues(alpha: 0.35),
                    onSelected: (_) => setState(() => _target = t),
                  ),
              ]),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: accent),
                  icon: const Icon(Icons.flag_rounded, size: 18),
                  label: Text(goal == null ? 'Ziel setzen' : 'Neues Ziel'),
                  onPressed: () {
                    final msg = c.setGoal(_goalText.text, _target);
                    if (msg != null) {
                      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                          SnackBar(
                              content: Text(msg),
                              behavior: SnackBarBehavior.floating));
                    } else {
                      _goalText.clear();
                    }
                  },
                ),
                if (goal != null)
                  OutlinedButton(
                      onPressed: c.clearGoal, child: const Text('Ziel beenden')),
              ]),
            ],
            const SizedBox(height: 22),
            const Divider(color: Colors.white12),
            const SizedBox(height: 10),
            // ── Loyalty ──
            const Text('Deine Treuestufe in dieser Welt', style: _head),
            const SizedBox(height: 10),
            Row(children: [
              Icon(Icons.workspace_premium_rounded, color: accent, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(level.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold)),
                    Text(
                        next == null
                            ? '$mins Minuten dabei. Höchste Stufe erreicht.'
                            : '$mins Minuten dabei. Noch ${next.minutes - mins} '
                                'bis „${next.name}“.',
                        style: _hint),
                  ],
                ),
              ),
            ]),
            if (next != null) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: ((mins - level.minutes) /
                          (next.minutes - level.minutes))
                      .clamp(0.0, 1.0),
                  minHeight: 8,
                  color: accent,
                  backgroundColor: Colors.white12,
                ),
              ),
            ],
            const SizedBox(height: 6),
            const Text(
                'Die Stufe wächst mit der Zeit, die du in Lives dieser Welt '
                'verbringst. Sie ist ein Abzeichen und schaltet nichts frei.',
                style: _hint),
            const SizedBox(height: 22),
            const Divider(color: Colors.white12),
            const SizedBox(height: 10),
            // ── Leaderboard ──
            const Text('Mitmach-Rangliste', style: _head),
            const SizedBox(height: 4),
            const Text(
                'Punkte für Fragen, Quiz-Antworten und Herzen in diesem Live.',
                style: _hint),
            const SizedBox(height: 8),
            if (board.isEmpty)
              const Text('Noch keine Punkte. Mach mit!', style: _hint),
            for (var i = 0; i < board.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  SizedBox(
                    width: 28,
                    child: Text('${i + 1}.',
                        style: TextStyle(
                            color: i < 3 ? accent : Colors.white54,
                            fontWeight: FontWeight.bold)),
                  ),
                  Expanded(
                    child: Text(_name(board[i].key),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white)),
                  ),
                  _LevelBadge(
                      rank: c.levelOf(board[i].key), accent: accent),
                  const SizedBox(width: 10),
                  Text('${board[i].value}',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ]),
              ),
          ],
        );
      },
    );
  }
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({required this.rank, required this.accent});
  final int rank;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    if (rank <= 0) return const SizedBox.shrink();
    final name = loyaltyLevels[rank].name;
    return Semantics(
      label: 'Treuestufe $name',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(name,
            style: TextStyle(
                color: accent, fontSize: 11, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class LiveGoalCard extends StatelessWidget {
  const LiveGoalCard({super.key, required this.goal, required this.accent});
  final LiveGoal goal;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(goal.reached ? Icons.star_rounded : Icons.favorite_rounded,
              color: accent, size: 20),
          const SizedBox(width: 8),
          Expanded(
              child: Text(goal.text,
                  style: const TextStyle(color: Colors.white, fontSize: 15))),
          Text('${goal.done} / ${goal.target}',
              style: TextStyle(color: accent, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: goal.share,
            minHeight: 10,
            color: accent,
            backgroundColor: Colors.white12,
          ),
        ),
        if (goal.reached) ...[
          const SizedBox(height: 6),
          const Text('Geschafft! Danke an alle fürs Mitmachen.',
              style: TextStyle(color: Colors.white, fontSize: 13)),
        ],
      ],
    );
  }
}

/// Slim goal bar on stage; tap opens the community panel.
class LiveGoalBar extends StatelessWidget {
  const LiveGoalBar({
    super.key,
    required this.community,
    required this.world,
    required this.onOpen,
  });

  final LiveCommunityService community;
  final String world;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final accent = WbDesign.accent(world);
    return ListenableBuilder(
      listenable: community,
      builder: (context, _) {
        final g = community.goal;
        if (g == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 2, 12, 4),
          child: Material(
            color: Colors.black.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                child: LiveGoalCard(goal: g, accent: accent),
              ),
            ),
          ),
        );
      },
    );
  }
}
