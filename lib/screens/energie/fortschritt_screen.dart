// "Fortschritt": the daily check-in of five areas of life, the dated photos
// with their comparison and the epigenetics habits in one tool. The three
// screens keep their own data and storage keys; here they are only tabs.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/restriction_gate.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import 'calculators/epigenetik_coach_screen.dart';
import 'calculators/photo_progress_screen.dart';
import 'calculators/transformation_journey_screen.dart';

class FortschrittScreen extends StatefulWidget {
  const FortschrittScreen({super.key, this.start = 0});

  /// Tab to open first: 0 Check-in, 1 Fotos, 2 Gewohnheiten.
  final int start;

  static const tabCheckIn = 0;
  static const tabFotos = 1;
  static const tabGewohnheiten = 2;

  @override
  State<FortschrittScreen> createState() => _FortschrittScreenState();
}

class _FortschrittScreenState extends State<FortschrittScreen>
    with SingleTickerProviderStateMixin {
  static const _gold = Color(0xFFBB85FF);

  late final TabController _tabs = TabController(
      length: 3, vsync: this, initialIndex: widget.start.clamp(0, 2));

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBScaffold(
          world: WBWorld.energie,
          backgroundColor: const Color(0xFF070608),
          appBar: WBGlassAppBar(
            world: WBWorld.energie,
            title: 'Fortschritt',
            bottom: TabBar(
              controller: _tabs,
              labelColor: _gold,
              unselectedLabelColor: Colors.white70,
              indicatorColor: _gold,
              tabs: const [
                Tab(icon: Icon(Icons.trending_up), text: 'Check-in'),
                Tab(icon: Icon(Icons.photo_camera), text: 'Fotos'),
                Tab(icon: Icon(Icons.insights), text: 'Gewohnheiten'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabs,
            children: const [
              TransformationJourneyScreen(eingebettet: true),
              PhotoProgressScreen(eingebettet: true),
              EpigenetikCoachScreen(eingebettet: true),
            ],
          ),
        ),
      );
}
