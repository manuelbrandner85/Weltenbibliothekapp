import 'package:flutter/material.dart';

import '../../config/wb_design.dart';

/// Display metadata for the four worlds, shared by small labels and pills.
///
/// Names, emoji and accent colours match the rest of the app
/// (global profile dashboard, world screens, [WbDesign.accent]).
const wbWorldKeys = ['materie', 'energie', 'vorhang', 'ursprung'];

/// German display name of [world], e.g. `Vorhang`. Unknown keys fall back to
/// a capitalised version of the key; null/empty gives an empty string.
String wbWorldName(String? world) {
  switch (world) {
    case 'materie':
      return 'Materie';
    case 'energie':
      return 'Energie';
    case 'vorhang':
      return 'Vorhang';
    case 'ursprung':
      return 'Ursprung';
  }
  if (world == null || world.isEmpty) return '';
  return world[0].toUpperCase() + world.substring(1);
}

/// Emoji symbol of [world] (colour-blind friendly marker next to the name).
String wbWorldEmoji(String? world) {
  switch (world) {
    case 'materie':
      return '🌍';
    case 'energie':
      return '✨';
    case 'vorhang':
      return '🎭';
    case 'ursprung':
      return '🌌';
  }
  return '🌐';
}

/// Accent colour of [world]; unknown worlds get a neutral grey.
Color wbWorldColor(String? world) {
  if (world == null || !wbWorldKeys.contains(world)) return Colors.blueGrey;
  return WbDesign.accent(world);
}
