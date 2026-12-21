// Asks the files of the Tresor: the AI answers from them alone and names
// the file behind every statement.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_modell.dart';
import '../../../services/tresor_archiv_service.dart';
import '../../../services/tresor_service.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'tresor_bausteine.dart';
import 'tresor_raum.dart';
import 'tresor_screen.dart';

const _beispiele = [
  'Was geschah bei MKUltra?',
  'Welche Akten gibt es über JPMorgan und Epstein?',
  'Was ist an Operation Northwoods belegt?',
];

class TresorFragenScreen extends StatefulWidget {
  const TresorFragenScreen(
      {super.key, required this.akten, this.service, this.frage, this.antwort});
  final List<TresorAkte> akten;
  final TresorArchivService? service;

  /// Fixed question and answer for preview pictures; skips the AI.
  final String? frage;
  final TresorAntwort? antwort;

  @override
  State<TresorFragenScreen> createState() => _TresorFragenScreenState();
}

class _TresorFragenScreenState extends State<TresorFragenScreen> {
  late final TresorArchivService _service =
      widget.service ?? TresorArchivService();
  late final _feld = TextEditingController(text: widget.frage);
  late TresorAntwort? _antwort = widget.antwort;
  String? _fehler;
  bool _laeuft = false;

  @override
  void dispose() {
    _feld.dispose();
    if (widget.service == null) _service.schliessen();
    super.dispose();
  }

  Future<void> _fragen([String? frage]) async {
    if (frage != null) _feld.text = frage;
    final f = _feld.text.trim();
    if (f.length < 3 || _laeuft) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _laeuft = true;
      _fehler = null;
      _antwort = null;
    });
    try {
      final a = await _service.fragen(f);
      if (mounted) setState(() => _antwort = a);
    } on TresorFehler catch (e) {
      if (mounted) setState(() => _fehler = e.text);
    } finally {
      if (mounted) setState(() => _laeuft = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = _antwort;
    final akten = {for (final e in widget.akten) e.id: e};
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Frag den Tresor',
      grund: tresorGrund,
      children: [
        const Text(
            'Die KI liest nur die Akten im Tresor und nennt zu jeder Aussage '
            'die Akte.',
            style: verborgenText),
        const SizedBox(height: 14),
        TextField(
          controller: _feld,
          maxLength: 400,
          minLines: 1,
          maxLines: 4,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => unawaited(_fragen()),
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: const InputDecoration(
              labelText: 'Deine Frage', border: OutlineInputBorder()),
        ),
        FilledButton.icon(
          onPressed: _laeuft ? null : () => unawaited(_fragen()),
          style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
          icon: const Icon(Icons.psychology_rounded, size: 18),
          label: const Text('Fragen'),
        ),
        const SizedBox(height: 16),
        if (_laeuft)
          const Column(children: [
            tresorLaden,
            Text('Die KI liest die Akten …', style: verborgenSub),
          ])
        else if (_fehler != null)
          Text(_fehler!, style: verborgenText)
        else if (a != null) ...[
          VerborgenSeite('Antwort aus den Akten', a.text),
          for (final q in a.quellen)
            if (akten[q.id] != null)
              VerborgenZeile(
                titel: '[${q.nr}] ${q.titel}',
                satz: akten[q.id]!.kopfzeile,
                onTap: () =>
                    verborgenGeh(context, TresorAkteScreen(akten[q.id]!)),
              ),
          if (a.quellen.isNotEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Die KI kann sich irren. Prüfe es in der Akte.',
                  style: verborgenSub),
            ),
        ] else ...[
          const Text('Zum Beispiel:', style: verborgenSub),
          for (final b in _beispiele)
            VerborgenZeile(
                titel: b, satz: '', onTap: () => unawaited(_fragen(b))),
        ],
      ],
    );
  }
}
