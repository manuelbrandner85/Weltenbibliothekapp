import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint, kIsWeb;
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:async';
import '../shared/livekit_group_call_screen.dart';
import 'kaninchenbau/kaninchenbau_screen.dart';
import '../../services/supabase_service.dart'; // 🔥 supabase Auth
import 'package:supabase_flutter/supabase_flutter.dart' show RealtimeChannel;
import '../../services/activity_log_service.dart';
import '../../services/cloudflare_api_service.dart';
import '../../services/chat_notification_service.dart'; // 🔔 NOTIFICATIONS
import '../../services/user_service.dart'; // 🆕 User Service für Auth
import '../../services/pinned_message_service.dart'; // 📌 E2 Pin-Service
import '../../widgets/mention_autocomplete.dart'; // @ MENTIONS
import '../../widgets/pinned_banner_v2.dart'; // 📌 E2 Sticky-Banner
import '../../services/feature_flags.dart';
import '../../widgets/live/live_chat_hero.dart';
import '../../services/live_schedule_service.dart';
import '../../widgets/live/empty_chat_orb.dart';
import '../../widgets/live/chat_intelligence_widgets.dart'
    show CatchupCard, TopicCloud, SmartReplyComputer;
import '../../widgets/live/pins_polls_header.dart';
import '../../widgets/live/message_bar_v2.dart';
import '../live/live_replay_library_screen.dart';
import '../../widgets/user_quick_profile_sheet.dart'; // 👤 Avatar-Quick-View
import 'package:image_picker/image_picker.dart'; // 📷 Image Picker
// 👤 PROFIL
import '../../services/storage_service.dart'; // StorageService for profile access
import '../../core/storage/unified_storage_service.dart'; // UnifiedStorageService sync
import '../../models/materie_profile.dart'; // MaterieProfile model
import '../../services/profile_sync_service.dart'; // ProfileSyncService
// Riverpod
// 🔥 BACKEND SYNC
// import '../../services/voice_message_service_export.dart'; // 🎙️ VOICE MESSAGE (Disabled for Android)
// import '../../widgets/voice_record_button.dart'; // 🎙️ VOICE RECORD BUTTON (Disabled for Android)
// webrtc_voice_service entfernt — Migration auf LiveKit (siehe livekit_call_service.dart)
// voice_participant_header_bar entfernt — UI kommt im LiveKit-Folge-PR
import '../../widgets/offline_indicator.dart'; // 📡 OFFLINE INDICATOR (NEW Phase 3)
// 👤 MATERIE PROFIL MODEL
import '../shared/profile_editor_screen.dart'; // ✅ Profile Editor
import '../../services/moderation_service.dart'; // 🔧 ADMIN MODERATION
import '../../core/constants/roles.dart'; // 🔐 ADMIN SYSTEM (v103)
import '../../widgets/error_display_widget.dart'; // 🎨 ERROR DISPLAY (NEW)
// 💬 Enhanced Message Bubble
import '../../widgets/message_reactions_widget.dart'; // 😀 Message Reactions
import '../../widgets/message_edit_widget.dart'; // ✏️ Message Edit
// 🗑️ Message Delete
import '../../widgets/message_search_widget.dart'; // 🔍 Message Search
import '../../widgets/poll_widget.dart'; // 🗳️ Poll Widget
import '../../widgets/pinned_message_banner.dart'; // 📌 Pinned Message Banner

// modern_voice_chat_screen + video_voice_chat_screen entfernt — siehe LiveKit-Folge-PR
// webrtc_call_provider entfernt — Riverpod-State kommt jetzt aus livekit_call_provider
// 🎤 Admin Dialogs & Notifications
// 🚫 Kick User Dialog
// 🔴 Ban User Dialog
// ⚠️ Warning Dialog
// 📢 Admin Notifications
// 📋 Admin Action Models
// 🎤 Voice Player Widget
import '../../widgets/android_voice_recorder.dart'; // 🎤 Android Voice Recorder (flutter_sound)
// import '../../widgets/telegram_voice_recorder.dart'; // 🎙️ Telegram Voice Recorder (Disabled for Android)
// 🎵 Telegram Voice Player
import '../../widgets/voice_message_player.dart'
    show ChatVoicePlayer; // 🎤 Chat Voice Player (New)
// 🛸 UFO-Sichtungen
// 🎭 Geopolitik-Kartierung
// 👁️ Verbindungsnetz
// 🔬 Forschungs-Archiv
// 💊 Kritische Gesundheitsforschung
// ✨ Batch-1 Chat-Erweiterungen
import '../../widgets/chat/chat_markdown_text.dart';
import '../../widgets/chat/chat_emoji_picker_button.dart';
import '../../widgets/chat/chat_status_banner.dart';
import '../../widgets/chat/chat_new_messages_fab.dart';
import '../../widgets/chat/chat_unread_badge.dart';
import '../../widgets/chat/chat_room_info_sheet.dart';
import '../../widgets/chat/chat_read_receipt_indicator.dart';
import '../../widgets/chat/chat_link_preview_card.dart';
import '../../widgets/chat/bouncing_dots_bubble.dart';
import '../../widgets/chat/chat_image_viewer.dart';
import '../../services/chat/presence_service.dart';
import '../../services/chat/read_receipt_service.dart';
import '../../services/chat/link_preview_service.dart';
import '../../services/chat/chat_rate_limit_service.dart';
import '../../services/haptic_feedback_service.dart';
import '../../services/offline_sync_service.dart';
import '../../services/chat/chat_word_filter_service.dart';
import '../../services/chat/chat_draft_service.dart';
import '../../services/chat/recent_rooms_service.dart';
import '../../services/chat/mention_notification_service.dart';
import '../../services/chat/user_block_service.dart';
import '../../services/chat/unread_tracker_service.dart';
import '../../widgets/chat_animated_background.dart';
import '../../widgets/live_room_banner.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/wb/wb_emoji_icon.dart';
import '../../utils/wb_error_text.dart';

part 'materie_live_chat_screen/widgets_1.dart';
part 'materie_live_chat_screen/widgets_2.dart';

/// MATERIE-WELT LIVE-CHAT - Cloudflare Edition
class MaterieLiveChatScreen extends StatefulWidget {
  final String? initialRoom;

  const MaterieLiveChatScreen({super.key, this.initialRoom});

  @override
  State<MaterieLiveChatScreen> createState() => _MaterieLiveChatScreenState();
}

class _MaterieLiveChatScreenState extends State<MaterieLiveChatScreen>
    with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final CloudflareApiService _api = CloudflareApiService();
  final ScrollController _scrollController = ScrollController();
  final ChatNotificationService _notificationService =
      ChatNotificationService(); // 🔔 NEW
  RealtimeChannel? _realtimeChannel; // 🔴 Supabase Realtime

  late String _selectedRoom;

  // Live-Schedule (lokal persistiert via LiveScheduleService)
  DateTime? _scheduledAt;
  String? _scheduledTopic;

  /// Maps internal room key → DB room ID (materie world)
  static const Map<String, String> _roomIdMap = {
    'politik': 'materie-politik',
    'geschichte': 'materie-geschichte',
    'ufo': 'materie-ufo',
    'ufos': 'materie-ufo',
    'verschwoerungen': 'materie-verschwoerung',
    'verschwoerung': 'materie-verschwoerung',
    'wissenschaft': 'materie-wissenschaft',
    'technologie': 'materie-tech',
    'tech': 'materie-tech',
    'gesundheit': 'materie-gesundheit',
    'medien': 'materie-medien',
    'finanzen': 'materie-finanzen',
  };

  /// Returns the full DB room ID for the currently selected room.
  String get _fullRoomId =>
      _roomIdMap[_selectedRoom] ?? 'materie-$_selectedRoom';
  String _username =
      ''; // ✅ Leer bis Profil geladen – isOwn-Check + Profil-Dialog funktionieren korrekt
  late String
      _userId; // 🔥 Real User ID from UserService (initialized in initState)
  String _avatar = '👤'; // 🆕 Avatar Emoji (default)
  String? _avatarEmoji; // 🆕 Avatar Emoji aus Profil
  String? _avatarUrl; // 🆕 Avatar URL aus Profil

  List<Map<String, dynamic>> _messages = [];
  List<Map<String, dynamic>> _polls = []; // 🗳️ POLLS

  /// v5.44.7: Smart-Reply-Vorschlaege fuer MessageBarV2 (siehe Energie).
  List<String>? _computeSmartReplies() {
    if (_messages.isEmpty) return null;
    Map<String, dynamic>? lastForeign;
    for (var i = _messages.length - 1; i >= 0; i--) {
      final msg = _messages[i];
      final sender = msg['username']?.toString() ?? '';
      if (sender.isNotEmpty && sender != _username) {
        lastForeign = msg;
        break;
      }
    }
    if (lastForeign == null) return null;
    final text =
        (lastForeign['content'] ?? lastForeign['text'] ?? '').toString();
    if (text.trim().isEmpty) return null;
    return SmartReplyComputer.computeQuick(
      lastMessageText: text,
      world: 'materie',
    );
  }

  // 🚩 v5.44.2 Phase 2: Adapter fuer neuen PinsPollsHeader (siehe Energie).
  List<PinnedMessageEntry> get _pinsForNewHeaderMaterie =>
      const <PinnedMessageEntry>[];
  List<ActivePollEntry> get _pollsForNewHeaderMaterie {
    if (_polls.isEmpty) return const <ActivePollEntry>[];
    return _polls.map((p) {
      final opts = (p['options'] as List?) ?? const [];
      return ActivePollEntry(
        id: (p['id'] ?? '').toString(),
        question: (p['question'] ?? '').toString(),
        options: opts.map((o) {
          final m =
              (o is Map) ? Map<String, dynamic>.from(o) : <String, dynamic>{};
          return PollOption(
            label: (m['label'] ?? m['text'] ?? '').toString(),
            votes: (m['votes'] as num?)?.toInt() ?? 0,
          );
        }).toList(growable: false),
        totalVotes: (p['total_votes'] as num?)?.toInt() ?? 0,
        userVoteIndex: (p['user_vote_index'] as num?)?.toInt(),
      );
    }).toList(growable: false);
  }

  bool _isLoading = false;
  String? _errorMessage; // 🎨 NEW: Error state
  bool _profileDialogShown = false; // 🚨 Flag: Verhindert mehrfaches Popup
  Timer? _refreshTimer;
  StreamSubscription<int>? _pendingSub;

  // 🆕 ENHANCED FEATURES
  List<String> _mentionSuggestions = []; // @ Auto-Complete
  bool _showMentionPicker = false;

  // 🎙️ VOICE RECORDING
  // UNUSED FIELD: bool _isRecordingVoice = false;
  // UNUSED FIELD: Duration _recordingDuration = Duration.zero;
  // UNUSED FIELD: Timer? _recordingTimer;
  final FocusNode _inputFocusNode = FocusNode(); // Input Focus
  bool _isInputFocused = false; // 🔧 FIX 10: Explicit focus state

  // 🎤➤ DYNAMIC BUTTON STATE
  bool _hasText = false; // true = Send Button, false = Voice Button

  // 🆕 FEATURE 1: WEBRTC VOICE ROOM
  // ⏳ Voice-Room-Migration WebRTC → LiveKit. UI kommt im Folge-PR.
  // Voice-Button zeigt vorerst Coming-Soon-SnackBar.

  // 🆕 ADMIN ACTION SERVICE

  // 🆕 FEATURE 2: TYPING INDICATORS (live via Supabase Broadcast)
  final Set<String> _typingUsers = {};
  Timer? _typingStopTimer;
  bool _isCurrentlyTyping = false;

  // Feature #17: Smart replies
  List<String> _smartReplies = [];

  // Feature #16: Message scheduler
  final List<(DateTime, String)> _scheduledMessages = [];
  final List<Timer> _scheduledTimers = [];

  // 🆕 FEATURE 3: SWIPE TO REPLY
  Map<String, dynamic>? _replyingTo;

  // 🆕 PHASE 2: MESSAGE EDIT/DELETE/SEARCH
  String? _editingMessageId;
  bool _showSearch = false;

  // 🆕 FEATURE 4: EMOJI REACTIONS
  // ignore: unused_field
  final Map<String, Map<String, List<String>>> _messageReactions =
      {}; // messageId -> emoji -> userIds

  // ✨ Batch-1: Smart autoscroll + pagination + reconnect-state
  bool _isAtBottom = true;
  int _newMessagesCount = 0;
  DateTime? _unreadSeparatorTime; // Zeitstempel der letzten Raum-Öffnung
  bool _loadingOlder = false;
  bool _hasMoreOlder = true;
  bool _reconnecting = false;

  // ✨ Chat UX Redesign: Animationen + Mood
  late AnimationController _headerAuraCtrl;
  late AnimationController _headerOrbitCtrl;
  String _myMood = '';
  bool _showMoodPicker = false;

  // 🔧 FIX 16: MATERIE Räume - API-kompatible IDs (Verschwörungstheorien-Themen)
  final Map<String, Map<String, dynamic>> _materieRooms = {
    'politik': {
      'name': '🎭 Geopolitik & Weltordnung',
      'description': 'Weltpolitik, geheime Agenden, Neue Weltordnung',
      'color': Colors.red,
      'icon': '🎭',
      'tool': 'Weltpolitik-Kartierung',
      'toolDescription':
          'Gemeinsam politische Ereignisse & Verbindungen visualisieren',
    },
    'geschichte': {
      'name': '🏛️ Alternative Geschichte',
      'description': 'Verborgene Geschichte, antike Hochkulturen, Tartaria',
      'color': Colors.amber,
      'icon': '🏛️',
      'tool': 'Zeitleiste (Shared)',
      'toolDescription': 'Gemeinsame alternative Geschichts-Timeline erstellen',
    },
    'ufo': {
      'name': '🛸 UFOs & Außerirdisches',
      'description': 'Sichtungen, Kontakte, geheime Programme',
      'color': Colors.green,
      'icon': '🛸',
      'tool': 'Sichtungskarte (Global)',
      'toolDescription': 'UFO-Sichtungen weltweit gemeinsam dokumentieren',
    },
    'verschwoerungen': {
      'name': '👁️ Verschwörungen & Wahrheit',
      'description': 'Deep State, Geheimgesellschaften, Symbolik',
      'color': Colors.purple,
      'icon': '👁️',
      'tool': 'Verbindungsnetz',
      'toolDescription':
          'Zusammenhänge zwischen Ereignissen & Personen visualisieren',
    },
    'wissenschaft': {
      'name': '🔬 Unterdrückte Technologie',
      'description': 'Freie Energie, Tesla, verbotene Erfindungen',
      'color': Colors.blue,
      'icon': '🔬',
      'tool': 'Forschungs-Archiv (Shared)',
      'toolDescription': 'Gemeinsame Sammlung unterdrückter Technologien',
    },
  };

  @override
  void initState() {
    super.initState();

    // ✨ Chat UX Redesign: Header-Animationen starten
    _headerAuraCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 4))
          ..repeat(reverse: true);
    _headerOrbitCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 15))
          ..repeat();

    // 🔥 Initialize User ID — bevorzugt Supabase-User-ID (matched die ID in
    // chat_messages.user_id), Fallback InvisibleAuth.
    // Bundle 4.3: Vorher wurde _userId zwischen initState und Profil-Load
    // umgeschrieben — Race-Window in dem Realtime-INSERTs eigene Messages
    // als "von anderen" zählten. Jetzt synchron mit Supabase-Session.
    _userId = supabase.auth.currentUser?.id ?? UserService.getCurrentUserId();

    // 🔧 FIX 18: Set initial room from dashboard navigation
    _selectedRoom = widget.initialRoom ?? 'politik';
    RecentRoomsService.instance.touch('materie', _selectedRoom);
    _loadLiveSchedule();

    // 🎥 Voice-Service: WebRTC → LiveKit Migration läuft. Init geschieht
    // jetzt via LiveKitCallService.joinRoom() beim User-Klick auf Voice-Button.

    // 📝 Listen to input changes for @ mentions
    _messageController.addListener(_onInputChanged);

    // 🔧 FIX 10: Listen for input focus changes with explicit state
    _inputFocusNode.addListener(() {
      if (mounted) {
        setState(() {
          _isInputFocused = _inputFocusNode.hasFocus;
          debugPrint('🎯 [MATERIE INPUT] focused: $_isInputFocused');
        });
      }
    });

    // ✨ Batch-1: Scroll-Listener für at-bottom Detection + Pagination
    _scrollController.addListener(_onScroll);

    // Ungelesen-Separator: lastSeen vor markSeen speichern — Nachrichten danach sind neu
    UnreadTrackerService.instance.lastSeen(_fullRoomId).then((t) {
      if (mounted && t != null) setState(() => _unreadSeparatorTime = t);
    });
    // ✨ Batch-1: Beim ersten Öffnen Raum als gesehen markieren.
    UnreadTrackerService.instance.markSeen(_fullRoomId);

    // 🔴 SUPABASE REALTIME: Echtzeit-Subscription starten (sofort, parallel zu Profil-Load)
    _subscribeToRoom(_fullRoomId);

    // 📡 Pending-Cleanup: Queue-Empty → lokale Pending-Platzhalter entfernen,
    //    echte Nachrichten kommen via Realtime rein (oder per Reload).
    _pendingSub = OfflineSyncService().pendingActionsStream.listen((count) {
      if (count == 0 && mounted) {
        final hadPending = _messages.any(
          (m) => m['id']?.toString().startsWith('pending_') == true,
        );
        if (hadPending) {
          setState(() {
            _messages.removeWhere(
              (m) => m['id']?.toString().startsWith('pending_') == true,
            );
          });
          _loadMessages(silent: true);
        }
      }
    });

    // Bundle 6.6: Auto-Refresh-Timer entfernt — Realtime ist primär,
    // 30s-Polling war doppelter Server-Traffic. Profil/Polls werden
    // bei Roomwechsel und beim manuellen Pull-to-Refresh nachgeladen.

    // Profil VOR Nachrichten laden → Username garantiert gesetzt wenn User schreibt.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _loadUsernameFromProfile();
      if (!mounted) return;
      _notificationService.setCurrentUsername(_username);
      // ✨ Batch-2: Presence aktivieren, sobald der Username bekannt ist.
      await _refreshPresence();
      if (!mounted) return;
      // ✨ Batch-2.3: Read-Receipts für den Raum streamen + markieren.
      await ReadReceiptService.instance.watchRoom(_fullRoomId);
      if (!mounted) return;
      await _markRoomRead();
      if (!mounted) return;
      await _loadMessages();
      if (!mounted) return;
      _loadPolls();
    });
  }

  Future<void> _loadLiveSchedule() async {
    final sched =
        await LiveScheduleService.instance.load('materie', _selectedRoom);
    if (!mounted) return;
    setState(() {
      _scheduledAt = sched?.when;
      _scheduledTopic = sched?.topic;
    });
  }

  // didChangeDependencies removed – profile loading happens once in initState.

  Future<void> _loadUsernameFromProfile() async {
    MaterieProfile? profile;
    try {
      final storage = StorageService();
      profile = storage.getMaterieProfile();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Fehler beim Laden des Materie-Profils: $e');
      }
      // Fall through – profile stays null → dialog will be shown
    }

    // 🌐 Web-Fallback: WebAuthGate-Login schreibt nur `web_user_name` in
    // SharedPrefs, kein Hive-Profile. Damit Chat trotzdem funktioniert
    // wie auf der App, picken wir den Web-Username als Fallback.
    if (kIsWeb && (profile == null || profile.username.isEmpty)) {
      try {
        final webName = await UserService.getCurrentUsernameAsync();
        if (webName != 'Gast' && mounted) {
          setState(() {
            _username = webName;
            _userId = UserService.getCurrentUserId();
            _avatar = '👤';
            _avatarEmoji = null;
            _avatarUrl = null;
          });
          return;
        }
      } catch (e) {
        if (kDebugMode) debugPrint('⚠️ Web username-fallback Fehler: $e');
      }
    }

    if (profile != null && profile.username.isNotEmpty) {
      if (mounted) {
        setState(() {
          _username = profile!.username;
          _userId = supabase.auth.currentUser?.id ?? '';
          _avatar = profile.avatarEmoji ?? '👤';
          _avatarEmoji = profile.avatarEmoji;
          _avatarUrl = profile.avatarUrl;
        });
      }
      // Sync into user_data box so AdminStateNotifier can find it
      try {
        final unified = UnifiedStorageService();
        await unified.saveProfile('materie', {
          'username': profile.username,
          'role': profile.role ?? 'user',
          'avatar_emoji': profile.avatarEmoji,
          'avatar_url': profile.avatarUrl,
        });
      } catch (e) {
        if (kDebugMode)
          debugPrint('materie_live_chat_screen: silent catch -> $e');
      }
      _notificationService.setCurrentUsername(_username);
      if (kDebugMode) {
        debugPrint(
            '✅ Username aus Materie-Profil geladen: $_username (role: ${profile.role})');
      }
      // ✅ Flag NICHT zurücksetzen – verhindert erneutes Popup nach
      // Rückkehr aus ProfileEditorScreen wenn Profil schon existiert
    } else {
      // Kein Profil → Dialog einmalig zeigen
      if (kDebugMode) {
        debugPrint('⚠️ Kein Materie-Profil gefunden – zeige Profil-Dialog');
      }
      if (!_profileDialogShown) {
        _profileDialogShown = true;
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) _showUsernameDialog();
        });
      }
    }
  }

  @override
  void dispose() {
    _headerAuraCtrl.dispose();
    _headerOrbitCtrl.dispose();
    _messageController.removeListener(_onInputChanged);
    _messageController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _inputFocusNode.dispose();
    _refreshTimer?.cancel();
    _refreshTimer = null;
    _pendingSub?.cancel();
    _pendingSub = null;
    _realtimeChannel?.unsubscribe();
    _realtimeChannel = null;
    _realtimeRetryTimer?.cancel();
    _realtimeRetryTimer = null;
    _typingStopTimer?.cancel();
    _typingStopTimer = null;
    PresenceService.instance.leave();
    ReadReceiptService.instance.leave();
    for (final t in _scheduledTimers) {
      t.cancel();
    }
    _scheduledTimers.clear();
    super.dispose();
  }

  // ✨ Batch-1: Pagination — ältere Nachrichten laden.
  Future<void> _loadOlderMessages() async {
    if (_loadingOlder) return;
    setState(() => _loadingOlder = true);
    try {
      final oldest = _messages.first;
      final cursor = (oldest['created_at'] ?? oldest['timestamp'])?.toString();
      final cursorId = oldest['id']?.toString();
      if (cursor == null || cursor.isEmpty) return;
      final older = await SupabaseChatService.instance.getMessagesBefore(
        _fullRoomId,
        before: cursor,
        beforeId: cursorId,
        limit: 50,
      );
      if (!mounted) return;
      if (older.isEmpty) {
        setState(() => _hasMoreOlder = false);
        return;
      }
      final priorExtent = _scrollController.hasClients
          ? _scrollController.position.maxScrollExtent
          : 0.0;
      final priorOffset = _scrollController.hasClients
          ? _scrollController.position.pixels
          : 0.0;
      final existingIds = _messages.map((m) => m['id']).toSet();
      final merged = <Map<String, dynamic>>[
        ...older.where((m) => !existingIds.contains(m['id'])),
        ..._messages,
      ];
      setState(() => _messages = merged);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scrollController.hasClients) return;
        final delta = _scrollController.position.maxScrollExtent - priorExtent;
        _scrollController.jumpTo(priorOffset + delta);
      });
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ Materie loadOlder failed: $e');
    } finally {
      if (mounted) setState(() => _loadingOlder = false);
    }
  }

  // C4: Realtime Auto-Reconnect mit Exponential Backoff
  Timer? _realtimeRetryTimer;
  int _realtimeRetryCount = 0;

  Future<void> _loadMessages({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null; // Clear previous error
      });
    }

    try {
      // 🔧 Lade echte Chat-Nachrichten von Cloudflare API
      final messages = await _api
          .getChatMessages(
            _fullRoomId, // 'materie-politik' etc.
            realm: 'materie',
            limit: 50,
          )
          .timeout(const Duration(seconds: 15));

      // 🔧 DEBUG: Log message count
      if (kDebugMode) {
        debugPrint(
            '✅ MATERIE Chat geladen: ${messages.length} Nachrichten von Cloudflare');
        if (messages.isNotEmpty) {
          debugPrint(
              '🔍 Erste Nachricht keys: ${messages.first.keys.toList()}');
          debugPrint('🔍 Erste Nachricht id: ${messages.first['id']}');
          debugPrint(
              '🔍 Erste Nachricht message: ${messages.first['message']}');
        } else {
          debugPrint('⚠️ Keine Nachrichten geladen für Raum: $_selectedRoom');
        }
      }

      if (mounted) {
        setState(() {
          // Worker returns messages in ascending order (created_at.asc)
          // → already chronological, no reversal needed
          _messages = messages;
          _isLoading = false;
          _errorMessage = null;
        });
      }

      // Reactions aus DB nachladen und in _messages einpflegen
      _loadReactionsForMessages(messages);

      // Auto-scroll zum Ende
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom();
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ MATERIE Chat Load Error: $e');
        debugPrint('❌ Error type: ${e.runtimeType}');
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString(); // Store error for ErrorDisplayWidget
        });
      }
    }
  }

  Future<void> _loadReactionsForMessages(
      List<Map<String, dynamic>> messages) async {
    if (messages.isEmpty || !mounted) return;
    final ids = messages
        .map((m) => m['id']?.toString())
        .where((id) => id != null && !id.startsWith('pending_'))
        .cast<String>()
        .toList();
    if (ids.isEmpty) return;
    final reactionMap =
        await SupabaseChatService.instance.loadReactionsForMessages(ids);
    if (!mounted || reactionMap.isEmpty) return;
    setState(() {
      for (final msg in _messages) {
        final id = msg['id']?.toString();
        if (id != null && reactionMap.containsKey(id)) {
          msg['reactions'] = reactionMap[id]!.map(
            (emoji, users) =>
                MapEntry<String, dynamic>(emoji, List<dynamic>.from(users)),
          );
        }
      }
    });
  }

  // 🗳️ LOAD POLLS
  Future<void> _loadPolls({bool silent = false}) async {
    try {
      final polls = await _api.getPolls(_fullRoomId);
      if (mounted) {
        _polls = polls; // ← Update direkt

        // ✅ setState NUR wenn NICHT silent
        if (!silent) {
          if (mounted) setState(() {});
        }
      }
    } catch (e) {
      if (!silent && kDebugMode) debugPrint('❌ Load polls error: $e');
    }
  }

  /// Bundle 4.8: Doppel-Tap-Schutz analog zu Energie-Screen.
  bool _isSending = false;

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.materie,
      resizeToAvoidBottomInset: true, // 📱 Mobile: Keyboard doesn't cover input
      backgroundColor: const Color(0xFF04080F),
      appBar: WBGlassAppBar(
        world: WBWorld.materie,
        titleWidget: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _showRoomInfoSheet,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  WBEmojiIcon(_materieRooms[_selectedRoom]?['icon'] ?? '💬',
                      size: 18),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      (_materieRooms[_selectedRoom]?['name'] as String? ??
                              'MATERIE LIVE-CHAT')
                          .replaceAll(RegExp(r'^\S+\s'), ''),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              ListenableBuilder(
                listenable: PresenceService.instance,
                builder: (_, __) {
                  final count = PresenceService.instance.onlineCount;
                  return Text(
                    count > 0 ? '$count online · Materie-Welt' : 'Materie-Welt',
                    style: TextStyle(
                      fontSize: 11,
                      color: count > 0
                          ? const Color(0xFF2979FF)
                          : Colors.grey[500],
                      fontWeight: FontWeight.w500,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        actions: [
          // 🎥 Live-Einstieg: nur noch ueber den "Live starten"-Button im
          // LiveChatHero (single entry point). Doppelter AppBar-Kamera-Button
          // entfernt, um den Live-Einstieg eindeutig zu machen.
          if (_username.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.alternate_email, color: Colors.white),
              tooltip: 'Erwähnungen',
              onPressed: _showMentionsInbox,
            ),
          IconButton(
            icon: Icon(
              _showSearch ? Icons.close : Icons.search,
              color: _showSearch ? const Color(0xFF2979FF) : Colors.white,
            ),
            onPressed: _toggleSearch,
            tooltip: 'Suchen',
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Animierter Hintergrund — identisch zum LiveKit-Screen
            Positioned.fill(
              child: ChatAnimatedBackground(
                world: 'materie',
                animation: _headerAuraCtrl,
              ),
            ),

            // Main content
            Builder(
              builder: (context) {
                // 🔧 FIX 10: Hide headers using explicit focus state
                final keyboardVisible =
                    MediaQuery.of(context).viewInsets.bottom > 0;
                final hideHeaders = keyboardVisible || _isInputFocused;

                return GestureDetector(
                  onTap: () {
                    if (_isInputFocused) {
                      FocusScope.of(context).unfocus();
                      if (mounted) {
                        setState(() {
                          _isInputFocused = false;
                        });
                      }
                    }
                  },
                  child: Column(
                    children: [
                      // ✨ Batch-1: Status-Banner (Offline / Reconnecting / Pending-Queue)
                      ChatStatusBanner(
                        reconnecting: _reconnecting,
                        worldColor: Colors.red,
                      ),
                      // ✨ v5.43.1: Cinematic Live-Hero (oberhalb der Legacy-Banner)
                      if (!hideHeaders)
                        LiveChatHero(
                          world: 'materie',
                          totalRoomMembers:
                              _messages.length > 50 ? 50 : _messages.length,
                          activeCall: null,
                          scheduledAt: _scheduledAt,
                          scheduledTopic: _scheduledTopic,
                          onJoinCall: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LiveKitGroupCallScreen(
                                  roomName: 'wb-materie-$_selectedRoom',
                                  world: 'materie',
                                  displayName: _username.isNotEmpty
                                      ? _username
                                      : 'Mitglied',
                                  avatarUrl: _avatarUrl,
                                  audioOnly: false,
                                  initialMicEnabled: true,
                                ),
                              ),
                            );
                          },
                          onSeeReplays: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LiveReplayLibraryScreen(
                                    world: 'materie'),
                              ),
                            );
                          },
                          onSchedule: _scheduleLiveSession,
                          // Starte einen neuen Live-Call: First-in-room ist Host.
                          onStartLive: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LiveKitGroupCallScreen(
                                  roomName: 'wb-materie-$_selectedRoom',
                                  world: 'materie',
                                  displayName: _username.isNotEmpty
                                      ? _username
                                      : 'Mitglied',
                                  avatarUrl: _avatarUrl,
                                  // Single entry point: video available,
                                  // toggle inside the call. Mic on by default.
                                  audioOnly: false,
                                  initialMicEnabled: true,
                                ),
                              ),
                            );
                          },
                        ),
                      // 📺 Live-Anruf-Banner (wie Telegram) — zeigt aktive Räume
                      LiveRoomBanner(
                        world: 'materie',
                        currentRoomName: _fullRoomId,
                        onJoin: (roomName) => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LiveKitGroupCallScreen(
                              roomName: 'wb-$roomName',
                              world: 'materie',
                              displayName:
                                  _username.isNotEmpty ? _username : 'Mitglied',
                              avatarUrl: _avatarUrl,
                              audioOnly: false,
                              initialMicEnabled: true,
                            ),
                          ),
                        ),
                      ),
                      // 🚩 v5.44.2 Phase 2 (Beta): neuer PinsPollsHeader hinter Flag.
                      if (FeatureFlags.instance
                          .getSync(FeatureFlag.newPinsHeader))
                        PinsPollsHeader(
                          world: 'materie',
                          pins: _pinsForNewHeaderMaterie,
                          polls: _pollsForNewHeaderMaterie,
                        )
                      else
                        // 📌 Legacy Sticky-Banner für angepinnte Nachrichten (E2)
                        PinnedBannerV2(
                          roomId: _fullRoomId,
                          accent: const Color(0xFF2979FF),
                        ),
                      // 🔍 SEARCH MODE
                      if (_showSearch)
                        Expanded(
                          child: MessageSearchWidget(
                            messages: _messages,
                            onSelectMessage: _jumpToMessage,
                            onClose: _toggleSearch,
                          ),
                        )
                      else ...[
                        // 🔧 HIDE WHEN INPUT FOCUSED OR KEYBOARD OPEN
                        if (!hideHeaders) ...[
                          // ✨ STORIES BAR — Online-User als glühende Avatar-Kreise
                          _buildStoriesBar(),
                          // 📌 PINNED MESSAGE BANNER (shrinkt selbst auf 0 wenn leer)
                          PinnedMessageBanner(
                            room: _selectedRoom,
                            onRefresh: () {
                              _loadMessages();
                            },
                            onTap: () {
                              // ✅ Scroll to bottom (pinned message visible)
                              _scrollToBottom();
                            },
                            worldColor: Colors.red, // MATERIE Red
                          ),
                          // ✅ REMOVED: VoiceChatBanner (redundant - use VoiceParticipantHeaderBar instead)
                          // 🎥 Voice-Header-Bar entfernt — kommt im LiveKit-Folge-PR.
                          // ⌨️ TYPING INDICATORS
                          if (_typingUsers.isNotEmpty) _buildTypingIndicators(),
                          _buildRoomSelector(),
                          // ✨ ROOM VIBE BANNER
                          _buildRoomVibeBanner(),
                          // ✨ v5.44 Phase 2: AI-Catchup wenn User > 24h weg war
                          if (_unreadSeparatorTime != null)
                            CatchupCard(
                              world: 'materie',
                              lastVisit: _unreadSeparatorTime!,
                              recentMessages: _messages.take(50).toList(),
                              onDismiss: () =>
                                  setState(() => _unreadSeparatorTime = null),
                            ),
                          // ✨ v5.44 Phase 2: Topic-Cloud aus letzten Nachrichten
                          if (_messages.length >= 10)
                            TopicCloud(
                              world: 'materie',
                              recentMessages: _messages.take(100).toList(),
                            ),
                        ], // End keyboard-hidden headers
                        // Feature #21: swipe left/right between rooms
                        Expanded(
                          child: GestureDetector(
                            onHorizontalDragEnd: (details) {
                              final v = details.primaryVelocity ?? 0;
                              if (v.abs() < 350) return;
                              final keys = _materieRooms.keys.toList();
                              final idx = keys.indexOf(_selectedRoom);
                              if (v < 0 && idx < keys.length - 1) {
                                _switchToRoom(keys[idx + 1]);
                              }
                              if (v > 0 && idx > 0) {
                                _switchToRoom(keys[idx - 1]);
                              }
                            },
                            behavior: HitTestBehavior.translucent,
                            child: _buildMessageList(),
                          ),
                        ),
                        // 🗳️ ACTIVE POLLS
                        if (_polls.isNotEmpty)
                          Container(
                            height: 180,
                            color:
                                const Color(0xFF1A1A2E).withValues(alpha: 0.5),
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.all(12),
                              itemCount: _polls.length,
                              itemBuilder: (context, index) {
                                final poll = _polls[index];
                                return Padding(
                                  padding: const EdgeInsets.only(right: 12),
                                  child: SizedBox(
                                    width: MediaQuery.of(context).size.width *
                                        0.8, // 📱 Mobile: 80% screen width
                                    child: PollWidget(
                                      poll: poll,
                                      currentUserId: _userId,
                                      currentUsername: _username,
                                      worldColor: Colors.red, // MATERIE Red
                                      onVote: (pollId, optionIndex) async {
                                        await _api.voteOnPoll(
                                          pollId: pollId,
                                          userId: _userId,
                                          username: _username,
                                          optionIndex: optionIndex,
                                        );
                                        _loadPolls();
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ], // END else (search mode)
                      if (!_showSearch) // Hide input when searching
                        _buildMessageInput(),
                    ], // End Column children
                  ), // End Column
                ); // End GestureDetector
              }, // End Builder builder
            ), // End Builder

            // 📡 OFFLINE INDICATOR (NEW Phase 3)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: OfflineIndicator(),
            ),

            // ✨ Batch-1: Floating "X neue Nachrichten" Button
            Positioned(
              right: 16,
              bottom: 140,
              child: ChatNewMessagesFab(
                visible: !_isAtBottom && _newMessagesCount > 0,
                count: _newMessagesCount,
                onTap: _scrollToBottom,
                color: Colors.red,
              ),
            ),
          ],
        ), // End Stack
      ), // End SafeArea
    );
  }

  // 🛠️ TOOL-WIDGET FÜR DEN AKTUELLEN RAUM
  // switch (_selectedRoom) {
  // case 'politik':
  // return DebattenKarte(roomId: 'politik');
  // case 'geschichte':
  // return ZeitleisteTool(roomId: 'geschichte');
  // case 'ufos':
  // return SichtungsKarteTool(roomId: 'ufos');
  // case 'verschwoerungen':
  // return RechercheTool(roomId: 'verschwoerungen');
  // case 'wissenschaft':
  // return ExperimentTool(roomId: 'wissenschaft');
  // default:
  // return null;
  // }
  // }

  // 🏷️ TOOL-NAME
  // switch (_selectedRoom) {
  // case 'politik':
  // return '🎯 DEBATTENKARTE';
  // case 'geschichte':
  // return '📅 ZEITLEISTE';
  // case 'ufos':
  // return '🗺️ SICHTUNGS-KARTE';
  // case 'verschwoerungen':
  // return '🔍 RECHERCHE-BOARD';
  // case 'wissenschaft':
  // return '🧪 EXPERIMENT-LOG';
  // default:
  // return 'WERKZEUG';
  // }
  // }

  // 🎨 TOOL-ICON
  // switch (_selectedRoom) {
  // case 'politik':
  // return Icons.forum;
  // case 'geschichte':
  // return Icons.timeline;
  // case 'ufos':
  // return Icons.map;
  // case 'verschwoerungen':
  // return Icons.account_tree;
  // case 'wissenschaft':
  // return Icons.science;
  // default:
  // return Icons.build;
  // }
  // }

  // 🌈 TOOL-COLOR
  // switch (_selectedRoom) {
  // case 'politik':
  // return Colors.blue;
  // case 'geschichte':
  // return Colors.amber;
  // case 'ufos':
  // return Colors.green;
  // case 'verschwoerungen':
  // return Colors.purple;
  // case 'wissenschaft':
  // return Colors.cyan;
  // default:
  // return Colors.grey;
  // }
  // }

  // ✨ UPGRADED ROOM SELECTOR — Glassmorphism Chips mit Glow (Materie-Blau)
  Widget _buildRoomSelector() {
    return AnimatedBuilder(
      animation: _headerAuraCtrl,
      builder: (_, __) => Container(
        height: 46,
        decoration: BoxDecoration(
          color: const Color(0xFF060A14),
          border: Border(
            bottom: BorderSide(
              color: const Color(0xFF2979FF).withValues(alpha: 0.15),
            ),
          ),
        ),
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          children: _materieRooms.entries.map((entry) {
            final isSelected = _selectedRoom == entry.key;
            final roomData = entry.value;
            final chipFullRoomId = 'materie-${entry.key}';
            final roomColor =
                (roomData['color'] as Color?) ?? const Color(0xFF2979FF);

            return GestureDetector(
              onLongPress: () => _showRoomPreview(entry.key, entry.value),
              onTap: () async {
                if (entry.key != _selectedRoom) {
                  ChatDraftService.instance
                      .set(_fullRoomId, _messageController.text);
                  if (mounted) {
                    RecentRoomsService.instance.touch('materie', entry.key);
                    setState(() {
                      _selectedRoom = entry.key;
                      _messages.clear();
                      _isLoading = true;
                      _hasMoreOlder = true;
                      _newMessagesCount = 0;
                      _isAtBottom = true;
                    });
                  }
                  _messageController.text =
                      ChatDraftService.instance.get(_fullRoomId);
                  UnreadTrackerService.instance.markSeen(_fullRoomId);
                  // Voice-switchRoom entfällt — LiveKit hat eigenen Lifecycle.
                  await _refreshPresence();
                  await ReadReceiptService.instance.watchRoom(_fullRoomId);
                  await _markRoomRead();
                  _subscribeToRoom(_fullRoomId);
                  await _loadMessages();
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: WBBoxDecoration(
                  world: WBWorld.materie,
                  gradient: isSelected
                      ? LinearGradient(colors: [
                          roomColor.withValues(alpha: 0.3),
                          roomColor.withValues(alpha: 0.15),
                        ])
                      : null,
                  color: isSelected ? null : const Color(0xFF0A1020),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? roomColor.withValues(
                            alpha: 0.7 + _headerAuraCtrl.value * 0.3)
                        : const Color(0xFF1A2A3A).withValues(alpha: 0.5),
                    width: isSelected ? 1.5 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: roomColor.withValues(
                                alpha: 0.2 + _headerAuraCtrl.value * 0.15),
                            blurRadius: 10,
                          )
                        ]
                      : null,
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        WBEmojiIcon(roomData['icon'] ?? '💬',
                            size: isSelected ? 16 : 14),
                        const SizedBox(width: 5),
                        Text(
                          (roomData['name'] as String)
                              .replaceAll(RegExp(r'^\S+\s'), '')
                              .split('&')
                              .first
                              .trim(),
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey[400],
                            fontSize: 12,
                            fontWeight:
                                isSelected ? FontWeight.bold : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    Positioned(
                      top: -6,
                      right: -6,
                      child: ChatUnreadBadge(roomId: chipFullRoomId),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildMessageList() {
    // 🎨 ERROR STATE (NEW)
    if (_errorMessage != null && _messages.isEmpty) {
      return ErrorDisplayWidget(
        error: _errorMessage!,
        onRetry: _loadMessages,
      );
    }

    // 🎨 LOADING STATE (NEW)
    if (_isLoading && _messages.isEmpty) {
      return const LoadingStateWidget(
        message: 'Lade Nachrichten...',
      );
    }

    // 🎨 EMPTY STATE (NEW)
    if (_messages.isEmpty) {
      return EmptyChatOrb(
        world: 'materie',
        roomName:
            _materieRooms[_selectedRoom]?['name'] as String? ?? 'diesem Raum',
      );
    }

    return AnimatedBuilder(
      animation: UserBlockService.instance,
      builder: (_, __) {
        final visible = UserBlockService.instance
            .filterMessages(_messages)
            .toList(growable: false);
        // Feature #10/#11: pre-compute flat items with grouping + separators
        final chatItems = <Map<String, dynamic>>[];
        final lastSeen =
            UnreadTrackerService.instance.countForSync(_fullRoomId) > 0
                ? _unreadSeparatorTime
                : null;
        bool unreadSeparatorInserted = false;
        {
          DateTime? prevDate;
          String? prevSender;
          DateTime? prevTs;
          for (final msg in visible) {
            final ts =
                _parseMessageTimestamp(msg['timestamp'] ?? msg['created_at']);
            final msgDay =
                ts != null ? DateTime(ts.year, ts.month, ts.day) : null;
            if (msgDay != null && msgDay != prevDate) {
              chatItems.add({'type': 'separator', 'date': ts});
              prevDate = msgDay;
              prevSender = null;
              prevTs = null;
            }
            // Ungelesen-Trennlinie einfügen vor der ersten ungelesenen Nachricht
            if (!unreadSeparatorInserted &&
                lastSeen != null &&
                ts != null &&
                ts.isAfter(lastSeen)) {
              final isOwnMsg = (msg['username']?.toString() == _username) ||
                  (msg['user_id']?.toString() == _userId);
              if (!isOwnMsg) {
                chatItems.add({'type': 'unread_separator'});
                unreadSeparatorInserted = true;
              }
            }
            final isGrouped = prevSender != null &&
                prevSender == msg['username']?.toString() &&
                ts != null &&
                prevTs != null &&
                ts.difference(prevTs).inSeconds.abs() <= 120;
            chatItems.add({
              'type': 'message',
              'msg': Map<String, dynamic>.from(msg)..['_isGrouped'] = isGrouped
            });
            prevSender = msg['username']?.toString();
            prevTs = ts;
          }
        }
        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          reverse: false,
          itemCount: chatItems.length + (_loadingOlder ? 1 : 0),
          cacheExtent: 500,
          addAutomaticKeepAlives: false,
          addRepaintBoundaries: true,
          itemBuilder: (context, index) {
            if (_loadingOlder && index == 0) {
              return const Padding(
                padding: EdgeInsets.all(12),
                child: Center(
                  child: SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.red,
                    ),
                  ),
                ),
              );
            }
            final item = chatItems[index - (_loadingOlder ? 1 : 0)];
            if (item['type'] == 'separator') {
              return _buildDateSeparator(
                  item['date'] as DateTime, const Color(0xFFE53935));
            }
            if (item['type'] == 'unread_separator') {
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Row(children: [
                  const Expanded(
                      child: Divider(color: Color(0xFFE53935), thickness: 0.5)),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: WBBoxDecoration(
                      world: WBWorld.materie,
                      color: const Color(0xFFE53935).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: const Color(0xFFE53935), width: 0.5),
                    ),
                    child: const Text('Neue Nachrichten',
                        style: TextStyle(
                            color: Color(0xFFE53935),
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                      child: Divider(color: Color(0xFFE53935), thickness: 0.5)),
                ]),
              );
            }
            final message = item['msg'] as Map<String, dynamic>;
            return RepaintBoundary(
              key: ValueKey(message['message_id'] ?? message['id']),
              child: _buildSwipeableMessage(message),
            );
          },
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════
  // EDIT/DELETE FUNCTIONS
  // ═══════════════════════════════════════════════════════════

  // OLD VERSION - REPLACED BY PHASE 2
  /*
  void _showMessageOptions(BuildContext context, Map<String, dynamic> message) {
    // 🔧 ROBUSTER USERID-CHECK: Support mehrere Formate
    final messageUserId = message['userId'] ?? message['user_id'] ?? '';
    final isOwnMessage = messageUserId == _userId || 
                         messageUserId.toLowerCase() == _userId.toLowerCase() ||
                         messageUserId == 'user_${_username.toLowerCase()}' ||
                         message['username'] == _username; // Fallback: username-check
    
    if (kDebugMode) {
      debugPrint('🔍 Message Options Check:');
      debugPrint('   messageUserId: $messageUserId');
      debugPrint('   current _userId: $_userId');
      debugPrint('   current _username: $_username');
      debugPrint('   isOwnMessage: $isOwnMessage');
    }
    
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              child: const Text(
                'Nachricht-Optionen',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Divider(color: Colors.grey),
            // Edit (nur eigene Nachrichten)
            if (isOwnMessage)
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text('Bearbeiten', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(ctx);
                  _editMessage(message);
                },
              ),
            // Delete (nur eigene Nachrichten)
            if (isOwnMessage)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Löschen', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(ctx);
                  _deleteMessage(message);
                },
              ),
            // Reply (alle Nachrichten)
            ListTile(
              leading: const Icon(Icons.reply, color: Colors.green),
              title: const Text('Antworten', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(ctx);
                _replyToMessage(message);
              },
            ),
            // Cancel
            ListTile(
              leading: const Icon(Icons.close, color: Colors.grey),
              title: const Text('Abbrechen', style: TextStyle(color: Colors.grey)),
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  */ // END OLD VERSION

  // 🎨 AVATAR PICKER - Wie in ENERGIE
  Future<void> _showAvatarPicker() async {
    final avatars = [
      '👤',
      '🤓',
      '🧙',
      '🔮',
      '📚',
      '🎭',
      '🎨',
      '⚡',
      '🔥',
      '💀',
      '👁️',
      '🌙',
      '⭐',
      '💎',
      '🗿'
    ];

    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '🎭 Wähle deinen Avatar',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              GridView.builder(
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                ),
                itemCount: avatars.length,
                itemBuilder: (context, index) {
                  final avatar = avatars[index];
                  return GestureDetector(
                    onTap: () => Navigator.pop(context, avatar),
                    child: Container(
                      decoration: WBBoxDecoration(
                        world: WBWorld.materie,
                        gradient: const LinearGradient(
                          colors: [Colors.red, Color(0xFFE53935)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _avatar == avatar
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.3),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          avatar,
                          style: const TextStyle(fontSize: 32),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Abbrechen',
                    style: TextStyle(color: Colors.white70)),
              ),
            ],
          ),
        );
      },
    );

    if (selected != null) {
      if (mounted) {
        setState(() {
          _avatar = selected;
          _avatarEmoji = selected; // Update auch avatarEmoji
        });
      }

      // 💾 Speichere in Profil
      final storage = StorageService();
      final profile = storage.getMaterieProfile();
      if (profile != null) {
        final updated = MaterieProfile(
          username: profile.username,
          name: profile.name,
          bio: profile.bio,
          avatarEmoji: selected, // ✅ Avatar-Emoji speichern
          avatarUrl: profile.avatarUrl, // Behalte URL
          userId: profile.userId, // 🔥 FIX: Behalte userId
          role: profile.role, // 🔥 FIX: Behalte role
        );

        // 🔥 FIX: Backend-Sync durchführen um role zu bewahren
        final syncService = ProfileSyncService();
        final syncedProfile =
            await syncService.saveMaterieProfileAndGetUpdated(updated);

        if (syncedProfile != null) {
          await storage.saveMaterieProfile(syncedProfile);
          if (kDebugMode) {
            debugPrint('✅ Avatar-Emoji gespeichert mit Backend-Sync');
            debugPrint('   Role: ${syncedProfile.role}');
          }
        } else {
          // Fallback: Lokales Profil speichern
          await storage.saveMaterieProfile(updated);
        }
      }
    }
  }

  // if (timestamp == null) return '';
  //     // final dt = DateTime.fromMillisecondsSinceEpoch(timestamp as int);
  // final now = DateTime.now();
  // final diff = now.difference(dt);
  //     // if (diff.inMinutes < 1) return 'Gerade eben';
  // if (diff.inHours < 1) return '${diff.inMinutes}m';
  // if (diff.inDays < 1) return '${diff.inHours}h';
  // return '${dt.day}.${dt.month}. ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  // }

  // ═══════════════════════════════════════════════════════════
  // 🆕 NEUE FEATURES - WEBRTC, TYPING, REACTIONS, SWIPE
  // ═══════════════════════════════════════════════════════════

  // ⌨️ TYPING INDICATORS
  // Feature #12: improved typing indicator with avatars + bouncing dots
  Widget _buildTypingIndicators() {
    if (_typingUsers.isEmpty) return const SizedBox.shrink();
    final users = _typingUsers.take(3).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Avatar stack
          SizedBox(
            width: 28.0 + (users.length - 1) * 14.0,
            height: 28,
            child: Stack(
              children: [
                for (int i = 0; i < users.length; i++)
                  Positioned(
                    left: i * 14.0,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.red.withValues(alpha: 0.2),
                      child: Text(
                        users[i].isNotEmpty ? users[i][0].toUpperCase() : '?',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const BouncingDotsBubble(color: Colors.redAccent),
              const SizedBox(height: 3),
              Text(
                users.length == 1
                    ? '${users[0]} tippt...'
                    : users.length == 2
                        ? '${users[0]} & ${users[1]} tippen...'
                        : '${_typingUsers.length} Personen tippen...',
                style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 11,
                    fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 😀 EMOJI REACTIONS
  void _showReactionPicker(Map<String, dynamic> msg) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => ReactionPickerSheet(
        onSelectEmoji: (emoji) => _addReaction(msg, emoji),
      ),
    );
  }

  void _addReaction(Map<String, dynamic> msg, String emoji) {
    if (mounted) {
      setState(() {
        // Initialize reactions map if not exists
        if (msg['reactions'] == null) {
          msg['reactions'] = <String, dynamic>{};
        }

        final reactions = msg['reactions'] as Map<String, dynamic>;

        // Initialize emoji list if not exists
        if (reactions[emoji] == null) {
          reactions[emoji] = <String>[];
        }

        final userList = reactions[emoji] as List<dynamic>;

        // Toggle reaction
        if (userList.contains(_username)) {
          userList.remove(_username);
          if (userList.isEmpty) {
            reactions.remove(emoji);
          }
          // ✅ Sync to API (remove)
          final msgId = msg['id']?.toString() ?? '';
          if (msgId.isNotEmpty) _syncReactionToApi(msgId, emoji, false);
        } else {
          userList.add(_username);
          // ✅ Sync to API (add)
          final msgId = msg['id']?.toString() ?? '';
          if (msgId.isNotEmpty) _syncReactionToApi(msgId, emoji, true);
        }
      });
    }
  }

  // ✏️ MESSAGE EDIT
  void _startEditingMessage(Map<String, dynamic> msg) {
    final messageId =
        msg['id']?.toString() ?? msg['timestamp']?.toString() ?? '';
    if (mounted) {
      setState(() {
        _editingMessageId = messageId;
      });
    }
  }

  void _saveEditedMessage(Map<String, dynamic> msg, String newContent) {
    if (mounted) {
      setState(() {
        msg['message'] = newContent;
        msg['edited'] = true;
        msg['editedAt'] = DateTime.now().toIso8601String();
        _editingMessageId = null;
      });
    }

    if (kDebugMode) {
      debugPrint('✏️ Materie: Message edited');
    }
  }

  void _jumpToMessage(Map<String, dynamic> msg) {
    final index = _messages.indexOf(msg);
    if (index == -1) return;

    final scrollPosition = index * 80.0;
    _scrollController.animateTo(
      scrollPosition,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  // 🛠️ MESSAGE OPTIONS
  Future<void> _showMessageOptions(
      BuildContext context, Map<String, dynamic> msg) async {
    final isOwnMessage = msg['username'] == _username;

    // ✅ SECURE: Check admin status from Backend Role (EXACT Dashboard Match!)
    final storage = StorageService();
    final profile = storage.getMaterieProfile();
    final backendRole = profile?.role; // 'root_admin', 'admin', or 'user'

    // v103: Migration weg von AdminPermissions zu AppRoles (Single
    // Source of Truth in lib/core/constants/roles.dart).
    final isAdmin = AppRoles.canViewModTools(backendRole);
    final adminBadge = AppRoles.getBadgeEmoji(backendRole);
    final canDeleteAny = AppRoles.canDeleteMessages(backendRole);
    final canBan = AppRoles.canBanUsers(backendRole);

    await showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF050310),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            if (isOwnMessage) ...[
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.red),
                title: const Text('Bearbeiten',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _startEditingMessage(msg);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Löschen',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _deleteMessage(msg);
                },
              ),
            ],
            ListTile(
              leading: const Icon(Icons.reply, color: Colors.red),
              title: const Text('Antworten',
                  style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _replyToMessage(msg);
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_reaction, color: Colors.red),
              title:
                  const Text('Reaktion', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _showReactionPicker(msg);
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy, color: Colors.white70),
              title:
                  const Text('Kopieren', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                final text =
                    (msg['message'] ?? msg['content'] ?? '').toString();
                Clipboard.setData(ClipboardData(text: text));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Nachricht kopiert'),
                      duration: Duration(seconds: 2)),
                );
              },
            ),

            // 🔧 ADMIN MODERATION OPTIONS (Secure check via AdminPermissions)
            if (isAdmin) ...[
              const Divider(color: Colors.orange),

              // ADMIN: Delete any message (if has permission)
              if (canDeleteAny && !isOwnMessage)
                ListTile(
                  leading: const Icon(Icons.delete_forever, color: Colors.red),
                  title: Text('Nachricht löschen $adminBadge',
                      style: const TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    _deleteMessage(msg, isAdmin: true);
                  },
                ),

              // ADMIN: Flag Content
              if (!isOwnMessage)
                ListTile(
                  leading: const Icon(Icons.flag, color: Colors.orange),
                  title: const Text('Inhalt melden',
                      style: TextStyle(color: Colors.orange)),
                  onTap: () {
                    Navigator.pop(context);
                    _showFlagDialog(msg);
                  },
                ),

              // ADMIN: Ban/Mute User
              if (canBan && !isOwnMessage)
                ListTile(
                  leading: const Icon(Icons.volume_off, color: Colors.orange),
                  title: Text('User sperren $adminBadge',
                      style: const TextStyle(color: Colors.orange)),
                  onTap: () {
                    Navigator.pop(context);
                    _showMuteDialog(msg, canBan);
                  },
                ),

              // ADMIN: Pin/Unpin Message (E2)
              ListTile(
                leading: const Icon(Icons.push_pin_rounded,
                    color: Color(0xFF2979FF)),
                title: Text('Nachricht anpinnen $adminBadge',
                    style: const TextStyle(color: Color(0xFF2979FF))),
                onTap: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  Navigator.pop(context);
                  final messageId = msg['id']?.toString() ?? '';
                  if (messageId.isEmpty) return;
                  final ok = await PinnedMessageService.instance.pin(
                    roomId: _fullRoomId,
                    messageId: messageId,
                    pinnedBy: _username.isNotEmpty ? _username : 'admin',
                    pinnedByRole: backendRole,
                    preview:
                        (msg['message'] ?? msg['content'] ?? '').toString(),
                  );
                  if (!mounted) return;
                  messenger.showSnackBar(SnackBar(
                    content: Text(ok ? '📌 Angepinnt' : '❌ Pin fehlgeschlagen'),
                    backgroundColor:
                        ok ? Colors.blue.shade700 : Colors.red.shade700,
                    duration: const Duration(seconds: 2),
                  ));
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMessageWithReactions(Map<String, dynamic> msg) {
    final messageId =
        msg['id']?.toString() ?? msg['timestamp']?.toString() ?? '';
    final isEditing = _editingMessageId == messageId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isEditing)
          Padding(
            padding: const EdgeInsets.only(left: 60, right: 16, bottom: 8),
            child: MessageEditWidget(
              message: msg,
              onSave: (newContent) => _saveEditedMessage(msg, newContent),
              onCancel: _cancelEditingMessage,
            ),
          )
        else
          GestureDetector(
            onLongPress: () => _showMessageOptions(context, msg),
            onDoubleTap: () => _addReaction(msg, '❤️'),
            child: _buildEnhancedMessageBubble(msg),
          ),

        if (!isEditing)
          Padding(
            padding: const EdgeInsets.only(left: 60, top: 4),
            child: MessageReactionsWidget(
              message: msg,
              onReact: (emoji) => _addReaction(msg, emoji),
              currentUsername: _username,
            ),
          ),
        // ✨ Batch-3.1: Link-Preview-Karte unter Nachrichten mit URL.
        if (!isEditing) _buildLinkPreviewRow(msg),
        // ✨ Batch-2.3: „Gelesen von N" Haken nur für eigene Nachrichten.
        if (!isEditing) _buildReadReceiptRow(msg),
      ],
    );
  }

  Widget _buildLinkPreviewRow(Map<String, dynamic> msg) {
    final text = (msg['message'] ?? msg['content'] ?? '').toString();
    if (text.isEmpty) return const SizedBox.shrink();
    final url = LinkPreviewService.firstUrl(text);
    if (url == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(left: 60, right: 16, top: 4),
      child: ChatLinkPreviewCard(
        url: url,
        accent: const Color(0xFFE53935),
      ),
    );
  }

  Widget _buildReadReceiptRow(Map<String, dynamic> msg) {
    final msgUserId =
        msg['userId']?.toString() ?? msg['user_id']?.toString() ?? '';
    final isOwn = (msgUserId.isNotEmpty && msgUserId == _userId) ||
        (msg['username']?.toString() == _username && _username.isNotEmpty);
    if (!isOwn) return const SizedBox.shrink();
    final ts = DateTime.tryParse(
          (msg['created_at'] ?? msg['timestamp'] ?? '').toString(),
        ) ??
        DateTime.now().toUtc();
    return Padding(
      padding: const EdgeInsets.only(right: 16, top: 2),
      child: Align(
        alignment: Alignment.centerRight,
        child: ChatReadReceiptIndicator(
          messageCreatedAt: ts.toUtc(),
          ownUserId: _userId,
        ),
      ),
    );
  }

  // 💬 SWIPE TO REPLY
  void _replyToMessage(Map<String, dynamic> msg) {
    if (mounted) {
      setState(() {
        _replyingTo = msg;
      });
    }
    _inputFocusNode.requestFocus();
  }

  /// 🆕 SHOW MESSAGE ACTIONS (Long-Press on own messages)
  void _showMessageActions(Map<String, dynamic> msg) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.blue),
              title: const Text('Bearbeiten',
                  style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _editMessage(msg);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title:
                  const Text('Löschen', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _deleteMessage(msg);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  /// 🆕 EDIT MESSAGE
  Future<void> _editMessage(Map<String, dynamic> msg) async {
    final controller =
        TextEditingController(text: msg['message']?.toString() ?? '');
    final newText = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('Nachricht bearbeiten',
            style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          maxLines: 3,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Nachricht eingeben...',
            hintStyle: TextStyle(color: Colors.grey[600]),
            border: const OutlineInputBorder(),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.red, width: 2),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('Abbrechen', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Speichern'),
          ),
        ],
      ),
    );

    if (newText != null &&
        newText.trim().isNotEmpty &&
        newText != msg['message']) {
      final trimmed = newText.trim();
      final msgId = msg['message_id'] ?? msg['id'] ?? '';

      // ✅ OPTIMISTIC UPDATE: Sofort lokal aktualisieren
      if (mounted) {
        setState(() {
          final idx = _messages
              .indexWhere((m) => (m['message_id'] ?? m['id']) == msgId);
          if (idx != -1) {
            _messages[idx] = {
              ..._messages[idx],
              'message': trimmed,
              'content': trimmed,
              'edited_at': DateTime.now().toIso8601String(),
            };
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Nachricht bearbeitet'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }

      try {
        await _api.editChatMessage(
          roomId: _fullRoomId,
          messageId: msgId,
          userId: _userId,
          username: _username,
          newMessage: trimmed,
          realm: 'materie',
        );
      } catch (e) {
        if (kDebugMode) debugPrint('❌ Edit fehlgeschlagen: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ Bearbeitung konnte nicht gespeichert werden'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 4),
            ),
          );
        }
      }
    }
  }

  /// 🆕 DELETE MESSAGE
  Future<void> _deleteMessage(Map<String, dynamic> msg,
      {bool isAdmin = false}) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('Nachricht löschen?',
            style: TextStyle(color: Colors.white)),
        content: const Text(
          'Diese Aktion kann nicht rückgängig gemacht werden.',
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child:
                const Text('Abbrechen', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final msgId = msg['message_id'] ?? msg['id'] ?? '';
      final isPending = msg['is_pending'] == true;

      // Backup für Rollback
      final backupMsg = Map<String, dynamic>.from(msg);
      final backupIndex =
          _messages.indexWhere((m) => (m['message_id'] ?? m['id']) == msgId);

      // Optimistic: sofort lokal entfernen
      if (mounted) {
        setState(() {
          _messages.removeWhere((m) => (m['message_id'] ?? m['id']) == msgId);
        });
      }

      // Pending-Nachrichten (noch nicht synced) aus Offline-Queue entfernen
      // statt Worker-Delete aufzurufen — der Worker hat sie noch nicht.
      if (isPending) {
        try {
          await OfflineSyncService().removePendingMessage(msgId.toString());
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✅ Ausstehende Nachricht verworfen'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
          }
        } catch (e) {
          if (kDebugMode)
            debugPrint('materie_live_chat_screen: silent catch -> $e');
        }
        return;
      }

      try {
        await _api.deleteChatMessage(
          roomId: _fullRoomId,
          messageId: msgId,
          userId: _userId,
          username: _username,
          realm: 'materie',
          isAdmin: isAdmin,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Nachricht gelöscht'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        // Rollback: Nachricht wiederherstellen
        if (mounted) {
          setState(() {
            if (backupIndex >= 0 && backupIndex <= _messages.length) {
              _messages.insert(backupIndex, backupMsg);
            } else {
              _messages.add(backupMsg);
            }
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content:
                  Text('❌ Löschen fehlgeschlagen. Bitte erneut versuchen.'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
    }
  }

  // Feature #16: message scheduler — long-press send button
  void _showScheduleMessageDialog() {
    HapticFeedback.mediumImpact();
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    final delays = [
      const Duration(minutes: 5),
      const Duration(minutes: 15),
      const Duration(minutes: 30),
      const Duration(hours: 1),
      const Duration(hours: 2),
    ];
    final labels = ['5 Min', '15 Min', '30 Min', '1 Std', '2 Std'];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0A1020),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Nachricht planen',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('"${text.length > 50 ? '${text.substring(0, 47)}…' : text}"',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(
                    delays.length,
                    (i) => GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                            setState(() {
                              _scheduledMessages
                                  .add((DateTime.now().add(delays[i]), text));
                              _messageController.clear();
                            });
                            final t = Timer(delays[i], () {
                              if (mounted) {
                                _messageController.text = text;
                                _sendMessage();
                              }
                            });
                            _scheduledTimers.add(t);
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text('✅ Geplant für ${labels[i]}'),
                              backgroundColor: Colors.red,
                              duration: const Duration(seconds: 2),
                            ));
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: WBBoxDecoration(
                              world: WBWorld.materie,
                              color: const Color(0xFFE53935)
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: const Color(0xFFE53935)
                                      .withValues(alpha: 0.4)),
                            ),
                            child: Text(labels[i],
                                style: const TextStyle(
                                    color: Color(0xFFE53935),
                                    fontWeight: FontWeight.w600)),
                          ),
                        )),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Feature #22: room info preview on long-press room chip
  void _showRoomPreview(String roomId, Map roomData) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0A1020),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              WBEmojiIcon(roomData['icon'] ?? '💬', size: 48),
              const SizedBox(height: 10),
              Text(
                roomData['name'] ?? roomId,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              if (roomData['description'] != null) ...[
                const SizedBox(height: 8),
                Text(
                  roomData['description'].toString(),
                  style: TextStyle(color: Colors.grey[400], fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 20),
              if (roomId != _selectedRoom)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE53935),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      _switchToRoom(roomId);
                    },
                    child: const Text('Zu diesem Raum wechseln'),
                  ),
                )
              else
                Text('Du bist bereits in diesem Raum',
                    style: TextStyle(color: Colors.grey[500])),
            ],
          ),
        ),
      ),
    );
  }

  // Feature #17: smart reply suggestions based on last received message
  static List<String> _generateSmartReplies(String msg) {
    final lower = msg.toLowerCase();
    if (msg.trim().endsWith('?')) {
      return ['Ja', 'Nein', 'Vielleicht', 'Weiß nicht'];
    }
    if (lower.contains('danke') || lower.contains('thanks')) {
      return ['Gerne!', 'Kein Problem', '👍', '😊'];
    }
    if (lower.contains('hallo') ||
        lower.contains('hey') ||
        lower.contains('hi')) {
      return ['Hey! 👋', 'Wie geht\'s?', '😊', 'Hi!'];
    }
    if (lower.contains('interessant') ||
        lower.contains('spannend') ||
        lower.contains('krass')) {
      return ['Wirklich? 😮', 'Mehr davon!', 'Quelle?', '🔥'];
    }
    if (lower.contains('ok') ||
        lower.contains('alles klar') ||
        lower.contains('verstanden')) {
      return ['👍', 'Super', '✅', 'Danke'];
    }
    return ['Ok', 'Verstanden', '👍', '❤️'];
  }

  Widget _buildSwipeableMessage(Map<String, dynamic> msg) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 300),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Dismissible(
        key: Key(msg['id']?.toString() ??
            msg['timestamp']?.toString() ??
            '${DateTime.now().millisecondsSinceEpoch}'),
        direction: DismissDirection.endToStart,
        confirmDismiss: (direction) async {
          _replyToMessage(msg);
          return false;
        },
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          color: Colors.transparent,
          child: const Icon(
            Icons.reply,
            color: Colors.grey,
            size: 28,
          ),
        ),
        child: _buildMessageWithReactions(msg),
      ),
    );
  }

  // 🆕 ENHANCED MESSAGE BUBBLE (Modern Design)
  Widget _buildEnhancedMessageBubble(Map<String, dynamic> msg) {
    // ✅ isOwn: vergleiche userId (camelCase) und user_id (snake_case) + username als Fallback
    final msgUserId =
        msg['userId']?.toString() ?? msg['user_id']?.toString() ?? '';
    final isOwn = (msgUserId.isNotEmpty && msgUserId == _userId) ||
        (msg['username']?.toString() == _username && _username.isNotEmpty);
    // Feature #10: iMessage-style grouping
    final isGrouped = msg['_isGrouped'] == true;

    return Padding(
      padding: EdgeInsets.only(
        left: isOwn ? 60 : 12,
        right: isOwn ? 12 : 60,
        bottom: isGrouped ? 2 : 8,
        top: isGrouped ? 0 : 2,
      ),
      child: Row(
        mainAxisAlignment:
            isOwn ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Avatar placeholder keeps alignment; hidden when grouped
          if (!isOwn) ...[
            if (!isGrouped)
              GestureDetector(
                onTap: () => UserQuickProfileSheet.show(
                  context,
                  username: msg['username']?.toString() ?? '',
                  displayName: msg['display_name']?.toString() ??
                      msg['displayName']?.toString(),
                  avatarUrl: msg['avatar_url']?.toString() ??
                      msg['avatarUrl']?.toString(),
                  accent: const Color(0xFF2979FF),
                  onMention: (u) {
                    final cur = _messageController.text;
                    final sep = cur.isEmpty || cur.endsWith(' ') ? '' : ' ';
                    _messageController.text = '$cur$sep@$u ';
                    _messageController.selection = TextSelection.fromPosition(
                      TextPosition(offset: _messageController.text.length),
                    );
                  },
                ),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.red.withValues(alpha: 0.2),
                  child: Text(
                    msg['avatarEmoji']?.toString() ??
                        msg['avatar_emoji']?.toString() ??
                        '👤',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              )
            else
              const SizedBox(width: 36),
            const SizedBox(width: 8),
          ],

          // Bubble mit Tail
          Flexible(
            child: InkWell(
              onLongPress: () => _showMessageOptions(context, msg),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: WBBoxDecoration(
                  world: WBWorld.materie,
                  gradient: isOwn
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFEF4444), Color(0xFFB91C1C)],
                        )
                      : null,
                  color: isOwn ? null : const Color(0xCC1A1A24),
                  border: isOwn
                      ? null
                      : Border.all(color: Colors.white.withValues(alpha: 0.07)),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(isGrouped && !isOwn ? 4 : 16),
                    topRight: Radius.circular(isGrouped && isOwn ? 4 : 16),
                    bottomLeft: isOwn
                        ? const Radius.circular(16)
                        : const Radius.circular(4),
                    bottomRight: isOwn
                        ? const Radius.circular(4)
                        : const Radius.circular(16),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.32),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                    if (isOwn)
                      BoxShadow(
                        color: const Color(0xFFEF4444).withValues(alpha: 0.30),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Username (nur bei anderen, nicht wenn gruppiert)
                    if (!isOwn && !isGrouped)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          msg['username']?.toString() ?? 'Unbekannt',
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                    // Feature #14: Reply chain visualization
                    if ((msg['reply_to_id']?.toString().isNotEmpty ?? false))
                      _buildInlineReplyQuote(
                        senderName: msg['reply_to_sender_name']?.toString(),
                        content: msg['reply_to_content']?.toString(),
                        color: const Color(0xFFE53935),
                      ),

                    // 🎤 VOICE MESSAGE or 📷 IMAGE or 💬 TEXT
                    // FIX: sowohl camelCase (lokal optimistisch) als auch
                    // snake_case (Realtime) berücksichtigen — vorher 100%
                    // Mismatch bei Realtime → leerer/grauer Container.
                    if (() {
                      final t =
                          (msg['mediaType'] ?? msg['message_type'])?.toString();
                      final url =
                          (msg['mediaUrl'] ?? msg['media_url'])?.toString();
                      return t == 'voice' && url != null && url.isNotEmpty;
                    }())
                      // 🎵 VOICE MESSAGE PLAYER
                      ChatVoicePlayer(
                        audioUrl: (msg['mediaUrl'] ?? msg['media_url'] ?? '')
                            .toString(),
                        duration: Duration(
                            seconds: int.tryParse(msg['message']
                                        ?.toString()
                                        .replaceAll('🎤 Sprachnachricht (', '')
                                        .replaceAll('s)', '')
                                        .replaceAll(')', '') ??
                                    '0') ??
                                0),
                        accentColor: const Color(0xFF2196F3),
                      )
                    else if (() {
                      final t =
                          (msg['mediaType'] ?? msg['message_type'])?.toString();
                      final url =
                          (msg['mediaUrl'] ?? msg['media_url'])?.toString();
                      return t == 'image' && url != null && url.isNotEmpty;
                    }())
                      // Feature #15: Tappable image with hero → fullscreen viewer
                      Builder(builder: (_) {
                        final url =
                            (msg['mediaUrl'] ?? msg['media_url']).toString();
                        return GestureDetector(
                          onTap: () => ChatImageViewer.open(
                            context,
                            imageUrl: url,
                            heroTag:
                                'chat-img-${msg['id'] ?? msg['timestamp']}',
                            accentColor: const Color(0xFFE53935),
                          ),
                          child: Hero(
                            tag: 'chat-img-${msg['id'] ?? msg['timestamp']}',
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: url,
                                width: 200,
                                height: 200,
                                fit: BoxFit.cover,
                                errorWidget: (context, _, __) => Container(
                                  width: 200,
                                  height: 150,
                                  color: Colors.grey[700],
                                  child:
                                      const Icon(Icons.broken_image, size: 48),
                                ),
                              ),
                            ),
                          ),
                        );
                      })
                    else
                      // Regular Text Message (Markdown-Light + klickbare Links)
                      ChatMarkdownText(
                        msg['message']?.toString() ?? '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          height: 1.35,
                        ),
                      ),

                    const SizedBox(height: 4),

                    // Timestamp & Status
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _formatTime(msg['timestamp'] ?? msg['created_at']),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 11,
                          ),
                        ),
                        if (isOwn) ...[
                          const SizedBox(width: 4),
                          Builder(builder: (_) {
                            // Bundle 5.5: Optimistisch gequeuete Nachricht
                            // zeigt Clock — sonst Doppelhaken. Server schreibt
                            // read_by als Array; blau wenn jemand anderes
                            // gelesen hat.
                            if (msg['is_pending'] == true) {
                              return Icon(
                                Icons.access_time_rounded,
                                size: 14,
                                color: Colors.white.withValues(alpha: 0.6),
                              );
                            }
                            final readBy = msg['read_by'];
                            final readers = readBy is List
                                ? readBy
                                    .where((r) =>
                                        r != null && r.toString() != _userId)
                                    .length
                                : 0;
                            final isRead = readers > 0 || msg['read'] == true;
                            return Icon(
                              Icons.done_all,
                              size: 14,
                              color: isRead
                                  ? Colors.blue
                                  : Colors.white.withValues(alpha: 0.6),
                            );
                          }),
                        ],
                      ],
                    ),
                  ],
                ),
              ), // Container
            ), // InkWell
          ), // Flexible
        ],
      ),
    );
  }

  // Feature #11: parse message timestamp from any format
  static DateTime? _parseMessageTimestamp(dynamic raw) {
    if (raw == null) return null;
    if (raw is DateTime) return raw;
    if (raw is String && raw.isNotEmpty) return DateTime.tryParse(raw);
    if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
    return null;
  }

  String _formatTime(dynamic timestamp) {
    try {
      if (timestamp == null) return '';

      DateTime dt;
      if (timestamp is int) {
        dt = DateTime.fromMillisecondsSinceEpoch(timestamp);
      } else if (timestamp is String) {
        dt = DateTime.parse(timestamp);
      } else {
        return '';
      }

      final now = DateTime.now();
      final diff = now.difference(dt);

      if (diff.inMinutes < 1) return 'Jetzt';
      if (diff.inHours < 1) return '${diff.inMinutes}m';
      if (diff.inDays < 1) return '${diff.inHours}h';
      return '${dt.day}.${dt.month}. ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return '';
    }
  }

  // 🔧 ADMIN MODERATION METHODS

  /// 🚩 FLAG DIALOG: Report content for moderation
  void _showFlagDialog(Map<String, dynamic> msg) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title:
            const Text('Inhalt melden', style: TextStyle(color: Colors.orange)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nachricht: "${msg['message'] ?? ''}"',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Grund der Meldung (optional)',
                hintStyle: TextStyle(color: Colors.white38),
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Abbrechen',
                style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              try {
                final moderation = ModerationService();
                await moderation.flagContent(
                  world: 'materie',
                  contentType: 'comment',
                  contentId: msg['id']?.toString() ?? '',
                  reason: reasonController.text.trim(),
                  adminToken: _username,
                );

                if (mounted) {
                  _showSnackBar('✅ Inhalt wurde gemeldet', Colors.green);
                }
              } catch (e) {
                if (mounted) {
                  _showSnackBar(
                      '❌ Fehler beim Melden: ${wbErrorText(e)}', Colors.red);
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Melden'),
          ),
        ],
      ),
    );
  }

  /// 🗑️ ADMIN DELETE: Root admin can delete any message
  // ignore: unused_element
  Future<void> _adminDeleteMessage(Map<String, dynamic> msg) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('Nachricht löschen (Admin)',
            style: TextStyle(color: Colors.red)),
        content: Text(
          'Nachricht von ${msg['username']}: "${msg['message'] ?? ''}"',
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen',
                style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final messageId =
          msg['id']?.toString() ?? msg['message_id']?.toString() ?? '';

      // ✅ OPTIMISTIC UPDATE: Sofort lokal entfernen
      if (mounted) {
        setState(() {
          _messages.removeWhere((m) =>
              m['id']?.toString() == messageId ||
              m['message_id']?.toString() == messageId);
        });
        _showSnackBar('✅ Nachricht wurde gelöscht', Colors.green);
      }

      // Server-Update im Hintergrund
      if (messageId.isNotEmpty) {
        _api
            .deleteChatMessage(
          roomId: _fullRoomId,
          messageId: messageId,
          userId: _userId,
          username: _username,
          realm: 'materie',
          isAdmin: true,
        )
            .then((_) {
          if (kDebugMode) debugPrint('✅ Materie Admin-Delete gespeichert');
        }).catchError((e) {
          if (kDebugMode) {
            debugPrint('⚠️ Materie Admin-Delete server error: $e');
          }
        });
      }
    }
  }

  /// 🔇 MUTE DIALOG: Temporarily or permanently mute user
  void _showMuteDialog(Map<String, dynamic> msg, bool isRootAdmin) {
    final reasonController = TextEditingController();
    String muteType = '24h'; // Default: 24h

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: const Color(0xFF1A1A2E),
          title: const Text('User sperren',
              style: TextStyle(color: Colors.orange)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'User: ${msg['username']}',
                style: const TextStyle(
                    color: Colors.white70, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Mute Type Selector
              const Text('Sperrdauer:', style: TextStyle(color: Colors.white)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('24 Stunden',
                          style: TextStyle(color: Colors.white, fontSize: 14)),
                      value: '24h',
                      groupValue: muteType,
                      onChanged: (value) {
                        if (mounted && value != null) {
                          setState(() => muteType = value);
                        }
                      },
                      activeColor: Colors.orange,
                    ),
                  ),
                  if (isRootAdmin)
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Permanent',
                            style:
                                TextStyle(color: Colors.white, fontSize: 14)),
                        value: 'permanent',
                        groupValue: muteType,
                        onChanged: (value) {
                          if (mounted && value != null) {
                            setState(() => muteType = value);
                          }
                        },
                        activeColor: Colors.red,
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 16),
              TextField(
                controller: reasonController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Grund (optional)',
                  hintStyle: TextStyle(color: Colors.white38),
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Abbrechen',
                  style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);

                try {
                  final targetUserId =
                      'materie_${msg['username']}'; // Construct user_id
                  final moderation = ModerationService();

                  await moderation.muteUser(
                    world: 'materie',
                    userId: targetUserId,
                    username: msg['username'] ?? '',
                    muteType: muteType,
                    reason: reasonController.text.trim(),
                    adminToken: _username,
                  );

                  if (mounted) {
                    final durationText =
                        muteType == '24h' ? '24 Stunden' : 'permanent';
                    _showSnackBar(
                        '✅ User ${msg['username']} für $durationText gesperrt',
                        Colors.green);
                  }
                } catch (e) {
                  if (mounted) {
                    _showSnackBar(
                        '❌ Fehler beim Sperren: ${wbErrorText(e)}', Colors.red);
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    muteType == 'permanent' ? Colors.red : Colors.orange,
              ),
              child: const Text('Sperren'),
            ),
          ],
        ),
      ),
    );
  }
}
