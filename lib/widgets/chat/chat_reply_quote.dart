// Quote of the message someone answers, inside a bubble or above the input.

import 'package:flutter/material.dart';

import 'chat_world_style.dart';

class ChatReplyQuote extends StatelessWidget {
  const ChatReplyQuote({
    super.key,
    required this.style,
    this.senderName,
    this.content,
    this.onTap,
    this.onClose,
    this.label,
  });

  final ChatWorldStyle style;
  final String? senderName;
  final String? content;

  /// Jumps to the original message, when it is still in the chat.
  final VoidCallback? onTap;

  /// Shown above the input: cancels the answer.
  final VoidCallback? onClose;

  /// Line above the name, e.g. "Antwort an".
  final String? label;

  /// Short form of a quoted text: one line, media as a word.
  static String snippetOf(String? content) {
    final t = (content ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.isEmpty) return '';
    if (t.startsWith('🎤')) return 'Sprachnachricht';
    if (t.startsWith('📷') || t.toLowerCase() == '[bild]') return 'Bild';
    return t.length > 140 ? '${t.substring(0, 139)}…' : t;
  }

  @override
  Widget build(BuildContext context) {
    final name =
        (senderName ?? '').trim().isEmpty ? 'Nachricht' : senderName!.trim();
    final snippet = snippetOf(content);
    final quote = Container(
      margin: EdgeInsets.only(bottom: onClose == null ? 6 : 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(10),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 4,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [style.nameColor, style.accent],
                ),
                borderRadius:
                    const BorderRadius.horizontal(left: Radius.circular(10)),
              ),
            ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(9, 6, 10, 7),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.reply, size: 15, color: style.nameColor),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          label == null ? name : '$label $name',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: style.nameColor,
                          ),
                        ),
                      ),
                    ]),
                    if (snippet.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        snippet,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xCCFFFFFF),
                            height: 1.3),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (onClose != null)
              IconButton(
                tooltip: 'Antwort abbrechen',
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded, color: Colors.white70),
              ),
          ],
        ),
      ),
    );
    if (onTap == null) return quote;
    return Semantics(
      button: true,
      label: 'Zur Nachricht von $name springen',
      child: GestureDetector(onTap: onTap, child: quote),
    );
  }
}
