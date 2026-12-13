// Original cards of 1910 beside our own, and the meaning for love and work.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/tarot_minor_arcana.dart';
import '../../data/tarot_original.dart';
import '../../screens/shared/akten/akten_screen.dart';
import '../../services/tarot_stil.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../wb/wb_panel.dart';

const _gold = Color(0xFFBB85FF);

/// Switches all tarot pictures of the app.
class TarotStilSchalter extends StatefulWidget {
  const TarotStilSchalter({super.key});

  @override
  State<TarotStilSchalter> createState() => _TarotStilSchalterState();
}

class _TarotStilSchalterState extends State<TarotStilSchalter> {
  @override
  void initState() {
    super.initState();
    ladeTarotStil();
  }

  Widget _wahl(String text, bool wert, bool original) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: ChoiceChip(
          label: Text(text),
          selected: wert == original,
          onSelected: (_) => setzeTarotStil(wert),
        ),
      );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: tarotOriginal,
        builder: (_, original, __) => Wrap(
          alignment: WrapAlignment.center,
          children: [
            _wahl('Unsere Karten', false, original),
            _wahl('Original von 1910', true, original),
          ],
        ),
      );
}

/// What the card shows and what it says for love, work and as advice.
class TarotDeutungKarte extends StatelessWidget {
  const TarotDeutungKarte(
    this.card, {
    super.key,
    this.umgekehrt = false,
    this.mitBild = false,
  });

  final TarotCard card;
  final bool umgekehrt;

  /// Adds the original card with its source.
  final bool mitBild;

  @override
  Widget build(BuildContext context) {
    final d = card.deutung;
    final r = umgekehrt ? d.umgekehrt : d.aufrecht;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (mitBild) ...[
          AktenBildKarte(WBWorld.energie, card.original),
          const SizedBox(height: 12),
        ],
        WBPanel(
          world: WBWorld.energie,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Zeile('Das siehst du auf der Originalkarte', d.bild),
              _Zeile('Liebe', r.liebe),
              _Zeile('Arbeit', r.arbeit),
              _Zeile('Rat', r.rat, letzte: true),
            ],
          ),
        ),
      ],
    );
  }
}

class _Zeile extends StatelessWidget {
  const _Zeile(this.titel, this.text, {this.letzte = false});

  final String titel;
  final String text;
  final bool letzte;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: letzte ? 0 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titel,
                style: const TextStyle(
                    color: _gold, fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(text,
                style: const TextStyle(
                    color: Colors.white, fontSize: 15, height: 1.5)),
          ],
        ),
      );
}
