// The twelve astrological houses in full, with the planets of a birth chart.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/astrology_houses.dart';
import '../../../services/natal_astrology_service.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../../widgets/restriction_gate.dart';

const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const _sub = TextStyle(color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4);
const _gold = Color(0xFFEBBE3A);

class HaeuserScreen extends StatelessWidget {
  const HaeuserScreen({super.key, this.planetHouses = const {}});

  /// Planet key to house number, empty without time and place of birth.
  final Map<String, int> planetHouses;

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) => WBSubPage(
        world: WBWorld.energie,
        title: 'Die zwölf Häuser',
        children: [
          const Text(astrologyHousesIntro, style: _text),
          const QuelleLink(
              'Wikipedia: Haus (Astrologie)', astrologyHousesSource),
          const SizedBox(height: 10),
          for (final h in astrologyHouses) ...[
            _haus(h),
            const SizedBox(height: 12),
          ],
        ],
      );

  Widget _haus(HouseInterpretation h) {
    final planeten = [
      for (final e in planetHouses.entries)
        if (e.value == h.number) kPlanetLabels[e.key] ?? e.key,
    ];
    return WBPanel(
      world: WBWorld.energie,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(h.name,
                style: const TextStyle(
                    color: _gold, fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text('Alter Name: ${h.oldName}', style: _sub),
            if (planeten.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Bei dir stehen hier: ${planeten.join(', ')}',
                  style: _text.copyWith(fontWeight: FontWeight.w600)),
            ],
            const SizedBox(height: 10),
            Text(h.text, style: _text),
            const SizedBox(height: 10),
            Text(h.question, style: _text.copyWith(color: _gold)),
          ],
        ),
      ),
    );
  }
}
