import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthChangeEvent;
import 'package:weltenbibliothek/core/chat_time_format.dart';
import 'package:weltenbibliothek/models/admin_action.dart';
import 'package:weltenbibliothek/services/admin_action_service.dart';
import 'package:weltenbibliothek/services/anonymous_cloud_sync_service.dart';
import 'package:weltenbibliothek/services/backend_health_service.dart';
import 'package:weltenbibliothek/services/gamification_service.dart';
import 'package:weltenbibliothek/services/offline_sync_service.dart';
import 'package:weltenbibliothek/services/points_service.dart';
import 'package:weltenbibliothek/services/push_notification_manager_io.dart'
    show shouldRegisterOnAuthEvent;

void main() {
  group('level rewards', () {
    test('every level crossed is rewarded, none twice', () {
      expect(GamificationService.levelsCrossed(3, 6), [4, 5, 6]);
      expect(GamificationService.levelsCrossed(4, 4), isEmpty);
      expect(GamificationService.levelsCrossed(6, 3), isEmpty);
    });

    test('titles use the real worlds in German', () {
      expect(GamificationService.levelTitle('materie', 5), 'Adept der Materie');
      expect(GamificationService.levelTitle('vorhang', 10),
          'Experte des Vorhangs');
      expect(GamificationService.levelTitle('ursprung', 20),
          'Meister des Ursprungs');
      expect(GamificationService.levelTitle('energie', 50),
          'Großmeister der Energie');
    });
  });

  group('points drift', () {
    test('local level follows what the server counted', () {
      expect(PointsService.localCorrection(sent: 10, added: 10), 0);
      expect(PointsService.localCorrection(sent: 10, added: 0), -10);
      expect(PointsService.localCorrection(sent: 10, added: 4), -6);
      expect(PointsService.localCorrection(sent: 5, added: 8), 0);
    });
  });

  group('offline chat owner', () {
    test('auth uid and app id both identify the owner', () {
      expect(
          OfflineSyncService.ownerMatches(
              owner: 'uuid-1', authUid: 'uuid-1', appUserId: 'user_1'),
          isTrue);
      expect(
          OfflineSyncService.ownerMatches(
              owner: 'user_1', authUid: 'uuid-1', appUserId: 'user_1'),
          isTrue);
      expect(
          OfflineSyncService.ownerMatches(
              owner: 'user_2', authUid: 'uuid-1', appUserId: 'user_1'),
          isFalse);
      expect(
          OfflineSyncService.ownerMatches(
              owner: '', authUid: '', appUserId: ''),
          isFalse);
    });
  });

  group('random codes', () {
    test('same alphabet and length, not a repeated pattern', () {
      final r = Random(7);
      final a = AnonymousCloudSyncService.generateRandomString(8, r);
      final b = AnonymousCloudSyncService.generateRandomString(8, r);
      expect(a.length, 8);
      expect(RegExp(r'^[a-z0-9]{8}$').hasMatch(a), isTrue);
      expect(a, isNot(b));
    });
  });

  group('ban check without network', () {
    final now = DateTime.utc(2026, 12, 19, 12);
    UserBanInfo ban({DateTime? expires, bool permanent = false}) =>
        UserBanInfo(
          userId: 'u',
          username: 'u',
          adminId: 'a',
          adminUsername: 'a',
          bannedAt: now,
          expiresAt: expires,
          isPermanent: permanent,
        );

    test('uses the cached ban', () {
      expect(
          AdminActionService.banStateOnError(
              cachedBan: ban(permanent: true),
              lastKnownBanned: null,
              failClosed: false,
              now: now),
          isTrue);
      expect(
          AdminActionService.banStateOnError(
              cachedBan: ban(expires: now.subtract(const Duration(hours: 1))),
              lastKnownBanned: null,
              failClosed: true,
              now: now),
          isFalse);
    });

    test('never a blind "not banned"', () {
      expect(
          AdminActionService.banStateOnError(
              cachedBan: null,
              lastKnownBanned: null,
              failClosed: true,
              now: now),
          isTrue);
      expect(
          AdminActionService.banStateOnError(
              cachedBan: null,
              lastKnownBanned: false,
              failClosed: true,
              now: now),
          isFalse);
    });
  });

  test('health probe: server errors count as down', () {
    expect(BackendHealthService.isReachableStatus(200), isTrue);
    expect(BackendHealthService.isReachableStatus(404), isTrue);
    expect(BackendHealthService.isReachableStatus(500), isFalse);
    expect(BackendHealthService.isReachableStatus(503), isFalse);
  });

  test('push registers only on sign-in or user change', () {
    expect(shouldRegisterOnAuthEvent(AuthChangeEvent.signedIn), isTrue);
    expect(shouldRegisterOnAuthEvent(AuthChangeEvent.userUpdated), isTrue);
    expect(shouldRegisterOnAuthEvent(AuthChangeEvent.tokenRefreshed), isFalse);
    expect(shouldRegisterOnAuthEvent(AuthChangeEvent.initialSession), isFalse);
  });

  group('chat time', () {
    test('UTC server time is shown in local time', () {
      final local = DateTime(2026, 12, 17, 9, 5);
      final raw = local.toUtc().toIso8601String();
      expect(formatChatTime(raw, now: DateTime(2026, 12, 19, 12)), '17.12. 9:05');
      expect(parseChatTimestamp(raw)!.isUtc, isFalse);
      expect(parseChatTimestamp(raw)!.hour, 9);
    });

    test('recent messages show relative time', () {
      final now = DateTime(2026, 12, 19, 12);
      final raw = now
          .subtract(const Duration(minutes: 5))
          .toUtc()
          .toIso8601String();
      expect(formatChatTime(raw, now: now), '5m');
      expect(formatChatTime(null), '');
      expect(formatChatTime('kaputt'), '');
    });
  });
}
