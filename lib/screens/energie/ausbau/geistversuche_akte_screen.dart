// One file: story, events, papers, both versions, open questions, exercises.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/geistversuche_modell.dart';
import '../../../data/ursprung/originalakten.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart' show AktenBildKarte;
import '../verborgene_lehren/lehr_bausteine.dart';
import 'geistversuche_screen.dart' show GvUebungZeile, oeffneGvUebung;
import 'heilmethoden_fall_screen.dart' show HeilDokumentKarte, HeilVersionen;

class GeistAkteScreen extends StatelessWidget {
  const GeistAkteScreen({super.key, required this.versuch});

  final GeistVersuch versuch;

  @override
  Widget build(BuildContext context) {
    final v = versuch;
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.ursprung,
        title: v.titel.split(':').first,
        children: [
          Text(v.wann, style: const TextStyle(color: lehrGold, fontSize: 14)),
          const SizedBox(height: 4),
          Text(v.titel,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(v.wer, style: lehrSoft),
          const SizedBox(height: 10),
          Text(v.kurz, style: lehrText),
          const SizedBox(height: 14),
          AktenBildKarte(WBWorld.ursprung, v.bild),
          const WissenTitel('Was geschah'),
          for (final t in v.erzaehlung)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(t, style: lehrText),
            ),
          const WissenTitel('Der Ablauf'),
          for (final s in v.stationen)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.wann,
                      style: const TextStyle(color: lehrGold, fontSize: 15)),
                  Text(s.text, style: lehrText),
                ],
              ),
            ),
          const WissenTitel('In ihren eigenen Worten'),
          for (final d in v.dokumente)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: HeilDokumentKarte(d),
            ),
          if (v.seiten) ...[
            const WissenTitel('Zehn Seiten aus dem Bericht'),
            for (final b in gatewaySeiten)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: AktenBildKarte(WBWorld.ursprung, b),
              ),
          ],
          const WissenTitel('Zwei Versionen'),
          HeilVersionen(andere: v.andere, offiziell: v.offiziell),
          const WissenTitel('Was offen ist'),
          for (final o in v.offen)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(o, style: lehrText),
            ),
          const WissenTitel('Probier es selbst'),
          for (final u in v.uebungen)
            GvUebungZeile(u,
                onTap: () => unawaited(oeffneGvUebung(context, u))),
          const SizedBox(height: 10),
          SpiritForYou(
            meaning: v.heisst,
            today: v.tun,
            source: 'Geheime Versuche mit dem Geist: ${v.titel}',
          ),
          if (v.wege.isNotEmpty) ...[
            const WissenTitel('Hier geht es in der App weiter'),
            for (final w in v.wege) LehrWeg(w.text, w.ziel),
          ],
          const WissenTitel('Quellen'),
          for (final q in v.quellen) QuelleLink(q.name, q.url),
        ],
      ),
    );
  }
}
