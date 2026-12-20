import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/akten/akten_katalog.dart';
import '../../data/erklaert/erklaert_modell.dart';
import '../../data/ursprung/natur_wege.dart';
import '../../widgets/daily_practice_card.dart';
import '../../widgets/daily_revelation_card.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_photo_tile.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../shared/akten/akten_screen.dart';
import '../shared/erklaert/erklaert_screen.dart';
import '../shared/versiegelt/versiegelte_akte_screen.dart';
import '../shared/world_learn_home.dart';
import '../shared/world_news_screen.dart';
import '../shared/world_saved_screen.dart';
import 'tools/origin_tools.dart';
import 'tools/ursprung_tools.dart';
import 'ursprung_research_tab.dart';
import 'ursprung_timeline_screen.dart';
import 'alte_texte_screen.dart';
import 'vergessen/vergessen_screen.dart';
import 'heilkunde/heilkunde_screen.dart';
import 'draussen_screen.dart';
import '../shared/lehre_screens.dart';

/// Start page of the world Ursprung.
class UrsprungHomeTab extends StatelessWidget {
  final ValueChanged<int>? onSwitchTab;

  const UrsprungHomeTab({super.key, this.onSwitchTab});

  @override
  Widget build(BuildContext context) {
    void go(Widget screen) => Navigator.push<void>(
          context,
          MaterialPageRoute(builder: (_) => screen),
        );
    void list(String title, List<WBWay> ways) => go(
          WBWayList(world: WBWorld.ursprung, title: title, ways: (_) => ways),
        );
    void research() {
      final switchTab = onSwitchTab;
      switchTab == null
          ? go(const WorldTabPage(
              world: WBWorld.ursprung,
              title: 'Recherche',
              child: UrsprungResearchTab(),
            ))
          : switchTab(1);
    }

    WBWay erklaert(ErklaertBereich b, String photo, IconData icon) => WBWay(
          photo: photo,
          icon: icon,
          label: b.titel,
          sub: b.kurz,
          onTap: () =>
              go(ErklaertBereichScreen(world: WBWorld.ursprung, bereich: b)),
        );
    return WorldLearnHome(
      world: WBWorld.ursprung,
      searchHint: 'Kultur, Ort oder große Frage',
      today: DailyRevelationCard.today(DailyRevelationCard.ursprungInsights),
      practices: DailyPracticeCard.ursprungPractices,
      learnPhoto: wbToolPhoto('ursprung_lernen'),
      learnSub: 'Alle Module, frei zu öffnen',
      learnFooter: const _Sources(),
      links: [
        WBTodayLink(
          icon: Icons.place_outlined,
          label: 'Draußen, jetzt',
          sub: 'Wetter, Himmel und Arten bei dir',
          onTap: () => go(const DraussenScreen()),
        ),
        WBTodayLink(
          icon: Icons.article_outlined,
          label: 'Neues',
          sub: 'Artikel, Themen und Gespräche',
          onTap: () => go(const WorldNewsScreen(world: WBWorld.ursprung)),
        ),
        versiegelteAkteTuer(context, WBWorld.ursprung),
      ],
      leadWays: [
        WBWay(
          photo: 'assets/hall/wide.webp',
          icon: Icons.menu_book_rounded,
          label: 'Lehren',
          sub: 'Verborgenes Wissen, einfach erklärt',
          onTap: () => go(const LehreBibliothekScreen(world: WBWorld.ursprung)),
        ),
        WBWay(
          photo: wbToolPhoto('ursprung_entdecken'),
          icon: Icons.search,
          label: 'Recherche',
          sub: 'Große Fragen und deine eigene Frage',
          onTap: research,
        ),
      ],
      ways: [
        WBWay(
          photo: wbToolPhoto('ursprung_planet'),
          icon: Icons.public_rounded,
          label: 'Lebendiger Planet',
          sub: 'Tiere, Himmel, Natur',
          onTap: () => list('Lebendiger Planet', [
            WBWay(
              photo: wbToolPhoto('ursprung_arten'),
              icon: Icons.pets_rounded,
              label: 'Artenvielfalt',
              sub: 'Wo welche Tiere und Pflanzen leben',
              onTap: () => go(const BiodiversityScreen()),
            ),
            WBWay(
              photo: wbToolPhoto('ursprung_sterne'),
              icon: Icons.nights_stay_outlined,
              label: 'Sternenhimmel heute',
              sub: 'Sichtbare Planeten und Himmelskalender',
              onTap: () => go(const NightSkyScreen()),
            ),
            WBWay(
              photo: wbToolPhoto('ursprung_natur'),
              icon: Icons.cyclone_rounded,
              label: 'Naturphänomene',
              sub: 'Stürme, Eis und Dürre weltweit',
              onTap: () => go(const NaturePhenomenaScreen()),
            ),
            WBWay(
              photo: wbToolPhoto('ursprung_sprachen'),
              icon: Icons.record_voice_over,
              label: 'Völker der Erde',
              sub: 'Ihre Geschichten, Wörter und ihr Wissen',
              onTap: () => go(const IndigenousLanguagesScreen()),
            ),
            erklaert(wasserBereich, 'assets/live/nature_bergsee.webp',
                Icons.water_drop),
            erklaert(entdeckerBereich, 'assets/live/nature_wald.webp',
                Icons.explore_outlined),
          ]),
        ),
        WBWay(
          photo: wbToolPhoto('ursprung_heilkunde'),
          icon: Icons.spa,
          label: 'Heilkunde',
          sub: 'Pflanzen, Hausmittel, Gesundheit',
          onTap: () => go(const HeilkundeScreen()),
        ),
        WBWay(
          photo: wbToolPhoto('ursprung_zeitleiste'),
          icon: Icons.explore_outlined,
          label: 'Entdecken',
          sub: 'Zeitleiste und alte Texte',
          onTap: () => list('Entdecken', [
            WBWay(
              photo: wbToolPhoto('ursprung_zeitleiste'),
              icon: Icons.timeline_rounded,
              label: 'Zeitleiste',
              sub: 'Die Ursprünge der Menschheit',
              onTap: () => go(const UrsprungTimelineScreen()),
            ),
            WBWay(
              photo: 'assets/hall/wide.webp',
              icon: Icons.history_edu,
              label: 'Alte Texte im Original',
              sub: 'Urtext und Übersetzung, Wort für Wort',
              onTap: () => go(const AlteTexteScreen()),
            ),
          ]),
        ),
        WBWay(
          photo: 'assets/live/library.webp',
          icon: Icons.auto_stories_outlined,
          label: 'Vergessenes Wissen',
          sub: 'Verbotene Bücher, Keilschrift, rätselhafte Geräte',
          onTap: () => go(const VergessenesWissenScreen()),
        ),
        WBWay(
          photo: 'assets/live/nature_meer.webp',
          icon: Icons.waves,
          label: 'Versunkene Zeiten',
          sub: 'Versunkene Orte und der Himmel der Steinzeit',
          onTap: () => go(const VersunkeneZeitenScreen()),
        ),
        WBWay(
          photo: wbToolPhoto('ursprung_uebungen'),
          icon: Icons.self_improvement_rounded,
          label: 'Werkzeuge',
          sub: 'Atem, Klang, Wahrnehmung, Wörter',
          onTap: () => go(const UrsprungToolsScreen()),
        ),
        WBWay(
          photo: wbToolPhoto('ursprung_rv'),
          icon: Icons.article_outlined,
          label: 'Akten',
          sub: 'Versunkene Welten, verborgene Religion, Vorsorge',
          onTap: () => go(const AktenUebersichtScreen(
              world: WBWorld.ursprung,
              title: 'Akten',
              bereiche: aktenUrsprung)),
        ),
        WBWay(
          photo: wbToolPhoto('energie_gespeichert'),
          icon: Icons.collections_bookmark_rounded,
          label: 'Gespeichert',
          sub: 'Lehren, Akten, Bücher, Beiträge',
          onTap: () => go(const WorldSavedScreen(world: WBWorld.ursprung)),
        ),
      ],
    );
  }
}

class _Sources extends StatelessWidget {
  const _Sources();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Grundlage sind freigegebene Dokumente der CIA: der Bericht zum Gateway '
      'Process von Lt. Col. Wayne McDonnell (1983), das Projekt Stargate mit '
      'seinen Vorläufern SCANATE und GRILL FLAME, die Arbeit von Ingo Swann '
      'zur Fernwahrnehmung und die Hemi-Sync-Forschung des Monroe Institute. '
      'Die Volltexte stehen auf cia.gov/readingroom.',
      style: TextStyle(color: Colors.white60, fontSize: 14, height: 1.5),
    );
  }
}
