// setState is called from an extension of the same State class.
// ignore_for_file: invalid_use_of_protected_member
part of '../welt_live_chat_screen.dart';

extension _Widgets1 on _WeltLiveChatScreenState {
  // ✨ Batch-2.3: Eigenen Receipt für aktuellen Raum bumpen.
  Future<void> _markRoomRead() async {
    if (_userId.isEmpty || _isPreview) return;
    await ReadReceiptService.instance.markRead(
      roomId: _fullRoomId,
      userId: _userId,
    );
  }

  // ✨ Batch-2: Presence-Join/Re-Join für den aktuellen Raum.
  Future<void> _refreshPresence() async {
    if (_userId.isEmpty || _username.isEmpty) return;
    await PresenceService.instance.join(
      roomId: _fullRoomId,
      userId: _userId,
      username: _username,
      avatar: _avatar.isNotEmpty ? _avatar : (_isEnergie ? '🔮' : '🔴'),
    );
  }

  // ✨ Batch-2: Raum-Info-Sheet mit Beschreibung + Online-Counter.
  void _showRoomInfoSheet() {
    ChatRoomInfoSheet.show(
      context,
      roomName: _label,
      roomIcon: '💬',
      description: 'Ein Chat und ein Live-Raum für alle in $_label.',
      worldColor: _red,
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
    if (pos.pixels <= 120 &&
        _hasMoreOlder &&
        !_loadingOlder &&
        _messages.isNotEmpty) {
      _loadOlderMessages();
    }
  }

  // ✨ Batch-1: Smart autoscroll — nur wenn User am Ende.
  void _scrollToBottomIfAtEnd() {
    if (_isAtBottom) _scrollToBottom();
  }

  // 🔴 SUPABASE REALTIME: Subscribe to live chat updates
  void _subscribeToRoom(String roomId) {
    final subscription = ++_subscription;
    _live = false;
    _realtimeChannel?.unsubscribe();
    _reconnecting = true;
    _realtimeChannel = SupabaseChatService.instance.subscribeToRoom(
      roomId,
      onMessage: (newMsg) {
        if (!mounted) return;
        // Raum-Wechsel-Guard: Events die noch vom alten Raum kommen ignorieren
        final msgRoom = newMsg['room_id']?.toString();
        if (msgRoom != null && msgRoom != _fullRoomId) return;
        if (_reconnecting) setState(() => _reconnecting = false);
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
          final isOwn = _isOwn(newMsg);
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
                roomLabel: _label,
                snippet: text.length > 80 ? '${text.substring(0, 77)}…' : text,
              );
            }
            // Feature #17: generate smart reply suggestions — but keep the
            // current ones while the user answers or types (no flicker).
            if (mounted && _replyingTo == null && !_inputFocusNode.hasFocus) {
              setState(() => _smartReplies =
                  _WeltLiveChatScreenState._generateSmartReplies(text));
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
        if (!mounted || subscription != _subscription) return;
        _realtimeRetryCount = 0;
        _realtimeRetryTimer?.cancel();
        _live = true;
        if (_reconnecting) setState(() => _reconnecting = false);
        // Whatever was written while the line was down.
        _catchUp(force: true);
      },
      onClosed: () {
        if (subscription == _subscription) _live = false;
      },
      onError: (e) {
        if (subscription != _subscription) return;
        _live = false;
        if (kDebugMode) debugPrint('⚠️ Realtime error: $e');
        if (mounted && !_reconnecting) {
          setState(() => _reconnecting = true);
        }
        _scheduleRealtimeReconnect(roomId);
      },
      onTyping: (userId, username, isTyping) {
        if (!mounted || userId == _userId) return;
        setState(() {
          if (isTyping) {
            _typingUsers.add(username);
          } else {
            _typingUsers.remove(username);
          }
        });
        // Automatisch nach 5s entfernen falls kein Stop-Event kommt; jedes
        // neue Tipp-Signal verlängert die Anzeige.
        _typingExpiry.remove(username)?.cancel();
        if (isTyping) {
          _typingExpiry[username] = Timer(const Duration(seconds: 5), () {
            _typingExpiry.remove(username);
            if (mounted) setState(() => _typingUsers.remove(username));
          });
        }
      },
    );
    if (kDebugMode) {
      debugPrint('🔴 [$_label Realtime] Subscribed to room: $roomId');
    }
  }

  /// Fetches what the live line did not bring and reopens it when needed.
  /// Nothing happens while the page is hidden.
  Future<void> _catchUp({bool force = false}) async {
    if (_isPreview || !mounted || _fetching || _isLoading) return;
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null && state != AppLifecycleState.resumed) return;
    if (!TickerMode.getNotifier(context).value) return;
    if (!_live && !force && _realtimeRetryTimer?.isActive != true) {
      _subscribeToRoom(_fullRoomId);
    }
    final since = DateTime.now().difference(_lastFetch);
    if (!force && _live && since < const Duration(seconds: 40)) return;
    _fetching = true;
    _lastFetch = DateTime.now();
    try {
      final server = await _api.getChatMessages(_fullRoomId,
          realm: _w, limit: 50, onlyServer: true);
      if (!mounted) return;
      final merged = mergeChatMessages(_messages, server, limit: 50);
      if (sameChatMessages(_messages, merged)) return;
      final known = {for (final m in _messages) '${m['id']}'};
      final fresh = merged
          .where((m) => !known.contains('${m['id']}') && !_isOwn(m))
          .length;
      setState(() {
        _messages = merged;
        _errorMessage = null;
        if (!_isAtBottom) _newMessagesCount += fresh;
      });
      _scrollToBottomIfAtEnd();
    } catch (e) {
      if (kDebugMode) debugPrint('[$_label Chat] catch up failed: $e');
    } finally {
      _fetching = false;
    }
  }

  void _scheduleRealtimeReconnect(String roomId) {
    if (!mounted || roomId != _fullRoomId) return;
    if (_realtimeRetryCount >= 6) return; // max ~2min Backoff dann aufgeben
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

  /// Sends a chat tool and keeps what is typed so far.
  Future<void> _useTool() async {
    final text = await pickChatTool(context, _w, _blue);
    if (text == null || !mounted || _isSending) return;
    final draft = _messageController.text;
    _messageController.text = text;
    await _sendMessage();
    if (mounted) _messageController.text = draft;
  }

  Future<void> _sendMessage() async {
    if (_isSending) return; // 🛑 zweiter Tap während Send läuft → ignore
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    // 🚨 USERNAME-CHECK: Verhindere Senden ohne Profil
    if (_username.isEmpty) {
      // User tapped send: always tell why it does not go out.
      if (mounted) {
        _profileDialogShown = true;
        _showUsernameDialog();
      }
      return;
    }

    // 🛑 Batch-4: Word-Filter (Client-Side)
    final badWord = ChatWordFilterService.instance.firstHit(text);
    if (badWord != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Nachricht enthält ein blockiertes Wort: "${badWord.trim()}"',
            ),
            backgroundColor: _note,
            duration: const Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    // 🛑 Batch-4: Rate-Limit + Slow-Mode (Client-Side Spambremse)
    if (!ChatRateLimitService.instance.canSend(_fullRoomId)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ChatRateLimitService.instance.cooldownMessage(_fullRoomId),
            ),
            backgroundColor: _note,
            duration: const Duration(seconds: 2),
          ),
        );
      }
      return;
    }
    ChatRateLimitService.instance.recordSend(_fullRoomId);
    HapticFeedbackService().messageSent();
    // 🛑 Bundle 4.8: Lock vor I/O; the send button shows a spinner.
    setState(() => _isSending = true);

    // v95 Activity-Log fuer Echtzeit-XP + UI-Stream.
    ActivityLogService.instance.logChatMessage(
      world: _w,
      roomId: _room,
      messageLength: text.length,
    );

    // 📡 OFFLINE-FIRST: Bei fehlender Verbindung Nachricht queuen + optimistisch
    //    mit Pending-Flag in die Liste einfügen.
    final offlineService = OfflineSyncService();
    if (!offlineService.isOnline) {
      final queueId = await offlineService.queueAction(
        type: OfflineActionType.sendMessage,
        data: {
          'roomId': _fullRoomId,
          'realm': _w,
          'userId': _userId,
          'username': _username,
          'message': text,
          'avatarEmoji': _sendAvatarEmoji,
          'avatarUrl': _avatarUrl,
        },
        userId: _userId,
      );
      final pendingMsg = {
        'id': 'pending_$queueId',
        'room_id': _fullRoomId,
        'user_id': _userId,
        'username': _username,
        'message': text,
        'content': text,
        'avatar_emoji': _sendAvatarEmoji,
        'avatar_url': _avatarUrl,
        'timestamp': DateTime.now().toIso8601String(),
        'created_at': DateTime.now().toIso8601String(),
        'is_pending': true,
      };
      if (mounted) {
        setState(() {
          _messages.add(pendingMsg);
          _replyingTo = null;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
      _messageController.clear();
      ChatDraftService.instance.clear(_fullRoomId);
      // 🔓 Offline-Pfad: Lock direkt freigeben
      if (mounted) setState(() => _isSending = false);
      return;
    }

    try {
      // 🟢 Sende Nachricht via Supabase (CloudflareApiService delegiert intern)
      final replyData = _replyingTo;
      final serverMsg = await _api.sendChatMessage(
        roomId: _fullRoomId,
        realm: _w,
        userId: _userId,
        username: _username,
        message: text,
        avatarEmoji: _sendAvatarEmoji,
        avatarUrl: _avatarUrl,
        replyToId: replyData?['id']?.toString(),
        replyToContent: replyData?['message']?.toString() ??
            replyData?['content']?.toString(),
        replyToSenderName: replyData?['username']?.toString(),
      );

      _messageController.clear();
      ChatDraftService.instance.clear(_fullRoomId);

      // 🔴 Optimistic add (Realtime-Sub dedup'd via ID → kein Duplikat,
      //    kein Full-Reload nötig).
      if (mounted) {
        setState(() {
          final exists = _messages.any((m) => m['id'] == serverMsg['id']);
          if (!exists) _messages.add(serverMsg);
          _replyingTo = null;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ [$_label Chat] Senden fehlgeschlagen: $e');
      if (mounted) {
        String msg;
        final err = e.toString();
        if (e is ChatSendRefused) {
          msg = e.message;
        } else if (err.contains('Nicht eingeloggt')) {
          msg = 'Bitte Profil anlegen oder erneut versuchen.';
        } else if (err.contains('permission denied') ||
            err.contains('42501') ||
            err.contains('violates row-level security')) {
          msg = 'Das hat nicht geklappt. Bitte versuche es noch einmal.';
        } else if (err.contains('null value') || err.contains('not-null')) {
          msg = 'Profil unvollständig. Bitte Profil-Einstellungen prüfen.';
        } else if (err.contains('foreign key') || err.contains('23503')) {
          msg = 'Raum nicht verfügbar. Bitte App neu starten.';
        } else if (err.contains('SocketException') ||
            err.contains('Failed host') ||
            err.contains('TimeoutException')) {
          msg = 'Keine Verbindung. Bitte Netzwerk prüfen.';
        } else {
          // No raw exception text on screen; the debug log has the details.
          msg = 'Senden fehlgeschlagen. ${wbErrorText(e)}';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: meldungFehler,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      // 🔓 Bundle 4.8: Lock immer wieder freigeben
      if (mounted) {
        setState(() => _isSending = false);
      } else {
        _isSending = false;
      }
    }
  }

  /// 🎤 Posts the chat message for an uploaded voice file. Throws on
  /// failure, so [VoiceMessageSender] can offer "Nochmal senden".
  Future<void> _sendVoiceMessage(String audioUrl, Duration duration) async {
    final serverMsg = await _api.sendChatMessage(
      roomId: _fullRoomId,
      realm: _w,
      userId: _userId,
      username: _username,
      message: '🎤 Sprachnachricht (${duration.inSeconds}s)',
      avatarEmoji: _sendAvatarEmoji,
      avatarUrl: _avatarUrl,
      mediaType: 'voice',
      mediaUrl: audioUrl,
    );
    // 🔴 Optimistic add (dedup in Realtime-Callback).
    if (!mounted) return;
    setState(() {
      final exists = _messages.any((m) => m['id'] == serverMsg['id']);
      if (!exists) _messages.add(serverMsg);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  /// 🎤 Opens the recorder; the shared sender uploads and posts the result.
  Future<void> _openVoiceRecorder() async {
    if (_voiceSender.busy) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Die letzte Sprachnachricht wird noch gesendet.'),
        ),
      );
      return;
    }
    final recording = await showVoiceRecorderSheet(context);
    if (recording == null || !mounted) return;
    await _voiceSender.send(recording);
  }

  /// 📷 IMAGE UPLOAD
  Future<void> _pickAndUploadImage(
      {ImageSource source = ImageSource.gallery}) async {
    try {
      final XFile? image = await pickChatImage(context, source: source);

      if (image == null) return;

      // Read file bytes for preview
      final bytes = await image.readAsBytes();

      // 🖼️ SHOW IMAGE PREVIEW DIALOG
      if (mounted) {
        final shouldUpload = await showDialog<bool>(
          context: context,
          builder: (context) => WBAlertDialog(
            backgroundColor:
                _isEnergie ? const Color(0xFF0F0D11) : const Color(0xFF121212),
            title: const Text(
              'Bild senden?',
              style: TextStyle(color: Colors.white),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    bytes,
                    fit: BoxFit.contain,
                    height: 300,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Größe: ${(bytes.length / 1024).toStringAsFixed(1)} KB',
                  style: TextStyle(color: Colors.grey[400], fontSize: 14),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  'Abbrechen',
                  style: TextStyle(color: Colors.grey[400]),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _hot,
                ),
                child: const Text('Senden'),
              ),
            ],
          ),
        );

        if (shouldUpload != true) return;
      }

      // Show uploading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                ),
                SizedBox(width: 12),
                Text('Bild wird hochgeladen...'),
              ],
            ),
            duration: Duration(seconds: 30),
          ),
        );
      }

      // Upload to Cloudflare R2
      final result = await _api.uploadFile(
        fileBytes: bytes,
        fileName: image.name,
        contentType: 'image/jpeg',
        type: 'image',
        userId: _userId,
      );

      if (result['success'] == true && result['url'] != null) {
        // Send message with image URL — avatarUrl mitschicken, damit
        // hochgeladene Profilbilder auch bei Bild-Posts erscheinen.
        await _api.sendChatMessage(
          roomId: _fullRoomId,
          realm: _w,
          userId: _userId,
          username: _username,
          message: '📷 Bild',
          avatarEmoji: _avatar,
          avatarUrl: _avatarUrl,
          mediaType: 'image',
          mediaUrl: result['url'],
        );

        // Reload messages
        await _loadMessages(silent: true);

        if (mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Bild hochgeladen!'),
              backgroundColor: meldungErfolg,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Image upload error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Upload fehlgeschlagen. ${wbErrorText(e)}'),
            backgroundColor: meldungFehler,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  // 🆕 @ MENTION AUTO-COMPLETE
  void _onInputChanged() {
    final text = _messageController.text;
    final cursorPos = _messageController.selection.baseOffset;

    // ✨ Batch-5: Draft persistieren
    ChatDraftService.instance.set(_fullRoomId, text);

    // 🎤➤ UPDATE BUTTON STATE: Voice/Send
    if (mounted) {
      setState(() {
        _hasText = text.trim().isNotEmpty;
      });
    }

    // Typing-Broadcast: senden wenn User tippt (höchstens alle 1,5 s, damit
    // die Anzeige bei den anderen nicht abläuft), stoppen nach 3s Pause.
    if (text.trim().isNotEmpty) {
      final now = DateTime.now();
      if (!_isCurrentlyTyping ||
          _lastTypingBroadcast == null ||
          now.difference(_lastTypingBroadcast!) >
              const Duration(milliseconds: 1500)) {
        _isCurrentlyTyping = true;
        _lastTypingBroadcast = now;
        SupabaseChatService.instance.sendTypingIndicator(
          roomId: _fullRoomId,
          userId: _userId,
          username: _username,
          isTyping: true,
        );
      }
      _typingStopTimer?.cancel();
      _typingStopTimer = Timer(const Duration(seconds: 3), () {
        if (mounted && _isCurrentlyTyping) {
          _isCurrentlyTyping = false;
          _lastTypingBroadcast = null;
          SupabaseChatService.instance.sendTypingIndicator(
            roomId: _fullRoomId,
            userId: _userId,
            username: _username,
            isTyping: false,
          );
        }
      });
    } else if (_isCurrentlyTyping) {
      _isCurrentlyTyping = false;
      _lastTypingBroadcast = null;
      _typingStopTimer?.cancel();
      SupabaseChatService.instance.sendTypingIndicator(
        roomId: _fullRoomId,
        userId: _userId,
        username: _username,
        isTyping: false,
      );
    }

    // Check if user is typing @mention
    if (cursorPos > 0 && text.length >= cursorPos) {
      final beforeCursor = text.substring(0, cursorPos);
      final words = beforeCursor.split(' ');
      final lastWord = words.isNotEmpty ? words.last : '';

      if (lastWord.startsWith('@') && lastWord.length > 1) {
        // Show mention suggestions
        final query = lastWord.substring(1).toLowerCase();
        final allUsers = _messages
            .map((m) => m['username'] as String?)
            .where((u) => u != null && u != _username)
            .toSet()
            .toList();

        if (mounted) {
          setState(() {
            _mentionSuggestions = allUsers
                .where((u) => u!.toLowerCase().contains(query))
                .take(5)
                .cast<String>()
                .toList();
            _showMentionPicker = _mentionSuggestions.isNotEmpty;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _showMentionPicker = false;
            _mentionSuggestions = [];
          });
        }
      }
    }
  }
}
