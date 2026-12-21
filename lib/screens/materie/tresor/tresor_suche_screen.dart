// Full text search through every text of the Tresor, with the place where
// the words were found.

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

class TresorSucheScreen extends StatefulWidget {
  const TresorSucheScreen(
      {super.key, this.akten, this.service, this.suche, this.funde});
  final List<TresorAkte>? akten;
  final TresorService? service;

  /// Search and hits for preview pictures; skips the server.
  final String? suche;
  final List<TresorFund>? funde;

  @override
  State<TresorSucheScreen> createState() => _TresorSucheScreenState();
}

class _TresorSucheScreenState extends State<TresorSucheScreen> {
  TresorService get _service => widget.service ?? TresorService.instance;
  late final _feld = TextEditingController(text: widget.suche ?? '');
  Timer? _warten;
  List<TresorFund>? _funde;
  String? _fehler;
  bool _laeuft = false;
  int _nummer = 0;

  @override
  void initState() {
    super.initState();
    _funde = widget.funde;
  }

  @override
  void dispose() {
    _warten?.cancel();
    _feld.dispose();
    super.dispose();
  }

  void _getippt(String t) {
    if (widget.funde != null) return;
    _warten?.cancel();
    _warten =
        Timer(const Duration(milliseconds: 450), () => unawaited(_suchen(t)));
  }

  Future<void> _suchen(String t) async {
    final nr = ++_nummer;
    if (t.trim().length < 2) {
      setState(() {
        _funde = null;
        _fehler = null;
      });
      return;
    }
    setState(() => _laeuft = true);
    try {
      final f = await _service.finden(t);
      if (mounted && nr == _nummer) {
        setState(() {
          _funde = f;
          _fehler = null;
        });
      }
    } on TresorFehler catch (e) {
      if (mounted && nr == _nummer) setState(() => _fehler = e.text);
    } finally {
      if (mounted && nr == _nummer) setState(() => _laeuft = false);
    }
  }

  Future<void> _oeffnen(TresorFund f) async {
    try {
      final akten = widget.akten ?? await _service.eintraege();
      final a = akten.where((x) => x.id == f.id).firstOrNull;
      if (a != null && mounted) {
        verborgenGeh(context, TresorAkteScreen(a, service: widget.service));
      }
    } on TresorFehler catch (e) {
      if (mounted) tresorMeldung(context, e.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final funde = _funde;
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Volltextsuche',
      grund: tresorGrund,
      children: [
        TextField(
          controller: _feld,
          onChanged: _getippt,
          onSubmitted: (t) => unawaited(_suchen(t)),
          textInputAction: TextInputAction.search,
          style: verborgenText,
          decoration: InputDecoration(
            labelText: 'Wonach suchst du?',
            hintText: 'zum Beispiel Guantanamo, Penicillin, Schwärzung',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _laeuft
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : null,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
            'Sucht in Titeln, Zusammenfassungen, Gegenbelegen und den '
            'Volltexten. Mehrere Wörter müssen alle vorkommen, "in Anführungszeichen" '
            'sucht die genaue Folge, ein Minus schließt ein Wort aus.',
            style: verborgenSub),
        const SizedBox(height: 10),
        if (_fehler != null)
          Text(_fehler!, style: verborgenText)
        else if (funde != null && funde.isEmpty)
          const Text('Nichts gefunden. Versuch ein anderes Wort.',
              style: verborgenText)
        else if (funde != null) ...[
          Text(funde.length == 1 ? 'Ein Treffer' : '${funde.length} Treffer',
              style: verborgenSub),
          for (final f in funde) _treffer(f),
        ],
      ],
    );
  }

  Widget _treffer(TresorFund f) => Semantics(
        button: true,
        child: InkWell(
          onTap: () => unawaited(_oeffnen(f)),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0x1FFFFFFF))),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${tresorWelten[f.welt] ?? f.welt} · ${f.rubrik}',
                  style: verborgenSub.copyWith(color: verborgenGold)),
              const SizedBox(height: 2),
              Text(f.titel, style: verborgenName),
              const SizedBox(height: 4),
              Text.rich(
                TextSpan(children: [
                  for (final t in tresorAusschnitt(f.ausschnitt))
                    TextSpan(
                      text: t.text,
                      style: t.treffer
                          ? const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              backgroundColor: Color(0x40EBBE3A))
                          : null,
                    ),
                ]),
                style: verborgenSub,
              ),
            ]),
          ),
        ),
      );
}
