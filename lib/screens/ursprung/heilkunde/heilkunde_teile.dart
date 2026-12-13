// Small parts shared by the pages about healing.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/heilkunde/heilkunde_modell.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../energie/jahreslauf/jahreslauf_teile.dart';

void heilGeh(BuildContext context, Widget seite) => Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => seite),
    );

/// Warning that stands out but does not shout.
class HeilWarnung extends StatelessWidget {
  const HeilWarnung(this.titel, this.text, {super.key});
  final String titel;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 18),
        child: WBPanel(
          world: WBWorld.ursprung,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning_amber_rounded, color: jlGold, size: 24),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titel,
                      style: jlText.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(text, style: jlText),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

/// Stands at the end of every page of this area.
class HeilHinweis extends StatelessWidget {
  const HeilHinweis({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.only(top: 24),
        child: Text(
          'Diese Seiten geben überliefertes Wissen und Hinweise von '
          'Fachstellen weiter. Sie ersetzen keinen ärztlichen Rat. Nimmst du '
          'Medikamente, bist du schwanger oder geht es um ein Kind, frag '
          'zuerst in der Arztpraxis oder Apotheke.',
          style: jlSub,
        ),
      );
}

/// Choice of one value, wraps on narrow screens.
class HeilAuswahl<T> extends StatelessWidget {
  const HeilAuswahl({
    super.key,
    required this.werte,
    required this.gewaehlt,
    required this.onWahl,
  });
  final Map<T, String> werte;
  final T gewaehlt;
  final ValueChanged<T> onWahl;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final e in werte.entries)
            ChoiceChip(
              label: Text(e.value),
              selected: e.key == gewaehlt,
              onSelected: (_) => onWahl(e.key),
            ),
        ],
      );
}

String heilThemen(HeilPflanze p) =>
    p.hilft.map((h) => beschwerden[h] ?? '').join(', ');
