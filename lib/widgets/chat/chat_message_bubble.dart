// One chat message: avatar, bubble in the design of the world, quote of the
// answered message, voice / picture / text and time with read state.
//
// Shared by the live chats of all four worlds, so every feature (tools,
// voice, pictures, answers, read state) works the same everywhere.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../voice_message_player.dart' show ChatVoicePlayer;
import '../wb/wb_role_badge.dart';
import 'chat_avatar.dart';
import 'chat_image_viewer.dart';
import 'chat_markdown_text.dart';
import 'chat_reply_quote.dart';
import 'chat_tools.dart' show chatToolCard;
import 'chat_world_style.dart';

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.msg,
    required this.own,
    required this.style,
    required this.ownUserId,
    this.grouped = false,
    this.textScale = 1.0,
    this.compact = false,
    this.highlighted = false,
    this.online = false,
    this.onLongPress,
    this.onAvatarTap,
    this.onQuoteTap,
    this.timeText,
  });

  final Map<String, dynamic> msg;
  final bool own;
  final bool grouped;
  final ChatWorldStyle style;
  final String ownUserId;
  final double textScale;
  final bool compact;

  /// Flashes briefly after a jump to this message.
  final bool highlighted;
  final bool online;
  final VoidCallback? onLongPress;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onQuoteTap;

  /// Formatted time; null = HH:MM of the message.
  final String? timeText;

  static const double avatarSize = 38;

  /// Widest bubble on this screen width: most of a phone, never wider than
  /// a comfortable line on tablets and in landscape.
  static double maxBubbleWidth(double available) {
    final w = available * (available < 600 ? 0.80 : 0.62);
    return w.clamp(180.0, 560.0);
  }

  static String? mediaTypeOf(Map<String, dynamic> m) =>
      (m['mediaType'] ?? m['message_type'])?.toString();

  static String? mediaUrlOf(Map<String, dynamic> m) {
    final u = (m['mediaUrl'] ?? m['media_url'])?.toString();
    return (u == null || u.isEmpty) ? null : u;
  }

  /// Seconds of a voice message from its text "🎤 Sprachnachricht (12s)".
  static int voiceSecondsOf(Map<String, dynamic> m) {
    final t = (m['message'] ?? m['content'] ?? '').toString();
    final match = RegExp(r'\((\d+)\s*s?\)').firstMatch(t);
    return int.tryParse(match?.group(1) ?? '') ?? 0;
  }

  /// Number of other people who read the message.
  static int readersOf(Map<String, dynamic> m, String ownUserId) {
    final readBy = m['read_by'];
    final n = readBy is List
        ? readBy.where((r) => r != null && r.toString() != ownUserId).length
        : 0;
    return n > 0 ? n : (m['read'] == true ? 1 : 0);
  }

  static String clock(dynamic raw) {
    DateTime? t;
    if (raw is DateTime) t = raw;
    if (raw is String) t = DateTime.tryParse(raw);
    if (raw is int) t = DateTime.fromMillisecondsSinceEpoch(raw);
    if (t == null) return '';
    final l = t.toLocal();
    return '${l.hour.toString().padLeft(2, '0')}:'
        '${l.minute.toString().padLeft(2, '0')}';
  }

  Widget _content(BuildContext context) {
    final type = mediaTypeOf(msg);
    final url = mediaUrlOf(msg);
    final text = (msg['message'] ?? msg['content'] ?? '').toString();
    if (type == 'voice' && url != null) {
      return ChatVoicePlayer(
        audioUrl: url,
        duration: Duration(seconds: voiceSecondsOf(msg)),
        accentColor: style.accent,
      );
    }
    if (type == 'image' && url != null) {
      final tag = 'chat-img-${msg['id'] ?? msg['timestamp']}';
      return Semantics(
        image: true,
        button: true,
        label: 'Bild öffnen',
        child: GestureDetector(
          onTap: () => ChatImageViewer.open(context,
              imageUrl: url, heroTag: tag, accentColor: style.accent),
          child: Hero(
            tag: tag,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(style.corner * 0.6),
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: 260, maxHeight: 300),
                child: CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  memCacheWidth: 780,
                  placeholder: (_, __) => Container(
                    width: 220,
                    height: 180,
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                  errorWidget: (_, __, ___) => Container(
                    width: 220,
                    height: 150,
                    color: Colors.white.withValues(alpha: 0.06),
                    alignment: Alignment.center,
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.broken_image,
                            size: 40, color: Colors.white54),
                        SizedBox(height: 6),
                        Text('Bild nicht mehr da',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 14)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return chatToolCard(msg, style.key, style.accent) ??
        ChatMarkdownText(
          text,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16 * textScale,
            height: 1.38,
          ),
        );
  }

  Widget _status() {
    final children = <Widget>[];
    if (msg['edited'] == true || msg['edited_at'] != null) {
      children.add(const Text('bearbeitet · ',
          style: TextStyle(color: Color(0xE0FFFFFF), fontSize: 12)));
    }
    children.add(Text(
      timeText ?? clock(msg['timestamp'] ?? msg['created_at']),
      style: const TextStyle(color: Color(0xE0FFFFFF), fontSize: 13),
    ));
    if (own) {
      children.add(const SizedBox(width: 4));
      if (msg['is_pending'] == true) {
        children.add(const Icon(Icons.access_time_rounded,
            size: 14,
            color: Color(0xE0FFFFFF),
            semanticLabel: 'wird gesendet'));
      } else {
        final read = readersOf(msg, ownUserId) > 0;
        children.add(Icon(Icons.done_all,
            size: 15,
            color: read ? const Color(0xFF7DD3FC) : const Color(0xE0FFFFFF),
            semanticLabel: read ? 'gelesen' : 'gesendet'));
      }
    }
    return Row(mainAxisSize: MainAxisSize.min, children: children);
  }

  @override
  Widget build(BuildContext context) {
    final name = msg['username']?.toString() ?? 'Unbekannt';
    final senderId = (msg['user_id'] ?? msg['userId'])?.toString();
    final radius = style.bubbleRadius(own: own, grouped: grouped);
    final hasQuote = msg['reply_to_id']?.toString().isNotEmpty ?? false;
    final gap = compact ? 1.0 : 2.0;
    final avatarSlot =
        onAvatarTap != null && avatarSize < 44 ? 44.0 : avatarSize;

    final bubble = AnimatedContainer(
      duration: const Duration(milliseconds: 380),
      padding: EdgeInsets.fromLTRB(12, compact ? 8 : 10, 12, compact ? 6 : 8),
      decoration: BoxDecoration(
        gradient: own
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: style.ownBubble,
              )
            : null,
        color: own ? null : style.otherBubble,
        borderRadius: radius,
        border: Border.all(
          color: highlighted
              ? style.nameColor
              : (own
                  ? (style.ownBorder ?? Colors.transparent)
                  : style.otherBorder),
          width: highlighted ? 2 : (own && style.ownBorder != null ? 1 : 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.38),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
          if (own || highlighted)
            BoxShadow(
              color: style.accent.withValues(alpha: highlighted ? 0.55 : 0.26),
              blurRadius: highlighted ? 24 : 16,
              offset: const Offset(0, 5),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!own && !grouped)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: style.nameColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  // Role from profiles by the sender's id, never from the
                  // message itself.
                  WbUserRoleBadge(
                    identity: senderId,
                    padding: const EdgeInsets.only(left: 6),
                  ),
                ],
              ),
            ),
          if (hasQuote)
            ChatReplyQuote(
              style: style,
              senderName: msg['reply_to_sender_name']?.toString(),
              content: msg['reply_to_content']?.toString(),
              onTap: onQuoteTap,
            ),
          _content(context),
          const SizedBox(height: 4),
          Align(alignment: Alignment.bottomRight, child: _status()),
        ],
      ),
    );

    return Padding(
      padding: EdgeInsets.only(
        left: own ? 48 : 6,
        right: own ? 8 : 40,
        bottom: grouped ? gap : (compact ? 5 : 9),
        top: grouped ? 0 : gap,
      ),
      child: LayoutBuilder(builder: (context, box) {
        final maxW = maxBubbleWidth(box.maxWidth);
        return Row(
          mainAxisAlignment:
              own ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!own) ...[
              if (!grouped)
                ChatAvatar(
                  name: name,
                  style: style,
                  size: avatarSize,
                  imageUrl: (msg['avatar_url'] ?? msg['avatarUrl'])?.toString(),
                  emoji: (msg['avatar_emoji'] ??
                          msg['avatarEmoji'] ??
                          msg['avatar'])
                      ?.toString(),
                  online: online,
                  onTap: onAvatarTap,
                )
              else
                SizedBox(width: avatarSlot),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxW),
                child: Semantics(
                  container: true,
                  label: own ? 'Deine Nachricht' : 'Nachricht von $name',
                  onLongPressHint: 'Aktionen',
                  child: GestureDetector(
                    onLongPress: onLongPress,
                    child: bubble,
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
