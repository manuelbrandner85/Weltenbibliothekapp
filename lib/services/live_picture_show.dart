// An own picture shown in a live instead of the profile picture.
//
// The person puts the address of the picture on the own LiveKit participant
// (attribute showPic). Every phone then shows it large over the whole room.
// Admins and moderators can make it small again: that list sits in the room
// metadata, which only the worker writes (workers/src/lib/live_stage.js).
library;

import 'dart:convert';

import '../config/api_config.dart';

const attrShowPic = 'showPic';
const attrShowPicAt = 'showPicAt';

final _file = RegExp(
    r'^/api/media/file/media/[^/?#]+/([0-9a-f-]{36})\.(?:jpg|png|gif|webp)$');

/// Id of a shown picture. Only files of our own upload route count, so
/// nobody can make other phones load a foreign address. '' when not valid.
String livePictureId(String? url, {String? server}) {
  if (url == null || url.isEmpty || url.length > 400) return '';
  final u = Uri.tryParse(url);
  final own = Uri.tryParse(server ?? ApiConfig.workerUrl);
  if (u == null || own == null) return '';
  if (u.scheme != 'https' || u.host != own.host) return '';
  if (u.hasQuery || u.hasFragment || u.userInfo.isNotEmpty) return '';
  return _file.firstMatch(u.path)?.group(1) ?? '';
}

/// Ids of the pictures the team made small.
Set<String> smallPictures(String? metadata) {
  if (metadata == null || metadata.isEmpty) return const {};
  try {
    final m = jsonDecode(metadata);
    final list = m is Map ? m['smallPics'] : null;
    if (list is List) return list.whereType<String>().toSet();
  } catch (_) {/* broken metadata counts as none */}
  return const {};
}

class ShownPicture {
  const ShownPicture({
    required this.identity,
    required this.name,
    required this.url,
    required this.id,
    required this.atMs,
    this.small = false,
  });

  final String identity;
  final String name;
  final String url;
  final String id;
  final int atMs;
  final bool small;
}

/// The picture that fills the room: the newest one that is not small.
ShownPicture? biggestPicture(Iterable<ShownPicture> all) {
  ShownPicture? best;
  for (final p in all) {
    if (p.small) continue;
    if (best == null ||
        p.atMs > best.atMs ||
        (p.atMs == best.atMs && p.identity.compareTo(best.identity) < 0)) {
      best = p;
    }
  }
  return best;
}
