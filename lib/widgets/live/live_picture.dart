// Photo of the live room of a world, dark enough for text on top.

import 'package:flutter/material.dart';

import '../wb/wb_remote_picture.dart';

class LivePicture extends StatelessWidget {
  const LivePicture(this.asset, {super.key, this.child, this.shade = 0.55});

  LivePicture.room(String world, {super.key, this.child, this.shade = 0.55})
      : asset = 'assets/live/room_$world.webp';

  final String asset;
  final Widget? child;

  /// Darkness over the photo, 0 to 1.
  final double shade;

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Color(0xFF0B0908)),
          LayoutBuilder(
            builder: (_, box) => WBRemotePicture(
              asset,
              width: box.maxWidth,
              height: box.maxHeight,
              fit: BoxFit.cover,
              fallback: const SizedBox.shrink(),
            ),
          ),
          ColoredBox(color: Colors.black.withValues(alpha: shade)),
          if (child != null) child!,
        ],
      );
}
