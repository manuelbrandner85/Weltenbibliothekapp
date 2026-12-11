/// Call avatar for people without a profile picture.
///
/// Every world has 16 photographed statue figures
/// (tools/blender/avatar_variants.py): five male, five female, three diverse
/// (features of both) and three neutral. The figure matches the gender set in
/// the profile; within that group the same person always gets the same one,
/// on every phone, because the choice is a fixed hash of their id.
library;

import 'dart:convert';

/// Gender from the profile. Sent to the other participants as the code.
enum WbGender {
  male('m', 'Männlich'),
  female('w', 'Weiblich'),
  diverse('d', 'Divers'),
  none('', 'Keine Angabe');

  const WbGender(this.code, this.label);
  final String code;
  final String label;

  static WbGender fromCode(String? code) => WbGender.values
      .firstWhere((g) => g.code == code && code != '', orElse: () => none);
}

/// Figure numbers per gender, the same order as FIGURES in
/// tools/blender/avatar_variants.py. "Keine Angabe" gets the neutral ones.
const Map<WbGender, List<int>> wbCallFigures = {
  WbGender.male: [3, 6, 9, 11, 14],
  WbGender.female: [2, 4, 8, 12, 15],
  WbGender.diverse: [7, 10, 16],
  WbGender.none: [1, 5, 13],
};

const _worlds = {'materie', 'energie', 'vorhang', 'ursprung'};

/// Stable 32-bit FNV-1a hash. String.hashCode may differ between platforms,
/// this one does not.
int wbStableHash(String text) {
  var h = 0x811c9dc5;
  for (final b in utf8.encode(text)) {
    h ^= b;
    // h * 0x01000193, split so it stays exact on the web build too.
    h = (((h << 24) & 0xffffffff) + h * 0x193) & 0xffffffff;
  }
  return h;
}

/// Figure number for [key] (user id, else name) within [gender]'s group.
int wbCallAvatarIndex(String key, [WbGender gender = WbGender.none]) {
  final group = wbCallFigures[gender]!;
  return group[key.isEmpty ? 0 : wbStableHash(key) % group.length];
}

/// Figure number sent to the other participants instead of the gender:
/// 1..16, or null when [raw] is not a valid number.
int? wbParseFigure(String? raw) {
  final n = int.tryParse(raw ?? '');
  return (n != null && n >= 1 && n <= 16) ? n : null;
}

/// Asset path of figure number [figure] in [world].
String wbCallFigureAsset(String world, int figure) {
  final w = _worlds.contains(world) ? world : 'materie';
  return 'assets/images/avatars3d/avatar_${w}_${figure.toString().padLeft(2, '0')}.webp';
}

/// Asset path of the figure for [key] in [world].
String wbCallAvatarAsset(String world, String key,
    [WbGender gender = WbGender.none]) {
  final w = _worlds.contains(world) ? world : 'materie';
  final n = wbCallAvatarIndex(key, gender).toString().padLeft(2, '0');
  return 'assets/images/avatars3d/avatar_${w}_$n.webp';
}
