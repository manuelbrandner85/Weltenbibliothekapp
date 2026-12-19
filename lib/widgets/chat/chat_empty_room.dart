// Shown while a world chat has no messages yet: a calm invitation to write
// the first one, in the colour of the world.

import 'package:flutter/material.dart';

import 'chat_world_style.dart';

class ChatEmptyRoom extends StatelessWidget {
  const ChatEmptyRoom({super.key, required this.world, required this.style});

  /// Name of the world, e.g. "Ursprung".
  final String world;
  final ChatWorldStyle style;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.alphaBlend(
                        style.accent.withValues(alpha: 0.16),
                        style.pageTone.withValues(alpha: 0.85)),
                    border:
                        Border.all(color: style.accent.withValues(alpha: 0.45)),
                  ),
                  child: Icon(Icons.forum_outlined,
                      size: 28, color: style.nameColor),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Noch ist es still hier',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Schreib die erste Nachricht im Chat von $world. '
                  'Alle in dieser Welt lesen mit.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xB8FFFFFF),
                    fontSize: 15,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
