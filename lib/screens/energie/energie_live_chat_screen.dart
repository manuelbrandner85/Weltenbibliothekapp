import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart'; // kDebugMode
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:async';
import 'dart:io'
    if (dart.library.html) '../../stubs/dart_io_stub.dart'; // File for uploads
import '../shared/livekit_group_call_screen.dart';
import '../../services/supabase_service.dart'; // 🔥 supabase client für Auth
import 'package:supabase_flutter/supabase_flutter.dart' show RealtimeChannel;
// Removed: dart:convert (unused after FIX 15)
// Removed: package:http (unused after FIX 15)
import 'package:image_picker/image_picker.dart'; // Image Picker
import '../../services/activity_log_service.dart';
import '../../services/cloudflare_api_service.dart';
import '../../services/offline_sync_service.dart'; // 📡 OFFLINE SYNC (NEW Phase 3)
import '../../services/user_service.dart';
import '../../services/storage_service.dart'; // StorageService for profile access
import '../../core/storage/unified_storage_service.dart'; // UnifiedStorageService
// Riverpod
import '../../services/profile_sync_service.dart'; // 🔥 BACKEND SYNC
import '../../models/energie_profile.dart';
import '../shared/profile_editor_screen.dart'; // ✅ Profile Editor
import '../../services/moderation_service.dart'; // 🔧 ADMIN MODERATION
import '../../core/constants/roles.dart'; // 🔐 ADMIN SYSTEM (v103)
import '../../widgets/error_display_widget.dart'; // 🎨 ERROR DISPLAY (NEW)
import 'crystal_library_screen.dart'; // 💠 Kristall-Bibliothek Screen
import 'meditation_timer_screen.dart'; // 🧘 Meditation Timer Screen
import 'astral_journal_screen.dart'; // 🌙 Astrales Tagebuch Screen
import 'chakra_scan_screen.dart'; // 💎 Chakra Scan Screen
import 'dream_journal_screen.dart'; // 💫 Traum-Tagebuch Screen
import 'frequency_session_screen.dart'; // 🎵 Frequenz-Sessions Screen
import 'alternative_healing_screen.dart'; // 🌿 Natürliche Heilmethoden
import '../../widgets/enhanced_message_bubble.dart'; // 💬 Enhanced Message Bubble
import '../../widgets/message_reactions_widget.dart'; // 😀 Message Reactions
import '../../widgets/message_edit_widget.dart'; // ✏️ Message Edit
// 🗑️ Message Delete
import '../../widgets/message_search_widget.dart'; // 🔍 Message Search
// 📁 File Upload
// 👁️ Read Receipts
// 🎤 Voice Messages
import '../../widgets/android_voice_recorder.dart'; // 🎤 Android Voice Recorder (flutter_sound)
import '../../widgets/poll_widget.dart'; // 🗳️ Poll Widget
import '../../widgets/pinned_message_banner.dart'; // 📌 Pinned Message Banner
// Voice-Imports entfernt — WebRTC wird durch LiveKit ersetzt.
// LiveKit-UI kommt im Folge-PR; Voice-Button zeigt vorerst Coming-Soon-Hinweis.
// 🎤 Admin Dialogs & Notifications
// 🚫 Kick User Dialog
// 🔴 Ban User Dialog
// ⚠️ Warning Dialog
// 📢 Admin Notifications
// 📋 Admin Action Models
// import '../../widgets/telegram_voice_recorder.dart'; // 🎙️ Telegram Voice Recorder (Disabled for Android)
// 🎵 Telegram Voice Player
import '../../widgets/voice_message_player.dart'
    show ChatVoicePlayer; // 🎤 Chat Voice Player (New)
import '../../services/pinned_message_service.dart'; // 📌 E2 Pin-Service
import '../../widgets/mention_autocomplete.dart'; // @ Mentions
import '../../widgets/pinned_banner_v2.dart'; // 📌 E2 Sticky-Banner
import '../../widgets/user_quick_profile_sheet.dart'; // 👤 Avatar-Quick-View
// import '../../widgets/voice_record_button.dart'; // 🎤 Voice Recording (Android disabled)
// webrtc_voice_service entfernt — siehe livekit_call_service.dart
import '../../services/typing_indicator_service.dart'; // ⌨️ Typing Indicator
// REMOVED: import '../../widgets/voice_chat_banner.dart'; (unused)
import '../../widgets/offline_indicator.dart'; // 📡 OFFLINE INDICATOR (NEW Phase 3)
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
import '../../services/chat/chat_word_filter_service.dart';
import '../../services/chat/chat_draft_service.dart';
import '../../services/chat/recent_rooms_service.dart';
import '../../services/chat/mention_notification_service.dart';
import '../../services/chat/user_block_service.dart';
import '../../services/chat/unread_tracker_service.dart';
import '../../widgets/chat_animated_background.dart';
import '../../widgets/live_room_banner.dart';
import '../../services/feature_flags.dart';
import '../../widgets/live/live_chat_hero.dart';
import '../../services/live_schedule_service.dart';
import '../../widgets/live/empty_chat_orb.dart';
import '../../widgets/live/chat_intelligence_widgets.dart'
    show CatchupCard, TopicCloud, SmartReplyComputer;
import '../../widgets/live/pins_polls_header.dart';
import '../../widgets/live/message_bar_v2.dart';
import '../live/live_replay_library_screen.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/wb/wb_emoji_icon.dart';
import '../../utils/wb_error_text.dart';

part 'energie_live_chat_screen/widgets_1.dart';
part 'energie_live_chat_screen/widgets_2.dart';
part 'energie_live_chat_screen/widgets_3.dart';
// 📷 Image Picker

/// ✅ EINFACHER ENERGIE LIVE CHAT - MIT ALLEN 11 FEATURES!
class EnergieLiveChatScreen extends StatefulWidget {
  final String? initialRoom;

  const EnergieLiveChatScreen({super.key, this.initialRoom});

  @override
  State<EnergieLiveChatScreen> createState() => _EnergieLiveChatScreenState();
}

class _EnergieLiveChatScreenState extends State<EnergieLiveChatScreen>
    with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final CloudflareApiService _api = CloudflareApiService();
  // ignore: unused_field
  final UserService _userService = UserService();
  final ScrollController _scrollController = ScrollController();
  final TypingIndicatorService _typingService =
      TypingIndicatorService(); // ⌨️ NEW

  late String _selectedRoom;

  // Live-Schedule (lokal persistiert via LiveScheduleService)
  DateTime? _scheduledAt;
  String? _scheduledTopic;

  /// Maps internal room key → DB room ID (energie world)
  static const Map<String, String> _roomIdMap = {
    'meditation': 'energie-meditation',
    'astralreisen': 'energie-traeume', // Map to closest existing room
    'chakren': 'energie-chakra',
    'chakra': 'energie-chakra',
    'spiritualitaet': 'energie-bewusstsein', // Map to closest existing room
    'bewusstsein': 'energie-bewusstsein',
    'heilung': 'energie-heilung',
    'astrologie': 'energie-astrologie',
    'kristalle': 'energie-kristalle',
    'kraftorte': 'energie-kraftorte',
    'traeume': 'energie-traeume',
    'traumarbeit': 'energie-traeume',
    'frequenzen': 'energie-heilung', // Map to closest existing room
  };

  /// Returns the full DB room ID for the currently selected room.
  String get _fullRoomId =>
      _roomIdMap[_selectedRoom] ?? 'energie-$_selectedRoom';
  String _username = ''; // ✅ Leer bis Profil geladen
  String _avatar = '👤';
  String? _avatarUrl; // 🖼️ Hochgeladenes Profilbild (PRIORITÄT!)
  late String
      _userId; // 🔥 Real User ID from UserService (initialized in initState)

  List<Map<String, dynamic>> _messages = [];
  List<Map<String, dynamic>> _polls = []; // 🆕 Polls list

  /// v5.44.7: Smart-Reply-Vorschlaege fuer MessageBarV2.
  /// Sucht die letzte Nachricht von jemand anderem als dem User selbst
  /// und ruft den heuristischen SmartReplyComputer auf.
  /// Returns null wenn keine relevante Vorlage existiert (Bar zeigt dann
  /// keine Chips).
  List<String>? _computeSmartReplies() {
    if (_messages.isEmpty) return null;
    // Suche letzte Fremd-Nachricht (nicht von _username)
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
      world: 'energie',
    );
  }

  // 🚩 v5.44.2 Phase 2: Adapter fuer neuen PinsPollsHeader (nur aktiv wenn
  // FeatureFlag.newPinsHeader=true). Default leere Listen damit der
  // Header SizedBox.shrink() rendert bis Daten-Pipeline angeschlossen wird.
  List<PinnedMessageEntry> get _pinsForNewHeaderEnergie =>
      const <PinnedMessageEntry>[];
  List<ActivePollEntry> get _pollsForNewHeaderEnergie {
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
  bool _isSending = false;
  Timer? _refreshTimer;
  StreamSubscription<int>? _pendingSub;

  // 🆕 MENTIONS & MEDIA
  List<String> _mentionSuggestions = [];
  bool _showMentionPicker = false;
  final FocusNode _inputFocusNode = FocusNode();
  bool _isInputFocused =
      false; // 🔧 FIX 10: Explicit focus state for reliable hiding

  // 🎤➤ DYNAMIC BUTTON STATE
  bool _hasText = false; // true = Send Button, false = Voice Button

  // ⏳ Voice-Room-Migration WebRTC → LiveKit. UI kommt im Folge-PR.
  // Voice-Button zeigt vorerst Coming-Soon-SnackBar.

  // 🆕 ADMIN ACTION SERVICE

  // 🆕 FEATURE 2: TYPING INDICATORS
  final Set<String> _typingUsers = {};
  Timer? _typingTimer;

  // Feature #17: Smart replies
  List<String> _smartReplies = [];

  // Feature #16: Message scheduler
  final List<(DateTime, String)> _scheduledMessages = [];
  final List<Timer> _scheduledTimers = [];

  // 🆕 FEATURE 3: SWIPE TO REPLY
  Map<String, dynamic>? _replyingTo;
  // ignore: unused_field
  Map<String, dynamic>?
      _replyToMessageData; // Highlight indicator for scroll-to-message

  // 🆕 FEATURE 4: EMOJI REACTIONS
  // ignore: unused_field
  final Map<String, Map<String, List<String>>> _messageReactions =
      {}; // messageId -> emoji -> userIds

  // 🆕 PHASE 2: MESSAGE EDIT/DELETE/SEARCH
  String? _editingMessageId;
  bool _showSearch = false;

  // 🆕 PHASE 3: FILE UPLOAD & VOICE MESSAGES
  // ignore: unused_field
  File? _selectedFile;
  // ignore: unused_field
  String? _selectedFileType;

  // ✅ PROFIL-DIALOG FLAG: Verhindert mehrfaches Anzeigen
  bool _profileDialogShown = false;

  // 🔴 SUPABASE REALTIME: Live-Subscription für neue Nachrichten
  RealtimeChannel? _realtimeChannel;

  // ✨ Batch-1: Smart autoscroll + pagination + reconnect-state
  bool _isAtBottom = true;
  int _newMessagesCount = 0;
  DateTime? _unreadSeparatorTime; // Zeitstempel der letzten Raum-Öffnung
  bool _loadingOlder = false;
  bool _hasMoreOlder = true;
  bool _reconnecting = false;

  // ✨ Chat UX Redesign: Animationen + Mood + Sync-Timer
  late AnimationController _headerAuraCtrl;
  late AnimationController _headerOrbitCtrl;
  String _myMood = '';
  bool _showMoodPicker = false;
  bool _meditationSyncActive = false;
  int _meditationSyncSeconds = 0;
  Timer? _meditationSyncTimer;

  // 🔧 FIX 13: ENERGIE Räume reduziert auf 5 (Option C - Ausgewogen)
  // 🔧 FIX 17: ENERGIE Räume - API-kompatible IDs
  final Map<String, Map<String, dynamic>> _rooms = {
    'meditation': {
      'name': '🧘 Meditation & Achtsamkeit',
      'description': 'Gemeinsame Meditation & Atemtechniken',
      'icon': '🧘',
      'tool': 'Gruppen-Meditation Timer',
      'toolDescription': 'Gemeinsam meditieren mit synchronisiertem Timer',
    },
    'astralreisen': {
      'name': '🌌 Astralreisen & Träume',
      'description': 'Außerkörperliche Erfahrungen & Luzide Träume',
      'icon': '🌌',
      'tool': 'Astrales Tagebuch (Shared)',
      'toolDescription': 'Gemeinsame Astralreisen dokumentieren',
    },
    'chakren': {
      'name': '🔥 Kundalini & Chakren',
      'description': 'Chakra-Heilung & Kundalini-Energie',
      'icon': '🔥',
      'tool': 'Chakra-Scan (Gemeinsam)',
      'toolDescription': 'Gegenseitige Energie-Analysen',
    },
    'spiritualitaet': {
      'name': '🔮 Spiritualität & Mystik',
      'description': 'Mystische Erfahrungen, Erleuchtung, Bewusstsein',
      'icon': '🔮',
      'tool': 'Bewusstseins-Journal',
      'toolDescription': 'Gemeinsame spirituelle Erfahrungen dokumentieren',
    },
    'heilung': {
      'name': '💫 Energieheilung & Reiki',
      'description': 'Energiearbeit, Reiki, Fernheilung',
      'icon': '💫',
      'tool': 'Heilungs-Kreis (Remote)',
      'toolDescription': 'Gemeinsame Heilungs-Sessions & Energie senden',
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

    // 🔥 Initialize User ID from UserService
    _userId = UserService.getCurrentUserId();

    // 🔧 FIX 18: Set initial room from dashboard navigation
    _selectedRoom = widget.initialRoom ?? 'meditation';
    RecentRoomsService.instance.touch('energie', _selectedRoom);
    _loadLiveSchedule();

    // 🎥 Voice-Service: WebRTC → LiveKit Migration läuft. Init geschieht
    // jetzt via LiveKitCallService.joinRoom() beim User-Klick auf Voice-Button.

    // 🆕 Listen for @ mentions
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

    // 📡 Pending-Cleanup: Wenn alle Queue-Einträge synced sind, entferne
    //    die lokalen Pending-Platzhalter — echte Server-Nachrichten kommen
    //    via Realtime rein.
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

    // Bundle 6.6: Auto-Refresh-Timer entfernt — Realtime erledigt das.
    // Vorher: voller _loadMessages() alle 30s ZUSÄTZLICH zur Subscription
    // → doppelter Server-Traffic, unnötiges Re-Rendering. Profil/Polls
    // werden bei Roomwechsel + onResume nachgeladen.

    // Profil VOR Nachrichten laden → Username ist garantiert gesetzt wenn User schreibt.
    // addPostFrameCallback stellt sicher dass der erste Frame gebaut ist.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _loadUserData();
      if (!mounted) return;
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
        await LiveScheduleService.instance.load('energie', _selectedRoom);
    if (!mounted) return;
    setState(() {
      _scheduledAt = sched?.when;
      _scheduledTopic = sched?.topic;
    });
  }

  // didChangeDependencies removed – profile loading happens once in initState.

  Future<void> _loadUserData() async {
    EnergieProfile? energieProfile;
    try {
      final storage = StorageService();
      energieProfile = storage.getEnergieProfile();
    } catch (e) {
      if (kDebugMode) debugPrint('❌ _loadUserData Fehler: $e');
      // Fall through – profile stays null → dialog will be shown
    }

    // 🌐 Web-Fallback: Wenn kein Hive-Profile vorhanden (Web nutzt
    // WebAuthGate ohne Onboarding-Flow), nutze SharedPref `web_user_name`
    // damit Chat funktioniert wie auf der App.
    if (kIsWeb && (energieProfile == null || energieProfile.username.isEmpty)) {
      try {
        final webName = await UserService.getCurrentUsernameAsync();
        if (webName != 'Gast' && mounted) {
          setState(() {
            _username = webName;
            _avatar = '🔮';
            _avatarUrl = null;
            _userId = UserService.getCurrentUserId();
          });
          return;
        }
      } catch (e) {
        if (kDebugMode) debugPrint('⚠️ Web username-fallback Fehler: $e');
      }
    }

    if (energieProfile != null && energieProfile.username.isNotEmpty) {
      if (mounted) {
        setState(() {
          _username = energieProfile!.username;
          _avatar = energieProfile.avatarEmoji ?? '🔮';
          _avatarUrl = energieProfile.avatarUrl;
          _userId = supabase.auth.currentUser?.id ?? '';
        });
      }
      // Sync into user_data box so AdminStateNotifier can find it
      try {
        final unified = UnifiedStorageService();
        await unified.saveProfile('energie', {
          'username': energieProfile.username,
          'role': energieProfile.role ?? 'user',
          'avatar_emoji': energieProfile.avatarEmoji,
          'avatar_url': energieProfile.avatarUrl,
        });
      } catch (_) {}
      if (kDebugMode) {
        debugPrint(
            '✅ Energie-Profil geladen: ${energieProfile.username} (role: ${energieProfile.role})');
      }
      // ✅ Flag NICHT zurücksetzen – verhindert Popup bei Rückkehr
    } else {
      // Kein Profil → Popup (nur einmal)
      if (kDebugMode) {
        debugPrint('⚠️ Kein Energie-Profil gefunden – zeige Profil-Dialog');
      }
      if (!_profileDialogShown && mounted) {
        _profileDialogShown = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _showProfileRequiredDialog();
        });
      }
    }
  }

  Future<void> _loadMessages({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null; // Clear previous error
      });
    }

    try {
      final messages = await _api.getChatMessages(
        _fullRoomId, // 'energie-meditation' etc.
        realm: 'energie',
        limit: 50,
      );

      // 🔧 DEBUG: Log message count
      debugPrint(
          '✅ ENERGIE Chat loaded: ${messages.length} messages for room $_selectedRoom');
      if (messages.isNotEmpty) {
        debugPrint('🔍 First message: ${messages.first}');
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
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (e) {
      debugPrint('❌ ENERGIE Chat Load Error: $e');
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

  // 🆕 Load polls for current room
  Future<void> _loadPolls({bool silent = false}) async {
    try {
      final polls = await _api.getPolls(_fullRoomId);
      if (mounted) {
        setState(() => _polls = polls);
      }
    } catch (e) {
      if (!silent) {
        debugPrint('❌ Load polls error: $e');
      }
    }
  }

  // if (timestamp == null) return '';
  // try {
  // final dt = DateTime.parse(timestamp);
  // final now = DateTime.now();
  // final diff = now.difference(dt);
  //       // if (diff.inMinutes < 1) return 'Gerade eben';
  // if (diff.inMinutes < 60) return 'vor ${diff.inMinutes}m';
  // if (diff.inHours < 24) return 'vor ${diff.inHours}h';
  // return 'vor ${diff.inDays}d';
  // } catch (e) {
  // return timestamp;
  // }
  // }

  /// 🔧 NACHRICHT BEARBEITEN/LÖSCHEN MENÜ
  // showModalBottomSheet(
  // context: context,
  // backgroundColor: const Color(0xFF050310),
  // shape: const RoundedRectangleBorder(
  // borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  // ),
  // builder: (context) {
  // return Container(
  // padding: const EdgeInsets.all(24),
  // child: Column(
  // mainAxisSize: MainAxisSize.min,
  // children: [
  // Bearbeiten
  // ListTile(
  // leading: const Icon(Icons.edit, color: Colors.blue),
  // title: const Text('Bearbeiten', style: TextStyle(color: Colors.white)),
  // onTap: () {
  // Navigator.pop(context);
  // _editMessage(messageId, currentText);
  // },
  // ),
  // const Divider(color: Colors.white24),
  // Löschen
  // ListTile(
  // leading: const Icon(Icons.delete, color: Colors.red),
  // title: const Text('Löschen', style: TextStyle(color: Colors.white)),
  // onTap: () {
  // Navigator.pop(context);
  // _deleteMessage(messageId);
  // },
  // ),
  // const SizedBox(height: 16),
  // Abbrechen
  // TextButton(
  // onPressed: () => Navigator.pop(context),
  // child: const Text('Abbrechen', style: TextStyle(color: Colors.white54)),
  // ),
  // ],
  // ),
  // );
  // },
  // );
  // }

  /// ✏️ NACHRICHT BEARBEITEN

  /// 🎨 AVATAR-PICKER
  Future<void> _showAvatarPicker() async {
    final avatars = [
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
    ];

    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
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
                '🎨 Wähle deinen Avatar',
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
                        world: WBWorld.energie,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF9B51E0), Color(0xFF6A5ACD)],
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
      setState(() => _avatar = selected);

      // 💾 Speichere in Profil
      final storage = StorageService();
      final energieProfile = storage.getEnergieProfile();
      if (energieProfile != null) {
        // Update Energie-Profil mit neuem Avatar
        final updated = energieProfile.copyWith(avatarEmoji: selected);

        // 🔥 FIX: Backend-Sync durchführen um role zu bewahren
        final syncService = ProfileSyncService();
        final syncedProfile =
            await syncService.saveEnergieProfileAndGetUpdated(updated);

        if (syncedProfile != null) {
          await storage.saveEnergieProfile(syncedProfile);
          if (kDebugMode) {
            debugPrint('✅ Avatar-Emoji gespeichert mit Backend-Sync');
            debugPrint('   Role: ${syncedProfile.role}');
          }
        } else {
          // Fallback: Lokales Profil speichern
          await storage.saveEnergieProfile(updated);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ Avatar geändert: $selected'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 1),
            ),
          );
        }
      }
    }
  }

  String _getToolSpecificFeatures(String roomId) {
    switch (roomId) {
      case 'meditation':
        return 'Gruppen-Timer synchronisiert automatisch. Startet gemeinsam mit Countdown!';
      case 'astralreisen':
        return 'Teilt eure Reisen! Andere können kommentieren und ähnliche Erfahrungen teilen.';
      case 'chakra':
        return 'Gegenseitige Energie-Scans. Helft euch bei Blockaden!';
      case 'kristalle':
        return 'Gemeinsame Sammlung! Jeder kann Kristalle hinzufügen und Erfahrungen teilen.';
      case 'frequenzen':
        return 'Synchronisierte Sessions! Alle hören die gleiche Frequenz gleichzeitig.';
      case 'traumarbeit':
        return 'Analysiert Träume gemeinsam! KI-gestützte Traumdeutung für alle.';
      default:
        return 'Gemeinsam stärker!';
    }
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      resizeToAvoidBottomInset: true, // 📱 Mobile: Keyboard doesn't cover input
      backgroundColor: const Color(0xFF06040F),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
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
                  WBEmojiIcon(_rooms[_selectedRoom]?['icon'] ?? '💬', size: 18),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      (_rooms[_selectedRoom]?['name'] as String? ??
                              'ENERGIE LIVE-CHAT')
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
                    count > 0 ? '$count online · Energie-Welt' : 'Energie-Welt',
                    style: TextStyle(
                      fontSize: 11,
                      color: count > 0
                          ? const Color(0xFF9B51E0)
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
              color: _showSearch ? const Color(0xFF9B51E0) : Colors.white,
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
                world: 'energie',
                animation: _headerAuraCtrl,
              ),
            ),

            // Main content
            Builder(
              builder: (context) {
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
                        worldColor: const Color(0xFF9B51E0),
                      ),
                      // ✨ v5.43.1: Cinematic Live-Hero (oberhalb der Legacy-Banner)
                      if (!hideHeaders)
                        LiveChatHero(
                          world: 'energie',
                          totalRoomMembers:
                              _messages.length > 50 ? 50 : _messages.length,
                          activeCall:
                              null, // wird in Phase 2 mit echtem Call-State verbunden
                          scheduledAt: _scheduledAt,
                          scheduledTopic: _scheduledTopic,
                          onJoinCall: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LiveKitGroupCallScreen(
                                  roomName: 'wb-energie-$_selectedRoom',
                                  world: 'energie',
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
                                    world: 'energie'),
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
                                  roomName: 'wb-energie-$_selectedRoom',
                                  world: 'energie',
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
                        world: 'energie',
                        currentRoomName: _fullRoomId,
                        onJoin: (roomName) => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LiveKitGroupCallScreen(
                              roomName: 'wb-$roomName',
                              world: 'energie',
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
                      // Default OFF -> kein Effekt. Toggle via SharedPreferences-Key
                      // feature_flag_newPinsHeader_v1=true wenn beta-fertig.
                      if (FeatureFlags.instance
                          .getSync(FeatureFlag.newPinsHeader))
                        PinsPollsHeader(
                          world: 'energie',
                          pins: _pinsForNewHeaderEnergie,
                          polls: _pollsForNewHeaderEnergie,
                        )
                      else
                        // 📌 Legacy Sticky-Banner für angepinnte Nachrichten (E2)
                        PinnedBannerV2(
                          roomId: _fullRoomId,
                          accent: const Color(0xFF9B51E0),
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
                              _loadMessages(silent: true);
                            },
                            onTap: () {
                              // ✅ Scroll to bottom when pinned message tapped
                              _scrollToBottom();
                            },
                            worldColor:
                                const Color(0xFF9B51E0), // ENERGIE Purple
                          ),

                          // ✅ REMOVED: VoiceChatBanner (redundant - use VoiceParticipantHeaderBar instead)

                          // 🎥 Voice-Header-Bar entfernt — kommt im LiveKit-Folge-PR.
                          // ⌨️ TYPING INDICATORS
                          if (_typingUsers.isNotEmpty) _buildTypingIndicators(),

                          // ✨ UPGRADED ROOM SELECTOR — Glassmorphism Chips mit Glow
                          _buildRoomSelector(),
                          // ✨ ROOM VIBE BANNER — Stimmungs-Emojis der aktiven User
                          _buildRoomVibeBanner(),
                          // ✨ v5.44 Phase 2: AI-Catchup wenn User > 24h weg war
                          if (_unreadSeparatorTime != null)
                            CatchupCard(
                              world: 'energie',
                              lastVisit: _unreadSeparatorTime!,
                              recentMessages: _messages.take(50).toList(),
                              onDismiss: () =>
                                  setState(() => _unreadSeparatorTime = null),
                            ),
                          // ✨ v5.44 Phase 2: Topic-Cloud aus letzten Nachrichten
                          if (_messages.length >= 10)
                            TopicCloud(
                              world: 'energie',
                              recentMessages: _messages.take(100).toList(),
                            ),
                        ], // End of keyboard-hidden headers

                        // Messages List — Feature #21: swipe left/right between rooms
                        Expanded(
                          child: GestureDetector(
                            onHorizontalDragEnd: (details) {
                              final v = details.primaryVelocity ?? 0;
                              if (v.abs() < 350) return;
                              final keys = _rooms.keys.toList();
                              final idx = keys.indexOf(_selectedRoom);
                              if (v < 0 && idx < keys.length - 1) {
                                _switchToRoom(keys[idx + 1]);
                              }
                              if (v > 0 && idx > 0) {
                                _switchToRoom(keys[idx - 1]);
                              }
                            },
                            behavior: HitTestBehavior.translucent,
                            child: _errorMessage != null && _messages.isEmpty
                                ? ErrorDisplayWidget(
                                    error: _errorMessage!,
                                    onRetry: _loadMessages,
                                  )
                                : _isLoading && _messages.isEmpty
                                    ? const LoadingStateWidget(
                                        message: 'Lade Nachrichten...',
                                      )
                                    : _messages.isEmpty
                                        ? EmptyChatOrb(
                                            world: 'energie',
                                            roomName:
                                                _rooms[_selectedRoom]!['name']
                                                    as String,
                                          )
                                        : AnimatedBuilder(
                                            animation:
                                                UserBlockService.instance,
                                            builder: (_, __) {
                                              final visible = UserBlockService
                                                  .instance
                                                  .filterMessages(_messages)
                                                  .toList(growable: false);
                                              // Feature #10/#11: pre-compute flat items with grouping + separators
                                              final chatItems =
                                                  <Map<String, dynamic>>[];
                                              final lastSeen =
                                                  UnreadTrackerService.instance
                                                              .countForSync(
                                                                  _fullRoomId) >
                                                          0
                                                      ? _unreadSeparatorTime
                                                      : null;
                                              bool unreadSeparatorInserted =
                                                  false;
                                              {
                                                DateTime? prevDate;
                                                String? prevSender;
                                                DateTime? prevTs;
                                                for (final msg in visible) {
                                                  final ts =
                                                      _parseMessageTimestamp(
                                                          msg['timestamp'] ??
                                                              msg['created_at']);
                                                  final msgDay = ts != null
                                                      ? DateTime(ts.year,
                                                          ts.month, ts.day)
                                                      : null;
                                                  if (msgDay != null &&
                                                      msgDay != prevDate) {
                                                    chatItems.add({
                                                      'type': 'separator',
                                                      'date': ts
                                                    });
                                                    prevDate = msgDay;
                                                    prevSender = null;
                                                    prevTs = null;
                                                  }
                                                  // Ungelesen-Trennlinie einfügen vor der ersten ungelesenen Nachricht
                                                  if (!unreadSeparatorInserted &&
                                                      lastSeen != null &&
                                                      ts != null &&
                                                      ts.isAfter(lastSeen)) {
                                                    final isOwnMsg = (msg[
                                                                    'username']
                                                                ?.toString() ==
                                                            _username) ||
                                                        (msg['user_id']
                                                                ?.toString() ==
                                                            _userId);
                                                    if (!isOwnMsg) {
                                                      chatItems.add({
                                                        'type':
                                                            'unread_separator'
                                                      });
                                                      unreadSeparatorInserted =
                                                          true;
                                                    }
                                                  }
                                                  final isGrouped =
                                                      prevSender != null &&
                                                          prevSender ==
                                                              msg['username']
                                                                  ?.toString() &&
                                                          ts != null &&
                                                          prevTs != null &&
                                                          ts
                                                                  .difference(
                                                                      prevTs)
                                                                  .inSeconds
                                                                  .abs() <=
                                                              120;
                                                  chatItems.add({
                                                    'type': 'message',
                                                    'msg': Map<String,
                                                        dynamic>.from(msg)
                                                      ..['_isGrouped'] =
                                                          isGrouped
                                                  });
                                                  prevSender = msg['username']
                                                      ?.toString();
                                                  prevTs = ts;
                                                }
                                              }
                                              return ListView.builder(
                                                reverse: false,
                                                controller: _scrollController,
                                                padding:
                                                    const EdgeInsets.all(16),
                                                itemCount: chatItems.length +
                                                    (_loadingOlder ? 1 : 0),
                                                cacheExtent: 500,
                                                addAutomaticKeepAlives: false,
                                                addRepaintBoundaries: true,
                                                itemBuilder: (context, index) {
                                                  if (_loadingOlder &&
                                                      index == 0) {
                                                    return const Padding(
                                                      padding:
                                                          EdgeInsets.all(12),
                                                      child: Center(
                                                        child: SizedBox(
                                                          height: 20,
                                                          width: 20,
                                                          child:
                                                              CircularProgressIndicator(
                                                            strokeWidth: 2,
                                                            color: Color(
                                                                0xFF9B51E0),
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                  final item = chatItems[index -
                                                      (_loadingOlder ? 1 : 0)];
                                                  if (item['type'] ==
                                                      'separator') {
                                                    return _buildDateSeparator(
                                                        item['date']
                                                            as DateTime,
                                                        const Color(
                                                            0xFF9B51E0));
                                                  }
                                                  if (item['type'] ==
                                                      'unread_separator') {
                                                    return Container(
                                                      margin: const EdgeInsets
                                                          .symmetric(
                                                          vertical: 8),
                                                      child: Row(children: [
                                                        const Expanded(
                                                            child: Divider(
                                                                color: Color(
                                                                    0xFF9B51E0),
                                                                thickness:
                                                                    0.5)),
                                                        const SizedBox(
                                                            width: 8),
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal:
                                                                      10,
                                                                  vertical: 3),
                                                          decoration:
                                                              WBBoxDecoration(
                                                            world:
                                                                WBWorld.energie,
                                                            color: const Color(
                                                                    0xFF9B51E0)
                                                                .withValues(
                                                                    alpha:
                                                                        0.15),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        20),
                                                            border: Border.all(
                                                                color: const Color(
                                                                    0xFF9B51E0),
                                                                width: 0.5),
                                                          ),
                                                          child: const Text(
                                                              'Neue Nachrichten',
                                                              style: TextStyle(
                                                                  color: Color(
                                                                      0xFF9B51E0),
                                                                  fontSize: 11,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600)),
                                                        ),
                                                        const SizedBox(
                                                            width: 8),
                                                        const Expanded(
                                                            child: Divider(
                                                                color: Color(
                                                                    0xFF9B51E0),
                                                                thickness:
                                                                    0.5)),
                                                      ]),
                                                    );
                                                  }
                                                  final msg = item['msg']
                                                      as Map<String, dynamic>;
                                                  return RepaintBoundary(
                                                    key: ValueKey(
                                                        msg['message_id'] ??
                                                            msg['id']),
                                                    child:
                                                        _buildSwipeableMessage(
                                                            msg),
                                                  );
                                                },
                                              );
                                            },
                                          ),
                          ), // GestureDetector
                        ), // Expanded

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
                                      worldColor: const Color(
                                          0xFF9B51E0), // ENERGIE Purple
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

                      // Input Area
                      if (!_showSearch) // Hide input when searching
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF100B1E), // home-dashboard card
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 10,
                                offset: const Offset(0, -2),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // ⌨️ TYPING INDICATOR
                              StreamBuilder<Map<String, Set<String>>>(
                                stream: _typingService.typingStream,
                                builder: (context, snapshot) {
                                  final typingText = _typingService
                                      .getTypingText(_selectedRoom, _username);
                                  if (typingText.isEmpty) {
                                    return const SizedBox.shrink();
                                  }

                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    margin: const EdgeInsets.only(bottom: 8),
                                    decoration: WBBoxDecoration(
                                      world: WBWorld.energie,
                                      color:
                                          Colors.black.withValues(alpha: 0.3),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    Color(0xFF9B51E0)),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          typingText,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              // ✨ MOOD PICKER
                              if (_showMoodPicker) _buildMoodPickerRow(),
                              // Feature #17: Smart replies
                              _buildSmartRepliesRow(const Color(0xFF9B51E0)),
                              // 🆕 REPLY PREVIEW
                              _buildReplyPreview(),
                              // 🆕 MENTION AUTOCOMPLETE
                              if (_showMentionPicker)
                                MentionAutoComplete(
                                  suggestions: _mentionSuggestions,
                                  onSelectUser: _selectMention,
                                  accentColor: const Color(0xFF9B51E0),
                                ),

                              // 🚩 v5.44.4 Phase 2: MessageBarV2 hinter FeatureFlag (default OFF)
                              // Wenn FeatureFlag.newMessageBar=true (per SharedPrefs gesetzt),
                              // ersetzt die schlanke 3-Element-Bar die alte Telegram-Style-Row.
                              // Default OFF -> nichts aendert sich fuer normale User.
                              if (FeatureFlags.instance
                                  .getSync(FeatureFlag.newMessageBar))
                                MessageBarV2(
                                  world: 'energie',
                                  controller: _messageController,
                                  focusNode: _inputFocusNode,
                                  onSendText: _sendMessage,
                                  onAttachImage: _showAttachmentSheet,
                                  onAttachVoice: _openVoiceRecorder,
                                  isRecordingVoice: false,
                                  // ✨ v5.44.7: Smart-Reply-Suggestions aus letzter Fremd-Nachricht
                                  smartReplySuggestions: _computeSmartReplies(),
                                  onSmartReplyTap: (text) {
                                    _messageController.text = text;
                                    _messageController.selection =
                                        TextSelection.fromPosition(
                                      TextPosition(offset: text.length),
                                    );
                                  },
                                )
                              else
                                // ─── MESSAGE INPUT ROW (Telegram-Style: kompakt, "+" öffnet Anhänge) ───
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    // ➕ ATTACH-BUTTON (Bild / Mood / Avatar hinter "+"-Menü)
                                    IconButton(
                                      icon: const Icon(Icons.add_circle_outline,
                                          color: Color(0xFF9B51E0), size: 28),
                                      onPressed: _showAttachmentSheet,
                                      tooltip: 'Anhänge & Profil',
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                          minWidth: 40, minHeight: 40),
                                    ),

                                    // ✨ EMOJI-PICKER (inline)
                                    ChatEmojiPickerButton(
                                      onSelected: _insertEmoji,
                                      color: const Color(0xFFBB86FC),
                                    ),

                                    // ✍️ TEXT-INPUT (kompakt)
                                    Expanded(
                                      child: TextField(
                                        controller: _messageController,
                                        focusNode: _inputFocusNode,
                                        enabled: true,
                                        onTap: () {
                                          if (!_isInputFocused && mounted) {
                                            setState(
                                                () => _isInputFocused = true);
                                          }
                                        },
                                        style: const TextStyle(
                                            color: Colors.white),
                                        maxLength: 2000,
                                        decoration: InputDecoration(
                                          hintText: 'Nachricht',
                                          hintStyle: const TextStyle(
                                              color: Colors.white38),
                                          filled: true,
                                          fillColor: Colors.white
                                              .withValues(alpha: 0.13),
                                          border: WBInsetBorder(
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            borderSide: BorderSide.none,
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 10,
                                          ),
                                          isDense: true,
                                          counterText: _messageController
                                                      .text.length >
                                                  1800
                                              ? '${_messageController.text.length}/2000'
                                              : '',
                                          counterStyle: const TextStyle(
                                              color: Colors.orange,
                                              fontSize: 10),
                                        ),
                                        minLines: 1,
                                        maxLines: 5,
                                        textInputAction:
                                            TextInputAction.newline,
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    // ➤ SEND / MIC BUTTON (swap bei Text-Eingabe)
                                    Container(
                                      decoration: WBBoxDecoration(
                                        world: WBWorld.energie,
                                        gradient: LinearGradient(
                                          colors: _hasText
                                              ? [
                                                  const Color(0xFF9B51E0),
                                                  const Color(0xFF6A5ACD)
                                                ]
                                              : [
                                                  const Color(0xFF6B4FA8),
                                                  const Color(0xFF4A3580)
                                                ],
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap: _isSending
                                              ? null
                                              : (_hasText
                                                  ? _sendMessage
                                                  : _openVoiceRecorder),
                                          onLongPress: _hasText
                                              ? _showScheduleMessageDialog
                                              : null,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          child: Container(
                                            width: 40,
                                            height: 40,
                                            alignment: Alignment.center,
                                            child: _isSending
                                                ? const SizedBox(
                                                    width: 20,
                                                    height: 20,
                                                    child:
                                                        CircularProgressIndicator(
                                                      color: Colors.white,
                                                      strokeWidth: 2,
                                                    ),
                                                  )
                                                : Icon(
                                                    _hasText
                                                        ? Icons.send
                                                        : Icons.mic_none,
                                                    color: Colors.white,
                                                    size: 20,
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ), // Row Ende
                            ],
                          ), // Column (Input Area) Ende
                        ), // Container (Input Area) Ende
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
              ),
            ),
          ],
        ), // End Stack
      ), // End SafeArea
    );
  }

  // ignore: unused_element
  Widget _buildMessageBubble(Map<String, dynamic> msg) {
    final isMyMessage = msg['username'] == _username;
    return EnhancedMessageBubble(
      message: msg,
      currentUserId: _userId,
      currentUsername: _username,
      isMyMessage: isMyMessage,
      worldColor: const Color(0xFF9B51E0), // ENERGIE Purple
      onReply: () {
        // ✅ Reply: Set reply context and focus input
        _replyToMessage(msg);
      },
      onEdit: () {
        _editMessage(msg);
      },
      onDelete: () {
        _deleteMessage(msg);
      },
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

  @override
  void dispose() {
    _headerAuraCtrl.dispose();
    _headerOrbitCtrl.dispose();
    _meditationSyncTimer?.cancel();
    _meditationSyncTimer = null;
    _messageController.removeListener(_onInputChanged);
    _inputFocusNode.dispose();
    _refreshTimer?.cancel();
    _refreshTimer = null;
    _pendingSub?.cancel();
    _pendingSub = null;
    _typingTimer?.cancel();
    _typingTimer = null;
    _typingService.dispose();
    _messageController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _realtimeChannel?.unsubscribe();
    _realtimeChannel = null;
    _realtimeRetryTimer?.cancel();
    _realtimeRetryTimer = null;
    PresenceService.instance.leave();
    ReadReceiptService.instance.leave();
    for (final t in _scheduledTimers) {
      t.cancel();
    }
    _scheduledTimers.clear();
    super.dispose();
  }

  // ✨ Batch-1: Pagination — lädt Nachrichten vor dem ältesten bekannten Timestamp.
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
      // Scroll-Position erhalten: nach Layout-Pass wieder an gleiche Inhalts-Stelle.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scrollController.hasClients) return;
        final delta = _scrollController.position.maxScrollExtent - priorExtent;
        _scrollController.jumpTo(priorOffset + delta);
      });
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ loadOlder failed: $e');
    } finally {
      if (mounted) setState(() => _loadingOlder = false);
    }
  }

  // C4: Realtime Auto-Reconnect mit Exponential Backoff
  Timer? _realtimeRetryTimer;
  int _realtimeRetryCount = 0;

  // ═══════════════════════════════════════════════════════════
  // 🆕 NEUE FEATURES - WEBRTC, TYPING, REACTIONS, SWIPE (ENERGIE)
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
                      backgroundColor:
                          const Color(0xFF9B51E0).withValues(alpha: 0.25),
                      child: Text(
                        users[i].isNotEmpty ? users[i][0].toUpperCase() : '?',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF9B51E0),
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
              const BouncingDotsBubble(color: Color(0xFF9B51E0)),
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

  DateTime? _lastTypingBroadcast;

  // 😀 EMOJI REACTIONS
  // 🛠️ MESSAGE OPTIONS (EDIT/DELETE)
  Future<void> _showMessageOptions(
      BuildContext context, Map<String, dynamic> msg) async {
    final isOwnMessage = msg['username'] == _username;

    // ✅ SECURE: Check admin status from Backend Role (EXACT Dashboard Match!)
    final storage = StorageService();
    final profile = storage.getEnergieProfile();
    final backendRole = profile?.role; // 'root_admin', 'admin', or 'user'

    // v103: Migration weg von AdminPermissions zu AppRoles.
    final isAdmin = AppRoles.canViewModTools(backendRole);
    final adminBadge = AppRoles.getBadgeEmoji(backendRole);
    final canDeleteAny = AppRoles.canDeleteMessages(backendRole);
    final canBan = AppRoles.canBanUsers(backendRole);

    await showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle Bar
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Colors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Options
            if (isOwnMessage) ...[
              ListTile(
                leading: const Icon(Icons.edit, color: Color(0xFF9B51E0)),
                title: const Text(
                  'Bearbeiten',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _startEditingMessage(msg);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text(
                  'Löschen',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _deleteMessage(msg);
                },
              ),
            ],
            ListTile(
              leading: const Icon(Icons.reply, color: Color(0xFF9B51E0)),
              title: const Text(
                'Antworten',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                _replyToMessage(msg);
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_reaction, color: Color(0xFF9B51E0)),
              title: const Text(
                'Reaktion hinzufügen',
                style: TextStyle(color: Colors.white),
              ),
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
              const Divider(color: Color(0xFF9B51E0)),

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
                  leading: const Icon(Icons.flag, color: Color(0xFF9B51E0)),
                  title: const Text('Inhalt melden',
                      style: TextStyle(color: Color(0xFF9B51E0))),
                  onTap: () {
                    Navigator.pop(context);
                    _showFlagDialog(msg);
                  },
                ),

              // ADMIN: Ban/Mute User
              if (canBan && !isOwnMessage)
                ListTile(
                  leading:
                      const Icon(Icons.volume_off, color: Color(0xFF9B51E0)),
                  title: Text('User sperren $adminBadge',
                      style: const TextStyle(color: Color(0xFF9B51E0))),
                  onTap: () {
                    Navigator.pop(context);
                    _showMuteDialog(msg, canBan);
                  },
                ),

              // ADMIN: Pin/Unpin Message (E2)
              ListTile(
                leading: const Icon(Icons.push_pin_rounded,
                    color: Color(0xFF9B51E0)),
                title: Text('Nachricht anpinnen $adminBadge',
                    style: const TextStyle(color: Color(0xFF9B51E0))),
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
                        ok ? const Color(0xFF7C4DFF) : Colors.red.shade700,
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
        } else {
          userList.add(_username);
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

    // Server-Update im Hintergrund (fire-and-forget)
    final messageId =
        msg['id']?.toString() ?? msg['message_id']?.toString() ?? '';
    if (messageId.isNotEmpty) {
      _api
          .editChatMessage(
        roomId: _fullRoomId,
        messageId: messageId,
        userId: _userId,
        username: _username,
        newMessage: newContent,
        realm: 'energie',
      )
          .then((_) {
        if (kDebugMode) debugPrint('✅ Energie Edit gespeichert');
      }).catchError((e) {
        if (kDebugMode) {
          debugPrint('⚠️ Energie Edit server error (optimistic bleibt): $e');
        }
      });
    }
  }

  // 🗑️ MESSAGE DELETE

  // 🔍 MESSAGE SEARCH
  void _toggleSearch() {
    if (mounted) {
      setState(() {
        _showSearch = !_showSearch;
        if (!_showSearch) {
          // Reset search when closing
          FocusScope.of(context).unfocus();
        }
      });
    }
  }

  void _jumpToMessage(Map<String, dynamic> msg) {
    // Find message index
    final msgId = msg['id']?.toString() ?? '';
    final index = _messages.indexWhere((m) => m['id']?.toString() == msgId);
    if (index == -1) return;

    // Scroll to message (approximate)
    final scrollPosition = index * 80.0; // Approximate message height
    _scrollController.animateTo(
      scrollPosition,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );

    // ✅ Highlight message briefly
    if (mounted && msgId.isNotEmpty) {
      setState(() => _replyToMessageData = msg); // Use as highlight indicator
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _replyToMessageData = null);
      });
    }
  }

  Widget _buildMessageWithReactions(Map<String, dynamic> msg) {
    final messageId =
        msg['id']?.toString() ?? msg['timestamp']?.toString() ?? '';
    final isEditing = _editingMessageId == messageId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ✏️ EDIT MODE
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
            // Long Press = Message Options (Edit/Delete/Reply/React)
            onLongPress: () => _showMessageOptions(context, msg),
            // Double Tap = Quick Reaction (❤️)
            onDoubleTap: () => _addReaction(msg, '❤️'),
            child: _buildEnhancedMessageBubble(msg),
          ),

        // 😀 NEW: Unified Reactions Widget
        if (!isEditing)
          Padding(
            padding: const EdgeInsets.only(left: 60, top: 4),
            child: MessageReactionsWidget(
              message: msg,
              onReact: (emoji) => _addReaction(msg, emoji),
              currentUsername: _username,
            ),
          ),
        // ✨ Batch-3.1: Link-Preview-Karte unter Nachrichten mit URL
        if (!isEditing) _buildLinkPreviewRow(msg),
        // ✨ Batch-2.3: „Gelesen von N" Haken nur für eigene Nachrichten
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
        accent: const Color(0xFF7C4DFF),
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
                world: WBWorld.energie,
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
            border: const WBInsetBorder(),
            focusedBorder: const WBInsetBorder(
              borderSide: BorderSide(color: Color(0xFF9B51E0), width: 2),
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
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9B51E0)),
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Speichern'),
          ),
        ],
      ),
    );

    if (newText != null &&
        newText.trim().isNotEmpty &&
        newText != msg['message']) {
      final msgId = (msg['message_id'] ?? msg['id']).toString();
      final trimmed = newText.trim();
      final original = Map<String, dynamic>.from(msg);

      // Optimistic local update (Realtime UPDATE bestätigt später).
      if (mounted) {
        setState(() {
          final idx = _messages.indexWhere((m) =>
              (m['id']?.toString() ?? m['message_id']?.toString()) == msgId);
          if (idx >= 0) {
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
          realm: 'energie',
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Nachricht bearbeitet'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        // Rollback bei Fehler.
        if (mounted) {
          setState(() {
            final idx = _messages.indexWhere((m) =>
                (m['id']?.toString() ?? m['message_id']?.toString()) == msgId);
            if (idx >= 0) _messages[idx] = original;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text('❌ Etwas ist schiefgelaufen. Bitte erneut versuchen.'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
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

      // Pending-Nachrichten haben noch keine Server-ID — direkt aus
      // Offline-Queue entfernen statt Worker-Delete aufzurufen.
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
        } catch (_) {
          // Silent — wenn Queue-Delete fehlt, ist lokal entfernen genug
        }
        return;
      }

      try {
        await _api.deleteChatMessage(
          roomId: _fullRoomId,
          messageId: msgId,
          userId: _userId,
          username: _username,
          realm: 'energie',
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

  // Feature #22: room info preview on long-press room chip
  void _showRoomPreview(String roomId, Map room) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const WBSlabShape(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              WBEmojiIcon(room['icon'] ?? '💬', size: 48),
              const SizedBox(height: 10),
              Text(
                room['name'] ?? roomId,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              if (room['description'] != null) ...[
                const SizedBox(height: 8),
                Text(
                  room['description'].toString(),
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
                      backgroundColor: const Color(0xFF9B51E0),
                      foregroundColor: Colors.white,
                      shape:
                          WBSlabShape(borderRadius: BorderRadius.circular(12)),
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
      backgroundColor: const Color(0xFF1A1A2E),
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
                            final sendAt = DateTime.now().add(delays[i]);
                            setState(() {
                              _scheduledMessages.add((sendAt, text));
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
                              backgroundColor: const Color(0xFF9B51E0),
                              duration: const Duration(seconds: 2),
                            ));
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: WBBoxDecoration(
                              world: WBWorld.energie,
                              color: const Color(0xFF9B51E0)
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: const Color(0xFF9B51E0)
                                      .withValues(alpha: 0.4)),
                            ),
                            child: Text(labels[i],
                                style: const TextStyle(
                                    color: Color(0xFF9B51E0),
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

  // 🆕 ENHANCED MESSAGE BUBBLE (Modern Design - ENERGIE Purple)
  Widget _buildEnhancedMessageBubble(Map<String, dynamic> msg) {
    // ✅ isOwn: vergleiche userId (camelCase und snake_case) + username als Fallback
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
                  accent: const Color(0xFF9B51E0),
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
                  backgroundColor:
                      const Color(0xFF9B51E0).withValues(alpha: 0.2),
                  child: Text(
                    msg['avatar']?.toString() ??
                        msg['avatar_emoji']?.toString() ??
                        msg['avatarEmoji']?.toString() ??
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
                  world: WBWorld.energie,
                  gradient: isOwn
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFA855F7), Color(0xFF7E22CE)],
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
                        color: const Color(0xFFA855F7).withValues(alpha: 0.30),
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
                            color: Color(0xFFBB86FC),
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
                        color: const Color(0xFF9B51E0),
                      ),

                    // 🎤 VOICE MESSAGE or 📷 IMAGE or 💬 TEXT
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
                        accentColor: const Color(0xFF9B51E0),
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
                            accentColor: const Color(0xFF9B51E0),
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
                                  color: const Color(0xFF2A2A3E),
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
                          Icon(
                            Icons.done_all,
                            size: 14,
                            color: msg['read'] == true
                                ? Colors.blue
                                : Colors.white.withValues(alpha: 0.6),
                          ),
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
      builder: (context) => WBAlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('Inhalt melden',
            style: TextStyle(color: Color(0xFF9B51E0))),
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
                await moderation.flagContent(
                  world: 'energie',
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
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9B51E0)),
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
          _messages
              .removeWhere((m) => (m['id'] ?? m['message_id']) == messageId);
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
          realm: 'energie',
          isAdmin: true,
        )
            .then((_) {
          if (kDebugMode) debugPrint('✅ Admin-Delete gespeichert');
        }).catchError((e) {
          if (kDebugMode) debugPrint('⚠️ Admin-Delete server error: $e');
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
          backgroundColor: const Color(0xFF1A1A2E),
          title: const Text('User sperren',
              style: TextStyle(color: Color(0xFF9B51E0))),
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
                      activeColor: const Color(0xFF9B51E0),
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
                      'energie_${msg['username']}'; // Construct user_id
                  final moderation = ModerationService();

                  await moderation.muteUser(
                    world: 'energie',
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
                backgroundColor: muteType == 'permanent'
                    ? Colors.red
                    : const Color(0xFF9B51E0),
              ),
              child: const Text('Sperren'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatSync(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
