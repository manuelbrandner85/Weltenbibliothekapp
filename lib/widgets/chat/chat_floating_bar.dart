// Floating glass shell for the chat input: it hovers over the room photo
// with rounded corners, a soft neutral shadow and a quiet hairline, instead
// of a flat bar glued to the bottom edge.

import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'chat_world_style.dart';

class ChatFloatingBar extends StatelessWidget {
  const ChatFloatingBar({
    super.key,
    required this.style,
    required this.child,
    this.maxWidth = 760,
  });

  final ChatWorldStyle style;
  final Widget child;

  /// On tablets and in landscape the bar stays a readable width.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(28);
    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: style.barTone,
                      borderRadius: radius,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.09),
                      ),
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
