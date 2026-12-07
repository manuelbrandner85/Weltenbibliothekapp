part of '../livekit_group_call_screen.dart';

class _ControlBar extends StatelessWidget {
  final String world;
  final String roomName;
  final LiveKitCallService service;
  final VoidCallback onCoWatch;
  final VoidCallback onToggleChat;
  final bool chatVisible;
  final VoidCallback onLeave;

  const _ControlBar({
    required this.world,
    required this.roomName,
    required this.service,
    required this.onCoWatch,
    required this.onToggleChat,
    required this.chatVisible,
    required this.onLeave,
  });

  /// Öffnet das "Mehr Aktionen"-Sheet mit sekundären Call-Funktionen.
  void _showMoreActions(BuildContext context) {
    final accent = WbDesign.accent(world);
    final isConnected = service.isConnected;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                decoration: WBBoxDecoration(
                  color: WbDesign.surface(world).withValues(alpha: 0.96),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(24)),
                  border: Border(
                    top: BorderSide(
                        color: accent.withValues(alpha: 0.30), width: 1),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: WBBoxDecoration(
                        color: WbDesign.textTertiary.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              gradient: WbDesign.hero(world),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.more_horiz_rounded,
                                color: Colors.white, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Weitere Aktionen',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Chat
                    ValueListenableBuilder<int>(
                      valueListenable:
                          InCallChatService.instance.unreadNotifier,
                      builder: (_, unread, __) => _MoreActionTile(
                        icon: chatVisible
                            ? Icons.chat_bubble_rounded
                            : Icons.chat_bubble_outline_rounded,
                        title: 'Chat',
                        subtitle: chatVisible
                            ? 'Chat schließen'
                            : (unread > 0
                                ? '$unread neue Nachricht${unread == 1 ? '' : 'en'}'
                                : 'Nachrichten im Anruf schreiben'),
                        active: chatVisible,
                        accent: accent,
                        badgeCount: (!chatVisible && unread > 0) ? unread : 0,
                        enabled: isConnected,
                        onTap: () {
                          Navigator.pop(ctx);
                          onToggleChat();
                        },
                      ),
                    ),
                    // Reaktion senden
                    _MoreActionTile(
                      icon: Icons.emoji_emotions_outlined,
                      title: 'Reaktion',
                      subtitle: 'Emoji-Reaktion an alle senden',
                      active: false,
                      accent: accent,
                      enabled: isConnected,
                      onTap: () {
                        Navigator.pop(ctx);
                        _showReactionsPicker(context, world, service);
                      },
                    ),
                    // Hand heben
                    _MoreActionTile(
                      icon: service.handRaised
                          ? Icons.front_hand_rounded
                          : Icons.front_hand_outlined,
                      title: service.handRaised ? 'Hand senken' : 'Hand heben',
                      subtitle: service.handRaised
                          ? 'Meldung zurückziehen'
                          : 'Allen zeigen dass du etwas sagen möchtest',
                      active: service.handRaised,
                      accent: const Color(0xFFFFB300),
                      enabled: isConnected,
                      onTap: () {
                        Navigator.pop(ctx);
                        service.toggleHandRaised();
                      },
                    ),
                    // Bildschirm teilen
                    _MoreActionTile(
                      icon: service.screenShareEnabled
                          ? Icons.stop_screen_share_rounded
                          : Icons.present_to_all_rounded,
                      title: service.screenShareEnabled
                          ? 'Teilen stoppen'
                          : 'Bildschirm teilen',
                      subtitle: service.screenShareEnabled
                          ? 'Bildschirmübertragung beenden'
                          : 'Deinen Bildschirm für alle sichtbar machen',
                      active: service.screenShareEnabled,
                      accent: accent,
                      enabled: isConnected,
                      onTap: () {
                        Navigator.pop(ctx);
                        service.toggleScreenShare();
                      },
                    ),
                    // Kamera drehen entfernt — jetzt per Long-Press auf dem
                    // Kamera-Button in der Control-Bar (kein Duplikat).
                    // Co-Watch
                    _MoreActionTile(
                      icon: Icons.tv_rounded,
                      title: 'Co-Watch',
                      subtitle: CoWatchService.instance.active
                          ? 'YouTube-Video läuft — Tippen zum Verwalten'
                          : 'YouTube-Video gemeinsam anschauen',
                      active: CoWatchService.instance.active,
                      accent: accent,
                      enabled: isConnected,
                      onTap: () {
                        Navigator.pop(ctx);
                        onCoWatch();
                      },
                    ),
                    // Aufnahme
                    ValueListenableBuilder<RecordingState>(
                      valueListenable: RecordingService.instance.stateNotifier,
                      builder: (_, recState, __) {
                        final isRec = recState == RecordingState.recording;
                        final isBusy = recState == RecordingState.starting ||
                            recState == RecordingState.stopping;
                        return _MoreActionTile(
                          icon: isRec
                              ? Icons.stop_circle_rounded
                              : Icons.fiber_manual_record_rounded,
                          title:
                              isRec ? 'Aufnahme stoppen' : 'Aufnahme starten',
                          subtitle: isRec
                              ? 'Laufende Aufnahme beenden'
                              : isBusy
                                  ? 'Bitte warten…'
                                  : 'Gesprächsaufnahme starten (MP4)',
                          active: isRec,
                          accent: const Color(0xFFFF1744),
                          enabled: isConnected && !isBusy,
                          onTap: () {
                            Navigator.pop(ctx);
                            if (isRec) {
                              RecordingService.instance.stopRecording();
                            } else {
                              RecordingService.instance
                                  .startRecording(roomName);
                            }
                          },
                        );
                      },
                    ),
                    SizedBox(height: MediaQuery.of(ctx).padding.bottom + 20),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isConnected = service.isConnected;
    final accent = WbDesign.accent(world);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: WbDesign.surfaceAlt(world).withValues(alpha: 0.92),
            border: Border(
              top: BorderSide(color: accent.withValues(alpha: 0.15), width: 1),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.rw(20),
                vertical: 14,
              ),
              // Auf schmalen Telefonen passt die Button-Reihe sonst nicht in
              // die Breite (Overflow). LayoutBuilder + horizontales Scrollen
              // garantieren: passt sie rein -> bleibt sie spaceEvenly verteilt,
              // passt sie nicht -> wird scrollbar statt zu clippen. Kein Button
              // wird entfernt, das prominente "Auflegen" bleibt erhalten.
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final row = Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ── Chat (mit Unread-Badge) ──
                      ValueListenableBuilder<int>(
                        valueListenable:
                            InCallChatService.instance.unreadNotifier,
                        builder: (_, unread, __) => Stack(
                          clipBehavior: Clip.none,
                          children: [
                            _CtrlBtn(
                              icon: chatVisible
                                  ? Icons.chat_bubble_rounded
                                  : Icons.chat_bubble_outline_rounded,
                              label: 'Chat',
                              active: chatVisible,
                              activeColor: accent,
                              enabled: isConnected,
                              onTap: onToggleChat,
                            ),
                            if (!chatVisible && unread > 0)
                              Positioned(
                                top: -2,
                                right: -2,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  constraints: const BoxConstraints(
                                      minWidth: 18, minHeight: 18),
                                  decoration: WBBoxDecoration(
                                    color: const Color(0xFFFF1744),
                                    borderRadius: BorderRadius.circular(9),
                                    border: Border.all(
                                        color: WbDesign.surfaceAlt(world),
                                        width: 1.5),
                                  ),
                                  child: Text(
                                    unread > 99 ? '99+' : '$unread',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      // ── Mikrofon (Tap = Toggle, Long-Press = PTT) ──
                      _CtrlBtn(
                        icon: service.micEnabled
                            ? Icons.mic_rounded
                            : Icons.mic_off_rounded,
                        label: service.pttActive
                            ? 'Sprechtaste'
                            : (service.micEnabled
                                ? 'Mikrofon an'
                                : 'Stummschalten'),
                        active: service.micEnabled || service.pttActive,
                        activeColor: service.pttActive
                            ? const Color(0xFF00E676)
                            : accent,
                        enabled: isConnected,
                        onTap: () => service.toggleMicrophone(),
                        onLongPressStart: () => service.pttPress(),
                        onLongPressEnd: () => service.pttRelease(),
                      ),
                      // ── Kamera (Tap = an/aus, Lang druecken = drehen) ──
                      _CtrlBtn(
                        icon: service.cameraEnabled
                            ? Icons.videocam_rounded
                            : Icons.videocam_off_rounded,
                        label:
                            service.cameraEnabled ? 'Kamera an' : 'Kamera aus',
                        semanticHint: 'Lang drücken: drehen',
                        active: service.cameraEnabled,
                        activeColor: accent,
                        enabled: isConnected,
                        onTap: () => service.toggleCamera(),
                        // Long-press: rotate camera when on; otherwise toggle it on.
                        onLongPress: () async {
                          if (!service.cameraEnabled) {
                            await service.toggleCamera();
                            return;
                          }
                          await service.switchCamera();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Kamera gedreht'),
                              duration: Duration(seconds: 1),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                      // ── Hand heben (Tap = melden/zurueckziehen) ──
                      _CtrlBtn(
                        icon: service.handRaised
                            ? Icons.front_hand_rounded
                            : Icons.front_hand_outlined,
                        label: service.handRaised ? 'Hand unten' : 'Hand heben',
                        active: service.handRaised,
                        activeColor: const Color(0xFFFFB300),
                        enabled: isConnected,
                        onTap: () => service.toggleHandRaised(),
                      ),
                      // ── Auflegen (immer sichtbar, prominent) ──
                      _CtrlBtn(
                        icon: Icons.call_end_rounded,
                        label: 'Auflegen',
                        active: false,
                        enabled: true,
                        isDanger: true,
                        isLarge: true,
                        onTap: onLeave,
                      ),
                    ],
                  );
                  // Passt die Reihe in die verfuegbare Breite -> volle Breite
                  // mit spaceEvenly. Andernfalls horizontal scrollbar machen,
                  // damit nichts abgeschnitten wird.
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const ClampingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minWidth: constraints.maxWidth),
                      child: row,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Zeile im "Mehr Aktionen"-Sheet.
class _MoreActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool active;
  final Color accent;
  final bool enabled;
  final int badgeCount;
  final VoidCallback onTap;

  const _MoreActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.active,
    required this.accent,
    required this.enabled,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 48,
                  height: 48,
                  decoration: WBBoxDecoration(
                    color: active
                        ? accent.withValues(alpha: 0.20)
                        : Colors.white.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: active
                          ? accent.withValues(alpha: 0.45)
                          : Colors.white.withValues(alpha: 0.10),
                    ),
                    boxShadow: active
                        ? [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.25),
                              blurRadius: 12,
                              spreadRadius: 1,
                            )
                          ]
                        : null,
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: !enabled
                        ? Colors.white.withValues(alpha: 0.25)
                        : (active ? accent : Colors.white),
                  ),
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1),
                      decoration: WBBoxDecoration(
                        color: const Color(0xFFFF1744),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.black, width: 1.5),
                      ),
                      child: Text(
                        badgeCount > 9 ? '9+' : '$badgeCount',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: !enabled
                          ? WbDesign.textDisabled
                          : (active ? accent : Colors.white),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: !enabled
                          ? WbDesign.textDisabled
                          : WbDesign.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            if (active)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.6),
                      blurRadius: 6,
                    ),
                  ],
                ),
              )
            else if (!enabled)
              Icon(Icons.lock_outline_rounded,
                  color: WbDesign.textDisabled, size: 16),
          ],
        ),
      ),
    );
  }
}

/// 💖 Bundle 4: Reactions-Picker als Bottom-Sheet — pro Welt eigener
/// Emoji-Set (Energie eher esoterisch, Materie eher kraftvoll).
void _showReactionsPicker(
    BuildContext context, String world, LiveKitCallService service) {
  final emojis = world == 'energie' ? kEnergieReactions : kMaterieReactions;
  final accent = WbDesign.accent(world);
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          decoration: BoxDecoration(
            color: WbDesign.surface(world).withValues(alpha: 0.92),
            border: Border(
              top: BorderSide(color: accent.withValues(alpha: 0.3), width: 1),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag-Handle
              Container(
                width: 36,
                height: 4,
                decoration: WBBoxDecoration(
                  color: WbDesign.textTertiary.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: accent, size: 18),
                  const SizedBox(width: 8),
                  Text('Reaktion senden',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      )),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  for (final e in emojis)
                    _ReactionEmojiBtn(
                      emoji: e,
                      accent: accent,
                      onTap: () {
                        service.sendReaction(e);
                        Navigator.pop(ctx);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ReactionEmojiBtn extends StatelessWidget {
  final String emoji;
  final Color accent;
  final VoidCallback onTap;
  const _ReactionEmojiBtn({
    required this.emoji,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: 56,
          height: 56,
          decoration: WBBoxDecoration(
            color: accent.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: accent.withValues(alpha: 0.30)),
          ),
          alignment: Alignment.center,
          child: PlainText(emoji, style: const TextStyle(fontSize: 28)),
        ),
      ),
    );
  }
}

// ── Smart-Mehr-Button: zeigt aktive Sekundär-Feature-Badges ─────────────────

class _CtrlBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color? activeColor;
  final bool enabled;
  final bool isDanger;

  /// Wenn true → größeres Auflegen-Format (64×64 px, größeres Icon).
  final bool isLarge;
  final VoidCallback? onTap;
  // 🎙️ B12: Push-to-Talk Long-Press
  final VoidCallback? onLongPressStart;
  final VoidCallback? onLongPressEnd;
  // 📷 Simple long-press (e.g. camera rotate). Distinct from PTT start/end so
  // both behaviours can coexist without interfering.
  final VoidCallback? onLongPress;
  // Optional accessibility/long-press hint surfaced via Semantics (e.g.
  // "Lang druecken: drehen") without cluttering the tiny visible label.
  final String? semanticHint;

  const _CtrlBtn({
    required this.icon,
    required this.label,
    required this.active,
    required this.enabled,
    this.activeColor,
    this.isDanger = false,
    this.isLarge = false,
    this.onTap,
    this.onLongPressStart,
    this.onLongPressEnd,
    this.onLongPress,
    this.semanticHint,
  });

  @override
  Widget build(BuildContext context) {
    // Auf kleinen Telefonen Buttons/Icons/Labels verkleinern, damit die
    // gesamte Control-Bar-Reihe in die Breite passt (kein Overflow). Tablets
    // skalieren leicht hoch. rw/rf sind geclamped -> nie zu klein/gross.
    final double btnSize = context.rw(isLarge ? 64 : 54);
    final double iconSize = context.rw(isLarge ? 26 : 22);
    final double labelSize = context.rf(9.5);

    final Color bg = isDanger
        ? const Color(0xFFFF1744)
        : (active && activeColor != null
            ? activeColor!.withValues(alpha: 0.22)
            : Colors.white.withValues(alpha: 0.08));
    final Color iconColor = !enabled
        ? Colors.white.withValues(alpha: 0.25)
        : isDanger
            ? Colors.white
            : (active && activeColor != null ? activeColor! : Colors.white);
    final Color labelColor = !enabled
        ? WbDesign.textDisabled
        : (active && activeColor != null
            ? activeColor!
            : WbDesign.textTertiary);

    return Semantics(
      label: semanticHint != null ? '$label. $semanticHint' : label,
      button: true,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        onLongPress:
            (enabled && onLongPress != null) ? () => onLongPress!() : null,
        onLongPressStart: (enabled && onLongPressStart != null)
            ? (_) => onLongPressStart!()
            : null,
        onLongPressEnd: (enabled && onLongPressEnd != null)
            ? (_) => onLongPressEnd!()
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: btnSize,
              height: btnSize,
              decoration: BoxDecoration(
                color: bg,
                shape: BoxShape.circle,
                border: isDanger
                    ? null
                    : Border.all(
                        color: active && activeColor != null
                            ? activeColor!.withValues(alpha: 0.40)
                            : WbDesign.borderMedium,
                        width: 1.5,
                      ),
                boxShadow: isDanger
                    ? [
                        BoxShadow(
                          color:
                              const Color(0xFFFF1744).withValues(alpha: 0.50),
                          blurRadius: isLarge ? 24 : 16,
                          spreadRadius: isLarge ? 4 : 2,
                        ),
                      ]
                    : (active && activeColor != null
                        ? [
                            BoxShadow(
                              color: activeColor!.withValues(alpha: 0.25),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ]
                        : null),
              ),
              child: Icon(icon, color: iconColor, size: iconSize),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                color: isDanger ? const Color(0xFFFF6B6B) : labelColor,
                fontSize: labelSize,
                fontWeight:
                    (active || isDanger) ? FontWeight.w700 : FontWeight.w400,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// STATUS VIEW (Connecting / Error / Disconnected)
// ═══════════════════════════════════════════════════════════════════════════
