import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/link_preview.dart';
import '../../services/chat/link_preview_service.dart';
import '../../utils/wb_network_image.dart';

/// Rendert eine Link-Vorschau unter einer Chat-Nachricht.
/// Lädt Metadaten asynchron via [LinkPreviewService]; zeigt während des
/// Ladens einen schlanken Platzhalter, bei Fehler gar nichts.
class ChatLinkPreviewCard extends StatefulWidget {
  const ChatLinkPreviewCard({
    super.key,
    required this.url,
    this.accent = const Color(0xFF7C4DFF),
    this.backgroundColor = const Color(0xFF151210),
    this.preview,
  });

  /// Kind of link, used for a small badge on the card.
  static String kindOf(String url) {
    final u = Uri.tryParse(url);
    final host = (u?.host ?? '').toLowerCase().replaceFirst('www.', '');
    final path = (u?.path ?? '').toLowerCase();
    if (host == 'youtu.be' ||
        host.endsWith('youtube.com') ||
        host.endsWith('vimeo.com') ||
        host.endsWith('odysee.com') ||
        host.endsWith('rumble.com')) {
      return 'video';
    }
    if (path.endsWith('.pdf')) return 'pdf';
    if (host.endsWith('wikipedia.org')) return 'lexikon';
    return 'seite';
  }

  final String url;

  /// Already known preview (no network), for tests and previews.
  final LinkPreview? preview;
  final Color accent;
  final Color backgroundColor;

  @override
  State<ChatLinkPreviewCard> createState() => _ChatLinkPreviewCardState();
}

class _ChatLinkPreviewCardState extends State<ChatLinkPreviewCard> {
  LinkPreview? _preview;
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (widget.preview != null) {
      _preview = widget.preview;
      return;
    }
    final cached = LinkPreviewService.instance.cached(widget.url);
    if (cached != null) {
      _preview = cached;
    } else {
      _loading = true;
      LinkPreviewService.instance.fetch(widget.url).then((p) {
        if (!mounted) return;
        setState(() {
          _preview = p;
          _loading = false;
          _failed = p == null;
        });
      });
    }
  }

  Future<void> _openUrl() async {
    final uri = Uri.tryParse(widget.url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return const SizedBox.shrink();
    if (_loading && _preview == null) {
      return _buildSkeleton();
    }
    final p = _preview;
    if (p == null) return const SizedBox.shrink();
    final kind = ChatLinkPreviewCard.kindOf(widget.url);
    final badge = switch (kind) {
      'video' => 'Video',
      'pdf' => 'PDF',
      'lexikon' => 'Lexikon',
      _ => null,
    };

    return Semantics(
      link: true,
      label: 'Link öffnen: ${p.title ?? p.siteName ?? widget.url}',
      child: InkWell(
        onTap: _openUrl,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          margin: const EdgeInsets.only(top: 6),
          decoration: WBBoxDecoration(
            color: widget.backgroundColor,
            borderRadius: BorderRadius.circular(10),
            border: Border(
              left: BorderSide(color: widget.accent, width: 3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (p.imageUrl != null)
                Stack(alignment: Alignment.center, children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(10),
                    ),
                    child: Image(
                      image: wbNetworkImage(p.imageUrl!),
                      height: 140,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      loadingBuilder: (ctx, child, prog) {
                        if (prog == null) return child;
                        return Container(
                          height: 140,
                          color: Colors.white10,
                        );
                      },
                    ),
                  ),
                  if (kind == 'video')
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withValues(alpha: 0.55),
                        border: Border.all(color: Colors.white70, width: 1.5),
                      ),
                      child: const Icon(Icons.play_arrow_rounded,
                          color: Colors.white, size: 34),
                    ),
                ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (p.siteName != null || badge != null)
                      Row(children: [
                        if (badge != null)
                          Container(
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: widget.accent.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(badge,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700)),
                          ),
                        if (p.siteName != null)
                          Flexible(
                              child: Text(
                            p.siteName!,
                            style: TextStyle(
                              color: widget.accent,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )),
                      ]),
                    if (p.title != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        p.title!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (p.description != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        p.description!,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkeleton() {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      height: 60,
      decoration: WBBoxDecoration(
        color: widget.backgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: widget.accent, width: 3)),
      ),
      child: const Center(
        child: SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}
