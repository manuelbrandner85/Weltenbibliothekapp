// Symbol-Lexikon: hits from Wikidata below the symbols of the app, and the
// page for one of them with the first lines of the German Wikipedia.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/symbole_service.dart';
import '../../../services/welten_wissen_service.dart' show WissenNetError;
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart' show kWBMargin;
import '../../../widgets/welten/wissen_bausteine.dart';
import 'symbol_bausteine.dart';
import 'symbol_bild.dart';
import 'symbol_detail_screen.dart';

/// Hits for [frage] from the net. Waits until the reader has stopped typing.
class SymbolLiveTreffer extends StatefulWidget {
  const SymbolLiveTreffer({
    super.key,
    required this.frage,
    this.ohne = const {},
    this.service,
  });

  final String frage;

  /// Wikidata numbers that are already on the page.
  final Set<String> ohne;
  final SymboleService? service;

  @override
  State<SymbolLiveTreffer> createState() => _SymbolLiveTrefferState();
}

class _SymbolLiveTrefferState extends State<SymbolLiveTreffer>
    with AutomaticKeepAliveClientMixin {
  /// Scrolling away must not start the search again.
  @override
  bool get wantKeepAlive => true;

  late final SymboleService _svc = widget.service ?? SymboleService();
  Timer? _warten;
  List<SymbolTreffer> _treffer = const [];
  int _seite = 0;
  bool _weiter = false;
  bool _laedt = false;
  String? _fehler;

  /// Counts the questions, so a late answer to an old one is dropped.
  int _lauf = 0;

  @override
  void initState() {
    super.initState();
    _neueFrage();
  }

  @override
  void didUpdateWidget(SymbolLiveTreffer old) {
    super.didUpdateWidget(old);
    if (old.frage != widget.frage) _neueFrage();
  }

  @override
  void dispose() {
    _warten?.cancel();
    if (widget.service == null) _svc.dispose();
    super.dispose();
  }

  void _neueFrage() {
    _warten?.cancel();
    _lauf++;
    _treffer = const [];
    _seite = 0;
    _weiter = false;
    _fehler = null;
    _laedt = widget.frage.length >= 3;
    if (_laedt) {
      _warten = Timer(const Duration(milliseconds: 800), _laden);
    }
  }

  Future<void> _laden() async {
    final lauf = _lauf;
    setState(() {
      _laedt = true;
      _fehler = null;
    });
    try {
      final r = await _svc.suche(widget.frage, seite: _seite + 1);
      if (!mounted || lauf != _lauf) return;
      final da = {for (final t in _treffer) t.id};
      setState(() {
        _seite++;
        _weiter = r.weiter;
        _treffer = [
          ..._treffer,
          for (final t in r.treffer)
            if (da.add(t.id)) t,
        ];
        _laedt = false;
      });
    } on WissenNetError catch (e) {
      if (!mounted || lauf != _lauf) return;
      setState(() {
        _fehler = e.message;
        _laedt = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (widget.frage.length < 3) return const SizedBox.shrink();
    final treffer = [
      for (final t in _treffer)
        if (!widget.ohne.contains(t.id)) t,
    ];
    final fehler = _fehler;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const WissenTitel('Mehr aus Wikidata und Wikipedia'),
      for (final t in treffer)
        SymbolZeile.treffer(t, key: ValueKey('live_${t.id}')),
      if (_laedt)
        const WissenLaden('Ich suche weitere Symbole …')
      else if (fehler != null)
        WissenFehler(fehler, onRetry: () => unawaited(_laden()))
      else ...[
        if (treffer.isEmpty)
          const Text('Hier gibt es nichts Weiteres zu diesem Begriff.',
              style: symbolNeben),
        if (_weiter)
          TextButton(
            style: TextButton.styleFrom(
                foregroundColor: symbolGold, minimumSize: const Size(48, 48)),
            onPressed: () => unawaited(_laden()),
            child: const Text('Mehr laden', style: TextStyle(fontSize: 16)),
          ),
      ],
    ]);
  }
}

class SymbolLiveScreen extends StatefulWidget {
  const SymbolLiveScreen({
    super.key,
    required this.treffer,
    this.initial,
    this.service,
  });

  final SymbolTreffer treffer;

  /// Answer to show without loading (survey pictures, tests).
  final SymbolLiveDetail? initial;
  final SymboleService? service;

  @override
  State<SymbolLiveScreen> createState() => _SymbolLiveScreenState();
}

class _SymbolLiveScreenState extends State<SymbolLiveScreen> {
  late final SymboleService _svc = widget.service ?? SymboleService();
  late SymbolLiveDetail? _detail = widget.initial;
  String? _fehler;

  @override
  void initState() {
    super.initState();
    if (_detail == null) unawaited(_laden());
  }

  @override
  void dispose() {
    if (widget.service == null) _svc.dispose();
    super.dispose();
  }

  Future<void> _laden() async {
    if (_fehler != null) setState(() => _fehler = null);
    try {
      final d = await _svc.detail(widget.treffer.id);
      if (mounted) setState(() => _detail = d);
    } on WissenNetError catch (e) {
      if (mounted) setState(() => _fehler = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.treffer;
    final d = _detail;
    final fehler = _fehler;
    final bild = t.verboten ? null : d?.bild ?? t.bild;
    final gesperrt = t.verboten || (d?.hinweis.isNotEmpty ?? false);
    SymbolBildFlaeche flaeche(double hoehe) => SymbolBildFlaeche(
          width: double.infinity,
          height: hoehe,
          radius: 16,
          url: gesperrt ? '' : bild?.url ?? '',
          icon: gesperrt ? Icons.gavel : Icons.category_outlined,
          netzZuerst: true,
          foto: bild?.foto ?? false,
          label: gesperrt ? null : 'Bild: ${t.name}',
        );
    return WBScaffold(
      world: WBWorld.vorhang,
      appBar: WBGlassAppBar(
        world: WBWorld.vorhang,
        title: 'Symbol',
        actions: [SymbolMerkKnopf(id: t.id, name: t.name)],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
            kWBMargin, 12, kWBMargin, 32 + MediaQuery.paddingOf(context).bottom),
        children: [
          SymbolBildVergleich(
            name: t.name,
            bild: flaeche(gesperrt ? 120 : 260),
            schmal: flaeche(180),
            vollUrl: gesperrt ? '' : bild?.url ?? '',
            foto: bild?.foto ?? false,
          ),
          if (bild != null && !gesperrt)
            BildNachweis(
                urheber: bild.urheber, lizenz: bild.lizenz, seite: bild.seite),
          const SizedBox(height: 14),
          SymbolKopf(
            name: d?.name ?? t.name,
            weitere: d?.weitere ?? const [],
            zeile: d?.art.join(', ') ?? '',
          ),
          if (d != null && d.hinweis.isNotEmpty) ...[
            const SizedBox(height: 16),
            SymbolHinweis(d.hinweis),
          ],
          if (fehler != null)
            WissenFehler(fehler, onRetry: () => unawaited(_laden()))
          else if (d == null)
            const WissenLaden('Ich hole den Eintrag …')
          else ...[
            SymbolAbschnitt('Kurz gesagt', d.text.isEmpty ? d.kurz : ''),
            SymbolAbschnitt('Was es ist', d.text),
            SymbolAbschnitt('Steht für', d.bedeutet.join(', ')),
            SymbolAbschnitt('Herkunft', d.kultur.join(', ')),
            SymbolAbschnitt('Gehört zu', d.teil.join(', ')),
            if (!gesperrt) ...[
              const SizedBox(height: 20),
              SymbolUrsprungKnopf(d.name),
            ],
            const WissenTitel('Quellen'),
            for (final q in d.quellen)
              QuelleLink(q.name, q.url,
                  lizenz: q.name.startsWith('Wikipedia') ? 'CC BY-SA 4.0' : ''),
          ],
        ],
      ),
    );
  }
}
