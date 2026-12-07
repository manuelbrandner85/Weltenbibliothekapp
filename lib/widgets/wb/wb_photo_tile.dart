// Tile with the photo of a tool .

import 'package:flutter/material.dart';

import '../animations/wb_tap_scale.dart';
import 'wb_box_decoration.dart';
import 'wb_remote_picture.dart';

/// Photo of a tool outside the Spirit page (tools/video/tool_photos.py).
String wbToolPhoto(String name) => 'assets/images/tools/$name.webp';

/// Fills the box its parent gives it.
class WBPhotoTile extends StatelessWidget {
  const WBPhotoTile({
    super.key,
    required this.photo,
    required this.world,
    required this.icon,
    required this.label,
    required this.sub,
    required this.onTap,
    this.badge = 0,
  });

  final String photo;
  final WBWorld world;

  /// Shown until the photo is there.
  final IconData icon;
  final String label;
  final String sub;
  final int badge;
  final VoidCallback onTap;

  static const _radius = 16.0;
  static const _shadow = [Shadow(color: Color(0xE6000000), blurRadius: 6)];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: WbTapScale(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF101114),
            borderRadius: BorderRadius.circular(_radius),
            boxShadow: const [
              BoxShadow(
                color: Color(0x8C000000),
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (_, box) => Stack(
              fit: StackFit.expand,
              children: [
                Padding(
                  padding: const EdgeInsets.zero,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(_radius),
                    child: WBRemotePicture(
                      photo,
                      width: box.maxWidth,
                      height: box.maxHeight,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, 0.6),
                      fallback: Center(
                        child: Icon(icon, color: Colors.white54, size: 30),
                      ),
                    ),
                  ),
                ),
                // Only as dark as the label needs.
                DecoratedBox(
                  decoration: WBFrameDecoration(
                    radius: _radius,
                    shade: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x00000000),
                        Color(0xB3060709),
                        Color(0xE6060709),
                      ],
                      stops: [0.35, 0.68, 1],
                    ),
                  ),
                ),
                Positioned(
                  left: 13,
                  right: 11,
                  bottom: 11,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFF3EFE6),
                          fontSize: 16,
                          height: 1.15,
                          fontWeight: FontWeight.w600,
                          shadows: _shadow,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sub,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFC9C4B8),
                          fontSize: 13,
                          shadows: _shadow,
                        ),
                      ),
                    ],
                  ),
                ),
                if (badge > 0)
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3EFE6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        badge > 9 ? '9+' : '$badge',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF15161A),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Row of a list: small photo, name and one sentence that is never cut off.
class WBPhotoRow extends StatelessWidget {
  const WBPhotoRow({
    super.key,
    required this.photo,
    required this.icon,
    required this.label,
    required this.sub,
    required this.onTap,
  });

  final String photo;

  /// Shown until the photo is there.
  final IconData icon;
  final String label;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: WBRemotePicture(
                  photo,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, 0.4),
                  fallback: ColoredBox(
                    color: const Color(0xFF1A1B1F),
                    child: Center(
                      child: Icon(icon, color: Colors.white54, size: 24),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      style: const TextStyle(
                        color: Color(0xFFB9B6BE),
                        fontSize: 14,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ],
          ),
        ),
      ),
    );
  }
}
