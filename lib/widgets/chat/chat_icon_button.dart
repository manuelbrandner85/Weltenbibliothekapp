// One icon control for the chat header and the message bar.
//
// 48 x 48 touch area, a calm glyph in the secondary text colour, and an
// optional round body for the main action (send, record). Every control
// carries a German hint that screen readers read out as well.

import 'package:flutter/material.dart';

class ChatIconButton extends StatelessWidget {
  const ChatIconButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.icon,
    this.child,
    this.color,
    this.fill,
    this.onLongPress,
    this.size = 22,
  }) : assert(icon != null || child != null);

  /// Short German hint; also the screen-reader label.
  final String tooltip;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final IconData? icon;

  /// Custom content instead of [icon] (e.g. a progress spinner).
  final Widget? child;

  /// Glyph colour; defaults to the secondary text colour.
  final Color? color;

  /// Round body behind the glyph (40 px); null = no body.
  final Color? fill;

  /// Glyph size.
  final double size;

  /// Touch area of every chat control.
  static const double touch = 48;

  /// Visible round body of a filled control.
  static const double body = 40;

  /// Secondary text colour of the chat chrome.
  static const Color secondary = Color(0xC7FFFFFF);

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final glyph = child ??
        Icon(icon, size: size, color: color ?? secondary);
    final visual = fill == null
        ? glyph
        : AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            width: body,
            height: body,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
            child: glyph,
          );
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        waitDuration: const Duration(milliseconds: 500),
        child: Material(
          type: MaterialType.transparency,
          child: InkResponse(
            onTap: onPressed,
            onLongPress: onLongPress,
            radius: touch / 2,
            child: SizedBox(
              width: touch,
              height: touch,
              child: Center(
                child: Opacity(opacity: enabled ? 1 : 0.45, child: visual),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
