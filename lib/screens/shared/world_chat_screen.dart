// The one chat room of Ursprung and Vorhang.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:weltenbibliothek/widgets/wb/wb_world_home.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show RealtimeChannel;

import '../../services/cloudflare_api_service.dart';
import '../../services/storage_service.dart';
import '../../services/supabase_service.dart';
import '../../services/user_service.dart';
import '../../widgets/chat/chat_tools.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/live/live_card.dart';
import '../../widgets/live/live_picture.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../widgets/wb/wb_emoji_icon.dart';
// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

const _kBg = Color(0xFF090705);
const _kSurface = Color(0xFF0E0A08);

// ---------------------------------------------------------------------------
// Widget
// ---------------------------------------------------------------------------

class WorldChatScreen extends StatefulWidget {
  const WorldChatScreen({super.key, required this.world, required this.accent});

  final WBWorld world;
  final Color accent;

  @override
  State<WorldChatScreen> createState() => _WorldChatScreenState();
}

class _WorldChatScreenState extends State<WorldChatScreen> {
  final CloudflareApiService _api = CloudflareApiService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _inputFocusNode = FocusNode();

  Color get _accent => widget.accent;
  String get _world => widget.world.name;
  String get _fullRoomId => '$_world-allgemein';

  // Profile
  String _username = '';
  String _userId = '';
  String _avatarEmoji = '🌿';
  String? _avatarUrl;

  // State
  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;
  bool _isSending = false;
  String? _errorMessage;

  RealtimeChannel? _realtimeChannel;
  Timer? _realtimeRetryTimer;
  int _realtimeRetryCount = 0;

  @override
  void initState() {
    super.initState();
    _userId = supabase.auth.currentUser?.id ?? UserService.getCurrentUserId();
    _loadProfile();
    _subscribeToRoom(_fullRoomId);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadMessages();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _inputFocusNode.dispose();
    _realtimeChannel?.unsubscribe();
    _realtimeChannel = null;
    _realtimeRetryTimer?.cancel();
    _realtimeRetryTimer = null;
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Profile
  // ---------------------------------------------------------------------------

  void _loadProfile() {
    final storage = StorageService();
    final ep = storage.getEnergieProfile();
    final mp = storage.getMaterieProfile();
    final profile = ep ?? mp;
    if (profile != null) {
      setState(() {
        _username = ep?.username ?? mp?.username ?? '';
        _avatarEmoji = ep?.avatarEmoji ?? mp?.avatarEmoji ?? '🌿';
        _avatarUrl = ep?.avatarUrl ?? mp?.avatarUrl;
        _userId =
            supabase.auth.currentUser?.id ?? UserService.getCurrentUserId();
      });
    } else {
      _userId = UserService.getCurrentUserId();
    }
  }

  // ---------------------------------------------------------------------------
  // Realtime
  // ---------------------------------------------------------------------------

  void _subscribeToRoom(String roomId) {
    _realtimeChannel?.unsubscribe();
    _realtimeChannel = SupabaseChatService.instance.subscribeToRoom(
      roomId,
      onMessage: (newMsg) {
        if (!mounted) return;
        final msgRoom = newMsg['room_id']?.toString();
        if (msgRoom != null && msgRoom != _fullRoomId) return;
        final newId = newMsg['id']?.toString();
        final exists = _messages.any((m) => m['id']?.toString() == newId);
        if (!exists) {
          setState(() => _messages.add(newMsg));
          _scrollToBottom();
        }
      },
      onUpdate: (updated) {
        if (!mounted) return;
        final id = updated['id']?.toString();
        if (id == null) return;
        if (updated['is_deleted'] == true) {
          setState(
              () => _messages.removeWhere((m) => m['id']?.toString() == id));
          return;
        }
        final idx = _messages.indexWhere((m) => m['id']?.toString() == id);
        if (idx >= 0) {
          setState(() => _messages[idx] = {..._messages[idx], ...updated});
        }
      },
      onDelete: (messageId) {
        if (!mounted) return;
        setState(() =>
            _messages.removeWhere((m) => m['id']?.toString() == messageId));
      },
      onSubscribed: () {
        _realtimeRetryCount = 0;
        _realtimeRetryTimer?.cancel();
      },
      onError: (e) {
        _scheduleRealtimeReconnect(roomId);
      },
    );
  }

  void _scheduleRealtimeReconnect(String roomId) {
    if (!mounted || roomId != _fullRoomId) return;
    if (_realtimeRetryCount >= 6) return;
    _realtimeRetryTimer?.cancel();
    final delays = [2, 5, 10, 20, 40, 60];
    final delaySec = delays[_realtimeRetryCount.clamp(0, delays.length - 1)];
    _realtimeRetryCount++;
    _realtimeRetryTimer = Timer(Duration(seconds: delaySec), () {
      if (!mounted || roomId != _fullRoomId) return;
      _subscribeToRoom(roomId);
    });
  }

  // ---------------------------------------------------------------------------
  // Load Messages
  // ---------------------------------------------------------------------------

  Future<void> _loadMessages({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }
    try {
      final messages = await _api
          .getChatMessages(_fullRoomId, realm: _world, limit: 50)
          .timeout(const Duration(seconds: 15));
      if (mounted) {
        setState(() {
          _messages = messages;
          _isLoading = false;
          _errorMessage = null;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString();
        });
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Send Message
  // ---------------------------------------------------------------------------

  Future<void> _useTool() async {
    final text = await pickChatTool(context, _world, _accent);
    if (text != null && mounted) await _sendMessage(text);
  }

  /// Sends [tool] or, without one, the text of the input.
  Future<void> _sendMessage([String? tool]) async {
    if (_isSending) return;
    final text = tool ?? _messageController.text.trim();
    if (text.isEmpty) return;

    if (_username.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bitte zuerst ein Profil anlegen.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    _isSending = true;
    try {
      final serverMsg = await _api.sendChatMessage(
        roomId: _fullRoomId,
        realm: _world,
        userId: _userId,
        username: _username,
        message: text,
        avatarEmoji: _avatarEmoji,
        avatarUrl: _avatarUrl,
      );
      if (tool == null) _messageController.clear();
      if (mounted) {
        setState(() {
          final exists = _messages.any((m) => m['id'] == serverMsg['id']);
          if (!exists) _messages.add(serverMsg);
        });
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Senden fehlgeschlagen. Bitte erneut versuchen.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      _isSending = false;
    }
  }

  // ---------------------------------------------------------------------------
  // Scroll
  // ---------------------------------------------------------------------------

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: widget.world,
      backgroundColor: _kBg,
      appBar: WBGlassAppBar(
        title: 'Chat',
        world: widget.world,
      ),
      body: Column(
        children: [
          LiveCard(world: _world, accent: _accent),

          // Messages
          Expanded(
            child: LivePicture.room(
              _world,
              shade: 0.78,
              child: _buildMessageList(),
            ),
          ),

          // Input
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    if (_isLoading) {
      return WBLoading(world: widget.world);
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.orange, size: 40),
            const SizedBox(height: 12),
            const Text(
              'Fehler beim Laden',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _loadMessages,
              child: Text(
                'Erneut versuchen',
                style: TextStyle(color: _accent),
              ),
            ),
          ],
        ),
      );
    }

    if (_messages.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Noch keine Nachrichten.\n'
            'Schreib etwas oder tippe unten auf Werkzeuge.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: _accent,
      backgroundColor: _kSurface,
      onRefresh: _loadMessages,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _messages.length,
        itemBuilder: (context, index) {
          return _buildMessageBubble(_messages[index]);
        },
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> msg) {
    final msgUsername = msg['username']?.toString() ?? '';
    final isOwn = msgUsername.isNotEmpty && msgUsername == _username;
    final content = (msg['message'] ?? msg['content'] ?? '').toString();
    final createdAt = msg['created_at']?.toString() ?? '';

    String? timeLabel;
    if (createdAt.isNotEmpty) {
      final dt = DateTime.tryParse(createdAt)?.toLocal();
      if (dt != null) {
        final h = dt.hour.toString().padLeft(2, '0');
        final m = dt.minute.toString().padLeft(2, '0');
        timeLabel = '$h:$m';
      }
    }

    final emojiRaw = msg['avatar_emoji']?.toString() ?? '';
    final avatarEmoji = emojiRaw.isNotEmpty ? emojiRaw : '🌿';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
        world: widget.world,
        color:
            isOwn ? _accent.withValues(alpha: 0.15) : const Color(0xFF130E0B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isOwn
              ? _accent.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            isOwn ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment:
                isOwn ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              if (!isOwn) ...[
                WBEmojiIcon(avatarEmoji, size: 14),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: PlainText(
                  msgUsername.isNotEmpty ? msgUsername : 'Unbekannt',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _accent,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (timeLabel != null) ...[
                const SizedBox(width: 8),
                Text(
                  timeLabel,
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 14,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          chatToolCard(msg, _world, _accent) ??
              PlainText(
                content,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        8,
        12,
        8 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: _kSurface,
        border: Border(
          top: BorderSide(
            color: _accent.withValues(alpha: 0.15),
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Werkzeuge',
            onPressed: _useTool,
            icon: Icon(Icons.apps_rounded, color: _accent),
          ),
          Expanded(
            child: Container(
              decoration: WBBoxDecoration(
                world: widget.world,
                color: _kBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: _accent.withValues(alpha: 0.2),
                ),
              ),
              child: TextField(
                controller: _messageController,
                focusNode: _inputFocusNode,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                maxLines: 4,
                minLines: 1,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Nachricht',
                  hintStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.3),
                    fontSize: 14,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  border: InputBorder.none,
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _isSending ? null : () => _sendMessage(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _isSending
                    ? _accent.withValues(alpha: 0.3)
                    : _accent.withValues(alpha: 0.8),
                shape: BoxShape.circle,
              ),
              child: _isSending
                  ? const Padding(
                      padding: EdgeInsets.all(10),
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
