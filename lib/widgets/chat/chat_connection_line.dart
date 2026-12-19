// Small line under the chat title: is the chat live, reconnecting or
// offline, and how many people are here. A coloured dot plus words, so the
// state never depends on colour alone.

import 'package:flutter/material.dart';

enum ChatLink { live, reconnecting, offline }

class ChatConnectionLine extends StatelessWidget {
  const ChatConnectionLine({
    super.key,
    required this.link,
    this.online = 0,
  });

  final ChatLink link;
  final int online;

  static ChatLink linkOf({required bool reconnecting, required bool offline}) =>
      offline
          ? ChatLink.offline
          : (reconnecting ? ChatLink.reconnecting : ChatLink.live);

  static String textOf(ChatLink link, int online) {
    switch (link) {
      case ChatLink.offline:
        return 'Offline · Nachrichten warten';
      case ChatLink.reconnecting:
        return 'Verbindet neu …';
      case ChatLink.live:
        return online > 0 ? 'Live · $online online' : 'Live · Chat für alle';
    }
  }

  static Color colorOf(ChatLink link) {
    switch (link) {
      case ChatLink.offline:
        return const Color(0xFFFF8A80);
      case ChatLink.reconnecting:
        return const Color(0xFFFFC857);
      case ChatLink.live:
        return const Color(0xFF5BE39A);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = colorOf(link);
    final text = textOf(link, online);
    return Semantics(
      liveRegion: true,
      label: text,
      child: ExcludeSemantics(
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: c,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: c.withValues(alpha: 0.6), blurRadius: 6)
              ],
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, color: Colors.white70),
            ),
          ),
        ]),
      ),
    );
  }
}
