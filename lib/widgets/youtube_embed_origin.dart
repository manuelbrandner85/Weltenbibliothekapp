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

/// Plain embed address for the fallback iframe, with our address attached.
String ytEmbedUrl(String videoId, {bool autoplay = true}) =>
    'https://www.youtube.com/embed/$videoId?'
    '${autoplay ? 'autoplay=1&' : ''}playsinline=1&rel=0&modestbranding=1'
    '&origin=${Uri.encodeComponent(ytEmbedOrigin)}'
    '&widget_referrer=${Uri.encodeComponent(ytEmbedOrigin)}';
