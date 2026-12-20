// Back button of a world: from another tab it first goes to the start page.

import 'dart:async';

import 'package:flutter/widgets.dart';

/// Around a world page. Pages inside that use the back button themselves, for
/// example to close an open place on the map, call [taken], so that one press
/// does only one thing.
class WBBackHome extends StatefulWidget {
  const WBBackHome({
    super.key,
    required this.atHome,
    required this.onHome,
    required this.child,
  });

  final bool atHome;
  final VoidCallback onHome;
  final Widget child;

  /// A page inside has used this press. Does nothing outside of a world page.
  static void taken(BuildContext context) =>
      context.findAncestorStateOfType<_WBBackHomeState>()?._taken = true;

  @override
  State<WBBackHome> createState() => _WBBackHomeState();
}

class _WBBackHomeState extends State<WBBackHome> {
  bool _taken = false;

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: widget.atHome,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          // All pages hear about the same press, in no fixed order. Decide
          // after the last one had its turn.
          scheduleMicrotask(() {
            final taken = _taken;
            _taken = false;
            if (mounted && !taken && !widget.atHome) widget.onHome();
          });
        },
        child: widget.child,
      );
}
