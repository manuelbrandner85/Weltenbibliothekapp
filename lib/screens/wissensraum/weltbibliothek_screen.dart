// Weltenbibliothek 7.0, item 37 "Spirituelle Weltbibliothek": sacred and
// wisdom texts of the world's traditions, each introduced with respect and
// linked to a free copy: the app's own books and old texts first, then
// public-domain e-books on Project Gutenberg and Wikisource.
//
// Data: lib/data/wissensraum/weltbibliothek_spirituell.dart.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/buecher/buch_katalog.dart';
import '../../data/ursprung/alte_texte.dart';
import '../../data/wissensraum/weltbibliothek_spirituell.dart';
import '../../services/frei/frei_quellen.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart' show oeffneQuelle;
import '../materie/tools/frei/frei_ui.dart' show FreiTrefferKarte, freiImApp;
import '../ursprung/alte_texte_screen.dart';
import '../wissen/buecher/buchseite.dart';
import 'wr_stil.dart';

class WeltbibliothekScreen extends StatelessWidget {
  const WeltbibliothekScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.energie,
        title: 'Spirituelle Weltbibliothek',
        children: [
          const WrKopf(
            foto: 'assets/images/tools/intro_halle.webp',
            text: 'Die heiligen Schriften und Weisheitsbücher der Welt, jede '
                'mit einer kurzen Einführung und einem freien Original zum '
                'Lesen. Mit Achtung vor allen, denen diese Texte heilig sind.',
          ),
          for (final t in spirituelleTraditionen)
            WrKarte(
              welt: t.welt,
              onTap: () =>
                  wrOeffne<void>(context, TraditionScreen(tradition: t)),
              child: Row(children: [
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.name, style: wrTitel),
                        const SizedBox(height: 2),
                        Text(
                            '${t.wo} · ${t.werke.length} '
                            '${t.werke.length == 1 ? 'Werk' : 'Werke'}',
                            style: wrLeise),
                      ]),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white38),
              ]),
            ),
        ],
      );
}

class TraditionScreen extends StatefulWidget {
  const TraditionScreen({super.key, required this.tradition, this.suche});
  final Tradition tradition;

  /// Gutenberg search; the free web by default (tests replace it).
  final Future<List<FreiTreffer>> Function(String q)? suche;

  @override
  State<TraditionScreen> createState() => _TraditionScreenState();
}

class _TraditionScreenState extends State<TraditionScreen> {
  Future<List<FreiTreffer>>? _mehr;

  Tradition get _t => widget.tradition;

  void _oeffne(HeiligesWerk w) {
    final buch = w.buch == null ? null : buchMitId(w.buch!);
    if (buch != null) {
      wrOeffne<void>(context, BuchAnsicht(buch));
      return;
    }
    final alt = w.alt == null ? null : altesWerk(w.alt!);
    if (alt != null) {
      wrOeffne<void>(context, AltTextScreen(werk: alt));
      return;
    }
    if (w.gutenbergLesen != null) {
      freiImApp(context, w.titel, w.gutenbergLesen!);
      return;
    }
    if (w.url != null) unawaited(oeffneQuelle(context, w.url!));
  }

  String _wo(HeiligesWerk w) {
    if (w.buch != null) return 'In der Bibliothek der App';
    if (w.alt != null) return 'Alte Texte der App, mit Original';
    if (w.nr != null) return 'Project Gutenberg, gemeinfrei · ${w.sprache}';
    return 'Wikisource, frei · ${w.sprache}';
  }

  @override
  Widget build(BuildContext context) {
    final farbe = wrHell(_t.welt);
    return WBSubPage(
      world: _t.welt == 'energie' ? WBWorld.energie : WBWorld.ursprung,
      title: _t.name,
      children: [
        Text(_t.name,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w600)),
        Text(_t.wo, style: wrLeise),
        const SizedBox(height: 10),
        Text(_t.einfuehrung, style: wrText),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: farbe.withValues(alpha: 0.4)),
          ),
          child: Text('Zum Lesen: ${_t.achtung}', style: wrText),
        ),
        const SizedBox(height: 16),
        const Text('Die Schriften', style: wrTitel),
        const SizedBox(height: 8),
        for (final w in _t.werke)
          WrKarte(
            welt: _t.welt,
            onTap: () => _oeffne(w),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(w.titel,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(w.text, style: wrText),
              const SizedBox(height: 6),
              Row(children: [
                Icon(Icons.menu_book_rounded, size: 16, color: farbe),
                const SizedBox(width: 6),
                Expanded(
                    child: Text(_wo(w),
                        style: TextStyle(color: farbe, fontSize: 13))),
                if (w.gutenbergSeite != null)
                  TextButton(
                    onPressed: () => oeffneQuelle(context, w.gutenbergSeite!),
                    child: const Text('Seite des Buchs'),
                  ),
              ]),
            ]),
          ),
        const SizedBox(height: 8),
        if (_mehr == null)
          WrWeiter(
            icon: Icons.search_rounded,
            text: 'Mehr freie Bücher bei Project Gutenberg suchen',
            onTap: () => setState(() => _mehr = (widget.suche ??
                FreiQuellenService.instance.gutenberg)(_t.suche)),
          )
        else
          FutureBuilder<List<FreiTreffer>>(
            future: _mehr,
            builder: (context, s) {
              if (s.connectionState != ConnectionState.done) {
                return const Text('Project Gutenberg wird gefragt ...',
                    style: wrLeise);
              }
              if (s.hasError) {
                return const WrHinweis('Project Gutenberg antwortet gerade '
                    'nicht. Bitte später noch einmal versuchen.');
              }
              final l = s.data ?? const <FreiTreffer>[];
              if (l.isEmpty) {
                return const WrHinweis('Keine weiteren Bücher gefunden.');
              }
              return Column(children: [
                for (final t in l.take(10)) FreiTrefferKarte(t),
              ]);
            },
          ),
      ],
    );
  }
}
