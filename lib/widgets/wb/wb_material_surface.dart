// Panels, buttons and frames as photographed real material.
//
// The pictures come from tools/blender/ui_surfaces.py (3 px = 1 dp) and are
// stretched only in the middle, so the metal rim keeps its thickness. While a
// picture is loading or offline, a plain dark surface with a thin rim shows.

import 'package:flutter/material.dart';

import '../cinematic/wb_remote_asset.dart';

enum WBMaterial {
  slatePanel('panel'),
  slateChip('chip_stone'),
  amethystChip('chip_amethyst'),
  brassFrame('frame');

  const WBMaterial(this.file);

  final String file;

  String get asset => 'assets/images/materials/energie_$file.webp';
}

class WBMaterialSurface extends StatefulWidget {
  const WBMaterialSurface(this.material, {super.key, this.child});

  final WBMaterial material;
  final Widget? child;

  /// Smallest width and height: below this the corners would overlap.
  static const double minSize = 44;

  @override
  State<WBMaterialSurface> createState() => _WBMaterialSurfaceState();
}

class _WBMaterialSurfaceState extends State<WBMaterialSurface> {
  static const _corner = 21.0;
  static const _sizes = {
    WBMaterial.slatePanel: Size(360, 130),
    WBMaterial.slateChip: Size(140, 44),
    WBMaterial.amethystChip: Size(140, 44),
    WBMaterial.brassFrame: Size(180, 220),
  };
  static final Map<WBMaterial, MemoryImage> _images = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(WBMaterialSurface old) {
    super.didUpdateWidget(old);
    if (old.material != widget.material) _load();
  }

  void _load() {
    final m = widget.material;
    if (_images.containsKey(m)) return;
    WBRemoteAsset.bytes(m.asset).then((b) {
      _images.putIfAbsent(m, () => MemoryImage(b, scale: 3));
      if (mounted) setState(() {});
    }).catchError((Object _) {
      // keep the plain surface
    });
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.material;
    final image = _images[m];
    final size = _sizes[m]!;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: WBMaterialSurface.minSize,
        minHeight: WBMaterialSurface.minSize,
      ),
      child: DecoratedBox(
        decoration: image == null
            ? BoxDecoration(
                color: switch (m) {
                  WBMaterial.brassFrame => null,
                  WBMaterial.amethystChip => const Color(0xFF45306B),
                  _ => const Color(0xFF1A1624),
                },
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF8A734D)),
              )
            : BoxDecoration(
                image: DecorationImage(
                  image: image,
                  centerSlice: Rect.fromLTRB(_corner, _corner,
                      size.width - _corner, size.height - _corner),
                  filterQuality: FilterQuality.medium,
                ),
              ),
        child: widget.child,
      ),
    );
  }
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
