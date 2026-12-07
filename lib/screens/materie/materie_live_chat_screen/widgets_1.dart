// setState is called from an extension of the same State class.
// ignore_for_file: invalid_use_of_protected_member
part of '../materie_live_chat_screen.dart';

extension _Widgets1 on _MaterieLiveChatScreenState {
  // ✨ Batch-2.3: Eigenen Receipt für aktuellen Raum bumpen.
  Future<void> _markRoomRead() async {
    if (_userId.isEmpty) return;
    await ReadReceiptService.instance.markRead(
      roomId: _fullRoomId,
      userId: _userId,
    );
  }

  Future<void> _scheduleLiveSession() async {
    final backendRole = StorageService().getMaterieProfile()?.role;
    final isAdmin = AppRoles.canViewModTools(backendRole);
    final topicCtrl = TextEditingController(text: _scheduledTopic ?? '');
    DateTime when =
        _scheduledAt ?? DateTime.now().add(const Duration(hours: 1));

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => WBAlertDialog(
          backgroundColor: const Color(0xFF1A1C1F),
          title: const Text('Live-Session planen',
              style: TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isAdmin)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Hinweis: Nur Admins koennen Sessions fuer alle planen.\nDu siehst die Planung lokal als Erinnerung.',
                      style:
                          TextStyle(color: Colors.orangeAccent, fontSize: 12),
                    ),
                  ),
                TextField(
                  controller: topicCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Thema',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.calendar_today,
                            color: Colors.white70),
                        label: Text('${when.day}.${when.month}.${when.year}',
                            style: const TextStyle(color: Colors.white)),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: when,
                            firstDate: DateTime.now(),
                            lastDate:
                                DateTime.now().add(const Duration(days: 365)),
                          );
                          if (picked != null) {
                            setLocal(() => when = DateTime(
                                picked.year,
                                picked.month,
                                picked.day,
                                when.hour,
                                when.minute));
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.access_time,
                            color: Colors.white70),
                        label: Text(
                            '${when.hour.toString().padLeft(2, '0')}:${when.minute.toString().padLeft(2, '0')}',
                            style: const TextStyle(color: Colors.white)),
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime:
                                TimeOfDay(hour: when.hour, minute: when.minute),
                          );
                          if (picked != null) {
                            setLocal(() => when = DateTime(
                                when.year,
                                when.month,
                                when.day,
                                picked.hour,
                                picked.minute));
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            if (_scheduledAt != null)
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Loeschen',
                    style: TextStyle(color: Colors.redAccent)),
              ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(null),
              child: const Text('Abbrechen'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: () {
                if (topicCtrl.text.trim().isEmpty) return;
                Navigator.of(ctx).pop(true);
              },
              child: const Text('Speichern'),
            ),
          ],
        ),
      ),
    );

    if (saved == null) return;
    if (saved == false) {
      await LiveScheduleService.instance.clear('materie', _selectedRoom);
      if (!mounted) return;
      setState(() {
        _scheduledAt = null;
        _scheduledTopic = null;
      });
      return;
    }
    final schedule = LiveSchedule(when: when, topic: topicCtrl.text.trim());
    await LiveScheduleService.instance.save('materie', _selectedRoom, schedule);
    if (!mounted) return;
    setState(() {
      _scheduledAt = schedule.when;
      _scheduledTopic = schedule.topic;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Live-Session geplant')),
    );
  }

  // ✨ Batch-2: Presence-Join/Re-Join für den aktuellen Raum.
  Future<void> _refreshPresence() async {
    if (_userId.isEmpty || _username.isEmpty) return;
    await PresenceService.instance.join(
      roomId: _fullRoomId,
      userId: _userId,
      username: _username,
      avatar: _avatar.isNotEmpty ? _avatar : '🔴',
    );
  }

  // ✨ Batch-2: Raum-Info-Sheet mit Beschreibung + Online-Counter.
  void _showRoomInfoSheet() {
    final room = _materieRooms[_selectedRoom];
    if (room == null) return;
    ChatRoomInfoSheet.show(
      context,
      roomName: (room['name'] as String?) ?? _selectedRoom,
      roomIcon: (room['icon'] as String?) ?? '💬',
      description:
          (room['description'] as String?) ?? 'Live-Chat in diesem Raum.',
      worldColor: Colors.red,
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
                roomLabel:
                    _materieRooms[_selectedRoom]?['name']?.toString() ?? 'Chat',
                snippet: text.length > 80 ? '${text.substring(0, 77)}…' : text,
              );
            }
            // Feature #17: generate smart reply suggestions
            if (mounted) {
              setState(() => _smartReplies =
                  _MaterieLiveChatScreenState._generateSmartReplies(text));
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
        setState(() {
          if (isTyping) {
            _typingUsers.add(username);
          } else {
            _typingUsers.remove(username);
          }
        });
        // Automatisch nach 5s entfernen falls kein Stop-Event kommt
        if (isTyping) {
          Future.delayed(const Duration(seconds: 5), () {
            if (mounted) setState(() => _typingUsers.remove(username));
          });
        }
      },
    );
    if (kDebugMode) {
      debugPrint('🔴 [Materie Realtime] Subscribed to room: $roomId');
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

  // 🛠️ TOOL NAVIGATION → Kaninchenbau-Faden mit passendem Initialthema
  // ignore: unused_element
  void _navigateToTool() {
    String? topic;
    switch (_selectedRoom) {
      case 'politik':
        topic = 'Geopolitik';
        break;
      case 'geschichte':
        topic = 'Verschwiegene Geschichte';
        break;
      case 'ufo':
        topic = 'UFO Sichtungen';
        break;
      case 'verschwoerungen':
        topic = 'Verschwörungstheorien';
        break;
      case 'technologie':
        topic = 'Forschung';
        break;
      case 'gesundheit':
        topic = 'Pharma';
        break;
    }
    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => KaninchenbauScreen(initialTopic: topic),
        ),
      );
    }
  }

  Future<void> _sendMessage() async {
    if (_isSending) return; // 🛑 zweiter Tap während Send läuft → ignore
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    // 🚨 USERNAME-CHECK: Verhindere Senden ohne Profil
    if (_username.isEmpty) {
      if (mounted && !_profileDialogShown) {
        _profileDialogShown = true; // ✅ Setze Flag sofort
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
            backgroundColor: const Color(0xFFE53935),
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
            backgroundColor: const Color(0xFFE53935),
            duration: const Duration(seconds: 2),
          ),
        );
      }
      return;
    }
    ChatRateLimitService.instance.recordSend(_fullRoomId);
    HapticFeedbackService().messageSent();
    _isSending = true; // 🛑 Bundle 4.8: Lock vor I/O

    // v95 Activity-Log fuer Echtzeit-XP + UI-Stream.
    ActivityLogService.instance.logChatMessage(
      world: 'materie',
      roomId: _selectedRoom,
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
          'realm': 'materie',
          'userId': _userId,
          'username': _username,
          'message': text,
          'avatarEmoji': _avatarEmoji,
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
        'avatar_emoji': _avatarEmoji,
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
      _isSending = false; // 🔓 Offline-Pfad: Lock direkt freigeben
      return;
    }

    try {
      // 🟢 Sende Nachricht via Supabase (CloudflareApiService delegiert intern)
      final replyData = _replyingTo;
      final serverMsg = await _api.sendChatMessage(
        roomId: _fullRoomId, // 'materie-politik' etc.
        realm: 'materie',
        userId: _userId,
        username: _username,
        message: text,
        avatarEmoji: _avatarEmoji,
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
      if (kDebugMode) debugPrint('❌ [Materie Chat] Senden fehlgeschlagen: $e');
      if (mounted) {
        String msg;
        final err = e.toString();
        if (err.contains('Nicht eingeloggt')) {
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
          // Echten Fehler (gekürzt) zeigen damit Probleme diagnostiziert werden können
          final short = err.length > 80 ? '${err.substring(0, 80)}…' : err;
          msg = 'Senden fehlgeschlagen: $short';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      _isSending = false; // 🔓 Bundle 4.8: Lock immer wieder freigeben
    }
  }

  /// 🎤 VOICE MESSAGE SEND
  Future<void> _sendVoiceMessage(String audioUrl, Duration duration) async {
    try {
      // Send voice message with media_type
      final serverMsg = await _api.sendChatMessage(
        roomId: _fullRoomId, // 'materie-politik' etc.
        realm: 'materie',
        userId: _userId,
        username: _username,
        message: '🎤 Sprachnachricht (${duration.inSeconds}s)',
        avatarEmoji: _avatarEmoji,
        avatarUrl: _avatarUrl,
        mediaType: 'voice',
        mediaUrl: audioUrl,
      );

      // 🔴 Optimistic add (dedup in Realtime-Callback).
      if (mounted) {
        setState(() {
          final exists = _messages.any((m) => m['id'] == serverMsg['id']);
          if (!exists) _messages.add(serverMsg);
        });
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }

      if (kDebugMode) {
        debugPrint(
            '✅ Sprachnachricht gesendet: $audioUrl, Duration: ${duration.inSeconds}s');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Fehler beim Senden der Sprachnachricht: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fehler beim Senden. Bitte erneut versuchen.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// 🎤 OPEN ANDROID VOICE RECORDER
  Future<void> _openVoiceRecorder() async {
    if (kDebugMode) {
      debugPrint('🎤 Opening Android Voice Recorder...');
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AndroidVoiceRecorder(
        onRecordingComplete: (String audioPath, Duration duration) async {
          // Upload to Cloudflare R2 and get URL
          try {
            if (kDebugMode) {
              debugPrint('🎤 Uploading voice message: $audioPath');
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
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text('🎤 Sprachnachricht wird hochgeladen...'),
                    ],
                  ),
                  backgroundColor: Color(0xFF2196F3),
                  duration: Duration(seconds: 30),
                ),
              );
            }

            // Upload to Cloudflare — _fullRoomId konsistent zu sendChatMessage.
            final audioUrl = await _api.uploadVoiceMessage(
              filePath: audioPath,
              userId: _userId,
              roomId: _fullRoomId,
              realm: 'materie',
            );

            if (kDebugMode) {
              debugPrint('✅ Voice uploaded: $audioUrl');
            }

            // Close upload indicator
            if (mounted) {
              // ignore: use_build_context_synchronously
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            }

            // Send voice message
            await _sendVoiceMessage(audioUrl, duration);

            if (mounted) {
              // ignore: use_build_context_synchronously
              Navigator.pop(context);
            }
          } catch (e) {
            if (kDebugMode) {
              debugPrint('❌ Voice upload error: $e');
            }
            if (mounted) {
              // ignore: use_build_context_synchronously
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text('❌ Upload fehlgeschlagen. Bitte erneut versuchen.'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
        onCancel: () {
          if (mounted) {
            Navigator.pop(context);
          }
        },
      ),
    );
  }

  /// 📷 IMAGE UPLOAD
  Future<void> _pickAndUploadImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 75,
      );

      if (image == null) return;

      // Read file bytes for preview
      final bytes = await image.readAsBytes();

      // 🖼️ SHOW IMAGE PREVIEW DIALOG
      if (mounted) {
        final shouldUpload = await showDialog<bool>(
          context: context,
          builder: (context) => WBAlertDialog(
            backgroundColor: const Color(0xFF121212),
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
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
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
                  backgroundColor: Colors.red,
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
                Text('📤 Bild wird hochgeladen...'),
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
          roomId: _fullRoomId, // 'materie-politik' etc.
          realm: 'materie',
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
              content: Text('✅ Bild hochgeladen!'),
              backgroundColor: Colors.green,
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
            content: Text(() {
              // Bundle 4.7: substring(0, 50) crasht wenn Error kürzer.
              final s = e.toString();
              return '❌ Upload fehlgeschlagen: '
                  '${s.length > 50 ? '${s.substring(0, 50)}…' : s}';
            }()),
            backgroundColor: Colors.red,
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

    // Typing-Broadcast: senden wenn User tippt, stoppen nach 3s Pause
    if (text.trim().isNotEmpty) {
      if (!_isCurrentlyTyping) {
        _isCurrentlyTyping = true;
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
