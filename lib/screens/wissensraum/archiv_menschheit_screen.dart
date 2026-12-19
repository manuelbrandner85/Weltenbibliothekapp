// Weltenbibliothek 7.0, item 34 "Archiv der Menschheit": public-domain
// originals for every age of mankind, side by side from three free
// collections:
//
//   Bilder     Wikimedia Commons, only files marked as public domain, each
//              with author, date and licence
//   Schriften  Internet Archive, texts of or about the age
//   Bücher     Project Gutenberg, free e-books
//
// The ages are the chapters of the history book (epochen.dart). The search
// can be narrowed with an own word. Sources that do not answer are named.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/wissensraum/epochen.dart';
import '../../services/frei/frei_quellen.dart';
import '../../services/wissensraum/original_bild.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../materie/tools/frei/frei_ui.dart'
    show FreiTrefferKarte, freiAusfallText;
import 'geschichtsbuch_screen.dart';
import 'wr_stil.dart';

/// The three searches; replaced in tests.
class ArchivQuellen {
  const ArchivQuellen({
    required this.bilder,
    required this.schriften,
    required this.buecher,
  });

  factory ArchivQuellen.frei() => ArchivQuellen(
        bilder: (q) => OriginalBildService.instance.gemeinfreieBilder(q),
        schriften: (q) => FreiQuellenService.instance.archiv(q, typ: 'texts'),
        buecher: FreiQuellenService.instance.gutenberg,
      );

  final Future<List<OriginalBild>> Function(String q) bilder;
  final Future<List<FreiTreffer>> Function(String q) schriften;
  final Future<List<FreiTreffer>> Function(String q) buecher;
}

class ArchivMenschheitScreen extends StatefulWidget {
  const ArchivMenschheitScreen({super.key, this.epocheId, this.quellen});

  final String? epocheId;
  final ArchivQuellen? quellen;

  @override
  State<ArchivMenschheitScreen> createState() => _ArchivMenschheitScreenState();
}

class _ArchivMenschheitScreenState extends State<ArchivMenschheitScreen> {
  late final ArchivQuellen _q = widget.quellen ?? ArchivQuellen.frei();
  late Epoche _epoche =
      epocheMitId(widget.epocheId ?? '') ?? epocheMitId('mittelalter')!;
  final _wort = TextEditingController();
  List<OriginalBild>? _bilder;
  FreiErgebnis? _texte;
  bool _bilderFehler = false;
  int _lauf = 0;

  @override
  void initState() {
    super.initState();
    _laden();
  }

  @override
  void dispose() {
    _wort.dispose();
    super.dispose();
  }

  String _mit(String basis) {
    final w = _wort.text.trim();
    return w.isEmpty ? basis : '$basis $w';
  }

  void _laden() {
    final lauf = ++_lauf;
    void leeren() {
      _bilder = null;
      _texte = null;
      _bilderFehler = false;
    }

    // The first search starts before the first frame.
    if (lauf == 1) {
      leeren();
    } else {
      setState(leeren);
    }
    unawaited(_q.bilder(_mit(_epoche.bilderSuche)).then((b) {
      if (mounted && lauf == _lauf) setState(() => _bilder = b);
    }).catchError((Object _) {
      if (mounted && lauf == _lauf) {
        setState(() {
          _bilder = const [];
          _bilderFehler = true;
        });
      }
    }));
    unawaited(FreiQuellenService.instance.zusammen({
      'Internet Archive': () => _q.schriften(_mit(_epoche.archivSuche)),
      'Project Gutenberg': () => _q.buecher(_mit(_epoche.buecherSuche)),
    }).then((r) {
      if (mounted && lauf == _lauf) setState(() => _texte = r);
    }));
  }

  void _waehle(Epoche e) {
    if (e.id == _epoche.id) return;
    _epoche = e;
    _laden();
  }

  @override
  Widget build(BuildContext context) {
    final bilder = _bilder;
    final texte = _texte;
    final ausfall = texte == null ? null : freiAusfallText(texte.ausgefallen);
    return WBSubPage(
      world: WBWorld.ursprung,
      title: 'Archiv der Menschheit',
      children: [
        const WrKopf(
          foto: 'assets/images/tools/materie_freie_kultur.webp',
          text: 'Originale, die allen gehören: gemeinfreie Bilder, alte '
              'Schriften und freie Bücher, geordnet nach den Zeitaltern der '
              'Menschheit. Jedes Bild mit Urheber und Lizenz.',
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final e in epochen)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(e.titel),
                    selected: e.id == _epoche.id,
                    onSelected: (_) => _waehle(e),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _wort,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _laden(),
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: InputDecoration(
            hintText: 'Eingrenzen, zum Beispiel ein Ort (englisch)',
            hintStyle: const TextStyle(color: Colors.white60),
            prefixIcon: const Icon(Icons.search_rounded, color: Colors.white54),
            filled: true,
            fillColor: const Color(0xFF15161A),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text('${_epoche.titel} · ${_epoche.zeitraum}', style: wrTitel),
        const SizedBox(height: 4),
        Text(_epoche.einleitung, style: wrText),
        WrWeiter(
          icon: Icons.auto_stories_rounded,
          text: 'Dieses Kapitel im Geschichtsbuch lesen',
          onTap: () => wrOeffne<void>(
              context, KapitelScreen(index: epochen.indexOf(_epoche))),
        ),
        const SizedBox(height: 10),
        const Text('Gemeinfreie Bilder', style: wrTitel),
        const Text('Wikimedia Commons, nur Dateien mit dem Vermerk gemeinfrei',
            style: wrLeise),
        const SizedBox(height: 8),
        if (bilder == null)
          const Text('Bilder werden gesucht ...', style: wrLeise),
        if (_bilderFehler)
          const WrHinweis('Wikimedia Commons antwortet gerade nicht. Bitte '
              'später noch einmal versuchen.'),
        if (bilder != null && bilder.isEmpty && !_bilderFehler)
          const WrHinweis('Keine gemeinfreien Bilder zu dieser Suche.'),
        if (bilder != null && bilder.isNotEmpty)
          for (final b in bilder)
            WrKarte(
              welt: 'ursprung',
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(b.titel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 15)),
                  const SizedBox(height: 8),
                  OriginalBildMitNachweis(bild: b, hoehe: 200),
                ],
              ),
            ),
        const SizedBox(height: 10),
        const Text('Schriften und Bücher', style: wrTitel),
        const Text('Internet Archive und Project Gutenberg, frei zu lesen',
            style: wrLeise),
        const SizedBox(height: 8),
        if (texte == null)
          const Text('Schriften werden gesucht ...', style: wrLeise),
        if (ausfall != null) WrHinweis(ausfall),
        if (texte != null && texte.treffer.isEmpty && ausfall == null)
          const WrHinweis('Keine freien Schriften zu dieser Suche.'),
        for (final t in texte?.treffer ?? const <FreiTreffer>[])
          FreiTrefferKarte(t),
      ],
    );
  }
}
