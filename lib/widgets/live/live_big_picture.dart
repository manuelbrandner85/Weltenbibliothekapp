// A picture somebody shows in the live, large over the whole room.

import 'dart:ui';

import 'package:flutter/material.dart';

import '../wb_cached_image.dart';

class LiveBigPicture extends StatelessWidget {
  const LiveBigPicture({
    super.key,
    required this.url,
    required this.name,
    this.own = false,
    this.onStop,
    this.onShrink,
    this.pictureBuilder,
  });

  final String url;
  final String name;
  final bool own;

  /// Own picture: stop showing it.
  final VoidCallback? onStop;

  /// Admins and moderators: make it small for everybody.
  final VoidCallback? onShrink;

  /// Draws the picture; null loads [url]. For previews and tests.
  final Widget Function(BoxFit fit)? pictureBuilder;

  Widget _picture(BoxFit fit) =>
      pictureBuilder?.call(fit) ??
      WbCachedImage(
        url,
        fit: fit,
        errorWidget: fit == BoxFit.cover
            ? const SizedBox.shrink()
            : const Center(
                child: Text('Das Bild lässt sich gerade nicht laden.',
                    style: TextStyle(color: Colors.white70, fontSize: 15)),
              ),
      );

  Widget _button(IconData icon, String label, VoidCallback onTap) =>
      FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          minimumSize: const Size(48, 48),
        ),
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
      );

  @override
  Widget build(BuildContext context) {
    final who = name.trim().isEmpty ? 'Mitglied' : name.trim();
    return Container(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // The same picture, blurred, fills the edges.
          ExcludeSemantics(
            child: ClipRect(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                child: _picture(BoxFit.cover),
              ),
            ),
          ),
          const ColoredBox(color: Color(0x73000000)),
          Semantics(
            image: true,
            label: own ? 'Dein Bild' : 'Bild von $who',
            child: _picture(BoxFit.contain),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 36, 16, 12),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0xCC000000)],
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      own ? 'Dein Bild, alle sehen es' : '$who zeigt ein Bild',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (own && onStop != null)
                    _button(Icons.close_rounded, 'Beenden', onStop!)
                  else if (!own && onShrink != null)
                    _button(Icons.zoom_out, 'Klein machen', onShrink!),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
