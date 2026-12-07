/// Trefferliste der Recherche-Karten: Gesamtzahl, "Alle anzeigen", weitere
/// Seiten, Suchlinks und eine ehrliche Meldung, wenn eine Quelle ausfällt.
library;

import 'package:flutter/foundation.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../widgets/wb_empty_text.dart';
import '../services/kb_result.dart';

Future<void> openKbUrl(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.hasScheme) return;
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (e) {
    debugPrint('openKbUrl: $e');
  }
}

/// "Quelle gerade nicht erreichbar" mit Wiederholung.
class KbUnavailable extends StatelessWidget {
  final VoidCallback? onRetry;
  final bool busy;
  const KbUnavailable({super.key, this.onRetry, this.busy = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            const Icon(Icons.cloud_off, size: 16, color: Color(0xFFFFB74D)),
            const WBEmptyText(
              'Quelle gerade nicht erreichbar',
              style: TextStyle(color: Color(0xFFFFB74D), fontSize: 14),
            ),
            if (onRetry != null)
              TextButton(
                onPressed: busy ? null : onRetry,
                child: Text(busy ? 'Lädt …' : 'Erneut versuchen'),
              ),
          ],
        ),
      );
}

class KbResultList<T> extends StatefulWidget {
  final List<T> items;
  final Widget Function(T item) builder;

  /// Anzeige bei 0 Treffern.
  final Widget empty;

  /// So viele Treffer stehen offen da, der Rest nach "Alle anzeigen".
  final int first;

  const KbResultList({
    super.key,
    required this.items,
    required this.builder,
    required this.empty,
    this.first = 8,
  });

  @override
  State<KbResultList<T>> createState() => _KbResultListState<T>();
}

class _KbResultListState<T> extends State<KbResultList<T>>
    with AutomaticKeepAliveClientMixin {
  /// Nachgeladenes bleibt beim Wegscrollen erhalten.
  @override
  bool get wantKeepAlive =>
      _busy || _rest.isNotEmpty || !identical(_first, widget.items);

  late List<T> _first = widget.items;
  List<T> _rest = const [];
  late KbResult<T>? _page = _asResult(widget.items);
  bool _showAll = false;
  bool _busy = false;
  bool _moreFailed = false;

  static KbResult<T>? _asResult<T>(List<T> items) =>
      items is KbResult<T> ? items : null;

  @override
  void didUpdateWidget(KbResultList<T> old) {
    super.didUpdateWidget(old);
    final same = identical(old.items, widget.items) ||
        (_page == null &&
            _asResult<T>(widget.items) == null &&
            listEquals(old.items, widget.items));
    if (!same) {
      _first = widget.items;
      _page = _asResult(widget.items);
      _rest = const [];
      _showAll = _busy = _moreFailed = false;
    }
  }

  Future<void> _retry() async {
    final reload = _asResult(_first)?.reload;
    if (reload == null || _busy) return;
    final source = widget.items;
    setState(() => _busy = true);
    updateKeepAlive();
    final next = await reload();
    if (!mounted || !identical(source, widget.items)) return;
    setState(() {
      _first = next;
      _page = next;
      _busy = false;
    });
  }

  Future<void> _loadMore() async {
    final more = _page?.more;
    if (more == null || _busy) return;
    final source = widget.items;
    setState(() => _busy = true);
    updateKeepAlive();
    final next = await more();
    if (!mounted || !identical(source, widget.items)) return;
    setState(() {
      _busy = false;
      _moreFailed = next.failed;
      if (next.failed) return;
      _rest = [..._rest, ...next];
      _page = next;
      _showAll = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final result = _asResult(_first);
    final all = [..._first, ..._rest];
    final links = _KbLinks(result?.links ?? const []);
    if (result != null && result.failed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KbUnavailable(
            onRetry: result.reload == null ? null : _retry,
            busy: _busy,
          ),
          links,
        ],
      );
    }
    if (result != null && result.linksOnly) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _KbNote(
              'Suchlink: Diese Quelle gibt ihre Daten nicht frei in Apps weiter. '
              'Die Suche öffnet sich direkt dort.'),
          links,
        ],
      );
    }

    final shown = _showAll ? all : all.take(widget.first).toList();
    final total = result?.total;
    final hidden = all.length - shown.length;
    final known = total != null && total > all.length ? total : all.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (all.isEmpty)
          widget.empty
        else
          for (final item in shown)
            SizedBox(width: double.infinity, child: widget.builder(item)),
        if (all.isNotEmpty && (hidden > 0 || _page?.more != null || _showAll))
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                total == null && _page?.more != null
                    ? '${shown.length} Treffer angezeigt'
                    : '${shown.length} von $known Treffern',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.55), fontSize: 14),
              ),
              if (hidden > 0)
                TextButton(
                  onPressed: () => setState(() => _showAll = true),
                  child: Text(_page?.more == null
                      ? 'Alle anzeigen'
                      : '$hidden weitere anzeigen'),
                )
              else if (_page?.more != null)
                TextButton(
                  onPressed: _busy ? null : _loadMore,
                  child: Text(_busy ? 'Lädt …' : 'Weitere laden'),
                ),
              if (hidden == 0 && all.length > widget.first)
                TextButton(
                  onPressed: () => setState(() => _showAll = false),
                  child: const Text('Weniger anzeigen'),
                ),
            ],
          ),
        if (_moreFailed)
          const _KbNote('Die nächste Seite ist gerade nicht erreichbar. '
              'Bitte noch einmal versuchen.'),
        if (result?.note != null) _KbNote(result!.note!),
        links,
      ],
    );
  }
}

class _KbNote extends StatelessWidget {
  final String text;
  const _KbNote(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          text,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.4,
          ),
        ),
      );
}

class _KbLinks extends StatelessWidget {
  final List<KbLink> links;
  const _KbLinks(this.links);

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final l in links)
            TextButton.icon(
              onPressed: () => openKbUrl(l.url),
              icon: const Icon(Icons.open_in_new, size: 14),
              label: Text(l.description.isEmpty
                  ? l.title
                  : '${l.title}: ${l.description}'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white70,
                alignment: Alignment.centerLeft,
                textStyle: const TextStyle(fontSize: 14),
              ),
            ),
        ],
      );
}

/// Langer Text, der sich mit "Mehr anzeigen" ganz aufklappen lässt.
class KbExpandableText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final int maxLines;
  const KbExpandableText(this.text, {super.key, this.style, this.maxLines = 3});

  @override
  State<KbExpandableText> createState() => _KbExpandableTextState();
}

class _KbExpandableTextState extends State<KbExpandableText> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final painter = TextPainter(
            text: TextSpan(
              text: widget.text,
              style: DefaultTextStyle.of(context).style.merge(widget.style),
            ),
            maxLines: widget.maxLines,
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: box.maxWidth);
          final cut = painter.didExceedMaxLines;
          painter.dispose();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.text,
                style: widget.style,
                maxLines: _open ? null : widget.maxLines,
                overflow: _open ? null : TextOverflow.ellipsis,
              ),
              if (cut)
                InkWell(
                  onTap: () => setState(() => _open = !_open),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      _open ? 'Weniger anzeigen' : 'Mehr anzeigen',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      );
}
