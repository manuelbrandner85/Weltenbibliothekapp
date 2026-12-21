// One chat message: avatar, bubble in the design of the world, quote of the
// answered message, voice / picture / text and time with read state.
//
// Shared by the live chats of all four worlds, so every feature (tools,
// voice, pictures, answers, read state) works the same everywhere.
//
// Look: own messages sit on the right in the tint of the world, others on
// the left on a dark neutral card. Messages of one sender in a row form a
// group: the name shows on the first, the avatar next to the last, with
// tight spacing inside the group. Time and read state sit inside the
// bubble, bottom right, on the last line of the text when there is room.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../utils/chat_ownership.dart';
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
    this.groupedNext,
    this.textScale = 1.0,
    this.compact = false,
    this.highlighted = false,
    this.online = false,
    this.onLongPress,
    this.onAvatarTap,
    this.onQuoteTap,
    this.onModerate,
    this.timeText,
    this.voiceQueue,
    this.onVoiceDone,
    this.voiceFooter,
    this.showName = true,
  });

  final Map<String, dynamic> msg;
  final bool own;

  /// The message before is from the same sender (no name line).
  final bool grouped;

  /// The message after is from the same sender: the avatar waits for the
  /// last message of the group. Null = avatar on the first message.
  final bool? groupedNext;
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

  /// Shield next to the bubble, only for the team.
  final VoidCallback? onModerate;

  /// Formatted time; null = HH:MM of the message.
  final String? timeText;

  /// Voice messages in a row play one after the other, see ChatVoicePlayer.
  final ValueNotifier<String?>? voiceQueue;
  final VoidCallback? onVoiceDone;

  /// Under a voice message, e.g. its words.
  final Widget? voiceFooter;

  /// False between two people, where the name says nothing new.
  final bool showName;

  static const double avatarSize = 32;

  /// Space for the avatar column left of the bubbles of others.
  static const double avatarSlot = 44;

  /// Left edge of the bubbles of others; reactions and link cards under a
  /// message line up with it.
  static const double otherInset = 6 + avatarSlot + 4;

  /// Right edge of own bubbles.
  static const double ownInset = 10;

  /// Text colour of the message body.
  static const Color bodyColor = Color(0xFFF6F5F3);

  /// Picture tests only: draws a picture message without the network.
  @visibleForTesting
  static Widget Function(String url)? previewImage;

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
    if (m['seconds'] is num) return (m['seconds'] as num).toInt();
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

  Widget _image(BuildContext context, String url) {
    final tag = 'chat-img-${msg['id'] ?? msg['timestamp']}';
    final preview = previewImage;
    final picture = preview != null
        ? preview(url)
        : CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            memCacheWidth: 780,
            placeholder: (_, __) => Container(
              width: 240,
              height: 180,
              color: Colors.white.withValues(alpha: 0.06),
            ),
            errorWidget: (_, __, ___) => Container(
              width: 240,
              height: 150,
              color: Colors.white.withValues(alpha: 0.06),
              alignment: Alignment.center,
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.broken_image, size: 32, color: Colors.white54),
                  SizedBox(height: 8),
                  Text('Bild nicht mehr da',
                      style: TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ),
          );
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
            borderRadius: BorderRadius.circular(
                (style.corner - 4).clamp(6.0, 18.0).toDouble()),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260, maxHeight: 300),
              child: picture,
            ),
          ),
        ),
      ),
    );
  }

  /// Time, "bearbeitet" and, on own messages, the send / read state.
  Widget _status({bool onPicture = false}) {
    final muted = onPicture
        ? Colors.white
        : (own ? const Color(0xE0FFFFFF) : const Color(0xA8FFFFFF));
    final children = <Widget>[];
    if (msg['edited'] == true || msg['edited_at'] != null) {
      children.add(Text('bearbeitet  ',
          style: TextStyle(color: muted, fontSize: 12, height: 1.2)));
    }
    children.add(Text(
      timeText ?? clock(msg['timestamp'] ?? msg['created_at']),
      style: TextStyle(
        color: muted,
        fontSize: 12,
        height: 1.2,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ));
    if (own) {
      children.add(const SizedBox(width: 4));
      if (msg['is_pending'] == true) {
        children.add(Icon(Icons.access_time_rounded,
            size: 13, color: muted, semanticLabel: 'wird gesendet'));
      } else if (msg['tick'] == 'sent') {
        // Direct messages also know whether the other phone has them.
        children.add(Icon(Icons.check_rounded,
            size: 15, color: muted, semanticLabel: 'gesendet'));
      } else if (msg['tick'] == 'got') {
        children.add(Icon(Icons.done_all,
            size: 15, color: muted, semanticLabel: 'zugestellt'));
      } else {
        final read =
            msg['tick'] == 'read' || readersOf(msg, ownUserId) > 0;
        children.add(Icon(Icons.done_all,
            size: 15,
            color: read ? style.nameColor : muted,
            semanticLabel: read ? 'gelesen' : 'gesendet'));
      }
    }
    final row = Row(mainAxisSize: MainAxisSize.min, children: children);
    if (!onPicture) return row;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: row,
    );
  }

  Widget _nameLine(String name, String? senderId) => Padding(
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
                  fontSize: 13.5,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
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
      );

  @override
  Widget build(BuildContext context) {
    final name = chatSenderLabel(msg['username']);
    final senderId = (msg['user_id'] ?? msg['userId'])?.toString();
    final radius = style.bubbleRadius(own: own, grouped: grouped);
    final hasQuote = msg['reply_to_id']?.toString().isNotEmpty ?? false;
    final showAvatar = groupedNext == null ? !grouped : !groupedNext!;

    final type = mediaTypeOf(msg);
    final url = mediaUrlOf(msg);
    final text = (msg['message'] ?? msg['content'] ?? '').toString();
    final isVoice = type == 'voice' && url != null;
    final isImage = (type == 'image' || type == 'gif') && url != null;
    final tool =
        isVoice || isImage ? null : chatToolCard(
            msg, style.key == 'neutral' ? 'materie' : style.key, style.accent);
    final isText = !isVoice && !isImage && tool == null;
    final status = _status();

    // Inside a picture bubble the name and the quote keep the text inset.
    final inset =
        isImage ? const EdgeInsets.fromLTRB(8, 4, 8, 0) : EdgeInsets.zero;
    final children = <Widget>[
      if (!own && !grouped && showName)
        Padding(padding: inset, child: _nameLine(name, senderId)),
      if (hasQuote)
        Padding(
          padding: inset,
          child: ChatReplyQuote(
            style: style,
            senderName: msg['reply_to_sender_name']?.toString(),
            content: msg['reply_to_content']?.toString(),
            onTap: onQuoteTap,
          ),
        ),
    ];
    Widget? overlayStatus;
    if (isText) {
      final base = TextStyle(
        color: bodyColor,
        fontSize: 16 * textScale,
        height: 1.38,
      );
      // An invisible copy of the status keeps room at the end of the last
      // line; the visible status is laid over it, bottom right.
      children.add(Text.rich(TextSpan(children: [
        ...ChatMarkdownText.buildSpans(text, base),
        WidgetSpan(
          alignment: PlaceholderAlignment.bottom,
          child: ExcludeSemantics(
            child: Opacity(
              opacity: 0,
              child: Padding(
                padding: const EdgeInsets.only(left: 10),
                child: status,
              ),
            ),
          ),
        ),
      ])));
      overlayStatus = status;
    } else if (isImage) {
      children.add(Stack(children: [
        _image(context, url!),
        Positioned(right: 6, bottom: 6, child: _status(onPicture: true)),
      ]));
    } else {
      children.add(isVoice
          ? ChatVoicePlayer(
              audioUrl: url!,
              duration: Duration(seconds: voiceSecondsOf(msg)),
              // On the tinted own bubble the light name colour stands out.
              accentColor: own ? style.nameColor : style.accent,
              wave: msg['wave']?.toString(),
              queue: voiceQueue,
              queueId: msg['id']?.toString(),
              onDone: onVoiceDone,
            )
          : tool!);
      if (isVoice && voiceFooter != null) children.add(voiceFooter!);
      children.add(const SizedBox(height: 4));
      children.add(Align(alignment: Alignment.bottomRight, child: status));
    }

    Widget body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
    if (overlayStatus != null) {
      body = Stack(children: [
        body,
        Positioned(right: 0, bottom: 1, child: overlayStatus),
      ]);
    }

    final borderColor = highlighted
        ? style.nameColor
        : (own
            ? (style.ownBorder?.withValues(alpha: 0.45) ??
                Colors.white.withValues(alpha: 0.10))
            : Colors.white.withValues(alpha: 0.08));

    final bubble = AnimatedContainer(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
      // Pictures fill the bubble up to a thin frame.
      padding: isImage
          ? const EdgeInsets.all(4)
          : EdgeInsets.fromLTRB(12, compact ? 6 : 8, 12, compact ? 5 : 7),
      decoration: BoxDecoration(
        gradient: own
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: style.ownBubble,
              )
            : null,
        color: own ? null : style.otherBubble,
        borderRadius: radius,
        border: Border.all(color: borderColor, width: highlighted ? 1.5 : 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x47000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: body,
    );

    final groupGap = compact ? 6.0 : 10.0;
    return Padding(
      padding: EdgeInsets.only(
        left: own ? 48 : 6,
        right: own ? ownInset : (onModerate != null ? 0 : 40),
        top: grouped ? 2 : groupGap,
      ),
      child: LayoutBuilder(builder: (context, box) {
        // Same width as before the avatar moved: measured on the whole row.
        final maxW = maxBubbleWidth(box.maxWidth);
        final row = Row(
          mainAxisAlignment:
              own ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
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
            if (!own && onModerate != null)
              SizedBox(
                width: 40,
                height: 36,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  tooltip: 'Moderation',
                  onPressed: onModerate,
                  icon: const Icon(Icons.shield_outlined,
                      size: 18, color: Color(0xB3EBBE3A)),
                ),
              ),
          ],
        );
        if (own) return row;
        // The avatar hangs next to the bottom of the bubble and never makes
        // a short bubble taller; its touch area reaches a little beyond.
        final pad =
            avatarSlot > avatarSize ? (avatarSlot - avatarSize) / 2 : 0.0;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: avatarSlot + 4),
              child: row,
            ),
            if (showAvatar)
              Positioned(
                left: onAvatarTap == null ? pad : 0,
                bottom: onAvatarTap == null ? 0 : -pad,
                child: ChatAvatar(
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
                ),
              ),
          ],
        );
      }),
    );
  }
}
