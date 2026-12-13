import 'package:flutter/material.dart';

import '../../data/akten/akten_katalog.dart';
import '../../widgets/daily_practice_card.dart';
import '../../widgets/daily_revelation_card.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_photo_tile.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../shared/akten/akten_screen.dart';
import '../shared/world_learn_home.dart';
import '../shared/world_saved_screen.dart';
import 'botschaften/botschaften_screen.dart';
import 'tools/koerpersprache_decoder_screen.dart';
import 'vorhang_symbol_decoder_screen.dart';
import 'see_through_screen.dart';
import 'manipulation_detector_screen.dart';
import 'quellen_muster_screen.dart';
import 'unseen/unseen_screen.dart';
import '../shared/lehre_screens.dart';

/// Start page of the world Vorhang.
class VorhangHomeTab extends StatelessWidget {
  final ValueChanged<int>? onSwitchTab;

  const VorhangHomeTab({super.key, this.onSwitchTab});

  @override
  Widget build(BuildContext context) {
    void go(Widget screen) => Navigator.push<void>(
          context,
          MaterialPageRoute(builder: (_) => screen),
        );
    return WorldLearnHome(
      world: WBWorld.vorhang,
      today: DailyRevelationCard.today(DailyRevelationCard.vorhangPrinciples),
      practices: DailyPracticeCard.vorhangPractices,
      learnPhoto: wbToolPhoto('vorhang_lernen'),
      learnSub: 'Macht und Manipulation verstehen',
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
                  const LehreBibliothekScreen(world: WBWorld.vorhang),
            ),
          ),
        ),
        WBWay(
          photo: wbToolPhoto('vorhang_detektor'),
          icon: Icons.manage_search_rounded,
          label: 'Manipulations-Detektor',
          sub: 'Text prüfen, Druckmittel erkennen',
          onTap: () => go(const ManipulationDetectorScreen()),
        ),
        WBWay(
          photo: wbToolPhoto('vorhang_decoder'),
          icon: Icons.visibility_outlined,
          label: 'Symbole',
          sub: 'Lexikon mit Herkunft und Bedeutung',
          onTap: () => go(const VorhangSymbolDecoderScreen()),
        ),
        WBWay(
          photo: wbToolPhoto('vorhang_koerpersprache'),
          icon: Icons.accessibility_new_rounded,
          label: 'Körpersprache',
          sub: 'Was Zeichen bedeuten können',
          onTap: () => go(const KoerperspracheDecoderScreen()),
        ),
        WBWay(
          photo: wbToolPhoto('vorhang_werkzeuge'),
          icon: Icons.manage_search_rounded,
          label: 'Werkzeuge',
          sub: 'Tricks und Druckmittel erkennen',
          onTap: () => go(
            WBWayList(
              world: WBWorld.vorhang,
              title: 'Werkzeuge',
              ways: (_) => [
                WBWay(
                  photo: 'assets/live/scene_zeitdruck.webp',
                  icon: Icons.quiz,
                  label: 'Durchschaut?',
                  sub: 'Tricks aus dem Alltag erkennen',
                  onTap: () => go(const SeeThroughScreen()),
                ),
                WBWay(
                  photo: wbToolPhoto('vorhang_detektor'),
                  icon: Icons.bar_chart_rounded,
                  label: 'Muster der Quellen',
                  sub: 'Welche Druckmittel eine Quelle oft nutzt',
                  onTap: () => go(const QuellenMusterScreen()),
                ),
              ],
            ),
          ),
        ),
        WBWay(
          photo: 'assets/ghosts/oben.webp',
          icon: Icons.nights_stay,
          label: 'Übernatürliches',
          sub: 'Spukorte, Nahtod, Geister der Völker',
          onTap: () => go(const UnseenScreen()),
        ),
        WBWay(
          photo: wbToolPhoto('materie_bild'),
          icon: Icons.movie_filter,
          label: 'Versteckte Botschaften',
          sub: 'Disney: Filme, Logen, Club 33, Propaganda',
          onTap: () => go(const BotschaftenScreen()),
        ),
        WBWay(
          photo: wbToolPhoto('materie_propaganda'),
          icon: Icons.article_outlined,
          label: 'Akten',
          sub: 'Massenlenkung, Geheimbünde, Recht, Originale',
          onTap: () => go(const AktenUebersichtScreen(
              world: WBWorld.vorhang, title: 'Akten', bereiche: aktenVorhang)),
        ),
        WBWay(
          photo: wbToolPhoto('energie_gespeichert'),
          icon: Icons.collections_bookmark_rounded,
          label: 'Gespeichert',
          sub: 'Lehren, Akten, Bücher, Beiträge',
          onTap: () => go(const WorldSavedScreen(world: WBWorld.vorhang)),
        ),
      ],
    );
  }
}
