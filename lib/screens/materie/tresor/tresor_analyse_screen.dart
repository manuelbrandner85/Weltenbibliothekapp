// "Was steht hier wirklich?": the free AI of the worker reads the entry and
// answers in German with the core, what is blackened or open, and the
// counter-evidence.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_interaktiv.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'tresor_bausteine.dart';
import 'tresor_raum.dart';

class TresorAnalyseScreen extends StatefulWidget {
  const TresorAnalyseScreen(this.akte, {super.key, this.service, this.analyse});
  final TresorAkte akte;
  final TresorService? service;

  /// Fixed answer for preview pictures; skips the AI.
  final TresorAnalyse? analyse;

  @override
  State<TresorAnalyseScreen> createState() => _TresorAnalyseScreenState();
}

class _TresorAnalyseScreenState extends State<TresorAnalyseScreen> {
  TresorService get _service => widget.service ?? TresorService.instance;
  TresorAnalyse? _analyse;
  String? _fehler;
  bool _laeuft = false;

  @override
  void initState() {
    super.initState();
    _analyse = widget.analyse;
    if (_analyse == null) unawaited(_fragen());
  }

  Future<void> _fragen({bool neu = false}) async {
    setState(() {
      _laeuft = true;
      _fehler = null;
    });
    try {
      final a = await _service.analysieren(widget.akte, neu: neu);
      if (mounted) setState(() => _analyse = a);
    } on TresorFehler catch (e) {
      if (mounted) setState(() => _fehler = e.text);
    } finally {
      if (mounted) setState(() => _laeuft = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.akte;
    final a = _analyse;
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Was steht hier wirklich?',
      grund: tresorGrund,
      children: [
        Text(e.titel, style: verborgenName.copyWith(fontSize: 20)),
        const SizedBox(height: 4),
        Text(e.kopfzeile, style: verborgenSub),
        const SizedBox(height: 16),
        if (_laeuft)
          const Column(children: [
            tresorLaden,
            Text('Die KI liest die Akte …', style: verborgenSub),
          ])
        else if (_fehler != null) ...[
          Text(_fehler!, style: verborgenText),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => unawaited(_fragen(neu: true)),
            style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            child: const Text('Noch einmal versuchen'),
          ),
        ] else if (a != null) ...[
          if (a.kern.isNotEmpty) VerborgenSeite('Kernaussagen', a.kern),
          if (a.offen.isNotEmpty)
            VerborgenSeite('Geschwärzt oder offen', a.offen),
          if (a.gegen.isNotEmpty)
            VerborgenSeite('Die offizielle Version', a.gegen),
          const Text(
              'Von einer KI aus den Angaben dieser Akte erstellt. Sie kann '
              'sich irren: Prüfe es im Original.',
              style: verborgenSub),
          const SizedBox(height: 14),
          Wrap(spacing: 10, runSpacing: 8, children: [
            FilledButton.icon(
              onPressed: () => oeffneQuelle(context, e.url),
              style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: const Text('Original öffnen'),
            ),
            OutlinedButton.icon(
              onPressed: widget.analyse != null
                  ? null
                  : () => unawaited(_fragen(neu: true)),
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Neu fragen'),
            ),
          ]),
        ],
      ],
    );
  }
}
