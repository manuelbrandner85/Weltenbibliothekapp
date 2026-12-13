// Symbol-Lexikon: all symbols of a group, a culture or a search, as a grid of
// pictures or as a list with the meaning, and the reader's saved symbols.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/symbole/symbol_lexikon.dart';
import '../../../services/symbole_service.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart' show WBSubPage, kWBMargin;
import '../../../widgets/welten/wissen_bausteine.dart';
import 'symbol_bausteine.dart';
import 'symbol_datenbank.dart';
import 'symbol_foto.dart';

class SymbolListeScreen extends StatefulWidget {
  const SymbolListeScreen({
    super.key,
    required this.titel,
    required this.symbole,
    this.alsListe = false,
  });

  final String titel;
  final List<Symbolzeichen> symbole;
  final bool alsListe;

  @override
  State<SymbolListeScreen> createState() => _SymbolListeScreenState();
}

class _SymbolListeScreenState extends State<SymbolListeScreen> {
  SymbolKultur? _kultur;
  late bool _liste = widget.alsListe;

  @override
  Widget build(BuildContext context) {
    final symbole = [
      for (final s in widget.symbole)
        if (_kultur == null || s.kultur == _kultur) s,
    ];
    return WBScaffold(
      world: WBWorld.vorhang,
      appBar: WBGlassAppBar(
        world: WBWorld.vorhang,
        title: widget.titel,
        actions: [
          const SymbolFotoKnopf(),
          IconButton(
            tooltip: _liste ? 'Als Bilder zeigen' : 'Als Liste zeigen',
            icon: Icon(_liste ? Icons.grid_view : Icons.view_list),
            onPressed: () => setState(() => _liste = !_liste),
          ),
        ],
      ),
      body: LayoutBuilder(builder: (context, box) {
        final n = symbolSpalten(context, box.maxWidth - 2 * kWBMargin);
        final reihen =
            _liste ? symbole.length : (symbole.length + n - 1) ~/ n;
        return ListView.builder(
          padding: EdgeInsets.fromLTRB(kWBMargin, 12, kWBMargin,
              32 + MediaQuery.paddingOf(context).bottom),
          itemCount: reihen + 1,
          itemBuilder: (context, i) {
            if (i == 0) return _kopf(symbole.length);
            if (_liste) return SymbolZeile.symbol(symbole[i - 1]);
            return SymbolReihe(spalten: n, kinder: [
              for (final s in symbole.skip((i - 1) * n).take(n))
                SymbolKachel.symbol(s),
            ]);
          },
        );
      }),
    );
  }

  Widget _kopf(int anzahl) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SymbolFotoStreifen(),
        KulturFilter(
          symbole: widget.symbole,
          wahl: _kultur,
          onWahl: (k) => setState(() => _kultur = k),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 14),
          child: Text(anzahl == 1 ? '1 Symbol' : '$anzahl Symbole',
              style: symbolNeben),
        ),
      ]);
}

/// Everything the reader has saved, newest first. Works offline.
class SymbolMerklisteScreen extends StatefulWidget {
  const SymbolMerklisteScreen({super.key});

  @override
  State<SymbolMerklisteScreen> createState() => _SymbolMerklisteScreenState();
}

class _SymbolMerklisteScreenState extends State<SymbolMerklisteScreen> {
  List<String>? _eintraege;

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    final e = await SymbolMerkliste.laden();
    if (mounted) setState(() => _eintraege = e);
  }

  void _neu() => unawaited(_laden());

  Widget _zeile(String eintrag) {
    final teile = eintrag.split('|');
    final id = teile.first;
    final name = teile.length > 1 ? teile[1] : '';
    var symbol = symbolNachId(id);
    for (final s in symbolDatenbank.value.weitere) {
      if (s.id == id) symbol = s;
    }
    if (symbol != null) {
      return SymbolZeile.symbol(symbol, key: ValueKey(id), danach: _neu);
    }
    if (RegExp(r'^Q\d+$').hasMatch(id) && name.isNotEmpty) {
      return SymbolZeile.treffer(SymbolTreffer(id: id, name: name),
          key: ValueKey(id), danach: _neu);
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final e = _eintraege;
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Gemerkte Symbole',
      children: [
        if (e == null)
          const WissenLaden('Wird geöffnet …')
        else if (e.isEmpty)
          const Text(
            'Noch nichts gemerkt. Öffne ein Symbol und tippe oben auf das '
            'Lesezeichen.',
            style: symbolText,
          )
        else
          for (final eintrag in e) _zeile(eintrag),
      ],
    );
  }
}
