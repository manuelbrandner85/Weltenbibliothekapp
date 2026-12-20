// Keeps room for the messages.
//
// Live card, pinned notes, summary and topics stand above the messages. On
// small phones or with large writing they used to fill the page, and nobody
// could read the chat. Here they get a fixed share and scroll inside it.

import 'package:flutter/widgets.dart';

class ChatRoomSpace extends StatelessWidget {
  const ChatRoomSpace({super.key, required this.builder});

  /// Builds the page for the height there is.
  final Widget Function(BuildContext context, ChatSpace space) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) => builder(
          context,
          ChatSpace(
            box.maxHeight,
            MediaQuery.textScalerOf(context).scale(16) / 16,
          ),
        ),
      );
}

class ChatSpace {
  const ChatSpace(this.height, this.textScale);
  final double height;
  final double textScale;

  /// Small phone, large writing or open keyboard: one slim line for Live.
  bool get tight => height / textScale < 560;

  /// Most height for everything above the messages.
  double get topMax => height * (tight ? 0.26 : 0.34);

  /// Height of the running polls below the messages.
  double get polls => (height * 0.25).clamp(0.0, 180.0);
}

/// Everything above the messages, never higher than [maxHeight].
class ChatTopArea extends StatelessWidget {
  const ChatTopArea({
    super.key,
    required this.maxHeight,
    required this.children,
  });
  final double maxHeight;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          primary: false,
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      );
}
