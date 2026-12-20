// setState is called from an extension of the same State class.
// ignore_for_file: invalid_use_of_protected_member
part of '../welt_live_chat_screen.dart';

extension _Widgets2 on _WeltLiveChatScreenState {
  // 🆕 SELECT MENTION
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

  // ✅ SYNC REACTION via Cloudflare API (called after local state update)
  Future<void> _syncReactionToApi(
      String messageId, String emoji, bool isAdding) async {
    if (_isPreview) return;
    try {
      if (isAdding) {
        await _api.addReaction(
          messageId: messageId,
          emoji: emoji,
          username: _username,
          userId: _userId,
        );
      } else {
        await _api.removeReaction(
          messageId: messageId,
          emoji: emoji,
          username: _username,
          userId: _userId,
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ syncReaction API error: $e');
    }
  }

  void _scrollToBottom() {
    // Wait for the next frame so the ListView has measured the new items
    // before jumping — avoids a race where maxScrollExtent is still stale.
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

  /// Who is typing, as one line in the input bar. Shown while the keyboard
  /// hides the header with the typing bubbles.
  Widget _buildInlineTypingLine() {
    final others = _typingUsers.where((u) => u != _username).toList();
    if (others.isEmpty) return const SizedBox.shrink();
    final text = others.length == 1
        ? '${others[0]} tippt'
        : others.length == 2
            ? '${others[0]} und ${others[1]} tippen'
            : '${others.length} Personen tippen';
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 2, 8, 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BouncingDotsBubble(
            color: _chatStyle.nameColor,
            bgColor: Colors.white.withValues(alpha: 0.06),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput(bool headersHidden) {
    // Sits inside ChatFloatingBar (glass, rounded, world accent).
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 2, 2, 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ⌨️ TYPING INDICATOR (header is hidden while typing)
          if (headersHidden) _buildInlineTypingLine(),
          // ✨ MOOD PICKER
          if (_showMoodPicker) _buildMoodPickerRow(),
          // Feature #17: Smart replies
          _buildSmartRepliesRow(_chatStyle.nameColor),
          // 🆕 REPLY PREVIEW
          _buildReplyPreview(),
          // 🆕 MENTION AUTO-COMPLETE
          if (_showMentionPicker)
            MentionAutoComplete(
              suggestions: _mentionSuggestions,
              onSelectUser: _selectMention,
              accentColor: _blue,
            ),

          // 🎤 Voice message on its way: progress or "Nochmal senden".
          VoiceSendStatusBar(sender: _voiceSender),
          // 🚩 v5.44.4 Phase 2: MessageBarV2 hinter FeatureFlag (default OFF)
          if (FeatureFlags.instance.getSync(FeatureFlag.newMessageBar))
            MessageBarV2(
              world: _w,
              controller: _messageController,
              focusNode: _inputFocusNode,
              onSendText: _sendMessage,
              onAttachImage: _showAttachmentSheet,
              onAttachVoice: _openVoiceRecorder,
              isRecordingVoice: false,
              // ✨ v5.44.7: Smart-Reply-Vorschlaege aus letzter Fremd-Nachricht
              smartReplySuggestions: _computeSmartReplies(),
              onSmartReplyTap: (text) {
                _messageController.text = text;
                _messageController.selection = TextSelection.fromPosition(
                  TextPosition(offset: text.length),
                );
              },
            )
          else
            // ─── MESSAGE INPUT ROW (Telegram-Style: kompakt, "+" öffnet Anhänge) ───
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // ➕ ATTACH-BUTTON (öffnet BottomSheet mit Bild/Mood/Avatar)
                ChatIconButton(
                  icon: Icons.add_rounded,
                  size: 26,
                  tooltip: 'Bild, Foto, Stimmung oder Avatar',
                  onPressed: _showAttachmentSheet,
                ),
                ChatIconButton(
                  icon: Icons.build_rounded,
                  size: 20,
                  tooltip: 'Werkzeuge: Würfel, Umfrage und mehr',
                  onPressed: _useTool,
                ),

                // ✍️ TEXT-INPUT (kompakt: startet einzeilig, wächst max. 5 Zeilen)
                // The emoji picker sits inside the field, at its end.
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: TextField(
                      controller: _messageController,
                      focusNode: _inputFocusNode,
                      onTap: () {
                        if (!_isInputFocused && mounted) {
                          setState(() => _isInputFocused = true);
                        }
                      },
                      style: const TextStyle(
                          color: Colors.white, fontSize: 16, height: 1.35),
                      cursorColor: _chatStyle.nameColor,
                      minLines: 1,
                      maxLines: 5,
                      maxLength: 2000,
                      textInputAction: TextInputAction.newline,
                      decoration: InputDecoration(
                        hintText: 'Nachricht',
                        hintStyle: const TextStyle(color: Color(0x99FFFFFF)),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.07),
                        border: WBInsetBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding:
                            const EdgeInsets.fromLTRB(16, 10, 4, 10),
                        isDense: true,
                        suffixIcon: ChatEmojiPickerButton(
                          onSelected: _insertEmoji,
                          color: ChatIconButton.secondary,
                        ),
                        suffixIconConstraints:
                            const BoxConstraints(minWidth: 44, minHeight: 40),
                        // Zeichenzähler nur wenn User näher ans Limit kommt
                        counterText: _messageController.text.length > 1800
                            ? '${_messageController.text.length}/2000'
                            : '',
                        counterStyle:
                            const TextStyle(color: Colors.orange, fontSize: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 2),

                // ➤ SEND / MIC BUTTON (swap bei Text-Eingabe)
                ChatIconButton(
                  icon: _hasText ? Icons.send_rounded : Icons.mic_none_rounded,
                  fill: _hasText
                      ? _chatStyle.accent
                      : Colors.white.withValues(alpha: 0.10),
                  color: _hasText
                      ? (_chatStyle.accent.computeLuminance() > 0.4
                          ? Colors.black
                          : Colors.white)
                      : Colors.white,
                  size: 20,
                  tooltip: _hasText
                      ? 'Senden (lange drücken: später senden)'
                      : 'Sprachnachricht aufnehmen',
                  onPressed: _isSending
                      ? null
                      : (_hasText ? _sendMessage : _openVoiceRecorder),
                  onLongPress: _showScheduleMessageDialog,
                  child: _isSending
                      ? const SizedBox(
                          width: 40,
                          height: 40,
                          child: Padding(
                            padding: EdgeInsets.all(11),
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                        )
                      : null,
                ),
              ],
            ),
        ],
      ),
    );
  }

  /// Telegram-Style Attach-Menü: Bild / Mood / Avatar hinter "+"-Button.
  /// Spart horizontal Platz im Input, damit der Hint-Text nicht mehr umbricht.
  void _showAttachmentSheet() {
    FocusScope.of(context).unfocus();
    showModalBottomSheet(
      context: context,
      backgroundColor: _panelBg,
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
                    color: _blue,
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickAndUploadImage();
                    },
                  ),
                  _attachOption(
                    icon: Icons.photo_camera,
                    label: 'Kamera',
                    color: _blue,
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickAndUploadImage(source: ImageSource.camera);
                    },
                  ),
                  _attachOption(
                    icon: Icons.mood,
                    label: 'Stimmung',
                    color: _isEnergie
                        ? const Color(0xFFBB86FC)
                        : const Color(0xFFFFB300),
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
                    color: _isEnergie ? const Color(0xFF6A5ACD) : _red,
                    onTap: () {
                      Navigator.pop(ctx);
                      _showAvatarPicker();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: Icon(Icons.schedule_send, color: _hot),
                title: const Text('Später senden',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
                subtitle: Text(
                    _messageController.text.trim().isEmpty
                        ? 'Geplante Nachrichten ansehen. Zum Planen zuerst '
                            'eine Nachricht schreiben.'
                        : 'Deine Nachricht geht zur gewählten Zeit raus.',
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 14)),
                onTap: () {
                  Navigator.pop(ctx);
                  _showScheduleMessageDialog();
                },
              ),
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
            // Compact coin: 36 px visible, the padded InkWell keeps the
            // touch area well above 44 px.
            Container(
              width: LiveControlSizes.visual,
              height: LiveControlSizes.visual,
              decoration: WBCoinDecoration(color),
              child: Icon(
                icon,
                color: WBCoinDecoration.ink,
                size: LiveControlSizes.icon,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  void _showUsernameDialog() {
    // ✅ NEU: Profil-Popup statt Username-Dialog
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
        content: Text(
          'Um den Chat nutzen zu können, musst du zuerst ein Profil erstellen.\n\n'
          '${_isEnergie ? 'Erstelle dein Profil in der Energie- oder Materie-Welt.' : 'Erstelle dein Profil in der Materie-Welt.'}',
          style: const TextStyle(fontSize: 16),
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
                  builder: (context) => ProfileEditorScreen(
                      world: _isEnergie ? 'energie' : 'materie'),
                ),
              );
              // Profil neu laden nachdem User zurückkehrt
              if (mounted) _loadUsernameFromProfile();
            },
            icon: const Icon(Icons.person_add),
            label: const Text('Profil erstellen'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _isEnergie ? const Color(0xFF895AD9) : _blue,
            ),
          ),
        ],
      ),
    );
  }

  void _cancelEditingMessage() {
    if (mounted) {
      setState(() {
        _editingMessageId = null;
      });
    }
  }

  // 🗑️ MESSAGE DELETE
  // 🔍 MESSAGE SEARCH
  void _toggleSearch() {
    if (mounted) {
      setState(() {
        _showSearch = !_showSearch;
        // Closing the search also closes the keyboard.
        if (!_showSearch) FocusScope.of(context).unfocus();
      });
    }
  }

  // Feature #24: Mentions inbox — all session messages containing @username
  void _showMentionsInbox() {
    final mentions = _messages.where((m) {
      final text = (m['message'] ?? m['content'] ?? '').toString();
      return MentionNotificationService.containsMention(text, _username);
    }).toList();
    showModalBottomSheet(
      context: context,
      backgroundColor: _isEnergie ? _dialogBg : _panelBg,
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
                    world: widget.world,
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Icon(Icons.alternate_email, color: _red, size: 20),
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
                        final m = mentions[mentions.length - 1 - i];
                        final text =
                            (m['message'] ?? m['content'] ?? '').toString();
                        final sender = m['username']?.toString() ?? '?';
                        final ts =
                            _formatTime(m['timestamp'] ?? m['created_at']);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: WBBoxDecoration(
                            world: widget.world,
                            color: _red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border:
                                Border.all(color: _red.withValues(alpha: 0.3)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                PlainText(sender,
                                    style: TextStyle(
                                        color: _red,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14)),
                                const Spacer(),
                                Text(ts,
                                    style: const TextStyle(
                                        color: Colors.grey, fontSize: 14)),
                              ]),
                              const SizedBox(height: 4),
                              Text(text,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 14),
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
                          world: widget.world,
                          color: accentColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: accentColor.withValues(alpha: 0.4)),
                        ),
                        child: PlainText(reply,
                            style: TextStyle(
                                color: accentColor,
                                fontSize: 14,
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
      child: ChatReplyQuote(
        style: _chatStyle,
        label: 'Antwort an',
        senderName: _replyingTo!['username']?.toString(),
        content:
            (_replyingTo!['message'] ?? _replyingTo!['content'])?.toString(),
        onTap: () => _jumpToMessage(_replyingTo!),
        onClose: () {
          if (mounted) setState(() => _replyingTo = null);
        },
      ),
    );
  }

  // Feature #11: date separator chip between days
  Widget _buildDateSeparator(DateTime date) {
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
    // A calm pill on the room, no lines: the day reads at a glance.
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 6),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: _chatStyle.pageTone.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xD9FFFFFF),
              fontSize: 12.5,
              height: 1.2,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  /// Line above the first message that came while the person was away.
  Widget _buildUnreadSeparator() {
    final c = _chatStyle.nameColor;
    return Semantics(
      header: true,
      label: 'Neue Nachrichten',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 4),
          child: Row(children: [
            Expanded(
                child: Container(height: 1, color: c.withValues(alpha: 0.35))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                'Neue Nachrichten',
                style: TextStyle(
                  color: c,
                  fontSize: 12.5,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
                child: Container(height: 1, color: c.withValues(alpha: 0.35))),
          ]),
        ),
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: PlainText(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ✨ STORIES BAR — Online-User als glühende Avatar-Kreise (Weltfarbe)
  Widget _buildStoriesBar() {
    return ListenableBuilder(
      listenable: PresenceService.instance,
      builder: (_, __) {
        final members = PresenceService.instance.members;
        if (members.isEmpty) return const SizedBox.shrink();
        return Container(
          height: 52,
          color: _isEnergie ? const Color(0xFF0C0A0D) : const Color(0xFF070808),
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
                            _blue.withValues(alpha: isMe ? 0.9 : 0.5),
                            (_isEnergie
                                    ? const Color(0xFF4A148C)
                                    : Color.lerp(_blue, Colors.black, 0.4)!)
                                .withValues(alpha: isMe ? 0.7 : 0.3),
                          ]),
                          border: Border.all(
                            color: _blue.withValues(
                                alpha: 0.5 + _headerAuraCtrl.value * 0.4),
                            width: isMe ? 2.0 : 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _blue.withValues(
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
                        color: isMe ? _blue : Colors.grey[400],
                        fontSize: 12,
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

  // ✨ ROOM VIBE BANNER
  Widget _buildRoomVibeBanner() {
    if (_myMood.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Deine Stimmung: $_myMood',
          style: const TextStyle(color: Colors.white60, fontSize: 14),
        ),
      ),
    );
  }

  // ✨ MOOD PICKER ROW
  Widget _buildMoodPickerRow() {
    final moods = _isEnergie
        ? const [
            '🧘',
            '💫',
            '🔮',
            '✨',
            '🌙',
            '💜',
            '🌟',
            '🕊️',
            '🌺',
            '⚡',
            '🔥',
            '💎'
          ]
        : const [
            '🎭',
            '🛸',
            '🔬',
            '👁️',
            '🏛️',
            '💡',
            '🌍',
            '⚠️',
            '🔴',
            '💎',
            '🔥',
            '🧠'
          ];
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          GestureDetector(
            onTap: () => setState(() {
              _myMood = '';
              _showMoodPicker = false;
            }),
            child: Container(
              width: 32,
              height: 32,
              margin: const EdgeInsets.only(right: 6),
              decoration: WBBoxDecoration(
                world: widget.world,
                color: _panelBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
              ),
              child: const Icon(Icons.close, size: 14, color: Colors.grey),
            ),
          ),
          ...moods.map((e) => GestureDetector(
                onTap: () => setState(() {
                  _myMood = e;
                  _showMoodPicker = false;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 32,
                  height: 32,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: WBBoxDecoration(
                    world: widget.world,
                    color: _myMood == e
                        ? (_isEnergie
                            ? const Color(0xFF4A148C)
                            : Color.lerp(_blue, Colors.black, 0.75)!)
                        : _panelBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _myMood == e
                          ? _blue
                          : Colors.grey.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Center(
                      child: Text(e, style: const TextStyle(fontSize: 16))),
                ),
              )),
        ],
      ),
    );
  }
}
