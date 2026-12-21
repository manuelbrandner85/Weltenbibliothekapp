// The locked door: everybody may stand in front of the Tresor and ask for
// access. The root admin answers in the admin area.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../data/tresor/tresor_look.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_gold_rahmen.dart';
import 'tresor_raum.dart';

class TresorVerschlossen extends StatefulWidget {
  const TresorVerschlossen({super.key, required this.anfrage, this.service});

  /// Where the request stands: '' (may ask), 'offen' or 'nein'.
  final String anfrage;
  final TresorService? service;

  @override
  State<TresorVerschlossen> createState() => _TresorVerschlossenState();
}

class _TresorVerschlossenState extends State<TresorVerschlossen> {
  TresorService get _service => widget.service ?? TresorService.instance;
  late String _stand = widget.anfrage;
  bool _laeuft = false;

  Future<void> _fragen() async {
    final text = await showDialog<String>(
        context: context, builder: (_) => const _AnfrageFenster());
    if (text == null || !mounted) return;
    setState(() => _laeuft = true);
    try {
      final s = await _service.anfragen(text);
      if (mounted) setState(() => _stand = s);
    } on TresorFehler catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.text)));
      }
    } finally {
      if (mounted) setState(() => _laeuft = false);
    }
  }

  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        ExcludeSemantics(
          child: TresorFlaechenBild(tresorBild('tuer'),
              alignment: const Alignment(0, -0.1)),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x00000000), Color(0x00000000), Color(0xF2060504)],
              stops: [0, 0.45, 0.8],
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
                20, 260, 20, 24 + MediaQuery.paddingOf(context).bottom),
            child: WBGoldRahmen(
              radius: 18,
              breite: 2,
              child: ColoredBox(
                color: const Color(0xE6100C08),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Der Tresor ist verschlossen',
                          style: verborgenName.copyWith(
                              fontSize: 21, color: const Color(0xFFF6DE96))),
                      const SizedBox(height: 8),
                      const Text(
                          'Hinter dieser Tür liegen freigegebene Geheimakten, '
                          'Gerichtsunterlagen, Aufnahmen und Leaks, jede mit '
                          'Original und Gegenbelegen. Hinein kommt nur, wen '
                          'der Hauptadmin freischaltet.',
                          style: verborgenText),
                      const SizedBox(height: 16),
                      ..._knopf(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ]);

  List<Widget> _knopf() => switch (_stand) {
        'offen' => [
            Semantics(
              liveRegion: true,
              child: const TresorGoldKnopf(
                  Icons.hourglass_top, 'Zugang angefragt',
                  onTap: null),
            ),
            const SizedBox(height: 8),
            const Text(
                'Deine Anfrage ist angekommen. Du bekommst einen Hinweis, '
                'sobald entschieden ist.',
                style: verborgenSub),
          ],
        'nein' => [
            const Text(
                'Deine Anfrage wurde diesmal nicht angenommen. Zwei Wochen '
                'nach der Antwort kannst du noch einmal fragen.',
                style: verborgenSub),
          ],
        _ => [
            TresorGoldKnopf(Icons.lock_open_rounded,
                _laeuft ? 'Wird gesendet …' : 'Zugang anfragen',
                onTap: _laeuft ? null : () => unawaited(_fragen())),
          ],
      };
}

class _AnfrageFenster extends StatefulWidget {
  const _AnfrageFenster();

  @override
  State<_AnfrageFenster> createState() => _AnfrageFensterState();
}

class _AnfrageFensterState extends State<_AnfrageFenster> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        backgroundColor: const Color(0xFF15120E),
        title: const Text('Zugang anfragen'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Der Hauptadmin sieht deinen Namen und deine Nachricht.',
                style: verborgenSub),
            const SizedBox(height: 12),
            TextField(
              controller: _text,
              maxLength: 300,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                  labelText: 'Warum möchtest du hinein? (freiwillig)'),
            ),
          ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Abbrechen')),
          FilledButton(
              onPressed: () => Navigator.pop(context, _text.text),
              child: const Text('Anfrage senden')),
        ],
      );
}
