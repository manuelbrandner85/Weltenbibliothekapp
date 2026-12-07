// The "Kaninchenbau": a red burrow of rock and roots that pulls the visitor
// in while secret files swirl past (tools/blender/burrow.py). The film loops
// seamlessly.

import 'package:flutter/material.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_adaptive_backdrop.dart';
import 'package:weltenbibliothek/widgets/wb/wb_photo_tile.dart';
import 'package:weltenbibliothek/widgets/wb/wb_remote_picture.dart';

class KbShaft extends StatelessWidget {
  const KbShaft({super.key});

  static const _still = 'assets/worlds/kb_shaft.webp';

  @override
  Widget build(BuildContext context) => const RepaintBoundary(
        child: WbAdaptiveBackdrop(
          fallbackImage: _still,
          remoteStill: _still,
          videoAsset: 'assets/worlds/kb_shaft.mp4',
          forceVideo: true,
          voidColor: Colors.black,
          // Darker behind the texts, open around the centre.
          overlayGradient: RadialGradient(
            radius: 1.1,
            colors: [Color(0x59000000), Color(0x8C000000)],
          ),
        ),
      );
}

/// The hare of the Kaninchenbau in a brass ring.
class KbHare extends StatelessWidget {
  const KbHare({super.key, this.size = 92});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE2C48A),
              Color(0xFF7A5A2A),
              Color(0xFF2B2E33),
              Color(0xFFB08A4C),
            ],
            stops: [0, 0.4, 0.7, 1],
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0xB3000000),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: ClipOval(
          child: WBRemotePicture(
            wbToolPhoto('materie_hase'),
            width: size,
            height: size,
            fit: BoxFit.cover,
            semanticLabel: 'Kaninchenbau',
            fallback: const ColoredBox(color: Color(0xFF111213)),
          ),
        ),
      );
}
