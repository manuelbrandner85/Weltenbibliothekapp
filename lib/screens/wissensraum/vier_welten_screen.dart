// Weltenbibliothek 7.0, item 28 "Vier-Welten-Intelligenz": any topic seen
// through all four worlds side by side.
//
// Builds on what exists: the curated "Vier Linsen" texts (16 topics) stay
// and are shown when the topic is one of them; for every other topic the
// page collects what each world of the app already has (local index of the
// search) and what the library memory finds by meaning (/api/wissen/suche
// per world). Words that carry the topic in several worlds are shown as
// bridges. From here the same topic goes on to the knowledge universe, the
// four mentors and the rabbit hole.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/vier_linsen.dart';
import '../../services/cross_world_topics_service.dart';
import '../../services/wissen_service.dart';
import '../../services/wissensraum/welten_index.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/wissen/lese_begleiter.dart' show WissenTrefferZeile;
import '../materie/kaninchenbau/kaninchenbau_screen.dart';
import '../shared/vier_linsen_screen.dart';
import 'rat_der_vier_screen.dart';
import 'universum_screen.dart';
import 'wr_index.dart';
import 'wr_stil.dart';

/// Loads the library passages of one world; replaced in tests.
typedef WeltSuche = Future<List<WissenTreffer>> Function(
    String thema, String welt);

Future<List<WissenTreffer>> _bibliothek(String thema, String welt) async =>
    (await WissenService.instance.suche(thema, welt: welt, anzahl: 3)).treffer;

/// Curated lens of the topic, if the topic is one of the sixteen.
Linse? linseFuer(String thema) {
  final t = thema.trim().toLowerCase();
  if (t.isEmpty) return null;
  for (final l in linsen) {
    final titel = l.titel.toLowerCase();
    if (titel == t ||
        l.slug == t ||
        titel.replaceFirst(RegExp(r'^(der|die|das) '), '') == t) {
      return l;
    }
  }
  return null;
}

class VierWeltenScreen extends StatefulWidget {
  const VierWeltenScreen({super.key, this.thema, this.weltSuche});

  final String? thema;
  final WeltSuche? weltSuche;

  @override
  State<VierWeltenScreen> createState() => _VierWeltenScreenState();
}

class _VierWeltenScreenState extends State<VierWeltenScreen> {
  final _eingabe = TextEditingController();
  WeltenIndex? _index;
  String _thema = '';
  Map<String, List<IndexEintrag>> _welten = const {};
  List<Bruecke> _bruecken = const [];
  final _bib = <String, List<WissenTreffer>>{};
  final _bibFehler = <String>{};
  int _lauf = 0;

  @override
  void initState() {
    super.initState();
    final t = widget.thema?.trim() ?? '';
    _eingabe.text = t;
    unawaited(weltenIndexSpaeter().then((i) {
      if (!mounted) return;
      setState(() => _index = i);
      if (t.isNotEmpty) _suche(t);
    }));
  }

  @override
  void dispose() {
    _eingabe.dispose();
    super.dispose();
  }

  void _suche(String eingabe) {
    final thema = eingabe.trim();
    final index = _index;
    if (thema.length < 2 || index == null) return;
    FocusScope.of(context).unfocus();
    final welten = index.nachWelten(thema);
    final lauf = ++_lauf;
    setState(() {
      _thema = thema;
      _eingabe.text = thema;
      _welten = welten;
      _bruecken = index.bruecken(welten, thema: thema);
      _bib.clear();
      _bibFehler.clear();
    });
    final suche = widget.weltSuche ?? _bibliothek;
    for (final w in weltenReihe) {
      unawaited(suche(thema, w).then((liste) {
        if (!mounted || lauf != _lauf) return;
        // The app's own entries are already listed above.
        final eigene = {for (final e in welten[w]!) e.treffer.titel};
        setState(() => _bib[w] = [
              for (final t in liste)
                if (!eigene.contains(t.titel)) t,
            ]);
      }).catchError((Object _) {
        if (mounted && lauf == _lauf) setState(() => _bibFehler.add(w));
      }));
    }
  }

  @override
  Widget build(BuildContext context) {
    final linse = linseFuer(_thema);
    final leer = _welten.values.every((l) => l.isEmpty);
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Vier Welten, ein Thema',
      children: [
        const WrKopf(
          foto: 'assets/images/tools/intro_halle.webp',
          text: 'Gib ein Thema ein. Du siehst nebeneinander, was Materie, '
              'Energie, Vorhang und Ursprung dazu haben, und welche Wörter '
              'die Welten verbinden.',
        ),
        TextField(
          controller: _eingabe,
          textInputAction: TextInputAction.search,
          onSubmitted: _suche,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: InputDecoration(
            hintText: 'Thema, zum Beispiel Mond oder Pyramiden',
            hintStyle: const TextStyle(color: Colors.white60),
            prefixIcon: const Icon(Icons.search_rounded, color: Colors.white54),
            suffixIcon: IconButton(
              tooltip: 'Ansehen',
              icon: const Icon(Icons.arrow_forward_rounded,
                  color: Colors.white70),
              onPressed: () => _suche(_eingabe.text),
            ),
            filled: true,
            fillColor: const Color(0xFF15161A),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (_thema.isEmpty) ...[
          const Text('Zum Anfangen', style: wrLeise),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final l in linsen.take(10))
              ActionChip(
                label: Text(l.titel),
                onPressed: _index == null ? null : () => _suche(l.titel),
              ),
          ]),
        ],
        if (_index == null)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Text('Die Bibliothek wird geordnet ...', style: wrLeise),
          ),
        if (_thema.isNotEmpty && _index != null) ...[
          if (linse != null) _linsenKarte(linse),
          if (_bruecken.isNotEmpty) _brueckenTeil(),
          if (leer && _bib.values.every((l) => l.isEmpty))
            WrHinweis('Zu „$_thema“ steht in der App noch nichts. Die '
                'Bibliothek sucht weiter nach Bedeutung, oder probiere ein '
                'anderes Wort.'),
          for (final w in weltenReihe) _weltTeil(w),
          const SizedBox(height: 8),
          WrWeiter(
            icon: Icons.bubble_chart_rounded,
            text: 'Im Wissensuniversum weiterwandern',
            onTap: () =>
                wrOeffne<void>(context, UniversumScreen(thema: _thema)),
          ),
          WrWeiter(
            icon: Icons.groups,
            text: 'Die vier Mentoren dazu fragen',
            onTap: () =>
                wrOeffne<void>(context, RatDerVierScreen(frage: _thema)),
          ),
          WrWeiter(
            icon: Icons.travel_explore,
            text: 'Im Kaninchenbau tiefer graben',
            onTap: () => wrOeffne<void>(
                context, KaninchenbauScreen(initialTopic: _thema)),
          ),
        ],
      ],
    );
  }

  Widget _linsenKarte(Linse l) => WrKarte(
        onTap: () => wrOeffne<void>(
          context,
          VierLinsenScreen(
            topic: CrossWorldTopic(
              id: 'lokal-${l.slug}',
              slug: l.slug,
              title: l.titel,
              subtitle: l.kurz,
              sortOrder: l.ordnung,
              lenses: l.texte,
            ),
          ),
        ),
        child: Row(children: [
          const Icon(Icons.hub_rounded, color: Colors.white70),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('„${l.titel}“ mit vier Blicken', style: wrTitel),
              const SizedBox(height: 2),
              const Text('Von der Redaktion geschrieben, je Welt ein Text',
                  style: wrLeise),
            ]),
          ),
          const Icon(Icons.chevron_right_rounded, color: Colors.white38),
        ]),
      );

  Widget _brueckenTeil() => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Was die Welten verbindet', style: wrTitel),
          const SizedBox(height: 4),
          const Text(
              'Diese Wörter tauchen zum Thema in mehreren Welten auf. Tippe '
              'eines an, um ihm zu folgen.',
              style: wrLeise),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final b in _bruecken)
              ActionChip(
                avatar: _punkte(b.welten),
                label: Text(_index!.anzeige(b.wort)),
                onPressed: () => _suche(_index!.anzeige(b.wort)),
              ),
          ]),
        ]),
      );

  Widget _punkte(List<String> welten) => SizedBox(
        width: 8.0 * welten.length + 2,
        child: Row(children: [
          for (final w in welten)
            Container(
              width: 7,
              height: 7,
              margin: const EdgeInsets.only(right: 1),
              decoration:
                  BoxDecoration(color: wrWeltFarben[w], shape: BoxShape.circle),
            ),
        ]),
      );

  Widget _weltTeil(String w) {
    final eigene = _welten[w] ?? const <IndexEintrag>[];
    final bib = _bib[w];
    return WrKarte(
      welt: w,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(wrWeltNamen[w]!,
            style: TextStyle(
                color: wrHell(w), fontSize: 18, fontWeight: FontWeight.w600)),
        Text(wrWeltBlick[w]!, style: wrLeise),
        const SizedBox(height: 6),
        if (eigene.isEmpty)
          const Text('In dieser Welt steht dazu noch nichts.', style: wrLeise),
        for (final e in eigene) _EintragZeile(e),
        if (bib == null && !_bibFehler.contains(w))
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child:
                Text('Die Bibliothek sucht nach Bedeutung ...', style: wrLeise),
          ),
        if (_bibFehler.contains(w))
          const WrHinweis('Die Bibliothek antwortet gerade nicht. Oben steht '
              'alles, was die App selbst hat.'),
        if (bib != null && bib.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Aus der Bibliothek, nach Bedeutung gefunden',
                style: wrLeise),
          ),
          for (final t in bib) WissenTrefferZeile(treffer: t),
        ],
      ]),
    );
  }
}

class _EintragZeile extends StatelessWidget {
  const _EintragZeile(this.e);
  final IndexEintrag e;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => e.treffer.oeffnen(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.treffer.titel,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 16)),
                  const SizedBox(height: 2),
                  Text(e.treffer.untertitel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: wrLeise),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white38),
          ]),
        ),
      );
}
