// Symbol-Lexikon: rows, tiles and filters shared by its pages.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/symbole/symbol_lexikon.dart';
import '../../../services/symbole_service.dart';
import 'symbol_bild.dart';
import 'symbol_detail_screen.dart';
import 'symbol_live_screen.dart';

const symbolGold = Color(0xFFEBBE3A);
const symbolText = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const symbolNeben =
    TextStyle(color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4);

Future<void> symbolGeh(BuildContext context, Widget seite) =>
    Navigator.push<void>(
        context, MaterialPageRoute<void>(builder: (_) => seite));

/// Small picture, name and one or two lines.
class SymbolZeile extends StatelessWidget {
  const SymbolZeile({
    super.key,
    required this.bild,
    required this.name,
    required this.sub,
    required this.seite,
    this.danach,
  });

  SymbolZeile.symbol(Symbolzeichen s, {Key? key, VoidCallback? danach})
      : this(
          key: key,
          bild: SymbolBildFlaeche.klein(s, width: 64, height: 64),
          name: s.name,
          sub: s.bedeutung.replaceAll('\n', ' '),
          seite: () => SymbolDetailScreen(symbol: s),
          danach: danach,
        );

  SymbolZeile.treffer(SymbolTreffer t, {Key? key, VoidCallback? danach})
      : this(
          key: key,
          bild: SymbolBildFlaeche(
            width: 64,
            height: 64,
            url: t.bild?.url ?? '',
            foto: t.bild?.foto ?? false,
            icon: t.verboten ? Icons.gavel : Icons.category_outlined,
          ),
          name: t.name,
          sub: t.kurz.isEmpty ? 'Eintrag bei Wikidata' : t.kurz,
          seite: () => SymbolLiveScreen(treffer: t),
          danach: danach,
        );

  final Widget bild;
  final String name;
  final String sub;

  /// Page to open.
  final Widget Function() seite;

  /// Called once the reader is back.
  final VoidCallback? danach;

  Future<void> _oeffnen(BuildContext context) async {
    await symbolGeh(context, seite());
    danach?.call();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: () => unawaited(_oeffnen(context)),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(children: [
              bild,
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 3),
                    Text(sub,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: symbolNeben),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ]),
          ),
        ),
      );
}

/// Picture with the name below.
class SymbolKachel extends StatelessWidget {
  const SymbolKachel({
    super.key,
    required this.bild,
    required this.name,
    required this.seite,
    this.sub = '',
  });

  SymbolKachel.symbol(Symbolzeichen s, {Key? key})
      : this(
          key: key,
          bild: SymbolBildFlaeche.klein(s, width: double.infinity, height: 104),
          name: s.name,
          seite: () => SymbolDetailScreen(symbol: s),
        );

  final Widget bild;
  final String name;
  final String sub;
  final Widget Function() seite;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: () => unawaited(symbolGeh(context, seite())),
          borderRadius: BorderRadius.circular(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              bild,
              const SizedBox(height: 6),
              Text(name,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.25,
                      fontWeight: FontWeight.w500)),
              if (sub.isNotEmpty) Text(sub, style: symbolNeben),
            ],
          ),
        ),
      );
}

/// Tiles side by side, as high as their names need.
class SymbolReihe extends StatelessWidget {
  const SymbolReihe({super.key, required this.spalten, required this.kinder});
  final int spalten;
  final List<Widget> kinder;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var i = 0; i < spalten; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(
              child: i < kinder.length ? kinder[i] : const SizedBox.shrink(),
            ),
          ],
        ]),
      );
}

/// Columns for [breite]; fewer with very large letters.
int symbolSpalten(BuildContext context, double breite, {double kachel = 104}) {
  final faktor = MediaQuery.textScalerOf(context).scale(14) / 14;
  return (breite / (kachel * faktor.clamp(1.0, 2.0))).floor().clamp(2, 6);
}

/// Chips with the cultures that occur in [symbole].
class KulturFilter extends StatelessWidget {
  const KulturFilter({
    super.key,
    required this.symbole,
    required this.wahl,
    required this.onWahl,
  });

  final List<Symbolzeichen> symbole;
  final SymbolKultur? wahl;
  final ValueChanged<SymbolKultur?> onWahl;

  @override
  Widget build(BuildContext context) {
    final da = {for (final s in symbole) s.kultur};
    if (da.length < 2) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        _chip(null, 'Alle Kulturen'),
        for (final k in SymbolKultur.values)
          if (da.contains(k)) _chip(k, k.label),
      ]),
    );
  }

  Widget _chip(SymbolKultur? k, String label) {
    final aktiv = wahl == k;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: aktiv,
        showCheckmark: false,
        onSelected: (_) => onWahl(k),
        backgroundColor: const Color(0xFF0F0809),
        selectedColor: symbolGold.withValues(alpha: 0.25),
        labelStyle:
            TextStyle(color: aktiv ? symbolGold : Colors.white70, fontSize: 14),
        side: BorderSide(
            color: symbolGold.withValues(alpha: aktiv ? 0.6 : 0.15)),
      ),
    );
  }
}

/// Bookmark in the app bar; knows by itself whether [id] is saved.
class SymbolMerkKnopf extends StatefulWidget {
  const SymbolMerkKnopf({super.key, required this.id, this.name = ''});
  final String id;

  /// Only for live hits, so the list can show them offline.
  final String name;

  @override
  State<SymbolMerkKnopf> createState() => _SymbolMerkKnopfState();
}

class _SymbolMerkKnopfState extends State<SymbolMerkKnopf> {
  bool _an = false;

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    final an = await SymbolMerkliste.istGemerkt(widget.id);
    if (mounted) setState(() => _an = an);
  }

  Future<void> _umschalten() async {
    try {
      final an = await SymbolMerkliste.umschalten(widget.id, name: widget.name);
      if (mounted) setState(() => _an = an);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Das Merken hat nicht geklappt. Bitte versuch es '
              'noch einmal.')));
    }
  }

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: _an ? 'Nicht mehr merken' : 'Merken',
        icon: Icon(_an ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            color: _an ? symbolGold : null),
        onPressed: () => unawaited(_umschalten()),
      );
}
