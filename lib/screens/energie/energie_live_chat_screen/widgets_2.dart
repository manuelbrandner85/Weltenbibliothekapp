// setState is called from an extension of the same State class.
// ignore_for_file: invalid_use_of_protected_member
part of '../energie_live_chat_screen.dart';

extension _Widgets2 on _EnergieLiveChatScreenState {
  /// Telegram-Style Attach-Menü: Bild / Mood / Avatar hinter "+"-Button.
  /// Spart horizontal Platz im Input, damit der Hint-Text nicht mehr umbricht.
  void _showAttachmentSheet() {
    FocusScope.of(context).unfocus();
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF161319),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _attachOption(
                    icon: Icons.image,
                    label: 'Bild',
                    color: const Color(0xFF9B51E0),
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickAndUploadImage();
                    },
                  ),
                  _attachOption(
                    icon: Icons.mood,
                    label: 'Stimmung',
                    color: const Color(0xFFBB86FC),
                    onTap: () {
                      Navigator.pop(ctx);
                      if (mounted) {
                        setState(() => _showMoodPicker = !_showMoodPicker);
                      }
                    },
                  ),
                  _attachOption(
                    icon: Icons.face,
                    label: 'Avatar',
                    color: const Color(0xFF6A5ACD),
                    onTap: () {
                      Navigator.pop(ctx);
                      _showAvatarPicker();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _attachOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // ✨ Batch-1: Emoji-Insert an aktueller Caret-Position.
  void _insertEmoji(String emoji) {
    final text = _messageController.text;
    final sel = _messageController.selection;
    final insertAt = sel.isValid ? sel.start : text.length;
    final newText =
        text.replaceRange(insertAt, sel.isValid ? sel.end : text.length, emoji);
    _messageController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: insertAt + emoji.length),
    );
  }

  // 📜 Scroll to bottom helper (unconditional — für Send-Action & Room-Wechsel)
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
    if (mounted) {
      setState(() {
        _isAtBottom = true;
        _newMessagesCount = 0;
      });
    }
    // ✨ Batch-2.3: User sieht das Ende → Receipt bumpen.
    _markRoomRead();
  }

  // ✨ Batch-1: Nur scrollen wenn User ohnehin am Ende ist, sonst Counter erhöhen.
  void _scrollToBottomIfAtEnd() {
    if (_isAtBottom) {
      _scrollToBottom();
    }
  }

  // ✨ Batch-1: Scroll-Listener — trackt at-bottom + triggert Pagination oben.
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    final distFromBottom = pos.maxScrollExtent - pos.pixels;
    final nowAtBottom = distFromBottom < 80;
    if (nowAtBottom != _isAtBottom) {
      setState(() {
        _isAtBottom = nowAtBottom;
        if (nowAtBottom) _newMessagesCount = 0;
      });
    }
    // Am oberen Ende → ältere Nachrichten laden (Pagination).
    if (pos.pixels <= 120 &&
        _hasMoreOlder &&
        !_loadingOlder &&
        _messages.isNotEmpty) {
      _loadOlderMessages();
    }
  }

  // 🔴 SUPABASE REALTIME: Subscribe to live chat updates
  void _subscribeToRoom(String roomId) {
    _realtimeChannel?.unsubscribe();
    _reconnecting = true;
    _realtimeChannel = SupabaseChatService.instance.subscribeToRoom(
      roomId,
      onMessage: (newMsg) {
        if (!mounted) return;
        // Raum-Wechsel-Guard: Events die noch vom alten Raum kommen ignorieren
        final msgRoom = newMsg['room_id']?.toString();
        if (msgRoom != null && msgRoom != _fullRoomId) return;
        if (_reconnecting) {
          setState(() => _reconnecting = false);
        }
        // Primärer Check via ID; sekundärer Check via username+content+Zeit
        // fängt den Race-Condition-Fall ab wo Realtime vor Server-Antwort ankommt.
        final newId = newMsg['id']?.toString();
        final newContent =
            (newMsg['message'] ?? newMsg['content'] ?? '').toString();
        final newUser = newMsg['username']?.toString() ?? '';
        final newCreated = newMsg['created_at']?.toString() ?? '';
        final exists = _messages.any((m) {
          if (newId != null && m['id']?.toString() == newId) return true;
          final mContent = (m['message'] ?? m['content'] ?? '').toString();
          final mUser = m['username']?.toString() ?? '';
          final mCreated = m['created_at']?.toString() ?? '';
          return mUser == newUser &&
              mContent == newContent &&
              mCreated.isNotEmpty &&
              newCreated.isNotEmpty &&
              (mCreated == newCreated ||
                  (DateTime.tryParse(mCreated) != null &&
                      DateTime.tryParse(newCreated) != null &&
                      DateTime.parse(mCreated)
                              .difference(DateTime.parse(newCreated))
                              .inSeconds
                              .abs() <
                          2));
        });
        if (!exists) {
          final isOwn = (newMsg['username']?.toString() == _username) ||
              (newMsg['user_id']?.toString() == _userId);
          setState(() {
            _messages.add(newMsg);
            if (!_isAtBottom && !isOwn) _newMessagesCount++;
          });
          if (!isOwn) {
            HapticFeedbackService().messageReceived();
            final text =
                (newMsg['message'] ?? newMsg['content'] ?? '').toString();
            if (_username.isNotEmpty &&
                MentionNotificationService.containsMention(text, _username)) {
              MentionNotificationService.instance.notifyMention(
                fromUsername: (newMsg['username'] ?? 'Unbekannt').toString(),
                roomLabel: _rooms[_selectedRoom]?['name']?.toString() ?? 'Chat',
                snippet: text.length > 80 ? '${text.substring(0, 77)}…' : text,
              );
            }
            // Feature #17: Smart-Replies nur regenerieren wenn der User sie
            // GERADE NICHT angetippt hat — flackerten vorher pro Fremd-Msg.
            // Bundle 5.6: Lass die alte Liste stehen wenn _replyingTo aktiv
            // ist oder Input-Feld fokussiert.
            if (mounted && _replyingTo == null && !_inputFocusNode.hasFocus) {
              setState(() => _smartReplies =
                  _EnergieLiveChatScreenState._generateSmartReplies(text));
            }
          }
          _scrollToBottomIfAtEnd();
        }
      },
      onUpdate: (updatedMsg) {
        if (!mounted) return;
        final id = updatedMsg['id']?.toString();
        if (id == null) return;
        // Soft-Delete: is_deleted=true → aus lokaler Liste entfernen
        if (updatedMsg['is_deleted'] == true) {
          setState(
              () => _messages.removeWhere((m) => m['id']?.toString() == id));
          return;
        }
        final idx = _messages.indexWhere((m) => m['id']?.toString() == id);
        if (idx >= 0) {
          setState(() {
            _messages[idx] = {..._messages[idx], ...updatedMsg};
          });
        }
      },
      onDelete: (messageId) {
        if (!mounted) return;
        setState(() {
          _messages.removeWhere((m) => m['id']?.toString() == messageId);
        });
      },
      onSubscribed: () {
        _realtimeRetryCount = 0;
        _realtimeRetryTimer?.cancel();
        if (mounted && _reconnecting) {
          setState(() => _reconnecting = false);
        }
      },
      onError: (e) {
        if (kDebugMode) debugPrint('⚠️ Realtime error: $e');
        if (mounted && !_reconnecting) {
          setState(() => _reconnecting = true);
        }
        _scheduleRealtimeReconnect(roomId);
      },
      onTyping: (userId, username, isTyping) {
        if (!mounted || userId == _userId) return;
        if (isTyping) {
          _typingService.startTyping(_selectedRoom, username);
        } else {
          _typingService.stopTyping(_selectedRoom, username);
        }
      },
    );
    if (kDebugMode) {
      debugPrint('🔴 [Energie Realtime] Subscribed to room: $roomId');
    }
  }

  void _scheduleRealtimeReconnect(String roomId) {
    if (!mounted || roomId != _fullRoomId) return;
    if (_realtimeRetryCount >= 6) return;
    _realtimeRetryTimer?.cancel();
    final delays = [2, 5, 10, 20, 40, 60];
    final delaySec = delays[_realtimeRetryCount.clamp(0, delays.length - 1)];
    _realtimeRetryCount++;
    if (kDebugMode) {
      debugPrint('🔁 [Realtime] Retry $_realtimeRetryCount in ${delaySec}s');
    }
    _realtimeRetryTimer = Timer(Duration(seconds: delaySec), () {
      if (!mounted || roomId != _fullRoomId) return;
      _subscribeToRoom(roomId);
    });
  }

  // ✅ PROFIL-WARNUNG als Popup mit Navigation
  void _showProfileRequiredDialog() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => WBAlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
            SizedBox(width: 12),
            Text('Profil benötigt'),
          ],
        ),
        content: const Text(
          'Um den Chat nutzen zu können, musst du zuerst ein Profil erstellen.\n\n'
          'Erstelle dein Profil in der Energie- oder Materie-Welt.',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Abbrechen'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(dialogContext);
              // ✅ FIXED: await → nach Rückkehr Profil sofort neu laden
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const ProfileEditorScreen(world: 'energie'),
                ),
              );
              // Profil neu laden nachdem User zurückkehrt
              if (mounted) _loadUserData();
            },
            icon: const Icon(Icons.person_add),
            label: const Text('Profil erstellen'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7E57C2), // Energie purple
            ),
          ),
        ],
      ),
    );
  }

  void _sendTypingIndicator() {
    _typingTimer?.cancel();

    // C3: Debounce — Broadcast nur alle 1.5s, nicht pro Tastenanschlag.
    // Spart 80%+ Realtime-Broadcasts ohne UX-Verlust (Indicator hält 3s).
    final now = DateTime.now();
    if (_lastTypingBroadcast == null ||
        now.difference(_lastTypingBroadcast!) >
            const Duration(milliseconds: 1500)) {
      _typingService.startTyping(_selectedRoom, _username);
      SupabaseChatService.instance.sendTypingIndicator(
        roomId: _fullRoomId,
        userId: _userId,
        username: _username,
        isTyping: true,
      );
      _lastTypingBroadcast = now;
    }

    // Stop nach 3s — bleibt unverändert
    _typingTimer = Timer(const Duration(seconds: 3), () {
      _typingService.stopTyping(_selectedRoom, _username);
      SupabaseChatService.instance.sendTypingIndicator(
        roomId: _fullRoomId,
        userId: _userId,
        username: _username,
        isTyping: false,
      );
      _lastTypingBroadcast = null;
    });
  }

  void _cancelEditingMessage() {
    if (mounted) {
      setState(() {
        _editingMessageId = null;
      });
    }
  }

  // Feature #21: programmatic room switch (also called from swipe gesture)
  Future<void> _switchToRoom(String roomId) async {
    if (roomId == _selectedRoom || !mounted) return;
    HapticFeedback.selectionClick();
    ChatDraftService.instance.set(_fullRoomId, _messageController.text);
    RecentRoomsService.instance.touch('energie', roomId);
    setState(() {
      _selectedRoom = roomId;
      _messages.clear();
      _isLoading = true;
      _hasMoreOlder = true;
      _newMessagesCount = 0;
      _isAtBottom = true;
    });
    _messageController.text = ChatDraftService.instance.get(_fullRoomId);
    // Ungelesen-Separator für neuen Raum laden, dann markSeen
    UnreadTrackerService.instance.lastSeen(roomId).then((t) {
      if (mounted) setState(() => _unreadSeparatorTime = t);
    });
    UnreadTrackerService.instance.markSeen(_fullRoomId);
    // Voice-Service-switchRoom entfällt — LiveKit nutzt eigene Room-Logik.
    await _refreshPresence();
    await ReadReceiptService.instance.watchRoom(_fullRoomId);
    await _markRoomRead();
    _subscribeToRoom(_fullRoomId);
    await _loadMessages();
  }

  // Feature #24: Mentions inbox — all session messages containing @username
  void _showMentionsInbox() {
    final mentions = _messages.where((m) {
      final text = (m['message'] ?? m['content'] ?? '').toString();
      return MentionNotificationService.containsMention(text, _username);
    }).toList();
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1922),
      isScrollControlled: true,
      shape: const WBSlabShape(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.55,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        expand: false,
        builder: (_, ctrl) => Column(
          children: [
            const SizedBox(height: 12),
            Container(
                width: 40,
                height: 4,
                decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const Icon(Icons.alternate_email,
                      color: Color(0xFF9B51E0), size: 20),
                  const SizedBox(width: 8),
                  Text('Erwähnungen (${mentions.length})',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Divider(color: Colors.white12),
            Expanded(
              child: mentions.isEmpty
                  ? const Center(
                      child: Text('Keine Erwähnungen in dieser Sitzung',
                          style: TextStyle(color: Colors.grey)))
                  : ListView.builder(
                      controller: ctrl,
                      padding: const EdgeInsets.all(12),
                      itemCount: mentions.length,
                      itemBuilder: (_, i) {
                        final m =
                            mentions[mentions.length - 1 - i]; // newest first
                        final text =
                            (m['message'] ?? m['content'] ?? '').toString();
                        final sender = m['username']?.toString() ?? '?';
                        final ts =
                            _formatTime(m['timestamp'] ?? m['created_at']);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: WBBoxDecoration(
                            world: WBWorld.energie,
                            color:
                                const Color(0xFF9B51E0).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: const Color(0xFF9B51E0)
                                    .withValues(alpha: 0.3)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Text(sender,
                                    style: const TextStyle(
                                        color: Color(0xFF9B51E0),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13)),
                                const Spacer(),
                                Text(ts,
                                    style: const TextStyle(
                                        color: Colors.grey, fontSize: 11)),
                              ]),
                              const SizedBox(height: 4),
                              Text(text,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 13),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmartRepliesRow(Color accentColor) {
    if (_smartReplies.isEmpty || _messageController.text.isNotEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _smartReplies
              .map((reply) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _messageController.text = reply;
                        setState(() => _smartReplies = []);
                        _sendMessage();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                        decoration: WBBoxDecoration(
                          world: WBWorld.energie,
                          color: accentColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: accentColor.withValues(alpha: 0.4)),
                        ),
                        child: Text(reply,
                            style: TextStyle(
                                color: accentColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w500)),
                      ),
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildReplyPreview() {
    if (_replyingTo == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: const Color(0xFF302836),
        borderRadius: BorderRadius.circular(12),
        border: const Border(
          left: BorderSide(
            color: Color(0xFF9B51E0),
            width: 3,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Antwort an ${_replyingTo!['username']}',
                  style: const TextStyle(
                    color: Color(0xFF9B51E0),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _replyingTo!['message']?.toString() ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Antwort abbrechen',
            icon: const Icon(Icons.close, color: Colors.grey),
            onPressed: () {
              if (mounted) {
                setState(() {
                  _replyingTo = null;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  // Feature #14: inline reply quote block inside bubble
  Widget _buildInlineReplyQuote(
      {String? senderName, String? content, required Color color}) {
    final name =
        (senderName ?? '').trim().isEmpty ? 'Nachricht' : senderName!.trim();
    final snippet = (content ?? '').trim();
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(8, 5, 8, 5),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(name,
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700, color: color)),
          if (snippet.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              snippet,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 11, color: Colors.white.withValues(alpha: 0.65)),
            ),
          ],
        ],
      ),
    );
  }

  // Feature #11: date separator chip between days
  Widget _buildDateSeparator(DateTime date, Color color) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final msgDay = DateTime(date.year, date.month, date.day);
    String label;
    if (msgDay == today) {
      label = 'Heute';
    } else if (msgDay == yesterday) {
      label = 'Gestern';
    } else {
      const wd = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
      const mo = [
        'Jan',
        'Feb',
        'Mär',
        'Apr',
        'Mai',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Okt',
        'Nov',
        'Dez'
      ];
      label = '${wd[date.weekday - 1]}, ${date.day}. ${mo[date.month - 1]}.';
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.1))),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Text(
              label,
              style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.1))),
        ],
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ✨ STORIES BAR — Online-User als glühende Avatar-Kreise
  Widget _buildStoriesBar() {
    return ListenableBuilder(
      listenable: PresenceService.instance,
      builder: (_, __) {
        final members = PresenceService.instance.members;
        if (members.isEmpty) return const SizedBox.shrink();
        return Container(
          height: 52,
          color: const Color(0xFF0C0A0D),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            itemCount: members.length,
            itemBuilder: (_, i) {
              final m = members[i];
              final isMe = m.userId == _userId;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _headerAuraCtrl,
                      builder: (_, __) => Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(colors: [
                            const Color(0xFF9B51E0)
                                .withValues(alpha: isMe ? 0.9 : 0.5),
                            const Color(0xFF4A148C)
                                .withValues(alpha: isMe ? 0.7 : 0.3),
                          ]),
                          border: Border.all(
                            color: const Color(0xFF9B51E0).withValues(
                                alpha: 0.5 + _headerAuraCtrl.value * 0.4),
                            width: isMe ? 2.0 : 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF9B51E0).withValues(
                                  alpha: 0.3 + _headerAuraCtrl.value * 0.2),
                              blurRadius: 6,
                            )
                          ],
                        ),
                        child: Center(
                          child: Text(m.avatar.isNotEmpty ? m.avatar : '👤',
                              style: const TextStyle(fontSize: 16)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      isMe
                          ? 'Du'
                          : m.username.length > 6
                              ? '${m.username.substring(0, 5)}…'
                              : m.username,
                      style: TextStyle(
                        color:
                            isMe ? const Color(0xFF9B51E0) : Colors.grey[400],
                        fontSize: 8,
                        fontWeight: isMe ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  // ✨ UPGRADED ROOM SELECTOR — Glassmorphism Chips mit Glow
  Widget _buildRoomSelector() {
    return AnimatedBuilder(
      animation: _headerAuraCtrl,
      builder: (_, __) => Container(
        height: 46,
        decoration: BoxDecoration(
          color: const Color(0xFF100D12),
          border: Border(
            bottom: BorderSide(
              color: const Color(0xFF9B51E0).withValues(alpha: 0.15),
            ),
          ),
        ),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          itemCount: _rooms.length,
          itemBuilder: (_, index) {
            final roomId = _rooms.keys.elementAt(index);
            final room = _rooms[roomId]!;
            final isSelected = roomId == _selectedRoom;
            final chipFullRoomId =
                _EnergieLiveChatScreenState._roomIdMap[roomId] ??
                    'energie-$roomId';
            return GestureDetector(
              onLongPress: () => _showRoomPreview(roomId, room),
              onTap: () async {
                if (roomId != _selectedRoom) {
                  ChatDraftService.instance
                      .set(_fullRoomId, _messageController.text);
                  if (mounted) {
                    RecentRoomsService.instance.touch('energie', roomId);
                    setState(() {
                      _selectedRoom = roomId;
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
                  // Voice-Service-switchRoom entfällt — LiveKit nutzt eigene Room-Logik.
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
                  world: WBWorld.energie,
                  gradient: isSelected
                      ? LinearGradient(colors: [
                          const Color(0xFF4A148C).withValues(alpha: 0.8),
                          const Color(0xFF7B1FA2).withValues(alpha: 0.6),
                        ])
                      : null,
                  color: isSelected ? null : const Color(0xFF100D12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF9B51E0).withValues(
                            alpha: 0.7 + _headerAuraCtrl.value * 0.3)
                        : const Color(0xFF2A1A4A).withValues(alpha: 0.5),
                    width: isSelected ? 1.5 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF9B51E0).withValues(
                                alpha: 0.25 + _headerAuraCtrl.value * 0.15),
                            blurRadius: 12,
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
                        WBEmojiIcon(room['icon'] ?? '💬',
                            size: isSelected ? 16 : 14),
                        const SizedBox(width: 5),
                        Text(
                          (room['name'] as String)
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
          },
        ),
      ),
    );
  }

  // ✨ ROOM VIBE BANNER — Raumstimmung als kompakte Mood-Anzeige
  Widget _buildRoomVibeBanner() {
    const moods = ['🧘', '💫', '🔮', '✨', '🌙', '💜', '🌟', '🕊️'];
    if (_myMood.isEmpty) return const SizedBox.shrink();
    return Container(
      height: 28,
      color: const Color(0xFF0D0B0E),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Text('Vibe: ',
              style: TextStyle(color: Colors.grey[500], fontSize: 11)),
          Text(_myMood, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text('· Du bist im ${_rooms[_selectedRoom]?['icon'] ?? '💬'} Raum',
              style: TextStyle(color: Colors.grey[600], fontSize: 10)),
          const Spacer(),
          // Show other online users' moods from room description (placeholder)
          ...moods.take(3).map((e) => Padding(
                padding: const EdgeInsets.only(left: 2),
                child: Text(e,
                    style:
                        const TextStyle(fontSize: 11, color: Colors.white24)),
              )),
        ],
      ),
    );
  }
}
