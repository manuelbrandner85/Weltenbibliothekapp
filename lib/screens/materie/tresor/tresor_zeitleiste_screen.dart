// Timeline of the Tresor: one page per decade, swiped sideways, filtered by
// world and section.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_interaktiv.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'tresor_bausteine.dart';
import 'tresor_raum.dart';
import 'tresor_screen.dart';

class TresorZeitleisteScreen extends StatefulWidget {
  const TresorZeitleisteScreen(
      {super.key, this.akten, this.service, this.startSeite});
  final List<TresorAkte>? akten;
  final TresorService? service;

  /// Page shown first, for preview pictures; else the newest decade.
  final int? startSeite;

  @override
  State<TresorZeitleisteScreen> createState() => _TresorZeitleisteState();
}

class _TresorZeitleisteState extends State<TresorZeitleisteScreen> {
  TresorService get _service => widget.service ?? TresorService.instance;
  List<TresorAkte>? _akten;
  String? _fehler;
  String? _welt;
  String? _rubrik;
  PageController? _seiten;
  int _seite = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  @override
  void dispose() {
    _seiten?.dispose();
    super.dispose();
  }

  Future<void> _laden() async {
    try {
      final a = widget.akten ?? await _service.eintraege();
      if (mounted) {
        setState(() => _akten = a);
        _neuStarten();
      }
    } on TresorFehler catch (e) {
      if (mounted) setState(() => _fehler = e.text);
    }
  }

  List<TresorEpoche> get _epochen =>
      tresorZeitleiste(_akten ?? const [], welt: _welt, rubrik: _rubrik);

  void _neuStarten() {
    final n = _epochen.length;
    final start = (widget.startSeite ?? n - 1).clamp(0, n == 0 ? 0 : n - 1);
    _seiten?.dispose();
    setState(() {
      _seite = start;
      _seiten = PageController(initialPage: start);
    });
  }

  void _gehe(int i) => unawaited(_seiten?.animateToPage(i,
      duration: const Duration(milliseconds: 280), curve: Curves.easeOut));

  @override
  Widget build(BuildContext context) {
    final akten = _akten;
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Zeitleiste',
      grund: tresorGrund,
      children: [
        if (_fehler != null)
          Text(_fehler!, style: verborgenText)
        else if (akten == null || _seiten == null)
          tresorLaden
        else
          ..._inhalt(akten),
      ],
    );
  }

  List<Widget> _inhalt(List<TresorAkte> akten) {
    final epochen = _epochen;
    final rubriken = tresorRubrikenMitZeit(akten, welt: _welt);
    return [
      const Text(
          'Wische nach links und rechts durch die Jahrzehnte. Jede Akte steht '
          'bei dem Jahr, in dem es geschah.',
          style: verborgenSub),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 4, children: [
        for (final w in [null, ...tresorWelten.keys])
          ChoiceChip(
            label: Text(w == null ? 'Alle Welten' : tresorWelten[w]!),
            selected: w == _welt,
            onSelected: (_) {
              _welt = w;
              _rubrik = null;
              _neuStarten();
            },
          ),
      ]),
      const SizedBox(height: 6),
      SizedBox(
        height: 48,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final r in [null, ...rubriken])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(r ?? 'Alle Themen'),
                selected: r == _rubrik,
                onSelected: (_) {
                  _rubrik = r;
                  _neuStarten();
                },
              ),
            ),
        ]),
      ),
      const SizedBox(height: 10),
      if (epochen.isEmpty)
        const Text('Zu dieser Auswahl gibt es keine Akte mit Datum.',
            style: verborgenText)
      else ...[
        _leiste(epochen),
        const SizedBox(height: 8),
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.62,
          child: PageView.builder(
            controller: _seiten,
            itemCount: epochen.length,
            onPageChanged: (i) => setState(() => _seite = i),
            itemBuilder: (context, i) => _epoche(epochen[i]),
          ),
        ),
      ],
    ];
  }

  /// The decades as a strip of dots: where you are and where to go.
  Widget _leiste(List<TresorEpoche> epochen) {
    final e = epochen[_seite.clamp(0, epochen.length - 1)];
    return Row(children: [
      IconButton(
        tooltip: 'Früher',
        onPressed: _seite > 0 ? () => _gehe(_seite - 1) : null,
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      Expanded(
        child: Column(children: [
          Text(e.name,
              style:
                  verborgenName.copyWith(color: verborgenGold, fontSize: 20)),
          Text(
              '${_seite + 1} von ${epochen.length} · ${e.akten.length} ${e.akten.length == 1 ? 'Akte' : 'Akten'}',
              style: verborgenSub),
        ]),
      ),
      IconButton(
        tooltip: 'Später',
        onPressed: _seite < epochen.length - 1 ? () => _gehe(_seite + 1) : null,
        icon: const Icon(Icons.arrow_forward_rounded),
      ),
    ]);
  }

  Widget _epoche(TresorEpoche e) => ListView(
        padding: EdgeInsets.zero,
        children: [
          for (final a in e.akten)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                width: 18,
                child: Column(children: [
                  Container(
                      width: 2, height: 22, color: const Color(0x55EBBE3A)),
                  const Icon(Icons.circle, size: 10, color: verborgenGold),
                  Container(
                      width: 2, height: 70, color: const Color(0x55EBBE3A)),
                ]),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: TresorAkteZeile(a,
                    oben: '${a.von!.year} · ${tresorWelten[a.welt] ?? a.welt}',
                    onTap: () => verborgenGeh(
                        context, TresorAkteScreen(a, service: widget.service))),
              ),
            ]),
        ],
      );
}
