// Search in archives only: nothing from the ordinary web.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/verborgene_recherche.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';

class VerborgeneRechercheScreen extends StatefulWidget {
  const VerborgeneRechercheScreen({
    super.key,
    this.thema = '',
    this.recherche = const VerborgeneRecherche(),
  });

  /// Looked up at once when not empty.
  final String thema;
  final VerborgeneRecherche recherche;

  @override
  State<VerborgeneRechercheScreen> createState() =>
      _VerborgeneRechercheScreenState();
}

class _VerborgeneRechercheScreenState extends State<VerborgeneRechercheScreen> {
  late final _feld = TextEditingController(text: widget.thema);
  final _funde = <VerborgenerFund>[];
  String _thema = '';
  List<String> _ausgefallen = const [];
  int _seite = 0;
  bool _laedt = false;
  bool _fehler = false;
  bool _mehr = false;

  /// Answers to an older search are dropped.
  int _lauf = 0;

  static const _beispiele = [
    'Operation Gladio',
    'Stargate',
    'Cyberbunker',
    'Uranmine Wismut',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.thema.trim().isNotEmpty) unawaited(_neu(widget.thema));
  }

  @override
  void dispose() {
    _feld.dispose();
    super.dispose();
  }

  Future<void> _neu(String wort) async {
    final t = wort.trim();
    if (t.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    _feld.text = t;
    _thema = t;
    _seite = 0;
    _funde.clear();
    _ausgefallen = const [];
    _mehr = false;
    await _weiter();
  }

  Future<void> _weiter() async {
    final lauf = ++_lauf;
    setState(() {
      _laedt = true;
      _fehler = false;
    });
    try {
      final s = await widget.recherche.suche(_thema, seite: _seite + 1);
      if (!mounted || lauf != _lauf) return;
      setState(() {
        _seite++;
        final da = {for (final f in _funde) f.url};
        _funde.addAll(s.funde.where((f) => da.add(f.url)));
        _mehr = s.mehr;
        _ausgefallen = s.ausgefallen;
        _laedt = false;
      });
    } catch (_) {
      if (!mounted || lauf != _lauf) return;
      setState(() {
        _laedt = false;
        _fehler = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.materie,
        title: 'Nur Verborgenes',
        children: [
          TextField(
            controller: _feld,
            textInputAction: TextInputAction.search,
            onSubmitted: (v) => unawaited(_neu(v)),
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              hintText: 'Person, Ort oder Deckname',
              hintStyle: const TextStyle(color: Colors.white60, fontSize: 16),
              filled: true,
              fillColor: const Color(0xFF15161A),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              suffixIcon: IconButton(
                tooltip: 'Suchen',
                icon: const Icon(Icons.search_rounded,
                    size: 19, color: verborgenGold),
                onPressed: () => unawaited(_neu(_feld.text)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
              'Durchsucht werden der Lesesaal der CIA, DocumentCloud, '
              'FragDenStaat, das Britische Nationalarchiv, Berichte der NASA '
              'und des US-Energieministeriums und der Europäische Gerichtshof '
              'für Menschenrechte. Englische Wörter finden mehr.',
              style: verborgenSub),
          if (_thema.isEmpty) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 16, children: [
              for (final b in _beispiele)
                TextButton(
                  style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(48, 48),
                      alignment: Alignment.centerLeft),
                  onPressed: () => unawaited(_neu(b)),
                  child: Text(b, style: verborgenText),
                ),
            ]),
          ],
          const SizedBox(height: 8),
          for (final f in _funde) _Fund(f),
          if (_laedt) const WissenLaden('Die Archive werden gefragt'),
          if (_fehler)
            WissenFehler(
                'Die Archive antworten gerade nicht. Deine Suche bleibt '
                'stehen, versuch es gleich noch einmal.',
                onRetry: () => unawaited(_weiter())),
          if (!_laedt && !_fehler && _thema.isNotEmpty) ...[
            if (_funde.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                    'In diesen Archiven steht dazu nichts. Versuch ein '
                    'englisches Wort, einen Namen oder einen Decknamen.',
                    style: verborgenText),
              ),
            if (_ausgefallen.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                    'Diesmal ohne Antwort: ${_ausgefallen.join(', ')}.',
                    style: verborgenSub),
              ),
            if (_mehr)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: OutlinedButton(
                  onPressed: () => unawaited(_weiter()),
                  style:
                      OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
                  child: const Text('Mehr zeigen'),
                ),
              ),
          ],
        ],
      );
}

class _Fund extends StatelessWidget {
  const _Fund(this.fund);
  final VerborgenerFund fund;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: () => oeffneQuelle(context, fund.url),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0x1FFFFFFF))),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  [fund.archiv, fund.datum]
                      .where((s) => s.isNotEmpty)
                      .join(' · '),
                  style: verborgenSub.copyWith(color: verborgenGold)),
              const SizedBox(height: 3),
              Text(fund.titel,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: verborgenName),
              if (fund.auszug.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(fund.auszug,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: verborgenSub),
              ],
            ]),
          ),
        ),
      );
}
