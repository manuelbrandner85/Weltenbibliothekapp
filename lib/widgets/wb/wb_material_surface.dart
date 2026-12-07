// Panels and buttons of the Spirit pages in the calm material of the app.

import 'package:flutter/material.dart';

import 'wb_box_decoration.dart';

enum WBMaterial { slatePanel, slateChip, amethystChip, brassFrame }

class WBMaterialSurface extends StatelessWidget {
  const WBMaterialSurface(this.material, {super.key, this.child});

  final WBMaterial material;
  final Widget? child;

  static const double minSize = 44;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints:
            const BoxConstraints(minWidth: minSize, minHeight: minSize),
        child: DecoratedBox(
          decoration: switch (material) {
            WBMaterial.brassFrame => const WBFrameDecoration(radius: 16),
            WBMaterial.amethystChip => WBBoxDecoration(
                world: WBWorld.energie,
                color: const Color(0xFF7B5CC4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFA98BEB)),
              ),
            _ => WBBoxDecoration(
                world: WBWorld.energie,
                color: const Color(0xFF211B2C),
                borderRadius: BorderRadius.circular(16),
              ),
          },
          child: child,
        ),
      );
}

/// Sinks in slightly while touched, like a real key.
class WBPressable extends StatefulWidget {
  const WBPressable({
    super.key,
    required this.onTap,
    required this.child,
    this.selected,
    this.label,
  });

  final VoidCallback onTap;
  final Widget child;
  final bool? selected;
  final String? label;

  @override
  State<WBPressable> createState() => _WBPressableState();
}

class _WBPressableState extends State<WBPressable> {
  bool _down = false;

  void _set(bool v) {
    if (mounted && _down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        child: AnimatedScale(
          scale: _down ? 0.97 : 1,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}
