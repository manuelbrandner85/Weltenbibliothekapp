import 'package:flutter/material.dart';

import '../../data/akten/akten_katalog.dart';
import '../../data/moon_day_advice.dart';
import '../../data/raunaechte.dart';
import '../../services/moon_calculator.dart';
import '../../services/raunacht_tagebuch.dart';
import '../../services/tabbar_service.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_photo_tile.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../shared/akten/akten_screen.dart';
import '../shared/welt_live_chat_screen.dart';
import '../shared/world_news_screen.dart';
import '../shared/world_saved_screen.dart';
import 'calculators/audio_meditation_screen.dart';
import 'chakra_hub_screen.dart';
import 'energie_day_screen.dart';
import 'jahreslauf/jahreslauf_screen.dart';
import 'spirit_tab_modern.dart';
import '../shared/lehre_screens.dart';

/// Start page of the world Energie.
class EnergieHomeTabV5 extends StatefulWidget {
  /// Switches the tab of the world screen.
  final ValueChanged<int>? onSwitchTab;

  const EnergieHomeTabV5({super.key, this.onSwitchTab});

  @override
  State<EnergieHomeTabV5> createState() => _EnergieHomeTabV5State();
}

class _EnergieHomeTabV5State extends State<EnergieHomeTabV5> {
  RaunachtZaehlung _zaehlung = RaunachtZaehlung.heiligabend;

  @override
  void initState() {
    super.initState();
    _ladeZaehlung();
  }

  /// The way of counting the Raunächte that the user has chosen.
  Future<void> _ladeZaehlung() async {
    try {
      final z = await RaunachtTagebuch.zaehlung();
      if (mounted) setState(() => _zaehlung = z);
    } catch (e) {
      debugPrint('Raunächte: $e');
    }
  }

  void _go(Widget screen) =>
      Navigator.push<void>(context, MaterialPageRoute(builder: (_) => screen));

  void _openSpirit() {
    final switchTab = widget.onSwitchTab;
    switchTab == null
        ? _go(const SpiritTabModern())
        : switchTab(TabBarService.energieSpiritIndex);
  }

  @override
  Widget build(BuildContext context) {
    final moon = calculateMoonSnapshot(DateTime.now().toUtc());
    final advice = moonDayAdvice(moon.phaseAngle);
    return WBWorldHome(
      world: WBWorld.energie,
      searchHint: 'Chakra, Kristall oder Übung',
      onRefresh: () async => setState(() {}),
      todayTitle: advice.theme,
      todayText: '${moon.phaseLabel}. ${advice.hint}',
      links: [
        WBTodayLink(
          icon: Icons.wb_sunny,
          label: 'Dein Tag',
          sub: 'Tageskarte, Mantra, Mond und Sonne',
          onTap: () => _go(const EnergieDayScreen()),
        ),
        WBTodayLink(
          icon: Icons.nights_stay_rounded,
          label: 'Raunächte und Jahresfeste',
          sub: jahreslaufHinweis(DateTime.now(), _zaehlung),
          onTap: () async {
            await Navigator.push<void>(context,
                MaterialPageRoute(builder: (_) => const JahreslaufScreen()));
            await _ladeZaehlung();
          },
        ),
        WBTodayLink(
          icon: Icons.article_outlined,
          label: 'Neues',
          sub: 'Artikel, Themen und Gespräche',
          onTap: () => _go(const WorldNewsScreen(world: WBWorld.energie)),
        ),
        WBTodayLink(
          icon: Icons.self_improvement_rounded,
          label: 'Zusammen meditieren',
          sub: 'Im Chat starten, andere machen mit',
          onTap: () => _go(const WeltLiveChatScreen(world: WBWorld.energie)),
        ),
      ],
      ways: [
        WBWay(
          photo: 'assets/hall/wide.webp',
          icon: Icons.menu_book_rounded,
          label: 'Bibliothek',
          sub: 'Verborgenes Wissen als Lehre',
          onTap: () => Navigator.push<void>(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const LehreBibliothekScreen(world: WBWorld.energie),
            ),
          ),
        ),
        WBWay(
          photo: 'assets/images/spirit/tarot.webp',
          icon: Icons.auto_awesome_rounded,
          label: 'Spirit',
          sub: 'Orakel und Berechnungen',
          onTap: _openSpirit,
        ),
        WBWay(
          photo: 'assets/images/spirit/chakren.webp',
          icon: Icons.spa_rounded,
          label: 'Chakren',
          sub: 'Die sieben Zentren',
          onTap: () => _go(const ChakraHubScreen()),
        ),
        WBWay(
          photo: 'assets/images/spirit/meditation.webp',
          icon: Icons.self_improvement_rounded,
          label: 'Meditation',
          sub: 'Geführt zur Ruhe kommen',
          onTap: () => _go(const AudioMeditationScreen()),
        ),
        WBWay(
          photo: wbToolPhoto('ursprung_realitaet'),
          icon: Icons.psychology_outlined,
          label: 'Bewusstsein',
          sub: 'Simulation, Höhle, Stimmen im Rauschen',
          onTap: () => _go(AktenBereichScreen(
              world: WBWorld.energie, bereich: aktenEnergie.first)),
        ),
        WBWay(
          photo: wbToolPhoto('energie_gespeichert'),
          icon: Icons.collections_bookmark_rounded,
          label: 'Gespeichert',
          sub: 'Artikel, Beiträge, Wissen',
          onTap: () => _go(const WorldSavedScreen(world: WBWorld.energie)),
        ),
      ],
    );
  }
}
