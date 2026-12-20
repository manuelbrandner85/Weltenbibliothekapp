// Keeps the newest chat message in sight.
//
// A chat list builds its items lazily and does not know the full height of
// what lies below. One scroll to the end can therefore stop short, and when
// the keyboard opens the list gets shorter while its offset stays: the newest
// message slides out of view. Both are handled here, for every chat.

import 'dart:async';

import 'package:flutter/material.dart';

/// Scrolls to the real end: once animated, then corrects until nothing is
/// left below. Stops when the person scrolls. Call it after setState.
void scrollChatToEnd(
  ScrollController scroll, {
  Duration duration = const Duration(milliseconds: 250),
}) {
  final binding = WidgetsBinding.instance;
  binding.addPostFrameCallback((_) async {
    if (scroll.positions.length != 1) return;
    await scroll.animateTo(scroll.position.maxScrollExtent,
        duration: duration, curve: Curves.easeOut);
    for (var i = 0; i < 8; i++) {
      await binding.endOfFrame;
      if (scroll.positions.length != 1) return;
      final p = scroll.position;
      if (p.extentAfter < 1 || p.isScrollingNotifier.value) return;
      scroll.jumpTo(p.maxScrollExtent);
    }
  });
  binding.ensureVisualUpdate();
}

/// Around a chat list: whoever is at the end stays there when the list
/// becomes shorter or taller (keyboard, banners, a growing input).
class ChatStayAtEnd extends StatefulWidget {
  const ChatStayAtEnd(
      {super.key, required this.controller, required this.child});

  final ScrollController controller;
  final Widget child;

  @override
  State<ChatStayAtEnd> createState() => _ChatStayAtEndState();
}

class _ChatStayAtEndState extends State<ChatStayAtEnd> {
  bool _atEnd = true;
  double? _height;

  bool _seen(ScrollMetrics m, int depth) {
    if (depth != 0 || m.axis != Axis.vertical) return false;
    final resized = _height != null && m.viewportDimension != _height;
    _height = m.viewportDimension;
    if (resized && _atEnd) {
      final c = widget.controller;
      if (c.positions.length == 1 && c.position.extentAfter > 0) {
        c.jumpTo(c.position.maxScrollExtent);
      }
      return false;
    }
    _atEnd = m.extentAfter < 80;
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => _seen(n.metrics, n.depth),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (n) => _seen(n.metrics, n.depth),
          child: widget.child,
        ),
      );
}
