import 'package:flutter/material.dart';

import '../../widgets/daily_practice_card.dart';
import '../../widgets/daily_revelation_card.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_photo_tile.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../materie/claim_check_screen.dart';
import '../shared/versiegelt/versiegelte_akte_screen.dart';
import '../shared/world_learn_home.dart';
import '../shared/world_news_screen.dart';
import '../shared/world_saved_screen.dart';
import 'botschaften/botschaften_screen.dart';
import 'tools/vorhang_tools.dart';
import 'vorhang_research_tab.dart';
import 'vorhang_symbol_decoder_screen.dart';
import 'unseen/unseen_screen.dart';
import '../shared/lehre_screens.dart';
import 'wissen/wissen_seiten.dart';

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
    void research() {
      final switchTab = onSwitchTab;
      switchTab == null
          ? go(const WorldTabPage(
              world: WBWorld.vorhang,
              title: 'Recherche',
              child: VorhangResearchTab(),
            ))
          : switchTab(1);
    }

    return WorldLearnHome(
      world: WBWorld.vorhang,
      searchHint: 'Symbol, Trick oder Geheimbund',
      today: DailyRevelationCard.today(DailyRevelationCard.vorhangPrinciples),
      practices: DailyPracticeCard.vorhangPractices,
      learnPhoto: wbToolPhoto('vorhang_lernen'),
      learnSub: 'Macht und Manipulation verstehen',
      links: [
        WBTodayLink(
          icon: Icons.fact_check,
          label: 'Stimmt das?',
          sub: 'Eine Behauptung prüfen',
          onTap: () => go(const ClaimCheckScreen(world: WBWorld.vorhang)),
        ),
        WBTodayLink(
          icon: Icons.article_outlined,
          label: 'Neues',
          sub: 'Artikel, Themen und Gespräche',
          onTap: () => go(const WorldNewsScreen(world: WBWorld.vorhang)),
        ),
        versiegelteAkteTuer(context, WBWorld.vorhang),
      ],
      leadWays: [
        WBWay(
          photo: 'assets/hall/wide.webp',
          icon: Icons.menu_book_rounded,
          label: 'Bibliothek',
          sub: 'Verborgenes Wissen als Lehre',
          onTap: () => go(const LehreBibliothekScreen(world: WBWorld.vorhang)),
        ),
        WBWay(
          photo: wbToolPhoto('vorhang_netzwerke'),
          icon: Icons.search,
          label: 'Recherche',
          sub: 'Suchen, Themenmappen, kurz erklärt',
          onTap: research,
        ),
      ],
      ways: [
        WBWay(
          photo: wbToolPhoto('vorhang_decoder'),
          icon: Icons.visibility_outlined,
          label: 'Symbole',
          sub: 'Lexikon mit Herkunft und Bedeutung',
          onTap: () => go(const VorhangSymbolDecoderScreen()),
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
          photo: wbToolPhoto('materie_krypto'),
          icon: Icons.history_edu,
          label: 'Geheime Schriften',
          sub: 'Ungelöste Texte, alte Handschriften, Werkstatt',
          onTap: () => go(const GeheimeSchriftenScreen()),
        ),
        WBWay(
          photo: wbToolPhoto('vorhang_detektor'),
          icon: Icons.touch_app,
          label: 'Selbst durchschauen',
          sub: 'Gemälde, App-Tricks, Unterschwelliges, Handbücher',
          onTap: () => go(const SelbstDurchschauenScreen()),
        ),
        WBWay(
          photo: 'assets/live/scene_schuld.webp',
          icon: Icons.forum_outlined,
          label: 'Übungen',
          sub: 'Gespräche, Verhandeln, Versuche',
          onTap: () => go(const VorhangUebungenScreen()),
        ),
        WBWay(
          photo: wbToolPhoto('vorhang_werkzeuge'),
          icon: Icons.manage_search_rounded,
          label: 'Werkzeuge',
          sub: 'Texte, Quellen und Körpersprache prüfen',
          onTap: () => go(const VorhangToolsScreen()),
        ),
        WBWay(
          photo: wbToolPhoto('materie_propaganda'),
          icon: Icons.article_outlined,
          label: 'Akten',
          sub: 'Massenlenkung, Geheimbünde, Recht, Originale',
          onTap: () => go(const VorhangAktenScreen()),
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
