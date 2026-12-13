/// 📺 B10.4 — Co-Watch Panel
///
/// Zeigt ein synchronisiertes YouTube-Video für alle Call-Teilnehmer.
/// Der Host steuert Play/Pause/Seek via DataChannel.
/// Alle anderen Teilnehmer empfangen Sync-Events und folgen automatisch.
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:webview_flutter/webview_flutter.dart';
// Platform-spezifischer Controller für Android-only Media-Autoplay-Setting.
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../config/wb_design.dart';
import '../data/materie_gespraech.dart';
import '../services/cowatch_service.dart';
import '../services/youtube_service.dart';
import 'youtube_embed_origin.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../utils/wb_network_image.dart';
import 'live/live_text.dart';
import 'wb_empty_text.dart';

class CoWatchPanel extends StatefulWidget {
  final String videoId;
  final String world;
  final bool isHost;
  final CoWatchService service;
  final VoidCallback onClose;

  const CoWatchPanel({
    super.key,
    required this.videoId,
    required this.world,
    required this.isHost,
    required this.service,
    required this.onClose,
  });

  @override
  State<CoWatchPanel> createState() => _CoWatchPanelState();
}

class _CoWatchPanelState extends State<CoWatchPanel> {
  late WebViewController _controller;
  StreamSubscription<CoWatchEvent>? _sub;
  bool _webViewReady = false;
  bool _loadError = false;

  @override
  void initState() {
    super.initState();
    _initWebView();
    _sub = widget.service.eventStream.listen(_onEvent);
  }

  void _initWebView() {
    _loadError = false;
    _webViewReady = false;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..addJavaScriptChannel(
        'CoWatchBridge',
        onMessageReceived: _onJsMessage,
      )
      ..setNavigationDelegate(NavigationDelegate(
        // Only the player itself; links inside it do not leave to other sites.
        onNavigationRequest: (request) {
          final ok = ytPlayerMayOpen(request.url);
          return ok ? NavigationDecision.navigate : NavigationDecision.prevent;
        },
        onPageFinished: (_) {
          if (mounted) {
            setState(() {
              _webViewReady = true;
              _loadError = false;
            });
          }
        },
        onWebResourceError: (error) {
          // Nur den Haupt-Frame als echten Fehler behandeln — YouTube lädt
          // viele Sub-Ressourcen, von denen einzelne fehlschlagen dürfen.
          if (error.isForMainFrame ?? false) {
            if (mounted) setState(() => _loadError = true);
          }
        },
      ))
      ..loadHtmlString(_buildHtml(widget.videoId), baseUrl: ytEmbedOrigin);

    // Autoplay ohne User-Geste erlauben — sonst startet das Video bei den
    // Teilnehmern nie automatisch (Android blockt sonst Media-Playback).
    // Nur auf Android verfügbar; iOS/andere ignorieren das stillschweigend.
    final platform = _controller.platform;
    if (platform is AndroidWebViewController) {
      platform.setMediaPlaybackRequiresUserGesture(false);
    }
  }

  /// Player neu laden (Retry nach Fehler).
  void _retry() {
    if (!mounted) return;
    setState(_initWebView);
  }

  void _onJsMessage(JavaScriptMessage msg) {
    if (!widget.isHost) return;
    // Host broadcastet Zustandsänderungen an alle Teilnehmer.
    try {
      final parts = msg.message.split(':');
      if (parts.length < 2) return;
      final event = parts[0];
      final position = double.tryParse(parts[1]) ?? 0.0;
      if (event == 'play') widget.service.broadcastPlay(position);
      if (event == 'pause') widget.service.broadcastPause(position);
      if (event == 'seek') widget.service.broadcastSeek(position);
    } catch (e) {
      if (kDebugMode) debugPrint('cowatch_panel: silent catch -> $e');
    }
  }

  void _onEvent(CoWatchEvent event) {
    // 'close' immer behandeln (auch wenn WebView noch nicht bereit ist) —
    // sonst bleibt das Panel bei manchen Teilnehmern offen.
    if (event.action == CoWatchAction.close) {
      widget.onClose();
      return;
    }
    if (!_webViewReady) return;
    // Der Host steuert selbst — eingehende Sync-Events (vom eigenen Broadcast
    // zurückgespiegelt) NICHT erneut auf den eigenen Player anwenden, sonst
    // entsteht eine Play/Pause-Schleife. Nur Nicht-Hosts folgen.
    if (widget.isHost) return;
    switch (event.action) {
      case CoWatchAction.play:
        _js('seekAndPlay(${event.position ?? 0});');
      case CoWatchAction.pause:
        _js('seekAndPause(${event.position ?? 0});');
      case CoWatchAction.seek:
        _js('seekTo(${event.position ?? 0});');
      default:
        break;
    }
  }

  void _js(String script) {
    _controller.runJavaScript(script).catchError((_) {});
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = WbDesign.accent(widget.world);
    return LiveTextTheme(
        child: ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: WBBoxDecoration(
            color: Colors.black.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: accent.withValues(alpha: 0.3), width: 1),
          ),
          child: Column(
            children: [
              // TopBar mit Titel + Schließen-Button
              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: WBBoxDecoration(
                  color: WbDesign.surface(widget.world).withValues(alpha: 0.9),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.play_circle_rounded, color: accent, size: 18),
                    const SizedBox(width: 8),
                    const Text(
                      'Zusammen schauen',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: kLiveTextSize,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (widget.isHost) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: WBBoxDecoration(
                          color: accent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Du steuerst',
                          style: TextStyle(
                            color: accent,
                            fontSize: kLiveMetaSize,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    IconButton(
                      tooltip: 'Schließen',
                      icon: const Icon(Icons.close_rounded,
                          color: Colors.white54, size: 20),
                      onPressed: () {
                        if (widget.isHost) widget.service.closeVideo();
                        widget.onClose();
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
              // YouTube WebView
              Expanded(
                child: Stack(
                  children: [
                    WebViewWidget(controller: _controller),
                    if (!_webViewReady && !_loadError) const WBLoading(),
                    // Freundliche Fehlermeldung + Retry statt roher Exception.
                    if (_loadError)
                      Container(
                        color: Colors.black.withValues(alpha: 0.85),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.wifi_off_rounded,
                                    color: Colors.white54, size: 40),
                                const SizedBox(height: 12),
                                const Text(
                                  'Video konnte nicht geladen werden.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: kLiveTextSize,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Prüfe deine Internetverbindung und versuche es erneut.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.6),
                                    fontSize: kLiveTextSize,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                FilledButton.icon(
                                  onPressed: _retry,
                                  icon: const Icon(Icons.refresh_rounded,
                                      size: 18),
                                  label: const Text('Erneut versuchen'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: accent,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (!widget.isHost)
                      // Overlay-Hinweis für Nicht-Host
                      Positioned(
                        bottom: 8,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: WBBoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Wer das Video gestartet hat, steuert es.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: kLiveTextSize,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ));
  }

  String _buildHtml(String rawId) => _html(safeYoutubeId(rawId));

  String _html(String videoId) => '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  $ytReferrerMeta
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body { background: #000; width: 100vw; height: 100vh; overflow: hidden; }
    #player, #fallback { width: 100%; height: 100%; border: 0; }
  </style>
</head>
<body>
  <div id="player"></div>
  <script>
    var tag = document.createElement('script');
    tag.src = "https://www.youtube.com/iframe_api";
    document.head.appendChild(tag);

    var player;
    var isReady = false;
    var pendingSeek = null;

    // Fallback: wenn die iframe-API nicht innerhalb von 6s lädt (z.B. Skript
    // geblockt), direkt ein Embed-iframe mit Autoplay einsetzen. So sehen alle
    // wenigstens das Video, auch wenn die JS-Steuerung nicht verfügbar ist.
    var apiTimeout = setTimeout(function () {
      if (!isReady) { loadFallback(); }
    }, 6000);

    function loadFallback() {
      var f = document.createElement('iframe');
      f.id = 'fallback';
      f.src = '${ytEmbedUrl(videoId)}';
      f.allow = 'autoplay; encrypted-media; picture-in-picture';
      f.setAttribute('allowfullscreen', 'true');
      var p = document.getElementById('player');
      if (p) { p.parentNode.replaceChild(f, p); }
    }

    function onYouTubeIframeAPIReady() {
      clearTimeout(apiTimeout);
      player = new YT.Player('player', {
        videoId: '$videoId',
        playerVars: {
          'autoplay': 1,
          'controls': 1,
          'rel': 0,
          'modestbranding': 1,
          'playsinline': 1,
          'origin': '$ytEmbedOrigin',
          'widget_referrer': '$ytEmbedOrigin'
        },
        events: {
          'onReady': function(e) {
            isReady = true;
            try { e.target.playVideo(); } catch (err) {}
            if (pendingSeek !== null) { seekTo(pendingSeek); pendingSeek = null; }
          },
          'onError': function(e) {
            // Bei Player-Fehler (z.B. Einbettung verboten) auf das simple
            // Embed-iframe zurückfallen.
            loadFallback();
          },
          'onStateChange': function(e) {
            if (!player || !player.getCurrentTime) return;
            var t = player.getCurrentTime();
            if (e.data === YT.PlayerState.PLAYING) {
              CoWatchBridge.postMessage('play:' + t);
            } else if (e.data === YT.PlayerState.PAUSED) {
              CoWatchBridge.postMessage('pause:' + t);
            }
          }
        }
      });
    }

    function seekAndPlay(secs) {
      if (!isReady || !player) { pendingSeek = secs; return; }
      player.seekTo(secs, true);
      player.playVideo();
    }
    function seekAndPause(secs) {
      if (!isReady || !player) return;
      player.seekTo(secs, true);
      player.pauseVideo();
    }
    function seekTo(secs) {
      if (!isReady || !player) { pendingSeek = secs; return; }
      player.seekTo(secs, true);
    }
  </script>
</body>
</html>
''';
}

// ── Eingabe-Dialog (URL ODER Thema-Suche) ───────────────────────────────────

/// Zeigt einen Dialog für Co-Watch:
/// - Plain Text (z.B. „WEF 2024") → YouTube-Suche, Tap auf Ergebnis startet Co-Watch
/// - URL/Video-ID → direkt starten
///
/// Der LiveKit-Call wird NIE unterbrochen — Dialog ist Overlay, Co-Watch danach
/// ebenfalls Overlay-Panel (Stack).
Future<String?> showCoWatchInputDialog(
    BuildContext context, String world) async {
  return showDialog<String>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.7),
    builder: (ctx) => LiveTextTheme(child: _CoWatchPickerDialog(world: world)),
  );
}

bool _looksLikeYoutubeUrlOrId(String input) {
  final s = input.trim();
  if (s.isEmpty) return false;
  // 11-stellige Video-ID
  if (RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(s)) return true;
  // youtube.com / youtu.be Links
  if (s.contains('youtube.com/') || s.contains('youtu.be/')) return true;
  return false;
}

class _CoWatchPickerDialog extends StatefulWidget {
  final String world;
  const _CoWatchPickerDialog({required this.world});

  @override
  State<_CoWatchPickerDialog> createState() => _CoWatchPickerDialogState();
}

class _CoWatchPickerDialogState extends State<_CoWatchPickerDialog> {
  final _ctrl = TextEditingController();
  List<YoutubeVideo>? _results;
  bool _searching = false;
  String _lastQuery = '';

  Color get _accent => WbDesign.accent(widget.world);

  Future<void> _search() async {
    final q = _ctrl.text.trim();
    if (q.isEmpty || q == _lastQuery) return;
    setState(() {
      _searching = true;
      _lastQuery = q;
    });
    final res = await YoutubeService.instance.searchVideos(q, max: 8);
    if (!mounted) return;
    setState(() {
      _results = res;
      _searching = false;
    });
  }

  void _submit() {
    final v = _ctrl.text.trim();
    if (v.isEmpty) return;
    if (_looksLikeYoutubeUrlOrId(v)) {
      Navigator.pop(context, v);
    } else {
      _search();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  /// Films on the own channels of broadcasters, by subject.
  Widget _dokus() => ListView(
        shrinkWrap: true,
        children: [
          const Text('Dokus direkt von den Sendern',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: kLiveTextSize,
                  fontWeight: FontWeight.w600)),
          for (final (i, d) in freieDokus.indexed) ...[
            if (i == 0 || freieDokus[i - 1].thema != d.thema)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(d.thema,
                    style: TextStyle(color: _accent, fontSize: kLiveTextSize)),
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(d.titel,
                  style: const TextStyle(
                      color: Colors.white, fontSize: kLiveTextSize)),
              subtitle: Text(d.sender,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: kLiveMetaSize)),
              trailing: Icon(Icons.play_arrow_rounded, color: _accent),
              onTap: () => Navigator.pop(context, d.videoId),
            ),
          ],
        ],
      );

  @override
  Widget build(BuildContext context) {
    final isUrl = _looksLikeYoutubeUrlOrId(_ctrl.text);
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
      child: Dialog(
        backgroundColor: WbDesign.surface(widget.world),
        shape: WBSlabShape(
          borderRadius: BorderRadius.circular(WbDesign.radiusLarge),
          side: BorderSide(color: _accent.withValues(alpha: 0.3)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480, maxHeight: 600),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Icon(Icons.play_circle_rounded, color: _accent, size: 22),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Zusammen schauen',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: kLiveTitleSize,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Schließen',
                      icon: const Icon(Icons.close_rounded,
                          color: Colors.white54, size: 22),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Gib ein Thema ein oder füg einen YouTube-Link ein. Alle sehen dasselbe Video, das Gespräch läuft weiter.',
                  style: TextStyle(
                    color: WbDesign.textSecondary,
                    fontSize: kLiveTextSize,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),

                // Eingabefeld
                TextField(
                  controller: _ctrl,
                  autofocus: widget.world != 'materie',
                  style: const TextStyle(color: Colors.white),
                  textInputAction: TextInputAction.search,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    hintText: 'Zum Beispiel: Mondlandung',
                    hintStyle: TextStyle(color: WbDesign.textTertiary),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.07),
                    border: WBInsetBorder(
                      borderRadius:
                          BorderRadius.circular(WbDesign.radiusMedium),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: WBInsetBorder(
                      borderRadius:
                          BorderRadius.circular(WbDesign.radiusMedium),
                      borderSide:
                          BorderSide(color: _accent.withValues(alpha: 0.5)),
                    ),
                    prefixIcon: Icon(
                      isUrl ? Icons.link_rounded : Icons.search_rounded,
                      color: _accent,
                      size: 18,
                    ),
                    suffixIcon: _ctrl.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Leeren',
                            icon: const Icon(Icons.clear,
                                color: Colors.white38, size: 16),
                            onPressed: () => setState(() {
                              _ctrl.clear();
                              _results = null;
                              _lastQuery = '';
                            }),
                          ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                  ),
                ),

                const SizedBox(height: 12),

                // Aktion: Starten (URL) oder Suchen (Thema)
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _ctrl.text.trim().isEmpty ? null : _submit,
                        icon: Icon(
                          isUrl
                              ? Icons.play_arrow_rounded
                              : Icons.search_rounded,
                          size: 18,
                        ),
                        label: Text(isUrl ? 'Starten' : 'Videos suchen'),
                        style: FilledButton.styleFrom(
                          backgroundColor: _accent,
                          foregroundColor: Colors.white,
                          shape: WBSlabShape(
                            borderRadius:
                                BorderRadius.circular(WbDesign.radiusMedium),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                if (_results == null &&
                    !_searching &&
                    widget.world == 'materie')
                  Flexible(child: _dokus()),

                // Ergebnis-Liste
                if (_searching)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(
                              color: _accent, strokeWidth: 2),
                          const SizedBox(height: 10),
                          Text(
                            'Ich suche auf YouTube …',
                            style: TextStyle(
                                color: WbDesign.textTertiary,
                                fontSize: kLiveTextSize),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (_results != null && _results!.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: WBEmptyText(
                      'Dazu kam nichts zurück. Versuch ein anderes Wort oder füg einen Link ein.',
                      style: TextStyle(
                          color: WbDesign.textTertiary,
                          fontSize: kLiveTextSize),
                    ),
                  )
                else if (_results != null && _results!.isNotEmpty)
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _results!.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final v = _results![i];
                        return _SearchResultTile(
                          video: v,
                          accent: _accent,
                          onTap: () => Navigator.pop(context, v.videoId),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  final YoutubeVideo video;
  final Color accent;
  final VoidCallback onTap;

  const _SearchResultTile({
    required this.video,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: WBBoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Stack(
                children: [
                  Image(
                    image: wbNetworkImage(video.thumbnail.isNotEmpty
                        ? video.thumbnail
                        : video.fallbackThumbnail),
                    width: 90,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 90,
                      height: 56,
                      color: Colors.white.withValues(alpha: 0.05),
                      child: const Icon(Icons.videocam_off,
                          color: Colors.white24, size: 20),
                    ),
                  ),
                  Positioned.fill(
                    child: Center(
                      child:
                          Icon(Icons.play_circle_fill, color: accent, size: 24),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: kLiveTextSize,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    video.channel,
                    style: const TextStyle(
                        color: Colors.white54, fontSize: kLiveMetaSize),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.play_arrow_rounded, color: accent, size: 20),
          ],
        ),
      ),
    );
  }
}
