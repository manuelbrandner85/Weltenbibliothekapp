// Where our embedded YouTube players say they are.
//
// YouTube refuses an embed that does not name the page it is on: since 2025
// such a player shows "Fehler 153 – Fehler bei der Konfiguration des
// Videoplayers". A page loaded from a bare HTML string has no address, so it
// is given the app's own Pages address (the same one that serves the app's
// pictures and sounds).

import 'cinematic/wb_remote_asset.dart';

const String ytEmbedOrigin = WBRemoteAsset.pagesBase;

/// Head tag so the embedded player receives our address as referrer.
const String ytReferrerMeta =
    '<meta name="referrer" content="strict-origin-when-cross-origin">';

final _ytId = RegExp(r'^[A-Za-z0-9_-]{11}$');

/// True for a real YouTube video id (11 characters of A-Z, a-z, 0-9, - and _).
bool isYoutubeId(String? id) => id != null && _ytId.hasMatch(id);

/// [id] if it is a real video id, otherwise empty. Ids go into the HTML of
/// the player page and can come from other people in a live (co-watch), so
/// nothing else may reach it.
String safeYoutubeId(String? id) => isYoutubeId(id) ? id! : '';

/// Plain embed address for the fallback iframe, with our address attached.
String ytEmbedUrl(String videoId, {bool autoplay = true}) =>
    'https://www.youtube.com/embed/${safeYoutubeId(videoId)}?'
    '${autoplay ? 'autoplay=1&' : ''}playsinline=1&rel=0&modestbranding=1'
    '&origin=${Uri.encodeComponent(ytEmbedOrigin)}'
    '&widget_referrer=${Uri.encodeComponent(ytEmbedOrigin)}';

const _playerHosts = {
  'www.youtube.com',
  'm.youtube.com',
  'youtube.com',
  'www.youtube-nocookie.com',
  'youtu.be',
  'accounts.google.com',
  'googleads.g.doubleclick.net',
};

/// Whether a player page may open [url]: our own address, YouTube and the
/// Google pages the player needs, compared by exact host. Everything else
/// stays outside.
bool ytPlayerMayOpen(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null) return false;
  if (uri.scheme == 'about' || uri.scheme == 'data') return true;
  if (uri.scheme != 'https' || uri.userInfo.isNotEmpty) return false;
  return uri.host == Uri.parse(ytEmbedOrigin).host ||
      _playerHosts.contains(uri.host) ||
      uri.host.endsWith('.googleapis.com');
}
