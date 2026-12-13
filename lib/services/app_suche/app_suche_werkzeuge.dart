// Tools and pages for the search. The start pages of the worlds are checked
// against this list in test/app_suche_test.dart.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/akten/akten_katalog.dart';
import '../../data/jahresfeste.dart';
import '../../data/raunaechte.dart';
import '../../data/sternnamen.dart';
import '../../screens/achievements_screen.dart';
import '../../screens/daily_challenges_screen.dart';
import '../../screens/energie/calculators/audio_meditation_screen.dart';
import '../../screens/energie/chakra_hub_screen.dart';
import '../../screens/energie/energie_day_screen.dart';
import '../../screens/energie/energie_live_chat_screen.dart';
import '../../screens/energie/jahreslauf/jahreslauf_screen.dart';
import '../../screens/energie/jahreslauf/raunaechte_screen.dart';
import '../../screens/energie/jahreslauf/sternnamen_screen.dart';
import '../../screens/energie/spirit_tab_modern.dart';
import '../../screens/energie/spirit_tool_info.dart';
import '../../screens/materie/claim_check_screen.dart';
import '../../screens/materie/kaninchenbau/kaninchenbau_screen.dart';
import '../../screens/materie/spurensuche_screen.dart';
import '../../screens/materie/tools/osint_tools_hub.dart';
import '../../screens/materie/world_today_screen.dart';
import '../../screens/onboarding/whats_new_screen.dart';
import '../../screens/profile_settings_screen.dart';
import '../../screens/settings/push_preferences_screen.dart';
import '../../screens/shared/akten/akten_screen.dart';
import '../../screens/shared/lehre_screens.dart';
import '../../screens/shared/mediathek_screen.dart';
import '../../screens/shared/notification_center_screen.dart';
import '../../screens/shared/unified_world_map_screen.dart';
import '../../screens/shared/world_news_screen.dart';
import '../../screens/shared/world_posts_screen.dart';
import '../../screens/shared/world_saved_screen.dart';
import '../../screens/ursprung/alte_texte_screen.dart';
import '../../screens/ursprung/draussen_screen.dart';
import '../../screens/ursprung/nature_place_screen.dart';
import '../../screens/ursprung/planet/artenvielfalt_screen.dart';
import '../../screens/ursprung/planet/naturphaenomene_screen.dart';
import '../../screens/ursprung/planet/sternenhimmel_screen.dart';
import '../../screens/ursprung/planet/voelker_screen.dart';
import '../../screens/ursprung/quantenphysik_screen.dart';
import '../../screens/ursprung/tools/breath_hold_timer_screen.dart';
import '../../screens/ursprung/tools/breathmaster_screen.dart';
import '../../screens/ursprung/tools/frequency_generator_screen.dart';
import '../../screens/ursprung/tools/gateway_room_screen.dart';
import '../../screens/ursprung/tools/reality_architect_screen.dart';
import '../../screens/ursprung/tools/rv_trainer_screen.dart';
import '../../screens/ursprung/ursprung_home_tab.dart';
import '../../screens/ursprung/ursprung_timeline_screen.dart';
import '../../screens/ursprung/wortlinie_screen.dart';
import '../../screens/vorhang/botschaften/botschaften_screen.dart';
import '../../screens/vorhang/manipulation_detector_screen.dart';
import '../../screens/vorhang/quellen_muster_screen.dart';
import '../../screens/vorhang/see_through_screen.dart';
import '../../screens/vorhang/tools/koerpersprache_decoder_screen.dart';
import '../../screens/vorhang/tools/power_tools.dart';
import '../../screens/vorhang/unseen/unseen_screen.dart';
import '../../screens/vorhang/vorhang_symbol_decoder_screen.dart';
import '../../screens/wissen/lernkarten_screen.dart';
import '../../screens/wissen/wissen_screen.dart';
import '../../theme/wb_cinematic_tokens.dart' show WBWorld;
import '../../widgets/wb/wb_box_decoration.dart' show WBScaffold;
import 'app_suche.dart';
import 'app_suche_netz.dart' show chatDerWelt;
import 'app_suche_quellen.dart' show mitWelt, suchSeite, weltName;

const _welten = [
  WBWorld.materie,
  WBWorld.energie,
  WBWorld.vorhang,
  WBWorld.ursprung,
];

/// [worte] are everyday words that also find the page.
SuchTreffer _w(
  String welt,
  String titel,
  String unter,
  Widget Function() seite, [
  String worte = '',
]) =>
    SuchTreffer(
      id: '$welt/$titel',
      titel: titel,
      untertitel: mitWelt(welt, unter),
      welt: welt,
      worte: worte,
      oeffnen: suchSeite(seite),
    );

List<SuchTreffer> suchWerkzeuge() => [
      ..._seitenDerApp(),
      for (final w in _welten) ..._seitenDerWelt(w),
      ..._materie(),
      ..._energie(),
      ..._vorhang(),
      ..._ursprung(),
    ];

List<SuchTreffer> _seitenDerApp() => [
      _w('', 'Frag die Bibliothek', 'Antworten mit Fundstellen',
          () => const WissenScreen(), 'KI Frage Antwort'),
      _w('', 'Einstellungen', 'Profil, Ton und Anzeige',
          () => const ProfileSettingsScreen(), 'Datenschutz Konto'),
      _w('', 'Nachrichten für dich', 'Alles, was bei dir angekommen ist',
          () => const NotificationCenterScreen(), 'Benachrichtigungen Glocke'),
      _w('', 'Benachrichtigungen einstellen', 'Worüber du Bescheid bekommst',
          () => const PushPreferencesScreen(), 'Push Schalter Mitteilungen'),
      _w('', 'Tagesaufgaben', 'Kleine Aufgaben für heute',
          () => const DailyChallengesScreen(), 'Challenge Punkte'),
      _w('', 'Erfolge', 'Was du schon geschafft hast',
          () => const AchievementsScreen(), 'Auszeichnung Punkte'),
      _w('', 'Neuigkeiten', 'Was im letzten Update dazukam',
          () => const WhatsNewScreen(), 'Update'),
      _w('', 'Lernkarten', 'Fragen, die du dir gemerkt hast',
          () => const LernkartenScreen(), 'Wiederholen'),
    ];

List<SuchTreffer> _seitenDerWelt(WBWorld w) {
  final welt = w.name;
  final name = weltName(welt);
  return [
    _w(welt, 'Bibliothek $name', 'Alle Lehren der Welt',
        () => LehreBibliothekScreen(world: w), 'Lehren'),
    _w(welt, 'Karte $name', 'Orte auf der Weltkarte',
        () => UnifiedWorldMapScreen(world: welt), 'Landkarte'),
    _w(welt, 'Videos $name', 'Die Mediathek der Welt',
        () => MediathekScreen(world: welt), 'Filme Mediathek'),
    _w(welt, 'Chat $name', 'Mit anderen schreiben', () => chatDerWelt(welt),
        'Nachricht Gespräch'),
    _w(welt, 'Beiträge $name', 'Was andere teilen',
        () => WorldPostsScreen(world: w, ownPage: true), 'Community'),
    _w(welt, 'Gespeichert $name', 'Was du dir gemerkt hast',
        () => WorldSavedScreen(world: w), 'Lesezeichen Merkliste'),
  ];
}

List<SuchTreffer> _materie() => [
      _w('materie', 'Recherche', 'Alles zu einem Thema',
          () => const KaninchenbauScreen(), 'Kaninchenbau'),
      _w('materie', 'Die Welt heute', 'Was gerade auf der Erde passiert',
          () => const WorldTodayScreen(), 'Erdbeben Vulkan'),
      _w('materie', 'Stimmt das?', 'Eine Behauptung prüfen',
          () => const ClaimCheckScreen(), 'Faktencheck'),
      _w('materie', 'Spurensuche', 'Zeitleiste zu Person oder Firma',
          () => const SpurensucheScreen(), 'Verflechtungen'),
      _w('materie', 'Lobby-Radar', 'Einfluss von Konzernen auf die Politik',
          () => const LobbyRadarScreen(), 'Verflechtungen'),
      _w('materie', 'Leaks-Suche', 'Enthüllungen und Whistleblower weltweit',
          () => const LeaksSearchScreen(), 'Verflechtungen Offshore'),
      _w('materie', 'Macht-Netzwerke', 'Wer in einflussreichen Kreisen sitzt',
          () => const PowerNetworksScreen(), 'Verflechtungen'),
      SuchTreffer(
        id: 'materie/Wer gehört zu wem?',
        titel: 'Wer gehört zu wem?',
        untertitel: 'Materie · Personen und Firmen im Netz',
        welt: 'materie',
        worte: 'Verflechtungen',
        oeffnen: (context) => openMaterieTool(context, 'netz'),
      ),
      _w('materie', 'Neues in Materie', 'Artikel, Themen und Gespräche',
          () => const WorldNewsScreen(world: WBWorld.materie), 'Neuigkeiten'),
      _w('materie', 'Werkzeuge', 'Eine Sache selbst prüfen',
          () => const OsintToolsHub()),
      _w(
          'materie',
          'Akten Materie',
          'Originaldokumente und was erzählt wird',
          () => const AktenUebersichtScreen(
              world: WBWorld.materie, title: 'Akten', bereiche: aktenMaterie),
          'Geheimakten'),
      for (final kachel in kMaterieTools)
        for (final t in kachel.tools)
          SuchTreffer(
            id: 'materie/${t.id}',
            titel: t.name,
            untertitel: 'Materie · ${kachel.sub}',
            welt: 'materie',
            worte: '${kachel.label} ${t.help}',
            oeffnen: (context) => openMaterieTool(context, t.id),
          ),
    ];

List<SuchTreffer> _energie() => [
      _w('energie', 'Dein Tag', 'Tageskarte, Mantra, Mond und Sonne',
          () => const EnergieDayScreen()),
      _w('energie', 'Neues in Energie', 'Artikel, Themen und Gespräche',
          () => const WorldNewsScreen(world: WBWorld.energie), 'Neuigkeiten'),
      _w('energie', 'Spirit', 'Orakel und Berechnungen',
          () => const _SpiritSeite()),
      _w('energie', 'Chakren', 'Die sieben Zentren',
          () => const ChakraHubScreen()),
      _w('energie', 'Meditation', 'Geführt zur Ruhe kommen',
          () => const AudioMeditationScreen()),
      _w('energie', 'Zusammen meditieren', 'Im Chat mit anderen still werden',
          () => const EnergieLiveChatScreen(), 'Gruppe'),
      _w(
          'energie',
          'Raunächte und Jahresfeste',
          'Das Jahr mit seinen Festen',
          () => const JahreslaufScreen(),
          jahresfeste.map((f) => '${f.name} ${f.weitere}').join(' ')),
      _w(
          'energie',
          'Raunächte',
          'Nacht für Nacht mit Brauch und Frage',
          () => const RaunaechteScreen(),
          'Rauhnächte Räuchern Orakel Tagebuch '
              '${kalendernaechte.map((n) => n.name).join(' ')}'),
      _w(
          'energie',
          'Namen am Himmel',
          'Woher Planeten und Sternbilder ihre Namen haben',
          () => const SternnamenScreen(),
          'Planeten Wochentage Sternkarte Sternnamen '
              '${wandelsterne.map((s) => '${s.name} ${s.gott}').join(' ')}'),
      for (final e in kSpiritToolInfo.entries)
        if (e.key != 'Chakren')
          SuchTreffer(
            id: 'energie/spirit/${e.key}',
            titel: e.value.name ?? e.key,
            untertitel: 'Energie · ${e.value.subtitle}',
            welt: 'energie',
            worte: '${e.key} ${e.value.words} ${e.value.help}',
            oeffnen: (context) => oeffneSpiritWerkzeug(context, e.key),
          ),
    ];

List<SuchTreffer> _vorhang() => [
      _w(
          'vorhang',
          'Manipulations-Detektor',
          'Text prüfen, Druckmittel erkennen',
          () => const ManipulationDetectorScreen()),
      _w('vorhang', 'Symbol-Lexikon', 'Herkunft und Bedeutung',
          () => const VorhangSymbolDecoderScreen(), 'Symbole Zeichen'),
      _w('vorhang', 'Körpersprache', 'Signale erkennen',
          () => const KoerperspracheDecoderScreen(), 'Mimik Gestik'),
      _w('vorhang', 'Durchschaut?', 'Tricks aus dem Alltag erkennen',
          () => const SeeThroughScreen()),
      _w(
          'vorhang',
          'Muster der Quellen',
          'Welche Druckmittel eine Quelle oft nutzt',
          () => const QuellenMusterScreen()),
      _w('vorhang', 'Übernatürliches', 'Spukorte, Nahtod, Geister der Völker',
          () => const UnseenScreen(), 'Gespenster'),
      _w('vorhang', 'Versteckte Botschaften', 'Filme, Logen, Propaganda',
          () => const BotschaftenScreen(), 'Disney'),
      _w(
          'vorhang',
          'Akten Vorhang',
          'Originaldokumente und was erzählt wird',
          () => const AktenUebersichtScreen(
              world: WBWorld.vorhang, title: 'Akten', bereiche: aktenVorhang),
          'Geheimakten'),
    ];

List<SuchTreffer> _ursprung() => [
      _w(
          'ursprung',
          'Akten Ursprung',
          'Versunkene Welten, verborgene Religion, Vorsorge',
          () => const AktenUebersichtScreen(
              world: WBWorld.ursprung, title: 'Akten', bereiche: aktenUrsprung),
          'Geheimakten'),
      _w('ursprung', 'Naturorte', 'Wald, Meer, Regen und Bergsee hören',
          () => const NaturePlacesScreen(), 'Übungen'),
      _w('ursprung', 'Draußen, jetzt', 'Wetter, Himmel und Arten bei dir',
          () => const DraussenScreen()),
      _w('ursprung', 'Gateway-Kammer', 'Geführte Meditation mit zwei Tönen',
          () => const GatewayRoomScreen(), 'Hemi-Sync Monroe'),
      _w('ursprung', 'Frequenz-Generator', 'Töne von 1 bis 40 Hz',
          () => const FrequencyGeneratorScreen()),
      _w('ursprung', 'Atemmeister', 'Vier Atemübungen mit Anleitung',
          () => const BreathmasterScreen(), 'Atmen'),
      _w('ursprung', 'Atem anhalten', 'Training mit Bestzeit und Verlauf',
          () => const BreathHoldTimerScreen()),
      _w('ursprung', 'Realitäts-Architekt', 'Ein Ziel in sechs Schritten',
          () => const RealityArchitectScreen()),
      _w('ursprung', 'Fernwahrnehmung', 'Verborgene Bilder erspüren',
          () => const RvTrainerScreen(), 'Remote Viewing'),
      _w('ursprung', 'Artenvielfalt', 'Wo welche Tiere und Pflanzen leben',
          () => const BiodiversityScreen(), 'Tiere Lebendiger Planet'),
      _w('ursprung', 'Sternenhimmel heute', 'Sichtbare Planeten, Kalender',
          () => const NightSkyScreen(), 'Sterne Finsternis'),
      _w('ursprung', 'Naturphänomene', 'Stürme, Eis und Dürre weltweit',
          () => const NaturePhenomenaScreen(), 'Erdbeben Vulkan'),
      _w('ursprung', 'Indigene Sprachen', 'Naturvölker und ihr Wissen',
          () => const IndigenousLanguagesScreen(), 'Völker'),
      _w('ursprung', 'Zeitleiste', 'Die Ursprünge der Menschheit',
          () => const UrsprungTimelineScreen(), 'Entdecken'),
      _w('ursprung', 'Alte Texte im Original', 'Urtext und Übersetzung',
          () => const AlteTexteScreen()),
      _w('ursprung', 'Ursprungs-Linie', 'Woher ein Wort kommt',
          () => const WortlinieScreen(), 'Etymologie Wortherkunft'),
      _w('ursprung', 'Quantenphysik', 'Doppelspalt, Tunneln und Unschärfe',
          () => const QuantenphysikScreen()),
      _w('ursprung', 'Merkaba', 'Die Form von allen Seiten ansehen',
          () => const MerkabaScreen()),
    ];

/// The Spirit page lives inside a tab and has no bar of its own.
class _SpiritSeite extends StatelessWidget {
  const _SpiritSeite();

  @override
  Widget build(BuildContext context) => WBScaffold(
        world: WBWorld.energie,
        appBar: AppBar(title: const Text('Spirit')),
        body: const SpiritTabModern(),
      );
}
