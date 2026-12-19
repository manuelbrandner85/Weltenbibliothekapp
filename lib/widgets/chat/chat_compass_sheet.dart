// Chat compass: jump to mentions, answers or a time, and see all pictures,
// voice messages and links of the chat in one place. Everything in the live
// chat disappears after 6 hours, the compass says so.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../services/chat/chat_navigator.dart';
import '../voice_message_player.dart' show ChatVoicePlayer;
import 'chat_image_viewer.dart';
import 'chat_link_preview_card.dart';
import 'chat_message_bubble.dart';
import 'chat_world_style.dart';

class ChatCompassSheet extends StatelessWidget {
  const ChatCompassSheet({
    super.key,
    required this.style,
    required this.messages,
    required this.ownUsername,
    required this.onJump,
    this.lastSeen,
    this.onAppearance,
    this.onPrivateRooms,
    this.now,
  });

  final ChatWorldStyle style;
  final List<Map<String, dynamic>> messages;
  final String ownUsername;
  final void Function(Map<String, dynamic> msg) onJump;
  final DateTime? lastSeen;
  final VoidCallback? onAppearance;
  final VoidCallback? onPrivateRooms;
  final DateTime? now;

  static Future<void> show(
    BuildContext context, {
    required ChatWorldStyle style,
    required List<Map<String, dynamic>> messages,
    required String ownUsername,
    required void Function(Map<String, dynamic> msg) onJump,
    DateTime? lastSeen,
    VoidCallback? onAppearance,
    VoidCallback? onPrivateRooms,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: style.pageTone,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => FractionallySizedBox(
        heightFactor: 0.82,
        child: ChatCompassSheet(
          style: style,
          messages: List<Map<String, dynamic>>.from(messages),
          ownUsername: ownUsername,
          lastSeen: lastSeen,
          onAppearance: onAppearance == null
              ? null
              : () {
                  Navigator.of(ctx).pop();
                  onAppearance();
                },
          onPrivateRooms: onPrivateRooms == null
              ? null
              : () {
                  Navigator.of(ctx).pop();
                  onPrivateRooms();
                },
          onJump: (m) {
            Navigator.of(ctx).pop();
            onJump(m);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final images = ChatNavigator.imagesOf(messages);
    final voices = ChatNavigator.voicesOf(messages);
    final links = ChatNavigator.linksOf(messages);
    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
            child: Row(
              children: [
                Icon(Icons.explore, color: style.nameColor),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('Chat-Kompass',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Alles im Live-Chat verschwindet nach 6 Stunden.',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
          ),
          TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: style.accent,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            labelStyle:
                const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            tabs: [
              const Tab(text: 'Springen'),
              Tab(text: 'Bilder (${images.length})'),
              Tab(text: 'Sprache (${voices.length})'),
              Tab(text: 'Links (${links.length})'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _jumpTab(context),
                _imagesTab(context, images),
                _voicesTab(voices),
                _linksTab(links),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _jumpTab(BuildContext context) {
    final mentions = ChatNavigator.mentionsOf(messages, ownUsername);
    final replies = ChatNavigator.repliesTo(messages, ownUsername);
    final t = now ?? DateTime.now();
    final chips = <Widget>[
      if (messages.isNotEmpty)
        _jumpChip('Ganz nach oben', Icons.arrow_upward_rounded,
            () => onJump(messages.first)),
      if (lastSeen != null &&
          ChatNavigator.firstAfter(messages, lastSeen!) != null)
        _jumpChip('Erste neue', Icons.mark_email_unread_rounded,
            () => onJump(ChatNavigator.firstAfter(messages, lastSeen!)!)),
      for (final h in const [1, 3, 5])
        if (ChatNavigator.firstAfter(messages, t.subtract(Duration(hours: h))) !=
            null)
          _jumpChip('Vor $h Std.', Icons.schedule_rounded, () {
            onJump(ChatNavigator.firstAfter(
                messages, t.subtract(Duration(hours: h)))!);
          }),
      if (messages.isNotEmpty)
        _jumpChip('Neueste', Icons.arrow_downward_rounded,
            () => onJump(messages.last)),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        Wrap(spacing: 8, runSpacing: 8, children: chips),
        if (onAppearance != null || onPrivateRooms != null) ...[
          const SizedBox(height: 16),
          Row(children: [
            if (onAppearance != null)
              Expanded(
                child: _bigTile('Aussehen', 'Hintergrund und Schrift',
                    Icons.palette, onAppearance!),
              ),
            if (onAppearance != null && onPrivateRooms != null)
              const SizedBox(width: 10),
            if (onPrivateRooms != null)
              Expanded(
                child: _bigTile('Private Räume', 'Nur für Eingeladene',
                    Icons.lock_rounded, onPrivateRooms!),
              ),
          ]),
        ],
        const SizedBox(height: 18),
        _section('Erwähnungen von dir', mentions,
            empty: ownUsername.isEmpty
                ? 'Lege zuerst einen Namen fest.'
                : 'Niemand hat dich mit @$ownUsername erwähnt.'),
        const SizedBox(height: 12),
        _section('Antworten an dich', replies,
            empty: 'Noch keine Antworten auf deine Nachrichten.'),
      ],
    );
  }

  Widget _jumpChip(String label, IconData icon, VoidCallback onTap) =>
      ActionChip(
        avatar: Icon(icon, size: 18, color: style.nameColor),
        label: Text(label,
            style: const TextStyle(color: Colors.white, fontSize: 14)),
        backgroundColor: Colors.white.withValues(alpha: 0.07),
        side: BorderSide(color: style.accent.withValues(alpha: 0.45)),
        onPressed: onTap,
      );

  Widget _bigTile(
          String title, String text, IconData icon, VoidCallback onTap) =>
      Material(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Icon(icon, color: style.nameColor, size: 26),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700)),
                    Text(text,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ),
            ]),
          ),
        ),
      );

  Widget _section(String title, List<Map<String, dynamic>> list,
      {required String empty}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: TextStyle(
                color: style.nameColor,
                fontSize: 15,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        if (list.isEmpty)
          Text(empty,
              style: const TextStyle(color: Colors.white70, fontSize: 14))
        else
          for (final m in list.take(20))
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              onTap: () => onJump(m),
              title: Text(m['username']?.toString() ?? 'Jemand',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
              subtitle: Text(
                ChatNavigator.textOf(m),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70),
              ),
              trailing: Text(
                ChatMessageBubble.clock(m['timestamp'] ?? m['created_at']),
                style: const TextStyle(color: Colors.white70),
              ),
            ),
      ],
    );
  }

  Widget _empty(String text) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 15)),
        ),
      );

  Widget _imagesTab(BuildContext context, List<Map<String, dynamic>> images) {
    if (images.isEmpty) return _empty('Noch keine Bilder in diesem Chat.');
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 160, mainAxisSpacing: 8, crossAxisSpacing: 8),
      itemCount: images.length,
      itemBuilder: (ctx, i) {
        final m = images[i];
        final url = (m['mediaUrl'] ?? m['media_url']).toString();
        return Semantics(
          button: true,
          image: true,
          label: 'Bild von ${m['username'] ?? 'jemandem'} öffnen',
          child: GestureDetector(
            onTap: () => ChatImageViewer.open(ctx,
                imageUrl: url,
                heroTag: 'compass-$i-$url',
                accentColor: style.accent),
            onLongPress: () => onJump(m),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                memCacheWidth: 360,
                errorWidget: (_, __, ___) => Container(
                  color: Colors.white10,
                  child: const Icon(Icons.broken_image, color: Colors.white54),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _voicesTab(List<Map<String, dynamic>> voices) {
    if (voices.isEmpty) {
      return _empty('Noch keine Sprachnachrichten in diesem Chat.');
    }
    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: voices.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final m = voices[i];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text(m['username']?.toString() ?? 'Jemand',
                  style: TextStyle(
                      color: style.nameColor, fontWeight: FontWeight.w700)),
              const Spacer(),
              TextButton(
                onPressed: () => onJump(m),
                child: const Text('Im Chat zeigen'),
              ),
            ]),
            ChatVoicePlayer(
              audioUrl: (m['mediaUrl'] ?? m['media_url']).toString(),
              duration:
                  Duration(seconds: ChatMessageBubble.voiceSecondsOf(m)),
              accentColor: style.accent,
            ),
          ],
        );
      },
    );
  }

  Widget _linksTab(List<ChatLinkHit> links) {
    if (links.isEmpty) return _empty('Noch keine Links in diesem Chat.');
    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: links.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final hit = links[i];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(
                child: Text(
                  '${hit.message['username'] ?? 'Jemand'} · ${ChatMessageBubble.clock(hit.message['timestamp'] ?? hit.message['created_at'])}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ),
              TextButton(
                onPressed: () => onJump(hit.message),
                child: const Text('Im Chat zeigen'),
              ),
            ]),
            ChatLinkPreviewCard(
              url: hit.url,
              accent: style.accent,
              backgroundColor: style.otherBubble,
            ),
          ],
        );
      },
    );
  }
}
