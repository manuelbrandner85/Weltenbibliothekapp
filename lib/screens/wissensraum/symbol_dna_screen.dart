// Weltenbibliothek 7.0, item 35 "Symbol-DNA": one sign and its family
// through time and across cultures.
//
//   Zeitlinie   relatives with a readable age, oldest first
//   Kulturen    what the family means in each culture
//   Stammbaum   which relative leads to which
//
// Data: SymbolDna (lib/services/wissensraum/symbol_dna.dart) over the
// symbol lexicon of the app. The ages are estimates read from the texts
// and are shown as such.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/symbole/symbol_modell.dart';
import '../../services/wissensraum/symbol_dna.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../vorhang/symbol_ursprung_screen.dart';
import '../vorhang/symbole/symbol_detail_screen.dart';
import 'wr_stil.dart';

class SymbolDnaScreen extends StatelessWidget {
  const SymbolDnaScreen({super.key, required this.symbol});
  final Symbolzeichen symbol;

  @override
  Widget build(BuildContext context) {
    final dna = SymbolDna.von(symbol);
    final linie = dna.zeitlinie;
    final wurzel = dna.wurzel;
    final kulturen = dna.kulturen;
    final gold = wrHell('vorhang');
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Symbol-DNA',
      children: [
        const WrKopf(
          foto: 'assets/images/tools/vorhang_symbole.webp',
          text: 'Woher ein Zeichen kommt, wie es sich verbreitet hat und was '
              'es in jeder Kultur bedeutet.',
          hoehe: 140,
        ),
        Text(symbol.name,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text('${symbol.kultur.label} · ${symbol.herkunft}', style: wrLeise),
        const SizedBox(height: 14),
        Row(children: [
          _Zahl('${dna.glieder.length}', 'Zeichen in der Familie'),
          _Zahl('${kulturen.length}',
              kulturen.length == 1 ? 'Kultur' : 'Kulturen'),
          _Zahl(wurzel?.alter?.text ?? 'unbekannt',
              'ältestes verwandtes Zeichen'),
        ]),
        const SizedBox(height: 16),
        if (dna.glieder.length == 1)
          const WrHinweis('Zu diesem Zeichen sind im Lexikon noch keine '
              'verwandten Zeichen verzeichnet.'),
        if (wurzel != null && dna.glieder.length > 1) ...[
          const Text('Das älteste verwandte Zeichen', style: wrTitel),
          const SizedBox(height: 4),
          const Text(
              'Verwandt heißt hier: ähnlich in Form oder Sinn. Das ist kein '
              'Beweis, dass ein Zeichen vom anderen abstammt.',
              style: wrLeise),
          const SizedBox(height: 8),
          _GliedKarte(glied: wurzel, gross: true),
        ],
        if (linie.length > 1) ...[
          const SizedBox(height: 12),
          const Text('Durch die Zeit', style: wrTitel),
          const SizedBox(height: 8),
          for (var i = 0; i < linie.length; i++)
            IntrinsicHeight(
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 92,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 14, right: 8),
                        child: Text(linie[i].alter!.text,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                                color: gold,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                    SizedBox(
                      width: 18,
                      child: CustomPaint(
                        painter: _Strich(
                          farbe: gold,
                          oben: i > 0,
                          unten: i < linie.length - 1,
                        ),
                      ),
                    ),
                    Expanded(child: _GliedKarte(glied: linie[i])),
                  ]),
            ),
        ],
        const SizedBox(height: 12),
        if (kulturen.length > 1 || dna.glieder.length > 1) ...[
          const Text('Was es in den Kulturen bedeutet', style: wrTitel),
          const SizedBox(height: 8),
          for (final e in kulturen.entries)
            WrKarte(
              welt: 'vorhang',
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.key.label,
                        style: TextStyle(
                            color: gold,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600)),
                    for (final g in e.value)
                      InkWell(
                        onTap: () => _detail(context, g.symbol),
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text.rich(
                              TextSpan(children: [
                                TextSpan(
                                    text: '${g.symbol.name}: ',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600)),
                                TextSpan(text: g.symbol.bedeutung),
                              ]),
                              style: wrText),
                        ),
                      ),
                  ]),
            ),
        ],
        if (dna.glieder.length > 1) ...[
          const SizedBox(height: 12),
          const Text('Stammbaum der Verwandtschaft', style: wrTitel),
          const SizedBox(height: 4),
          const Text('Welches Zeichen über welches verwandt ist',
              style: wrLeise),
          const SizedBox(height: 8),
          for (final g in dna.glieder)
            Padding(
              padding: EdgeInsets.only(left: 20.0 * g.tiefe, bottom: 6),
              child: InkWell(
                onTap: () => _detail(context, g.symbol),
                child: Row(children: [
                  Icon(
                      g.tiefe == 0
                          ? Icons.hub_rounded
                          : Icons.chevron_right_rounded,
                      size: 18,
                      color: g.tiefe == 0 ? gold : Colors.white38),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      g.ueber == null
                          ? g.symbol.name
                          : '${g.symbol.name} · ${g.symbol.kultur.label}',
                      style: TextStyle(
                          color: g.tiefe == 0 ? Colors.white : Colors.white70,
                          fontSize: 15),
                    ),
                  ),
                ]),
              ),
            ),
        ],
        const SizedBox(height: 8),
        const WrHinweis('Die Altersangaben sind aus den Herkunftstexten des '
            'Lexikons gelesen und gerundet. Ähnliche Zeichen müssen nicht '
            'voneinander abstammen: Oft haben Menschen dieselbe einfache Form '
            'unabhängig voneinander erfunden.'),
        WrWeiter(
          icon: Icons.account_tree_rounded,
          text: 'Ursprung mit Bildern aus Wikidata ansehen',
          onTap: () => wrOeffne<void>(
              context, SymbolUrsprungScreen(symbol: symbol.name)),
        ),
      ],
    );
  }

  static void _detail(BuildContext context, Symbolzeichen s) =>
      wrOeffne<void>(context, SymbolDetailScreen(symbol: s));
}

class _Zahl extends StatelessWidget {
  const _Zahl(this.wert, this.text);
  final String wert;
  final String text;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(wert,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600)),
          Text(text, style: wrLeise),
        ]),
      );
}

class _GliedKarte extends StatelessWidget {
  const _GliedKarte({required this.glied, this.gross = false});
  final DnaGlied glied;
  final bool gross;

  @override
  Widget build(BuildContext context) {
    final s = glied.symbol;
    return WrKarte(
      welt: 'vorhang',
      onTap: () => SymbolDnaScreen._detail(context, s),
      padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(s.name,
            style: TextStyle(
                color: Colors.white,
                fontSize: gross ? 17 : 15.5,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text('${s.kultur.label} · ${s.herkunft}',
            maxLines: 2, overflow: TextOverflow.ellipsis, style: wrLeise),
        if (gross) ...[
          const SizedBox(height: 6),
          Text(s.bedeutung, style: wrText),
        ],
      ]),
    );
  }
}

/// A brass rod through the line of ancestors with an enamel stud for each.
class _Strich extends CustomPainter {
  _Strich({required this.farbe, required this.oben, required this.unten})
      : super(repaint: WBCraftParts.ready);
  final Color farbe;
  final bool oben;
  final bool unten;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    const punkt = 21.0;
    final stab = Path();
    if (oben) {
      stab
        ..moveTo(x, 0)
        ..lineTo(x, punkt);
    }
    if (unten) {
      stab
        ..moveTo(x, punkt)
        ..lineTo(x, size.height);
    }
    craftRod(canvas, stab, 3, step: 12);
    craftPlate(
        canvas,
        Path()..addOval(Rect.fromCircle(center: Offset(x, punkt), radius: 6)),
        'plate_round',
        farbe);
  }

  @override
  bool shouldRepaint(_Strich old) =>
      old.farbe != farbe || old.oben != oben || old.unten != unten;
}
