import 'package:flutter/material.dart';

import 'wb_box_decoration.dart';

/// The one quiet card of the app.
class WBPanel extends StatelessWidget {
  const WBPanel({
    super.key,
    required this.world,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
  });

  final WBWorld world;
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return DecoratedBox(
      decoration: WBBoxDecoration(
        world: world,
        color: const Color(0xFF15161A),
        borderRadius: radius,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
