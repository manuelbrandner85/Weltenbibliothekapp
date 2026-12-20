// Secret teachings in the original: a few famous lines, each explained in
// plain German, and the scan of the old book behind every line.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/verborgene_lehren/bilder.dart';
import '../../../data/verborgene_lehren/geheimlehren.dart';
import '../../../data/verborgene_lehren/modell.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../shared/akten/akten_screen.dart' show AktenBildKarte;
import '../../shared/erklaert/erklaert_screen.dart' show BildZeile;
import '../../shared/original/original_leser_screen.dart';
import 'lehr_bausteine.dart';

class GeheimlehrenScreen extends StatelessWidget {
  const GeheimlehrenScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.energie,
        title: 'Geheimlehren im Original',
        children: [
          const Text(
            'Mystiker, Sufis und die Schriften des Hermes. Jede Zeile steht '
            'so da, wie sie gedruckt wurde. Darunter steht in einfachen '
            'Worten, was gemeint ist. Die alte Buchseite öffnest du mit '
            'einem Tipp.',
            style: lehrText,
          ),
          const SizedBox(height: 8),
          for (final s in geheimschriften)
            BildZeile(
              oben: s.wer,
              titel: s.titel,
              unter: s.kurz,
              bild: s.bild.datei,
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                    builder: (_) => GeheimschriftScreen(schrift: s)),
              ),
            ),
          const WissenTitel('Nur der alte Druck'),
          BildZeile(
            titel: 'Tabula Smaragdina',
            unter: 'Druck von 1541 mit Erklärung',
            bild: bildBuchTabula.datei,
            onTap: () => oeffneOriginal(
              context,
              WBWorld.energie,
              tabulaDruck.werk(
                  satz: 'Quod est inferius, est sicut quod est superius',
                  erklaerungen: tabulaErklaerungen),
            ),
          ),
          BildZeile(
            titel: 'Cherubinischer Wandersmann',
            unter: 'Angelus Silesius, Ausgabe von 1737',
            onTap: () =>
                oeffneOriginal(context, WBWorld.energie, silesiusDruck.werk()),
          ),
          const WissenTitel('In der App schon erklärt'),
          const LehrWeg(
              'Tabula Smaragdina Satz für Satz', 'lehre:tabula_smaragdina'),
          const LehrWeg('Angelus Silesius', 'lehre:angelus_silesius'),
          const LehrWeg('Die Gesetze des Hermes', 'seite:hermetik'),
          const LehrWeg('Alte Texte der Völker', 'seite:alte_texte'),
        ],
      );
}

class GeheimschriftScreen extends StatelessWidget {
  const GeheimschriftScreen({super.key, required this.schrift});

  final Geheimschrift schrift;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.energie,
        title: schrift.titel,
        children: [
          Text(schrift.wer,
              style: const TextStyle(color: lehrGold, fontSize: 14)),
          const SizedBox(height: 8),
          Text(schrift.hintergrund, style: lehrText),
          const SizedBox(height: 14),
          AktenBildKarte(WBWorld.energie, schrift.bild),
          const WissenTitel('Zeile für Zeile'),
          for (final z in schrift.zeilen) _Zeile(schrift: schrift, zeile: z),
          const WissenTitel('Quellen'),
          for (final q in schrift.quellen) QuelleLink(q.name, q.url),
        ],
      );
}

class _Zeile extends StatelessWidget {
  const _Zeile({required this.schrift, required this.zeile});

  final Geheimschrift schrift;
  final LehrZeile zeile;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: WBPanel(
          world: WBWorld.energie,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('„${zeile.original}“', style: lehrOriginal),
              const SizedBox(height: 10),
              Text(zeile.einfach, style: lehrText),
              OriginalKnopf(
                Fund(schrift.fund.id, zeile.seite, schrift.fund.titel,
                        herkunft: schrift.fund.herkunft)
                    .werk(
                        satz: zeile.original,
                        erklaerungen: schrift.erklaerungen),
              ),
            ],
          ),
        ),
      );
}
