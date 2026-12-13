// "Schon gewusst?": a list of short true stories; a tap opens the story, from
// there it goes on to the next one.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/hidden_facts.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../shared/akten/akten_screen.dart';
import '../shared/erklaert/erklaert_screen.dart';
import '../shared/erklaert/verweis_zeile.dart';

const _nurGemerkt = 'Gemerkt';

class HiddenFactsScreen extends StatefulWidget {
  const HiddenFactsScreen({super.key, this.onAlleGelesen});

  /// Called once every story has been opened.
  final VoidCallback? onAlleGelesen;

  @override
  State<HiddenFactsScreen> createState() => _HiddenFactsScreenState();
}

class _HiddenFactsScreenState extends State<HiddenFactsScreen> {
  static const _kGemerkt = 'hidden_facts_favorites_v1';
  static const _kGelesen = 'hidden_facts_seen_v1';

  Set<String> _gemerkt = {};
  Set<String> _gelesen = {};
  String _filter = '';

  @override
  void initState() {
    super.initState();
    _lade();
  }

  Future<void> _lade() async {
    Set<String> lies(SharedPreferences p, String key) {
      try {
        final roh = p.getString(key);
        return roh == null
            ? {}
            : (jsonDecode(roh) as List).whereType<String>().toSet();
      } catch (e) {
        debugPrint('facts: $e');
        return {};
      }
    }

    try {
      final p = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _gemerkt = {..._gemerkt, ...lies(p, _kGemerkt)};
        _gelesen = {..._gelesen, ...lies(p, _kGelesen)};
      });
    } catch (e) {
      debugPrint('facts: $e');
    }
  }

  Future<void> _sichere(String key, Set<String> ids) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(key, jsonEncode(ids.toList()));
    } catch (e) {
      debugPrint('facts: $e');
    }
  }

  void _lies(Fakt f) {
    if (!_gelesen.add(f.id)) return;
    _sichere(_kGelesen, _gelesen);
    if (mounted) setState(() {});
    if (fakten.every((x) => _gelesen.contains(x.id))) {
      widget.onAlleGelesen?.call();
    }
  }

  void _merke(Fakt f) {
    setState(() {
      if (!_gemerkt.remove(f.id)) _gemerkt.add(f.id);
    });
    _sichere(_kGemerkt, _gemerkt);
  }

  List<Fakt> get _sichtbar => [
        for (final f in fakten)
          if (_filter.isEmpty ||
              (_filter == _nurGemerkt
                  ? _gemerkt.contains(f.id)
                  : f.kategorie == _filter))
            f,
      ];

  void _oeffne(List<Fakt> liste, int start) => Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => FaktSeite(
            liste: liste,
            start: start,
            gemerkt: (f) => _gemerkt.contains(f.id),
            onMerken: _merke,
            onGelesen: _lies,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final liste = _sichtbar;
    final kategorien = {for (final f in fakten) f.kategorie}.toList()..sort();
    final gelesen = fakten.where((f) => _gelesen.contains(f.id)).length;
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Schon gewusst?',
      children: [
        const Text(
          'Kurze wahre Geschichten, jede mit Bild und Quelle.',
          style: erklaertText,
        ),
        const SizedBox(height: 6),
        Text('$gelesen von ${fakten.length} gelesen', style: erklaertSub),
        const SizedBox(height: 12),
        FilterZeile(
          namen: ['', _nurGemerkt, ...kategorien],
          gewaehlt: _filter,
          onWahl: (f) => setState(() => _filter = f),
        ),
        const SizedBox(height: 8),
        if (liste.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Text(
              'Du hast dir noch nichts gemerkt. Öffne eine Geschichte und tipp '
              'oben auf den Stern.',
              style: erklaertText,
            ),
          ),
        for (final (i, f) in liste.indexed)
          BildZeile(
            titel: f.titel,
            unter: _gelesen.contains(f.id)
                ? '${f.kategorie}, gelesen'
                : f.kategorie,
            bild: f.bild?.datei,
            onTap: () => _oeffne(liste, i),
          ),
      ],
    );
  }
}

/// One story; swiping or the buttons lead to the others of the list.
class FaktSeite extends StatefulWidget {
  const FaktSeite({
    super.key,
    required this.liste,
    required this.start,
    required this.gemerkt,
    required this.onMerken,
    required this.onGelesen,
  });

  final List<Fakt> liste;
  final int start;
  final bool Function(Fakt) gemerkt;
  final ValueChanged<Fakt> onMerken;
  final ValueChanged<Fakt> onGelesen;

  @override
  State<FaktSeite> createState() => _FaktSeiteState();
}

class _FaktSeiteState extends State<FaktSeite> {
  late final PageController _seiten = PageController(initialPage: widget.start);
  late int _i = widget.start;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onGelesen(widget.liste[_i]);
    });
  }

  @override
  void dispose() {
    _seiten.dispose();
    super.dispose();
  }

  void _geh(int i) => _seiten.animateToPage(i,
      duration: const Duration(milliseconds: 250), curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    final n = widget.liste.length;
    final an = widget.gemerkt(widget.liste[_i]);
    return WBScaffold(
      world: WBWorld.neutral,
      appBar: WBGlassAppBar(
        world: WBWorld.neutral,
        title: 'Schon gewusst?',
        actions: [
          IconButton(
            tooltip: an ? 'Nicht mehr merken' : 'Merken',
            icon: Icon(an ? Icons.star : Icons.star_border,
                color: an ? erklaertGold : Colors.white70),
            onPressed: () =>
                setState(() => widget.onMerken(widget.liste[_i])),
          ),
        ],
      ),
      body: Column(children: [
        Expanded(
          child: PageView.builder(
            controller: _seiten,
            itemCount: n,
            onPageChanged: (i) {
              setState(() => _i = i);
              widget.onGelesen(widget.liste[i]);
            },
            itemBuilder: (_, i) => _Geschichte(widget.liste[i]),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(children: [
              IconButton(
                tooltip: 'Vorige Geschichte',
                icon: const Icon(Icons.chevron_left),
                color: Colors.white,
                onPressed: _i == 0 ? null : () => _geh(_i - 1),
              ),
              Expanded(
                child: Text('${_i + 1} von $n',
                    textAlign: TextAlign.center, style: erklaertSub),
              ),
              IconButton(
                tooltip: 'Nächste Geschichte',
                icon: const Icon(Icons.chevron_right_rounded),
                color: Colors.white,
                onPressed: _i == n - 1 ? null : () => _geh(_i + 1),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Geschichte extends StatelessWidget {
  const _Geschichte(this.fakt);
  final Fakt fakt;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Text(fakt.kategorie,
              style: const TextStyle(color: erklaertGold, fontSize: 14)),
          const SizedBox(height: 4),
          Text(fakt.titel,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  height: 1.25,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 14),
          if (fakt.bild case final bild?)
            AktenBildKarte(WBWorld.neutral, bild),
          Text(fakt.text, style: erklaertText),
          const SizedBox(height: 10),
          QuelleLink(fakt.quelle.name, fakt.quelle.url),
          VerweisListe(fakt.verweise, titel: 'Mehr dazu'),
        ],
      );
}
