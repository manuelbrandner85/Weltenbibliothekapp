// Newer calls of the admin area. Everything here throws when it fails
// (AdminApiException carries the reason), so a screen can show an error
// instead of an empty list or a success that never happened.
import 'admin_api_client.dart';

/// One page of a longer list.
class AdminPage {
  final List<Map<String, dynamic>> rows;
  final bool hasMore;
  const AdminPage(this.rows, this.hasMore);
}

class AdminDashboardApi {
  AdminDashboardApi._();

  static AdminApiClient get _c => AdminApiClient.instance;

  static List<Map<String, dynamic>> _rows(dynamic v) => [
        if (v is List)
          for (final e in v)
            if (e is Map) Map<String, dynamic>.from(e),
      ];

  static int _int(dynamic v) => v is num ? v.toInt() : 0;

  static String _query(Map<String, String> q) => Uri(queryParameters: q).query;

  /// Errors of the phones, the most frequent first: {total, groups}.
  static Future<Map<String, dynamic>> appErrors(int days) async {
    final res = await _c.getJson('/api/admin/app-errors?days=$days');
    return {'total': _int(res['total']), 'groups': _rows(res['groups'])};
  }

  // ── Chat supervision ─────────────────────────────────────────────────────

  /// Messages of one room, newest first. [before] = time of the oldest shown.
  static Future<AdminPage> chatMessages(String room,
      {String? before, String query = '', int limit = 50}) async {
    final res = await _c.getJson('/api/admin/chat-messages?${_query({
          'room': room,
          'limit': '$limit',
          if (before != null) 'before': before,
          if (query.isNotEmpty) 'q': query,
        })}');
    return AdminPage(_rows(res['messages']), res['has_more'] == true);
  }

  /// Closes the chat for a person for [hours]. [signInId]: the id is the one
  /// of the sign-in (chat messages), not the one of the profile.
  static Future<void> mute(String userId,
      {required String reason, int hours = 24, bool signInId = false}) async {
    await _c.postJson(
        '/api/admin/users/${Uri.encodeComponent(userId)}/mute'
        '${signInId ? '?uid=1' : ''}',
        body: {'reason': reason, 'duration_h': hours});
    _c.invalidateCache('/api/admin/users');
  }

  // ── Members ──────────────────────────────────────────────────────────────

  /// Answer: warned, banned, failed (list), total.
  static Future<Map<String, dynamic>> warnMany(
      List<String> ids, String reason) async {
    final res = await _c.postJson('/api/admin/users/bulk-warn',
        body: {'user_ids': ids, 'reason': reason},
        timeout: const Duration(seconds: 60));
    _c.invalidateCache('/api/admin/users');
    return res;
  }

  static Future<List<Map<String, dynamic>>> accountRequests() async =>
      _rows((await _c
          .getJson('/api/admin/account-requests?status=pending'))['requests']);

  static Future<List<Map<String, dynamic>>> lockedNames() async =>
      _rows((await _c.getJson('/api/admin/deleted-identities'))['identities']);

  // ── Reports ──────────────────────────────────────────────────────────────

  /// Deletes exactly what the filter shows and returns how many that were.
  static Future<int> clearReports(
      {required String status, required String type}) async {
    final res = await _c.deleteJson('/api/admin/reports?${_query({
          'all': 'true',
          'status': status,
          'type': type,
        })}');
    return _int(res['deleted']);
  }

  // ── Log ──────────────────────────────────────────────────────────────────

  static Future<AdminPage> log({String? before, int limit = 200}) async {
    final res = await _c.getJson('/api/admin/audit/all?${_query({
          'limit': '$limit',
          if (before != null) 'before': before,
        })}');
    return AdminPage(_rows(res['logs']), res['has_more'] == true);
  }

  static Future<void> undo(String entryId) =>
      _c.postJson('/api/admin/audit-log/$entryId/undo', body: {});

  // ── Messages to members ──────────────────────────────────────────────────

  /// How many people a message to [target] would reach. Sends nothing.
  static Future<int> countRecipients(String target,
      {required String title, required String body}) async {
    final res = await _c.postJson('/api/admin/push/broadcast', body: {
      'target': target,
      'title': title,
      'body': body,
      'dry_run': true,
    });
    return _int(res['recipients']);
  }

  /// Creates a planned message, or changes it when [id] is given.
  static Future<void> saveAnnouncement(Map<String, dynamic> fields,
      {String? id}) async {
    if (id == null) {
      await _c.postJson('/api/admin/announcements', body: fields);
    } else {
      await _c.patchJson('/api/admin/announcements/$id', body: fields);
    }
  }

  // ── App update settings ──────────────────────────────────────────────────

  static Future<void> saveAppConfig(
          String platform, Map<String, dynamic> changes) =>
      _c.patchJson('/api/admin/app-config',
          body: {'platform': platform, ...changes});

  // ── Articles ─────────────────────────────────────────────────────────────

  static Future<void> updateArticle(String id, Map<String, dynamic> fields) =>
      _c.patchJson('/api/admin/articles/$id', body: fields);

  static Future<void> deleteArticle(String id) =>
      _c.deleteJson('/api/admin/content/all/$id');

  /// Free pictures of Wikimedia Commons with their credit line.
  static Future<List<Map<String, dynamic>>> articleImages(String query) async =>
      _rows((await _c.getJson(
          '/api/admin/article-images?${_query({'q': query})}'))['images']);

  // ── Livestreams ──────────────────────────────────────────────────────────

  static Future<List<Map<String, dynamic>>> lives() async =>
      _rows((await _c.getJson('/api/admin/lives'))['lives']);

  static Future<int> endLive(String room, {String reason = ''}) async {
    final res = await _c.postJson('/api/admin/lives/end',
        body: {'room': room, 'reason': reason});
    return _int(res['count']);
  }
}
