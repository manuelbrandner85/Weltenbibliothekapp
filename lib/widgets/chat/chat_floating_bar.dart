// Floating glass shell for the chat input: it hovers over the room photo
// with rounded corners, a soft shadow and a fine line in the world colour,
// instead of a flat bar glued to the bottom edge.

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
    final radius = BorderRadius.circular(26);
    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.45),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: style.accent.withValues(alpha: 0.14),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                    decoration: BoxDecoration(
                      color: style.barTone,
                      borderRadius: radius,
                      border: Border.all(
                        color: style.accent.withValues(alpha: 0.35),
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
