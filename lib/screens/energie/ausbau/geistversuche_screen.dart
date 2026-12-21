// "Geheime Versuche mit dem Geist": two tests of one's own, thirteen files
// and one line through time.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/geistversuche.dart';
import '../../../services/energie/geistversuche_speicher.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/erklaert/erklaert_screen.dart' show BildZeile;
import '../../ursprung/tools/gateway_room_screen.dart';
import '../../ursprung/tools/rv_trainer_screen.dart';
import '../verborgene_lehren/lehr_bausteine.dart';
import 'geistversuche_akte_screen.dart';
import 'geistversuche_gedanken_screen.dart';
import 'geistversuche_zufall_screen.dart';
import 'reiki_sitzung_screen.dart' show UebungsBild;

/// Opens an exercise: two rooms of the world Ursprung and two own tests.
Future<void> oeffneGvUebung(BuildContext context, GvUebung u) =>
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => switch (u) {
          GvUebung.fernwahrnehmung =>
            const RvTrainerScreen(world: WBWorld.energie),
          GvUebung.gateway => const GatewayRoomScreen(),
          GvUebung.gedanken => const GedankenScreen(),
          GvUebung.zufall => const ZufallScreen(),
        },
      ),
    );

class GeistversucheScreen extends StatefulWidget {
  const GeistversucheScreen({super.key});

  @override
  State<GeistversucheScreen> createState() => _GeistversucheScreenState();
}

class _GeistversucheScreenState extends State<GeistversucheScreen> {
  List<ZufallsLauf> _laeufe = const [];
  List<GedankenRunde> _runden = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final laeufe = await GeistSpeicher.laeufe();
    final runden = await GeistSpeicher.runden();
    if (!mounted) return;
    setState(() {
      _laeufe = laeufe;
      _runden = runden;
    });
  }

  Future<void> _uebe(GvUebung u) async {
    await oeffneGvUebung(context, u);
    if (mounted) await _lade();
  }

  Future<void> _akte(GeistVersuch v) async {
    await Navigator.push<void>(context,
        MaterialPageRoute<void>(builder: (_) => GeistAkteScreen(versuch: v)));
    if (mounted) await _lade();
  }

  String _stand(GvUebung u) {
    switch (u) {
      case GvUebung.zufall:
        if (_laeufe.isEmpty) return '';
        final b = ZufallsBilanz.aus(_laeufe);
        return 'Bisher ${gvKomma(b.prozent)} Prozent in deine Richtung';
      case GvUebung.gedanken:
        if (_runden.isEmpty) return '';
        final b = gedankenBilanz(_runden);
        return 'Bisher ${b.treffer} von ${b.anzahl} getroffen';
      case GvUebung.fernwahrnehmung:
      case GvUebung.gateway:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.energie,
          title: 'Geheime Versuche mit dem Geist',
          children: [
            const UebungsBild('energie/geistversuche/kopf.webp',
                label: 'Ein leerer Sessel mit Kopfhörern in einem Raum mit '
                    'rotem Licht'),
            const SizedBox(height: 14),
            const Text(
              'Geheimdienste bezahlten Menschen dafür, dass sie in Gedanken '
              'reisten. Labore prüften, ob ein Wunsch den Zufall lenkt. Hier '
              'liest du die Akten im Original, hörst beide Seiten und '
              'probierst es selbst aus.',
              style: lehrText,
            ),
            const WissenTitel('Probier es selbst'),
            for (final u in GvUebung.values)
              GvUebungZeile(u,
                  stand: _stand(u), onTap: () => unawaited(_uebe(u))),
            for (final t in GvTeil.values) ...[
              WissenTitel(t.titel),
              for (final v in t.versuche)
                BildZeile(
                  oben: v.wann,
                  titel: v.titel,
                  unter: v.kurz,
                  bild: v.bild.datei,
                  onTap: () => unawaited(_akte(v)),
                ),
            ],
            const WissenTitel('Alles auf einer Zeitlinie'),
            for (final e in geistZeitlinie())
              _Ereignis(e, onTap: () => unawaited(_akte(e.versuch))),
          ],
        ),
      );
}

class GvUebungZeile extends StatelessWidget {
  const GvUebungZeile(this.uebung,
      {super.key, required this.onTap, this.stand = ''});

  final GvUebung uebung;
  final VoidCallback onTap;

  /// What was reached so far, empty before the first round.
  final String stand;

  IconData get _icon => switch (uebung) {
        GvUebung.fernwahrnehmung => Icons.visibility,
        GvUebung.gateway => Icons.headphones,
        GvUebung.gedanken => Icons.psychology,
        GvUebung.zufall => Icons.casino,
      };

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Icon(_icon, color: lehrGold, size: 26),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(uebung.titel,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(uebung.text, style: lehrSoft),
                      if (stand.isNotEmpty)
                        Text(stand,
                            style:
                                const TextStyle(color: lehrGold, fontSize: 14)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white38),
              ],
            ),
          ),
        ),
      );
}

class _Ereignis extends StatelessWidget {
  const _Ereignis(this.e, {required this.onTap});
  final GvEreignis e;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.fromLTRB(14, 8, 0, 8),
            decoration: const BoxDecoration(
              border: Border(left: BorderSide(color: lehrGold, width: 2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.station.wann,
                    style: const TextStyle(color: lehrGold, fontSize: 15)),
                Text(e.station.text, style: lehrText),
              ],
            ),
          ),
        ),
      );
}
