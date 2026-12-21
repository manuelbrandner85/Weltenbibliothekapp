import 'dart:async';
import 'package:flutter/foundation.dart'
    show kDebugMode, debugPrint, listEquals;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'neumond_wuensche.dart';
import 'energie/klartraum_erinnerung.dart';
import 'sperrfrist_erinnerung.dart';

/// 🔔 Push Preferences Service — User-toggleable Notification Filters
///
/// Lokal in SharedPreferences gespeichert und in die Tabelle
/// `user_push_preferences` geschrieben, damit der Server Ausgeschaltetes gar
/// nicht erst schickt. Filter werden im
/// `PushNotificationManager._showLocal` angewandt — wenn der User einen
/// Typ deaktiviert, wird die eingehende Notification nicht angezeigt
/// (Item bleibt in `notification_queue`/`notifications`-Tabelle für
/// In-App-Center).
///
/// Klassen-Singleton damit der Manager den State ohne Re-Init lesen kann.
class PushPreferencesService {
  PushPreferencesService._();
  static final PushPreferencesService instance = PushPreferencesService._();

  // SharedPreferences-Keys
  static const _kEnabledMaster = 'push_pref_master';
  static const _kEnabledChat = 'push_pref_chat';
  static const _kEnabledMention = 'push_pref_mention';
  static const _kEnabledReply = 'push_pref_reply';
  static const _kEnabledLike = 'push_pref_like';
  static const _kEnabledComment = 'push_pref_comment';
  static const _kEnabledFollow = 'push_pref_follow';
  static const _kEnabledArticle = 'push_pref_article';
  static const _kEnabledSystem = 'push_pref_system';
  static const _kDailyTarot = 'daily_tarot_reminder_enabled';

  /// New things in the library, see neues_im_bestand.dart.
  static const neuesArten = ['neu_buch', 'neu_akte', 'neu_ort', 'neu_video'];
  static const _kGesammelt = 'push_pref_neu_gesammelt';

  /// True once the server has the current switches.
  static const _kOnServer = 'push_pref_on_server';

  /// Types the server sends as a push. Calls and messages about the own
  /// account (warnings, blocks, answers to requests) are not in the list:
  /// they always arrive.
  static const serverTypes = [
    'chat_message',
    'mention',
    'chat_mention',
    'reply',
    'like',
    'comment',
    'message',
    'follow',
    'article',
    'new_article',
    'achievement',
    'level_up',
    'weekly_summary',
    'system',
    'admin_broadcast',
    'daily_wisdom',
    'energie_astral',
    'energie_meditation',
    'live_reminder',
    'livekit_invite',
    'materie_breaking',
    'materie_research',
    'numerology_daily',
    'private_live',
    'research_watch',
    'ursprung',
    'voice_started',
    'vorhang',
  ];

  // In-Memory-Cache für synchrone Reads aus PushNotificationManager
  bool _master = true;
  bool _chat = true;
  bool _mention = true;
  bool _reply = true;
  bool _like = true;
  bool _comment = true;
  bool _follow = true;
  bool _article = true;
  bool _system = true;
  bool _dailyTarot = true;
  final Map<String, bool> _neues = {};
  bool _gesammelt = true;
  bool _initialized = false;

  // Stream für UI um auf Änderungen zu reagieren
  final _changeController = StreamController<void>.broadcast();
  Stream<void> get onChange => _changeController.stream;

  /// Hydriert den Cache aus SharedPreferences. Idempotent.
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      _master = prefs.getBool(_kEnabledMaster) ?? true;
      _chat = prefs.getBool(_kEnabledChat) ?? true;
      _mention = prefs.getBool(_kEnabledMention) ?? true;
      _reply = prefs.getBool(_kEnabledReply) ?? true;
      _like = prefs.getBool(_kEnabledLike) ?? true;
      _comment = prefs.getBool(_kEnabledComment) ?? true;
      _follow = prefs.getBool(_kEnabledFollow) ?? true;
      _article = prefs.getBool(_kEnabledArticle) ?? true;
      _system = prefs.getBool(_kEnabledSystem) ?? true;
      _dailyTarot = prefs.getBool(_kDailyTarot) ?? true;
      for (final art in neuesArten) {
        _neues[art] = prefs.getBool('push_pref_$art') ?? true;
      }
      _gesammelt = prefs.getBool(_kGesammelt) ?? true;
      if (kDebugMode) {
        debugPrint('🔔 PushPreferences hydriert (master=$_master)');
      }
      // Switches set by an older version or without internet.
      if (prefs.getBool(_kOnServer) != true && serverDisabledTypes.isNotEmpty) {
        unawaited(_sendToServer());
      }
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ PushPreferences init failed: $e');
    }
  }

  // ── Synchrone Reads (von PushNotificationManager genutzt) ─────────────

  bool get isMasterEnabled => _master;

  /// Ist der Notification-Typ aktuell aktiv? Wird von PushNotificationManager
  /// vor `_showLocal` geprüft. False → Notification wird verworfen.
  bool isTypeEnabled(String type) {
    if (!_master) return false;
    switch (type) {
      case 'chat_message':
        return _chat;
      case 'mention':
      case 'chat_mention':
        return _mention;
      case 'reply':
        return _reply;
      case 'like':
        return _like;
      case 'comment':
      case 'message':
        return _comment;
      case 'follow':
        return _follow;
      case 'article':
      case 'new_article':
        return _article;
      case 'achievement':
      case 'level_up':
      case 'weekly_summary':
      case 'system':
        return _system;
      case 'neu_buch':
      case 'neu_akte':
      case 'neu_ort':
      case 'neu_video':
        return neues(type);
      default:
        // Unbekannte Typen durchlassen (Forward-Compat)
        return true;
    }
  }

  /// What the server must not send, in the form of its column
  /// `disabled_types`.
  List<String> get serverDisabledTypes => [
        for (final t in serverTypes)
          if (!isTypeEnabled(t)) t,
      ];

  // ── UI-Reads (Bool-Getter pro Toggle) ─────────────────────────────────

  bool get chat => _chat;
  bool get mention => _mention;
  bool get reply => _reply;
  bool get like => _like;
  bool get comment => _comment;
  bool get follow => _follow;
  bool get article => _article;
  bool get system => _system;
  bool get dailyTarot => _dailyTarot;
  bool neues(String art) => _neues[art] ?? true;

  /// One message a day for everything new instead of one each.
  bool get neuesGesammelt => _gesammelt;

  // ── Writes (UI ruft diese Setter) ──────────────────────────────────────

  Future<void> setMaster(bool v) async {
    _master = v;
    await _persist(_kEnabledMaster, v);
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
  }

  Future<void> setChat(bool v) async {
    _chat = v;
    await _persist(_kEnabledChat, v);
  }

  Future<void> setMention(bool v) async {
    _mention = v;
    await _persist(_kEnabledMention, v);
  }

  Future<void> setReply(bool v) async {
    _reply = v;
    await _persist(_kEnabledReply, v);
  }

  Future<void> setLike(bool v) async {
    _like = v;
    await _persist(_kEnabledLike, v);
  }

  Future<void> setComment(bool v) async {
    _comment = v;
    await _persist(_kEnabledComment, v);
  }

  Future<void> setFollow(bool v) async {
    _follow = v;
    await _persist(_kEnabledFollow, v);
  }

  Future<void> setArticle(bool v) async {
    _article = v;
    await _persist(_kEnabledArticle, v);
  }

  Future<void> setSystem(bool v) async {
    _system = v;
    await _persist(_kEnabledSystem, v);
  }

  Future<void> setDailyTarot(bool v) async {
    _dailyTarot = v;
    await _persist(_kDailyTarot, v);
  }

  Future<void> setNeues(String art, bool v) async {
    _neues[art] = v;
    await _persist('push_pref_$art', v);
  }

  Future<void> setNeuesGesammelt(bool v) async {
    _gesammelt = v;
    await _persist(_kGesammelt, v);
  }

  Future<void> _persist(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
      await prefs.setBool(_kOnServer, false);
      _changeController.add(null);
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ PushPreferences persist failed: $e');
    }
    unawaited(_sendToServer());
  }

  Future<void> _sending = Future<void>.value();

  /// One after the other, so quick taps cannot overtake each other.
  Future<void> _sendToServer() => _sending = _sending.then((_) => _send());

  Future<void> _send() async {
    try {
      final db = Supabase.instance.client;
      final uid = db.auth.currentUser?.id;
      if (uid == null) return;
      final types = serverDisabledTypes;
      final row = <String, dynamic>{
        'disabled_types': types,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };
      // dnd_until of an existing row stays as it is.
      final changed = await db
          .from('user_push_preferences')
          .update(row)
          .eq('user_id', uid)
          .select('user_id');
      if (changed.isEmpty) {
        await db
            .from('user_push_preferences')
            .insert(<String, dynamic>{'user_id': uid, ...row});
      }
      if (listEquals(types, serverDisabledTypes)) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_kOnServer, true);
      }
    } catch (e) {
      // Tried again at the next change or start; the phone filters meanwhile.
      if (kDebugMode) debugPrint('⚠️ PushPreferences server: $e');
    }
  }

  Future<void> dispose() async {
    await _changeController.close();
  }
}
