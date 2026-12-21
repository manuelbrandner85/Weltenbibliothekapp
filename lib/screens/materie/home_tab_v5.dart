import 'package:flutter/material.dart';

import '../../data/akten/akten_katalog.dart';
import '../../data/erklaert/netzwerke.dart';
import '../../data/tresor/tresor_look.dart';
import '../../data/tresor/tresor_modell.dart';
import '../../services/ambient_service.dart';
import '../../services/tresor_service.dart';
import '../../widgets/daily_path_widget.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_photo_tile.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../mein_wissen/themen_wache_screen.dart';
import '../shared/akten/akten_screen.dart';
import '../shared/erklaert/erklaert_screen.dart';
import '../shared/versiegelt/versiegelte_akte_screen.dart';
import '../shared/world_news_screen.dart';
import '../shared/world_saved_screen.dart';
import '../vorhang/tools/power_tools.dart';
import '../vorhang/vorhang_map_tab.dart';
import 'kaninchenbau/kaninchenbau_screen.dart';
import 'recherche_tief/tiefer_graben_screen.dart';
import 'tools/osint_tools_hub.dart';
import 'claim_check_screen.dart';
import 'spurensuche_screen.dart';
import 'verborgen/darknet_screen.dart';
import 'verborgen/verborgene_akten_screen.dart';
import 'tresor/tresor_screen.dart';
import 'verstehen_screen.dart';
import 'world_today_screen.dart';
import '../shared/lehre_screens.dart';

/// Start page of the world Materie.
class MaterieHomeTabV5 extends StatefulWidget {
  /// Switches the tab of the world screen.
  final ValueChanged<int>? onSwitchTab;

  const MaterieHomeTabV5({super.key, this.onSwitchTab});

  @override
  State<MaterieHomeTabV5> createState() => _MaterieHomeTabV5State();
}

class _MaterieHomeTabV5State extends State<MaterieHomeTabV5> {
  String _insight = '';

  /// Everybody sees the door; only unlocked people get in.
  TresorStatus? _tresor;

  @override
  void initState() {
    super.initState();
    _load();
    _ladeTresor();
  }

  Future<void> _ladeTresor() async {
    final s = await TresorService.instance.status();
    if (mounted) setState(() => _tresor = s);
  }

  Future<void> _load({bool force = false}) async {
    final path =
        await AmbientService.instance.loadDailyPath(forceRefresh: force);
    if (mounted) setState(() => _insight = path.dailyInsight);
    if (force) await _ladeTresor();
  }

  void _go(Widget screen) =>
      Navigator.push<void>(context, MaterialPageRoute(builder: (_) => screen));

  void _openResearch() {
    final switchTab = widget.onSwitchTab;
    switchTab == null ? _go(const KaninchenbauScreen()) : switchTab(1);
  }

  @override
  Widget build(BuildContext context) {
    return WBWorldHome(
      world: WBWorld.materie,
      searchHint: 'Thema, Firma oder Person',
      onRefresh: () => _load(force: true),
      todayTitle: _insight.isEmpty
          ? 'Was möchtest du herausfinden?'
          : 'Gedanke des Tages',
      todayText: _insight.isEmpty
          ? 'Gib oben ein Thema ein. Die App sucht in vielen offenen Quellen '
              'und fasst alles zusammen.'
          : _insight,
      links: [
        WBTodayLink(
          icon: Icons.wb_sunny,
          label: 'Dein Tag',
          sub: 'Wetter und drei kleine Übungen',
          onTap: () => _go(
            const WBSubPage(
              world: WBWorld.materie,
              title: 'Dein Tag',
              children: [DailyPathWidget(world: WBWorld.materie)],
            ),
          ),
        ),
        WBTodayLink(
          icon: Icons.public,
          label: 'Die Welt heute',
          sub: 'Was gerade auf der Erde passiert',
          onTap: () => _go(const WorldTodayScreen()),
        ),
        WBTodayLink(
          icon: Icons.fact_check,
          label: 'Stimmt das?',
          sub: 'Eine Behauptung prüfen',
          onTap: () => _go(const ClaimCheckScreen()),
        ),
        WBTodayLink(
          icon: Icons.article_outlined,
          label: 'Neues',
          sub: 'Artikel, Themen und Gespräche',
          onTap: () => _go(const WorldNewsScreen(world: WBWorld.materie)),
        ),
        versiegelteAkteTuer(context, WBWorld.materie),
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
                  const LehreBibliothekScreen(world: WBWorld.materie),
            ),
          ),
        ),
        WBWay(
          photo: wbToolPhoto('materie_recherche'),
          icon: Icons.auto_stories_rounded,
          label: 'Recherche',
          sub: 'Alles zu einem Thema',
          onTap: _openResearch,
        ),
        WBWay(
          photo: wbToolPhoto('materie_versionen'),
          icon: Icons.travel_explore,
          label: 'Tiefer graben',
          sub: 'Originale, andere Seite, Geldgeber',
          onTap: () => _go(const TieferGrabenScreen()),
        ),
        WBWay(
          photo: wbToolPhoto('materie_schreibtisch'),
          icon: Icons.visibility_rounded,
          label: 'Themen beobachten',
          sub: 'Nachricht bei Neuem',
          onTap: () => _go(const ThemenWacheScreen()),
        ),
        WBWay(
          photo: wbToolPhoto('materie_spurensuche'),
          icon: Icons.timeline_rounded,
          label: 'Spurensuche',
          sub: 'Zeitleiste zu Person oder Firma',
          onTap: () => _go(const SpurensucheScreen()),
        ),
        WBWay(
          photo: wbToolPhoto('materie_wirtschaft'),
          icon: Icons.school_outlined,
          label: 'Verstehen',
          sub: 'Geld, Politik und Wissenschaft',
          onTap: () => _go(const VerstehenScreen()),
        ),
        WBWay(
          photo: wbToolPhoto('materie_netz'),
          icon: Icons.hub_rounded,
          label: 'Verflechtungen',
          sub: 'Firmen, Lobby, Leaks',
          onTap: () => _go(
            WBWayList(
              world: WBWorld.materie,
              title: 'Verflechtungen',
              ways: (context) => [
                WBWay(
                  photo: wbToolPhoto('materie_netz'),
                  icon: Icons.hub_rounded,
                  label: 'Wer gehört zu wem?',
                  sub: 'Personen und Firmen im Netz',
                  onTap: () => openMaterieTool(context, 'netz'),
                ),
                WBWay(
                  photo: wbToolPhoto('vorhang_lobby'),
                  icon: Icons.account_balance_outlined,
                  label: 'Lobby-Radar',
                  sub: 'Einfluss von Konzernen auf die Politik',
                  onTap: () => _go(const LobbyRadarScreen()),
                ),
                WBWay(
                  photo: wbToolPhoto('vorhang_leaks'),
                  icon: Icons.lock_open,
                  label: 'Leaks-Suche',
                  sub: 'Enthüllungen und Whistleblower weltweit',
                  onTap: () => _go(const LeaksSearchScreen()),
                ),
                WBWay(
                  photo: wbToolPhoto('vorhang_netzwerke'),
                  icon: Icons.hub_outlined,
                  label: 'Machtkarte',
                  sub: 'Denkfabriken, Banken, Medien und ihre Verbindungen',
                  onTap: () => _go(const MachtkarteScreen()),
                ),
                WBWay(
                  photo: wbToolPhoto('materie_power_network'),
                  icon: Icons.groups,
                  label: 'Netzwerke der Macht',
                  sub: 'Runden, Stiftungen und wem die Medien gehören',
                  onTap: () => _go(const ErklaertBereichScreen(
                      world: WBWorld.materie, bereich: netzwerkeBereich)),
                ),
              ],
            ),
          ),
        ),
        WBWay(
          photo: wbToolPhoto('materie_werkzeuge'),
          icon: Icons.manage_search_rounded,
          label: 'Werkzeuge',
          sub: 'Eine Sache selbst prüfen',
          onTap: () => _go(const OsintToolsHub()),
        ),
        WBWay(
          photo: wbToolPhoto('materie_faelle'),
          icon: Icons.article_outlined,
          label: 'Akten',
          sub: 'Geheime Orte, Medizin, Tesla, Deutschland',
          onTap: () => _go(const AktenUebersichtScreen(
              world: WBWorld.materie, title: 'Akten', bereiche: aktenMaterie)),
        ),
        WBWay(
          photo: wbToolPhoto('materie_krypto'),
          icon: Icons.lock_open_rounded,
          label: 'Verborgene Akten',
          sub: 'Geschwärztes, geheime Patente, Tonbänder, Anträge',
          onTap: () => _go(const VerborgeneAktenScreen()),
        ),
        WBWay(
          photo: tresorBild('kachel'),
          icon: Icons.lock_outline_rounded,
          label: 'Tresor',
          sub: tresorKachelSatz(_tresor),
          gold: true,
          onTap: () => Navigator.push<void>(
            context,
            MaterialPageRoute(builder: (_) => const TresorScreen()),
          ).then((_) => _ladeTresor()),
        ),
        WBWay(
          photo: wbToolPhoto('materie_seekabel'),
          icon: Icons.layers_outlined,
          label: 'Darknet und Deep Web',
          sub: 'Geprüfte Türen, Gerichtsakten, Legenden',
          onTap: () => _go(const DarknetScreen()),
        ),
        WBWay(
          photo: wbToolPhoto('materie_lesezeichen'),
          icon: Icons.collections_bookmark_rounded,
          label: 'Gespeichert',
          sub: 'Fälle, Artikel, Beiträge',
          onTap: () => _go(const WorldSavedScreen(world: WBWorld.materie)),
        ),
      ],
    );
  }
}
