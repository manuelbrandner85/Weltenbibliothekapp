// Reads an original page by page inside the app: swipe, zoom, jump to a page
// and have it explained in German.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/archivar_service.dart';
import '../../../services/original_werk.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/welten/wissen_bausteine.dart';

const _sub = TextStyle(color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4);

void oeffneOriginal(BuildContext context, WBWorld world, OriginalWerk werk) =>
    Navigator.push<void>(
        context,
        MaterialPageRoute(
            builder: (_) => OriginalLeserScreen(world: world, werk: werk)));

class OriginalLeserScreen extends StatefulWidget {
  const OriginalLeserScreen({
    super.key,
    required this.world,
    required this.werk,
    this.service,
    this.archivar,
  });

  final WBWorld world;
  final OriginalWerk werk;
  final OriginalWerkService? service;
  final ArchivarService? archivar;

  @override
  State<OriginalLeserScreen> createState() => _OriginalLeserScreenState();
}

class _OriginalLeserScreenState extends State<OriginalLeserScreen> {
  late final _service = widget.service ?? OriginalWerkService();
  late final _pages = PageController(initialPage: widget.werk.start);
  List<OriginalSeite>? _seiten;
  bool _failed = false;
  bool _zoomed = false;
  late int _page = widget.werk.start;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final pages = await _service.seiten(widget.werk);
      if (!mounted) return;
      setState(() {
        _seiten = pages;
        _page = _page.clamp(0, pages.length - 1);
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _go(int page) {
    final count = _seiten?.length ?? 0;
    if (page < 0 || page >= count) return;
    _pages.jumpToPage(page);
  }

  void _explain() {
    final page = _seiten![_page];
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF15161C),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (_) => ArchivarBlatt(
        werk: widget.werk,
        seite: _page,
        bild: page.inBreite(1100),
        service: widget.archivar ?? ArchivarService(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = _seiten;
    return WBScaffold(
      world: widget.world,
      appBar: WBGlassAppBar(world: widget.world, title: widget.werk.titel),
      body: SafeArea(
        child: pages == null
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: _failed
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          WissenFehler(
                              'Das Archiv antwortet gerade nicht.',
                              onRetry: _load),
                          const SizedBox(height: 12),
                          QuelleLink(widget.werk.herkunft, widget.werk.url),
                        ],
                      )
                    : const WissenLaden('Das Original wird geholt …'),
              )
            : Column(children: [
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    physics: _zoomed
                        ? const NeverScrollableScrollPhysics()
                        : const PageScrollPhysics(),
                    itemCount: pages.length,
                    onPageChanged: (p) => setState(() {
                      _page = p;
                      _zoomed = false;
                    }),
                    itemBuilder: (_, i) => _Blatt(
                      key: ValueKey(i),
                      seite: pages[i],
                      label: 'Seite ${i + 1} von ${pages.length}, '
                          '${widget.werk.titel}',
                      onZoom: (z) {
                        if (z != _zoomed) setState(() => _zoomed = z);
                      },
                    ),
                  ),
                ),
                _Leiste(
                  werk: widget.werk,
                  page: _page,
                  count: pages.length,
                  label: pages[_page].label,
                  onGo: _go,
                  onExplain: _explain,
                ),
              ]),
      ),
    );
  }
}

class _Blatt extends StatefulWidget {
  const _Blatt(
      {super.key,
      required this.seite,
      required this.label,
      required this.onZoom});
  final OriginalSeite seite;
  final String label;
  final ValueChanged<bool> onZoom;

  @override
  State<_Blatt> createState() => _BlattState();
}

class _BlattState extends State<_Blatt> {
  final _view = TransformationController();
  int _try = 0;

  /// Sharper picture as soon as someone zooms in.
  bool _sharp = false;

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  void _changed() {
    final zoomed = _view.value.getMaxScaleOnAxis() > 1.02;
    widget.onZoom(zoomed);
    if (zoomed && !_sharp && widget.seite.dienst != null) {
      setState(() => _sharp = true);
    }
  }

  @override
  Widget build(BuildContext context) => InteractiveViewer(
        transformationController: _view,
        maxScale: 8,
        onInteractionUpdate: (_) => _changed(),
        onInteractionEnd: (_) => _changed(),
        child: Center(
          child: Image.network(
            widget.seite.inBreite(_sharp ? 2200 : 1100),
            key: ValueKey(_try),
            fit: BoxFit.contain,
            semanticLabel: widget.label,
            gaplessPlayback: true,
            loadingBuilder: (_, child, progress) => progress == null
                ? child
                : const Center(
                    child: Text('Seite wird geladen …', style: _sub)),
            errorBuilder: (_, __, ___) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: WissenFehler('Diese Seite ließ sich nicht laden.', onRetry:
                    () => setState(() => _try++)),
              ),
            ),
          ),
        ),
      );
}

class _Leiste extends StatelessWidget {
  const _Leiste({
    required this.werk,
    required this.page,
    required this.count,
    required this.label,
    required this.onGo,
    required this.onExplain,
  });
  final OriginalWerk werk;
  final int page;
  final int count;
  final String label;
  final ValueChanged<int> onGo;
  final VoidCallback onExplain;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (werk.satz.isNotEmpty && page == werk.start) ...[
            Text(werk.satz, style: _sub, textAlign: TextAlign.center),
            const SizedBox(height: 4),
          ],
          Row(children: [
            IconButton(
              tooltip: 'Seite zurück',
              onPressed: page > 0 ? () => onGo(page - 1) : null,
              icon: const Icon(Icons.chevron_left, size: 19),
            ),
            Expanded(
              child: Text(
                'Seite ${page + 1} von $count'
                '${label.isEmpty || label.length > 18 ? '' : ' · $label'}',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
            ),
            IconButton(
              tooltip: 'Seite vor',
              onPressed: page < count - 1 ? () => onGo(page + 1) : null,
              icon: const Icon(Icons.chevron_right, size: 19),
            ),
          ]),
          if (count > 8)
            Slider(
              value: page.toDouble(),
              max: (count - 1).toDouble(),
              label: '${page + 1}',
              semanticFormatterCallback: (v) => 'Seite ${v.round() + 1}',
              onChanged: (v) => onGo(v.round()),
            ),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onExplain,
                child: const Text('Auf Deutsch erklären',
                    style: TextStyle(fontSize: 15)),
              ),
            ),
          ]),
          QuelleLink(werk.herkunft, werk.url),
        ]),
      );
}

/// What the archivist says about one page. A checked explanation comes first
/// and needs no AI.
class ArchivarBlatt extends StatefulWidget {
  const ArchivarBlatt({
    super.key,
    required this.werk,
    required this.seite,
    required this.bild,
    required this.service,
  });
  final OriginalWerk werk;
  final int seite;
  final String bild;
  final ArchivarService service;

  @override
  State<ArchivarBlatt> createState() => _ArchivarBlattState();
}

class _ArchivarBlattState extends State<ArchivarBlatt> {
  final _ask = TextEditingController();
  ArchivarAntwort? _answer;
  bool _busy = false;

  String? get _checked => widget.werk.erklaerungen[widget.seite];

  @override
  void initState() {
    super.initState();
    if (_checked == null) unawaited(_load());
  }

  @override
  void dispose() {
    _ask.dispose();
    super.dispose();
  }

  Future<void> _load([String question = '']) async {
    setState(() => _busy = true);
    final a = await widget.service.seite(
      bild: widget.bild,
      titel: widget.werk.titel,
      seite: widget.seite + 1,
      frage: question,
    );
    if (!mounted) return;
    setState(() {
      _answer = a;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final checked = _checked;
    final answer = _answer;
    const body = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 18, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.75),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${widget.werk.titel}, Seite ${widget.seite + 1}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              if (checked != null) Text(checked, style: body),
              if (_busy)
                const WissenLaden('Der Archivar liest die Seite …')
              else if (answer != null && answer.fehler)
                WissenFehler(answer.text, onRetry: _load)
              else if (answer != null) ...[
                if (checked != null) const SizedBox(height: 12),
                PlainText(answer.text, style: body),
                const SizedBox(height: 8),
                const Text(
                    'Von der KI gelesen. Bei alter oder schwacher Schrift '
                    'kann sie sich irren.',
                    style: _sub),
              ],
              const SizedBox(height: 14),
              TextField(
                controller: _ask,
                maxLength: 200,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                textInputAction: TextInputAction.send,
                onSubmitted: (q) {
                  if (!_busy && q.trim().isNotEmpty) unawaited(_load(q.trim()));
                },
                decoration: const InputDecoration(
                  counterText: '',
                  labelText: 'Frage zu dieser Seite',
                  hintText: 'Was steht ganz oben?',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
