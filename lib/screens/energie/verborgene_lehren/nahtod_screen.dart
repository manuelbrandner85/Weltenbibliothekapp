// Archive of near-death reports from Plato to hospital studies, filtered by
// shared features, with the explanations of both sides. Quiet in tone.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/unseen.dart';
import '../../../data/verborgene_lehren/nahtod.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../shared/akten/akten_screen.dart' show AktenBildKarte;
import '../../shared/erklaert/erklaert_screen.dart' show BildZeile;
import 'lehr_bausteine.dart';

/// The app's own help text, kept in one place.
final UnseenEntry nahtodHilfe =
    unseenCalm.firstWhere((e) => e.title == 'Mit jemandem reden');

class NahtodArchivScreen extends StatefulWidget {
  const NahtodArchivScreen({super.key});

  @override
  State<NahtodArchivScreen> createState() => _NahtodArchivScreenState();
}

class _NahtodArchivScreenState extends State<NahtodArchivScreen> {
  final _wahl = <String>{};

  @override
  Widget build(BuildContext context) {
    final accent = context.wb.palette(WBWorld.energie).primary;
    final treffer = nahtodMit(_wahl);
    return WBSubPage(
      world: WBWorld.energie,
      title: 'Nahtod-Archiv',
      children: [
        const Text(
          'Menschen waren dem Tod nahe und kamen zurück. Seit über 2000 '
          'Jahren erzählen sie davon. Hier stehen alte Erzählungen, '
          'Augenzeugen und Studien nebeneinander.',
          style: lehrText,
        ),
        const WissenTitel('Wonach suchst du?'),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final m in nahtodMerkmale.entries)
              FilterChip(
                materialTapTargetSize: MaterialTapTargetSize.padded,
                showCheckmark: false,
                label: Text(m.value),
                labelStyle: TextStyle(
                    fontSize: 14,
                    color: _wahl.contains(m.key)
                        ? const Color(0xFF16121C)
                        : Colors.white),
                selected: _wahl.contains(m.key),
                selectedColor: accent,
                backgroundColor: const Color(0xFF15161A),
                side: const BorderSide(color: Colors.white24),
                onSelected: (an) =>
                    setState(() => an ? _wahl.add(m.key) : _wahl.remove(m.key)),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          _wahl.isEmpty
              ? '${nahtodBerichte.length} Berichte'
              : '${treffer.length} von ${nahtodBerichte.length} Berichten '
                  'nennen das',
          style: lehrSoft,
        ),
        for (final b in treffer)
          BildZeile(
            oben: '${b.wann}, ${b.art}',
            titel: b.titel,
            unter: _wahl.isEmpty
                ? [for (final k in b.merkmale.keys) nahtodMerkmale[k]!]
                    .take(3)
                    .join(', ')
                : b.merkmale[_wahl.last]!,
            bild: b.bild?.datei,
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                  builder: (_) => NahtodBerichtScreen(bericht: b)),
            ),
          ),
        if (treffer.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('Kein Bericht nennt alles zusammen.', style: lehrText),
          ),
        for (final seite in const [nahtodSeiteGehirn, nahtodSeiteMehr]) ...[
          WissenTitel(seite),
          for (final e in nahtodErklaerungen)
            if (e.seite == seite) _Erklaerung(e),
        ],
        const Text(
          'Entschieden ist diese Frage nicht. Beide Seiten arbeiten weiter '
          'daran.',
          style: lehrText,
        ),
        const WissenTitel('In der App weiterlesen'),
        const LehrWeg('Nahtoderfahrungen einfach erklärt', 'artikel:ene_044'),
        const SizedBox(height: 18),
        const NahtodHilfe(),
      ],
    );
  }
}

class _Erklaerung extends StatelessWidget {
  const _Erklaerung(this.e);
  final NahtodErklaerung e;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: WBPanel(
          world: WBWorld.energie,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(e.titel,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(e.text, style: lehrText),
              const SizedBox(height: 8),
              const Text('Was dagegen spricht',
                  style: TextStyle(color: lehrGold, fontSize: 14)),
              const SizedBox(height: 2),
              Text(e.gegen, style: lehrText),
              QuelleLink(e.quelle.name, e.quelle.url),
            ],
          ),
        ),
      );
}

/// Quiet hint at the end, with the numbers the app already uses.
class NahtodHilfe extends StatelessWidget {
  const NahtodHilfe({super.key});

  @override
  Widget build(BuildContext context) => WBPanel(
        world: WBWorld.energie,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Wenn dich das Thema gerade selbst betrifft',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text('${nahtodHilfe.told} ${nahtodHilfe.known}', style: lehrText),
            for (final q in nahtodHilfe.quellen) QuelleLink(q.name, q.url),
          ],
        ),
      );
}

class NahtodBerichtScreen extends StatelessWidget {
  const NahtodBerichtScreen({super.key, required this.bericht});

  final NahtodBericht bericht;

  @override
  Widget build(BuildContext context) {
    final b = bericht;
    final bild = b.bild;
    final fund = b.fund;
    return WBSubPage(
      world: WBWorld.energie,
      title: b.titel,
      children: [
        Text('${b.wann}, ${b.art}',
            style: const TextStyle(color: lehrGold, fontSize: 14)),
        const SizedBox(height: 8),
        Text(b.text, style: lehrText),
        if (b.zitat.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text('„${b.zitat}“', style: lehrOriginal),
        ],
        if (fund != null) OriginalKnopf.fund(fund, satz: b.zitat),
        if (b.weiter.isNotEmpty) LehrWeg('Das ganze Buch in der App', b.weiter),
        const SizedBox(height: 14),
        if (bild != null) AktenBildKarte(WBWorld.energie, bild),
        const WissenTitel('Was darin vorkommt'),
        for (final m in b.merkmale.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(nahtodMerkmale[m.key]!,
                    style: const TextStyle(color: lehrGold, fontSize: 14)),
                const SizedBox(height: 2),
                Text(m.value, style: lehrText),
              ],
            ),
          ),
        const SizedBox(height: 6),
        LehrKasten(titel: 'Zur Vorsicht', text: b.zurVorsicht),
        const WissenTitel('Quellen'),
        for (final q in b.quellen) QuelleLink(q.name, q.url),
      ],
    );
  }
}
