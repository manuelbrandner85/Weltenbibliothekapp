part of '../livekit_group_call_screen.dart';

class _ControlBar extends StatelessWidget {
  final String world;
  final String roomName;
  final LiveKitCallService service;
  final VoidCallback onToggleChat;
  final bool chatVisible;
  // Everything else, sorted into groups.
  final VoidCallback onMore;
  final bool moreActive;
  final VoidCallback onLeave;

  const _ControlBar({
    required this.world,
    required this.roomName,
    required this.service,
    required this.onToggleChat,
    required this.chatVisible,
    required this.onMore,
    required this.moreActive,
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
              // Five equal slots, everything else waits behind "Mehr".
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Mikrofon (Tap = Toggle, Long-Press = PTT) ──
                  _CtrlBtn(
                    icon: service.micEnabled
                        ? Icons.mic_rounded
                        : Icons.mic_off_rounded,
                    label: service.pttActive
                        ? 'Sprechtaste'
                        : (service.micEnabled ? 'Mikro an' : 'Mikro aus'),
                    semanticLabel: service.pttActive
                        ? 'Sprechtaste'
                        : (service.micEnabled ? 'Mikrofon an' : 'Mikrofon aus'),
                    active: service.micEnabled || service.pttActive,
                    activeColor:
                        service.pttActive ? const Color(0xFF00E676) : accent,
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
                    label: service.cameraEnabled ? 'Kamera an' : 'Kamera aus',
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
                  // ── Chat (mit Unread-Badge) ──
                  ValueListenableBuilder<int>(
                    valueListenable: InCallChatService.instance.unreadNotifier,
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
                  // ── Mehr ──
                  _CtrlBtn(
                    icon: Icons.more_vert_rounded,
                    label: 'Mehr',
                    semanticLabel: 'Mehr Möglichkeiten öffnen',
                    active: moreActive,
                    activeColor: accent,
                    enabled: isConnected,
                    onTap: onMore,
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
                ].map((b) => Expanded(child: Center(child: b))).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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
    // One clear glyph style for every control (no mix of photos and glyphs).
    final double btnSize = isLarge ? 56 : 48;
    final double iconSize = isLarge ? 26 : 22;
    final double labelSize = context.rf(12);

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
              child: m.Icon(icon, color: iconColor, size: iconSize),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  color: isDanger ? const Color(0xFFFF6B6B) : labelColor,
                  fontSize: labelSize,
                  fontWeight:
                      (active || isDanger) ? FontWeight.w700 : FontWeight.w400,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
              ),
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
