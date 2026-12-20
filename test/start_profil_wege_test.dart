// Findings of the role test: all videos, push switches, birth data, queued
// messages.
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/models/energie_profile.dart';
import 'package:weltenbibliothek/screens/shared/profile_editor_input.dart';
import 'package:weltenbibliothek/services/archive_video_service.dart';
import 'package:weltenbibliothek/services/cloudflare_api_service.dart';
import 'package:weltenbibliothek/services/offline_sync_service.dart';
import 'package:weltenbibliothek/services/profile_sync_service.dart';
import 'package:weltenbibliothek/services/push_preferences_service.dart';

EnergieProfile _profile({bool known = true, String? birthLast}) =>
    EnergieProfile(
      username: 'stern',
      firstName: 'Anna',
      lastName: 'Berg',
      birthDate: DateTime(1990, 5, 1),
      birthDateKnown: known,
      birthPlace: 'Wien',
      birthTime: '09:05',
      birthLastName: birthLast,
    );

void main() {
  group('archive videos', () {
    Future<List<int>> Function(int, int) source(int count, List<int> starts) =>
        (from, to) async {
          starts.add(from);
          return [for (var i = from; i <= to && i < count; i++) i];
        };

    test('all pages are loaded, each video once', () async {
      final starts = <int>[];
      final all =
          await ArchiveVideoService.allPages(source(518, starts), size: 200);
      expect(all, [for (var i = 0; i < 518; i++) i]);
      expect(starts, [0, 200, 400]);
    });

    test('a later page that fails keeps the earlier ones', () async {
      final all = await ArchiveVideoService.allPages<int>(
          (from, to) async => from == 0 ? [1, 2] : throw Exception('weg'),
          size: 2);
      expect(all, [1, 2]);
      await expectLater(
          ArchiveVideoService.allPages<int>(
              (from, to) async => throw Exception('weg')),
          throwsException);
    });
  });

  test('switched off kinds are listed for the server', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final p = PushPreferencesService.instance;
    expect(p.serverDisabledTypes, isEmpty);
    await p.setMention(false);
    expect(p.serverDisabledTypes, ['mention', 'chat_mention']);
    await p.setMaster(false);
    expect(p.serverDisabledTypes, PushPreferencesService.serverTypes);
    await p.setMaster(true);
    await p.setMention(true);
    expect(p.serverDisabledTypes, isEmpty);
  });

  group('birth data', () {
    test('a missing date is never sent', () {
      final fields = ProfileSyncService.energieFields(_profile(known: false));
      expect(fields.containsKey('birth_date'), isFalse);
      expect(ProfileSyncService.energieFields(_profile())['birth_date'],
          '1990-05-01');
    });

    test('a row without a date stays without one', () {
      final p = ProfileSyncService.energieFromRow({'username': 'stern'});
      expect(p.birthDateKnown, isFalse);
      expect(ProfileSyncService.energieFields(p).containsKey('birth_date'),
          isFalse);
    });

    test('birth names go there and back', () {
      final fields =
          ProfileSyncService.energieFields(_profile(birthLast: 'Tal'));
      expect(fields['birth_last_name'], 'Tal');
      expect(fields['birth_time'], '09:05:00');
      expect(ProfileSyncService.energieFromRow(fields).birthLastName, 'Tal');
    });

    test('only a saved form empties fields on the server', () {
      final quiet = ProfileSyncService.energieFields(_profile());
      expect(quiet.containsKey('birth_latitude'), isFalse);
      final saved =
          ProfileSyncService.energieFields(_profile(), clearEmpty: true);
      expect(saved.containsKey('birth_latitude'), isTrue);
      expect(saved['birth_latitude'], isNull);
    });

    test('times of birth are read strictly', () {
      expect(parseBirthTime('14:30'), '14:30');
      expect(parseBirthTime(' 9.05 '), '09:05');
      expect(parseBirthTime('14:30:00'), '14:30');
      expect(parseBirthTime('25:00'), isNull);
      expect(parseBirthTime('mittags'), isNull);
    });
  });

  group('queued messages', () {
    test('only a clear no of the server is final', () {
      bool end(Object e) => OfflineSyncService.isFinalRefusal(e);
      expect(end(const ChatSendRefused('gesperrt', 403)), isTrue);
      expect(end(Exception('Edit fehlgeschlagen (404)')), isTrue);
      expect(end(const ChatSendRefused('zu schnell', 429)), isFalse);
      expect(end(const ChatSendRefused('abgemeldet', 401)), isFalse);
      expect(end(Exception('Edit fehlgeschlagen (503)')), isFalse);
      expect(end(http.ClientException('weg')), isFalse);
    });

    test('a message waits for days, not for three attempts', () {
      final queued = DateTime(2026, 12, 1, 8);
      expect(
          OfflineSyncService.isExpired(
              queued, queued.add(const Duration(days: 6))),
          isFalse);
      expect(
          OfflineSyncService.isExpired(
              queued, queued.add(const Duration(days: 8))),
          isTrue);
    });

    test('a message that arrived after all is not sent twice', () {
      final queued = DateTime.utc(2026, 12, 1, 8);
      bool there(List<Map<String, dynamic>> m) =>
          OfflineSyncService.alreadyDelivered(m,
              userId: 'u1', text: 'Hallo', queued: queued);
      Map<String, dynamic> row(String user, String at) =>
          {'user_id': user, 'message': 'Hallo', 'created_at': at};
      expect(there([row('u1', '2026-12-01T08:00:30Z')]), isTrue);
      expect(there([row('u2', '2026-12-01T08:00:30Z')]), isFalse);
      expect(there([row('u1', '2026-11-30T08:00:30Z')]), isFalse);
    });
  });
}
