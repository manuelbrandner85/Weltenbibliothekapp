// Time helpers for chat messages.
//
// Server timestamps arrive as UTC ISO strings ("...Z" / "+00:00"). They must
// be converted to local time before showing hours, minutes or the day,
// otherwise older messages and the mentions list show UTC clock times.

/// Parses a message timestamp (ISO string, epoch millis or DateTime) and
/// returns it in local time, or null if it cannot be read.
DateTime? parseChatTimestamp(dynamic raw) {
  if (raw == null) return null;
  if (raw is DateTime) return raw.toLocal();
  if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
  if (raw is String && raw.isNotEmpty) return DateTime.tryParse(raw)?.toLocal();
  return null;
}

/// Short German label: "Jetzt", "5m", "3h" or "24.12. 9:05" (local time).
String formatChatTime(dynamic raw, {DateTime? now}) {
  final dt = parseChatTimestamp(raw);
  if (dt == null) return '';
  final diff = (now ?? DateTime.now()).difference(dt);
  if (diff.inMinutes < 1) return 'Jetzt';
  if (diff.inHours < 1) return '${diff.inMinutes}m';
  if (diff.inDays < 1) return '${diff.inHours}h';
  return '${dt.day}.${dt.month}. ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
}
