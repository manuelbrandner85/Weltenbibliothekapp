/// 🎥 LIVEKIT CALL SERVICE
///
/// Kapselt die Token-Beschaffung, Room-Connect-Logik und Track-Toggles
/// (Mikrofon, Kamera, Bildschirm-Teilen, Hand heben).
///
/// **Token-Flow:**
///   1. Client holt Supabase-Access-Token aus aktueller Session
///   2. POST ${workerUrl}/api/livekit/token mit { roomName, displayName }
///   3. Der Worker antwortet mit { token, url } (kurzlebig, die App erneuert)
///   4. Room.connect(url, token) → live
///
/// **Track-Flow** (Phase 2):
///   - Mikrofon wird beim Beitritt automatisch aktiviert (nach Permission-OK)
///   - Kamera/Bildschirm-Teilen sind opt-in via Toggle
///   - Hand-heben wird als participant.attributes.handRaised gesetzt
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math' show Random;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:livekit_client/livekit_client.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart'
    if (dart.library.html) '../stubs/flutter_webrtc_stub.dart' as rtc;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'offline_sync_service.dart' show OfflineSyncService, NetworkState;

import '../config/api_config.dart';
import 'audio_feedback_service.dart';
import 'calls/call_extras.dart' show callSignalType;
import 'cowatch_service.dart';
import 'incall_chat_service.dart';
import 'live_caption_service.dart';
import 'wb_gender_store.dart';
import '../widgets/live/wb_call_avatar.dart';
import 'voice_session_service.dart';
import 'live_audio_state.dart';
import 'live_foreground.dart';
import 'live_tools.dart';
import 'phone_sound.dart';
import 'live_community_service.dart';
import 'live_picture_show.dart';
import 'live_show_service.dart';
import 'live_tools_service.dart';
import 'live_stage.dart';
import 'live_stage_service.dart';
import 'restriction_guard.dart';
import 'upload_auth.dart';

/// Verbindungs-Phasen — granular damit die UI passende Indicator zeigen kann.
enum LiveKitConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
  error,
}

/// 🔁 Bundle 2 (B2): Layout-Modus für den Group-Call-Screen.
///   - gallery: alle Teilnehmer gleich groß im Grid (Standard, gut für 2-6)
///   - speaker: aktiver Sprecher GROSS, andere als kleiner Strip unten
enum LiveKitViewMode { gallery, speaker, circle }

/// 📶 Bundle 2 (B2): Verbindungs-Qualität pro Teilnehmer.
enum LiveKitParticipantQuality {
  excellent,
  good,
  poor,
  lost,
  unknown,
}

/// 💖 Bundle 4: Reaction-Event (Send + Receive via LiveKit DataChannel).
class ReactionEvent {
  final String emoji;
  final String fromIdentity;
  final String fromName;
  final DateTime timestamp;
  const ReactionEvent({
    required this.emoji,
    required this.fromIdentity,
    required this.fromName,
    required this.timestamp,
  });
}

class LiveKitCallService extends ChangeNotifier {
  LiveKitCallService() {
    // L5: Auf Netzwerk-Wechsel hören (Wifi → Mobilfunk, oder umgekehrt).
    // Wenn der User mid-call das Netzwerk wechselt, triggern wir einen
    // Auto-Reconnect statt darauf zu warten dass LiveKit das selbst merkt.
    _networkSub = OfflineSyncService().networkStateStream.listen((state) {
      if (state == NetworkState.online &&
          _connectionState == LiveKitConnectionState.disconnected &&
          !_userInitiatedLeave &&
          _roomName != null) {
        if (kDebugMode) {
          debugPrint('🌐 Netzwerk wieder online → Auto-Reconnect triggern');
        }
        _scheduleAutoReconnect();
      }
    });
  }
  StreamSubscription<NetworkState>? _networkSub;

  Room? _room;
  EventsListener<RoomEvent>? _listener;
  Timer? _durationTimer;
  Timer? _tokenRefreshTimer;

  /// Bundle 4.5/4.6: Granulare Notifier — UI-Komponenten lauschen nur auf
  /// das, was sie wirklich brauchen. Vorher rief `notifyListeners()` bei
  /// jedem Sekunden-Tick UND bei jedem ActiveSpeaker-Update den GANZEN
  /// GroupCallScreen mit AnimatedBackground neu auf → Akku-Drain + Stottern.
  /// Jetzt:
  ///   - durationNotifier feuert pro Sekunde — nur das Timer-Label rebuildet
  ///   - speakersNotifier feuert auf Sprecher-Wechsel — nur die Tile-Glows
  final ValueNotifier<int> durationNotifier = ValueNotifier<int>(0);
  final ValueNotifier<Set<String>> speakersNotifier =
      ValueNotifier<Set<String>>(const <String>{});

  /// Current LiveKit token. The worker reads it to know who leads.
  String _currentToken = '';
  String get currentToken => _currentToken;

  // Connection watch: weak for a while -> sound only, with a way back.
  final NetWatch _netWatch = NetWatch();
  bool _autoAudioOnly = false;
  bool _netRecovered = false;

  /// This phone's connection is weak right now.
  bool get netWeak => _netWatch.grade == NetGrade.weak;

  /// Sound only was switched on because of the connection.
  bool get autoAudioOnly => _autoAudioOnly;

  /// The connection is good again since a while (offer the picture back).
  bool get netRecovered => _netRecovered;

  /// Removed from the room by the leader (no automatic return).
  bool _removedByLeader = false;
  bool get removedByLeader => _removedByLeader;

  /// Letzte Connect-Parameter — gebraucht für Token-Refresh + Reconnect.
  String? _activeWorld;
  String? _activeDisplayName;
  String? _activeAvatarUrl;

  // ── State ──────────────────────────────────────────────────────────────────

  LiveKitConnectionState _connectionState = LiveKitConnectionState.disconnected;
  String? _roomName;
  String? _world;
  String? _errorMessage;

  // L3: Auto-Reconnect-State — bei unerwartetem Disconnect bis zu 5x retry'en.
  bool _userInitiatedLeave = false;
  int _reconnectAttempt = 0;
  static const int _maxReconnectAttempts = 5;
  Timer? _reconnectTimer;
  bool _isReconnecting = false;
  int get reconnectAttempt => _reconnectAttempt;
  bool get isAutoReconnecting => _isReconnecting;
  int _callDurationSeconds = 0;
  String? _pinnedIdentity;
  bool _autoSpeakerFocus = true;

  // Track-Toggle State
  bool _micEnabled = false;
  bool _cameraEnabled = false;
  bool _screenShareEnabled = false;
  bool _handRaised = false;

  // 🎧 Bundle 1: Audio-Only-Modus — Kamera/Video komplett aus, spart Akku +
  // Bandbreite massiv. Ideal für lange Calls oder schwache Netze.
  // Wenn aktiv, wird beim Join die Kamera nicht mehr automatisch
  // angeboten und Camera-Toggle ist deaktiviert.
  bool _audioOnlyMode = false;
  bool get audioOnlyMode => _audioOnlyMode;

  // 🔁 Bundle 2: Layout-Modus (gallery vs. speaker-view)
  // The circle stage is the room's own look; gallery and speaker stay.
  LiveKitViewMode _viewMode = LiveKitViewMode.circle;
  LiveKitViewMode get viewMode => _viewMode;
  void setViewMode(LiveKitViewMode mode) {
    if (_viewMode == mode) return;
    _viewMode = mode;
    notifyListeners();
  }

  void toggleViewMode() {
    setViewMode(switch (_viewMode) {
      LiveKitViewMode.circle => LiveKitViewMode.speaker,
      LiveKitViewMode.speaker => LiveKitViewMode.gallery,
      LiveKitViewMode.gallery => LiveKitViewMode.circle,
    });
  }

  /// Avatar-URL des lokalen Users — wird beim Connect via setAttributes
  /// an alle Teilnehmer gebroadcastet damit ihre UI sie zeigen kann.
  String? _localAvatarUrl;
  String? get localAvatarUrl => _localAvatarUrl;

  /// Loudspeaker (true) or earpiece (false). Live rooms use the loudspeaker;
  /// a voice call starts at the ear like a phone call.
  bool _speakerOn = true;
  bool get speakerOn => _speakerOn;

  Future<void> setSpeaker(bool on) async {
    _speakerOn = on;
    notifyListeners();
    if (!isConnected) return;
    try {
      await Hardware.instance.setPreferSpeakerOutput(on);
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ setSpeaker failed: $e');
    }
    if (!isConnected) return;
    LiveAudioState.hold(this, speaker: on);
    await _holdTalkSound();
  }

  String? _localDisplayName;

  /// Gender from the profile. It never leaves the phone: only the chosen
  /// figure number is shared, and only without a profile picture.
  WbGender _localGender = WbGender.none;

  // ── Getters ────────────────────────────────────────────────────────────────

  Room? get room => _room;
  LiveKitConnectionState get connectionState => _connectionState;
  bool get isConnected => _connectionState == LiveKitConnectionState.connected;
  String? get roomName => _roomName;
  String? get world => _world;
  String? get localDisplayName => _localDisplayName;
  String? get errorMessage => _errorMessage;
  int get callDurationSeconds => _callDurationSeconds;

  String? get pinnedIdentity => _pinnedIdentity;
  bool get autoSpeakerFocus => _autoSpeakerFocus;

  bool get micEnabled => _micEnabled;
  bool get cameraEnabled => _cameraEnabled;
  bool get cameraToggleInFlight => _cameraToggleInFlight;
  bool get screenShareEnabled => _screenShareEnabled;
  bool get handRaised => _handRaised;

  // 💖 Bundle 4: Floating Reactions
  // Stream von empfangenen Reactions für die Floating-Animation-Layer.
  // Jedes Event: ReactionEvent { emoji, fromIdentity, fromName, timestamp }.
  // Bewusst NICHT broadcastet zurück — wir haben Send + Empfang via
  // LiveKit DataChannel, keine zusätzliche Persistenz.
  final StreamController<ReactionEvent> _reactionsCtrl =
      StreamController<ReactionEvent>.broadcast();
  Stream<ReactionEvent> get reactionsStream => _reactionsCtrl.stream;

  // Private calls: hold, summary consent and transcript pieces travel as
  // data messages of [callSignalType]. Old app versions ignore the type.
  final StreamController<Map<String, dynamic>> _callSignalCtrl =
      StreamController<Map<String, dynamic>>.broadcast();

  /// Call signals from the other phones (raw JSON, with 'from' = identity).
  Stream<Map<String, dynamic>> get callSignals => _callSignalCtrl.stream;

  /// Sends one call signal to [to] (identities), or to everybody in the
  /// room. Returns false when it could not be sent.
  Future<bool> sendCallSignal(Map<String, Object> data,
      {List<String>? to}) async {
    final lp = _room?.localParticipant;
    if (lp == null) return false;
    try {
      await lp.publishData(utf8.encode(jsonEncode(data)),
          reliable: true, destinationIdentities: to);
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ call signal failed: $e');
      return false;
    }
  }

  /// Sets (or with an empty [value] clears) one own participant attribute.
  Future<bool> setOwnAttribute(String key, String value) async {
    final lp = _room?.localParticipant;
    if (lp == null) return false;
    try {
      final next = Map<String, String>.from(lp.attributes);
      if (value.isEmpty) {
        next[key] = '';
      } else {
        next[key] = value;
      }
      lp.setAttributes(next);
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ attribute $key failed: $e');
      return false;
    }
  }

  /// Attributes of a remote participant (empty when unknown).
  Map<String, String> remoteAttributesOf(String identity) {
    final r = _room;
    if (r == null) return const {};
    for (final p in r.remoteParticipants.values) {
      if (p.identity == identity) return p.attributes;
    }
    return const {};
  }

  /// Own connection quality as LiveKit grades it.
  ConnectionQuality get localConnectionQuality =>
      _room?.localParticipant?.connectionQuality ?? ConnectionQuality.unknown;

  /// Private calls keep the microphone open while muted (nothing is sent),
  /// so the call screen can notice speaking while muted. Live rooms keep
  /// the old behaviour: muting stops the microphone.
  bool _keepMicOpenOnMute = false;
  bool get keepMicOpenOnMute => _keepMicOpenOnMute;
  set keepMicOpenOnMute(bool v) {
    // Only before joining: muting and unmuting must use the same way.
    if (_room == null) _keepMicOpenOnMute = v;
  }

  static const AudioCaptureOptions _openMicOptions = AudioCaptureOptions(
    noiseSuppression: true,
    echoCancellation: true,
    autoGainControl: true,
    highPassFilter: true,
    typingNoiseDetection: true,
    stopAudioCaptureOnMute: false,
  );

  /// Loudness 0..1 of the own microphone as WebRTC measures it before
  /// sending, also while muted (only with [keepMicOpenOnMute]). Null when
  /// the phone reports no level.
  Future<double?> localMicSourceLevel() async {
    final lp = _room?.localParticipant;
    if (lp == null) return null;
    try {
      for (final pub in lp.audioTrackPublications) {
        if (pub.source != TrackSource.microphone) continue;
        final t = pub.track;
        if (t == null) continue;
        final stats = await t.getSenderStats();
        final level = stats?.audioSourceStats?.audioLevel;
        if (level == null) return null;
        return level.toDouble().clamp(0.0, 1.0);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ mic level: $e');
    }
    return null;
  }

  /// True when a Bluetooth or wired headset can play the call.
  Future<bool> headsetConnected() async {
    if (kIsWeb) return false;
    try {
      final outs = await Hardware.instance.audioOutputs();
      return outs.any((d) =>
          d.deviceId == 'bluetooth' ||
          d.deviceId == 'wired-headset' ||
          d.label.toLowerCase().contains('bluetooth'));
    } catch (_) {
      return false;
    }
  }

  /// Changes of the audio devices (a headset comes or goes).
  Stream<List<MediaDevice>> get audioDeviceChanges =>
      Hardware.instance.onDeviceChange.stream;

  /// 💖 Bundle 4: Reaction senden — broadcastet via LiveKit DataChannel
  /// an alle Teilnehmer im Raum. Selbst-Echo: das Event wird auch lokal
  /// gefeuert damit der Sender die eigene Reaction sieht.
  Future<void> sendReaction(String emoji) async {
    final room = _room;
    final lp = room?.localParticipant;
    if (room == null || lp == null) return;
    final payload = jsonEncode({
      'type': 'reaction',
      'emoji': emoji,
    });
    try {
      await lp.publishData(
        utf8.encode(payload),
        reliable: false,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ sendReaction failed: $e');
    }
    // Selbst-Echo damit der Sender die eigene Reaction sieht
    LiveCommunityService.instance.noteReaction(lp.identity);
    _reactionsCtrl.add(ReactionEvent(
      emoji: emoji,
      fromIdentity: lp.identity,
      fromName: lp.name.isNotEmpty ? lp.name : 'Du',
      timestamp: DateTime.now(),
    ));
  }

  /// Anzahl der entfernten Teilnehmer (ohne lokalen User).
  int get remoteParticipantCount => _room?.remoteParticipants.length ?? 0;

  /// Gesamt-Teilnehmerzahl inkl. lokalem User.
  int get totalParticipantCount =>
      remoteParticipantCount + (_room?.localParticipant != null ? 1 : 0);

  /// Liste der entfernten Teilnehmer-Namen für UI-Anzeige.
  /// Sortiert nach Identity damit die Reihenfolge stabil bleibt wenn
  /// Teilnehmer joinen/leaven (sonst springen Tiles im Grid hin und her).
  List<String> get remoteParticipantNames {
    final r = _room;
    if (r == null) return const [];
    final sorted = r.remoteParticipants.values.toList()
      ..sort((a, b) => a.identity.compareTo(b.identity));
    return sorted
        .map((p) => p.name.isNotEmpty ? p.name : (p.identity))
        .toList();
  }

  /// Lokaler Video-Track (Kamera) wenn aktiv — für UI-Rendering.
  VideoTrack? get localVideoTrack {
    final lp = _room?.localParticipant;
    if (lp == null) return null;
    for (final pub in lp.videoTrackPublications) {
      // Nur Kamera-Track, nicht Screen-Share
      if (pub.source == TrackSource.camera && pub.track != null) {
        return pub.track as VideoTrack;
      }
    }
    return null;
  }

  /// Liste aller Remote-Video-Tracks für UI — Reihenfolge stabil per identity.
  /// LinkedHashMap behält die Insertion-Reihenfolge → wir sortieren beim
  /// Befüllen nach Identity, damit das Grid synchron mit
  /// `remoteParticipantNames` bleibt und Tiles nicht springen.
  Map<String, VideoTrack?> get remoteVideoTracks {
    final r = _room;
    if (r == null) return const {};
    final sorted = r.remoteParticipants.values.toList()
      ..sort((a, b) => a.identity.compareTo(b.identity));
    final map = <String, VideoTrack?>{};
    for (final p in sorted) {
      VideoTrack? track;
      for (final pub in p.videoTrackPublications) {
        if (pub.source == TrackSource.camera &&
            pub.subscribed &&
            pub.track != null) {
          track = pub.track as VideoTrack;
          break;
        }
      }
      map[p.identity] = track;
    }
    return map;
  }

  /// 📶 Bundle 2: Verbindungs-Qualität eines Teilnehmers (für Tile-Indikator).
  /// Funktioniert für lokal + remote.
  LiveKitParticipantQuality connectionQualityFor(String identity) {
    final r = _room;
    if (r == null) return LiveKitParticipantQuality.unknown;
    final lp = r.localParticipant;
    if (lp != null && lp.identity == identity) {
      return _mapQuality(lp.connectionQuality);
    }
    final p = r.remoteParticipants.values
        .where((p) => p.identity == identity)
        .firstOrNull;
    if (p == null) return LiveKitParticipantQuality.unknown;
    return _mapQuality(p.connectionQuality);
  }

  LiveKitParticipantQuality _mapQuality(dynamic q) {
    // livekit_client.ConnectionQuality enum als String matchen damit wir
    // robust über Versions-Drift sind.
    final s = q?.toString().toLowerCase() ?? '';
    if (s.contains('excellent')) return LiveKitParticipantQuality.excellent;
    if (s.contains('good')) return LiveKitParticipantQuality.good;
    if (s.contains('poor')) return LiveKitParticipantQuality.poor;
    if (s.contains('lost')) return LiveKitParticipantQuality.lost;
    return LiveKitParticipantQuality.unknown;
  }

  /// Hat ein bestimmter Remote-Teilnehmer Mic aktiv?
  bool isRemoteMicActive(String identity) {
    final r = _room;
    if (r == null) return false;
    final p = r.remoteParticipants.values
        .where((p) => p.identity == identity)
        .firstOrNull;
    if (p == null) return false;
    for (final pub in p.audioTrackPublications) {
      if (!pub.muted) return true;
    }
    return false;
  }

  // ── Connection-Lifecycle ───────────────────────────────────────────────────

  /// Tritt einem LiveKit-Raum bei. Wirft eine Exception mit deutscher
  /// Fehlermeldung wenn der Token-Endpoint failt oder die Verbindung scheitert.
  Future<void> joinRoom({
    required String roomName,
    required String world,
    String? displayName,
    String? avatarUrl,
    bool audioOnly = false,
    bool initialMicEnabled = true,
    bool speaker = true,
  }) async {
    if (RestrictionGuard.instance.isRestricted(liveArea(roomName))) {
      throw Exception('Dieser Bereich ist gerade für dich gesperrt.');
    }
    _speakerOn = speaker;
    // Avatar-URL + Display-Name für später (Mini-Bar & Re-Open)
    _localAvatarUrl = avatarUrl;
    _localDisplayName = displayName;
    _localGender = await WbGenderStore.load();
    _audioOnlyMode = audioOnly;
    if (!ApiConfig.isLivekitEnabled) {
      throw Exception(
          'Sprach-Anruf ist nicht konfiguriert (LIVEKIT_URL fehlt).');
    }
    if (_connectionState == LiveKitConnectionState.connecting ||
        _connectionState == LiveKitConnectionState.connected) {
      return;
    }

    // L3: Bei explizitem Re-Join aus User-UI Flag zurücksetzen
    if (!_isReconnecting) {
      _userInitiatedLeave = false;
      _reconnectAttempt = 0;
    }

    _setState(LiveKitConnectionState.connecting);
    // From here on nobody else may put the phone back to normal sound.
    LiveAudioState.hold(this, speaker: speaker);
    _deadMic.reset();
    _roomName = roomName;
    _world = world;
    _errorMessage = null;
    _pinnedIdentity = null;
    _micEnabled = false;
    _cameraEnabled = false;
    _screenShareEnabled = false;
    _handRaised = false;

    try {
      // Mikrofon-Permission bevor Room-Connect — sonst kann LiveKit kein
      // Audio-Track publishen.
      // Crash-safe: try-catch um das gesamte Permission-Request — auf manchen
      // Geräten (Samsung OneUI, Xiaomi MIUI) kann der native Permission-Dialog
      // einen App-Lifecycle-Event triggern der zum Crash führt.
      PermissionStatus micStatus;
      try {
        micStatus = await Permission.microphone.request();
      } catch (e) {
        if (kDebugMode) {
          debugPrint('⚠️ Mikrofon-Permission-Request crashed: $e');
        }
        // Fallback: Status prüfen statt erneut zu requesten
        try {
          micStatus = await Permission.microphone.status;
        } catch (_) {
          micStatus = PermissionStatus.denied;
        }
      }
      if (!micStatus.isGranted) {
        throw Exception(
            'Mikrofon-Berechtigung fehlt. Bitte in den App-Einstellungen erlauben.');
      }

      // L7: Bluetooth-Connect-Permission (Android 12+) damit Mikrofon-Audio
      // zu Bluetooth-Headsets geroutet werden kann. Best-effort — wenn der
      // User die Permission ablehnt funktioniert der Call trotzdem über das
      // Telefon-Mikrofon, nur Headset-Routing geht dann nicht.
      try {
        final btStatus = await Permission.bluetoothConnect.request();
        if (kDebugMode) {
          debugPrint('🎧 Bluetooth-Permission: ${btStatus.name}');
        }
      } catch (_) {
        // Permission existiert nicht auf älteren Android-Versionen oder iOS
      }

      final supabase = Supabase.instance.client;

      // WICHTIG: Anon-Session NICHT abmelden — sie wird vom Chat-Screen für
      // JWT-authentifizierte Requests (Edit/Delete via Worker) benötigt.
      // Anon-Sessions stören LiveKit nicht (Token kommt von Edge Function,
      // nicht von der Supabase-Session direkt).

      // Edge Function akzeptiert sowohl echten User-Bearer-Token als auch
      // anon-key-only (Guest-Modus). Wir versuchen beide:
      //   1. Wenn echte Session vorhanden: Bearer = User-Access-Token
      //   2. Sonst: Bearer = Anon-Key (Edge-Function-Auth über apikey-Header)
      // Damit funktioniert LiveKit auch ohne Supabase-Account und es wird
      // KEIN automatischer Anonymous-Signup erzwungen.
      await _freshSignIn();
      final session = supabase.auth.currentSession;
      final bearerToken = session?.accessToken ?? ApiConfig.supabaseAnonKey;
      if (kDebugMode) {
        debugPrint(
            '🔑 LiveKit token: ${session != null ? "user-session" : "guest (anon-key)"}');
      }

      // Stabile Guest-ID (UUID-ähnlich, persistent in SharedPreferences)
      // damit Reconnects als gleicher User auftauchen UND mehrere Geräte
      // mit gleichem Display-Name nicht in Identity-Clash geraten.
      final guestId = await _getOrCreateClientGuestId();

      // L1: Token-Fetch mit Exponential-Backoff.
      // Mobilfunk-/Hotel-WLAN-/Captive-Portal-Setups failen oft auf den ersten
      // Request, kommen aber beim 2. oder 3. Versuch durch. Backoff: 2s, 5s, 15s.
      // Gesamt-Budget: ~25s vor User-Fehler statt 15s.
      final tokenBody = jsonEncode({
        'roomName': roomName,
        if (displayName != null) 'displayName': displayName,
        'clientGuestId': guestId,
      });
      const tokenRetryDelays = [
        Duration(seconds: 2),
        Duration(seconds: 5),
        Duration(seconds: 15),
      ];
      http.Response? tokenRes;
      Object? lastTokenErr;
      for (var attempt = 0; attempt <= tokenRetryDelays.length; attempt++) {
        try {
          tokenRes = await http
              .post(
                Uri.parse(ApiConfig.livekitTokenUrl),
                headers: {
                  'Content-Type': 'application/json',
                  'Authorization': 'Bearer $bearerToken',
                  'apikey': ApiConfig.supabaseAnonKey,
                },
                body: tokenBody,
              )
              .timeout(const Duration(seconds: 8));
          // 5xx + 429 (Rate-Limit/Infra) → retry; andere 4xx → sofort abbrechen
          if ((tokenRes.statusCode >= 500 || tokenRes.statusCode == 429) &&
              attempt < tokenRetryDelays.length) {
            lastTokenErr = 'HTTP ${tokenRes.statusCode}';
            tokenRes = null;
            await Future<void>.delayed(tokenRetryDelays[attempt]);
            continue;
          }
          break;
        } catch (e) {
          lastTokenErr = e;
          if (attempt < tokenRetryDelays.length) {
            if (kDebugMode) {
              debugPrint(
                  '🔁 Token-Fetch Versuch ${attempt + 1} fehlgeschlagen ($e), retry in ${tokenRetryDelays[attempt].inSeconds}s');
            }
            await Future<void>.delayed(tokenRetryDelays[attempt]);
            continue;
          }
          throw Exception(
            'Token-Server nicht erreichbar — möglicherweise Firewall oder '
            'Captive-Portal aktiv. Bitte Netzwerk prüfen. ($e)',
          );
        }
      }
      if (tokenRes == null) {
        throw Exception(
          'Token-Server antwortet nicht nach mehreren Versuchen. '
          'Bitte erneut versuchen. (Letzter Fehler: $lastTokenErr)',
        );
      }

      if (tokenRes.statusCode != 200) {
        String msg = 'Token-Server Fehler (${tokenRes.statusCode})';
        try {
          final body = jsonDecode(tokenRes.body);
          if (body is Map && body['error'] is String) {
            msg = body['error'] as String;
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint('⚠️ [LiveKit] Token-Error-Parse fehlgeschlagen: $e');
          }
        }
        throw Exception(msg);
      }

      final tokenData = jsonDecode(tokenRes.body) as Map<String, dynamic>;
      final token = tokenData['token'] as String?;
      final urlFromServer = (tokenData['url'] as String?) ?? '';
      final livekitUrl =
          urlFromServer.isNotEmpty ? urlFromServer : ApiConfig.livekitUrl;
      if (token == null || token.isEmpty) {
        throw Exception('Server lieferte kein gültiges Token.');
      }
      _currentToken = token;
      _removedByLeader = false;
      if (livekitUrl.isEmpty) {
        throw Exception('Keine LiveKit-Server-URL verfügbar.');
      }

      if (kDebugMode) {
        debugPrint('🎥 LiveKit: connecting to $livekitUrl room=$roomName …');
      }

      // 🎙️ Bundle 1: High-End-Audio
      // - noiseSuppression: WebRTC RNNoise filtert Tastatur, Lüfter, Verkehr
      // - echoCancellation: verhindert Feedback wenn User über Lautsprecher hört
      // - autoGainControl: gleicht laute/leise Stimmen automatisch aus
      // - highPassFilter: filtert Frequenzen unter 80Hz (Brummen, Wind, Pop)
      // - typingNoiseDetection: erkennt + dämpft Tastatur-Klicks gezielt
      // Alle 5 zusammen: Pro-Sound-Qualität wie Krisp/Zoom — ohne Extra-Library.
      final room = Room(
        roomOptions: const RoomOptions(
          adaptiveStream: true,
          dynacast: true,
          defaultAudioCaptureOptions: AudioCaptureOptions(
            noiseSuppression: true,
            echoCancellation: true,
            autoGainControl: true,
            highPassFilter: true,
            typingNoiseDetection: true,
          ),
          defaultAudioPublishOptions: AudioPublishOptions(
            dtx:
                true, // Discontinuous Transmission — spart Bandbreite bei Stille
          ),
          defaultVideoPublishOptions: VideoPublishOptions(
            simulcast: true,
          ),
        ),
      );
      _room = room;

      // Room-Events abonnieren — UI muss State-Wechsel widerspiegeln
      // (Disconnect, Reconnect, Teilnehmer-Wechsel, neue Tracks).
      _attachRoomListener(room);

      // Connect-Optionen mit Auto-Subscribe — sonst hören Teilnehmer einander nicht.
      // Hard-Timeout 60s: ohne den hängt die UI bei NAT/Firewall-Problemen
      // ewig in "verbinde..." weil LiveKit intern endlos retried.
      // Mobile/CGNAT-Netzwerke brauchen oft 15-25s für ICE-Gathering,
      // 30s war zu knapp für slow LTE/3G.
      //
      // ICE-Server-Config: coturn auf 72.62.154.95:3478 als TURN-Relay
      // damit User hinter symmetrischem NAT (Firmen-VPN, manche CGNAT)
      // auch durchkommen. STUN-Server (Google) als Fallback für die
      // initiale Public-IP-Erkennung.
      // Creds sind public (auch im Repo) — abuse-mitigated via coturn
      // Rate-Limits + denied-peer-ip für private Subnetze.
      // L10: ICE-Gathering-Duration messen für Diagnose
      // Phone audio in call mode before connecting: the call stream, voice
      // processing of the phone and the volume keys work on the call.
      await _usePhoneCallAudio();

      final iceStart = DateTime.now();

      await room
          .connect(
        livekitUrl,
        token,
        connectOptions: ConnectOptions(
          autoSubscribe: true,
          // L2: STUN + TURN Server — universelle Konnektivität.
          //
          // STUN: Public-IP-Erkennung für direkten P2P (günstiger Pfad).
          // TURN: Relay für User hinter symmetrischem NAT, CGNAT, Hotel-WiFi,
          //   Firmen-VPN, ausländische SIM-Karten — ohne TURN kommen diese
          //   NIE durch und die App crasht/hängt bei ICE-Gathering.
          //
          // coturn läuft auf dem Hostinger VPS (72.62.154.95:3478).
          // Creds sind public — abuse-mitigated via coturn rate-limits
          // + denied-peer-ip für private Subnetze.
          //
          // Meek-TURN auf Port 443 (TLS): Durchdringt auch Firewalls
          // die nur HTTPS (443) erlauben — Hotel-Captive-Portals, Firmen-Netze.
          rtcConfiguration: RTCConfiguration(
            iceServers: [
              // STUN — öffentliche IP-Erkennung (kostenlos, schnell)
              const RTCIceServer(urls: ['stun:stun.l.google.com:19302']),
              const RTCIceServer(urls: ['stun:stun1.l.google.com:19302']),
              const RTCIceServer(urls: ['stun:stun.cloudflare.com:3478']),
              // TURN/UDP — schnellster Relay-Pfad für CGNAT/NAT
              RTCIceServer(
                urls: ['turn:72.62.154.95:3478?transport=udp'],
                username: 'wbuser',
                credential: 'wbturn2025!',
              ),
              // TURN/TCP — Fallback wenn UDP blockiert (manche Firmen-Netze)
              RTCIceServer(
                urls: ['turn:72.62.154.95:3478?transport=tcp'],
                username: 'wbuser',
                credential: 'wbturn2025!',
              ),
              // TURNS/TLS auf 443 — ultimativer Fallback: durchdringt
              // selbst Firewalls die nur HTTPS erlauben (Hotel, Flughafen)
              RTCIceServer(
                urls: ['turns:72.62.154.95:443?transport=tcp'],
                username: 'wbuser',
                credential: 'wbturn2025!',
              ),
            ],
          ),
        ),
      )
          .timeout(
        // L4: 120s statt 90s — bei 2G/3G + multi-stage TURN-Fallback
        // braucht ICE-Gathering bis zu 100s (DNS + STUN-Probes + TURN-Allocate
        // pro Kandidat mal 4 Protokolle = sehr langsam).
        const Duration(seconds: 120),
        onTimeout: () {
          // L6: Klarerer Fehlertext der Diagnose erlaubt
          throw Exception(
            'ICE-Verbindung fehlgeschlagen nach 120s. '
            'Wahrscheinlich blockiert dein Netzwerk WebRTC '
            '(UDP gesperrt oder symmetrisches NAT). '
            'Bitte ein anderes Netzwerk versuchen (Mobilfunk ↔ WLAN).',
          );
        },
      );

      // L10: Loggen wie lange ICE-Gathering wirklich dauerte
      final iceDuration = DateTime.now().difference(iceStart);
      if (kDebugMode) {
        debugPrint('⏱️  ICE-Gathering: ${iceDuration.inMilliseconds}ms');
      }

      if (kDebugMode) {
        debugPrint('✅ LiveKit: connected — '
            'localId=${room.localParticipant?.identity}, '
            'remoteParticipants=${room.remoteParticipants.length}');
      }

      // Avatar-URL als Attribut SOFORT nach connect setzen — vor allen anderen
      // async Operationen. Sonst sehen Remote-Teilnehmer den lokalen User
      // bis zu mehrere Sekunden ohne Avatar (Race mit FG-Service-Init).
      final hasAvatar = avatarUrl != null && avatarUrl.isNotEmpty;
      final lpId = room.localParticipant?.identity ?? '';
      // Without a picture others see a statue: share its number, never the
      // gender itself.
      final figure = (!hasAvatar && _localGender != WbGender.none)
          ? wbCallAvatarIndex(lpId, _localGender)
          : null;
      if (hasAvatar || figure != null) {
        try {
          final lp = room.localParticipant;
          if (lp != null) {
            lp.setAttributes({
              ...lp.attributes,
              if (hasAvatar) 'avatarUrl': avatarUrl,
              if (figure != null) 'figure': '$figure',
            });
          }
          if (kDebugMode) {
            debugPrint('🖼️  Avatar-URL gebroadcastet: $avatarUrl');
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint('⚠️ Avatar-broadcast failed: $e');
          }
        }
      }

      // Foreground-Service starten damit der Anruf weiter läuft wenn der
      // User die App minimiert ODER der Bildschirm in Standby geht.
      final bgOk = await LiveForeground.start();
      if (kDebugMode) {
        debugPrint(bgOk
            ? '🌙 Background-Service aktiviert -- Anruf läuft auch minimiert und bei Standby'
            : '⚠️ Background-Service nicht aktivierbar');
      }

      // Mikrofon beim Beitritt je nach User-Wunsch aktivieren.
      // initialMicEnabled=true (Standard) → Mikrofon an.
      // initialMicEnabled=false → stumm beitreten (Zuhörer-Modus).
      try {
        await room.localParticipant?.setMicrophoneEnabled(initialMicEnabled);
        _micEnabled = initialMicEnabled;
        if (kDebugMode) {
          debugPrint(initialMicEnabled
              ? '🎤 Mikrofon aktiviert'
              : '🔇 Stumm beigetreten (Zuhörer)');
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('⚠️ setMicrophoneEnabled fehlgeschlagen: $e');
        }
      }

      _setState(LiveKitConnectionState.connected);
      await _holdTalkSound();
      _startDurationTimer();

      // 🎙️ B8: Caption-Service mit Raum verknüpfen
      final lp2 = room.localParticipant;
      if (lp2 != null) {
        LiveCaptionService.instance.attachRoom(
          room,
          lp2.identity,
          displayName ?? lp2.identity,
        );
        CoWatchService.instance.attachRoom(room, lp2.identity);
        // 💬 In-Call-Chat anhängen
        InCallChatService.instance.attachRoom(
          room,
          lp2.identity,
          displayName ?? lp2.identity,
        );
        // 🔊 B10.8: AudioFeedback-Service anhängen (Spatial Ducking)
        AudioFeedbackService.instance.attachRoom(room);
        // Hand queue, board, votes, checking and reading together.
        LiveToolsService.instance.attachRoom(
          room,
          lp2.identity,
          token: () => _currentToken,
          roomName: roomName,
        );
        // Questions, question of the show, pin, quiz and welcome.
        LiveShowService.instance.attachRoom(room, lp2.identity, world);
        // Shared goal, loyalty levels and the leaderboard.
        final community = LiveCommunityService.instance;
        unawaited(community.attachRoom(room, lp2.identity, world));
        // Talk show / event stage, thanks, tours, board, moments.
        LiveStageService.instance
          ..isAdmin = LiveToolsService.instance.isAdmin
          ..attachRoom(room, lp2.identity, world, token: () => _currentToken);
        LiveShowService.instance
          ..onQuestion = community.noteQuestion
          ..onQuizResult =
              (who, right) => community.noteQuizAnswer(who, right: right);
      }

      // 🔁 Bundle 3.1: Token-Refresh-Loop starten — verhindert Auth-Verlust
      // bei langen Calls (Token-TTL 4h auf der Edge Function).
      _activeWorld = world;
      _activeDisplayName = displayName;
      _activeAvatarUrl = avatarUrl;
      _scheduleTokenRefresh(token);

      // 🎤 Voice-Session registrieren (Live-Banner + Push-Notification)
      final lp3 = room.localParticipant;
      // Never for private rooms: who is live there is only for its members.
      if (!isPrivateLive(roomName)) {
        VoiceSessionService.instance
            .joinSession(
              roomName: roomName,
              world: world,
              userId: lp3?.identity,
              username: lp3?.identity ?? displayName,
              displayName: displayName ?? lp3?.identity,
            )
            .ignore();
      }
      // After a reconnect the picture I was showing comes back.
      if (_ownPictureUrl.isNotEmpty && _ownPictureRoom == roomName) {
        _sendOwnPicture();
      }
    } catch (e) {
      _errorMessage = _friendlyError(e);
      _setState(LiveKitConnectionState.error);
      // Best-effort cleanup
      try {
        await _room?.disconnect();
      } catch (e) {
        if (kDebugMode) debugPrint('⚠️ [LiveKit] Disconnect bei Fehler: $e');
      }
      _room = null;
      LiveAudioState.release(this);
      await _givePhoneAudioBack();
      rethrow;
    }
  }

  /// Hängt sich an Room-Events: Disconnect/Reconnect/Participant-Wechsel.
  /// Wichtig damit die UI bei Netz-Drops nicht "verbunden" suggeriert.
  void _attachRoomListener(Room room) {
    _listener?.dispose();
    final listener = room.createListener();
    _listener = listener;

    // Recording by the egress runner: every phone shows the REC badge.
    listener.on<RoomRecordingStatusChanged>((_) => notifyListeners());
    listener.on<RoomReconnectingEvent>((_) {
      _setState(LiveKitConnectionState.reconnecting);
    });
    listener.on<RoomReconnectedEvent>((_) {
      _reconnects++;
      _setState(LiveKitConnectionState.connected);
      _talkSoundSoon();
    });
    listener.on<RoomDisconnectedEvent>((event) {
      if (kDebugMode) {
        debugPrint('🔴 LiveKit: disconnected — reason=${event.reason}');
      }
      _stopDurationTimer();
      final reasonStr = event.reason?.toString() ?? '';
      // Removed by the leader: say so, and do not come back on our own.
      if (reasonStr.contains('participantRemoved')) {
        _removedByLeader = true;
        _errorMessage = 'Die Leitung hat dich aus diesem Live entfernt.';
      }
      if (_connectionState == LiveKitConnectionState.connecting ||
          _connectionState == LiveKitConnectionState.reconnecting) {
        if (reasonStr.contains('iceFailure') ||
            reasonStr.contains('signalClose') ||
            reasonStr.contains('peerConnection')) {
          _errorMessage = 'Sprach-Verbindung wurde getrennt — '
              'wahrscheinlich blockiert dein Netzwerk WebRTC. '
              'Versuche es im WLAN oder mit Mobilfunk-Wechsel.';
        }
      }
      _connectionState = LiveKitConnectionState.disconnected;
      notifyListeners();

      // L3: Auto-Reconnect — nur wenn User nicht selbst leave gedrückt hat
      // und Reason nicht "duplicateIdentity" oder "rejected" ist (dann
      // bringt Retry nichts).
      final shouldRetry = !_userInitiatedLeave &&
          !reasonStr.contains('duplicateIdentity') &&
          !reasonStr.contains('rejected') &&
          !reasonStr.contains('clientInitiated') &&
          !reasonStr.contains('participantRemoved') &&
          !reasonStr.contains('roomDeleted') &&
          _roomName != null;
      if (shouldRetry) {
        _scheduleAutoReconnect();
      }
    });
    listener.on<ParticipantConnectedEvent>((event) {
      if (kDebugMode) {
        debugPrint('👤 LiveKit: participant joined — '
            '${event.participant.identity} (${event.participant.name})');
      }
      LiveToolsService.instance.onParticipantJoined(event.participant.identity);
      LiveShowService.instance.onParticipantJoined(
          event.participant.identity, event.participant.name);
      LiveCommunityService.instance
          .onParticipantJoined(event.participant.identity);
      LiveStageService.instance.onParticipantJoined(event.participant.identity);
      notifyListeners();
    });
    listener.on<ParticipantDisconnectedEvent>((event) {
      if (kDebugMode) {
        debugPrint(
            '👤 LiveKit: participant left — ${event.participant.identity}');
      }
      LiveToolsService.instance.onParticipantLeft(event.participant.identity);
      LiveShowService.instance.onParticipantLeft(event.participant.identity);
      LiveCommunityService.instance
          .onParticipantLeft(event.participant.identity);
      LiveStageService.instance.onParticipantLeft(event.participant.identity);
      notifyListeners();
    });
    // Track-Events damit UI auf Cam-On/Off + Audio reagiert
    listener.on<TrackSubscribedEvent>((event) {
      if (kDebugMode) {
        debugPrint('🎵 LiveKit: subscribed track '
            '${event.publication.kind} from ${event.participant.identity}');
      }
      // Sound only: do not receive new pictures either.
      if (_audioOnlyMode && event.track is VideoTrack) {
        _pauseVideo(event.publication, true);
      }
      // Keep the volume the listener chose for this person.
      final v = _remoteVolumes[event.participant.identity];
      if (v != null && event.track is RemoteAudioTrack) {
        _applyTrackVolume(event.track as RemoteAudioTrack, v);
      }
      // Android switches its sound when a voice arrives: set ours after it.
      if (event.track is RemoteAudioTrack) _talkSoundSoon();
      notifyListeners();
    });
    listener.on<TrackUnsubscribedEvent>((event) {
      if (kDebugMode) {
        debugPrint('🎵 LiveKit: unsubscribed ${event.publication.kind} '
            'from ${event.participant.identity}');
      }
      notifyListeners();
    });
    listener.on<TrackPublishedEvent>((event) {
      if (kDebugMode) {
        debugPrint('📤 LiveKit: published ${event.publication.kind} '
            'by ${event.participant.identity}');
      }
      // Explicit subscribe als Fallback für autoSubscribe race conditions —
      // Wenn der Server TrackPublished sendet bevor das autoSubscribe-Flag
      // verarbeitet ist, bleibt der Track unsubscribed. Explicitly subscribe.
      try {
        if (!event.publication.subscribed) {
          event.publication.subscribe();
        }
      } catch (e) {
        if (kDebugMode) debugPrint('livekit_call_service: silent catch -> $e');
      }
      notifyListeners();
    });
    listener.on<TrackUnpublishedEvent>((event) {
      if (kDebugMode) {
        debugPrint('📤 LiveKit: unpublished ${event.publication.kind} '
            'by ${event.participant.identity}');
      }
      notifyListeners();
    });
    listener.on<LocalTrackPublishedEvent>((event) {
      if (kDebugMode) {
        debugPrint('📤 LiveKit: LOCAL published ${event.publication.kind}');
      }
      notifyListeners();
    });
    // 🛑 Bundle 3.5: User stoppt ScreenShare aus dem System-Notification-
    // Drawer → LocalTrackUnpublishedEvent kommt mit source=screenShareVideo.
    // UI bleibt sonst auf "Stop"-Button hängen weil _screenShareEnabled true.
    listener.on<LocalTrackUnpublishedEvent>((event) {
      if (event.publication.source == TrackSource.screenShareVideo &&
          _screenShareEnabled) {
        if (kDebugMode) {
          debugPrint('🖥️  ScreenShare extern gestoppt — UI sync');
        }
        _screenShareEnabled = false;
        // Dienst zurück auf "nur Anruf" -- NICHT beenden, sonst bricht das
        // Live ab, sobald die App danach minimiert wird.
        LiveForeground.start().ignore();
        notifyListeners();
      }
    });
    // 📶 Bundle 2: Connection-Quality wird via existierende Events refreshed
    // (TrackSubscribed / Participant-Attributes / ActiveSpeakers feuern
    // notifyListeners). Eigener Quality-Event-Listener wäre versions-fragil.

    // 💖 Bundle 4: DataChannel-Reaction empfangen → in Stream feeden.
    // Andere Geräte broadcasten via room.localParticipant.publishData mit
    // payload {"type":"reaction","emoji":"❤️"}. Wir parsen + feeden in
    // _reactionsCtrl, die ReactionsOverlay zeichnet die Floating-Animation.
    listener.on<DataReceivedEvent>((event) {
      try {
        final raw = utf8.decode(event.data);
        final data = jsonDecode(raw);
        if (data is! Map) return;
        final type = data['type'];

        // 🔦 B11: Spotlight — Host pinnt Teilnehmer für alle
        if (type == 'spotlight') {
          final identity = data['identity'] as String?;
          _pinnedIdentity = identity;
          _autoSpeakerFocus = false;
          notifyListeners();
          return;
        }
        if (type == 'spotlight_clear') {
          _pinnedIdentity = null;
          _autoSpeakerFocus = true;
          notifyListeners();
          return;
        }

        // 🎙️ B8: Caption-Event → LiveCaptionService weiterleiten
        if (type == 'caption') {
          LiveCaptionService.instance
              .handleIncomingData(data, event.participant);
          return;
        }

        // 📺 B10.4: Co-Watch-Event → CoWatchService weiterleiten
        if (type == 'cowatch') {
          CoWatchService.instance.handleIncomingData(data, event.participant);
          return;
        }
        // Hand queue, board, votes, checking and reading together.
        if (type == liveToolType) {
          LiveToolsService.instance.handleIncomingData(data, event.participant);
          return;
        }
        if (type == liveShowType) {
          LiveShowService.instance.handleIncomingData(data, event.participant);
          return;
        }
        if (type == liveStageType) {
          LiveStageService.instance.handleIncomingData(data, event.participant);
          return;
        }
        if (type == liveCommunityType) {
          LiveCommunityService.instance
              .handleIncomingData(data, event.participant);
          return;
        }
        // 💬 In-Call-Chat-Event
        if (type == 'incall_chat') {
          InCallChatService.instance
              .handleIncomingData(data, event.participant);
          return;
        }

        if (type == callSignalType) {
          final from = event.participant?.identity;
          if (from == null) return;
          _callSignalCtrl
              .add({...Map<String, dynamic>.from(data), 'from': from});
          return;
        }

        if (type != 'reaction') return;
        final emoji = data['emoji'];
        if (emoji is! String || emoji.isEmpty) return;
        final from = event.participant;
        if (from != null) {
          LiveCommunityService.instance.noteReaction(from.identity);
        }
        _reactionsCtrl.add(ReactionEvent(
          emoji: emoji,
          fromIdentity: from?.identity ?? '?',
          fromName: (from?.name.isNotEmpty ?? false)
              ? from!.name
              : (from?.identity ?? 'Mitglied'),
          timestamp: DateTime.now(),
        ));
      } catch (e) {
        if (kDebugMode) debugPrint('⚠️ [LiveKit] Chat-Nachricht-Parse: $e');
      }
    });

    // "Your turn" lives in the room metadata, which only the server writes.
    listener.on<RoomMetadataChangedEvent>((event) {
      final tools = LiveToolsService.instance;
      tools.onRoomMetadata(event.metadata);
      LiveStageService.instance.onRoomMetadata(event.metadata);
      final me = _room?.localParticipant?.identity;
      if (me != null && tools.turn == me && _handRaised) {
        toggleHandRaised();
      }
      notifyListeners();
    });
    // Own connection grade: shown in the room, weak for long -> sound only.
    listener.on<ParticipantConnectionQualityUpdatedEvent>((event) {
      final me = _room?.localParticipant?.identity;
      if (me != null && event.participant.identity == me) {
        final q = event.connectionQuality;
        final grade = (q == ConnectionQuality.poor ||
                q == ConnectionQuality.lost)
            ? NetGrade.weak
            : (q == ConnectionQuality.good || q == ConnectionQuality.excellent)
                ? NetGrade.good
                : NetGrade.unknown;
        _netWatch.update(grade, DateTime.now());
      }
      notifyListeners();
    });

    // Hand-Heben-Sync: andere User ändern Attribute → UI muss neu zeichnen.
    listener.on<ParticipantAttributesChanged>((event) {
      if (kDebugMode) {
        debugPrint('🏷️  LiveKit: ${event.participant.identity} '
            'attributes=${event.participant.attributes}');
      }
      notifyListeners();
    });
    // Active-Speakers Update — UI highlightet wer grade redet.
    // Bundle 4.6: Nur granular-Notifier feuern (nicht voller Screen-Rebuild).
    // Bundle 2 (B2): Wenn Auto-Speaker-Focus aktiv ist und kein User
    // manuell gepinnt hat → automatisch auf den aktuellen Sprecher pinnen
    // (aber nur wenn es kein lokaler User ist — sich selbst zu pinnen
    // bringt nichts).
    listener.on<ActiveSpeakersChangedEvent>((event) {
      _activeSpeakers = event.speakers.map((p) => p.identity).toSet();
      speakersNotifier.value = _activeSpeakers;
      // 🔊 B10.8: Spatial Ducking — nicht-aktive Sprecher leiser schalten
      AudioFeedbackService.instance.updateActiveSpeakers(_activeSpeakers);

      final me = _room?.localParticipant?.identity ?? '';
      _remoteSpeaking = [
        for (final p in event.speakers)
          if (p.identity != me) p.identity,
      ];
      _refocus();
    });
  }

  /// After an hour in the background the sign-in has run out; with the old
  /// one the server sees a guest and keeps a private call closed.
  Future<void> _freshSignIn() async {
    if (Supabase.instance.client.auth.currentSession?.isExpired ?? false) {
      await identityHeaders();
    }
  }

  /// Verlässt den Raum und räumt alle Ressourcen auf.
  Future<void> leaveRoom() async {
    _userInitiatedLeave =
        true; // L3: User-initiierter Leave → kein Auto-Reconnect
    _ownPictureUrl = '';
    _cancelAutoReconnect();
    _stopDurationTimer();
    _cancelTokenRefresh();

    // Reihenfolge wichtig (Android 14+ Policy):
    // 1) Aktive ScreenShare-Tracks unpublishen, BEVOR der Foreground-Service
    //    weg ist — sonst meldet das System "ScreenShare ohne FG-Service".
    if (_screenShareEnabled) {
      final lp = _room?.localParticipant;
      if (lp != null) {
        for (final pub in lp.videoTrackPublications.toList()) {
          if (pub.source != TrackSource.screenShareVideo) continue;
          try {
            await lp
                .removePublishedTrack(pub.sid)
                .timeout(const Duration(seconds: 3));
          } catch (e) {
            if (kDebugMode) {
              debugPrint('⚠️ [LiveKit] removePublishedTrack (leaveRoom): $e');
            }
          }
        }
      }
    }

    // 2) Foreground-Service stoppen (genau einmal, nicht doppelt).
    await LiveForeground.stop();
    if (kDebugMode) {
      debugPrint('🌙 Background-Service deaktiviert (Anruf verlassen)');
    }

    try {
      await _listener?.dispose();
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ [LiveKit] Listener dispose: $e');
    }
    _listener = null;

    // 🎙️ B8: Caption-Service vom Raum trennen
    LiveCaptionService.instance.detachRoom();
    // 📺 B10.4: CoWatch-Service vom Raum trennen
    CoWatchService.instance.detachRoom();
    // 💬 In-Call-Chat vom Raum trennen
    InCallChatService.instance.detachRoom();
    LiveToolsService.instance.detachRoom();
    LiveShowService.instance.detachRoom();
    LiveStageService.instance.detachRoom();
    unawaited(LiveCommunityService.instance.detachRoom());
    // 🔊 B10.8: AudioFeedback-Service trennen
    AudioFeedbackService.instance.detachRoom();
    // 🎤 Voice-Session beenden (Live-Banner + Push)
    final lp4 = _room?.localParticipant;
    VoiceSessionService.instance
        .leaveSession(
          roomName: _roomName,
          userId: lp4?.identity,
        )
        .ignore();

    try {
      // A dead network must not keep the phone in call mode.
      await _room?.disconnect().timeout(const Duration(seconds: 5));
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ [LiveKit] Room disconnect: $e');
    }
    try {
      // Waited for: Android puts its own sound settings back in here, and
      // ours have to come after that.
      await _room?.dispose().timeout(const Duration(seconds: 5));
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ [LiveKit] Room dispose: $e');
    }
    _room = null;
    _connectionState = LiveKitConnectionState.disconnected;
    // Without this the phone stays in call mode after the call: other apps
    // (voice messages, recorders) then record nothing or very quietly.
    LiveAudioState.release(this);
    await _givePhoneAudioBack();
    _roomName = null;
    _world = null;
    _errorMessage = null;
    _callDurationSeconds = 0;
    _pinnedIdentity = null;
    _micEnabled = false;
    _cameraEnabled = false;
    _screenShareEnabled = false;
    _handRaised = false;
    _audioOnlyMode = false; // Reset für nächsten Join
    _keepMicOpenOnMute = false;
    _autoAudioOnly = false;
    _netRecovered = false;
    _netWatch.reset();
    _netWatch.update(NetGrade.unknown, DateTime.now());
    _currentToken = '';
    _cameraIndex = 0; // 🔄 Bundle 3.4: Index für nächsten Join resetten
    _reconnects = 0;
    _zoom = 1.0;
    _torch = false;
    _backgroundSaving = false;
    _focusTimer?.cancel();
    _focus.reset();
    _remoteSpeaking = const [];
    _activeSpeakers = {};
    speakersNotifier.value = const <String>{};
    durationNotifier.value = 0;
    _remoteVolumes.clear();
    _localDisplayName = null;
    _localAvatarUrl = null;
    _localGender = WbGender.none;
    notifyListeners();
  }

  /// 🎧 Bundle 1: Audio-Only-Modus zur Laufzeit umschalten.
  /// AN: Kamera wird abgeschaltet wenn aktiv, Toggle blockiert weiter.
  /// AUS: User kann Kamera wie gewohnt aktivieren.
  /// Akku- und Bandbreiten-Ersparnis ~80% gegenüber Video.
  Future<void> toggleAudioOnlyMode() async {
    final target = !_audioOnlyMode;
    _audioOnlyMode = target;
    // A choice of the person ends the automatic switch.
    _autoAudioOnly = false;
    _netRecovered = false;
    _netWatch.reset();
    if (target && _cameraEnabled) {
      // Wenn Kamera aktiv ist beim Aktivieren von Audio-Only → ausschalten
      await toggleCamera();
    }
    // Sound only also stops receiving pictures: that is what saves data.
    _setRemoteVideoPaused(target);
    notifyListeners();
    if (kDebugMode) {
      debugPrint('🎧 Audio-Only-Modus: ${target ? "AN" : "AUS"}');
    }
  }

  // ── Track-Toggles ──────────────────────────────────────────────────────────

  bool _micToggleInFlight = false;

  /// Mikrofon ein-/ausschalten. Wirft KEINE Exception — Fehler landen in
  /// errorMessage damit die UI sie anzeigen kann. Doppel-Tap-Schutz +
  /// 5s Hard-Timeout damit UI nicht hängt wenn OS-Resource klemmt.
  Future<void> toggleMicrophone() async {
    final lp = _room?.localParticipant;
    if (lp == null) return;
    if (_micToggleInFlight) return;
    _micToggleInFlight = true;
    final target = !_micEnabled;
    try {
      // Listening only (muted by the leader, or a guest in a room with
      // rules): say how to get the word instead of a technical error.
      if (target && !lp.permissions.canPublish) {
        _errorMessage = LiveStageService.instance.micBlockedReason ??
            'Du hörst gerade nur zu. Heb die Hand, dann kann '
                'die Leitung dich sprechen lassen.';
        notifyListeners();
        return;
      }
      if (target) {
        final status = await Permission.microphone.request();
        if (!status.isGranted) {
          _errorMessage =
              'Mikrofon-Berechtigung fehlt. Bitte in den App-Einstellungen erlauben.';
          notifyListeners();
          return;
        }
      }
      bool timedOut = false;
      await lp
          .setMicrophoneEnabled(target,
              audioCaptureOptions: _keepMicOpenOnMute ? _openMicOptions : null)
          .timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          timedOut = true;
          if (kDebugMode) {
            debugPrint('⚠️ setMicrophoneEnabled($target) Timeout');
          }
          return null;
        },
      );
      if (timedOut) {
        _errorMessage =
            'Mikrofon konnte nicht umgeschaltet werden. Bitte erneut versuchen.';
        notifyListeners();
        return;
      }
      _errorMessage = null; // Erfolg → alte Fehler löschen
      _micEnabled = target;
      notifyListeners();
    } catch (e) {
      _errorMessage = _friendlyError(e);
      notifyListeners();
    } finally {
      _micToggleInFlight = false;
    }
  }

  // 🎙️ B12: Push-to-Talk
  bool _pttActive = false;
  bool get pttActive => _pttActive;

  Future<void> pttPress() async {
    if (_pttActive) return;
    _pttActive = true;
    notifyListeners();
    if (!_micEnabled) await toggleMicrophone();
  }

  Future<void> pttRelease() async {
    if (!_pttActive) return;
    _pttActive = false;
    notifyListeners();
    if (_micEnabled) await toggleMicrophone();
  }

  bool _cameraToggleInFlight = false;

  /// Kamera ein-/ausschalten. Fragt Permission beim ersten Aktivieren.
  /// Doppel-Tap-Schutz + 5s Timeout damit UI nie ewig auf hängenden
  /// Camera-Resource-Release wartet.
  Future<void> toggleCamera() async {
    final lp = _room?.localParticipant;
    if (lp == null) return;

    // 🎧 Bundle 1: Im Audio-Only-Modus ist Kamera-AN gesperrt
    // (Akku/Bandbreite zu schützen). Ausschalten bleibt erlaubt.
    final wantTarget = !_cameraEnabled;
    if (wantTarget && _audioOnlyMode) {
      _errorMessage =
          'Audio-Only-Modus ist aktiv. Bitte zuerst deaktivieren um die Kamera zu nutzen.';
      notifyListeners();
      return;
    }

    // Doppel-Tap-Schutz: zweiter Tap während der erste läuft → ignoriere
    if (_cameraToggleInFlight) {
      if (kDebugMode) {
        debugPrint('📷 toggleCamera: schon in flight, ignore');
      }
      return;
    }
    _cameraToggleInFlight = true;
    final target = wantTarget;

    try {
      if (target) {
        final status = await Permission.camera.request();
        if (!status.isGranted) {
          _errorMessage =
              'Kamera-Berechtigung fehlt. Bitte in den App-Einstellungen erlauben.';
          notifyListeners();
          return;
        }
      }

      // Optimistic update: set state before async so event-driven notifyListeners()
      // (TrackUnpublishedEvent) sees consistent camera state and spinner is shown.
      _cameraEnabled = target;
      notifyListeners();

      if (kDebugMode) {
        debugPrint('📷 setCameraEnabled($target) …');
      }

      bool timedOut = false;
      bool partialFailure = false;
      if (target) {
        // Beim AN-Schalten: simpler Toggle mit Timeout
        await lp.setCameraEnabled(true).timeout(
          const Duration(seconds: 5),
          onTimeout: () {
            timedOut = true;
            if (kDebugMode) {
              debugPrint('⚠️ setCameraEnabled(true) Timeout');
            }
            return null;
          },
        );
      } else {
        // Beim AUS-Schalten: explicit unpublish vermeidet Hang weil
        // setCameraEnabled(false) in livekit_client 2.4 manchmal auf
        // langsame Camera-Resource-Release wartet.
        // Bundle 7.2: KEIN extra `track.dispose()` — `removePublishedTrack`
        // disposed den Track selbst. Doppel-Dispose hat in der Vergangenheit
        // Native-Crash-Reports erzeugt.
        for (final pub in lp.videoTrackPublications.toList()) {
          if (pub.source != TrackSource.camera) continue;
          try {
            bool unpublishTimedOut = false;
            await lp.removePublishedTrack(pub.sid).timeout(
              const Duration(seconds: 3),
              onTimeout: () {
                unpublishTimedOut = true;
                if (kDebugMode) debugPrint('⚠️ removePublishedTrack timeout');
              },
            );
            if (unpublishTimedOut) partialFailure = true;
          } catch (e) {
            partialFailure = true;
            if (kDebugMode) debugPrint('⚠️ removePublishedTrack: $e');
          }
        }
      }

      if (timedOut || partialFailure) {
        _cameraEnabled = !target; // rollback optimistic update
        _errorMessage = target
            ? 'Kamera konnte nicht aktiviert werden. Bitte erneut versuchen.'
            : 'Kamera-Stream konnte nicht gestoppt werden. Bitte erneut versuchen.';
        notifyListeners();
        return;
      }
      _errorMessage = null; // success -> clear errors
      if (kDebugMode) {
        debugPrint('📷 Camera ist jetzt ${target ? "AN" : "AUS"}');
      }
      notifyListeners();
    } catch (e) {
      _cameraEnabled = !target; // rollback optimistic update
      if (kDebugMode) {
        debugPrint('⚠️ toggleCamera error: $e');
      }
      _errorMessage = _friendlyError(e);
      notifyListeners();
    } finally {
      _cameraToggleInFlight = false;
      notifyListeners(); // ensure spinner dismisses in all paths
    }
  }

  int _cameraIndex = 0;

  /// Wechselt zwischen Front- und Back-Kamera. Nutzt flutter_webrtc um die
  /// Geräte aufzuzählen, dann LocalVideoTrack.switchCamera(deviceId).
  Future<void> switchCamera() async {
    final lp = _room?.localParticipant;
    if (lp == null || !_cameraEnabled) return;
    try {
      LocalVideoTrack? cameraTrack;
      for (final pub in lp.videoTrackPublications) {
        if (pub.source == TrackSource.camera && pub.track != null) {
          cameraTrack = pub.track as LocalVideoTrack;
          break;
        }
      }
      if (cameraTrack == null) {
        if (kDebugMode) debugPrint('📷 switchCamera: kein aktiver Track');
        return;
      }
      // Geräte via flutter_webrtc enumerieren (durch livekit_client mitgeliefert)
      final devices = await rtc.navigator.mediaDevices.enumerateDevices();
      final cameras = devices.where((d) => d.kind == 'videoinput').toList();
      if (cameras.length < 2) {
        _errorMessage = 'Nur eine Kamera verfügbar.';
        notifyListeners();
        return;
      }
      final prevIndex = _cameraIndex;
      _cameraIndex = (_cameraIndex + 1) % cameras.length;
      final next = cameras[_cameraIndex];
      bool timedOut = false;
      await cameraTrack.switchCamera(next.deviceId).timeout(
        const Duration(seconds: 4),
        onTimeout: () {
          timedOut = true;
          if (kDebugMode) debugPrint('⚠️ switchCamera Timeout');
        },
      );
      if (timedOut) {
        _cameraIndex = prevIndex; // Revert damit nächster Tap wieder versucht
        _errorMessage =
            'Kamera-Wechsel fehlgeschlagen. Bitte erneut versuchen.';
        notifyListeners();
        return;
      }
      _errorMessage = null;
      if (kDebugMode) {
        debugPrint(
            '📷 Camera gewechselt → ${(next as dynamic).label ?? _cameraIndex}');
      }
      notifyListeners();
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ switchCamera failed: $e');
      _errorMessage = _friendlyError(e);
      notifyListeners();
    }
  }

  /// Bildschirm teilen ein-/ausschalten -- in der App und außerhalb, ohne
  /// das Live zu verlassen. Auf Android läuft dafür LiveCallService mit dem
  /// Typ "Bildschirmaufnahme" (siehe live_foreground.dart).
  Future<void> toggleScreenShare() async {
    final lp = _room?.localParticipant;
    if (lp == null) return;
    if (_screenShareToggleInFlight) return;
    _screenShareToggleInFlight = true;
    final target = !_screenShareEnabled;
    try {
      if (target) {
        if (kDebugMode) debugPrint('🖥️  Bildschirm-Teilen wird angefragt …');
        // Android 14 verlangt: erst die Erlaubnis zur Bildschirmaufnahme,
        // dann einen Dienst vom Typ "Bildschirmaufnahme", erst dann die
        // Aufnahme selbst. Ohne diese Reihenfolge beendet Android die App.
        if (_isAndroid) {
          if (!await LiveForeground.canShareScreen()) {
            _errorMessage = 'Bildschirm teilen braucht die neue App-Version. '
                'Bitte die App über den Update-Hinweis aktualisieren.';
            notifyListeners();
            return;
          }
          final allowed = await rtc.Helper.requestCapturePermission();
          if (!allowed) {
            _errorMessage = 'Bildschirm teilen wurde nicht erlaubt.';
            notifyListeners();
            return;
          }
          if (!await LiveForeground.start(screen: true)) {
            _errorMessage = 'Android hat das Teilen nicht zugelassen. '
                'Das Live läuft weiter.';
            notifyListeners();
            return;
          }
        }
        // Die Erlaubnis liegt jetzt vor; setScreenShareEnabled fragt nicht
        // noch einmal. Hard-Timeout, falls etwas hängt.
        bool timedOut = false;
        await lp.setScreenShareEnabled(true).timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            timedOut = true;
            if (kDebugMode) debugPrint('⚠️ setScreenShareEnabled Timeout');
            return null;
          },
        );
        if (timedOut) {
          if (_isAndroid) LiveForeground.start().ignore();
          _errorMessage = 'Bildschirm-Teilen abgebrochen oder verweigert.';
          notifyListeners();
          return;
        }
      } else {
        // Beim AUS-Schalten: ScreenShare-Track unpublishen
        for (final pub in lp.videoTrackPublications.toList()) {
          if (pub.source != TrackSource.screenShareVideo) continue;
          try {
            await lp
                .removePublishedTrack(pub.sid)
                .timeout(const Duration(seconds: 3));
          } catch (e) {
            if (kDebugMode) {
              debugPrint('⚠️ [LiveKit] ScreenShare Track remove: $e');
            }
          }
        }
        // Dienst zurück auf "nur Anruf": das Live läuft weiter.
        await LiveForeground.start();
      }
      _errorMessage = null; // Erfolg → alte Fehler löschen
      _screenShareEnabled = target;
      if (kDebugMode) {
        debugPrint('🖥️  Screen-Share ist jetzt ${target ? "AN" : "AUS"}');
      }
      notifyListeners();
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ toggleScreenShare error: $e');
      if (target && _isAndroid) LiveForeground.start().ignore();
      _errorMessage = _friendlyError(e);
      notifyListeners();
    } finally {
      _screenShareToggleInFlight = false;
    }
  }

  bool _screenShareToggleInFlight = false;

  static bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Hand heben / senken. Sync via participant.setAttributes — alle
  /// Teilnehmer sehen den Status via ParticipantAttributesChangedEvent.
  Future<void> toggleHandRaised() async {
    if (!isConnected) return;
    final lp = _room?.localParticipant;
    if (lp == null) return;
    final target = !_handRaised;
    try {
      // setAttributes returnt void in livekit_client 2.4 — kein await
      lp.setAttributes({
        ...lp.attributes,
        'handRaised': target ? 'true' : 'false',
        // Order of the queue: when the hand went up.
        'handAt': target ? '${DateTime.now().millisecondsSinceEpoch}' : '',
      });
      _handRaised = target;
      if (kDebugMode) {
        debugPrint('✋ Hand ${target ? "gehoben" : "gesenkt"} '
            '(broadcast an alle Teilnehmer)');
      }
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ toggleHandRaised setAttributes failed: $e');
      }
      _errorMessage = _friendlyError(e);
      notifyListeners();
    }
  }

  /// Prüft ob ein Remote-Teilnehmer die Hand gehoben hat (für UI).
  bool isRemoteHandRaised(String identity) {
    final r = _room;
    if (r == null) return false;
    final p = r.remoteParticipants.values
        .where((p) => p.identity == identity)
        .firstOrNull;
    if (p == null) return false;
    return p.attributes['handRaised'] == 'true';
  }

  /// Liefert die Avatar-URL eines Remote-Teilnehmers (aus Attributes).
  /// Returns null wenn nicht gesetzt.
  int _reconnects = 0;

  /// True while the room is being recorded (set by the LiveKit server).
  bool get roomRecording => _room?.isRecording ?? false;

  /// How often this live came back after a short break (health panel).
  int get reconnectCount => _reconnects;

  /// Loudness 0..1 of a participant (own or remote), from LiveKit.
  double audioLevelOf(String identity) {
    final r = _room;
    if (r == null) return 0;
    final lp = r.localParticipant;
    if (lp != null && lp.identity == identity) return lp.audioLevel;
    for (final p in r.remoteParticipants.values) {
      if (p.identity == identity) return p.audioLevel;
    }
    return 0;
  }

  // ── Own picture for everybody ────────────────────────────────────────────

  String _ownPictureUrl = '';
  String _ownPictureRoom = '';
  int _ownPictureAt = 0;

  ShownPicture? _pictureFrom(Participant p, Set<String> small) {
    final url = p.attributes[attrShowPic];
    final id = livePictureId(url);
    if (url == null || id.isEmpty) return null;
    // Talk show or event: the audience does not take over the room.
    if (!LiveStageService.instance.maySpeakFor(p.identity)) return null;
    final now = DateTime.now().millisecondsSinceEpoch;
    final at = int.tryParse(p.attributes[attrShowPicAt] ?? '') ?? 0;
    return ShownPicture(
      identity: p.identity,
      name: p.name,
      url: url,
      id: id,
      atMs: at > now ? now : at,
      small: small.contains(id),
    );
  }

  /// The picture this person shows instead of the profile picture.
  ShownPicture? pictureOf(String identity) {
    final r = _room;
    if (r == null || identity.isEmpty) return null;
    final lp = r.localParticipant;
    final all = <Participant>[
      if (lp != null) lp,
      ...r.remoteParticipants.values,
    ];
    for (final p in all) {
      if (p.identity == identity) {
        return _pictureFrom(p, smallPictures(r.metadata));
      }
    }
    return null;
  }

  ShownPicture? get ownPicture =>
      pictureOf(_room?.localParticipant?.identity ?? '');

  /// The picture that fills the room right now.
  ShownPicture? get bigPicture {
    final r = _room;
    if (r == null) return null;
    final small = smallPictures(r.metadata);
    final lp = r.localParticipant;
    return biggestPicture([
      if (lp != null) _pictureFrom(lp, small),
      for (final p in r.remoteParticipants.values) _pictureFrom(p, small),
    ].nonNulls);
  }

  /// Shows an uploaded picture to everybody. Null when it worked.
  String? showPicture(String url) {
    if (livePictureId(url).isEmpty) {
      return 'Das Bild konnte nicht geladen werden. Bitte versuche es noch einmal.';
    }
    if (!isConnected) return 'Du bist gerade nicht im Live.';
    _ownPictureUrl = url;
    _ownPictureRoom = _roomName ?? '';
    _ownPictureAt = DateTime.now().millisecondsSinceEpoch;
    _sendOwnPicture();
    return null;
  }

  void stopPicture() {
    _ownPictureUrl = '';
    _sendOwnPicture();
  }

  void _sendOwnPicture() {
    final lp = _room?.localParticipant;
    if (lp == null) return;
    try {
      lp.setAttributes({
        ...lp.attributes,
        attrShowPic: _ownPictureUrl,
        attrShowPicAt: _ownPictureUrl.isEmpty ? '' : '$_ownPictureAt',
      });
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ [LiveKit] showPic: $e');
    }
    notifyListeners();
  }

  String? remoteAvatarUrl(String identity) {
    final r = _room;
    if (r == null) return null;
    final p = r.remoteParticipants.values
        .where((p) => p.identity == identity)
        .firstOrNull;
    if (p == null) return null;
    final url = p.attributes['avatarUrl'];
    return (url != null && url.isNotEmpty) ? url : null;
  }

  /// Statue figure number of a participant: own from the profile gender,
  /// others from the number they shared. Null: pick a neutral one.
  int? figureOf(String identity) {
    final r = _room;
    if (r == null || identity.isEmpty) return null;
    if (r.localParticipant?.identity == identity) {
      return _localGender == WbGender.none
          ? null
          : wbCallAvatarIndex(identity, _localGender);
    }
    final p = r.remoteParticipants.values
        .where((p) => p.identity == identity)
        .firstOrNull;
    return wbParseFigure(p?.attributes['figure']);
  }

  // ── Active-Speaker + Lautstärke + Pin ──────────────────────────────────

  Set<String> _activeSpeakers = {};
  Set<String> get activeSpeakers => _activeSpeakers;

  bool isActiveSpeaker(String identity) => _activeSpeakers.contains(identity);

  /// Volume per person, only on this phone (never sent anywhere).
  /// 0.0 = silent, 1.0 = as it comes, 2.0 = twice as loud.
  final Map<String, double> _remoteVolumes = {};

  static const double maxRemoteVolume = 2.0;

  double remoteVolumeOf(String identity) => _remoteVolumes[identity] ?? 1.0;

  /// Sets how loud [identity] sounds on this phone.
  Future<void> setRemoteVolume(String identity, double volume) async {
    final v = volume.clamp(0.0, maxRemoteVolume).toDouble();
    if (v == 1.0) {
      _remoteVolumes.remove(identity);
    } else {
      _remoteVolumes[identity] = v;
    }
    final p = _room?.remoteParticipants.values
        .where((p) => p.identity == identity)
        .firstOrNull;
    if (p != null) {
      for (final pub in p.audioTrackPublications) {
        final t = pub.track;
        if (t != null) await _applyTrackVolume(t, v);
      }
    }
    notifyListeners();
  }

  /// Gain of one received audio track through WebRTC.
  Future<void> _applyTrackVolume(RemoteAudioTrack track, double v) async {
    try {
      await rtc.Helper.setVolume(v, track.mediaStreamTrack);
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ setVolume failed: $e');
    }
  }

  /// Toggle: 0.0 ↔ 1.0
  Future<void> toggleRemoteMute(String identity) async {
    final cur = remoteVolumeOf(identity);
    await setRemoteVolume(identity, cur > 0 ? 0.0 : 1.0);
  }

  bool isRemoteMutedLocally(String identity) =>
      (_remoteVolumes[identity] ?? 1.0) <= 0.0;

  // ── Pin / Auto-Speaker-Focus (UI-state, kein LiveKit-API-Call) ────────────

  void pinParticipant(String? identity) {
    _pinnedIdentity = identity;
    notifyListeners();
  }

  void setAutoSpeakerFocus(bool enabled) {
    _autoSpeakerFocus = enabled;
    notifyListeners();
  }

  // 🔦 B11: Spotlight — pinnt Teilnehmer für ALLE via DataChannel
  Future<void> sendSpotlight(String? identity) async {
    final lp = _room?.localParticipant;
    if (lp == null) return;
    final payload = jsonEncode(
      identity != null
          ? {'type': 'spotlight', 'identity': identity}
          : {'type': 'spotlight_clear'},
    );
    try {
      await lp.publishData(utf8.encode(payload), reliable: true);
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ sendSpotlight failed: $e');
    }
    // Lokal sofort anwenden
    _pinnedIdentity = identity;
    _autoSpeakerFocus = identity == null;
    notifyListeners();
  }

  // ── Speaker focus with a calm hold ─────────────────────────────────────────

  final SpeakerFocus _focus = SpeakerFocus();
  List<String> _remoteSpeaking = const [];
  Timer? _focusTimer;

  /// Follows the remote speaker, but only after they talked for a moment
  /// and not more often than every few seconds, so the view stays calm.
  void _refocus() {
    _focusTimer?.cancel();
    if (!_autoSpeakerFocus) return;
    final r = _room;
    if (r == null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final present = r.remoteParticipants.values.map((p) => p.identity).toSet();
    final f = _focus.update(_remoteSpeaking, now, present: present);
    if (f != null && f != _pinnedIdentity) {
      _pinnedIdentity = f;
      notifyListeners();
    }
    final again = _focus.recheckIn(_remoteSpeaking, now);
    if (again != null) {
      _focusTimer = Timer(Duration(milliseconds: again), _refocus);
    }
  }

  // ── Background: no remote pictures while the app is not visible ───────────

  bool _backgroundSaving = false;
  bool get backgroundSaving => _backgroundSaving;

  /// In the background only the sound is needed: remote pictures are paused
  /// to save data and battery, and come back when the app is seen again.
  Future<void> setBackgroundSaving(bool on) async {
    if (_backgroundSaving == on) return;
    _backgroundSaving = on;
    final r = _room;
    if (r == null) return;
    for (final p in r.remoteParticipants.values) {
      for (final pub in p.videoTrackPublications) {
        try {
          if (on) {
            await pub.disable();
          } else {
            await pub.enable();
          }
        } catch (e) {
          if (kDebugMode) debugPrint('background video: $e');
        }
      }
    }
  }

  // ── Camera control: zoom and light ────────────────────────────────────────

  double _zoom = 1.0;
  bool _torch = false;
  double get cameraZoom => _zoom;
  bool get torchOn => _torch;

  LocalVideoTrack? get _cameraTrack {
    final lp = _room?.localParticipant;
    if (lp == null) return null;
    for (final pub in lp.videoTrackPublications) {
      if (pub.source == TrackSource.camera && pub.track != null) {
        return pub.track as LocalVideoTrack;
      }
    }
    return null;
  }

  /// Zoom 1 to 4. Null when it worked, else a message.
  Future<String?> setCameraZoom(double zoom) async {
    final t = _cameraTrack;
    if (t == null) return 'Schalte zuerst die Kamera ein.';
    final z = zoom.clamp(1.0, 4.0).toDouble();
    try {
      await rtc.Helper.setZoom(t.mediaStreamTrack, z);
      _zoom = z;
      notifyListeners();
      return null;
    } catch (_) {
      return 'Diese Kamera kann nicht zoomen.';
    }
  }

  /// Light of the back camera. Null when it worked, else a message.
  Future<String?> toggleTorch() async {
    final t = _cameraTrack;
    if (t == null) return 'Schalte zuerst die Kamera ein.';
    try {
      final has = await t.mediaStreamTrack.hasTorch();
      if (!has) return 'Diese Kamera hat kein Licht. Wechsle zur Rückkamera.';
      await t.mediaStreamTrack.setTorch(!_torch);
      _torch = !_torch;
      notifyListeners();
      return null;
    } catch (_) {
      return 'Das Licht ließ sich nicht schalten.';
    }
  }

  // ── Internals ──────────────────────────────────────────────────────────────

  void _setState(LiveKitConnectionState state) {
    _connectionState = state;
    if (state == LiveKitConnectionState.connected ||
        state == LiveKitConnectionState.reconnecting) {
      LiveAudioState.hold(this, speaker: _speakerOn);
    } else if (state == LiveKitConnectionState.disconnected ||
        state == LiveKitConnectionState.error) {
      LiveAudioState.release(this);
    }
    notifyListeners();
  }

  void _startDurationTimer() {
    _durationTimer?.cancel();
    _callDurationSeconds = 0;
    durationNotifier.value = 0;
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _callDurationSeconds++;
      // Nur den Duration-Notifier feuern → kein voller Screen-Rebuild mehr.
      durationNotifier.value = _callDurationSeconds;
      _netTick();
    });
  }

  /// Once a second: weak for long enough -> sound only; good again -> offer
  /// the picture back. Rebuilds only when something changes.
  void _netTick() {
    if (_callDurationSeconds % 5 == 0) _hearEverybody();
    unawaited(_watchMic());
    final now = DateTime.now();
    // Already sound only by choice: nothing to switch, nothing to undo.
    if (!_audioOnlyMode && _netWatch.shouldSwitch(now)) {
      _netWatch.markSwitched();
      _audioOnlyMode = true;
      _autoAudioOnly = true;
      _netRecovered = false;
      if (_cameraEnabled) toggleCamera();
      _setRemoteVideoPaused(true);
      notifyListeners();
      return;
    }
    final rec = _autoAudioOnly && _netWatch.recovered(now);
    if (rec != _netRecovered) {
      _netRecovered = rec;
      notifyListeners();
    }
  }

  /// Way back from the automatic sound only: picture allowed again.
  Future<void> leaveAutoAudioOnly() async {
    if (!_autoAudioOnly) return;
    _autoAudioOnly = false;
    _netRecovered = false;
    _audioOnlyMode = false;
    _netWatch.reset(now: DateTime.now());
    _setRemoteVideoPaused(false);
    notifyListeners();
  }

  /// Stops or resumes receiving the pictures of everybody else.
  void _setRemoteVideoPaused(bool paused) {
    final r = _room;
    if (r == null) return;
    for (final p in r.remoteParticipants.values) {
      for (final pub in p.videoTrackPublications) {
        _pauseVideo(pub, paused);
      }
    }
  }

  void _pauseVideo(RemoteTrackPublication pub, bool paused) {
    final f = paused ? pub.disable() : pub.enable();
    f.catchError((Object e) {
      if (kDebugMode) debugPrint('⚠️ video pause failed: $e');
    });
  }

  /// Keep sound only, hide the notice.
  void keepAudioOnly() {
    _autoAudioOnly = false;
    _netRecovered = false;
    _netWatch.reset(now: DateTime.now());
    notifyListeners();
  }

  void _stopDurationTimer() {
    _durationTimer?.cancel();
    _durationTimer = null;
  }

  // L3: Auto-Reconnect mit exponential backoff (2s, 5s, 10s, 20s, 40s).
  // Stoppt nach 5 Versuchen mit user-friendly Fehlermeldung.
  void _scheduleAutoReconnect() {
    if (_isReconnecting) return; // bereits gescheduled
    if (_reconnectAttempt >= _maxReconnectAttempts) {
      _errorMessage =
          'Verbindung konnte nach $_maxReconnectAttempts Versuchen nicht '
          'wiederhergestellt werden. Bitte Netzwerk prüfen und erneut beitreten.';
      _connectionState = LiveKitConnectionState.error;
      _isReconnecting = false;
      _reconnectAttempt = 0;
      notifyListeners();
      return;
    }
    _isReconnecting = true;
    _reconnectAttempt++;

    // Exponential backoff: 2s → 5s → 10s → 20s → 40s
    final delays = [2, 5, 10, 20, 40];
    final delaySec = delays[_reconnectAttempt - 1];
    if (kDebugMode) {
      debugPrint(
          '🔁 Auto-Reconnect Versuch $_reconnectAttempt/$_maxReconnectAttempts in ${delaySec}s');
    }
    _connectionState = LiveKitConnectionState.reconnecting;
    notifyListeners();

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(Duration(seconds: delaySec), () async {
      if (_userInitiatedLeave || _roomName == null || _world == null) {
        _isReconnecting = false;
        return;
      }
      try {
        // L9: Nach 2 fehlgeschlagenen Versuchen automatisch Audio-Only-Modus
        // aktivieren — Video braucht ~10x mehr Bandbreite und scheitert auf
        // 2G/3G/Edge oft an dem Punkt wo Audio noch durchkommt.
        final useAudioOnly = _audioOnlyMode || _reconnectAttempt >= 3;
        if (useAudioOnly && !_audioOnlyMode && kDebugMode) {
          debugPrint(
              '🎙️ Auto-Reconnect: Audio-Only-Modus aktiviert (Versuch $_reconnectAttempt)');
        }

        await joinRoom(
          roomName: _roomName!,
          world: _world!,
          displayName: _localDisplayName,
          avatarUrl: _localAvatarUrl,
          audioOnly: useAudioOnly,
          initialMicEnabled: _micEnabled,
          // Keep the chosen output: a voice call stays at the ear.
          speaker: _speakerOn,
        );
        // Erfolg → Counter zurücksetzen
        _reconnectAttempt = 0;
        _isReconnecting = false;
      } catch (e) {
        if (kDebugMode) debugPrint('🔁 Reconnect-Versuch fehlgeschlagen: $e');
        _isReconnecting = false;
        // Nächster Versuch
        _scheduleAutoReconnect();
      }
    });
  }

  void _cancelAutoReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempt = 0;
    _isReconnecting = false;
  }

  /// 🔁 Bundle 3.1: Token-Refresh — verhindert "Authentifizierung erforderlich"
  /// nach 4h Call. Liest `exp` aus dem JWT und plant ein Refresh ~5 min vor
  /// Ablauf. Holt einen frischen Token von der Edge Function und gibt ihn
  /// per `Room.setE2EEEnabled` ähnlicher API an LiveKit weiter (siehe
  /// `_applyRefreshedToken`).
  void _scheduleTokenRefresh(String token) {
    _cancelTokenRefresh();
    final exp = _jwtExpEpoch(token);
    if (exp == null) {
      // Fallback: Wenn exp nicht dekodierbar ist (malformed JWT), trotzdem
      // refreshen — nach 3h30min — damit User nach 4h nicht silent disconnected.
      if (kDebugMode) {
        debugPrint(
            '⚠️ Token-exp nicht dekodierbar → Fallback-Refresh in 3h30min');
      }
      _tokenRefreshTimer =
          Timer(const Duration(hours: 3, minutes: 30), _refreshToken);
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final secondsLeft = exp - now;
    // 5 min vor Ablauf refreshen, mindestens 30 s Vorlaufzeit lassen.
    final leadSeconds = secondsLeft - 300;
    if (leadSeconds < 30) {
      // Token läuft sehr bald ab — sofort refreshen.
      _refreshToken();
      return;
    }
    if (kDebugMode) {
      debugPrint(
          '🔁 Token-Refresh in ${leadSeconds}s geplant (exp in ${secondsLeft}s)');
    }
    _tokenRefreshTimer = Timer(Duration(seconds: leadSeconds), _refreshToken);
  }

  void _cancelTokenRefresh() {
    _tokenRefreshTimer?.cancel();
    _tokenRefreshTimer = null;
  }

  /// Decodiert den `exp`-Claim aus einem JWT (epoch-Sekunden) oder null.
  int? _jwtExpEpoch(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      // Base64URL → bytes → JSON → exp.
      final pad = '=' * ((4 - parts[1].length % 4) % 4);
      final json = utf8.decode(base64Url.decode(parts[1] + pad));
      final claims = jsonDecode(json) as Map<String, dynamic>;
      final exp = claims['exp'];
      if (exp is int) return exp;
      if (exp is num) return exp.toInt();
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _refreshToken() async {
    final room = _room;
    final roomName = _roomName;
    if (room == null || roomName == null) return;
    if (kDebugMode) debugPrint('🔁 Token-Refresh: starte …');
    try {
      final supabase = Supabase.instance.client;
      await _freshSignIn();
      final session = supabase.auth.currentSession;
      final bearerToken = session?.accessToken ?? ApiConfig.supabaseAnonKey;
      final guestId = await _getOrCreateClientGuestId();

      final res = await http
          .post(
            Uri.parse(ApiConfig.livekitTokenUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $bearerToken',
              'apikey': ApiConfig.supabaseAnonKey,
            },
            body: jsonEncode({
              'roomName': roomName,
              if (_activeDisplayName != null) 'displayName': _activeDisplayName,
              'clientGuestId': guestId,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (res.statusCode != 200) {
        if (kDebugMode) {
          debugPrint('⚠️ Token-Refresh Server-Fehler ${res.statusCode}');
        }
        // L11: Exponential backoff (60s → 120s → 300s → 600s)
        _tokenRefreshFailureCount++;
        final backoffSec =
            [60, 120, 300, 600][_tokenRefreshFailureCount.clamp(1, 4) - 1];
        _tokenRefreshTimer =
            Timer(Duration(seconds: backoffSec), _refreshToken);
        return;
      }
      _tokenRefreshFailureCount = 0; // Reset bei Erfolg
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final newToken = data['token'] as String?;
      if (newToken == null || newToken.isEmpty) return;
      _currentToken = newToken;

      // Versuch: LiveKit-Client `Room.updateToken(...)` ist seit 2.x verfügbar
      // (in Pre-2.5 hieß es teilweise anders). Fallback: stilles Re-Schedule.
      try {
        // ignore: avoid_dynamic_calls
        await (room as dynamic).updateToken(newToken);
        if (kDebugMode) debugPrint('✅ Token erfolgreich erneuert');
      } catch (e) {
        if (kDebugMode) {
          debugPrint('⚠️ Room.updateToken nicht verfügbar: $e — '
              'plane Re-Schedule für nächsten Refresh-Window');
        }
      }
      _scheduleTokenRefresh(newToken);
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ Token-Refresh fehlgeschlagen: $e');
      // L11: Exponential backoff (60s → 120s → 300s → 600s)
      _tokenRefreshFailureCount++;
      final backoffSec =
          [60, 120, 300, 600][_tokenRefreshFailureCount.clamp(1, 4) - 1];
      _tokenRefreshTimer = Timer(Duration(seconds: backoffSec), _refreshToken);
    }
  }

  int _tokenRefreshFailureCount = 0;

  String _friendlyError(Object e) {
    final s = e.toString();
    if (s.contains('SocketException') || s.contains('Failed host lookup')) {
      return 'Keine Internet-Verbindung — bitte WLAN/Mobilfunk prüfen.';
    }
    if (s.contains('TimeoutException')) {
      return 'Server reagiert nicht. Bitte später erneut versuchen.';
    }
    if (s.contains('401') || s.contains('Nicht authentifiziert')) {
      return 'Nicht angemeldet. Bitte App neu starten und einloggen.';
    }
    if (s.contains('503') || s.contains('nicht konfiguriert')) {
      return 'Sprach-Anruf ist serverseitig noch nicht aktiviert.';
    }
    if (s.contains('Mikrofon-Berechtigung') ||
        s.contains('Kamera-Berechtigung')) {
      return s.replaceFirst('Exception: ', '');
    }
    return s.replaceFirst('Exception: ', '');
  }

  /// Android: call mode for the microphone and the speaker.
  Future<void> _usePhoneCallAudio() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await rtc.Helper.setAndroidAudioConfiguration(
          rtc.AndroidAudioConfiguration.communication);
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ call audio mode: $e');
    }
  }

  /// Android: back to normal phone audio once no call is running any more,
  /// so other apps get the microphone and the normal mode again.
  Future<void> _givePhoneAudioBack() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    if (LiveAudioState.active) return;
    try {
      await rtc.Helper.clearAndroidCommunicationDevice();
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ clear call device: $e');
    }
    if (LiveAudioState.active) return;
    await PhoneSound.normal();
    await PhoneSound.openMicrophone();
    // Android ends its call sound a moment later and would bring back what
    // was set before the call, which can be call mode again.
    Timer(const Duration(milliseconds: 1500), () {
      if (LiveAudioState.active) return;
      unawaited(PhoneSound.normal());
      unawaited(PhoneSound.openMicrophone());
    });
  }

  Timer? _talkSoundTimer;

  void _talkSoundSoon() {
    _talkSoundTimer?.cancel();
    _talkSoundTimer =
        Timer(const Duration(milliseconds: 500), () => _holdTalkSound());
  }

  /// Makes the others audible on this phone: call mode, and the loudspeaker or
  /// the ear as chosen. A headset is left to WebRTC, which prefers it.
  Future<void> _holdTalkSound() async {
    if (!isConnected) return;
    try {
      await Hardware.instance.setPreferSpeakerOutput(_speakerOn);
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ setPreferSpeakerOutput failed: $e');
    }
    if (await headsetConnected() || !isConnected) return;
    await PhoneSound.talk(speaker: _speakerOn);
  }

  /// Every voice in the room is asked for again when it got lost.
  void _hearEverybody() {
    final r = _room;
    if (r == null || !isConnected) return;
    for (final p in r.remoteParticipants.values) {
      for (final pub in p.audioTrackPublications) {
        try {
          if (!pub.enabled) pub.enable().ignore();
          if (!pub.subscribed && pub.subscriptionAllowed) {
            pub.subscribe().ignore();
          }
        } catch (e) {
          if (kDebugMode) debugPrint('⚠️ hear everybody: $e');
        }
      }
    }
  }

  final DeadMicWatch _deadMic = DeadMicWatch();
  bool _micCheckRunning = false;

  /// A microphone that is on but delivers nothing is started again, so that
  /// the others hear this person.
  Future<void> _watchMic() async {
    if (_micCheckRunning || _micToggleInFlight || !isConnected) return;
    _micCheckRunning = true;
    try {
      final level = _micEnabled ? await localMicSourceLevel() : null;
      if (!_deadMic.tick(on: _micEnabled, level: level)) return;
      final lp = _room?.localParticipant;
      if (lp == null || _micToggleInFlight) return;
      _micToggleInFlight = true;
      try {
        await PhoneSound.openMicrophone();
        for (final pub in lp.audioTrackPublications) {
          if (pub.source != TrackSource.microphone) continue;
          final track = pub.track;
          if (track != null) {
            await track.restartTrack().timeout(const Duration(seconds: 5));
          }
        }
      } finally {
        _micToggleInFlight = false;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ mic restart: $e');
    } finally {
      _micCheckRunning = false;
    }
  }

  @override
  void dispose() {
    LiveAudioState.release(this);
    _talkSoundTimer?.cancel();
    unawaited(_givePhoneAudioBack());
    _focusTimer?.cancel();
    _stopDurationTimer();
    _cancelTokenRefresh();
    _cancelAutoReconnect();
    _networkSub?.cancel();
    _networkSub = null;
    try {
      _listener?.dispose();
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ [LiveKit] dispose listener: $e');
    }
    _listener = null;
    try {
      _room?.disconnect();
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ [LiveKit] dispose disconnect: $e');
    }
    try {
      _room?.dispose();
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ [LiveKit] dispose room: $e');
    }
    _room = null;
    try {
      _callSignalCtrl.close();
    } catch (_) {/* already closed */}
    try {
      _reactionsCtrl.close();
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ [LiveKit] dispose reactionsCtrl: $e');
    }
    _remoteVolumes.clear();
    _activeSpeakers = const <String>{};
    super.dispose();
  }

  /// Holt oder erstellt eine stabile Guest-ID die in SharedPreferences
  /// persistiert wird. Wird der Edge Function als clientGuestId mitgegeben
  /// damit (a) Reconnects als gleicher User erkannt werden und (b) zwei
  /// Geräte mit dem gleichen Display-Name nicht in Identity-Clash kommen.
  static const _kGuestIdKey = 'wb.livekit.client_guest_id';

  Future<String> _getOrCreateClientGuestId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? id = prefs.getString(_kGuestIdKey);
      if (id != null && id.length >= 8) return id;
      // Erzeuge neue 16-stellige zufällige ID (URL-safe)
      const alpha = 'abcdefghijklmnopqrstuvwxyz0123456789';
      final rnd = Random.secure();
      id = List.generate(16, (_) => alpha[rnd.nextInt(alpha.length)]).join();
      await prefs.setString(_kGuestIdKey, id);
      return id;
    } catch (_) {
      // Fallback: in-memory random (nicht persistent, aber besser als nichts)
      const alpha = 'abcdefghijklmnopqrstuvwxyz0123456789';
      final rnd = Random();
      return List.generate(16, (_) => alpha[rnd.nextInt(alpha.length)]).join();
    }
  }
}
