// GENERATED SPLIT (TEIL 1B): part of world_admin_dashboard library.
// No logic changes -- structural extraction only.
part of '../world_admin_dashboard.dart';

// ═════════════════════════════════════════════════════════════════════════════
// TAB 3 – CHAT-MODERATION
// ═════════════════════════════════════════════════════════════════════════════
class _ChatModerationTab extends StatefulWidget {
  final String world;
  final AdminState admin;
  final Color accent, accentBright;

  /// Sample rows for preview pictures; nothing is loaded then.
  final List<Map<String, dynamic>>? sample;
  const _ChatModerationTab(
      {required this.world,
      required this.admin,
      required this.accent,
      required this.accentBright,
      this.sample});
  @override
  State<_ChatModerationTab> createState() => _ChatModerationTabState();
}

class _ChatModerationTabState extends State<_ChatModerationTab> {
  List<String> _rooms = [];
  String _selectedRoom = '';
  List<Map<String, dynamic>> _messages = [];
  bool _loadingMsgs = false;
  bool _loadingOlder = false;
  bool _hasMore = false;
  int _turn = 0; // answers of an older room or search are dropped
  final _search = TextEditingController();
  Timer? _typing;
  bool _autoRefresh = true;
  final _api = CloudflareApiService();
  Timer? _pollTimer;

  /// One room per world.
  static const List<String> _worldRooms = [
    'materie-allgemein',
    'energie-allgemein',
    'ursprung-allgemein',
    'vorhang-allgemein',
  ];

  @override
  void initState() {
    super.initState();
    _loadRooms();
    _pollTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (_autoRefresh && widget.sample == null) _loadMessages(quiet: true);
    });
  }

  @override
  void didUpdateWidget(covariant _ChatModerationTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.world != widget.world) {
      _loadRooms();
    }
  }

  void _loadRooms() {
    final own = '${widget.world}-allgemein';
    setState(() {
      _rooms = _worldRooms;
      _selectedRoom = _worldRooms.contains(own) ? own : _worldRooms.first;
    });
    _loadMessages();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _typing?.cancel();
    _search.dispose();
    super.dispose();
  }

  String? _msgError;

  /// Newest first. A quiet refresh keeps older messages that were loaded.
  Future<void> _loadMessages({bool quiet = false, bool older = false}) async {
    if (widget.sample != null) {
      _messages = widget.sample!;
      _hasMore = true;
      return;
    }
    if (!mounted || (older && _loadingOlder)) return;
    final turn = quiet || older ? _turn : ++_turn;
    setState(() {
      if (older) {
        _loadingOlder = true;
      } else if (!quiet) {
        _loadingMsgs = true;
      }
    });
    try {
      final page = await AdminDashboardApi.chatMessages(_selectedRoom,
          query: _search.text.trim(),
          before: older && _messages.isNotEmpty
              ? '${_messages.last['created_at']}'
              : null);
      if (!mounted || turn != _turn) return;
      setState(() {
        _msgError = null;
        if (older) {
          _messages = [..._messages, ...page.rows];
          _hasMore = page.hasMore;
          return;
        }
        final ids = {for (final m in page.rows) m['id']};
        final at = _messages.lastIndexWhere((m) => ids.contains(m['id']));
        if (quiet && at >= 0) {
          _messages = [...page.rows, ..._messages.skip(at + 1)];
        } else {
          _messages = page.rows;
          _hasMore = page.hasMore;
        }
      });
    } catch (e) {
      if (kDebugMode) debugPrint('Chat laden: $e');
      if (!mounted || turn != _turn || quiet) return;
      final text = _adminErr(e, what: 'Das Laden der Nachrichten');
      if (older) {
        _snack(text, color: Colors.orange.shade800);
        return;
      }
      // Do not keep showing the previous room's messages as if they were
      // this room's.
      setState(() {
        _messages = [];
        _hasMore = false;
        _msgError = text;
      });
    } finally {
      if (mounted && turn == _turn) {
        setState(() {
          _loadingMsgs = false;
          _loadingOlder = false;
        });
      }
    }
  }

  void _searchChanged(String _) {
    setState(() {});
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 400), _loadMessages);
  }

  void _snack(String msg, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color ?? const Color(0xFF201B18),
      duration: const Duration(seconds: 3),
    ));
  }

  Future<void> _deleteMsg(Map<String, dynamic> msg) async {
    final id = (msg['id'] ?? msg['message_id'] ?? '').toString();
    final username = (msg['username'] ?? 'Unbekannt').toString();
    final content = (msg['content'] ?? msg['message'] ?? '').toString();

    if (id.isEmpty) {
      _snack('❌ Keine Nachrichten-ID vorhanden');
      return;
    }

    final confirmed = await showDialog<bool>(
          context: context,
          builder: (_) => WBAlertDialog(
            backgroundColor: const Color(0xFF201B18),
            shape: WBSlabShape(borderRadius: BorderRadius.circular(20)),
            title: const Text('🗑️ Nachricht löschen',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
            content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Von: @$username',
                      style: TextStyle(
                          color: widget.accent, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: WBBoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      content.length > 100
                          ? '${content.substring(0, 100)}…'
                          : content,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                      'Diese Aktion kann nicht rückgängig gemacht werden.',
                      style: TextStyle(color: Colors.white60, fontSize: 12)),
                ]),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Abbrechen',
                    style: TextStyle(color: Colors.white54)),
              ),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context, true),
                icon: const Icon(Icons.delete_rounded,
                    color: Colors.white, size: 16),
                label: const Text('Löschen',
                    style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: WBSlabShape(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed) return;

    try {
      await _api.deleteChatMessage(
        messageId: id,
        roomId: _selectedRoom,
        userId: (msg['user_id'] ?? msg['userId'] ?? '').toString(),
        username: widget.admin.username ?? 'Weltenbibliothek',
        isAdmin: true,
      );
      _snack('🗑️ Nachricht von $username gelöscht',
          color: Colors.red.shade700);
      _loadMessages();
    } catch (e) {
      _snack('Löschen hat nicht geklappt. Bitte nochmal versuchen.',
          color: Colors.orange.shade800);
    }
  }

  Future<void> _muteSender(Map<String, dynamic> msg) async {
    final userId = (msg['user_id'] ?? msg['userId'] ?? '').toString();
    final username = (msg['username'] ?? 'Unbekannt').toString();
    if (userId.isEmpty) {
      _snack('Zu dieser Nachricht gibt es kein Konto mehr.');
      return;
    }
    final reason = await _askReason(
      context,
      title: '24 Stunden stummschalten?',
      text: '@$username kann 24 Stunden lang in keinem Chat schreiben. Danach '
          'geht es von selbst wieder. Der Grund wird der Person gezeigt.',
      action: 'Stummschalten',
    );
    if (reason == null) return;
    try {
      await AdminDashboardApi.mute(userId, reason: reason, signInId: true);
      _snack('@$username ist für 24 Stunden stumm.',
          color: const Color(0xFF2E6B33));
    } catch (e) {
      _snack(_adminErr(e, what: 'Das Stummschalten'),
          color: Colors.orange.shade800);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      // ── Header mit Auto-Refresh Toggle ───────────────────────────
      Container(
        color: const Color(0xFF100E0C),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
        child: Row(children: [
          Icon(Icons.chat_bubble_rounded, color: widget.accent, size: 16),
          const SizedBox(width: 8),
          Text('${_messages.length} Nachrichten',
              style: TextStyle(
                  color: widget.accentBright,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
          const Spacer(),
          // Auto-refresh toggle
          Row(children: [
            const Text('Von selbst neu laden',
                style: TextStyle(color: Colors.white60, fontSize: 12)),
            const SizedBox(width: 4),
            Switch(
              value: _autoRefresh,
              onChanged: (v) => setState(() => _autoRefresh = v),
              activeColor: widget.accent,
              materialTapTargetSize: MaterialTapTargetSize.padded,
            ),
          ]),
          const SizedBox(width: 4),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _loadMessages,
            child: Padding(
                padding: const EdgeInsets.all(10),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: WBBoxDecoration(
                    color: widget.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.refresh_rounded,
                      color: widget.accent, size: 16),
                )),
          ),
        ]),
      ),

      // ── Raum-Auswahl ─────────────────────────────────────────────
      Container(
        color: const Color(0xFF100E0C),
        height: 50,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          itemCount: _rooms.length,
          itemBuilder: (ctx, i) {
            final r = _rooms[i];
            final rawLabel = r.split('-').first;
            final cap = rawLabel[0].toUpperCase() + rawLabel.substring(1);
            final sel = r == _selectedRoom;
            return GestureDetector(
              onTap: () {
                setState(() => _selectedRoom = r);
                _loadMessages();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
                decoration: WBBoxDecoration(
                  color: sel
                      ? widget.accent.withValues(alpha: 0.2)
                      : Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: sel ? widget.accent : Colors.transparent,
                      width: 1.5),
                ),
                alignment: Alignment.center,
                child: Text(cap,
                    style: TextStyle(
                        color: sel ? widget.accentBright : Colors.white54,
                        fontSize: 12,
                        fontWeight: sel ? FontWeight.bold : FontWeight.normal)),
              ),
            );
          },
        ),
      ),

      Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        child: _AdminSearchField(
            controller: _search,
            hint: 'Name oder Wort in diesem Raum suchen',
            onChanged: _searchChanged),
      ),

      // ── Nachrichten ───────────────────────────────────────────────
      Expanded(
        child: _loadingMsgs && _messages.isEmpty
            ? const WBListLoading()
            : RefreshIndicator(
                onRefresh: _loadMessages,
                color: widget.accent,
                child: _messages.isEmpty
                    // Scrollable so pull-to-refresh really works.
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 80),
                          _EmptyHint(_msgError ??
                              (_search.text.trim().isEmpty
                                  ? 'Keine Nachrichten in diesem Raum.\n'
                                      'Zum Aktualisieren nach unten ziehen.'
                                  : 'Dazu gibt es hier keine Nachricht.')),
                        ],
                      )
                    : ListView.builder(
                        reverse: true,
                        itemCount: _messages.length + (_hasMore ? 1 : 0),
                        itemBuilder: (ctx, i) {
                          if (i == _messages.length) {
                            return _OlderButton(
                                busy: _loadingOlder,
                                onTap: () => _loadMessages(older: true));
                          }
                          final msg = _messages[i];
                          return _ChatMsgTile(
                            msg: msg,
                            accent: widget.accent,
                            accentBright: widget.accentBright,
                            onDelete: () => _deleteMsg(msg),
                            onMute: () => _muteSender(msg),
                          );
                        },
                      ),
              ),
      ),
    ]);
  }
}
