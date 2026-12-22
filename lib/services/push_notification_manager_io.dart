/// 🔔 Push Notification Manager — High-End (FCM + In-App Polling)
///
/// High-End Features (v2):
///   • 3 Android-Channels: wb_chat (HIGH), wb_social (DEFAULT), wb_system (LOW)
///   • BigTextStyleInformation — voller Text im Expanded-View
///   • Notification-Grouping per Raum (Chat) / Typ (Social)
///   • Stabile Notification-IDs: gleicher Raum = gleicher Slot (kein Stapeln)
///   • Zusammenfassungs-Notification wenn ≥ 2 aus gleichem Raum
///   • FCM + 30s-Polling Fallback
library;

import 'dart:async';
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'calls/call_controller.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/timezone.dart' as tz;

import '../config/api_config.dart';
import 'push_preferences_service.dart';
import 'energie/klartraum_erinnerung.dart';
import 'sperrfrist_erinnerung.dart';
import 'neumond_wuensche.dart';
import 'raunacht_tagebuch.dart';
import 'spirit_erinnerung_plan.dart' show SpiritErinnerungPlan;
import 'storage_service.dart';
import 'upload_auth.dart';
import 'chat/friend_service.dart';
import 'restriction_guard.dart';

typedef DeepLinkHandler = void Function(Map<String, dynamic> data);

final FlutterLocalNotificationsPlugin _localPlugin =
    FlutterLocalNotificationsPlugin();

// ── Notification Channels ────────────────────────────────────────────────────

const _chatChannel = AndroidNotificationChannel(
  'wb_chat',
  'Chat & Erwähnungen',
  description: 'Nachrichten, Antworten und @Erwähnungen',
  importance: Importance.high,
  playSound: true,
  enableVibration: true,
);

const _socialChannel = AndroidNotificationChannel(
  'wb_social',
  'Social',
  description: 'Likes, Kommentare und neue Follower',
  importance: Importance.defaultImportance,
  playSound: true,
);

const _systemChannel = AndroidNotificationChannel(
  'wb_system',
  'System & Achievements',
  description: 'Achievements, Updates und Systembenachrichtigungen',
  importance: Importance.low,
  playSound: false,
);

// ── Hilfsfunktionen für styled NotificationDetails ───────────────────────────

NotificationDetails _chatDetails({
  required String body,
  String? groupKey,
  String? summaryText,
  bool isGroupSummary = false,
}) {
  return NotificationDetails(
    android: AndroidNotificationDetails(
      'wb_chat',
      'Chat & Erwähnungen',
      channelDescription: 'Nachrichten, Antworten und @Erwähnungen',
      importance: Importance.high,
      priority: Priority.high,
      styleInformation: BigTextStyleInformation(
        body,
        contentTitle: null,
        summaryText: summaryText,
      ),
      groupKey: groupKey,
      setAsGroupSummary: isGroupSummary,
      autoCancel: true,
      enableLights: true,
      color: const Color(0xFF7C4DFF),
    ),
    iOS: const DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      threadIdentifier: 'chat',
    ),
  );
}

NotificationDetails _socialDetails({
  required String body,
  bool isGroupSummary = false,
}) {
  return NotificationDetails(
    android: AndroidNotificationDetails(
      'wb_social',
      'Social',
      channelDescription: 'Likes, Kommentare und neue Follower',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      styleInformation: BigTextStyleInformation(body),
      groupKey: 'wb_social_group',
      setAsGroupSummary: isGroupSummary,
      autoCancel: true,
      color: const Color(0xFFE91E63),
    ),
    iOS: const DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: false,
      threadIdentifier: 'social',
    ),
  );
}

NotificationDetails _systemDetails({required String body}) {
  return NotificationDetails(
    android: AndroidNotificationDetails(
      'wb_system',
      'System & Achievements',
      channelDescription: 'Achievements, Updates und Systembenachrichtigungen',
      importance: Importance.low,
      priority: Priority.low,
      styleInformation: BigTextStyleInformation(body),
      autoCancel: true,
      color: const Color(0xFFFFC107),
    ),
    iOS: const DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: false,
      presentSound: false,
      threadIdentifier: 'system',
    ),
  );
}

// ── FCM Background Handler (Top-Level, AOT-sicher) ───────────────────────────

@pragma('vm:entry-point')
Future<void> fcmBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (e) {
    if (kDebugMode) {
      debugPrint('⚠️ fcmBackgroundHandler Firebase.initializeApp: $e');
    }
  }
  // Calls ring like a phone call, also with other pushes switched off.
  try {
    if (await handleCallPush(Map<String, dynamic>.from(message.data),
        foreground: false)) {
      return;
    }
  } catch (e) {
    if (kDebugMode) debugPrint('⚠️ fcmBackgroundHandler call: $e');
  }
  if (message.notification == null) {
    final data = message.data;
    final title = data['title']?.toString() ?? 'Weltenbibliothek';
    final body = data['body']?.toString() ?? '';
    final type = data['type']?.toString() ?? '';
    final id = type == 'dm_message'
        ? dmNoticeId('${data['chat_id']}')
        : message.messageId?.hashCode ??
            DateTime.now().millisecondsSinceEpoch.remainder(1 << 31);
    // Bundle P-E1: Type-Filter auch im Background-Handler. Vorher zeigte
    // jeder FCM-Push durch — Master-Switch / Type-Toggles wirkten nur
    // in-App. Hier nutzen wir SharedPreferences direkt (keine Singleton-
    // Verfügbarkeit im Top-Level-Handler).
    try {
      final allowed = await _isPushTypeAllowedFromPrefs(type);
      if (!allowed) {
        if (kDebugMode) {
          debugPrint('🔕 fcmBackgroundHandler: type=$type per Prefs blockiert');
        }
        return;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ Pref-Check failed (zeige trotzdem): $e');
    }
    try {
      await _localPlugin.show(
        id,
        title,
        body,
        _notifDetailsForType(type, body),
        payload: jsonEncode(data),
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ fcmBackgroundHandler localPlugin.show: $e');
      }
    }
  }
}

/// Top-level Helper für Background-Handler — checkt Master-Switch + Type
/// direkt aus SharedPreferences (PushPreferencesService-Singleton ist im
/// Background-Isolate nicht verfügbar).
Future<bool> _isPushTypeAllowedFromPrefs(String type) async {
  final prefs = await SharedPreferences.getInstance();
  // Master-Switch (default true wenn Pref nie gesetzt).
  if (!(prefs.getBool('push_pref_master') ?? true)) return false;
  // Mapping muss zu PushPreferencesService-Konstanten passen.
  String? key;
  switch (type) {
    case 'chat_message':
      key = 'push_pref_chat';
      break;
    case 'mention':
    case 'chat_mention':
      key = 'push_pref_mention';
      break;
    case 'reply':
      key = 'push_pref_reply';
      break;
    case 'like':
      key = 'push_pref_like';
      break;
    case 'comment':
    case 'message':
      key = 'push_pref_comment';
      break;
    case 'follow':
      key = 'push_pref_follow';
      break;
    case 'article':
    case 'new_article':
      key = 'push_pref_article';
      break;
    case 'achievement':
    case 'level_up':
    case 'weekly_summary':
    case 'system':
      key = 'push_pref_system';
      break;
    default:
      return true;
  }
  return prefs.getBool(key) ?? true;
}

NotificationDetails _notifDetailsForType(String type, String body) {
  switch (type) {
    case 'chat_message':
    case 'dm_message':
    case 'mention':
    case 'reply':
      return _chatDetails(body: body);
    case 'achievement':
    case 'system':
      return _systemDetails(body: body);
    default:
      return _socialDetails(body: body);
  }
}

// ── PushNotificationManager ──────────────────────────────────────────────────

/// Auth events after which the device/session must be registered again.
/// tokenRefreshed and initialSession repeat without a new user.
bool shouldRegisterOnAuthEvent(AuthChangeEvent event) =>
    event == AuthChangeEvent.signedIn || event == AuthChangeEvent.userUpdated;

class PushNotificationManager with WidgetsBindingObserver {
  PushNotificationManager._();
  static final PushNotificationManager instance = PushNotificationManager._();

  StreamSubscription<AuthState>? _authSub;
  StreamSubscription<RemoteMessage>? _fcmForegroundSub;
  StreamSubscription<RemoteMessage>? _fcmOpenedSub;
  StreamSubscription<String>? _fcmTokenSub;
  Timer? _pollTimer;
  Timer? _healthCheckTimer;
  bool _initialized = false;
  bool _firebaseReady = false;
  bool _subscribed = false;
  String? _fcmToken;
  DeepLinkHandler? _deepLinkHandler;
  // Legacy (InvisibleAuth) user ID for in-app polling fallback.
  String? _legacyUserId;

  /// Dedup-Set für Notification-IDs. Begrenzt auf [_seenIdsMax] damit es
  /// in Long-Running-Sessions nicht unbegrenzt wächst (Bundle 4.2).
  final Set<String> _seenIds = <String>{};
  static const int _seenIdsMax = 200;

  // Gruppen-Zähler: roomId/type → Anzahl angezeigter Notifications
  final Map<String, int> _groupCounts = {};

  static const Duration _pollInterval = Duration(seconds: 30);

  Future<void> init({DeepLinkHandler? onDeepLink}) async {
    if (_initialized) {
      if (onDeepLink != null) _deepLinkHandler = onDeepLink;
      return;
    }
    _initialized = true;
    _deepLinkHandler = onDeepLink;

    // Push-Filter-Preferences hydratieren (synchroner Read in _showLocal/_onFcmForeground).
    await PushPreferencesService.instance.init();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _localPlugin.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: _onNotificationTap,
    );
    unawaited(_handleLaunchNotification());

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final impl = _localPlugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await impl?.createNotificationChannel(_chatChannel);
      await impl?.createNotificationChannel(_socialChannel);
      await impl?.createNotificationChannel(_systemChannel);

      final status = await Permission.notification.status;
      if (status.isDenied) await Permission.notification.request();
    }

    await _startDailyTarotOnce();
    try {
      await RaunachtErinnerung.plane();
    } catch (e) {
      if (kDebugMode) debugPrint('raunacht reminder failed: $e');
    }
    try {
      await NeumondErinnerung.plane();
    } catch (e) {
      if (kDebugMode) debugPrint('new moon reminder failed: $e');
    }
    try {
      await KlartraumErinnerung.plane();
    } catch (e) {
      if (kDebugMode) debugPrint('lucid dream reminder failed: $e');
    }
    try {
      await SperrfristErinnerung.plane();
    } catch (e) {
      if (kDebugMode) debugPrint('file opening reminder failed: $e');
    }
    // Spirit reminders are planned 14 days ahead; plan them anew on every
    // start so they never run out. Never throws, never asks for permission.
    unawaited(SpiritErinnerungPlan.planeAlle().then<void>((_) {},
        onError: (Object e) {
      if (kDebugMode) debugPrint('spirit reminders failed: $e');
    }));
    await _initFirebase();

    final client = Supabase.instance.client;
    if (client.auth.currentUser != null) {
      final uid = client.auth.currentUser!.id;
      unawaited(_registerSubscription(uid));
      unawaited(_registerSession(uid));
      _startPolling();
    } else {
      // InvisibleAuth fallback: use legacy user ID for in-app notification polling.
      // This ensures push invite notifications queued with legacy_user_id are received.
      final storage = StorageService();
      final m = storage.getMaterieProfile();
      final e = storage.getEnergieProfile();
      final legacyId = (m?.userId ?? e?.userId ?? '').trim();
      if (legacyId.isNotEmpty) {
        _legacyUserId = legacyId;
        // AUDIT-FIX 2026-06-07: InvisibleAuth-User registrierten ihr FCM-Token
        // FRUEHER NIE -> sie konnten gar keine Push-Notifications empfangen.
        // Jetzt: Geraet unter legacy_user_id in user_devices registrieren.
        unawaited(_registerDevice(legacyUserId: legacyId));
        _startPolling();
      }
    }
    _authSub = client.auth.onAuthStateChange.listen((state) {
      final user = state.session?.user;
      if (state.event == AuthChangeEvent.signedOut) {
        _stopPolling();
        return;
      }
      // Only a real sign-in / user change registers again. tokenRefreshed
      // (hourly) and initialSession (already handled above) would otherwise
      // re-register the device and the session over and over.
      if (!shouldRegisterOnAuthEvent(state.event)) return;
      if (user != null) {
        _legacyUserId = null;
        unawaited(_registerSubscription(user.id));
        unawaited(_registerSession(user.id));
        _startPolling();
      } else {
        _stopPolling();
      }
    });

    WidgetsBinding.instance.addObserver(this);

    if (_firebaseReady) unawaited(_handleInitialFcmMessage());
  }

  Future<void> _initFirebase() async {
    try {
      if (Firebase.apps.isEmpty) await Firebase.initializeApp();
      final fcm = FirebaseMessaging.instance;
      await fcm.requestPermission(alert: true, badge: true, sound: true);
      await fcm.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      _fcmForegroundSub = FirebaseMessaging.onMessage.listen(_onFcmForeground);
      _fcmOpenedSub =
          FirebaseMessaging.onMessageOpenedApp.listen(_onFcmOpenedApp);
      _fcmTokenSub = fcm.onTokenRefresh.listen((token) {
        _fcmToken = token;
        final uid = Supabase.instance.client.auth.currentUser?.id;
        if (uid != null) {
          unawaited(_registerSubscription(uid));
          unawaited(_registerSession(uid));
        } else if (_legacyUserId != null && _legacyUserId!.isNotEmpty) {
          // InvisibleAuth-User: Token-Refresh ebenfalls nach user_devices.
          unawaited(_registerDevice(legacyUserId: _legacyUserId));
        }
      });
      _fcmToken = await fcm.getToken();
      _firebaseReady = _fcmToken != null;
      if (kDebugMode) {
        debugPrint(
            '🔔 FCM ready=$_firebaseReady token=${_fcmToken?.substring(0, 16) ?? "null"}…');
      }
    } catch (e) {
      _firebaseReady = false;
      if (kDebugMode) debugPrint('⚠️ Firebase init skipped: $e');
    }
  }

  Future<void> _handleInitialFcmMessage() async {
    try {
      final msg = await FirebaseMessaging.instance.getInitialMessage();
      if (msg != null) _onFcmOpenedApp(msg);
    } catch (e) {
      if (kDebugMode)
        debugPrint('push_notification_manager_io: silent catch -> $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _pollOnce();
      // Falls Subscribe initial gescheitert ist → beim Resume nochmal versuchen.
      if (!_subscribed) {
        final uid = Supabase.instance.client.auth.currentUser?.id;
        if (uid != null) unawaited(_registerSubscription(uid));
      }
    }
  }

  Future<void> _registerSubscription(String userId, {int retry = 0}) async {
    try {
      final payload = <String, dynamic>{
        'user_id': userId,
        'platform':
            defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
      };
      if (_fcmToken != null && _fcmToken!.isNotEmpty) {
        payload['fcm_token'] = _fcmToken;
        payload['endpoint'] = 'fcm:$_fcmToken';
      } else {
        payload['endpoint'] = 'inapp-poll-$userId';
      }
      final res = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/push/subscribe'),
            headers: {
              'Content-Type': 'application/json',
              ...await identityHeaders(),
            },
            body: json.encode(payload),
          )
          .timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        debugPrint(
            '🔔 push subscribe → ${res.statusCode} fcm=${_fcmToken != null} retry=$retry');
      }
      if (res.statusCode >= 200 && res.statusCode < 300) {
        _subscribed = true;
        return;
      }
      // Server-Fehler → Retry mit exponentiellem Backoff (max. 3 Versuche)
      if (retry < 3) {
        final delay = Duration(seconds: 2 << retry); // 2s, 4s, 8s
        await Future.delayed(delay);
        return _registerSubscription(userId, retry: retry + 1);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ push subscribe failed (retry=$retry): $e');
      if (retry < 3) {
        final delay = Duration(seconds: 2 << retry);
        await Future.delayed(delay);
        return _registerSubscription(userId, retry: retry + 1);
      }
    }
  }

  /// Registriert das FCM-Token in der user_devices-Tabelle -- die Tabelle,
  /// die der Cron-Dispatcher tatsaechlich liest. Funktioniert fuer BEIDE
  /// Auth-Arten: echte Supabase-UUID -> profile_id, InvisibleAuth ->
  /// legacy_user_id. Ohne FCM-Token (z.B. Permission denied) ist nichts zu
  /// tun -- dann greift das In-App-Polling.
  Future<void> _registerDevice(
      {String? profileId, String? legacyUserId}) async {
    final token = _fcmToken;
    if (token == null || token.isEmpty) return;
    final hasProfile = profileId != null && profileId.isNotEmpty;
    final hasLegacy = legacyUserId != null && legacyUserId.isNotEmpty;
    if (!hasProfile && !hasLegacy) return;
    try {
      final res = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/devices/register'),
            headers: {
              'Content-Type': 'application/json',
              ...await identityHeaders(),
            },
            body: json.encode({
              'fcm_token': token,
              'platform': defaultTargetPlatform == TargetPlatform.iOS
                  ? 'ios'
                  : 'android',
              if (hasProfile) 'profile_id': profileId,
              if (hasLegacy) 'legacy_user_id': legacyUserId,
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        debugPrint('🔔 device register → ${res.statusCode} '
            '(${hasProfile ? "uuid" : "legacy"})');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ device register failed: $e');
    }
  }

  /// Id of the saved profile if it is not the device session.
  String? _otherId(String? sessionId) {
    final storage = StorageService();
    final id = (storage.getMaterieProfile()?.userId ??
            storage.getEnergieProfile()?.userId ??
            '')
        .trim();
    return id.isEmpty || id == sessionId ? null : id;
  }

  /// Messages for a person go to the saved profile, so the device stays
  /// registered there. The session itself is in push_subscriptions.
  Future<void> _registerSession(String uid) {
    final other = _otherId(uid);
    final legacy = other != null && other.startsWith('user_');
    return _registerDevice(
      profileId: legacy ? uid : other ?? uid,
      legacyUserId: legacy ? other : null,
    );
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(_pollInterval, (_) => _pollOnce());
    _pollOnce();

    // Health-Check: alle 5 Minuten verifizieren dass die Subscription
    // beim Worker registriert ist. Heilt automatisch wenn Subscribe
    // beim Login-Time fehlgeschlagen war (Netzwerk/DNS/Timeout).
    _healthCheckTimer?.cancel();
    _healthCheckTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => _verifyAndHealSubscription(),
    );
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _healthCheckTimer?.cancel();
    _healthCheckTimer = null;
    _subscribed = false;
  }

  /// Verifiziert via /api/push/debug ob eine aktive Subscription existiert.
  /// Falls nicht → erneute Registrierung. Schützt vor "Push silent broken"-
  /// Fällen (z.B. wenn Subscribe beim ersten App-Start gefailt ist).
  Future<void> _verifyAndHealSubscription() async {
    // Only verify FCM subscriptions for real auth users; legacy users use polling only.
    final uid = Supabase.instance.client.auth.currentUser?.id;
    if (uid == null) return;
    try {
      final res = await http
          .get(
            Uri.parse('${ApiConfig.workerUrl}/api/push/debug?user_id=$uid'),
            headers: await identityHeaders(),
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return;
      final body = json.decode(res.body);
      final subs = body is Map ? (body['subscriptions'] as List? ?? []) : [];
      final hasActive = subs.any((s) => s is Map && s['is_active'] == true);
      if (!hasActive) {
        if (kDebugMode) {
          debugPrint('🩹 push: keine aktive Subscription → re-register');
        }
        _subscribed = false;
        await _registerSubscription(uid);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ push health-check failed: $e');
    }
  }

  Future<void> _pollOnce() async {
    final userId =
        Supabase.instance.client.auth.currentUser?.id ?? _legacyUserId;
    if (userId == null) return;
    await _pollFor(userId);
    final other = _otherId(userId);
    if (other != null) await _pollFor(other);
  }

  Future<void> _pollFor(String userId) async {
    try {
      final res = await http
          .get(
            Uri.parse(
                '${ApiConfig.workerUrl}/api/push/pending?user_id=$userId'),
            headers: await identityHeaders(),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return;
      final body = json.decode(res.body);
      final list = body is Map
          ? (body['notifications'] as List? ?? const [])
          : (body is List ? body : const []);
      for (final item in list) {
        if (item is! Map) continue;
        final id = item['id']?.toString();
        if (id == null || !_seenIds.add(id)) continue;
        // Ringbuffer: bei Überlauf älteste Hälfte droppen.
        if (_seenIds.length > _seenIdsMax) {
          final keepFromIdx = _seenIds.length - (_seenIdsMax ~/ 2);
          final keep = _seenIds.toList().sublist(keepFromIdx).toSet();
          _seenIds
            ..clear()
            ..addAll(keep);
        }
        await _showLocal(Map<String, dynamic>.from(item));
      }
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ push poll failed: $e');
    }
  }

  // ── High-End Notification anzeigen ──────────────────────────────────────────

  Future<void> _showLocal(Map<String, dynamic> item) async {
    final title = item['title']?.toString() ?? 'Weltenbibliothek';
    final body = item['body']?.toString() ?? '';
    final dataRaw = item['data'];
    final data = dataRaw is Map
        ? Map<String, dynamic>.from(dataRaw)
        : <String, dynamic>{};
    final type = data['type']?.toString() ?? '';
    final roomId = data['room_id']?.toString();
    final payload = data.isNotEmpty ? json.encode(data) : null;

    // 🔔 User-Preferences respektieren: wenn der Typ deaktiviert ist
    // (oder Master-Toggle aus), Notification verwerfen. In-App-Center
    // zeigt sie trotzdem (nutzt eigenen Fetch auf `notifications`-Tabelle).
    if (!PushPreferencesService.instance.isTypeEnabled(type)) {
      if (kDebugMode) {
        debugPrint('🔕 push gefiltert (type=$type per Pref deaktiviert)');
      }
      return;
    }

    try {
      switch (type) {
        case 'chat_message':
        case 'mention':
        case 'reply':
          await _showChatNotification(title, body, roomId, data, payload);
          break;
        case 'dm_message':
          if (_onScreen(data)) return;
          await _showChatNotification(
              title, body, 'dm_${data['chat_id']}', data, payload);
          break;
        case 'achievement':
        case 'system':
          await _showSystemNotification(title, body, data, payload);
          break;
        default:
          await _showSocialNotification(title, body, data, payload);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ local notif show failed: $e');
    }
  }

  Future<void> _showChatNotification(
    String title,
    String body,
    String? roomId,
    Map<String, dynamic> data,
    String? payload,
  ) async {
    // Stabile ID: gleicher Raum → gleicher Notification-Slot
    final groupKey = 'wb_chat_${roomId ?? "general"}';
    final notifId = groupKey.hashCode & 0x7FFFFFFF;
    final count = (_groupCounts[groupKey] ?? 0) + 1;
    _groupCounts[groupKey] = count;

    // Einzelne Notification
    await _localPlugin.show(
      notifId,
      title,
      body,
      _chatDetails(
        body: body,
        groupKey: groupKey,
        summaryText: count > 1 ? '$count neue Nachrichten' : null,
      ),
      payload: payload,
    );

    // Gruppen-Zusammenfassung ab 2 Nachrichten (Android)
    if (count >= 2 &&
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android) {
      final summaryId = ('${groupKey}_summary').hashCode & 0x7FFFFFFF;
      await _localPlugin.show(
        summaryId,
        'Weltenbibliothek · Chat',
        '$count neue Nachrichten',
        _chatDetails(
            body: '$count neue Nachrichten',
            groupKey: groupKey,
            isGroupSummary: true),
        payload: payload,
      );
    }
  }

  Future<void> _showSocialNotification(
    String title,
    String body,
    Map<String, dynamic> data,
    String? payload,
  ) async {
    final type = data['type']?.toString() ?? 'social';
    final notifId =
        (data['article_id']?.toString() ?? type).hashCode & 0x7FFFFFFF;
    final count = (_groupCounts['wb_social'] ?? 0) + 1;
    _groupCounts['wb_social'] = count;

    await _localPlugin.show(
      notifId,
      title,
      body,
      _socialDetails(body: body),
      payload: payload,
    );

    if (count >= 3 &&
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android) {
      await _localPlugin.show(
        'wb_social_summary'.hashCode & 0x7FFFFFFF,
        'Weltenbibliothek',
        '$count neue Aktivitäten',
        _socialDetails(body: '$count neue Aktivitäten', isGroupSummary: true),
        payload: payload,
      );
    }
  }

  Future<void> _showSystemNotification(
    String title,
    String body,
    Map<String, dynamic> data,
    String? payload,
  ) async {
    final notifId = (data['achievement_id']?.toString() ??
                'system_${DateTime.now().millisecondsSinceEpoch}')
            .hashCode &
        0x7FFFFFFF;
    await _localPlugin.show(notifId, title, body, _systemDetails(body: body),
        payload: payload);
  }

  // ── E-X3: Taegliche Tarot-Erinnerung ────────────────────────────────────────
  static const int dailyTarotNotifId = 778801;

  /// The reminder is on unless the person switched it off. Planned only once:
  /// planning it again at every start would push it back by a day each time.
  Future<void> _startDailyTarotOnce() async {
    final wanted = PushPreferencesService.instance;
    if (!wanted.isMasterEnabled || !wanted.dailyTarot) return;
    try {
      final planned = await _localPlugin.pendingNotificationRequests();
      if (planned.any((n) => n.id == dailyTarotNotifId)) return;
      await scheduleDailyTarot();
    } catch (e) {
      if (kDebugMode) debugPrint('daily tarot start failed: $e');
    }
  }

  /// Shows a notification on this device so that people can see if it works.
  Future<void> showTest() => _showSystemNotification(
      'Weltenbibliothek', 'Benachrichtigungen funktionieren.', {}, null);

  /// Something new in the library, found by the app itself.
  Future<void> showNeues(
          String title, String body, Map<String, dynamic> data) =>
      _showSystemNotification(title, body, data, jsonEncode(data));

  /// Plant eine taegliche lokale Erinnerung, die zur Tarot-Tageskarte fuehrt.
  Future<void> scheduleDailyTarot() async {
    try {
      await _localPlugin.periodicallyShow(
        dailyTarotNotifId,
        'Deine Tarot-Tageskarte',
        'Ziehe jetzt deine Karte des Tages und lass dich inspirieren.',
        RepeatInterval.daily,
        _systemDetails(
            body: 'Ziehe jetzt deine Karte des Tages und lass dich '
                'inspirieren.'),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: jsonEncode({'type': 'daily_tarot', 'route': 'tarot_daily'}),
      );
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ scheduleDailyTarot fehlgeschlagen: $e');
    }
  }

  /// Hebt die taegliche Tarot-Erinnerung wieder auf.
  Future<void> cancelDailyTarot() async {
    try {
      await _localPlugin.cancel(dailyTarotNotifId);
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ cancelDailyTarot fehlgeschlagen: $e');
    }
  }

  // ── Planned notifications ───────────────────────────────────────────────────

  /// Shows one notification at [when]. Returns false if it was not planned.
  Future<bool> scheduleOnce({
    required int id,
    required String title,
    required String body,
    required DateTime when,
    required String route,
  }) async {
    try {
      await _localPlugin.zonedSchedule(
        id,
        title,
        body,
        // The moment is fixed, so the zone of the phone does not matter.
        tz.TZDateTime.from(when, tz.UTC),
        _systemDetails(body: body),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: jsonEncode({'type': 'reminder', 'route': route}),
      );
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('scheduleOnce failed: $e');
      return false;
    }
  }

  Future<void> cancelPlanned(int id) async {
    try {
      await _localPlugin.cancel(id);
    } catch (e) {
      if (kDebugMode) debugPrint('cancelPlanned failed: $e');
    }
  }

  /// Whether the phone lets this app show notifications.
  Future<bool> mayNotify() async {
    try {
      return await Permission.notification.isGranted;
    } catch (_) {
      return false;
    }
  }

  // ── FCM Foreground / Opened ──────────────────────────────────────────────────

  /// The chat of this message is open: no notice for what is being read.
  bool _onScreen(Map<String, dynamic> data) =>
      FriendService.openChat != null &&
      FriendService.openChat == data['chat_id']?.toString();

  void _onFcmForeground(RemoteMessage message) {
    final type0 = message.data['type']?.toString() ?? '';
    if (type0 == 'call_incoming' || type0 == 'call_cancel') {
      unawaited(handleCallPush(Map<String, dynamic>.from(message.data),
          foreground: true));
      return;
    }
    if (type0 == 'restricted' || type0 == 'unrestricted') {
      unawaited(RestrictionGuard.instance.refresh());
    }
    // Bundle P-E2: Dedup gegen In-App-Polling — wenn dieselbe Notif via
    // FCM und 30s-Polling kommt, doppelt in der UI vermeiden.
    final dedupKey = message.data['id']?.toString() ?? message.messageId;
    if (dedupKey != null && !_seenIds.add(dedupKey)) {
      if (kDebugMode) debugPrint('🔁 FCM-foreground dedup (id=$dedupKey)');
      return;
    }
    if (_seenIds.length > _seenIdsMax) {
      final keepFromIdx = _seenIds.length - (_seenIdsMax ~/ 2);
      final keep = _seenIds.toList().sublist(keepFromIdx).toSet();
      _seenIds
        ..clear()
        ..addAll(keep);
    }
    final title = message.notification?.title ??
        message.data['title']?.toString() ??
        'Weltenbibliothek';
    final body =
        message.notification?.body ?? message.data['body']?.toString() ?? '';
    final type = message.data['type']?.toString() ?? '';
    final roomId = message.data['room_id']?.toString();
    final payload = message.data.isNotEmpty ? jsonEncode(message.data) : null;
    final data = Map<String, dynamic>.from(message.data);

    // User-Preferences respektieren — gleicher Filter wie In-App-Polling.
    if (!PushPreferencesService.instance.isTypeEnabled(type)) {
      if (kDebugMode) debugPrint('🔕 FCM-foreground gefiltert (type=$type)');
      return;
    }

    switch (type) {
      case 'chat_message':
      case 'mention':
      case 'reply':
        _showChatNotification(title, body, roomId, data, payload);
        break;
      case 'dm_message':
        unawaited(FriendService.instance.refreshBadge());
        if (_onScreen(data)) return;
        _showChatNotification(
            title, body, 'dm_${data['chat_id']}', data, payload);
        break;
      case 'achievement':
      case 'system':
        _showSystemNotification(title, body, data, payload);
        break;
      default:
        _showSocialNotification(title, body, data, payload);
    }
  }

  void _onFcmOpenedApp(RemoteMessage message) {
    if (message.data.isNotEmpty) {
      _deepLinkHandler?.call(Map<String, dynamic>.from(message.data));
    }
  }

  /// The app was closed and a tap on a local notification started it: open
  /// what the notification was about once the first pages are up.
  Future<void> _handleLaunchNotification() async {
    try {
      final details = await _localPlugin.getNotificationAppLaunchDetails();
      final response = details?.notificationResponse;
      if (details?.didNotificationLaunchApp != true || response == null) return;
      await WidgetsBinding.instance.endOfFrame;
      await Future<void>.delayed(const Duration(seconds: 2));
      _onNotificationTap(response);
    } catch (e) {
      if (kDebugMode) debugPrint('launch notification failed: $e');
    }
  }

  void _onNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;
    try {
      final data = json.decode(payload);
      if (data is Map) _deepLinkHandler?.call(Map<String, dynamic>.from(data));
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ notif tap payload parse failed: $e');
    }
  }

  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    await _authSub?.cancel();
    await _fcmForegroundSub?.cancel();
    await _fcmOpenedSub?.cancel();
    await _fcmTokenSub?.cancel();
    _stopPolling();
  }

  /// Public API: erlaubt UI (z.B. Profile-Settings) eine sofortige
  /// Re-Registrierung anzustoßen, falls der User Push-Probleme meldet.
  Future<void> forceResubscribe() async {
    final uid = Supabase.instance.client.auth.currentUser?.id;
    if (uid == null) return;
    _subscribed = false;
    await _registerSubscription(uid);
  }

  /// 🔕 Bundle P-E6: Push-Subscription des aktuellen Users deaktivieren.
  /// Wird vor SignOut aufgerufen, damit der User nicht weiter Pushes
  /// bekommt, wenn ein anderer User auf demselben Gerät einloggt.
  Future<void> unsubscribeCurrent() async {
    final uid = Supabase.instance.client.auth.currentUser?.id;
    if (uid == null) {
      _subscribed = false;
      return;
    }
    try {
      final endpoint = _fcmToken ?? 'local-$uid';
      await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/push/unsubscribe'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${ApiConfig.supabaseAnonKey}',
              ...await identityHeaders(),
            },
            body: jsonEncode({
              'userId': uid,
              'endpoint': endpoint,
            }),
          )
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ unsubscribeCurrent failed: $e');
    } finally {
      _subscribed = false;
    }
  }
}
