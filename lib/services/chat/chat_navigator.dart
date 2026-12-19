// Finds things in the messages of a chat: mentions of me, answers to me,
// the first message after a time, pictures, voice messages and links.
// Pure functions, used by the chat compass sheet.

import 'link_preview_service.dart';

/// A link found in a message.
class ChatLinkHit {
  const ChatLinkHit(this.url, this.message);
  final String url;
  final Map<String, dynamic> message;
}

class ChatNavigator {
  ChatNavigator._();

  static String textOf(Map<String, dynamic> m) =>
      (m['message'] ?? m['content'] ?? '').toString();

  static DateTime? timeOf(Map<String, dynamic> m) {
    final raw = m['timestamp'] ?? m['created_at'];
    if (raw is DateTime) return raw;
    if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
    return DateTime.tryParse(raw?.toString() ?? '');
  }

  static String _type(Map<String, dynamic> m) =>
      (m['mediaType'] ?? m['message_type'] ?? '').toString();

  static String? _url(Map<String, dynamic> m) {
    final u = (m['mediaUrl'] ?? m['media_url'])?.toString();
    return (u == null || u.isEmpty) ? null : u;
  }

  /// Messages of others that name me with @name (newest first).
  static List<Map<String, dynamic>> mentionsOf(
      List<Map<String, dynamic>> messages, String username) {
    final me = username.trim().toLowerCase();
    if (me.isEmpty) return const [];
    final re = RegExp('@${RegExp.escape(me)}(?![\\w])', caseSensitive: false);
    return messages.reversed
        .where((m) =>
            (m['username']?.toString().toLowerCase() ?? '') != me &&
            re.hasMatch(textOf(m)))
        .toList();
  }

  /// Answers of others to my messages (newest first).
  static List<Map<String, dynamic>> repliesTo(
      List<Map<String, dynamic>> messages, String username) {
    final me = username.trim().toLowerCase();
    if (me.isEmpty) return const [];
    return messages.reversed
        .where((m) =>
            (m['reply_to_sender_name']?.toString().trim().toLowerCase() ??
                    '') ==
                me &&
            (m['username']?.toString().toLowerCase() ?? '') != me)
        .toList();
  }

  /// First message at or after [time], or null.
  static Map<String, dynamic>? firstAfter(
      List<Map<String, dynamic>> messages, DateTime time) {
    for (final m in messages) {
      final t = timeOf(m);
      if (t != null && !t.isBefore(time)) return m;
    }
    return null;
  }

  /// Original of an answer, when it is still in the chat.
  static Map<String, dynamic>? originalOf(
      List<Map<String, dynamic>> messages, Map<String, dynamic> answer) {
    final id = answer['reply_to_id']?.toString() ?? '';
    if (id.isEmpty) return null;
    for (final m in messages) {
      if (m['id']?.toString() == id) return m;
    }
    return null;
  }

  static List<Map<String, dynamic>> imagesOf(
          List<Map<String, dynamic>> messages) =>
      messages.reversed
          .where((m) => _type(m) == 'image' && _url(m) != null)
          .toList();

  static List<Map<String, dynamic>> voicesOf(
          List<Map<String, dynamic>> messages) =>
      messages.reversed
          .where((m) => _type(m) == 'voice' && _url(m) != null)
          .toList();

  static List<ChatLinkHit> linksOf(List<Map<String, dynamic>> messages) {
    final out = <ChatLinkHit>[];
    final seen = <String>{};
    for (final m in messages.reversed) {
      if (_type(m) == 'image' || _type(m) == 'voice') continue;
      for (final u in LinkPreviewService.allUrls(textOf(m))) {
        if (seen.add(u)) out.add(ChatLinkHit(u, m));
      }
    }
    return out;
  }
}
