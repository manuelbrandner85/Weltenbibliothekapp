import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

/// Static helper that turns next-session metadata into a user-friendly
/// German label such as "heute 20:00" or "Sa, 25.5. um 14:00".
class LiveScheduleHint {
  /// Returns a formatted hint or `null` when no session is scheduled.
  ///
  /// - `null` when [when] or [topic] is `null`/empty.
  /// - "heute HH:mm" when [when] is on the same calendar day.
  /// - "morgen HH:mm" when [when] is on the following day.
  /// - "Wd, d.M. um HH:mm" otherwise (e.g. "Sa, 25.5. um 14:00").
  static String? formatNextSession({DateTime? when, String? topic}) {
    if (when == null) return null;
    if (topic == null || topic.trim().isEmpty) return null;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(when.year, when.month, when.day);
    final deltaDays = target.difference(today).inDays;

    final hh = when.hour.toString().padLeft(2, '0');
    final mm = when.minute.toString().padLeft(2, '0');

    if (deltaDays == 0) return 'heute $hh:$mm';
    if (deltaDays == 1) return 'morgen $hh:$mm';

    const weekdays = <String>['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
    final wd = weekdays[(when.weekday - 1).clamp(0, 6)];
    return '$wd, ${when.day}.${when.month}. um $hh:$mm';
  }
}

/// Quiet line above a chat: next talk, start a live talk, date, recordings.
class LiveChatHero extends StatelessWidget {
  const LiveChatHero({
    super.key,
    required this.world,
    required this.onStartLive,
    required this.onSeeReplays,
    required this.onSchedule,
    this.scheduledTopic,
    this.scheduledAt,
  });

  final String world;
  final VoidCallback onStartLive;
  final VoidCallback onSeeReplays;
  final VoidCallback onSchedule;
  final String? scheduledTopic;
  final DateTime? scheduledAt;

  @override
  Widget build(BuildContext context) {
    final hint = LiveScheduleHint.formatNextSession(
      when: scheduledAt,
      topic: scheduledTopic,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hint != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Nächster Live-Talk $hint: $scheduledTopic',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          Wrap(
            children: [
              _action('Live starten', onStartLive),
              _action(hint == null ? 'Termin' : 'Termin ändern', onSchedule),
              _action('Aufzeichnungen', onSeeReplays),
            ],
          ),
        ],
      ),
    );
  }

  Widget _action(String label, VoidCallback onTap) => TextButton(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          minimumSize: const Size(44, 44),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        onPressed: onTap,
        child: Text(label),
      );
}
