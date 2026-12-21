// One voice: portrait, life in chapters, words with their old page, a guided
// practice, what is disputed and the sources.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/akten/akten_modell.dart';
import '../../../data/energie/mystiker_modell.dart';
import '../../../data/verborgene_lehren/geheimlehren.dart';
import '../../../data/verborgene_lehren/meister.dart';
import '../../../services/energie/mystiker_speicher.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart' show AktenBildKarte;
import '../verborgene_lehren/geheimlehren_screen.dart';
import '../verborgene_lehren/lehr_bausteine.dart';
import '../verborgene_lehren/meister_screen.dart';
import 'mystiker_screen.dart' show MystikWortKarte;
import 'reiki_sitzung_screen.dart' show GefuehrteSitzungScreen, SitzungsSchritt;

/// Opens the place in the app a [MystikWeg] points to.
Future<void> oeffneMystikWeg(BuildContext context, String ziel) async {
  final cut = ziel.indexOf(':');
  final id = ziel.substring(cut + 1);
  Widget? seite;
  switch (ziel.substring(0, cut)) {
    case 'meister':
      for (final m in meister) {
        if (m.id == id) seite = MeisterScreen(mensch: m);
      }
    case 'schrift':
      for (final s in geheimschriften) {
        if (s.id == id) seite = GeheimschriftScreen(schrift: s);
      }
    default:
      return oeffneLehrZiel(context, ziel);
  }
  final offen = seite;
  if (offen == null) return;
  await Navigator.push<void>(
      context, MaterialPageRoute<void>(builder: (_) => offen));
}

class MystikerMenschScreen extends StatelessWidget {
  const MystikerMenschScreen({super.key, required this.mensch});

  final Mystiker mensch;

  void _uebe(BuildContext context) {
    final u = mensch.uebung;
    unawaited(Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => GefuehrteSitzungScreen(
          titel: u.titel,
          vorher: u.vorher,
          schritte: [
            for (final s in u.schritte)
              SitzungsSchritt(
                  titel: s.titel, text: s.text, sekunden: s.sekunden),
          ],
          abschluss: SpiritForYou(
            meaning: u.heisst,
            today: u.heute,
            question: u.frage,
            source: '${mensch.name}: ${u.titel}',
          ),
          onFertig: (sekunden) async {
            await MystikerSpeicher.merkeUebung(mensch.id, sekunden);
          },
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final m = mensch;
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: m.name,
        children: [
          Text(m.wann, style: const TextStyle(color: lehrGold, fontSize: 14)),
          const SizedBox(height: 8),
          Text(m.kurz, style: lehrOriginal),
          const SizedBox(height: 14),
          AktenBildKarte(WBWorld.energie, m.bild),
          for (final k in m.kapitel) ...[
            WissenTitel(k.titel),
            Text(k.text, style: lehrText),
          ],
          const WissenTitel('In eigenen Worten'),
          for (final w in m.worte)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: MystikWortKarte(w),
            ),
          const WissenTitel('Selbst ausprobieren'),
          LehrKasten(
            titel: '${m.uebung.titel}, etwa ${m.uebung.minuten} Minuten',
            text: '${m.uebung.vorher}\n\n${m.uebung.herkunft}',
            unten: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: LehrKnopf('Übung starten', onTap: () => _uebe(context)),
            ),
          ),
          const WissenTitel('Stationen'),
          for (final s in m.stationen) _Station(s),
          const WissenTitel('Was man wissen sollte'),
          Text(m.strittig, style: lehrText),
          if (m.wege.isNotEmpty) ...[
            const WissenTitel('Hier geht es in der App weiter'),
            for (final w in m.wege)
              Semantics(
                button: true,
                child: InkWell(
                  onTap: () => oeffneMystikWeg(context, w.ziel),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(children: [
                      Expanded(
                        child: Text(w.text,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 15)),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          color: Colors.white38),
                    ]),
                  ),
                ),
              ),
          ],
          const WissenTitel('Quellen'),
          for (final q in m.quellen) QuelleLink(q.name, q.url),
        ],
      ),
    );
  }
}

class _Station extends StatelessWidget {
  const _Station(this.station);
  final AktenStation station;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(station.wann,
                style: const TextStyle(color: lehrGold, fontSize: 15)),
            Text(station.text, style: lehrText),
          ],
        ),
      );
}
