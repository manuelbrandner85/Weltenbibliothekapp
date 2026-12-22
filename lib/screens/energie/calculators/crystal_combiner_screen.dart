// Kristall-Kombi: a goal and a stone give a second stone, with the reason.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/crystal_library.dart';
import '../../../services/crystal_match.dart';
import '../../../services/streak_tracking_service.dart';
import '../../../widgets/crystal_widgets.dart';
import '../../../widgets/spirit_choice.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'crystal_ritual_screen.dart';
import '../../../widgets/restriction_gate.dart';

class CrystalCombinerScreen extends StatefulWidget {
  const CrystalCombinerScreen({super.key, this.eingebettet = false});

  /// Inside the tabs of "Kristalle": without its own title bar.
  final bool eingebettet;

  @override
  State<CrystalCombinerScreen> createState() => _CrystalCombinerScreenState();
}

class _CrystalCombinerScreenState extends State<CrystalCombinerScreen> {
  CrystalGoal? _goal;
  CrystalEntry? _stone;
  int _turn = 0;

  @override
  void initState() {
    super.initState();
    StreakTrackingService().trackToolUsage('crystal_combiner');
  }

  Future<void> _pickStone() async {
    final c = await pickCrystal(context, 'Welchen Stein hast du?');
    if (c != null && mounted) {
      setState(() {
        _stone = c;
        _turn = 0;
      });
    }
  }

  void _open(CrystalEntry c) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CrystalRitualScreen(crystal: c)),
      );

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final goal = _goal;
    final stone = _stone;
    const head = TextStyle(
      color: Colors.white,
      fontSize: 18,
      fontWeight: FontWeight.w600,
    );
    final children = <Widget>[
        const Text('1. Was wünschst du dir?', style: head),
        const SizedBox(height: 8),
        SpiritChoice(
          labels: [for (final g in crystalGoals) g.name],
          selected: goal?.name,
          onSelected: (name) => setState(() {
            _goal = crystalGoals.firstWhere((g) => g.name == name);
            _turn = 0;
          }),
        ),
        const SizedBox(height: 20),
        const Text('2. Welchen Stein hast du?', style: head),
        const SizedBox(height: 8),
        if (stone == null)
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
            onPressed: _pickStone,
            icon: const Icon(Icons.search),
            label: const Text('Stein auswählen'),
          )
        else
          CrystalPanel(
            crystal: stone,
            text: goal == null
                ? crystalTraits(stone).take(3).join(', ')
                : crystalWhy(stone, goal),
            onTap: _pickStone,
            trailing: const Icon(Icons.swap_horiz, color: Colors.white60),
          ),
        if (goal != null && stone != null) ..._result(goal, stone, head),
    ];
    if (widget.eingebettet) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: children,
      );
    }
    return WBSubPage(
      world: WBWorld.energie,
      title: 'Kristall-Kombi',
      children: children,
    );
  }

  List<Widget> _result(CrystalGoal goal, CrystalEntry stone, TextStyle head) {
    final partners = crystalPartners(stone, goal);
    final partner = partners[_turn % partners.length];
    return [
      const SizedBox(height: 20),
      Text('Dazu passt', style: head),
      const SizedBox(height: 8),
      CrystalPanel(
        crystal: partner,
        text: [
          crystalWhy(partner, goal),
          if (partner.howToUse.isNotEmpty)
            'So nutzt du ihn: ${partner.howToUse}',
        ].join('\n\n'),
        onTap: () => _open(partner),
        trailing:
            const Icon(Icons.chevron_right_rounded, color: Colors.white60),
      ),
      const SizedBox(height: 16),
      SpiritForYou(
        meaning: '${stone.name} und ${partner.name} erinnern dich heute '
            'gemeinsam an dein Ziel: ${goal.name}. Hast du den zweiten Stein '
            'nicht, reicht deiner.',
        today: goal.step,
        question: goal.question,
        source: 'Kristall-Kombi',
      ),
      if (partners.length > 1)
        TextButton.icon(
          style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
          onPressed: () => setState(() => _turn++),
          icon: const Icon(Icons.refresh),
          label: const Text('Anderen Partner zeigen'),
        ),
    ];
  }
}
