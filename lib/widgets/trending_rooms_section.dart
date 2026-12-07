// The three busiest chat rooms of the last 24 hours in a world.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'wb_section_header.dart';

class TrendingRoom {
  final String roomId;
  final int messageCount;
  final String? lastMessage;
  final String? lastUsername;
  const TrendingRoom({
    required this.roomId,
    required this.messageCount,
    this.lastMessage,
    this.lastUsername,
  });
}

class TrendingRoomsSection extends StatefulWidget {
  final String realm;

  /// Heading, shown only when there are rooms.
  final String title;
  final Color accent;
  final String Function(String roomId) roomName;
  final void Function(String roomId) onRoomTap;

  const TrendingRoomsSection({
    super.key,
    required this.realm,
    required this.title,
    required this.accent,
    required this.roomName,
    required this.onRoomTap,
  });

  @override
  State<TrendingRoomsSection> createState() => _TrendingRoomsSectionState();
}

class _TrendingRoomsSectionState extends State<TrendingRoomsSection> {
  List<TrendingRoom> _rooms = const [];
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _load();
    _refreshTimer = Timer.periodic(const Duration(minutes: 3), (_) => _load());
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final since = DateTime.now()
          .subtract(const Duration(hours: 24))
          .toUtc()
          .toIso8601String();
      final res = await Supabase.instance.client
          .from('chat_messages')
          .select('room_id,message,username,created_at')
          .like('room_id', '${widget.realm}-%')
          .gte('created_at', since)
          .order('created_at', ascending: false)
          .limit(300)
          .timeout(const Duration(seconds: 5));

      final byRoom = <String, List<Map<String, dynamic>>>{};
      for (final row in (res as List)) {
        final m = Map<String, dynamic>.from(row as Map);
        final r = (m['room_id'] as String?) ?? '';
        if (r.isEmpty) continue;
        byRoom.putIfAbsent(r, () => []).add(m);
      }

      final list = byRoom.entries
          .map((e) => TrendingRoom(
                roomId: e.key,
                messageCount: e.value.length,
                lastMessage: e.value.first['message'] as String?,
                lastUsername: e.value.first['username'] as String?,
              ))
          .toList()
        ..sort((a, b) => b.messageCount.compareTo(a.messageCount));

      if (mounted) setState(() => _rooms = list.take(3).toList());
    } catch (_) {
      // The section stays hidden.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_rooms.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WbSectionHeader(label: widget.title),
        for (final r in _rooms)
          InkWell(
            onTap: () => widget.onRoomTap(r.roomId),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.forum_outlined, color: widget.accent, size: 22),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.roomName(r.roomId),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          [
                            if ((r.lastUsername ?? '').isNotEmpty)
                              r.lastUsername!,
                            if ((r.lastMessage ?? '').isNotEmpty)
                              r.lastMessage!,
                          ].join(': '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    r.messageCount == 1
                        ? '1 Nachricht'
                        : '${r.messageCount} Nachrichten',
                    style: const TextStyle(color: Colors.white60, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
