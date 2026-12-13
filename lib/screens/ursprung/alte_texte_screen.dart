// Ursprung: old texts in the original beside a German translation, shipped
// with the app. Tap a word to see what it means, from free dictionaries.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/ursprung/alte_texte.dart';
import '../../services/welten_wissen_service.dart';
import '../shared/akten/akten_screen.dart' show AktenBildKarte;
import '../shared/erklaert/erklaert_screen.dart' show BildZeile;
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';

const _text = TextStyle(color: Colors.white70, fontSize: 15, height: 1.45);
const _soft = TextStyle(color: Colors.white54, fontSize: 13, height: 1.4);

class AlteTexteScreen extends StatelessWidget {
  const AlteTexteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gruppen = <String, List<AltesWerk>>{};
    for (final w in alteWerke) {
      (gruppen[w.text.info.kultur] ??= []).add(w);
    }
    return WBSubPage(
      world: WBWorld.ursprung,
      title: 'Alte Texte im Original',
      children: [
        const Text(
          'Berühmte Stellen in der Sprache, in der sie geschrieben wurden, '
          'daneben eine deutsche Übersetzung und die alte Handschrift. Bei '
          'vielen Texten kannst du ein Wort antippen und siehst, was es '
          'bedeutet.',
          style: _text,
        ),
        for (final g in gruppen.entries) ...[
          WissenTitel(g.key),
          for (final w in g.value)
            BildZeile(
              titel: w.text.info.titel,
              unter: '${w.text.info.sprachName}, ${w.text.info.stelle}',
              bild: w.bild?.datei,
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(builder: (_) => AltTextScreen(werk: w)),
              ),
            ),
        ],
      ],
    );
  }
}

class AltTextScreen extends StatelessWidget {
  const AltTextScreen({super.key, required this.werk, this.service});

  final AltesWerk werk;
  final WeltenWissenService? service;

  void _word(BuildContext context, String raw) {
    final w = raw.replaceAll(
        RegExp(r'^[^\p{L}]+|[^\p{L}\p{M}]+$', unicode: true), '');
    if (w.isEmpty) return;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF15161A),
      isScrollControlled: true,
      builder: (_) => _WortBlatt(
          wort: w,
          sprache: werk.text.info.sprache,
          service: service ?? WeltenWissenService()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = werk.text;
    final info = t.info;
    final accent = context.wb.palette(WBWorld.ursprung).primary;
    final bild = werk.bild;
    return WBSubPage(
      world: WBWorld.ursprung,
      title: info.titel,
      children: [
        Text('${info.sprachName} · ${info.stelle}',
            style: TextStyle(color: accent, fontSize: 14)),
        const SizedBox(height: 8),
        Text(werk.kurz, style: _text),
        if (bild != null) ...[
          const SizedBox(height: 14),
          AktenBildKarte(WBWorld.ursprung, bild),
        ],
        const SizedBox(height: 14),
        if (t.original.isNotEmpty) ...[
          WBPanel(
            world: WBWorld.ursprung,
            child: _Original(
              text: t,
              onWort: sprachenMitWoerterbuch.contains(info.sprache)
                  ? (w) => _word(context, w)
                  : null,
            ),
          ),
          const SizedBox(height: 14),
        ],
        WBPanel(
          world: WBWorld.ursprung,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(werk.auszug ? 'Auf Deutsch, Auszug' : 'Auf Deutsch',
                  style: const TextStyle(color: Colors.white54, fontSize: 13)),
              const SizedBox(height: 6),
              Text(t.uebersetzung.join('\n'),
                  style: const TextStyle(
                      color: Colors.white, fontSize: 16, height: 1.55)),
            ],
          ),
        ),
        const WissenTitel('Quellen'),
        if (t.quelleOriginal != null)
          QuelleLink(
              'Original: ${t.quelleOriginal!.name}', t.quelleOriginal!.url,
              lizenz: t.quelleOriginal!.lizenz),
        if (t.quelleUebersetzung != null)
          QuelleLink('Übersetzung: ${t.quelleUebersetzung!.name}',
              t.quelleUebersetzung!.url,
              lizenz: t.quelleUebersetzung!.lizenz),
        if (werk.hoeren.isNotEmpty)
          QuelleLink('Hier liest ein Forscher den Text vor', werk.hoeren),
      ],
    );
  }
}

class _Original extends StatelessWidget {
  const _Original({required this.text, this.onWort});
  final AltText text;
  final void Function(String wort)? onWort;

  static const _stil =
      TextStyle(color: Colors.white, fontSize: 19, height: 1.5);

  @override
  Widget build(BuildContext context) {
    final tap = onWort;
    return Directionality(
      textDirection:
          text.info.rechtsNachLinks ? TextDirection.rtl : TextDirection.ltr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Original',
              style: TextStyle(color: Colors.white54, fontSize: 13)),
          const SizedBox(height: 6),
          for (final line in text.original)
            Padding(
              padding: EdgeInsets.only(bottom: line.isEmpty ? 10 : 6),
              child: tap == null
                  ? Text(line, style: _stil)
                  : Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final w in line.split(RegExp(r'\s+')))
                          if (w.isNotEmpty)
                            InkWell(
                              onTap: () => tap(w),
                              borderRadius: BorderRadius.circular(4),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 2, horizontal: 1),
                                child: Text(w, style: _stil),
                              ),
                            ),
                      ],
                    ),
            ),
          if (tap != null) ...[
            const SizedBox(height: 4),
            const Text('Tipp ein Wort an und du siehst, was es bedeutet.',
                style: _soft),
          ],
        ],
      ),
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
                        Text('Deutsch, maschinell: ${e.deutsch}', style: _soft),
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
