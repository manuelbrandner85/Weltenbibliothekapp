// The look of the live chat in each world.
//
// Every world has its own chat design (shape of the bubbles, colours, light
// of the room photo), all with white text that keeps at least WCAG AA
// contrast. The live chat screens of all four worlds take their look from
// here, so the worlds differ in look but share one chat system.

import 'package:flutter/material.dart';

import '../../theme/wb_cinematic_tokens.dart';

/// Kind of floating light over the room photo.
enum ChatMotes { dust, sparks, embers, mist }

class ChatWorldStyle {
  const ChatWorldStyle({
    required this.world,
    required this.designName,
    required this.accent,
    required this.nameColor,
    required this.ownBubble,
    required this.otherBubble,
    required this.otherBorder,
    required this.ownBorder,
    required this.corner,
    required this.tailCorner,
    required this.organic,
    required this.roomAsset,
    required this.pageTone,
    required this.glowColor,
    required this.glowCenter,
    required this.motes,
    required this.barTone,
  });

  final WBWorld world;

  /// Name of the design, shown in the appearance sheet.
  final String designName;

  /// Strong colour of the world (buttons, lines, own reactions).
  final Color accent;

  /// Light colour for names and small labels on dark bubbles (AA contrast).
  final Color nameColor;

  /// Gradient of own bubbles (white text on it).
  final List<Color> ownBubble;

  /// Fill of bubbles from others (white text on it).
  final Color otherBubble;
  final Color otherBorder;
  final Color? ownBorder;

  /// Corner radius of a bubble and of the corner pointing to the sender.
  final double corner;
  final double tailCorner;

  /// Uneven, hand-cut corners (Ursprung).
  final bool organic;

  /// Photo of the live room of the world.
  final String roomAsset;

  /// Plain page colour under the photo.
  final Color pageTone;

  /// Light of the room (lamp, aura, glow) and where it sits.
  final Color glowColor;
  final Alignment glowCenter;
  final ChatMotes motes;

  /// Glass colour of the floating message bar.
  final Color barTone;

  String get key => world.name;

  static const ChatWorldStyle materie = ChatWorldStyle(
    world: WBWorld.materie,
    designName: 'Labor',
    accent: Color(0xFF2F8BFF),
    nameColor: Color(0xFF9CC8FF),
    ownBubble: [Color(0xFF1456B8), Color(0xFF0B3577)],
    otherBubble: Color(0xE6161B23),
    otherBorder: Color(0x3360A5FF),
    ownBorder: Color(0x5590C2FF),
    corner: 12,
    tailCorner: 3,
    organic: false,
    roomAsset: 'assets/live/room_materie.webp',
    pageTone: Color(0xFF0D0F12),
    glowColor: Color(0xFF4FA3FF),
    glowCenter: Alignment(0.0, -1.1),
    motes: ChatMotes.dust,
    barTone: Color(0xCC10151D),
  );

  static const ChatWorldStyle energie = ChatWorldStyle(
    world: WBWorld.energie,
    designName: 'Aura',
    accent: Color(0xFFB45CFF),
    nameColor: Color(0xFFE2B8FF),
    ownBubble: [Color(0xFF7B2FBF), Color(0xFF4A1883)],
    otherBubble: Color(0xE61C1626),
    otherBorder: Color(0x33D29BFF),
    ownBorder: null,
    corner: 22,
    tailCorner: 8,
    organic: false,
    roomAsset: 'assets/live/room_energie.webp',
    pageTone: Color(0xFF0F0C15),
    glowColor: Color(0xFFC77DFF),
    glowCenter: Alignment(0.0, -0.2),
    motes: ChatMotes.sparks,
    barTone: Color(0xCC17101F),
  );

  static const ChatWorldStyle vorhang = ChatWorldStyle(
    world: WBWorld.vorhang,
    designName: 'Samtbühne',
    accent: Color(0xFFEBBE3A),
    nameColor: Color(0xFFF2CF6B),
    ownBubble: [Color(0xFF7E1F2C), Color(0xFF4A1019)],
    otherBubble: Color(0xE61E1714),
    otherBorder: Color(0x33EBBE3A),
    ownBorder: Color(0x99EBBE3A),
    corner: 14,
    tailCorner: 4,
    organic: false,
    roomAsset: 'assets/live/room_vorhang.webp',
    pageTone: Color(0xFF110E0C),
    glowColor: Color(0xFFFFC56B),
    glowCenter: Alignment(-1.0, -0.45),
    motes: ChatMotes.embers,
    barTone: Color(0xCC1A1310),
  );

  static const ChatWorldStyle ursprung = ChatWorldStyle(
    world: WBWorld.ursprung,
    designName: 'Steinkreis',
    accent: Color(0xFF2FD8B0),
    nameColor: Color(0xFF7FF0D2),
    ownBubble: [Color(0xFF136B58), Color(0xFF0B3D33)],
    otherBubble: Color(0xE6141E1B),
    otherBorder: Color(0x3360E8C8),
    ownBorder: null,
    corner: 18,
    tailCorner: 6,
    organic: true,
    roomAsset: 'assets/live/room_ursprung.webp',
    pageTone: Color(0xFF0A100E),
    glowColor: Color(0xFF6FE3C4),
    glowCenter: Alignment(0.6, -0.9),
    motes: ChatMotes.mist,
    barTone: Color(0xCC0D1613),
  );

  /// Direct messages between friends: night ink and warm gold like the calls.
  static const ChatWorldStyle direkt = ChatWorldStyle(
    world: WBWorld.neutral,
    designName: 'Zu zweit',
    accent: Color(0xFFE8C98A),
    nameColor: Color(0xFFF0D9A8),
    ownBubble: [Color(0xFF4F3D22), Color(0xFF372A17)],
    otherBubble: Color(0xFF1F1A29),
    otherBorder: Color(0x24FFFFFF),
    ownBorder: Color(0x55E8C98A),
    corner: 18,
    tailCorner: 5,
    organic: false,
    roomAsset: 'assets/live/room_materie.webp',
    pageTone: Color(0xFF0E0B16),
    glowColor: Color(0xFFE8C98A),
    glowCenter: Alignment(0.0, -1.1),
    motes: ChatMotes.dust,
    barTone: Color(0xF21A1522),
  );

  static ChatWorldStyle of(WBWorld world) {
    switch (world) {
      case WBWorld.energie:
        return energie;
      case WBWorld.vorhang:
        return vorhang;
      case WBWorld.ursprung:
        return ursprung;
      case WBWorld.materie:
      case WBWorld.neutral:
        return materie;
    }
  }

  static ChatWorldStyle byName(String world) {
    for (final w in WBWorld.values) {
      if (w.name == world) return of(w);
    }
    return materie;
  }

  /// Corners of a bubble. The corner pointing to the sender is small; a
  /// bubble that follows another of the same sender is flat at the top.
  BorderRadius bubbleRadius({required bool own, required bool grouped}) {
    final big = Radius.circular(corner);
    final tail = Radius.circular(tailCorner);
    if (organic) {
      // Hand-cut stone: no two corners alike.
      final a = Radius.circular(corner + 4);
      final b = Radius.circular(corner - 6);
      return own
          ? BorderRadius.only(
              topLeft: a,
              topRight: grouped ? tail : b,
              bottomLeft: b,
              bottomRight: tail)
          : BorderRadius.only(
              topLeft: grouped ? tail : b,
              topRight: a,
              bottomLeft: tail,
              bottomRight: b);
    }
    return own
        ? BorderRadius.only(
            topLeft: big,
            topRight: grouped ? tail : big,
            bottomLeft: big,
            bottomRight: tail)
        : BorderRadius.only(
            topLeft: grouped ? tail : big,
            topRight: big,
            bottomLeft: tail,
            bottomRight: big);
  }
}
