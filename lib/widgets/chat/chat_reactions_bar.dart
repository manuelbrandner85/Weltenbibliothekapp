// Reactions under a chat message: one chip per emoji with the number of
// people. Own reactions glow in the colour of the world. Tap toggles the
// reaction, a long press shows who reacted.

import 'package:flutter/material.dart';

import 'chat_world_style.dart';

class ChatReactionsBar extends StatelessWidget {
  const ChatReactionsBar({
    super.key,
    required this.message,
    required this.currentUsername,
    required this.style,
    required this.onReact,
  });

  final Map<String, dynamic> message;
  final String currentUsername;
  final ChatWorldStyle style;
  final void Function(String emoji) onReact;

  /// emoji -> people, most used first; empty lists are left out.
  static List<MapEntry<String, List<String>>> sortedOf(
      Map<String, dynamic> message) {
    final raw = message['reactions'];
    if (raw is! Map) return const [];
    final out = <MapEntry<String, List<String>>>[];
    raw.forEach((k, v) {
      final users = v is List
          ? v.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
          : <String>[];
      if (users.isNotEmpty) out.add(MapEntry(k.toString(), users));
    });
    out.sort((a, b) => b.value.length.compareTo(a.value.length));
    return out;
  }

  static Future<void> showWho(BuildContext context, ChatWorldStyle style,
      List<MapEntry<String, List<String>>> reactions) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: style.pageTone,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.6),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            children: [
              const Text('Wer hat reagiert?',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              for (final r in reactions) ...[
                Row(children: [
                  Text(r.key, style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 10),
                  Text('${r.value.length}',
                      style: TextStyle(
                          color: style.nameColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final u in r.value)
                      Chip(
                        label: Text(u,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 14)),
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                        side: BorderSide(
                            color: style.accent.withValues(alpha: 0.4)),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reactions = sortedOf(message);
    if (reactions.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final r in reactions)
          _Chip(
            emoji: r.key,
            count: r.value.length,
            mine: currentUsername.isNotEmpty &&
                r.value.contains(currentUsername),
            style: style,
            onTap: () => onReact(r.key),
            onLongPress: () => showWho(context, style, reactions),
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.emoji,
    required this.count,
    required this.mine,
    required this.style,
    required this.onTap,
    required this.onLongPress,
  });

  final String emoji;
  final int count;
  final bool mine;
  final ChatWorldStyle style;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: mine,
      label: '$emoji, $count ${count == 1 ? 'Reaktion' : 'Reaktionen'}'
          '${mine ? ', von dir' : ''}. Lange drücken zeigt, wer reagiert hat.',
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: ConstrainedBox(
          // Small chip, finger-sized touch target.
          constraints: const BoxConstraints(minHeight: 32, minWidth: 44),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: mine
                  ? style.accent.withValues(alpha: 0.30)
                  : Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: mine
                    ? style.accent
                    : Colors.white.withValues(alpha: 0.18),
              ),
              boxShadow: mine
                  ? [
                      BoxShadow(
                          color: style.accent.withValues(alpha: 0.35),
                          blurRadius: 10),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 15)),
                const SizedBox(width: 5),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (c, a) =>
                      ScaleTransition(scale: a, child: c),
                  child: Text(
                    '$count',
                    key: ValueKey<int>(count),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: mine ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
