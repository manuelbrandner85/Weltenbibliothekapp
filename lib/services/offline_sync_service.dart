/// 📴 WELTENBIBLIOTHEK - OFFLINE SYNC SERVICE (SQLite)
library;

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:sqflite/sqflite.dart'
    if (dart.library.html) '../stubs/sqflite_stub.dart' show ConflictAlgorithm;
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;
import '../core/db/app_database.dart';
import '../services/error_reporting_service.dart';
import '../services/cloudflare_api_service.dart';
import 'invisible_auth_service.dart';

/// Result of one queued action after a sync attempt.
class OfflineActionResolved {
  const OfflineActionResolved(this.actionId, {required this.sent});

  /// The id returned by [OfflineSyncService.queueAction].
  final String actionId;

  /// true = delivered, false = given up (refused by the server or too old).
  final bool sent;
}

/// refused = the server said no; broken = nobody knows whose entry it is.
enum _ExecResult { done, refused, broken, retry, defer }

/// Something written without internet, as the person sees it.
class WartenderEintrag {
  const WartenderEintrag({
    required this.id,
    required this.type,
    required this.zeit,
    this.text = '',
    this.welt = '',
    this.fehler,
    this.fremd = false,
  });

  final String id;
  final OfflineActionType type;
  final DateTime zeit;
  final String text;
  final String welt;

  /// Why it was given up; null while it still waits for the internet.
  final String? fehler;

  /// Written with another account on this phone. The text stays hidden.
  final bool fremd;

  /// Reads a row of the queue. [meins] tells whether the owner is the person
  /// that is signed in now.
  static WartenderEintrag? ausZeile(
      Map<String, Object?> row, bool Function(String owner) meins) {
    try {
      final a = OfflineAction.fromJson({
        'id': row['id'],
        'type': row['type'],
        'data': jsonDecode(row['data'] as String),
        'timestamp': row['timestamp'],
        'retryCount': row['retry_count'],
        'userId': row['user_id'],
      });
      final besitzer = (a.userId ?? '').isNotEmpty
          ? a.userId!
          : '${a.data['userId'] ?? ''}';
      final fremd = !meins(besitzer);
      final text = a.data['message'] ??
          a.data['newContent'] ??
          a.data['newMessage'] ??
          a.data['content'] ??
          '';
      return WartenderEintrag(
        id: a.id,
        type: a.type,
        zeit: a.timestamp,
        text: fremd ? '' : '$text',
        welt: '${a.data['realm'] ?? ''}',
        fehler: a.retryCount >= 0
            ? null
            : '${a.data[OfflineSyncService.grundKey] ?? ''}',
        fremd: fremd,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Offline Action Type
enum OfflineActionType {
  sendMessage,
  editMessage,
  deleteMessage,
  uploadFile,
  updateProfile,
  createPost,
  updatePost,
  deletePost,
}

/// Offline Action
class OfflineAction {
  final String id;
  final OfflineActionType type;
  final Map<String, dynamic> data;
  final DateTime timestamp;
  final int retryCount;
  final String? userId;

  OfflineAction({
    required this.id,
    required this.type,
    required this.data,
    required this.timestamp,
    this.retryCount = 0,
    this.userId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.toString(),
        'data': data,
        'timestamp': timestamp.toIso8601String(),
        'retryCount': retryCount,
        'userId': userId,
      };

  factory OfflineAction.fromJson(Map<String, dynamic> json) => OfflineAction(
        id: json['id'] as String,
        type: OfflineActionType.values.firstWhere(
          (e) => e.toString() == json['type'],
        ),
        data: json['data'] as Map<String, dynamic>,
        timestamp: DateTime.parse(json['timestamp'] as String),
        retryCount: json['retryCount'] as int? ?? 0,
        userId: json['userId'] as String?,
      );

  OfflineAction copyWith({int? retryCount}) => OfflineAction(
        id: id,
        type: type,
        data: data,
        timestamp: timestamp,
        retryCount: retryCount ?? this.retryCount,
        userId: userId,
      );
}

/// Network State
enum NetworkState { online, offline, unknown }

/// Offline Sync Service (SQLite-backed)
class OfflineSyncService extends ChangeNotifier {
  static final OfflineSyncService _instance = OfflineSyncService._internal();
  factory OfflineSyncService() => _instance;
  OfflineSyncService._internal();

  NetworkState _networkState = NetworkState.unknown;
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  bool _isSyncing = false;
  DateTime? _lastSyncTime;
  int _pendingActions = 0;

  final _networkStateController = StreamController<NetworkState>.broadcast();
  final _syncStatusController = StreamController<bool>.broadcast();
  final _pendingActionsController = StreamController<int>.broadcast();
  final _resolvedController =
      StreamController<OfflineActionResolved>.broadcast();

  /// Fires once per queued action when it was delivered or given up, so the
  /// UI can replace or remove its "pending" placeholder.
  Stream<OfflineActionResolved> get resolvedActions =>
      _resolvedController.stream;

  Stream<NetworkState> get networkStateStream => _networkStateController.stream;
  Stream<bool> get syncStatusStream => _syncStatusController.stream;
  Stream<int> get pendingActionsStream => _pendingActionsController.stream;

  NetworkState get networkState => _networkState;
  bool get isOnline => _networkState == NetworkState.online;
  bool get isOffline => _networkState == NetworkState.offline;
  bool get isSyncing => _isSyncing;
  DateTime? get lastSyncTime => _lastSyncTime;
  int get pendingActionsCount => _pendingActions;

  /// Given up for good: they stay until the person sends them again or
  /// throws them away.
  int get failedActionsCount => _failedActions;
  int _failedActions = 0;

  /// Why an entry was given up, kept inside its data.
  static const grundKey = '_grund';
  static const _wartet = 'retry_count >= 0';

  Future<void> _zaehle() async {
    final db = await AppDatabase.instance.db;
    Future<int> anzahl(String wo) async =>
        ((await db.rawQuery(
                'SELECT COUNT(*) as c FROM offline_actions WHERE $wo'))
            .firstOrNull?['c'] as int?) ??
        0;
    _pendingActions = await anzahl(_wartet);
    _failedActions = await anzahl('retry_count < 0');
  }

  /// A queued action is kept this long when it just does not get through.
  static const Duration maxAge = Duration(days: 7);
  static const Duration _syncInterval = Duration(seconds: 30);
  Timer? _syncTimer;

  // ──────────────────────────────────────────────────────
  // INIT
  // ──────────────────────────────────────────────────────

  Future<void> initialize() async {
    try {
      if (kDebugMode) debugPrint('📴 OfflineSync: Initializing...');

      final db = await AppDatabase.instance.db;

      // Pending count
      await _zaehle();
      _pendingActionsController.add(_pendingActions);
      notifyListeners();

      // Last sync time
      final kv = await db
          .query('kv_store', where: 'key = ?', whereArgs: ['last_sync_time']);
      if (kv.isNotEmpty) {
        _lastSyncTime = DateTime.tryParse(kv.first['value'] as String);
      }

      await _setupNetworkMonitoring();
      _startPeriodicSync();

      if (kDebugMode) {
        debugPrint('✅ OfflineSync: Initialized, pending: $_pendingActions');
      }
    } catch (e, stack) {
      if (kDebugMode) debugPrint('❌ OfflineSync: Initialization failed - $e');
      ErrorReportingService().reportError(
          error: e, stackTrace: stack, context: 'Offline Sync - Initialize');
    }
  }

  // ──────────────────────────────────────────────────────
  // NETWORK
  // ──────────────────────────────────────────────────────

  Future<void> _setupNetworkMonitoring() async {
    try {
      _updateNetworkState(await _connectivity.checkConnectivity());
      _connectivitySubscription =
          _connectivity.onConnectivityChanged.listen(_updateNetworkState);
    } catch (e) {
      if (kDebugMode) debugPrint('❌ OfflineSync: Network setup failed - $e');
    }
  }

  void _updateNetworkState(List<ConnectivityResult> results) {
    // Web meldet meist ConnectivityResult.other oder .wifi.
    // Wir akzeptieren alles außer .none als 'online' — sonst werden Web-Nutzer
    // permanent in den Offline-Queue gedrängt und Messages stehen 'ausstehend'.
    final hasConn = results.any((r) => r != ConnectivityResult.none);
    final newState = hasConn ? NetworkState.online : NetworkState.offline;
    if (_networkState != newState) {
      _networkState = newState;
      _networkStateController.add(_networkState);
      notifyListeners();
      if (kDebugMode) {
        debugPrint('🌐 OfflineSync: Network → ${_networkState.name}');
      }
      if (_networkState == NetworkState.online && _pendingActions > 0) {
        syncPendingActions();
      }
    }
  }

  // ──────────────────────────────────────────────────────
  // QUEUE
  // ──────────────────────────────────────────────────────

  Future<String> queueAction({
    required OfflineActionType type,
    required Map<String, dynamic> data,
    String? userId,
  }) async {
    try {
      // Owner = the Supabase auth uid when signed in (that is what the sync
      // compares against later); otherwise the given app identity.
      String? authUid;
      try {
        authUid = Supabase.instance.client.auth.currentUser?.id;
      } catch (_) {
        authUid = null;
      }
      final action = OfflineAction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: type,
        data: data,
        timestamp: DateTime.now(),
        userId: (authUid != null && authUid.isNotEmpty) ? authUid : userId,
      );
      final db = await AppDatabase.instance.db;
      await db.insert('offline_actions', {
        'id': action.id,
        'type': action.type.toString(),
        'data': jsonEncode(action.data),
        'timestamp': action.timestamp.toIso8601String(),
        'retry_count': action.retryCount,
        'user_id': action.userId,
      });
      _pendingActions++;
      _pendingActionsController.add(_pendingActions);
      notifyListeners();
      if (kDebugMode) debugPrint('📥 OfflineSync: Queued ${type.name}');
      if (isOnline) syncPendingActions();
      return action.id;
    } catch (e, stack) {
      if (kDebugMode) debugPrint('❌ OfflineSync: queueAction failed - $e');
      ErrorReportingService().reportError(
          error: e, stackTrace: stack, context: 'Offline Sync - Queue Action');
      rethrow;
    }
  }

  // ──────────────────────────────────────────────────────
  // SYNC
  // ──────────────────────────────────────────────────────

  Future<void> syncPendingActions() async {
    if (_isSyncing || !isOnline || _pendingActions == 0) return;
    try {
      _isSyncing = true;
      _syncStatusController.add(true);
      notifyListeners();
      if (kDebugMode) {
        debugPrint('🔄 OfflineSync: Syncing $_pendingActions actions...');
      }

      final db = await AppDatabase.instance.db;
      final rows = await db.query('offline_actions',
          where: _wartet, orderBy: 'timestamp ASC');
      int ok = 0, fail = 0;

      for (final row in rows) {
        try {
          final action = OfflineAction.fromJson({
            'id': row['id'],
            'type': row['type'],
            'data': jsonDecode(row['data'] as String),
            'timestamp': row['timestamp'],
            'retryCount': row['retry_count'],
            'userId': row['user_id'],
          });
          final result = await _executeAction(action);
          if (result == _ExecResult.done || result == _ExecResult.broken) {
            await db.delete('offline_actions',
                where: 'id = ?', whereArgs: [action.id]);
            ok++;
            _resolvedController.add(OfflineActionResolved(action.id,
                sent: result == _ExecResult.done));
          } else if (result == _ExecResult.refused) {
            await _gibAuf(action, _grund);
            fail++;
            _resolvedController
                .add(OfflineActionResolved(action.id, sent: false));
          } else if (isExpired(action.timestamp, DateTime.now())) {
            await _gibAuf(action, 'Das hat zu lange auf Internet gewartet.');
            fail++;
            _resolvedController
                .add(OfflineActionResolved(action.id, sent: false));
            ErrorReportingService().reportError(
              error: 'Offline action expired',
              context: 'Offline Sync - Expired',
              additionalData: {'action_type': action.type.name},
            );
          } else if (result == _ExecResult.retry) {
            // Weak connection or server trouble: it stays until it gets
            // through, the number of attempts is only counted.
            await db.update(
                'offline_actions', {'retry_count': action.retryCount + 1},
                where: 'id = ?', whereArgs: [action.id]);
          }
          // defer: nobody or somebody else is signed in, try again later.
        } catch (e) {
          if (kDebugMode) debugPrint('❌ OfflineSync: action error - $e');
          fail++;
        }
      }

      await _zaehle();
      _pendingActionsController.add(_pendingActions);

      _lastSyncTime = DateTime.now();
      await db.insert(
          'kv_store',
          {
            'key': 'last_sync_time',
            'value': _lastSyncTime!.toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace);

      if (kDebugMode) {
        debugPrint(
            '✅ OfflineSync: done – ok=$ok, fail=$fail, remaining=$_pendingActions');
      }
    } catch (e, stack) {
      if (kDebugMode) debugPrint('❌ OfflineSync: sync error - $e');
      ErrorReportingService().reportError(
          error: e, stackTrace: stack, context: 'Offline Sync - Sync Actions');
    } finally {
      _isSyncing = false;
      _syncStatusController.add(false);
      notifyListeners();
    }
  }

  // ──────────────────────────────────────────────────────
  // EXECUTE ACTION
  // ──────────────────────────────────────────────────────

  /// Whether a queued action belongs to the identity that is active now.
  /// The owner may be stored as Supabase auth uid (new entries) or as the
  /// InvisibleAuth app id (older entries) -- both are accepted.
  @visibleForTesting
  static bool ownerMatches({
    required String owner,
    required String? authUid,
    required String? appUserId,
  }) {
    if (owner.isEmpty) return false;
    if (authUid != null && authUid.isNotEmpty && owner == authUid) {
      return true;
    }
    return appUserId != null && appUserId.isNotEmpty && owner == appUserId;
  }

  /// Whether a waiting action is too old to be sent any more.
  @visibleForTesting
  static bool isExpired(DateTime queued, DateTime now) =>
      now.difference(queued) > maxAge;

  /// True when the server said no and asking again changes nothing. A weak
  /// connection, server trouble, an expired sign-in (401) or "too fast" (429)
  /// are not final.
  @visibleForTesting
  static bool isFinalRefusal(Object error) {
    final status = error is ChatSendRefused
        ? error.statusCode
        // Edit and delete report "… fehlgeschlagen (403)".
        : int.tryParse(
            RegExp(r'\((\d{3})\)$').firstMatch('$error')?.group(1) ?? '');
    if (status == null || status < 400 || status >= 500) return false;
    return !const {401, 408, 425, 429}.contains(status);
  }

  /// Whether [messages] of the room already hold the queued [text] of this
  /// person. Two minutes of tolerance for a phone clock that runs ahead.
  @visibleForTesting
  static bool alreadyDelivered(
    List<Map<String, dynamic>> messages, {
    required String userId,
    required String text,
    required DateTime queued,
  }) {
    final since = queued.subtract(const Duration(minutes: 2));
    return messages.any((m) {
      final at = DateTime.tryParse('${m['created_at'] ?? ''}');
      return m['user_id'] == userId &&
          '${m['message'] ?? ''}'.trim() == text.trim() &&
          at != null &&
          at.isAfter(since);
    });
  }

  String _grund = '';

  /// Keeps an entry that cannot be sent, so that nothing written is lost.
  Future<void> _gibAuf(OfflineAction action, String grund) async {
    final db = await AppDatabase.instance.db;
    await db.update(
        'offline_actions',
        {
          'retry_count': -1,
          'data': jsonEncode({...action.data, grundKey: grund}),
        },
        where: 'id = ?',
        whereArgs: [action.id]);
  }

  /// Everything that has not been sent, oldest first.
  Future<List<WartenderEintrag>> eintraege() async {
    String? authUid;
    String? appId;
    try {
      authUid = Supabase.instance.client.auth.currentUser?.id;
      appId = InvisibleAuthService().userId;
    } catch (_) {
      // Not signed in: the texts stay hidden.
    }
    final db = await AppDatabase.instance.db;
    final rows = await db.query('offline_actions', orderBy: 'timestamp ASC');
    return [
      for (final r in rows)
        if (WartenderEintrag.ausZeile(
                r,
                (owner) => ownerMatches(
                    owner: owner, authUid: authUid, appUserId: appId))
            case final e?)
          e,
    ];
  }

  /// "Send again": the entry waits like a new one.
  Future<void> nochmalSenden(String id) async {
    final db = await AppDatabase.instance.db;
    await db.update('offline_actions',
        {'retry_count': 0, 'timestamp': DateTime.now().toIso8601String()},
        where: 'id = ?', whereArgs: [id]);
    await _zaehle();
    _pendingActionsController.add(_pendingActions);
    notifyListeners();
    await syncPendingActions();
  }

  /// The person does not want to send it any more.
  Future<void> verwerfen(String id) async {
    final db = await AppDatabase.instance.db;
    await db.delete('offline_actions', where: 'id = ?', whereArgs: [id]);
    await _zaehle();
    _pendingActionsController.add(_pendingActions);
    _resolvedController.add(OfflineActionResolved(id, sent: false));
    notifyListeners();
  }

  Future<_ExecResult> _executeAction(OfflineAction action) async {
    final api = CloudflareApiService();
    // User-Revalidation: queued actions belong to the user who was logged in when
    // the action was queued. If a different user is logged in now, skip the action
    // instead of executing it under the wrong identity.
    //
    // Wichtig: Wenn aktuell KEIN User eingeloggt ist (currentUserId == null),
    // queued action aufschieben statt durchführen — sonst geht sie unter falschem
    // (anonymem) Identitäts-Kontext raus oder schlägt mit RLS-Deny silent fail.
    final queuedUserId = (action.userId != null && action.userId!.isNotEmpty)
        ? action.userId
        : action.data['userId']?.toString();
    final currentUserId = Supabase.instance.client.auth.currentUser?.id;
    final appUserId = InvisibleAuthService().userId;

    if (queuedUserId == null || queuedUserId.isEmpty) {
      // Action hat keinen Owner — drop (broken queue entry).
      if (kDebugMode) {
        debugPrint('⚠️  OfflineSync: queued action ohne userId — drop');
      }
      return _ExecResult.broken;
    }
    if (currentUserId == null) {
      // Niemand eingeloggt → noch nicht ausführen, spaeter erneut.
      if (kDebugMode) debugPrint('⏸  OfflineSync: kein currentUser → defer');
      return _ExecResult.defer;
    }
    if (!ownerMatches(
        owner: queuedUserId, authUid: currentUserId, appUserId: appUserId)) {
      // Kann nur kurz so sein (z.B. zwischen Logout-Trigger und Re-Login):
      // aufschieben, bis der echte User wieder da ist, höchstens [maxAge].
      if (kDebugMode) {
        debugPrint('⏸  OfflineSync: $queuedUserId ≠ $currentUserId → defer');
      }
      return _ExecResult.defer;
    }
    try {
      switch (action.type) {
        case OfflineActionType.sendMessage:
          // An earlier attempt may have arrived although its answer was lost.
          if (action.retryCount > 0 &&
              alreadyDelivered(
                await api.getChatMessages(
                  action.data['roomId'] ?? '',
                  realm: action.data['realm'] ?? 'energie',
                ),
                userId: currentUserId,
                text: '${action.data['message'] ?? ''}',
                queued: action.timestamp,
              )) {
            return _ExecResult.done;
          }
          await api.sendChatMessage(
            roomId: action.data['roomId'] ?? '',
            realm: action.data['realm'] ?? 'energie',
            userId: action.data['userId'] ?? '',
            username: action.data['username'] ?? 'Anonym',
            message: action.data['message'] ?? '',
            avatarEmoji: action.data['avatarEmoji'],
            avatarUrl: action.data['avatarUrl'],
          );
          return _ExecResult.done;
        case OfflineActionType.editMessage:
          await api.editChatMessage(
            messageId: action.data['messageId'] ?? '',
            roomId: action.data['roomId'] ?? '',
            newMessage:
                action.data['newContent'] ?? action.data['newMessage'] ?? '',
            userId: action.data['userId'] ?? '',
            username: action.data['username'] ?? 'Anonym',
            realm: action.data['realm'],
          );
          return _ExecResult.done;
        case OfflineActionType.deleteMessage:
          await api.deleteChatMessage(
            messageId: action.data['messageId'] ?? '',
            roomId: action.data['roomId'] ?? '',
            userId: action.data['userId'] ?? '',
            username: action.data['username'] ?? 'Anonym',
            realm: action.data['realm'],
          );
          return _ExecResult.done;
        case OfflineActionType.uploadFile:
          if (kDebugMode) debugPrint('📁 OfflineSync: File upload skipped');
          return _ExecResult.done;
        case OfflineActionType.updateProfile:
          if (kDebugMode) {
            debugPrint(
                '👤 OfflineSync: Profile update – use ProfileSyncService');
          }
          return _ExecResult.done;
        case OfflineActionType.createPost:
          await api.sendChatMessage(
            roomId: action.data['roomId'] ?? 'general',
            realm: action.data['realm'] ?? 'energie',
            userId: action.data['userId'] ?? '',
            username: action.data['username'] ?? 'Anonym',
            message: action.data['content'] ?? action.data['message'] ?? '',
          );
          return _ExecResult.done;
        case OfflineActionType.updatePost:
        case OfflineActionType.deletePost:
          if (kDebugMode) {
            debugPrint('📝 OfflineSync: Post op – no offline support');
          }
          return _ExecResult.done;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ OfflineSync: execute failed - $e');
      if (!isFinalRefusal(e)) return _ExecResult.retry;
      _grund = e is ChatSendRefused
          ? e.message
          : 'Das lässt sich nicht mehr ändern.';
      return _ExecResult.refused;
    }
  }

  // ──────────────────────────────────────────────────────
  // MESSAGES CACHE
  // ──────────────────────────────────────────────────────

  Future<void> saveMessage(Map<String, dynamic> message) async {
    try {
      final db = await AppDatabase.instance.db;
      final messageId = message['id'] ?? message['message_id'];
      if (messageId == null) return;
      await db.insert(
          'chat_messages',
          {
            'id': messageId.toString(),
            'room_id': message['room_id']?.toString() ?? '',
            'data': jsonEncode(message),
            'created_at': DateTime.now().millisecondsSinceEpoch,
          },
          conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (e) {
      if (kDebugMode) debugPrint('❌ OfflineSync: saveMessage failed - $e');
    }
  }

  Future<List<Map<String, dynamic>>> getOfflineMessages({
    String? roomId,
    int limit = 50,
  }) async {
    try {
      final db = await AppDatabase.instance.db;
      final rows = roomId != null
          ? await db.query('chat_messages',
              where: 'room_id = ?',
              whereArgs: [roomId],
              orderBy: 'created_at DESC',
              limit: limit)
          : await db.query('chat_messages',
              orderBy: 'created_at DESC', limit: limit);
      return rows
          .map((r) => jsonDecode(r['data'] as String) as Map<String, dynamic>)
          .toList();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ OfflineSync: getOfflineMessages failed - $e');
      }
      return [];
    }
  }

  // ──────────────────────────────────────────────────────
  // UTILITIES
  // ──────────────────────────────────────────────────────

  void _startPeriodicSync() {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(_syncInterval, (_) {
      if (isOnline && _pendingActions > 0) syncPendingActions();
    });
  }

  /// Entfernt eine pending Chat-Nachricht aus der Offline-Queue.
  /// Wird vom Chat-Screen aufgerufen, wenn der User eine noch-nicht-synchronisierte
  /// Nachricht löschen will (Worker hat sie noch nicht — sonst silent-fail).
  Future<void> removePendingMessage(String messageId) async {
    try {
      final db = await AppDatabase.instance.db;
      // offline_actions speichert Aktionen mit `data: jsonEncode(...)`.
      // Wir suchen nach Einträgen, deren data den messageId enthält.
      final rows = await db.query('offline_actions');
      var removed = 0;
      for (final row in rows) {
        final dataStr = row['data'] as String?;
        if (dataStr == null) continue;
        if (dataStr.contains(messageId)) {
          await db.delete('offline_actions',
              where: 'id = ?', whereArgs: [row['id']]);
          removed++;
        }
      }
      if (removed > 0) {
        await _zaehle();
        _pendingActionsController.add(_pendingActions);
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ removePendingMessage failed: $e');
      }
    }
  }

  Future<void> clearAll() async {
    try {
      final db = await AppDatabase.instance.db;
      await db.delete('offline_actions');
      await db.delete('kv_store', where: "key = 'last_sync_time'");
      _pendingActions = 0;
      _failedActions = 0;
      _pendingActionsController.add(0);
      _lastSyncTime = null;
      notifyListeners();
      if (kDebugMode) debugPrint('✅ OfflineSync: All data cleared');
    } catch (e) {
      if (kDebugMode) debugPrint('❌ OfflineSync: clearAll failed - $e');
    }
  }

  @override
  Future<void> dispose() async {
    // Robustes Dispose: jeder Schritt einzeln gecatcht, damit ein einzelner
    // Fehler die anderen nicht blockiert (vermeidet Stream-Controller-Leaks).
    _syncTimer?.cancel();
    try {
      await _connectivitySubscription?.cancel();
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ connectivity cancel failed: $e');
    }
    try {
      await _networkStateController.close();
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ networkStateController close failed: $e');
    }
    try {
      await _syncStatusController.close();
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ syncStatusController close failed: $e');
    }
    try {
      await _pendingActionsController.close();
      await _resolvedController.close();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ pendingActionsController close failed: $e');
      }
    }
    super.dispose();
  }
}
