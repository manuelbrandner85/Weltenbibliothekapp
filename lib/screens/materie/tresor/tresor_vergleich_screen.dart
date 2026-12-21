// Comparing blackened parts: the same document in each release, side by
// side, from heavily blackened to open.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_interaktiv.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'tresor_bausteine.dart';
import 'tresor_lupe.dart';
import 'tresor_raum.dart';

Color _standFarbe(String stand) {
  final s = stand.toLowerCase();
  if (s.contains('ohne') || s.contains('offen')) return tresorGruen;
  if (s.contains('teil')) return tresorGelb;
  if (s.contains('schwärz')) return tresorRot;
  return Colors.white70;
}

/// The oldest and the newest release of one paper that have a picture of
/// the page, for the slider; null when there are not two.
(TresorVersion, TresorVersion)? tresorSchieberPaar(
    List<TresorVersion> fassungen) {
  final mitBild = [
    for (final v in fassungen)
      if (v.hatBild) v,
  ];
  if (mitBild.length < 2 || mitBild.first.bild == mitBild.last.bild) {
    return null;
  }
  return (mitBild.first, mitBild.last);
}

class TresorVergleichScreen extends StatelessWidget {
  const TresorVergleichScreen(this.akte, {super.key});
  final TresorAkte akte;

  @override
  Widget build(BuildContext context) {
    final gruppen = tresorVersionGruppen(akte.versionen);
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Schwärzungen vergleichen',
      grund: tresorGrund,
      children: [
        Text(akte.titel, style: verborgenName.copyWith(fontSize: 20)),
        const SizedBox(height: 6),
        const Text(
            'Dasselbe Papier in jeder Freigabe. Öffne zwei Fassungen '
            'nacheinander: Was in der älteren schwarz ist, steht in der '
            'neueren offen.',
            style: verborgenSub),
        for (final g in gruppen.entries) ...[
          TresorTitel(g.key),
          const SizedBox(height: 6),
          if (tresorSchieberPaar(g.value) case (final alt, final neu)) ...[
            Text(
                'Zieh den Griff: links die Fassung von ${alt.datum}, rechts '
                'die von ${neu.datum}.',
                style: verborgenSub),
            const SizedBox(height: 8),
            TresorSchieber(
              vorher: alt.bild,
              nachher: neu.bild,
              vorherText: alt.datum,
              nachherText: neu.datum,
              gross: () => verborgenGeh(
                  context,
                  TresorSchieberScreen(
                      titel: g.key,
                      vorher: alt.bild,
                      nachher: neu.bild,
                      vorherText: alt.datum,
                      nachherText: neu.datum)),
            ),
            const SizedBox(height: 10),
          ],
          IntrinsicHeight(
            child:
                Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (var i = 0; i < g.value.length; i++) ...[
                if (i > 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 2),
                    child: Center(
                      child: Icon(Icons.chevron_right_rounded,
                          size: 18, color: Colors.white38),
                    ),
                  ),
                Expanded(child: _fassung(context, g.value[i])),
              ],
            ]),
          ),
        ],
      ],
    );
  }

  Widget _fassung(BuildContext context, TresorVersion v) {
    final farbe = _standFarbe(v.stand);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: farbe.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: farbe.withValues(alpha: 0.55)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(v.datum,
            style: verborgenName.copyWith(fontSize: 20, color: Colors.white)),
        const SizedBox(height: 4),
        // Stripes stand for how much of the page is black.
        _streifen(v.stand),
        const SizedBox(height: 6),
        // One word per line, shrunk to the card: long German words such
        // as "Schwärzungen" never break in the middle.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
              (v.stand.isEmpty ? 'Freigabe' : v.stand)
                  .split(RegExp(r'\s+'))
                  .join('\n'),
              style: verborgenSub.copyWith(
                  color: farbe, fontWeight: FontWeight.w600, fontSize: 13)),
        ),
        const Spacer(),
        const SizedBox(height: 8),
        Semantics(
          button: true,
          label: 'Fassung ${v.datum} öffnen',
          child: OutlinedButton(
            onPressed: () => oeffneQuelle(context, v.url),
            style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, 44),
                padding: const EdgeInsets.symmetric(horizontal: 8)),
            child: const Text('Öffnen'),
          ),
        ),
      ]),
    );
  }

  Widget _streifen(String stand) {
    final s = stand.toLowerCase();
    final schwarz = s.contains('ohne') || s.contains('offen')
        ? 0
        : s.contains('teil')
            ? 2
            : 3;
    return Column(children: [
      for (var i = 0; i < 5; i++)
        Container(
          height: 6,
          margin: const EdgeInsets.only(bottom: 3),
          decoration: BoxDecoration(
            color: i < schwarz ? Colors.black : const Color(0x55FFFFFF),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
    ]);
  }
}
