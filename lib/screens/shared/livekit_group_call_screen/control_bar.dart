part of '../livekit_group_call_screen.dart';

class _ControlBar extends StatelessWidget {
  final String world;
  final String roomName;
  final LiveKitCallService service;
  final VoidCallback onToggleChat;
  final bool chatVisible;
  // Votes of the room, in every world.
  final VoidCallback onPolls;
  final bool pollsVisible;
  final VoidCallback onLeave;

  const _ControlBar({
    required this.world,
    required this.roomName,
    required this.service,
    required this.onToggleChat,
    required this.chatVisible,
    required this.onPolls,
    required this.pollsVisible,
    required this.onLeave,
  });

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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isConnected) _ReactionRow(world: world, service: service),
                  LayoutBuilder(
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
                                  semanticLabel: chatVisible
                                      ? 'Live-Chat schließen'
                                      : unread > 0
                                          ? 'Live-Chat öffnen, $unread neu'
                                          : 'Live-Chat öffnen',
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
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 18,
                                        minHeight: 18,
                                      ),
                                      decoration: WBBoxDecoration(
                                        color: const Color(0xFFFF1744),
                                        borderRadius: BorderRadius.circular(9),
                                        border: Border.all(
                                          color: WbDesign.surfaceAlt(world),
                                          width: 1.5,
                                        ),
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
                          // ── Umfrage (alle Welten) ──
                          _CtrlBtn(
                            icon: Icons.how_to_vote_outlined,
                            label: 'Umfrage',
                            semanticLabel: 'Umfrage beantworten',
                            active: pollsVisible,
                            activeColor: accent,
                            enabled: isConnected,
                            onTap: onPolls,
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
                                    : 'Mikrofon aus'),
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
                            label: service.cameraEnabled
                                ? 'Kamera an'
                                : 'Kamera aus',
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
                            label: service.handRaised
                                ? 'Hand unten'
                                : 'Hand heben',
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
                          constraints: BoxConstraints(
                            minWidth: constraints.maxWidth,
                          ),
                          child: row,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 💖 Bundle 4: Reactions-Picker als Bottom-Sheet — pro Welt eigener
/// Emoji-Set (Energie eher esoterisch, Materie eher kraftvoll).
void _showReactionsPicker(
  BuildContext context,
  String world,
  LiveKitCallService service,
) {
  final emojis = liveReactions[world] ?? kMaterieReactions;
  final accent = WbDesign.accent(world);
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => LiveTextTheme(
        child: ClipRRect(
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
                  Text(
                    'Reaktion senden',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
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
    )),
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

/// Quick reactions right above the buttons; the face opens all of them.
class _ReactionRow extends StatelessWidget {
  const _ReactionRow({required this.world, required this.service});

  final String world;
  final LiveKitCallService service;

  @override
  Widget build(BuildContext context) {
    final emojis = (liveReactions[world] ?? kMaterieReactions).take(4);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final e in emojis)
            Semantics(
              button: true,
              label: 'Reaktion senden: $e',
              excludeSemantics: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => service.sendReaction(e),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(
                    child: PlainText(e, style: const TextStyle(fontSize: 24)),
                  ),
                ),
              ),
            ),
          Semantics(
            button: true,
            label: 'Weitere Reaktionen',
            excludeSemantics: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => _showReactionsPicker(context, world, service),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  Icons.emoji_emotions_outlined,
                  color: WbDesign.textSecondary,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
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
  // Screen reader name when it differs from the short visible label.
  final String? semanticLabel;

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
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    // Auf kleinen Telefonen Buttons/Icons/Labels verkleinern, damit die
    // gesamte Control-Bar-Reihe in die Breite passt (kein Overflow). Tablets
    // skalieren leicht hoch. rw/rf sind geclamped -> nie zu klein/gross.
    // Never below 48 px, the smallest comfortable touch target.
    final double btnSize = math.max(48, context.rw(isLarge ? 64 : 54));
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
            : WbDesign.textSecondary);

    final name = semanticLabel ?? label;
    return Semantics(
      label: semanticHint != null ? '$name. $semanticHint' : name,
      button: true,
      enabled: enabled,
      excludeSemantics: true,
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
                          color: const Color(
                            0xFFFF1744,
                          ).withValues(alpha: 0.50),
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
