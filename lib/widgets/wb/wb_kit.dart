// WB component kit - shared building blocks for all four worlds.
//
// Import once:  import 'package:weltenbibliothek/widgets/wb/wb.dart';
//
// Every component reads colors from the WBCinematic tokens (context.wb)
// and the world palette, so a screen only says WHICH world it belongs to,
// never which hex color to use.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/wb_cinematic_tokens.dart';
import '../../theme/wb_theme_polish.dart';
import '../animations/wb_tap_scale.dart';
import 'wb_emoji_icon.dart';

export '../../theme/wb_cinematic_tokens.dart' show WBWorld;

/// Section title with optional eyebrow and trailing action
/// ("Alle anzeigen"). Replaces ad-hoc Row(Text, Spacer, TextButton) blocks.
class WBSectionHeader extends StatelessWidget {
  const WBSectionHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.world = WBWorld.neutral,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.fromLTRB(
      WBSpace.lg,
      WBSpace.xxl,
      WBSpace.lg,
      WBSpace.md,
    ),
  });

  final String title;
  final String? eyebrow;
  final WBWorld world;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final palette = context.wb.palette(world);
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (eyebrow != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        eyebrow!,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                          color: palette.label,
                        ),
                      ),
                    ),
                  Text(
                    title,
                    style: WBType.subtitle.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: context.onBg,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: () {
                WBHaptics.tap();
                onAction!();
              },
              style: TextButton.styleFrom(foregroundColor: palette.label),
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

/// Tappable tool / module tile: emoji or icon badge, title, subtitle,
/// world-tinted glass surface, press-scale + haptic. Min height 64dp.
class WBToolTile extends StatelessWidget {
  const WBToolTile({
    super.key,
    required this.title,
    this.subtitle,
    this.emoji,
    this.icon,
    this.world = WBWorld.neutral,
    this.accent,
    this.trailing,
    this.onTap,
    this.dense = false,
  });

  final String title;
  final String? subtitle;
  final String? emoji;
  final IconData? icon;
  final WBWorld world;

  /// Overrides the world color (e.g. category colors inside a world).
  final Color? accent;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final wb = context.wb;
    final color = accent ?? wb.palette(world).primary;
    final badge = dense ? 38.0 : 46.0;

    final body = Container(
      constraints: BoxConstraints(minHeight: dense ? 56 : 68),
      padding: EdgeInsets.symmetric(
        horizontal: WBSpace.md,
        vertical: dense ? WBSpace.sm : WBSpace.md,
      ),
      decoration: WBBoxDecoration(
        world: world == WBWorld.neutral ? null : world,
        borderRadius: BorderRadius.circular(WBRadius.md),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.16),
            wb.glassBase,
          ],
        ),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            width: badge,
            height: badge,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.18),
              border: Border.all(color: color.withValues(alpha: 0.45)),
            ),
            child: emoji != null
                ? WBEmojiIcon(emoji!, size: badge * 0.48)
                : Icon(icon ?? Icons.auto_awesome,
                    color: color, size: badge * 0.5),
          ),
          const SizedBox(width: WBSpace.md),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: dense ? 14 : 15,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    color: context.onBg,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      height: 1.3,
                      color: context.onBgSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: WBSpace.sm),
            trailing!,
          ] else if (onTap != null)
            Icon(Icons.chevron_right_rounded, color: context.onBgHint),
        ],
      ),
    );

    if (onTap == null) return body;
    return Semantics(
      button: true,
      label: subtitle == null ? title : '$title, $subtitle',
      excludeSemantics: true,
      child: WbTapScale(onTap: onTap, child: body),
    );
  }
}

/// Cinematic loading state: breathing world-colored orb + optional label.
/// Use for full-area loading instead of a bare CircularProgressIndicator.
class WBLoading extends StatefulWidget {
  const WBLoading({
    super.key,
    this.label,
    this.world = WBWorld.neutral,
    this.size = 56,
  });

  final String? label;
  final WBWorld world;
  final double size;

  @override
  State<WBLoading> createState() => _WBLoadingState();
}

class _WBLoadingState extends State<WBLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.wb.palette(widget.world);
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final s = widget.size;

    Widget orb(double t) => Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                palette.highlight.withValues(alpha: 0.9),
                palette.primary.withValues(alpha: 0.7),
                palette.deep.withValues(alpha: 0.0),
              ],
              stops: const [0.0, 0.45, 1.0],
            ),
            boxShadow: [
              BoxShadow(
                color: palette.primary.withValues(alpha: 0.25 + 0.3 * t),
                blurRadius: 18 + 18 * t,
                spreadRadius: 2 + 4 * t,
              ),
            ],
          ),
        );

    return Semantics(
      liveRegion: true,
      label: widget.label ?? 'Wird geladen',
      child: Center(
        // FittedBox gets the parent's bounded constraints here, so the orb
        // scales down inside tiny boxes (list rows, buttons, 24px slots).
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              reduce
                  ? orb(0.5)
                  : AnimatedBuilder(
                      animation: _c,
                      builder: (_, __) {
                        final t = Curves.easeInOut.transform(_c.value);
                        return Transform.scale(
                          scale: 0.86 + 0.14 * t,
                          child: orb(t),
                        );
                      },
                    ),
              if (widget.label != null) ...[
                const SizedBox(height: WBSpace.lg),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: Text(
                    widget.label!,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: context.onBgSecondary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Friendly error state with retry - never shows raw exception text.
class WBErrorState extends StatelessWidget {
  const WBErrorState({
    super.key,
    this.title = 'Das hat gerade nicht geklappt',
    this.message = 'Bitte prüfe deine Verbindung und versuche es erneut.',
    this.onRetry,
    this.world = WBWorld.neutral,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;
  final WBWorld world;

  @override
  Widget build(BuildContext context) {
    final palette = context.wb.palette(world);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(WBSpace.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded,
                size: 48, color: palette.label.withValues(alpha: 0.8)),
            const SizedBox(height: WBSpace.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: WBType.subtitle.copyWith(color: context.onBg),
            ),
            const SizedBox(height: WBSpace.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 1.4,
                color: context.onBgSecondary,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: WBSpace.xl),
              FilledButton.icon(
                onPressed: () {
                  WBHaptics.tap();
                  onRetry!();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: palette.primary,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Erneut versuchen'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Compact stat pill (value + label), e.g. streak, points, counts.
class WBStatPill extends StatelessWidget {
  const WBStatPill({
    super.key,
    required this.value,
    required this.label,
    this.emoji,
    this.world = WBWorld.neutral,
  });

  final String value;
  final String label;
  final String? emoji;
  final WBWorld world;

  @override
  Widget build(BuildContext context) {
    final palette = context.wb.palette(world);
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: WBSpace.md,
          vertical: WBSpace.sm,
        ),
        decoration: WBBoxDecoration(
          borderRadius: BorderRadius.circular(WBRadius.pill),
          color: palette.primary.withValues(alpha: 0.14),
          border: Border.all(color: palette.primary.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (emoji != null) ...[
              WBEmojiIcon(emoji!, size: 16),
              const SizedBox(width: 6),
            ],
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: context.onBg,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: context.onBgSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Soft cross-fade between tab bodies (220ms fade + 12px rise).
/// Wrap `tabs[index]` with it; [index] drives the transition key.
/// Respects reduce-motion (switches instantly).
class WBTabSwitcher extends StatelessWidget {
  const WBTabSwitcher({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return AnimatedSwitcher(
      duration: reduce ? Duration.zero : const Duration(milliseconds: 220),
      switchInCurve: WBMotion.enterCurve,
      switchOutCurve: Curves.easeIn,
      // Only the incoming tab is laid out at full size; the outgoing one
      // fades on top without affecting layout.
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.expand,
        children: [...previous, if (current != null) current],
      ),
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.015),
            end: Offset.zero,
          ).animate(anim),
          child: child,
        ),
      ),
      child: KeyedSubtree(key: ValueKey<int>(index), child: child),
    );
  }
}
