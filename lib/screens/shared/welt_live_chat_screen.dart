import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint, kIsWeb;
import 'dart:async';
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
import '../../widgets/live/chat_intelligence_widgets.dart'
    show CatchupCard, TopicCloud, SmartReplyComputer;
import '../../widgets/live/live_card.dart';
import '../../widgets/live/pins_polls_header.dart';
import '../../widgets/chat/chat_tools.dart';
import '../../widgets/live/message_bar_v2.dart';
import '../../widgets/live/compact_icon_button.dart';
import '../../widgets/user_quick_profile_sheet.dart'; // 👤 Avatar-Quick-View
import 'package:image_picker/image_picker.dart'; // 📷 Image Picker
// 👤 PROFIL
import '../../services/storage_service.dart'; // StorageService for profile access
import '../../core/storage/unified_storage_service.dart'; // UnifiedStorageService sync
import '../../config/wb_design.dart';
import '../../models/energie_profile.dart';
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
import 'profile_editor_screen.dart'; // ✅ Profile Editor
import '../../services/moderation_service.dart'; // 🔧 ADMIN MODERATION
import '../../core/constants/roles.dart'; // 🔐 ADMIN SYSTEM (v103)
import '../../widgets/error_display_widget.dart'; // 🎨 ERROR DISPLAY (NEW)
// 💬 Enhanced Message Bubble
import '../../widgets/message_reactions_widget.dart'
    show ReactionPickerSheet; // 😀 Reaction picker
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
import '../../services/voice_message_sender.dart';
import '../../widgets/chat/voice_send_status_bar.dart';
// 🛸 UFO-Sichtungen
// 🎭 Geopolitik-Kartierung
// 👁️ Verbindungsnetz
// 🔬 Forschungs-Archiv
// 💊 Kritische Gesundheitsforschung
// ✨ Batch-1 Chat-Erweiterungen
import '../../widgets/chat/chat_emoji_picker_button.dart';
import '../materie/recherche_tief/live_rueckblick_screen.dart';
import '../../widgets/chat/chat_status_banner.dart';
import '../../widgets/chat/chat_new_messages_fab.dart';
import '../../widgets/chat/chat_world_style.dart';
import '../../widgets/chat/chat_reply_quote.dart';
import '../../widgets/chat/chat_message_bubble.dart';
import '../../widgets/chat/chat_reactions_bar.dart';
import '../../widgets/chat/chat_atmosphere_background.dart';
import '../../widgets/chat/chat_floating_bar.dart';
import '../../widgets/chat/chat_compass_sheet.dart';
import '../../widgets/chat/chat_theme_sheet.dart';
import '../../widgets/chat/chat_jump_controller.dart';
import '../../widgets/chat/chat_connection_line.dart';
import '../../services/chat/chat_theme_service.dart';
import '../../services/chat/chat_navigator.dart';
import '../../services/chat/chat_image_pick.dart';
import 'private_rooms_screen.dart';
import '../../widgets/chat/chat_unread_badge.dart';
import '../../widgets/chat/chat_room_info_sheet.dart';
import '../../widgets/chat/chat_read_receipt_indicator.dart';
import '../../widgets/chat/chat_link_preview_card.dart';
import '../../widgets/chat/chat_icon_button.dart';
import '../../widgets/chat/chat_avatar.dart';
import '../../widgets/chat/bouncing_dots_bubble.dart';
import '../../services/chat/presence_service.dart';
import '../../services/chat/read_receipt_service.dart';
import '../../services/chat/link_preview_service.dart';
import '../../services/chat/chat_rate_limit_service.dart';
import '../../services/haptic_feedback_service.dart';
import '../../services/offline_sync_service.dart';
import '../../core/chat_time_format.dart';
import '../../services/chat/chat_word_filter_service.dart';
import '../../services/chat/chat_draft_service.dart';
import '../../services/chat/mention_notification_service.dart';
import '../../services/chat/user_block_service.dart';
import '../../services/chat/unread_tracker_service.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/wb/wb_emoji_icon.dart';
import '../../utils/wb_error_text.dart';

part 'welt_live_chat_screen/widgets_1.dart';
part 'welt_live_chat_screen/widgets_2.dart';

/// Preview data for [WeltLiveChatScreen]: the screen shows these messages
/// and does not touch the backend (no loading, no realtime, no presence).
/// Used by the picture tests in test_shots/.
class WeltLiveChatPreview {
  const WeltLiveChatPreview({
    required this.messages,
    required this.username,
    this.userId = 'preview_user',
    this.avatar = '',
    this.unreadSince,
    this.typing = const [],
    this.draft = '',
  });

  final List<Map<String, dynamic>> messages;
  final String username;
  final String userId;

  /// Own avatar emoji; empty = default of the world.
  final String avatar;

  /// Messages after this time count as new (shows the "Neue Nachrichten"
  /// line); null = none.
  final DateTime? unreadSince;

  /// Names of people shown as typing.
  final List<String> typing;

  /// Text already in the message field.
  final String draft;
}

/// One live chat for every world (Materie, Energie, Vorhang, Ursprung).
/// Room, colours, texts and the profile it reads come from [world].
class WeltLiveChatScreen extends StatefulWidget {
  const WeltLiveChatScreen({
    super.key,
    this.world = WBWorld.materie,
    this.preview,
  });

  /// World of the chat: decides room id, realm, colours and profile.
  final WBWorld world;

  /// Shows fixed messages without backend (picture tests only).
  final WeltLiveChatPreview? preview;

  @override
  State<WeltLiveChatScreen> createState() => _WeltLiveChatScreenState();
}

class _WeltLiveChatScreenState extends State<WeltLiveChatScreen>
    with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final CloudflareApiService _api = CloudflareApiService();
  // 🎤 Shared send flow for voice messages (progress, time limit, retry).
  late final VoiceMessageSender _voiceSender = VoiceMessageSender(
    upload: (path, onProgress) => _api.uploadVoiceMessage(
      filePath: path,
      userId: _userId,
      roomId: _fullRoomId,
      realm: _w,
      onProgress: onProgress,
    ),
    post: _sendVoiceMessage,
    cleanup: deleteVoiceRecording,
  );
  final ScrollController _scrollController = ScrollController();
  final ChatNotificationService _notificationService =
      ChatNotificationService(); // 🔔 NEW
  RealtimeChannel? _realtimeChannel; // 🔴 Supabase Realtime

  String get _w => widget.world.name;
  String get _label => '${_w[0].toUpperCase()}${_w.substring(1)}';
  bool get _isMaterie => widget.world == WBWorld.materie;
  bool get _isEnergie => widget.world == WBWorld.energie;
  bool get _isPreview => widget.preview != null;

  // World palette. Materie keeps blue/red, Energie its purple, Vorhang and
  // Ursprung use the accent of their world.
  static const Color _energiePurple = Color(0xFFA951FB);
  Color get _blue => _isMaterie
      ? const Color(0xFF2979FF)
      : (_isEnergie ? _energiePurple : WbDesign.accent(_w));
  Color get _red => _isMaterie
      ? const Color(0xFFE53935)
      : (_isEnergie ? _energiePurple : WbDesign.accent(_w));

  /// Strong accent for icons, spinners and buttons (red outside Energie).
  Color get _hot => _isEnergie ? _energiePurple : Colors.red;

  /// Accent of the moderation entries (orange outside Energie).
  Color get _admin => _isEnergie ? _energiePurple : Colors.orange;

  /// Snackbar colour for hints and confirmations.
  Color get _note => _isEnergie ? const Color(0xFF7C4DFF) : _red;

  /// Background of dialogs and sheets.
  Color get _dialogBg =>
      _isEnergie ? const Color(0xFF1E1922) : const Color(0xFF1A1C1F);

  /// Background of small panels (attachments, mood row, schedule).
  Color get _panelBg =>
      _isEnergie ? const Color(0xFF161319) : const Color(0xFF0F1011);

  /// Default avatar emoji of the world.
  String get _defaultAvatar => _isEnergie ? '🔮' : '👤';

  /// Avatar emoji sent with a message (Energie always sends its emoji).
  String? get _sendAvatarEmoji => _isEnergie ? _avatar : _avatarEmoji;

  /// Every world has one room.
  final String _room = 'allgemein';
  String get _fullRoomId => '$_w-$_room';
  String _username =
      ''; // ✅ Leer bis Profil geladen – isOwn-Check + Profil-Dialog funktionieren korrekt
  late String
      _userId; // 🔥 Real User ID from UserService (initialized in initState)
  String _avatar = '👤'; // Avatar emoji (default, set per world in initState)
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
      world: _w,
    );
  }

  // 🚩 v5.44.2 Phase 2: Adapter fuer neuen PinsPollsHeader (siehe Energie).
  List<PinnedMessageEntry> get _pinsForNewHeader =>
      const <PinnedMessageEntry>[];
  List<ActivePollEntry> get _pollsForNewHeader {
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
  StreamSubscription<OfflineActionResolved>? _resolvedSub;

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
  // Per person: hides the typing hint 5 s after their last signal.
  final Map<String, Timer> _typingExpiry = {};
  Timer? _typingStopTimer;
  bool _isCurrentlyTyping = false;
  // Last "is typing" broadcast; repeated every 1.5 s while typing so the
  // others keep seeing it (their bubble expires after 5 s).
  DateTime? _lastTypingBroadcast;

  // Feature #17: Smart replies
  List<String> _smartReplies = [];

  // Feature #16: Message scheduler
  final List<_ScheduledChatMessage> _scheduledMessages = [];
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

  // Chat 7.0: shared look per world, jump-to-message with highlight.
  final ChatJumpController _jump = ChatJumpController();
  ChatWorldStyle get _chatStyle => ChatWorldStyle.byName(_w);

  // ✨ Chat UX Redesign: Animationen + Mood
  late AnimationController _headerAuraCtrl;
  late AnimationController _headerOrbitCtrl;
  String _myMood = '';
  bool _showMoodPicker = false;

  @override
  void initState() {
    super.initState();
    ChatThemeService.instance.load(_w);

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
    _avatar = _defaultAvatar;

    // Preview (picture tests): fixed messages, no backend at all.
    final preview = widget.preview;
    if (preview != null) {
      _userId = preview.userId;
      _username = preview.username;
      if (preview.avatar.isNotEmpty) _avatar = preview.avatar;
      _messages = List<Map<String, dynamic>>.from(preview.messages);
      _typingUsers.addAll(preview.typing);
      if (preview.draft.isNotEmpty) {
        _messageController.text = preview.draft;
        _hasText = true;
      }
      return;
    }

    _userId = supabase.auth.currentUser?.id ?? UserService.getCurrentUserId();

    // 🎥 Voice-Service: WebRTC → LiveKit Migration läuft. Init geschieht
    // jetzt via LiveKitCallService.joinRoom() beim User-Klick auf Voice-Button.

    // 📝 Listen to input changes for @ mentions
    _messageController.addListener(_onInputChanged);

    // 🔧 FIX 10: Listen for input focus changes with explicit state
    _inputFocusNode.addListener(() {
      if (mounted) {
        setState(() {
          _isInputFocused = _inputFocusNode.hasFocus;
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

    // Each queued message resolves on its own: drop its placeholder as soon
    // as it was delivered (or given up), not only when the whole queue is
    // empty -- otherwise one stuck action keeps every bubble "pending".
    _resolvedSub = OfflineSyncService().resolvedActions.listen((r) {
      if (!mounted) return;
      final pendingId = 'pending_${r.actionId}';
      final had = _messages.any((m) => m['id']?.toString() == pendingId);
      if (!had) return;
      setState(() {
        _messages.removeWhere((m) => m['id']?.toString() == pendingId);
      });
      if (r.sent) {
        _loadMessages(silent: true);
      } else {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
          content: Text('Eine Nachricht konnte nicht gesendet werden. '
              'Bitte schreibe sie erneut.'),
          duration: Duration(seconds: 4),
        ));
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

  // didChangeDependencies removed – profile loading happens once in initState.

  /// Reads the own profile of this world. Energie uses the Energie profile;
  /// Materie the Materie profile; Vorhang and Ursprung the Materie profile
  /// and fall back to the Energie profile.
  MaterieProfile? _readWorldProfile(StorageService storage) {
    if (_isEnergie) {
      final EnergieProfile? e = storage.getEnergieProfile();
      if (e == null) return null;
      return MaterieProfile(
        username: e.username,
        avatarEmoji: e.avatarEmoji,
        avatarUrl: e.avatarUrl,
        userId: e.userId,
        role: e.role,
      );
    }
    MaterieProfile? profile = storage.getMaterieProfile();
    final other = storage.getEnergieProfile();
    if (!_isMaterie && other != null && (profile?.username ?? '').isEmpty) {
      profile = MaterieProfile(
        username: other.username,
        avatarEmoji: other.avatarEmoji,
        avatarUrl: other.avatarUrl,
        userId: other.userId,
        role: other.role,
      );
    }
    return profile;
  }

  Future<void> _loadUsernameFromProfile() async {
    if (_isPreview) return;
    MaterieProfile? profile;
    try {
      profile = _readWorldProfile(StorageService());
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Fehler beim Laden des $_label-Profils: $e');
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
            _avatar = _defaultAvatar;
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
          _avatar = profile.avatarEmoji ?? _defaultAvatar;
          _avatarEmoji = profile.avatarEmoji;
          _avatarUrl = profile.avatarUrl;
        });
      }
      // Sync into user_data box so AdminStateNotifier can find it
      try {
        final unified = UnifiedStorageService();
        // Materie and Energie own their profile; Vorhang/Ursprung borrow it.
        if (_isMaterie || _isEnergie) {
          await unified.saveProfile(_w, {
            'username': profile.username,
            'role': profile.role ?? 'user',
            'avatar_emoji': profile.avatarEmoji,
            'avatar_url': profile.avatarUrl,
          });
        }
      } catch (e) {
        if (kDebugMode) debugPrint('welt_live_chat_screen: silent catch -> $e');
      }
      _notificationService.setCurrentUsername(_username);
      if (kDebugMode) {
        debugPrint(
            '✅ Username aus $_label-Profil geladen: $_username (role: ${profile.role})');
      }
      // ✅ Flag NICHT zurücksetzen – verhindert erneutes Popup nach
      // Rückkehr aus ProfileEditorScreen wenn Profil schon existiert
    } else {
      // Kein Profil → Dialog einmalig zeigen
      if (kDebugMode) {
        debugPrint('⚠️ Kein $_label-Profil gefunden – zeige Profil-Dialog');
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
    _jump.dispose();
    _voiceSender.dispose();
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
    _resolvedSub?.cancel();
    _resolvedSub = null;
    _realtimeChannel?.unsubscribe();
    _realtimeChannel = null;
    _realtimeRetryTimer?.cancel();
    _realtimeRetryTimer = null;
    _typingStopTimer?.cancel();
    _typingStopTimer = null;
    for (final t in _typingExpiry.values) {
      t.cancel();
    }
    _typingExpiry.clear();
    if (!_isPreview) {
      PresenceService.instance.leave();
      ReadReceiptService.instance.leave();
    }
    for (final t in _scheduledTimers) {
      t.cancel();
    }
    _scheduledTimers.clear();
    super.dispose();
  }

  // ✨ Batch-1: Pagination — ältere Nachrichten laden.
  Future<void> _loadOlderMessages() async {
    if (_loadingOlder || _isPreview) return;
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
      if (kDebugMode) debugPrint('⚠️ $_label loadOlder failed: $e');
    } finally {
      if (mounted) setState(() => _loadingOlder = false);
    }
  }

  // C4: Realtime Auto-Reconnect mit Exponential Backoff
  Timer? _realtimeRetryTimer;
  int _realtimeRetryCount = 0;

  Future<void> _loadMessages({bool silent = false}) async {
    if (_isPreview) return;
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
            _fullRoomId, // 'materie-allgemein', 'energie-allgemein' …
            realm: _w,
            limit: 50,
          )
          .timeout(const Duration(seconds: 15));

      // 🔧 DEBUG: Log message count
      if (kDebugMode) {
        debugPrint(
            '✅ $_label Chat geladen: ${messages.length} Nachrichten von Cloudflare');
        if (messages.isNotEmpty) {
          debugPrint(
              '🔍 Erste Nachricht keys: ${messages.first.keys.toList()}');
          debugPrint('🔍 Erste Nachricht id: ${messages.first['id']}');
          debugPrint(
              '🔍 Erste Nachricht message: ${messages.first['message']}');
        } else {
          debugPrint('⚠️ Keine Nachrichten geladen für Raum: $_room');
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
        debugPrint('❌ $_label Chat Load Error: $e');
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
    if (_isPreview) return;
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

  /// Bundle 4.8: Doppel-Tap-Schutz; the send button shows a spinner meanwhile.
  bool _isSending = false;

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: widget.world,
      resizeToAvoidBottomInset: true, // 📱 Mobile: Keyboard doesn't cover input
      backgroundColor:
          _isEnergie ? const Color(0xFF070608) : const Color(0xFF070808),
      appBar: WBGlassAppBar(
        world: widget.world,
        titleWidget: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _showRoomInfoSheet,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 19, height: 1.25, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              ListenableBuilder(
                listenable: Listenable.merge(
                    [PresenceService.instance, OfflineSyncService()]),
                builder: (_, __) => ChatConnectionLine(
                  link: ChatConnectionLine.linkOf(
                    reconnecting: _reconnecting,
                    offline: OfflineSyncService().isOffline,
                  ),
                  online: PresenceService.instance.onlineCount,
                ),
              ),
            ],
          ),
        ),
        actions: [
          // 🎥 Live-Einstieg: nur noch ueber den "Live starten"-Button im
          // LiveChatHero (single entry point). Doppelter AppBar-Kamera-Button
          // entfernt, um den Live-Einstieg eindeutig zu machen.
          if (_username.isNotEmpty)
            ChatIconButton(
              icon: Icons.alternate_email_rounded,
              tooltip: 'Erwähnungen von dir ansehen',
              onPressed: _showMentionsInbox,
            ),
          ChatIconButton(
            icon: Icons.explore,
            tooltip: 'Chat-Kompass: springen, Bilder, Sprache, Links',
            onPressed: _openChatCompass,
          ),
          ChatIconButton(
            icon: _showSearch ? Icons.close_rounded : Icons.search_rounded,
            color: _showSearch ? _chatStyle.nameColor : null,
            tooltip:
                _showSearch ? 'Suche schließen' : 'Nachrichten durchsuchen',
            onPressed: _toggleSearch,
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: ListenableBuilder(
                listenable: ChatThemeService.instance,
                builder: (_, __) => ChatAtmosphereBackground(
                  style: _chatStyle,
                  theme: ChatThemeService.instance.of(_w),
                  activity: _recentActivity(),
                ),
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
                        worldColor: _red,
                      ),
                      if (!hideHeaders && !_isPreview)
                        LiveCard(world: _w, accent: _blue),
                      if (!hideHeaders && !_isPreview)
                        LiveRueckblickLink(world: _w, accent: _blue),
                      // 🚩 v5.44.2 Phase 2 (Beta): neuer PinsPollsHeader hinter Flag.
                      if (FeatureFlags.instance
                          .getSync(FeatureFlag.newPinsHeader))
                        PinsPollsHeader(
                          world: _w,
                          pins: _pinsForNewHeader,
                          polls: _pollsForNewHeader,
                        )
                      else if (!_isPreview)
                        // 📌 Legacy Sticky-Banner für angepinnte Nachrichten (E2)
                        // Lazy: built after the first frame (loads pins on its own).
                        LiveDeferred(
                          child: PinnedBannerV2(
                            roomId: _fullRoomId,
                            accent: _blue,
                          ),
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
                          if (!_isPreview)
                            LiveDeferred(
                              child: PinnedMessageBanner(
                                room: _room,
                                onRefresh: () {
                                  _loadMessages(silent: true);
                                },
                                onTap: () {
                                  // ✅ Scroll to bottom (pinned message visible)
                                  _scrollToBottom();
                                },
                                worldColor: _red,
                              ),
                            ),
                          // ✅ REMOVED: VoiceChatBanner (redundant - use VoiceParticipantHeaderBar instead)
                          // 🎥 Voice-Header-Bar entfernt — kommt im LiveKit-Folge-PR.
                          // ✨ ROOM VIBE BANNER
                          _buildRoomVibeBanner(),
                          // ✨ v5.44 Phase 2: AI-Catchup wenn User > 24h weg war
                          if (_unreadSeparatorTime != null)
                            CatchupCard(
                              world: _w,
                              lastVisit: _unreadSeparatorTime!,
                              recentMessages: _messages.take(50).toList(),
                              onDismiss: () =>
                                  setState(() => _unreadSeparatorTime = null),
                            ),
                          // ✨ v5.44 Phase 2: Topic-Cloud aus letzten Nachrichten
                          if (_messages.length >= 10)
                            TopicCloud(
                              world: _w,
                              recentMessages: _messages.take(100).toList(),
                            ),
                        ], // End keyboard-hidden headers
                        // Feature #21: swipe left/right between rooms
                        Expanded(
                          child: _buildMessageList(),
                        ),
                        // ⌨️ TYPING INDICATORS: right above the input, where
                        // the next message will appear (inside the bar while
                        // the keyboard is open).
                        if (!hideHeaders && _typingUsers.isNotEmpty)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: _buildTypingIndicators(),
                          ),
                        // 🗳️ ACTIVE POLLS
                        if (_polls.isNotEmpty)
                          Container(
                            height: 180,
                            color: _dialogBg.withValues(alpha: 0.5),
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
                                    child: LiveDeferred(
                                      child: PollWidget(
                                        poll: poll,
                                        currentUserId: _userId,
                                        currentUsername: _username,
                                        worldColor: _red,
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
                                  ),
                                );
                              },
                            ),
                          ),
                      ], // END else (search mode)
                      if (!_showSearch) // Hide input when searching
                        ChatFloatingBar(
                          style: _chatStyle,
                          child: _buildMessageInput(hideHeaders),
                        ),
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
                color: Color.alphaBlend(
                    _chatStyle.ownBubble.first.withValues(alpha: 0.92),
                    _chatStyle.pageTone),
              ),
            ),
          ],
        ), // End Stack
      ), // End SafeArea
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
      return _EmptyChat(world: _label, style: _chatStyle);
    }

    return AnimatedBuilder(
      animation: UserBlockService.instance,
      builder: (_, __) {
        final visible = UserBlockService.instance
            .filterMessages(_messages)
            .toList(growable: false);
        // Feature #10/#11: pre-compute flat items with grouping + separators
        final chatItems = <Map<String, dynamic>>[];
        final lastSeen = _isPreview
            ? widget.preview!.unreadSince
            : (UnreadTrackerService.instance.countForSync(_fullRoomId) > 0
                ? _unreadSeparatorTime
                : null);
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
            // The message before waits with its avatar for this one.
            if (isGrouped && chatItems.last['type'] == 'message') {
              (chatItems.last['msg'] as Map<String, dynamic>)['_groupedNext'] =
                  true;
            }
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
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 16),
          reverse: false,
          itemCount: chatItems.length + (_loadingOlder ? 1 : 0),
          cacheExtent: 500,
          addAutomaticKeepAlives: false,
          addRepaintBoundaries: true,
          itemBuilder: (context, index) {
            if (_loadingOlder && index == 0) {
              return Padding(
                padding: const EdgeInsets.all(12),
                child: Center(
                  child: SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _hot,
                    ),
                  ),
                ),
              );
            }
            final item = chatItems[index - (_loadingOlder ? 1 : 0)];
            if (item['type'] == 'separator') {
              return _buildDateSeparator(item['date'] as DateTime);
            }
            if (item['type'] == 'unread_separator') {
              return _buildUnreadSeparator();
            }
            final message = item['msg'] as Map<String, dynamic>;
            return RepaintBoundary(
              key: ValueKey(message['message_id'] ?? message['id']),
              child: KeyedSubtree(
                key: _jump.keyFor(ChatJumpController.idOf(message)),
                child: _buildSwipeableMessage(message),
              ),
            );
          },
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════
  // EDIT/DELETE FUNCTIONS
  // ═══════════════════════════════════════════════════════════

  // 🎨 AVATAR PICKER (own emoji set per world)
  Future<void> _showAvatarPicker() async {
    final avatars = _isEnergie
        ? const [
            '🔮',
            '💎',
            '🧘',
            '🌙',
            '✨',
            '⚡',
            '🌈',
            '🔥',
            '💫',
            '🌟',
            '🦋',
            '🐉',
            '👤',
            '🎭',
            '🎨'
          ]
        : const [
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
      backgroundColor:
          _isEnergie ? const Color(0xFF1E1922) : const Color(0xFF1A1A1A),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Wähle deinen Avatar',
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
                        world: widget.world,
                        gradient: LinearGradient(
                          colors: _isEnergie
                              ? const [Color(0xFFA951FB), Color(0xFF6A5ACD)]
                              : [Colors.red, _red],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _avatar == avatar
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.3),
                          width: 1,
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
      if (_isEnergie) {
        await _saveEnergieAvatar(storage, selected);
        return;
      }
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

  /// Energie keeps its avatar in the Energie profile (with backend sync).
  Future<void> _saveEnergieAvatar(
      StorageService storage, String selected) async {
    final energieProfile = storage.getEnergieProfile();
    if (energieProfile == null) return;
    final updated = energieProfile.copyWith(avatarEmoji: selected);
    final syncService = ProfileSyncService();
    final syncedProfile =
        await syncService.saveEnergieProfileAndGetUpdated(updated);
    if (syncedProfile != null) {
      await storage.saveEnergieProfile(syncedProfile);
      if (kDebugMode) {
        debugPrint('✅ Avatar-Emoji gespeichert mit Backend-Sync');
      }
    } else {
      // Fallback: Lokales Profil speichern
      await storage.saveEnergieProfile(updated);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Avatar geändert: $selected'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 1),
        ),
      );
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
    final s = _chatStyle;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 16, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Faces of the people typing, slightly overlapping.
          SizedBox(
            width: 24.0 + (users.length - 1) * 14.0,
            height: 24,
            child: Stack(
              children: [
                for (int i = 0; i < users.length; i++)
                  Positioned(
                    left: i * 14.0,
                    child: Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ChatAvatar.toneOf(users[i], s.accent),
                        border: Border.all(color: s.pageTone, width: 1.5),
                      ),
                      child: Text(
                        ChatAvatar.initialsOf(users[i]).characters.first,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          BouncingDotsBubble(
            color: s.nameColor,
            bgColor: Color.alphaBlend(s.otherBubble, s.pageTone),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              users.length == 1
                  ? '${users[0]} tippt'
                  : users.length == 2
                      ? '${users[0]} und ${users[1]} tippen'
                      : '${_typingUsers.length} Personen tippen',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 13),
            ),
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

  Future<void> _saveEditedMessage(
      Map<String, dynamic> msg, String newContent) async {
    if (mounted) {
      setState(() {
        msg['message'] = newContent;
        msg['content'] = newContent;
        msg['edited'] = true;
        msg['editedAt'] = DateTime.now().toIso8601String();
        _editingMessageId = null;
      });
    }

    // Server update in the background; the optimistic text stays on error.
    final messageId =
        msg['id']?.toString() ?? msg['message_id']?.toString() ?? '';
    if (messageId.isEmpty || _isPreview) return;
    try {
      await _api.editChatMessage(
        roomId: _fullRoomId,
        messageId: messageId,
        userId: _userId,
        username: _username,
        newMessage: newContent,
        realm: _w,
      );
      if (kDebugMode) debugPrint('✅ $_label Edit gespeichert');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ $_label Edit server error (optimistic bleibt): $e');
      }
    }
  }

  void _jumpToMessage(Map<String, dynamic> msg) {
    final id = ChatJumpController.idOf(msg);
    final visible =
        UserBlockService.instance.filterMessages(_messages).toList();
    final index = visible.indexWhere((m) => ChatJumpController.idOf(m) == id);
    if (index == -1) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Diese Nachricht ist nicht mehr im Chat.')));
      return;
    }
    _jump.jump(_scrollController, id, index: index, total: visible.length);
  }

  /// Messages of the last 10 minutes: the room glows a bit more when busy.
  int _recentActivity() {
    final since = DateTime.now().subtract(const Duration(minutes: 10));
    var n = 0;
    for (final m in _messages.reversed) {
      final t = ChatNavigator.timeOf(m);
      if (t == null || t.isBefore(since)) break;
      n++;
    }
    return n;
  }

  /// Chat compass: jump to mentions, answers, times; pictures, voice, links.
  void _openChatCompass() {
    FocusScope.of(context).unfocus();
    ChatCompassSheet.show(
      context,
      style: _chatStyle,
      messages: UserBlockService.instance.filterMessages(_messages).toList(),
      ownUsername: _username,
      lastSeen: _unreadSeparatorTime,
      onJump: _jumpToMessage,
      onAppearance: () => ChatThemeSheet.show(context, _chatStyle),
      onPrivateRooms: () => openPrivateRooms(context, world: _w),
    );
  }

  void _openQuickProfile(Map<String, dynamic> msg) {
    UserQuickProfileSheet.show(
      context,
      username: msg['username']?.toString() ?? '',
      displayName:
          msg['display_name']?.toString() ?? msg['displayName']?.toString(),
      avatarUrl: msg['avatar_url']?.toString() ?? msg['avatarUrl']?.toString(),
      accent: _chatStyle.accent,
      privateWorld: _w,
      onMention: (u) {
        final cur = _messageController.text;
        final sep = cur.isEmpty || cur.endsWith(' ') ? '' : ' ';
        _messageController.text = '$cur$sep@$u ';
        _messageController.selection = TextSelection.fromPosition(
          TextPosition(offset: _messageController.text.length),
        );
      },
    );
  }

  // 🛠️ MESSAGE OPTIONS
  Future<void> _showMessageOptions(
      BuildContext context, Map<String, dynamic> msg) async {
    final isOwnMessage = msg['username'] == _username;

    // ✅ SECURE: Check admin status from Backend Role (EXACT Dashboard Match!)
    final storage = StorageService();
    final backendRole = _isEnergie
        ? storage.getEnergieProfile()?.role
        : storage.getMaterieProfile()?.role; // 'root_admin', 'admin', 'user'

    // v103: Migration weg von AdminPermissions zu AppRoles (Single
    // Source of Truth in lib/core/constants/roles.dart).
    final isAdmin = AppRoles.canViewModTools(backendRole);
    final adminBadge = AppRoles.getBadgeEmoji(backendRole);
    final canDeleteAny = AppRoles.canDeleteMessages(backendRole);
    final canBan = AppRoles.canBanUsers(backendRole);

    await showModalBottomSheet(
      context: context,
      backgroundColor: _isEnergie ? _dialogBg : const Color(0xFF070708),
      shape: const WBSlabShape(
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
              decoration: WBBoxDecoration(
                world: widget.world,
                color: Colors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            if (isOwnMessage) ...[
              ListTile(
                leading: Icon(Icons.edit, color: _hot),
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
              leading: Icon(Icons.reply, color: _hot),
              title: const Text('Antworten',
                  style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _replyToMessage(msg);
              },
            ),
            ListTile(
              leading: Icon(Icons.fact_check, color: _hot),
              title: const Text('Quellenlage anhängen',
                  style: TextStyle(color: Colors.white)),
              subtitle: const Text(
                  'Prüft die Aussage mit Faktenchecks und Originalquellen',
                  style: TextStyle(color: Colors.white54)),
              onTap: () {
                Navigator.pop(context);
                _attachEvidence(msg);
              },
            ),
            ListTile(
              leading: Icon(Icons.add_reaction, color: _hot),
              title: const Text('Reaktion hinzufügen',
                  style: TextStyle(color: Colors.white)),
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
              Divider(color: _admin),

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
                  leading: Icon(Icons.flag, color: _admin),
                  title: Text('Inhalt melden', style: TextStyle(color: _admin)),
                  onTap: () {
                    Navigator.pop(context);
                    _showFlagDialog(msg);
                  },
                ),

              // ADMIN: Ban/Mute User
              if (canBan && !isOwnMessage)
                ListTile(
                  leading: Icon(Icons.volume_off, color: _admin),
                  title: Text('Person sperren $adminBadge',
                      style: TextStyle(color: _admin)),
                  onTap: () {
                    Navigator.pop(context);
                    _showMuteDialog(msg, canBan);
                  },
                ),

              // ADMIN: Pin/Unpin Message (E2)
              ListTile(
                leading: Icon(Icons.push_pin_rounded, color: _blue),
                title: Text('Nachricht anpinnen $adminBadge',
                    style: TextStyle(color: _blue)),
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
                    backgroundColor: ok
                        ? (_isEnergie
                            ? const Color(0xFF7C4DFF)
                            : Colors.blue.shade700)
                        : Colors.red.shade700,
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
    final own = _isOwn(msg);
    // Reactions and link cards line up with the bubble they belong to.
    final under = own
        ? const EdgeInsets.only(left: 64, right: ChatMessageBubble.ownInset)
        : const EdgeInsets.only(left: ChatMessageBubble.otherInset, right: 40);

    return Column(
      crossAxisAlignment:
          own ? CrossAxisAlignment.end : CrossAxisAlignment.start,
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

        if (!isEditing &&
            ChatReactionsBar.sortedOf(msg).isNotEmpty)
          Padding(
            padding: under.copyWith(top: 4),
            child: ChatReactionsBar(
              message: msg,
              currentUsername: _username,
              style: _chatStyle,
              onReact: (emoji) => _addReaction(msg, emoji),
            ),
          ),
        // ✨ Batch-3.1: Link-Preview-Karte unter Nachrichten mit URL.
        if (!isEditing) _buildLinkPreviewRow(msg, under),
        // ✨ Batch-2.3: „Gelesen von N" Haken nur für eigene Nachrichten.
        if (!isEditing) _buildReadReceiptRow(msg),
      ],
    );
  }

  Widget _buildLinkPreviewRow(Map<String, dynamic> msg, EdgeInsets under) {
    final text = (msg['message'] ?? msg['content'] ?? '').toString();
    if (text.isEmpty) return const SizedBox.shrink();
    final url = LinkPreviewService.firstUrl(text);
    if (url == null) return const SizedBox.shrink();
    return Padding(
      padding: under.copyWith(top: 4),
      child: ChatLinkPreviewCard(
        url: url,
        accent: _chatStyle.accent,
      ),
    );
  }

  /// The message was sent from this account.
  bool _isOwn(Map<String, dynamic> msg) {
    final msgUserId =
        msg['userId']?.toString() ?? msg['user_id']?.toString() ?? '';
    return (msgUserId.isNotEmpty && msgUserId == _userId) ||
        (msg['username']?.toString() == _username && _username.isNotEmpty);
  }

  Widget _buildReadReceiptRow(Map<String, dynamic> msg) {
    if (!_isOwn(msg)) return const SizedBox.shrink();
    final ts = DateTime.tryParse(
          (msg['created_at'] ?? msg['timestamp'] ?? '').toString(),
        ) ??
        DateTime.now().toUtc();
    return Padding(
      padding: const EdgeInsets.only(right: ChatMessageBubble.ownInset + 4),
      child: Align(
        alignment: Alignment.centerRight,
        child: ChatReadReceiptIndicator(
          messageCreatedAt: ts.toUtc(),
          ownUserId: _userId,
          readColor: _chatStyle.nameColor,
        ),
      ),
    );
  }

  /// Answers a message with its evidence: a "Stimmt das?" card that shows
  /// fact checks and original sources for the message text.
  Future<void> _attachEvidence(Map<String, dynamic> msg) async {
    final text = (msg['message'] ?? msg['content'] ?? '').toString().trim();
    if (text.length < 3 || !mounted || _isSending) return;
    final draft = _messageController.text;
    setState(() => _replyingTo = msg);
    _messageController.text =
        'Stimmt das? ${text.length > 280 ? text.substring(0, 280) : text}';
    await _sendMessage();
    if (mounted) _messageController.text = draft;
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
      backgroundColor: _dialogBg,
      shape: const WBSlabShape(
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
              decoration: WBBoxDecoration(
                world: widget.world,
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
      builder: (context) => WBAlertDialog(
        backgroundColor: _dialogBg,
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
            border: const WBInsetBorder(),
            focusedBorder: WBInsetBorder(
              borderSide: BorderSide(color: _hot, width: 2),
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
            style: ElevatedButton.styleFrom(backgroundColor: _hot),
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
      final msgId = (msg['message_id'] ?? msg['id'] ?? '').toString();
      final original = Map<String, dynamic>.from(msg);
      bool sameId(Map<String, dynamic> m) =>
          (m['message_id'] ?? m['id'])?.toString() == msgId;

      // ✅ OPTIMISTIC UPDATE: Sofort lokal aktualisieren
      if (mounted) {
        setState(() {
          final idx = _messages.indexWhere(sameId);
          if (idx != -1) {
            _messages[idx] = {
              ..._messages[idx],
              'message': trimmed,
              'content': trimmed,
              'edited_at': DateTime.now().toUtc().toIso8601String(),
            };
          }
        });
      }

      try {
        await _api.editChatMessage(
          roomId: _fullRoomId,
          messageId: msgId,
          userId: _userId,
          username: _username,
          newMessage: trimmed,
          realm: _w,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Nachricht bearbeitet'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        if (kDebugMode) debugPrint('❌ Edit fehlgeschlagen: $e');
        // Rollback: alter Text kommt zurück.
        if (mounted) {
          setState(() {
            final idx = _messages.indexWhere(sameId);
            if (idx != -1) _messages[idx] = original;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Bearbeitung konnte nicht gespeichert werden'),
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
      builder: (context) => WBAlertDialog(
        backgroundColor: _dialogBg,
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
                content: Text('Ausstehende Nachricht verworfen'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint('welt_live_chat_screen: silent catch -> $e');
          }
        }
        return;
      }

      try {
        await _api.deleteChatMessage(
          roomId: _fullRoomId,
          messageId: msgId,
          userId: _userId,
          username: _username,
          realm: _w,
          isAdmin: isAdmin,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Nachricht gelöscht'),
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
              content: Text('Löschen fehlgeschlagen. Bitte erneut versuchen.'),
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
      backgroundColor: _isEnergie ? _dialogBg : _panelBg,
      shape: const WBSlabShape(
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
                  style: TextStyle(color: Colors.grey[400], fontSize: 14)),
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
                              _scheduledMessages.add(_ScheduledChatMessage(
                                  DateTime.now().add(delays[i]), text));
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
                              content: Text('Geplant für ${labels[i]}'),
                              backgroundColor: _hot,
                              duration: const Duration(seconds: 2),
                            ));
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: WBBoxDecoration(
                              world: widget.world,
                              color: _red.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: _red.withValues(alpha: 0.4)),
                            ),
                            child: Text(labels[i],
                                style: TextStyle(
                                    color: _red, fontWeight: FontWeight.w600)),
                          ),
                        )),
              ),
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
    // Only messages that just arrived rise in, and only when the phone
    // allows motion; older ones simply stand there when scrolled to.
    final ts = _parseMessageTimestamp(msg['timestamp'] ?? msg['created_at']);
    final fresh = msg['is_pending'] == true ||
        (ts != null && DateTime.now().difference(ts).inSeconds.abs() < 20);
    final animate = fresh && !MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: animate ? 260 : 0),
      tween: Tween(begin: animate ? 0.0 : 1.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        if (value >= 1.0) return child!;
        return Transform.translate(
          offset: Offset(0, 8 * (1 - value)),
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
          child: Icon(
            Icons.reply,
            color: _chatStyle.nameColor,
            size: 24,
          ),
        ),
        child: _buildMessageWithReactions(msg),
      ),
    );
  }

  // Chat 7.0: one shared bubble for all worlds (ChatMessageBubble) with the
  // world's own design; voice, pictures, tools, answers and read state.
  Widget _buildEnhancedMessageBubble(Map<String, dynamic> msg) {
    // isOwn: compare userId (camelCase) and user_id (snake_case), username
    // as fallback.
    final msgUserId =
        msg['userId']?.toString() ?? msg['user_id']?.toString() ?? '';
    final isOwn = (msgUserId.isNotEmpty && msgUserId == _userId) ||
        (msg['username']?.toString() == _username && _username.isNotEmpty);
    final id = ChatJumpController.idOf(msg);
    return ListenableBuilder(
      listenable: Listenable.merge([_jump, ChatThemeService.instance]),
      builder: (context, _) {
        final theme = ChatThemeService.instance.of(_w);
        return ChatMessageBubble(
          msg: msg,
          own: isOwn,
          grouped: msg['_isGrouped'] == true,
          groupedNext: msg['_groupedNext'] == true,
          style: _chatStyle,
          ownUserId: _userId,
          textScale: theme.textScale,
          compact: theme.compact,
          highlighted: _jump.highlighted == id,
          // Clock time in the bubble; the day stands in the separator.
          timeText: ChatMessageBubble.clock(
              _parseMessageTimestamp(msg['timestamp'] ?? msg['created_at'])),
          onLongPress: () => _showMessageOptions(context, msg),
          onAvatarTap: isOwn ? null : () => _openQuickProfile(msg),
          onQuoteTap: () {
            final original = ChatNavigator.originalOf(_messages, msg);
            if (original != null) {
              _jumpToMessage(original);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Die beantwortete Nachricht ist schon weg '
                      '(nach 6 Stunden gelöscht).')));
            }
          },
        );
      },
    );
  }

  // Feature #11: parse message timestamp from any format (local time).
  static DateTime? _parseMessageTimestamp(dynamic raw) =>
      parseChatTimestamp(raw);

  String _formatTime(dynamic timestamp) {
    try {
      return formatChatTime(timestamp);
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
      builder: (context) => WBAlertDialog(
        backgroundColor: _dialogBg,
        title: Text('Inhalt melden', style: TextStyle(color: _admin)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PlainText(
              'Nachricht: "${msg['message'] ?? ''}"',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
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
                border: WBInsetBorder(),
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
                final result = await moderation.flagContent(
                  world: _w,
                  contentType: 'chat_message',
                  contentId: msg['id']?.toString() ?? '',
                  contentAuthorId: msg['user_id']?.toString(),
                  contentAuthorUsername: msg['username']?.toString(),
                  contentText:
                      (msg['message'] ?? msg['content'] ?? '').toString(),
                  roomId: _fullRoomId,
                  reporterId: _userId,
                  reporterName: _username,
                  reason: reasonController.text.trim(),
                  adminToken: _username,
                );

                if (mounted) {
                  if (result['success'] == true) {
                    _showSnackBar(
                        '✅ Danke, die Meldung ist angekommen', Colors.green);
                  } else {
                    _showSnackBar(
                        '❌ Die Meldung ging nicht durch. Versuch es erneut.',
                        Colors.red);
                  }
                }
              } catch (e) {
                if (mounted) {
                  _showSnackBar(
                      '❌ Fehler beim Melden: ${wbErrorText(e)}', Colors.red);
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: _admin),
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
      builder: (context) => WBAlertDialog(
        backgroundColor: _dialogBg,
        title: const Text('Nachricht löschen (Admin)',
            style: TextStyle(color: Colors.red)),
        content: PlainText(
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
          realm: _w,
          isAdmin: true,
        )
            .then((_) {
          if (kDebugMode) debugPrint('✅ $_label Admin-Delete gespeichert');
        }).catchError((e) {
          if (kDebugMode) {
            debugPrint('⚠️ $_label Admin-Delete server error: $e');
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
        builder: (context, setState) => WBAlertDialog(
          backgroundColor: _dialogBg,
          title: Text('Person sperren', style: TextStyle(color: _admin)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Name: ${msg['username']}',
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
                      activeColor: _admin,
                    ),
                  ),
                  if (isRootAdmin)
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Dauerhaft',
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
                  border: WBInsetBorder(),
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
                      '${_w}_${msg['username']}'; // Construct user_id
                  final moderation = ModerationService();

                  await moderation.muteUser(
                    world: _w,
                    userId: targetUserId,
                    username: msg['username'] ?? '',
                    muteType: muteType,
                    reason: reasonController.text.trim(),
                    adminToken: _username,
                  );

                  if (mounted) {
                    final durationText =
                        muteType == '24h' ? 'für 24 Stunden' : 'dauerhaft';
                    _showSnackBar(
                        '${msg['username']} ist $durationText gesperrt',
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
                backgroundColor: muteType == 'permanent' ? Colors.red : _admin,
              ),
              child: const Text('Sperren'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat({required this.world, required this.style});

  final String world;
  final ChatWorldStyle style;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.alphaBlend(
                        style.accent.withValues(alpha: 0.16),
                        style.pageTone.withValues(alpha: 0.85)),
                    border: Border.all(
                        color: style.accent.withValues(alpha: 0.45)),
                  ),
                  child: Icon(Icons.forum_outlined,
                      size: 28, color: style.nameColor),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Noch ist es still hier',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Schreib die erste Nachricht im Chat von $world. '
                  'Alle in dieser Welt lesen mit.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xB8FFFFFF),
                    fontSize: 15,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

/// A message the user planned for later (long press on send).
class _ScheduledChatMessage {
  const _ScheduledChatMessage(this.sendAt, this.text);

  final DateTime sendAt;
  final String text;
}
