// Brings a freshly loaded page of messages together with the ones on screen.

DateTime? _time(Map<String, dynamic> m) =>
    DateTime.tryParse('${m['created_at'] ?? m['timestamp'] ?? ''}');

String _id(Map<String, dynamic> m) => '${m['id'] ?? ''}';

/// [server] holds the newest messages, oldest first. Kept from [shown]:
/// * what the person sent while the page was loading,
/// * messages still waiting to be sent,
/// * older pages, when the page was full ([limit] messages),
/// * reactions and other details the page does not carry.
/// Everything else missing on the server has been deleted.
List<Map<String, dynamic>> mergeChatMessages(
  List<Map<String, dynamic>> shown,
  List<Map<String, dynamic>> server, {
  required int limit,
  DateTime? now,
}) {
  final known = {for (final m in shown) _id(m): m};
  final ids = {for (final m in server) _id(m)};
  final first = server.isEmpty ? null : _time(server.first);
  final recent =
      (now ?? DateTime.now()).toUtc().subtract(const Duration(seconds: 30));
  final older = <Map<String, dynamic>>[];
  final newer = <Map<String, dynamic>>[];
  for (final m in shown) {
    final id = _id(m);
    if (ids.contains(id)) continue;
    final t = _time(m);
    if (m['is_pending'] == true ||
        id.startsWith('shadow-') ||
        (t != null && t.isAfter(recent))) {
      newer.add(m);
    } else if (server.length >= limit &&
        first != null &&
        t != null &&
        !t.isAfter(first)) {
      older.add(m);
    }
  }
  return [
    ...older,
    for (final m in server) {...?known[_id(m)], ...m},
    ...newer,
  ];
}

/// True when both lists show the same messages with the same text.
bool sameChatMessages(
    List<Map<String, dynamic>> a, List<Map<String, dynamic>> b) {
  if (a.length != b.length) return false;
  String text(Map<String, dynamic> m) => '${m['message'] ?? m['content']}';
  for (var i = 0; i < a.length; i++) {
    if (_id(a[i]) != _id(b[i]) || text(a[i]) != text(b[i])) return false;
  }
  return true;
}
