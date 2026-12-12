// Ursprung: old texts in the original beside a translation. Tap a word to
// see what it means, from free dictionaries. Only free archives; every
// source and licence is named, machine German is marked as such.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/welten_wissen_service.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';

const _text = TextStyle(color: Colors.white70, fontSize: 15, height: 1.45);
const _soft = TextStyle(color: Colors.white54, fontSize: 13, height: 1.4);

class AlteTexteScreen extends StatefulWidget {
  const AlteTexteScreen({super.key, this.initial, this.service});

  /// List to show without loading (pictures, tests).
  final List<AltTextInfo>? initial;
  final WeltenWissenService? service;

  @override
  State<AlteTexteScreen> createState() => _AlteTexteScreenState();
}

class _AlteTexteScreenState extends State<AlteTexteScreen> {
  late final WeltenWissenService _svc =
      widget.service ?? WeltenWissenService();
  List<AltTextInfo>? _list;
  String? _error;

  @override
  void initState() {
    super.initState();
    _list = widget.initial;
    if (_list == null) _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final l = await _svc.texte();
      if (mounted) setState(() => _list = l);
    } on WissenNetError catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _list;
    return WBSubPage(
      world: WBWorld.ursprung,
      title: 'Alte Texte im Original',
      onRefresh: _load,
      children: [
        const Text(
          'Berühmte Stellen in der Sprache, in der sie geschrieben wurden, '
          'daneben eine Übersetzung. Tipp ein Wort an, um zu sehen, was es '
          'bedeutet.',
          style: _text,
        ),
        const SizedBox(height: 12),
        if (_error != null) WissenFehler(_error!, onRetry: _load),
        if (list == null && _error == null)
          const WissenLaden('Ich lade die Texte …'),
        if (list != null)
          for (final t in list)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading:
                  const Icon(Icons.history_edu, color: Colors.white54),
              title: Text(t.titel,
                  style: const TextStyle(color: Colors.white, fontSize: 16)),
              subtitle: Text('${t.sprachName} · ${t.kultur} · ${t.stelle}',
                  style: _soft),
              trailing: const Icon(Icons.chevron_right_rounded,
                  color: Colors.white54),
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                    builder: (_) => AltTextScreen(info: t, service: _svc)),
              ),
            ),
      ],
    );
  }
}

class AltTextScreen extends StatefulWidget {
  const AltTextScreen({
    super.key,
    required this.info,
    this.initial,
    this.service,
  });

  final AltTextInfo info;

  /// Text to show without loading (pictures, tests).
  final AltText? initial;
  final WeltenWissenService? service;

  @override
  State<AltTextScreen> createState() => _AltTextScreenState();
}

class _AltTextScreenState extends State<AltTextScreen> {
  late final WeltenWissenService _svc =
      widget.service ?? WeltenWissenService();
  AltText? _text;
  String? _error;

  @override
  void initState() {
    super.initState();
    _text = widget.initial;
    if (_text == null) _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final t = await _svc.text(widget.info.id);
      if (mounted) setState(() => _text = t);
    } on WissenNetError catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  void _word(String raw) {
    final w = raw.replaceAll(RegExp(r'^[^\p{L}]+|[^\p{L}\p{M}]+$', unicode: true), '');
    if (w.isEmpty) return;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF15161A),
      isScrollControlled: true,
      builder: (_) =>
          _WortBlatt(wort: w, sprache: widget.info.sprache, service: _svc),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = _text;
    final accent = context.wb.palette(WBWorld.ursprung).primary;
    final rtl = widget.info.rechtsNachLinks;
    return WBSubPage(
      world: WBWorld.ursprung,
      title: widget.info.titel,
      children: [
        Text('${widget.info.sprachName} · ${widget.info.stelle}',
            style: TextStyle(color: accent, fontSize: 14)),
        const SizedBox(height: 12),
        if (_error != null) WissenFehler(_error!, onRetry: _load),
        if (t == null && _error == null)
          const WissenLaden('Ich hole den Text aus dem Archiv …'),
        if (t != null) ...[
          WBPanel(
            world: WBWorld.ursprung,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Original',
                    style: TextStyle(color: Colors.white54, fontSize: 13)),
                const SizedBox(height: 6),
                for (final line in t.original)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Directionality(
                      textDirection:
                          rtl ? TextDirection.rtl : TextDirection.ltr,
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final w in line.split(RegExp(r'\s+')))
                            if (w.isNotEmpty)
                              InkWell(
                                onTap: () => _word(w),
                                borderRadius: BorderRadius.circular(4),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 2, horizontal: 1),
                                  child: Text(w,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 19,
                                          height: 1.5)),
                                ),
                              ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
                const Text('Wort antippen für die Bedeutung.', style: _soft),
              ],
            ),
          ),
          const SizedBox(height: 14),
          WBPanel(
            world: WBWorld.ursprung,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    t.uebersetzungSprache == 'de'
                        ? 'Übersetzung'
                        : 'Englische Übersetzung',
                    style:
                        const TextStyle(color: Colors.white54, fontSize: 13)),
                const SizedBox(height: 6),
                Text(t.uebersetzung.join('\n'),
                    style: const TextStyle(
                        color: Colors.white, fontSize: 16, height: 1.55)),
              ],
            ),
          ),
          if (t.deutschMaschinell != null) ...[
            const SizedBox(height: 14),
            WBPanel(
              world: WBWorld.ursprung,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Deutsch, maschinell übersetzt',
                      style: TextStyle(color: Colors.white54, fontSize: 13)),
                  const SizedBox(height: 6),
                  Text(t.deutschMaschinell!, style: _text),
                  const SizedBox(height: 6),
                  const Text(
                      'Automatisch aus dem Englischen übertragen, nicht '
                      'geprüft. Im Zweifel gilt die englische Übersetzung.',
                      style: _soft),
                ],
              ),
            ),
          ],
          const WissenTitel('Quellen'),
          if (t.quelleOriginal != null)
            QuelleLink('Original: ${t.quelleOriginal!.name}',
                t.quelleOriginal!.url,
                lizenz: t.quelleOriginal!.lizenz),
          if (t.quelleUebersetzung != null)
            QuelleLink('Übersetzung: ${t.quelleUebersetzung!.name}',
                t.quelleUebersetzung!.url,
                lizenz: t.quelleUebersetzung!.lizenz),
        ],
      ],
    );
  }
}

class _WortBlatt extends StatefulWidget {
  const _WortBlatt(
      {required this.wort, required this.sprache, required this.service});
  final String wort;
  final String sprache;
  final WeltenWissenService service;

  @override
  State<_WortBlatt> createState() => _WortBlattState();
}

class _WortBlattState extends State<_WortBlatt> {
  WortErklaerung? _w;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final w = await widget.service.wort(widget.wort, widget.sprache);
      if (mounted) setState(() => _w = w);
    } on WissenNetError catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = _w;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.wort,
                style: const TextStyle(color: Colors.white, fontSize: 24)),
            const SizedBox(height: 10),
            if (_error != null) WissenFehler(_error!, onRetry: _load),
            if (w == null && _error == null)
              const WissenLaden('Ich schlage nach …'),
            if (w != null && w.eintraege.isEmpty)
              const Text(
                  'In den freien Wörterbüchern steht diese Form nicht. Oft '
                  'hilft die Grundform des Wortes.',
                  style: _text),
            if (w != null)
              for (final e in w.eintraege)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (e.art.isNotEmpty) Text(e.art, style: _soft),
                      Text(e.bedeutung, style: _text),
                      if (e.deutsch != null)
                        Text('Deutsch, maschinell: ${e.deutsch}',
                            style: _soft),
                    ],
                  ),
                ),
            if (w != null) QuelleLink(w.quelle, w.url),
          ],
        ),
      ),
    );
  }
}
