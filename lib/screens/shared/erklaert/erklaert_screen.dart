// Pages that explain something in small steps: an area with its subjects and
// one subject with pictures, sources, something to try and ways onward.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/akten/akten_modell.dart';
import '../../../data/erklaert/erklaert_modell.dart';
import '../../../widgets/merk_knopf.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/pages_bild.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../akten/akten_screen.dart';
import 'geld_rechner.dart';
import 'magnetpol_verlauf.dart';
import 'pendel_versuch.dart';
import 'verweis_zeile.dart';
import 'zeit_rechner.dart';

const erklaertGold = Color(0xFFEBBE3A);
const erklaertText = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const erklaertSub =
    TextStyle(color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4);

class ErklaertBereichScreen extends StatefulWidget {
  const ErklaertBereichScreen(
      {super.key, required this.world, required this.bereich});
  final WBWorld world;
  final ErklaertBereich bereich;

  @override
  State<ErklaertBereichScreen> createState() => _ErklaertBereichScreenState();
}

class _ErklaertBereichScreenState extends State<ErklaertBereichScreen> {
  String _gruppe = '';

  @override
  Widget build(BuildContext context) {
    final b = widget.bereich;
    final gruppen = b.gruppen;
    return WBSubPage(
      world: widget.world,
      title: b.titel,
      children: [
        Text(b.einleitung, style: erklaertText),
        if (gruppen.length > 1) ...[
          const SizedBox(height: 12),
          FilterZeile(
            namen: ['', ...gruppen],
            gewaehlt: _gruppe,
            onWahl: (g) => setState(() => _gruppe = g),
          ),
        ],
        const SizedBox(height: 10),
        for (final t in b.themen)
          if (_gruppe.isEmpty || t.gruppe == _gruppe)
            BildZeile(
              titel: t.titel,
              unter: t.kurz,
              bild: t.titelbild?.datei,
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                    builder: (_) => ErklaertThemaScreen(
                        world: widget.world, bereich: b, thema: t)),
              ),
            ),
        VerweisListe(b.verweise, titel: 'Passt dazu'),
        if (b.hinweis.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(b.hinweis, style: erklaertSub),
        ],
      ],
    );
  }
}

/// Choice of one group; the empty name stands for all of them.
class FilterZeile extends StatelessWidget {
  const FilterZeile({
    super.key,
    required this.namen,
    required this.gewaehlt,
    required this.onWahl,
  });

  final List<String> namen;
  final String gewaehlt;
  final ValueChanged<String> onWahl;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        children: [
          for (final n in namen)
            ChoiceChip(
              label: Text(n.isEmpty ? 'Alle' : n),
              selected: n == gewaehlt,
              onSelected: (_) => onWahl(n),
              showCheckmark: false,
              selectedColor: erklaertGold,
              backgroundColor: const Color(0xFF1B1C21),
              side: const BorderSide(color: Color(0x33FFFFFF)),
              labelStyle: TextStyle(
                  color: n == gewaehlt ? Colors.black : Colors.white,
                  fontSize: 14),
            ),
        ],
      );
}

/// Line of a list with a small original picture.
class BildZeile extends StatelessWidget {
  const BildZeile({
    super.key,
    required this.titel,
    required this.unter,
    required this.onTap,
    this.bild,
    this.oben = '',
  });

  final String titel;
  final String unter;
  final String? bild;

  /// Small golden line above the title, for example a year.
  final String oben;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0x1FFFFFFF))),
            ),
            child: Row(children: [
              if (bild != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: PagesBild(bild!, width: 64, height: 64),
                ),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (oben.isNotEmpty)
                      Text(oben,
                          style: const TextStyle(
                              color: erklaertGold, fontSize: 14)),
                    Text(titel,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 3),
                    Text(unter, style: erklaertSub),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ]),
          ),
        ),
      );
}

class ErklaertThemaScreen extends StatelessWidget {
  const ErklaertThemaScreen({
    super.key,
    required this.world,
    required this.bereich,
    required this.thema,
  });

  final WBWorld world;
  final ErklaertBereich bereich;
  final ErklaertThema thema;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: world,
        title: thema.titel,
        children: [
          Text(thema.kurz, style: erklaertSub),
          MerkKnopf(quelle: 'erklaert', id: '${bereich.id}/${thema.id}'),
          const SizedBox(height: 6),
          if (thema.titelbild != null) AktenBildKarte(world, thema.titelbild!),
          for (final a in thema.abschnitte) AbschnittBlock(world, a),
          if (thema.mitmachen != Mitmachen.nichts)
            switch (thema.mitmachen) {
              Mitmachen.zinsen => const ZinsRechner(),
              Mitmachen.kaufkraft => const KaufkraftRechner(),
              Mitmachen.pendel => const PendelVersuch(),
              Mitmachen.zeit => const ZeitRechner(),
              Mitmachen.magnetpol => const MagnetpolVerlauf(),
              Mitmachen.nichts => const SizedBox.shrink(),
            },
          if (thema.stationen.isNotEmpty) ...[
            WissenTitel(thema.stationenTitel),
            for (final s in thema.stationen) StationZeile(s),
          ],
          if (thema.frage.isNotEmpty) ...[
            const WissenTitel('Eine Frage an dich'),
            Text(thema.frage, style: erklaertText),
          ],
          VerweisListe(thema.verweise, titel: 'In der App weiterlesen'),
        ],
      );
}

class AbschnittBlock extends StatelessWidget {
  const AbschnittBlock(this.world, this.abschnitt, {super.key});
  final WBWorld world;
  final AktenAbschnitt abschnitt;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WissenTitel(abschnitt.titel),
          Text(abschnitt.text, style: erklaertText),
          if (abschnitt.bilder.isNotEmpty) const SizedBox(height: 14),
          for (final b in abschnitt.bilder) AktenBildKarte(world, b),
          for (final q in abschnitt.quellen) QuelleLink(q.name, q.url),
        ],
      );
}

class StationZeile extends StatelessWidget {
  const StationZeile(this.station, {super.key});
  final AktenStation station;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.only(left: 14),
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: Color(0x80EBBE3A), width: 2)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(station.wann,
              style: const TextStyle(
                  color: erklaertGold,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(station.text, style: erklaertText),
        ]),
      );
}
