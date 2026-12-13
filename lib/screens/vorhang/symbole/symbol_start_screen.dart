// Symbol-Lexikon of the world Vorhang: search, symbol of the day, saved ones,
// groups and cultures. Below the symbols in the app come hits from Wikidata.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/symbole/symbol_lexikon.dart';
import '../../../services/symbole_service.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart' show kWBMargin;
import '../../../widgets/welten/wissen_bausteine.dart';
import '../symbol_ursprung_screen.dart';
import 'symbol_bausteine.dart';
import 'symbol_bild.dart';
import 'symbol_datenbank.dart';
import 'symbol_detail_screen.dart';
import 'symbol_foto.dart';
import 'symbol_liste_screen.dart';
import 'symbol_live_screen.dart';

/// So many hits stand on the start page, the rest is one tap away.
const _ersteTreffer = 30;

class SymbolStartScreen extends StatefulWidget {
  const SymbolStartScreen({
    super.key,
    this.heute,
    this.frage = '',
    this.service,
  });

  /// Day for the symbol of the day; today if null.
  final DateTime? heute;

  /// Search to start with.
  final String frage;
  final SymboleService? service;

  @override
  State<SymbolStartScreen> createState() => _SymbolStartScreenState();
}

class _SymbolStartScreenState extends State<SymbolStartScreen> {
  late final _feld = TextEditingController(text: widget.frage);
  late final Symbolzeichen _tag =
      symbolDesTages(widget.heute ?? DateTime.now());
  late String _frage = widget.frage.trim();
  SymbolKultur? _kultur;

  @override
  void initState() {
    super.initState();
    unawaited(ladeSymbolDatenbank());
  }

  @override
  void dispose() {
    _feld.dispose();
    super.dispose();
  }

  void _suche(String text) {
    final neu = text.trim();
    if (neu == _frage) return;
    setState(() {
      _frage = neu;
      _kultur = null;
    });
  }

  void _leeren() {
    _feld.clear();
    _suche('');
  }

  @override
  Widget build(BuildContext context) => WBScaffold(
        world: WBWorld.vorhang,
        appBar: WBGlassAppBar(
          world: WBWorld.vorhang,
          title: 'Symbole',
          actions: [
            const SymbolFotoKnopf(),
            IconButton(
              tooltip: 'Gemerkte Symbole',
              icon: const Icon(Icons.bookmarks_rounded),
              onPressed: () =>
                  unawaited(symbolGeh(context, const SymbolMerklisteScreen())),
            ),
          ],
        ),
        body: ValueListenableBuilder<SymbolDatenbank>(
          valueListenable: symbolDatenbank,
          builder: (context, db, _) => ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(kWBMargin, 12, kWBMargin,
                32 + MediaQuery.paddingOf(context).bottom),
            children: [
              _suchfeld(),
              const SizedBox(height: 16),
              const SymbolFotoStreifen(),
              if (_frage.isEmpty) ..._uebersicht(db) else ..._treffer(db),
            ],
          ),
        ),
      );

  Widget _suchfeld() => TextField(
        controller: _feld,
        onChanged: _suche,
        onSubmitted: _suche,
        textInputAction: TextInputAction.search,
        maxLength: 80,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        cursorColor: symbolGold,
        decoration: InputDecoration(
          hintText: 'Symbol, Bedeutung oder Zeichen',
          hintStyle: const TextStyle(color: Colors.white54, fontSize: 16),
          counterText: '',
          prefixIcon: const Icon(Icons.search, color: symbolGold),
          suffixIcon: _frage.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Leeren',
                  icon: const Icon(Icons.clear, color: symbolGold),
                  onPressed: _leeren,
                ),
          filled: true,
          fillColor: const Color(0x66000000),
          border: _rahmen(0.2),
          enabledBorder: _rahmen(0.2),
          focusedBorder: _rahmen(0.6),
        ),
      );

  WBInsetBorder _rahmen(double alpha) => WBInsetBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: symbolGold.withValues(alpha: alpha)),
      );

  List<Widget> _uebersicht(SymbolDatenbank db) => [
        Text(
            '${alleSymbole.length + db.weitere.length} Symbole mit Herkunft und '
            'Bedeutung, auch ohne Netz. Die Suche findet dazu weitere aus '
            'Wikidata und Wikipedia.',
            style: symbolNeben),
        const SizedBox(height: 16),
        _SymbolDesTages(_tag),
        const SizedBox(height: 6),
        SymbolZeile(
          bild: const SymbolBildFlaeche(
            width: 64,
            height: 64,
            asset: 'assets/images/icons3d/tree.webp',
            icon: Icons.account_tree_outlined,
          ),
          name: 'Ursprung eines Zeichens',
          sub: 'Wann und wo es zuerst auftaucht',
          seite: () => const SymbolUrsprungScreen(),
        ),
        const WissenTitel('Gruppen'),
        const SizedBox(height: 4),
        LayoutBuilder(builder: (context, box) {
          final n = symbolSpalten(context, box.maxWidth, kachel: 140);
          return Column(children: [
            for (var i = 0; i < symbolGruppen.length; i += n)
              SymbolReihe(spalten: n, kinder: [
                for (final g in symbolGruppen.skip(i).take(n)) _gruppe(g),
              ]),
          ]);
        }),
        if (db.weitere.isNotEmpty) ...[
          const WissenTitel('Weitere Einträge'),
          for (final s in db.weitere) SymbolZeile.symbol(s),
        ],
        const WissenTitel('Nach Kultur'),
        const SizedBox(height: 4),
        Wrap(spacing: 8, runSpacing: 4, children: [
          for (final k in SymbolKultur.values) _kulturChip(k),
        ]),
      ];

  Widget _gruppe(SymbolGruppe g) => SymbolKachel(
        bild: SymbolBildFlaeche(
          width: double.infinity,
          height: 92,
          asset: g.asset,
          zeichen: g.zeichen,
          icon: g.icon,
        ),
        name: g.name,
        sub: '${g.symbole.length} Symbole',
        seite: () => SymbolListeScreen(titel: g.name, symbole: g.symbole),
      );

  Widget _kulturChip(SymbolKultur k) {
    final symbole = [
      for (final s in alleSymbole)
        if (s.kultur == k) s,
    ];
    return ActionChip(
      label: Text('${k.label} ${symbole.length}'),
      labelStyle: const TextStyle(color: Colors.white, fontSize: 14),
      backgroundColor: const Color(0xFF0F0809),
      side: BorderSide(color: symbolGold.withValues(alpha: 0.2)),
      onPressed: () => unawaited(symbolGeh(
          context, SymbolListeScreen(titel: k.label, symbole: symbole))),
    );
  }

  List<Widget> _treffer(SymbolDatenbank db) {
    final alle = sucheSymbole(_frage, weitere: db.weitere);
    final gefiltert = [
      for (final s in alle)
        if (_kultur == null || s.kultur == _kultur) s,
    ];
    return [
      if (alle.isEmpty)
        const Text('In der App steht dazu nichts.', style: symbolText)
      else ...[
        KulturFilter(
          symbole: alle,
          wahl: _kultur,
          onWahl: (k) => setState(() => _kultur = k),
        ),
        const SizedBox(height: 6),
        for (final s in gefiltert.take(_ersteTreffer))
          SymbolZeile.symbol(s, key: ValueKey(s.id)),
        if (gefiltert.length > _ersteTreffer)
          TextButton(
            style: TextButton.styleFrom(
                foregroundColor: symbolGold, minimumSize: const Size(48, 48)),
            onPressed: () => unawaited(symbolGeh(
                context,
                SymbolListeScreen(
                    titel: _frage, symbole: gefiltert, alsListe: true))),
            child: Text('Alle ${gefiltert.length} Treffer zeigen',
                style: const TextStyle(fontSize: 16)),
          ),
      ],
      SymbolLiveTreffer(
        key: const ValueKey('live'),
        frage: _frage,
        ohne: {for (final s in alle) s.wikidata},
        service: widget.service,
      ),
    ];
  }
}

class _SymbolDesTages extends StatelessWidget {
  const _SymbolDesTages(this.symbol);
  final Symbolzeichen symbol;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: WBPanel(
          world: WBWorld.vorhang,
          padding: const EdgeInsets.all(14),
          onTap: () => unawaited(
              symbolGeh(context, SymbolDetailScreen(symbol: symbol))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SymbolBildFlaeche.klein(symbol, width: 96, height: 96),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Symbol des Tages',
                      style: TextStyle(color: symbolGold, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(symbol.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          height: 1.2,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(symbol.bedeutung,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: symbolNeben),
                ],
              ),
            ),
          ]),
        ),
      );
}
