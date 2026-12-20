// What the team can do to a person from the chat or the live: close areas
// for a while, open them again, pin messages. Every call carries the signed
// team proof and is checked by the worker (role and rank).
library;

import 'admin_api_client.dart';

/// An area closed for a person.
class ActiveBlock {
  const ActiveBlock(this.scope, {this.until, this.reason = ''});

  final String scope;

  /// Null = for good.
  final DateTime? until;
  final String reason;

  static List<ActiveBlock> parse(Map<String, dynamic> data, DateTime now) {
    final rows = data['restrictions'];
    if (rows is! List) return const [];
    final out = <ActiveBlock>[];
    for (final r in rows) {
      if (r is! Map) continue;
      final scope = r['scope']?.toString() ?? '';
      if (scope.isEmpty) continue;
      final until = r['is_permanent'] == true
          ? null
          : DateTime.tryParse(r['expires_at']?.toString() ?? '');
      if (until != null && !until.isAfter(now)) continue;
      out.add(ActiveBlock(scope,
          until: until?.toLocal(), reason: r['reason']?.toString() ?? ''));
    }
    return out;
  }
}

/// Areas offered next to a message or a person in the live.
const Map<String, String> moderationAreas = {
  'chat': 'Chat',
  'livestream': 'Livestream',
  'direct_messages': 'Private Räume und Anrufe',
  'all': 'Ganze App',
};

/// Every area a block can have, as it is named for people.
const Map<String, String> blockAreaNames = {
  ...moderationAreas,
  'shadow_mute': 'Still stumm',
  'create_articles': 'Beiträge schreiben',
  'create_pins': 'Orte eintragen',
  'comment': 'Kommentieren',
  'earn_xp': 'Punkte sammeln',
  'spirit_tools': 'Werkzeuge der Energie',
  'research_tools': 'Recherche-Werkzeuge',
};

/// Hours per choice; 0 = for good.
const Map<int, String> moderationTimes = {
  1: '1 Stunde',
  24: '24 Stunden',
  168: '7 Tage',
  0: 'Dauerhaft',
};

final RegExp _accountId = RegExp(
    r'^([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}|user_[\w-]+)$',
    caseSensitive: false);

/// Account id behind a chat user id or a live identity; null for guests
/// without an account.
String? moderationAccountId(String? identity) {
  var id = (identity ?? '').trim();
  if (id.startsWith('anon-')) id = id.substring(5);
  return _accountId.hasMatch(id) ? id : null;
}

class ModerationActions {
  const ModerationActions();

  /// The chat knows the sign-in, the admin area the profile ([isProfileId]).
  Future<List<ActiveBlock>> blocksOf(String accountId,
      {bool isProfileId = false}) async {
    final data = await AdminApiClient.instance
        .getJson('/api/admin/users/$accountId/restrictions'
            '${isProfileId ? '' : '?uid=1'}');
    return ActiveBlock.parse(data, DateTime.now());
  }

  /// Null = done, otherwise the reason in one sentence.
  Future<String?> block(String accountId, List<String> scopes,
          {required int hours, required String reason}) =>
      _post('/api/admin/users/$accountId/restrict?uid=1', {
        'scopes': scopes,
        'duration_h': hours,
        'reason': reason.trim().isEmpty ? 'Regelverstoß' : reason.trim(),
      });

  Future<String?> unblock(String accountId, String scope,
          {bool isProfileId = false}) =>
      _post(
          '/api/admin/users/$accountId/unrestrict'
          '${isProfileId ? '' : '?uid=1'}',
          {
            'scopes': [scope],
          });

  /// Another end or reason for a running block. [until] null = for good;
  /// with [keepEnd] only the reason changes.
  Future<String?> changeBlock(String accountId, String scope,
          {DateTime? until,
          bool keepEnd = false,
          String reason = '',
          bool isProfileId = false}) =>
      _post(
          '/api/admin/users/$accountId/block-change'
          '${isProfileId ? '' : '?uid=1'}',
          {
            'scope': scope,
            if (!keepEnd && until == null) 'permanent': true,
            if (!keepEnd && until != null)
              'expires_at': until.toUtc().toIso8601String(),
            if (reason.trim().isNotEmpty) 'reason': reason.trim(),
          });

  Future<String?> pin(String roomId, String messageId, String preview) => _post(
      '/api/moderation/pin',
      {'room_id': roomId, 'message_id': messageId, 'preview': preview});

  Future<String?> unpin(String roomId, String messageId) => _post(
      '/api/moderation/pin',
      {'room_id': roomId, 'message_id': messageId, 'off': true});

  Future<String?> _post(String path, Map<String, dynamic> body) async {
    try {
      final data = await AdminApiClient.instance.postJson(path, body: body);
      AdminApiClient.instance.invalidateCache('/api/admin/users');
      return data['success'] == true
          ? null
          : 'Das hat nicht geklappt. Bitte gleich noch einmal.';
    } on AdminApiException catch (e) {
      return e.grund;
    } catch (_) {
      return 'Keine Verbindung. Bitte gleich noch einmal.';
    }
  }
}
