// Hand gestures: a photo of each one, where it comes from and how to do it.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/mudras.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../shared/akten/akten_screen.dart';
import 'jahreslauf/jahreslauf_teile.dart';
import '../../widgets/restriction_gate.dart';

class MudrasScreen extends StatelessWidget {
  const MudrasScreen({super.key});

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) => WBSubPage(
        world: WBWorld.energie,
        title: 'Mudras',
        children: [
          const AktenBildKarte(WBWorld.energie, mudraRolle),
          const Text(
            'Mudras sind Gesten mit den Händen. Du kennst sie von '
            'Buddha-Figuren, aus dem indischen Tanz und aus dem Yoga. Such dir '
            'eine aus und probier sie ein paar Atemzüge lang.',
            style: jlText,
          ),
          const SizedBox(height: 12),
          for (final m in mudras)
            JlBildZeile(
              bild: m.bild,
              titel: m.name,
              text: '${m.kurz}. ${m.sinn}',
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(builder: (_) => MudraScreen(mudra: m)),
              ),
            ),
          const WissenTitel('Quellen'),
          for (final q in mudraQuellen) QuelleLink(q.name, q.url),
        ],
      );
}

class MudraScreen extends StatelessWidget {
  const MudraScreen({super.key, required this.mudra});
  final Mudra mudra;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.energie,
        title: mudra.name,
        children: [
          AktenBildKarte(WBWorld.energie, mudra.bild),
          Text(
            mudra.sinn,
            style: const TextStyle(
              color: jlGold,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(mudra.herkunft, style: jlSub),
          const WissenTitel('So geht es'),
          for (final (i, s) in mudra.schritte.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 28,
                    child: Text('${i + 1}.',
                        style: jlText.copyWith(color: jlGold)),
                  ),
                  Expanded(child: Text(s, style: jlText)),
                ],
              ),
            ),
          JlAbschnitt('Wann sie passt', mudra.wann),
          JlAbschnitt('Woher sie kommt', mudra.geschichte),
          const SizedBox(height: 16),
          const Text(
            'Tut etwas weh, lass die Hände einfach offen liegen.',
            style: jlSub,
          ),
        ],
      );
}
