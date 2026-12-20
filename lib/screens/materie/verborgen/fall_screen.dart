// One case of the hidden knowledge: both sides, originals to leaf through,
// recordings, timeline and sources.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/verborgen/darknet_akten.dart';
import '../../../data/verborgen/verborgen_modell.dart';
import '../../../widgets/merk_knopf.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/original_ton.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart' show AktenBildKarte;
import '../../shared/original/original_leser_screen.dart';

/// A list of cases with one sentence above and links below.
class VerborgenListeScreen extends StatelessWidget {
  const VerborgenListeScreen({
    super.key,
    required this.titel,
    required this.einleitung,
    required this.faelle,
    this.mehr = const [],
  });

  final String titel;
  final String einleitung;
  final List<VerborgenFall> faelle;
  final List<VerborgenZiel> mehr;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.materie,
        title: titel,
        children: [
          Text(einleitung, style: verborgenText),
          const SizedBox(height: 8),
          for (final f in faelle)
            VerborgenZeile(
              titel: f.titel,
              satz: '${f.zeit}. ${f.kurz}',
              onTap: () => verborgenGeh(context, VerborgenFallScreen(fall: f)),
            ),
          if (mehr.isNotEmpty) ...[
            const WissenTitel('Noch mehr'),
            for (final z in mehr) VerborgenZielZeile(z),
          ],
        ],
      );
}

class VerborgenFallScreen extends StatelessWidget {
  const VerborgenFallScreen({super.key, required this.fall});
  final VerborgenFall fall;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.materie,
        title: fall.titel,
        children: [
          Text(fall.zeit, style: verborgenSub),
          const SizedBox(height: 4),
          Text(fall.kurz, style: verborgenText),
          MerkKnopf(quelle: 'verborgen', id: fall.id),
          const SizedBox(height: 4),
          for (final b in fall.bilder.take(1))
            AktenBildKarte(WBWorld.materie, b),
          // With a recording the ear comes first.
          for (final t in fall.toene)
            OriginalTon(
              titel: t.titel,
              ton: t.ton,
              herkunft: t.herkunft,
              url: t.url,
              lizenz: t.lizenz,
              text: t.text,
            ),
          if (fall.toene.isNotEmpty) const SizedBox(height: 8),
          if (fall.erzaehlt.isNotEmpty)
            VerborgenSeite(fall.erzaehltTitel, fall.erzaehlt),
          if (fall.belegt.isNotEmpty)
            VerborgenSeite(fall.belegtTitel, fall.belegt),
          if (fall.id == 'cicada') const CicadaRaetsel(),
          for (final a in fall.abschnitte) ...[
            WissenTitel(a.titel),
            Text(a.text, style: verborgenText),
            const SizedBox(height: 10),
            for (final b in a.bilder) AktenBildKarte(WBWorld.materie, b),
            for (final q in a.quellen) QuelleLink(q.name, q.url),
          ],
          if (fall.originale.isNotEmpty) ...[
            const WissenTitel('Die Originale'),
            for (final o in fall.originale)
              VerborgenZeile(
                titel: o.titel,
                satz: o.satz,
                onTap: () => oeffneOriginal(context, WBWorld.materie, o),
              ),
            const SizedBox(height: 18),
          ],
          for (final b in fall.bilder.skip(1))
            AktenBildKarte(WBWorld.materie, b),
          if (fall.stationen.isNotEmpty) ...[
            const WissenTitel('Der Reihe nach'),
            for (final s in fall.stationen)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.wann,
                          style: verborgenName.copyWith(color: verborgenGold)),
                      Text(s.text, style: verborgenText),
                    ]),
              ),
          ],
          const WissenTitel('Selbst nachlesen'),
          for (final q in fall.quellen) QuelleLink(q.name, q.url),
        ],
      );
}

/// The first step of 2012 to solve with one finger: every sign was moved a
/// few places on.
class CicadaRaetsel extends StatefulWidget {
  const CicadaRaetsel({super.key});

  @override
  State<CicadaRaetsel> createState() => _CicadaRaetselState();
}

class _CicadaRaetselState extends State<CicadaRaetsel> {
  int _um = 0;

  @override
  Widget build(BuildContext context) {
    final geloest = _um == cicadaSchluessel;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const WissenTitel('Löse den ersten Schritt'),
      const Text(
          'Am Ende des ersten Bildes stand diese Zeile mit dem Namen des '
          'Kaisers Tiberius Claudius Caesar. Jedes Zeichen wurde um dieselbe '
          'Zahl von Stellen verschoben. Schieb es zurück.',
          style: verborgenText),
      const SizedBox(height: 12),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF101114),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: geloest ? verborgenGold : const Color(0x33FFFFFF)),
        ),
        child: Text(zurueckschieben(cicadaGeheim, _um),
            style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                height: 1.4,
                fontFamily: 'monospace')),
      ),
      Slider(
        value: _um.toDouble(),
        max: 9,
        divisions: 9,
        label: '$_um',
        semanticFormatterCallback: (v) => '${v.round()} Stellen zurück',
        onChanged: (v) => setState(() => _um = v.round()),
      ),
      Text(
          geloest
              ? 'Gelöst. Claudius war der vierte Kaiser, also vier Stellen. '
                  'Die Adresse führte 2012 zum nächsten Bild.'
              : 'Um $_um Stellen zurückgeschoben',
          style: verborgenText),
      if (geloest)
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 6),
          child: FilledButton(
            onPressed: () => oeffneQuelle(context, cicadaLoesung),
            style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            child: const Text('Das Bild im Archiv öffnen'),
          ),
        ),
    ]);
  }
}
