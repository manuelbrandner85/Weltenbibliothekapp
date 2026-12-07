// setState is called from an extension of the same State class.
// ignore_for_file: invalid_use_of_protected_member
part of '../energie_live_chat_screen.dart';

extension _Widgets1 on _EnergieLiveChatScreenState {
  // ✨ Batch-2.3: Eigenen Receipt für aktuellen Raum bumpen.
  Future<void> _markRoomRead() async {
    if (_userId.isEmpty) return;
    // Server-Call nur sinnvoll mit echter Session (RLS auth.uid()=user_id).
    await ReadReceiptService.instance.markRead(
      roomId: _fullRoomId,
      userId: _userId,
    );
  }

  Future<void> _scheduleLiveSession() async {
    final backendRole = StorageService().getEnergieProfile()?.role;
    final isAdmin = AppRoles.canViewModTools(backendRole);
    final topicCtrl = TextEditingController(text: _scheduledTopic ?? '');
    DateTime when =
        _scheduledAt ?? DateTime.now().add(const Duration(hours: 1));

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => WBAlertDialog(
          backgroundColor: const Color(0xFF1E1922),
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
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9B51E0)),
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
      await LiveScheduleService.instance.clear('energie', _selectedRoom);
      if (!mounted) return;
      setState(() {
        _scheduledAt = null;
        _scheduledTopic = null;
      });
      return;
    }
    final schedule = LiveSchedule(when: when, topic: topicCtrl.text.trim());
    await LiveScheduleService.instance.save('energie', _selectedRoom, schedule);
    if (!mounted) return;
    setState(() {
      _scheduledAt = schedule.when;
      _scheduledTopic = schedule.topic;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Live-Session geplant')),
    );
  }

  // 🆕 MENTIONS DETECTION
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

    // 🆕 SEND TYPING INDICATOR
    if (text.trim().isNotEmpty) {
      _sendTypingIndicator();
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

  void _selectMention(String username) {
    final text = _messageController.text;
    final cursorPos = _messageController.selection.baseOffset;
    final beforeCursor = text.substring(0, cursorPos);
    final afterCursor = text.substring(cursorPos);

    final words = beforeCursor.split(' ');
    if (words.isNotEmpty) {
      words[words.length - 1] = '@$username ';
      final newText = words.join(' ') + afterCursor;
      _messageController.text = newText;
      _messageController.selection = TextSelection.fromPosition(
        TextPosition(offset: words.join(' ').length),
      );
    }

    if (mounted) {
      setState(() {
        _showMentionPicker = false;
        _mentionSuggestions = [];
      });
    }
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty || _isSending) return;

    // 🚨 USERNAME-CHECK: Verhindere Senden ohne Profil
    if (_username.isEmpty) {
      if (mounted) {
        _showProfileRequiredDialog();
      }
      return;
    }

    // 🛑 Batch-4: Word-Filter (Client-Side)
    final badWord = ChatWordFilterService.instance.firstHit(message);
    if (badWord != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Nachricht enthält ein blockiertes Wort: "${badWord.trim()}"',
            ),
            backgroundColor: const Color(0xFF7C4DFF),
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
            backgroundColor: const Color(0xFF7C4DFF),
            duration: const Duration(seconds: 2),
          ),
        );
      }
      return;
    }
    ChatRateLimitService.instance.recordSend(_fullRoomId);
    HapticFeedbackService().messageSent();

    setState(() => _isSending = true);

    try {
      // 📡 OFFLINE-FIRST: Check network status
      final offlineService = OfflineSyncService();
      final isOnline = offlineService.isOnline;

      if (!isOnline) {
        // Queue message for later — _fullRoomId, damit beim Replay derselbe
        // Raum getroffen wird wie online (z.B. 'energie-meditation' statt
        // 'meditation').
        final queueId = await offlineService.queueAction(
          type: OfflineActionType.sendMessage,
          data: {
            'roomId': _fullRoomId,
            'realm': 'energie',
            'userId': _userId,
            'username': _username,
            'message': message,
            'avatarEmoji': _avatar,
          },
          userId: _userId,
        );

        // v95 Activity-Log fuer Echtzeit-XP + UI-Stream.
        ActivityLogService.instance.logChatMessage(
          world: 'energie',
          roomId: _selectedRoom,
          messageLength: message.length,
        );

        // Optimistisches Einfügen mit Pending-Flag → User sieht seine Nachricht
        // mit Clock-Icon. Cleanup passiert wenn pendingActionsStream auf 0 geht.
        final pendingMsg = {
          'id': 'pending_$queueId',
          'room_id': _fullRoomId,
          'user_id': _userId,
          'username': _username,
          'message': message,
          'content': message,
          'avatar_emoji': _avatar,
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
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _scrollToBottom());
        }

        _messageController.clear();
        ChatDraftService.instance.clear(_fullRoomId);
        return;
      }

      // Online: Send directly via Supabase
      final replyData = _replyingTo;
      final serverMsg = await _api.sendChatMessage(
        roomId: _fullRoomId, // 'energie-meditation' etc.
        realm: 'energie',
        userId: _userId,
        username: _username,
        message: message,
        avatarEmoji: _avatar,
        avatarUrl: _avatarUrl,
        replyToId: replyData?['id']?.toString(),
        replyToContent: replyData?['message']?.toString() ??
            replyData?['content']?.toString(),
        replyToSenderName: replyData?['username']?.toString(),
      );

      _messageController.clear();
      ChatDraftService.instance.clear(_fullRoomId);

      // 🔴 Optimistic add – Realtime-Subscription deduplicated via ID.
      //    Verhindert Flicker durch redundanten Full-Reload.
      if (mounted) {
        setState(() {
          final exists = _messages.any((m) => m['id'] == serverMsg['id']);
          if (!exists) _messages.add(serverMsg);
          // Reply-Kontext nach erfolgreichem Senden schließen.
          _replyingTo = null;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ [Energie Chat] Senden fehlgeschlagen: $e');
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
          final short = err.length > 80 ? '${err.substring(0, 80)}…' : err;
          msg = 'Senden fehlgeschlagen: $short';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ $msg'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  /// 🎤 SEND VOICE MESSAGE
  Future<void> _sendVoiceMessage(String audioUrl, Duration duration) async {
    try {
      // Send voice message with media_type
      final serverMsg = await _api.sendChatMessage(
        roomId: _fullRoomId, // 'energie-meditation' etc.
        realm: 'energie',
        userId: _userId,
        username: _username,
        message: '🎤 Sprachnachricht (${duration.inSeconds}s)',
        avatarEmoji: _avatar,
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
        debugPrint('✅ Voice message sent: $audioUrl');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('🎤 Sprachnachricht gesendet (${duration.inSeconds}s)'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Voice message error: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Fehler beim Senden. Bitte erneut versuchen.'),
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
                  backgroundColor: Color(0xFF9B51E0),
                  duration: Duration(seconds: 30),
                ),
              );
            }

            // Upload to Cloudflare — _fullRoomId konsistent zu sendChatMessage.
            final audioUrl = await _api.uploadVoiceMessage(
              filePath: audioPath,
              userId: _userId,
              roomId: _fullRoomId,
              realm: 'energie',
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
            backgroundColor: const Color(0xFF0F0D11),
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
                  backgroundColor: const Color(0xFF9B51E0),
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
        // Send message with image URL
        await _api.sendChatMessage(
          roomId: _fullRoomId, // 'energie-meditation' etc.
          realm: 'energie',
          userId: _userId,
          username: _username,
          message: '📷 Bild', // Text for image message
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
            content: Text(
                '❌ Upload fehlgeschlagen: ${e.toString().substring(0, 50)}...'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  /// 🛠️ GRUPPEN-TOOL ANZEIGEN
  // ignore: unused_element
  void _showGroupTool() {
    final room = _rooms[_selectedRoom]!;

    // ✅ NAVIGATION ZU ECHTEN TOOL-SCREENS
    if (_selectedRoom == 'meditation') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const MeditationTimerScreen(),
        ),
      );
      return;
    }

    if (_selectedRoom == 'astralreisen') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const AstralJournalScreen(),
        ),
      );
      return;
    }

    if (_selectedRoom == 'chakra') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ChakraScanScreen(roomId: _selectedRoom),
        ),
      );
      return;
    }

    if (_selectedRoom == 'kristalle') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => CrystalLibraryScreen(roomId: _selectedRoom),
        ),
      );
      return;
    }

    if (_selectedRoom == 'traumarbeit') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => DreamJournalScreen(roomId: _selectedRoom),
        ),
      );
      return;
    }

    if (_selectedRoom == 'frequenzen') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => FrequencySessionScreen(roomId: _selectedRoom),
        ),
      );
      return;
    }

    if (_selectedRoom == 'heilung') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => AlternativeHealingScreen(roomId: _selectedRoom),
        ),
      );
      return;
    }

    // 🚧 Fallback: Info-Dialog
    showDialog(
      context: context,
      builder: (context) => WBAlertDialog(
        backgroundColor: const Color(0xFF1E1922),
        title: Row(
          children: [
            WBEmojiIcon(room['icon'], size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    room['tool'],
                    style: const TextStyle(
                      color: Colors.amber,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    room['name'],
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                room['toolDescription'],
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 24),
              const Divider(color: Colors.white24),
              const SizedBox(height: 16),

              // 🚀 GEMEINSAME FUNKTIONEN
              const Text(
                '🌐 Gemeinsame Funktionen:',
                style: TextStyle(
                  color: Colors.amber,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),

              _buildToolFeature('👥', 'Echtzeit-Synchronisation',
                  'Alle Teilnehmer sehen Updates sofort'),
              _buildToolFeature(
                  '💾', 'Gemeinsamer Speicher', 'Daten für die ganze Gruppe'),
              _buildToolFeature(
                  '📊', 'Gruppen-Statistiken', 'Fortschritt gemeinsam tracken'),
              _buildToolFeature(
                  '🔔', 'Benachrichtigungen', 'Bei Gruppen-Aktivitäten'),

              const SizedBox(height: 24),

              // 📝 FEATURE-SPEZIFISCH
              Text(
                '✨ ${_getToolSpecificFeatures(_selectedRoom)}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Schließen',
                style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              // ✅ Tool öffnen via _showGroupTool (navigiert direkt)
              _showGroupTool();
            },
            icon: const Icon(Icons.rocket_launch),
            label: const Text('Tool starten'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolFeature(String icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WBEmojiIcon(icon, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ✨ Batch-2: Presence-Join/Re-Join für den aktuellen Raum.
  Future<void> _refreshPresence() async {
    if (_userId.isEmpty || _username.isEmpty) return;
    await PresenceService.instance.join(
      roomId: _fullRoomId,
      userId: _userId,
      username: _username,
      avatar: _avatar.isNotEmpty ? _avatar : '🔮',
    );
  }

  // ✨ Batch-2: Raum-Info-Sheet mit Beschreibung + Online-Counter.
  void _showRoomInfoSheet() {
    final room = _rooms[_selectedRoom];
    if (room == null) return;
    ChatRoomInfoSheet.show(
      context,
      roomName: (room['name'] as String?) ?? _selectedRoom,
      roomIcon: (room['icon'] as String?) ?? '💬',
      description:
          (room['description'] as String?) ?? 'Live-Chat in diesem Raum.',
      worldColor: const Color(0xFF9B51E0),
    );
  }
}
