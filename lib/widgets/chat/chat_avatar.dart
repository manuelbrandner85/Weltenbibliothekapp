// Round profile picture for the chat with a ring in the colour of the world.
//
// Shows the uploaded photo, else the chosen emoji, else the first letters of
// the name. A small dot shows who is online.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'chat_world_style.dart';

class ChatAvatar extends StatelessWidget {
  const ChatAvatar({
    super.key,
    required this.name,
    required this.style,
    this.imageUrl,
    this.emoji,
    this.size = 38,
    this.online = false,
    this.onTap,
  });

  final String name;
  final ChatWorldStyle style;
  final String? imageUrl;
  final String? emoji;
  final double size;
  final bool online;
  final VoidCallback? onTap;

  /// Up to two first letters of a name, "?" without a name.
  static String initialsOf(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'[\s_\-.]+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first.characters.first.toUpperCase();
    if (parts.length == 1) return first;
    return first + parts[1].characters.first.toUpperCase();
  }

  /// A steady colour for a name, so a person always looks the same.
  static Color toneOf(String name, Color accent) {
    var h = 0;
    for (final c in name.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    final hsl = HSLColor.fromColor(accent);
    return hsl
        .withHue((hsl.hue + (h % 70) - 35) % 360)
        .withSaturation((hsl.saturation * 0.7).clamp(0.25, 0.8))
        .withLightness(0.26)
        .toColor();
  }

  bool get _hasEmoji {
    final e = emoji?.trim() ?? '';
    return e.isNotEmpty && e != '👤';
  }

  @override
  Widget build(BuildContext context) {
    final ring = size * 0.075;
    final inner = size - ring * 2;
    final url = imageUrl?.trim() ?? '';
    final tone = toneOf(name, style.accent);

    Widget fallback() => Container(
          color: tone,
          alignment: Alignment.center,
          child: _hasEmoji
              ? Text(emoji!.trim(),
                  style: TextStyle(fontSize: inner * 0.5, height: 1))
              : Text(
                  initialsOf(name),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: inner * 0.38,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
        );

    final face = ClipOval(
      child: SizedBox(
        width: inner,
        height: inner,
        child: url.startsWith('http')
            ? CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                memCacheWidth: (inner * 3).round(),
                placeholder: (_, __) => fallback(),
                errorWidget: (_, __, ___) => fallback(),
              )
            : fallback(),
      ),
    );

    final avatar = SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            padding: EdgeInsets.all(ring),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(
                colors: [
                  style.accent,
                  style.nameColor,
                  style.accent.withValues(alpha: 0.55),
                  style.accent,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: style.accent.withValues(alpha: 0.35),
                  blurRadius: size * 0.22,
                ),
              ],
            ),
            child: face,
          ),
          if (online)
            Positioned(
              right: -1,
              bottom: -1,
              child: Container(
                width: size * 0.3,
                height: size * 0.3,
                decoration: BoxDecoration(
                  color: const Color(0xFF34D399),
                  shape: BoxShape.circle,
                  border: Border.all(color: style.pageTone, width: 2),
                ),
              ),
            ),
        ],
      ),
    );

    return Semantics(
      button: onTap != null,
      label: online ? 'Profil von $name, online' : 'Profil von $name',
      child: onTap == null
          ? avatar
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              // Touch area of at least 44 px around a smaller picture.
              child: Padding(
                padding: EdgeInsets.all(size < 44 ? (44 - size) / 2 : 0),
                child: avatar,
              ),
            ),
    );
  }
}
