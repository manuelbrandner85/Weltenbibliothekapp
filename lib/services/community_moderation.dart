// Reports about comments, and what the team may remove below and including
// posts. The worker checks the sign-in, the role and the rank.
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'admin_api_client.dart';
import 'upload_auth.dart';

class CommunityModeration {
  const CommunityModeration();

  static const _again = 'Das hat nicht geklappt. Bitte gleich noch einmal.';

  /// Null = done, otherwise the reason in one sentence.
  Future<String?> reportComment(String commentId, String reason) async {
    try {
      final r = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/moderation/report-comment'),
            headers: {
              'Content-Type': 'application/json',
              ...await identityHeaders(),
            },
            body: jsonEncode({'comment_id': commentId, 'reason': reason}),
          )
          .timeout(const Duration(seconds: 12));
      if (r.statusCode == 200) return null;
      final d = jsonDecode(utf8.decode(r.bodyBytes));
      final text = d is Map ? d['error'] : null;
      return text is String && text.isNotEmpty ? text : _again;
    } catch (_) {
      return 'Keine Verbindung. Bitte gleich noch einmal.';
    }
  }

  /// [kind] is 'post' or 'comment'. Null = done.
  Future<String?> remove(String kind, String id, String reason) async {
    try {
      final d = await AdminApiClient.instance
          .postJson('/api/moderation/remove-content', body: {
        'kind': kind,
        'id': id,
        'reason': reason,
      });
      return d['success'] == true ? null : _again;
    } on AdminApiException catch (e) {
      return e.grund;
    } catch (_) {
      return 'Keine Verbindung. Bitte gleich noch einmal.';
    }
  }
}
