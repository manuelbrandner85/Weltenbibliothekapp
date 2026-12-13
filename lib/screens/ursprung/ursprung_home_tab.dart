import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/akten/akten_katalog.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/cinematic/wb_turntable.dart';
import '../../widgets/daily_practice_card.dart';
import '../../widgets/daily_revelation_card.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_photo_tile.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../shared/akten/akten_screen.dart';
import '../shared/world_learn_home.dart';
import '../shared/world_saved_screen.dart';
import 'quantenphysik_screen.dart';
import 'tools/breath_hold_timer_screen.dart';
import 'tools/breathmaster_screen.dart';
import 'tools/frequency_generator_screen.dart';
import 'tools/gateway_room_screen.dart';
import 'tools/origin_tools.dart';
import 'tools/reality_architect_screen.dart';
import 'tools/rv_trainer_screen.dart';
import 'ursprung_timeline_screen.dart';
import 'nature_place_screen.dart';
import 'alte_texte_screen.dart';
import 'draussen_screen.dart';
import 'wortlinie_screen.dart';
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
    return WorldLearnHome(
      world: WBWorld.ursprung,
      today: DailyRevelationCard.today(DailyRevelationCard.ursprungInsights),
      practices: DailyPracticeCard.ursprungPractices,
      learnPhoto: wbToolPhoto('ursprung_lernen'),
      learnSub: 'Alle Module, frei zu öffnen',
      learnFooter: const _Sources(),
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
                  const LehreBibliothekScreen(world: WBWorld.ursprung),
            ),
          ),
        ),
        WBWay(
          photo: wbToolPhoto('ursprung_uebungen'),
          icon: Icons.self_improvement_rounded,
          label: 'Übungen',
          sub: 'Atem, Klang, Wahrnehmung',
          onTap: () => list('Übungen', [
            WBWay(
              photo: 'assets/live/nature_wald.webp',
              icon: Icons.forest,
              label: 'Naturorte',
              sub: 'Wald, Meer, Regen und Bergsee hören',
              onTap: () => go(const NaturePlacesScreen()),
            ),
            WBWay(
              photo: 'assets/live/nature_bergsee.webp',
              icon: Icons.place_outlined,
              label: 'Draußen, jetzt',
              sub: 'Wetter, Himmel und Arten bei dir',
              onTap: () => go(const DraussenScreen()),
            ),
            WBWay(
              photo: wbToolPhoto('ursprung_gateway'),
              icon: Icons.door_sliding_outlined,
              label: 'Gateway-Kammer',
              sub: 'Geführte Meditation mit zwei Tönen',
              onTap: () => go(const GatewayRoomScreen()),
            ),
            WBWay(
              photo: wbToolPhoto('ursprung_frequenz'),
              icon: Icons.graphic_eq_rounded,
              label: 'Frequenz-Generator',
              sub: 'Töne von 1 bis 40 Hz selbst einstellen',
              onTap: () => go(const FrequencyGeneratorScreen()),
            ),
            WBWay(
              photo: wbToolPhoto('ursprung_atem'),
              icon: Icons.air_rounded,
              label: 'Atemmeister',
              sub: 'Vier Atemübungen mit Anleitung',
              onTap: () => go(const BreathmasterScreen()),
            ),
            WBWay(
              photo: wbToolPhoto('ursprung_co2'),
              icon: Icons.timer_outlined,
              label: 'Atem anhalten',
              sub: 'Training mit Bestzeit und Verlauf',
              onTap: () => go(const BreathHoldTimerScreen()),
            ),
            WBWay(
              photo: wbToolPhoto('ursprung_realitaet'),
              icon: Icons.architecture,
              label: 'Realitäts-Architekt',
              sub: 'Ein Ziel in sechs Schritten vorstellen',
              onTap: () => go(const RealityArchitectScreen()),
            ),
            WBWay(
              photo: wbToolPhoto('ursprung_rv'),
              icon: Icons.visibility_outlined,
              label: 'Fernwahrnehmung',
              sub: 'Verborgene Bilder erspüren und auflösen',
              onTap: () => go(const RvTrainerScreen()),
            ),
          ]),
        ),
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
              label: 'Indigene Sprachen',
              sub: 'Naturvölker und ihr Wissen',
              onTap: () => go(const IndigenousLanguagesScreen()),
            ),
          ]),
        ),
        WBWay(
          photo: wbToolPhoto('ursprung_zeitleiste'),
          icon: Icons.article_outlined,
          label: 'Akten',
          sub: 'Versunkene Welten, verborgene Religion, Vorsorge',
          onTap: () => go(const AktenUebersichtScreen(
              world: WBWorld.ursprung,
              title: 'Akten',
              bereiche: aktenUrsprung)),
        ),
        WBWay(
          photo: wbToolPhoto('ursprung_entdecken'),
          icon: Icons.explore_outlined,
          label: 'Entdecken',
          sub: 'Zeitleiste und Physik',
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
            WBWay(
              photo: wbToolPhoto('ursprung_sprachen'),
              icon: Icons.account_tree_outlined,
              label: 'Ursprungs-Linie',
              sub: 'Woher ein Wort kommt',
              onTap: () => go(const WortlinieScreen()),
            ),
            WBWay(
              photo: wbToolPhoto('ursprung_quanten'),
              icon: Icons.blur_on_rounded,
              label: 'Quantenphysik',
              sub: 'Doppelspalt, Tunneln und Unschärfe ausprobieren',
              onTap: () => go(const QuantenphysikScreen()),
            ),
            WBWay(
              photo: wbToolPhoto('ursprung_merkaba'),
              icon: Icons.change_history_outlined,
              label: 'Merkaba',
              sub: 'Die Form von allen Seiten ansehen',
              onTap: () => go(const MerkabaScreen()),
            ),
          ]),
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

/// Merkaba turned by hand.
class MerkabaScreen extends StatelessWidget {
  const MerkabaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.ursprung,
      appBar: const WBGlassAppBar(world: WBWorld.ursprung, title: 'Merkaba'),
      body: const WBTurntableStage(
        atlas: 'assets/models/turntables/sacred_merkaba.webp',
        semanticLabel: '3D-Merkaba',
        accent: Color(0xFFFFD479),
      ),
    );
  }
}
