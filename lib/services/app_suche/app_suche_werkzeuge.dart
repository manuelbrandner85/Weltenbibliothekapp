// Tools and pages for the search. The start pages of the worlds are checked
// against this list in test/app_suche_test.dart.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/akten/akten_katalog.dart';
import '../../data/erklaert/netzwerke.dart';
import '../../data/jahresfeste.dart';
import '../../data/raunaechte.dart';
import '../../data/sternnamen.dart';
import '../../screens/achievements_screen.dart';
import '../../screens/daily_challenges_screen.dart';
import '../../screens/energie/verborgene_lehren/geheimlehren_screen.dart';
import '../../screens/energie/verborgene_lehren/meister_screen.dart';
import '../../screens/energie/verborgene_lehren/mysterien_screen.dart';
import '../../screens/energie/verborgene_lehren/nahtod_screen.dart';
import '../../screens/energie/verborgene_lehren/traumwissen_screen.dart';
import '../../screens/energie/verborgene_lehren/verborgene_lehren_screen.dart';
import '../../screens/energie/calculators/audio_meditation_screen.dart';
import '../../screens/energie/chakra_hub_screen.dart';
import '../../screens/energie/energie_day_screen.dart';
import '../../screens/energie/jahreslauf/jahreslauf_screen.dart';
import '../../screens/energie/jahreslauf/raunaechte_screen.dart';
import '../../screens/energie/jahreslauf/sternnamen_screen.dart';
import '../../screens/energie/spirit_people_screen.dart';
import '../../screens/energie/spirit_tab_modern.dart';
import '../../screens/energie/spirit_tool_info.dart';
import '../../screens/materie/claim_check_screen.dart';
import '../../screens/materie/kaninchenbau/kaninchenbau_screen.dart';
import '../../screens/materie/recherche_tief/tiefer_graben_screen.dart';
import '../../screens/materie/spurensuche_screen.dart';
import '../../screens/materie/tools/osint_tools_hub.dart';
import '../../screens/materie/ufo_sightings_screen.dart';
import '../../screens/materie/verborgen/antrag_screen.dart';
import '../../screens/materie/verborgen/darknet_screen.dart';
import '../../screens/materie/verborgen/orte_oben_screen.dart';
import '../../screens/materie/verborgen/sperrfrist_screen.dart';
import '../../screens/materie/verborgen/verborgene_akten_screen.dart';
import '../../screens/materie/verborgen/verborgene_recherche_screen.dart';
import '../../screens/materie/verstehen_screen.dart';
import '../../screens/materie/world_today_screen.dart';
import '../../screens/mein_wissen/themen_wache_screen.dart';
import '../../screens/gespeichert/gespeichert_screen.dart';
import '../../screens/onboarding/konto_wahl_screen.dart';
import '../../screens/onboarding/whats_new_screen.dart';
import '../../screens/profile_settings_screen.dart';
import '../../screens/settings/push_preferences_screen.dart';
import '../../screens/shared/akten/akten_screen.dart';
import '../../screens/shared/erklaert/erklaert_screen.dart';
import '../../screens/shared/guild_list_screen.dart';
import '../../screens/shared/global_bookmarks_screen.dart';
import '../../screens/shared/lehre_screens.dart';
import '../../screens/shared/mediathek_screen.dart';
import '../../screens/shared/noch_nicht_gesendet_screen.dart';
import '../../screens/shared/notification_center_screen.dart';
import '../../screens/shared/unified_world_map_screen.dart';
import '../../screens/shared/versiegelt/versiegelte_akte_screen.dart';
import '../../screens/shared/welt_live_chat_screen.dart';
import '../../screens/shared/world_learn_screen.dart';
import '../../screens/shared/world_news_screen.dart';
import '../../screens/shared/world_posts_screen.dart';
import '../../screens/shared/world_saved_screen.dart';
import '../../screens/energie/ausbau/geistversuche_screen.dart';
import '../../screens/energie/ausbau/heilmethoden_screen.dart';
import '../../screens/ursprung/alte_kulturen_screen.dart';
import '../../screens/ursprung/alte_texte_screen.dart';
import '../../screens/ursprung/draussen_screen.dart';
import '../../screens/ursprung/grosse_fragen_screen.dart';
import '../../screens/ursprung/heilkunde/hausapotheke_screen.dart';
import '../../screens/ursprung/heilkunde/hausmittel_screen.dart';
import '../../screens/ursprung/heilkunde/heilkunde_screen.dart';
import '../../screens/ursprung/heilkunde/pflanzen_screen.dart';
import '../../screens/ursprung/heilkunde/studien_screen.dart';
import '../../screens/ursprung/heilkunde/tagesplan_screen.dart';
import '../../screens/ursprung/heilkunde/wissen_screens.dart';
import '../../screens/ursprung/nature_place_screen.dart';
import '../../screens/ursprung/planet/artenvielfalt_screen.dart';
import '../../screens/ursprung/planet/naturphaenomene_screen.dart';
import '../../screens/ursprung/planet/planetenmuster_screen.dart';
import '../../screens/ursprung/planet/sternenhimmel_screen.dart';
import '../../screens/ursprung/planet/voelker_screen.dart';
import '../../screens/ursprung/quantenphysik_screen.dart';
import '../../screens/ursprung/tools/breath_hold_timer_screen.dart';
import '../../screens/ursprung/tools/breathmaster_screen.dart';
import '../../screens/ursprung/tools/gateway_room_screen.dart';
import '../../screens/ursprung/tools/reality_architect_screen.dart';
import '../../screens/ursprung/tools/rv_trainer_screen.dart';
import '../../screens/ursprung/tools/ursprung_tools.dart';
import '../../screens/ursprung/ursprung_research_tab.dart';
import '../../screens/ursprung/ursprung_timeline_screen.dart';
import '../../screens/ursprung/wortlinie_screen.dart';
import '../../screens/ursprung/vergessen/entdeckung_screen.dart';
import '../../screens/ursprung/vergessen/kuesten_screen.dart';
import '../../screens/ursprung/vergessen/sprachen_screen.dart';
import '../../screens/ursprung/vergessen/tafel_screen.dart';
import '../../screens/ursprung/vergessen/urhimmel_screen.dart';
import '../../screens/ursprung/vergessen/vergessen_screen.dart';
import '../../screens/vorhang/botschaften/botschaften_screen.dart';
import '../../screens/vorhang/gespraech_screen.dart';
import '../../screens/vorhang/verhandlung_screen.dart';
import '../../screens/vorhang/bilder_luegen_screen.dart';
import '../../screens/vorhang/versuche_screen.dart';
import '../../screens/vorhang/manipulation_detector_screen.dart';
import '../../screens/vorhang/quellen_muster_screen.dart';
import '../../screens/vorhang/see_through_screen.dart';
import '../../screens/vorhang/tools/koerpersprache_decoder_screen.dart';
import '../../screens/research/timeline_screen.dart';
import '../../screens/vorhang/tools/power_tools.dart';
import '../../screens/vorhang/tools/vorhang_tools.dart';
import '../../screens/vorhang/unseen/unseen_screen.dart';
import '../../screens/vorhang/vorhang_map_tab.dart';
import '../../screens/vorhang/vorhang_symbol_decoder_screen.dart';
import '../../screens/vorhang/wissen/wissen_seiten.dart';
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

/// [worte] are everyday words that also find the page. [id] keeps the id of a
/// page that moved to another world, so that saved links still open.
SuchTreffer _w(
  String welt,
  String titel,
  String unter,
  Widget Function() seite, [
  String worte = '',
  String? id,
]) =>
    SuchTreffer(
      id: id ?? '$welt/$titel',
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
      _w(
          '',
          'Die versiegelte Akte',
          'Jede Woche ein echter Fall hinter einem Rätsel',
          () => const VersiegelteAkteScreen(world: WBWorld.neutral),
          'Rätsel Geheimschrift Fälschung Siegel Wochenrätsel'),
      _w(
          '',
          'Profil und Einstellungen',
          'Dein Name, dein Bild, deine Angaben',
          () => const ProfileSettingsScreen(),
          'Einstellungen Figur Livestream Fortschritt'),
      _w(
          '',
          'App einstellen',
          'Vibration, Einführungen und Updates',
          () => const ProfileSettingsScreen(teil: EinstellungsTeil.app),
          'Einstellungen Verlauf'),
      _w(
          '',
          'Konto und Datenschutz',
          'Privatsphäre, Einspruch, Konto löschen, neu beginnen',
          () => const ProfileSettingsScreen(teil: EinstellungsTeil.konto),
          'Einstellungen Sperre Löschung'),
      _w(
          '',
          'Gemerktes mitnehmen',
          'Auf ein neues Handy umziehen',
          () => const ProfileSettingsScreen(teil: EinstellungsTeil.gemerktes),
          'Sicherung Kopie Umzug Einstellungen'),
      _w('', 'Gespeichert', 'Alles Gemerkte aus allen vier Welten',
          () => const GespeichertScreen(), 'Lesezeichen Merkliste Favoriten'),
      _w('', 'Zuletzt gelesen', 'Bücher und Wissen, die du geöffnet hast',
          () => const GlobalBookmarksScreen(), 'Verlauf Bibliothek'),
      _w('', 'Noch nicht gesendet', 'Was auf Internet wartet',
          () => const NochNichtGesendetScreen(), 'offline Nachricht wartet'),
      _w(
          '',
          'Konto zurückholen',
          'Dein Konto von einem anderen Handy',
          () => const KontoFindenScreen(),
          'neues Handy Anmeldung wiederfinden'),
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
    if (w == WBWorld.ursprung)
      // Renamed; the id stays, it may be on a saved list.
      SuchTreffer(
        id: 'ursprung/Bibliothek Ursprung',
        titel: 'Lehren Ursprung',
        untertitel: mitWelt(welt, 'Alle Lehren der Welt'),
        welt: welt,
        worte: 'Bibliothek Ursprung',
        oeffnen: suchSeite(() => LehreBibliothekScreen(world: w)),
      )
    else
      _w(welt, 'Bibliothek $name', 'Alle Lehren der Welt',
          () => LehreBibliothekScreen(world: w), 'Lehren'),
    if (w == WBWorld.vorhang || w == WBWorld.ursprung)
      _w(
          welt,
          'Lernen in $name',
          'Alle Lektionen und die Abschlussprüfung',
          () => WorldLearnScreen(world: w),
          'Module Lektionen Lernpfad Lernwege Als Lernpfad ansehen Prüfung'),
    _w(welt, 'Karte $name', 'Orte auf der Weltkarte',
        () => UnifiedWorldMapScreen(world: welt), 'Landkarte'),
    _w(welt, 'Videos $name', 'Die Mediathek der Welt',
        () => MediathekScreen(world: welt), 'Filme Mediathek'),
    _w(welt, 'Chat $name', 'Mit anderen schreiben', () => chatDerWelt(welt),
        'Nachricht Gespräch'),
    _w(welt, 'Beiträge $name', 'Was andere teilen',
        () => WorldPostsScreen(world: w, ownPage: true), 'Community'),
    _w(welt, 'Gilden $name', 'Feste Gruppen mit gemeinsamen Aufgaben',
        () => GuildListScreen(world: w, ownPage: true), 'Gruppe Gemeinschaft'),
    _w(welt, 'Gespeichert $name', 'Was du dir gemerkt hast',
        () => WorldSavedScreen(world: w), 'Lesezeichen Merkliste'),
  ];
}

List<SuchTreffer> _materie() => [
      _w('materie', 'Recherche', 'Alles zu einem Thema',
          () => const KaninchenbauScreen(), 'Kaninchenbau'),
      _w(
          'materie',
          'Darknet und Deep Web',
          'Geprüfte Türen, Gerichtsakten, Legenden',
          () => const DarknetScreen(),
          'Tor Onion Zwiebel dunkles Netz'),
      _w(
          'materie',
          'Unter der Oberfläche',
          'Drei Ebenen des Netzes mit echten Zielen',
          () => const OberflaecheScreen(),
          'Deep Web Datenbanken Register'),
      _w('materie', 'Geprüfte Türen', 'Seriöse Seiten im Tor-Netz',
          () => const TuerenScreen(), 'Onion Darknet Adresse'),
      _w('materie', 'Darknet-Akten', 'Was Ermittler und Gerichte schrieben',
          () => const DarknetAktenScreen(), 'Urteil FBI BKA Marktplatz'),
      _w(
          'materie',
          'Legenden des Darknets',
          'Cicada 3301, Red Rooms, Marianas Web',
          () => const DarknetLegendenScreen(),
          'Mythos Rätsel'),
      _w(
          'materie',
          'Nur Verborgenes suchen',
          'Archive, die Suchmaschinen kaum zeigen',
          () => const VerborgeneRechercheScreen(),
          'Recherche Archive Datenbanken'),
      _w(
          'materie',
          'Verborgene Akten',
          'Geschwärztes, geheime Patente, Tonbänder',
          () => const VerborgeneAktenScreen(),
          'geheim freigegeben'),
      _w(
          'materie',
          'Unter der Schwärzung',
          'Dieselbe Seite, erst schwarz, dann offen',
          () => const SchwaerzungScreen(),
          'geschwärzt Kennedy CIA vergleichen'),
      _w(
          'materie',
          'Die Sperre läuft ab',
          'Wann welche Akten öffnen',
          () => const SperrfristScreen(),
          'Sperrfrist Schutzfrist Kalender Erinnerung'),
      _w(
          'materie',
          'Akten freibekommen',
          'Antrag an eine Behörde vorbereiten',
          () => const AntragScreen(),
          'FragDenStaat Informationsfreiheit Anfrage IFG'),
      _w(
          'materie',
          'Deine Familie in den Akten',
          'Stasi, Bundesarchiv, Arolsen',
          () => const FamilieScreen(),
          'Ahnenforschung Vorfahren Wehrmacht'),
      _w('materie', 'Geheime Erfindungen', 'Patente unter Verschluss',
          () => const ErfindungenScreen(), 'Geheimpatent Zeichnungen'),
      _w('materie', 'Geheime Orte von oben', 'Luftbild früher und heute',
          () => const OrteObenScreen(), 'Satellit Area 51 Karte'),
      _w('materie', 'Zahlensender', 'Stimmen, die nur Zahlen vorlesen',
          () => const ZahlensenderScreen(), 'Kurzwelle Spione Radio'),
      _w('materie', 'Die Tonbänder', 'Nixon, Kennedy und Apollo im Original',
          () => const TonbaenderScreen(), 'Aufnahmen anhören'),
      _w('materie', 'Verschwundene Forscher', 'Diesel, Majorana, Le Prince',
          () => const VerschwundeneScreen(), 'Erfinder vermisst'),
      _w(
          'materie',
          'Tiefer graben',
          'Originalquellen, Widersprüche, andere Seite, Geldgeber',
          () => const TieferGrabenScreen(),
          'Recherche Dokumente Beweise'),
      _w(
          'materie',
          'Themen beobachten',
          'Nachricht, wenn die Bibliothek Neues dazu hat',
          () => const ThemenWacheScreen(),
          'Benachrichtigung folgen merken'),
      _w('materie', 'Verstehen', 'Geld, Politik und Wissenschaft',
          () => const VerstehenScreen(), 'Einfach erklärt'),
      _w('materie', 'Zeitleiste der Enthüllungen', 'Wie Geheimes ans Licht kam',
          () => const ResearchTimelineScreen(), 'Skandal Whistleblower'),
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
            worte: '${kachel.label} ${kachel.sub} ${t.help}',
            oeffnen: (context) => openMaterieTool(context, t.id),
          ),
    ];

/// Spirit tools that have a line of their own in [_energie].
const _eigeneZeile = {
  'Chakren',
  'Atemmeister',
  'Atem anhalten',
  'Realitäts-Architekt',
};

List<SuchTreffer> _energie() => [
      _w(
          'energie',
          'Schattenarbeit',
          'Lektionen zu deinen verborgenen Seiten',
          () => const WorldLearnScreen(world: WBWorld.energie),
          'Schatten Jung Projektion innerer Kritiker Lektionen'),
      _w('energie', 'Atemmeister', 'Vier Atemübungen mit Anleitung',
          () => const BreathmasterScreen(), 'Atmen', 'ursprung/Atemmeister'),
      _w(
          'energie',
          'Atem anhalten',
          'Training mit Bestzeit und Verlauf',
          () => const BreathHoldTimerScreen(),
          'CO2-Toleranz CO₂-Toleranz Atemhalte-Timer Luft anhalten',
          'ursprung/Atem anhalten'),
      _w(
          'energie',
          'Realitäts-Architekt',
          'Ein Ziel in sechs Schritten',
          () => const RealityArchitectScreen(),
          'Meine Ziele Ziel bearbeiten Manifestation',
          'ursprung/Realitäts-Architekt'),
      _w('energie', 'Verborgene Lehren', 'Geheime Schriften im alten Druck',
          () => const VerborgeneLehrenScreen(), 'Geheimwissen Mystik'),
      _w(
          'energie',
          'Geheimlehren im Original',
          'Mystiker, Sufis und Hermes erklärt',
          () => const GeheimlehrenScreen(),
          'Meister Eckhart Corpus Hermeticum Poimandres Mechthild Rumi Hafis Plotin Theologia deutsch Sefer Jezira Tabula Smaragdina Angelus Silesius'),
      _w(
          'energie',
          'Mysterienschulen',
          'Eleusis, Mithras und Isis Schritt für Schritt',
          () => const MysterienScreen(),
          'Einweihung Weihe Demeter Persephone Antike'),
      _w(
          'energie',
          'Traumwissen der Völker',
          'Was alte Traumbücher zu deinem Traum sagen',
          () => const TraumwissenScreen(),
          'Artemidor Ibn Sirin Somniale Danielis Talmud Traumdeutung'),
      _w(
          'energie',
          'Vergessene Meister',
          'Mystiker in eigenen Worten',
          () => const MeisterListeScreen(),
          'Marguerite Porete Rabia Hadewijch Sarmad Lalla Molinos Halladsch Kuhlmann Weigel Franck Guyon Leade Angela Foligno'),
      _w('energie', 'Dein Tag', 'Tageskarte, Mantra, Mond und Sonne',
          () => const EnergieDayScreen()),
      _w('energie', 'Neues in Energie', 'Artikel, Themen und Gespräche',
          () => const WorldNewsScreen(world: WBWorld.energie), 'Neuigkeiten'),
      _w('energie', 'Spirit', 'Orakel und Berechnungen',
          () => const _SpiritSeite()),
      _w('energie', 'Chakren', 'Die sieben Zentren',
          () => const ChakraHubScreen()),
      _w(
          'energie',
          'Meine Menschen',
          'Familie und Freunde einmal eintragen',
          () => const SpiritPeopleScreen(),
          'Partner Partnerin Kind Geburtsdaten Geburtstag Name Personen'),
      _w('energie', 'Meditation', 'Geführt zur Ruhe kommen',
          () => const AudioMeditationScreen()),
      _w('energie', 'Zusammen meditieren', 'Im Chat mit anderen still werden',
          () => const WeltLiveChatScreen(world: WBWorld.energie), 'Gruppe'),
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
        if (!_eigeneZeile.contains(e.key))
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
          'Machtkarte',
          'Denkfabriken, Banken und Medien',
          () => const MachtkarteScreen(),
          'Verflechtungen Treffen der Mächtigen',
          'materie/Machtkarte'),
      _w(
          'vorhang',
          'Netzwerke der Macht',
          'Runden, Stiftungen und wem die Medien gehören',
          () => const ErklaertBereichScreen(
              world: WBWorld.vorhang, bereich: netzwerkeBereich),
          'Macht-Netzwerke Verflechtungen Treffen der Mächtigen',
          'materie/Netzwerke der Macht'),
      _w(
          'vorhang',
          'Nahtod-Archiv',
          'Berichte von Platon bis heute',
          () => const NahtodArchivScreen(),
          'Nahtoderfahrung Jenseits Licht Tunnel van Lommel Parnia Heim',
          'energie/Nahtod-Archiv'),
      _w(
          'vorhang',
          'Etwas am Himmel gesehen?',
          'Melden und mit Flugzeugen und Feuerbällen vergleichen',
          () => const UfoSightingsScreen(),
          'Ufo Sichtung melden'),
      _w(
          'vorhang',
          'Manipulations-Detektor',
          'Text prüfen, Druckmittel erkennen',
          () => const ManipulationDetectorScreen()),
      _w('vorhang', 'Symbol-Lexikon', 'Herkunft und Bedeutung',
          () => const VorhangSymbolDecoderScreen(), 'Symbole Zeichen'),
      _w('vorhang', 'Körpersprache', 'Was Zeichen bedeuten können',
          () => const KoerperspracheDecoderScreen(), 'Mimik Gestik'),
      _w(
          'vorhang',
          'Versuche zum Mitmachen',
          'Milgram, Asch, Stanford, Zuschauer',
          () => const VersucheScreen(),
          'Experiment Gehorsam Gruppendruck Konformität Psychologie'),
      _w(
          'vorhang',
          'Wenn Bilder lügen',
          'Gefälschte Fotos, zwei Fassungen',
          () => const BilderLuegenScreen(),
          'Retusche Trotzki Stalin Fotomontage Fälschung Deepfake KI-Bild'),
      _w('vorhang', 'Gespräche durchspielen', 'Antworten üben, Folgen sehen',
          () => const GespraecheScreen(), 'Dialog Manipulation'),
      _w(
          'vorhang',
          'Verhandeln üben',
          'Ziel, Grenze, Plan B: Runde für Runde zur Einigung',
          () => const VerhandlungenScreen(),
          'Verhandlung Verhandlungs-Simulator Gehalt Gehaltsverhandlung '
              'Preis Miete Gebrauchtwagen Harvard-Konzept Anker Plan B'),
      _w('vorhang', 'Durchschaut?', 'Tricks aus dem Alltag erkennen',
          () => const SeeThroughScreen()),
      _w(
          'vorhang',
          'Muster der Quellen',
          'Welche Druckmittel eine Quelle oft nutzt',
          () => const QuellenMusterScreen()),
      _w('vorhang', 'Übungen', 'Gespräche, Verhandeln, Versuche und Bilder',
          () => const VorhangUebungenScreen(), 'Selbst ausprobieren'),
      _w('vorhang', 'Mit der KI verhandeln', 'Gleich frei losschreiben',
          () => const VerhandlungKiWahl(), 'Frei verhandeln Verhandlung üben'),
      _w('vorhang', 'Werkzeuge', 'Texte, Quellen und Körpersprache prüfen',
          () => const VorhangToolsScreen(), 'Detektor'),
      _w('vorhang', 'Neues in Vorhang', 'Artikel, Themen und Gespräche',
          () => const WorldNewsScreen(world: WBWorld.vorhang), 'Neuigkeiten'),
      _w('vorhang', 'Übernatürliches', 'Spukorte, Nahtod, Geister der Völker',
          () => const UnseenScreen(), 'Gespenster'),
      _w('vorhang', 'Versteckte Botschaften', 'Filme, Logen, Propaganda',
          () => const BotschaftenScreen(), 'Disney'),
      _w('vorhang', 'Akten Vorhang', 'Originaldokumente und was erzählt wird',
          () => const VorhangAktenScreen(), 'Geheimakten'),
      _w(
          'vorhang',
          'Geheime Schriften',
          'Ungelöste Texte, alte Handschriften, Werkstatt',
          () => const GeheimeSchriftenScreen(),
          'Codes Chiffren Zauberbücher'),
      _w(
          'vorhang',
          'Selbst durchschauen',
          'Gemälde, App-Tricks, Unterschwelliges, Handbücher',
          () => const SelbstDurchschauenScreen(),
          'Selbstversuch Manipulation'),
    ];

List<SuchTreffer> _ursprung() => [
      _w(
          'ursprung',
          'Alte Kulturen',
          'Zeitleiste, alte Texte, versunkene Welten',
          () => const AlteKulturenScreen(),
          'Akten Ursprung Geheimakten Entdecken Archäologie Religion',
          'ursprung/Akten Ursprung'),
      _w(
          'ursprung',
          'Bewusstsein',
          'Was ist wirklich? Versuche mit dem Geist',
          () => const BewusstseinScreen(),
          'Simulation Höhle Platon Geist Wahrnehmung'),
      _w(
          'ursprung',
          'Geheime Versuche mit dem Geist',
          'CIA-Akten lesen und selbst testen',
          () => const GeistversucheScreen(),
          'cia stargate remote viewing gateway monroe mkultra telepathie '
              'gedankenübertragung hellsehen psychokinese telekinese kulagina '
              'swann mcmoneagle princeton pear ganzfeld zufall sowjetunion',
          'energie/spirit/Geheime Versuche mit dem Geist'),
      _w(
          'ursprung',
          'Unterdrückte Heilmethoden',
          'Neun Akten, beide Versionen',
          () => const HeilmethodenScreen(),
          'krebs tesla reich orgon rife frequenz schauberger lakhovsky gerson '
              'hoxsey priore hamer germanische medizin alternative heilkunde',
          'energie/spirit/Unterdrückte Heilmethoden'),
      _w('ursprung', 'Vergessenes Wissen', 'Bücher, Tafeln, Geräte, Sprachen',
          () => const VergessenesWissenScreen(), 'verborgen geheim alt'),
      _w('ursprung', 'Versunkene Zeiten', 'Versunkene Orte und alter Himmel',
          () => const VersunkeneZeitenScreen(), 'Atlantis Meer Steinzeit'),
      _w(
          'ursprung',
          'Verbotene Bücher',
          'Zum Lesen im Original',
          () => const VerboteneBuecherScreen(),
          'Index Zensur Bücherverbrennung'),
      _w('ursprung', 'Verlorene Bibliotheken', 'Und was gerettet wurde',
          () => const VerloreneBibliothekenScreen(), 'Alexandria Nalanda'),
      _w('ursprung', 'Keilschrift selbst lesen', 'Sieben echte Tafeln',
          () => const TafelListeScreen(), 'Sumer Babylon Tontafel'),
      _w('ursprung', 'Rätselhafte Geräte', 'Alle Erklärungen im Vergleich',
          () => const RaetselGeraeteScreen(), 'Artefakte Oopart'),
      _w('ursprung', 'Versunkene Orte', 'Die Küste durch 20.000 Jahre',
          () => const VersunkeneOrteScreen(), 'Doggerland Meeresspiegel'),
      _w('ursprung', 'Sterbende Sprachen', 'Echte Stimmen zum Anhören',
          () => const SterbendeSprachenScreen(), 'bedroht ausgestorben'),
      _w('ursprung', 'Verworfene Entdeckungen', 'Bestätigt oder verworfen?',
          () => const EntdeckungRatenScreen(), 'Ratespiel Quiz Irrtum'),
      _w('ursprung', 'Himmelswissen der Alten', 'Sterne bis 10.000 v. Chr.',
          () => const UrhimmelScreen(), 'Sternenhimmel Polarstern Präzession'),
      _w('ursprung', 'Große Fragen', 'Fünf Ebenen, und du wählst den Weg',
          () => const _FragenSeite(), 'Kaninchenbau Bewusstseins-Atlas Rätsel'),
      _w('ursprung', 'Werkzeuge', 'Klang, Wahrnehmung, Wörter, Quanten',
          () => const UrsprungToolsScreen(), 'Übungen'),
      _w('ursprung', 'Neues in Ursprung', 'Artikel, Themen und Gespräche',
          () => const WorldNewsScreen(world: WBWorld.ursprung), 'Neuigkeiten'),
      _w('ursprung', 'Deine Spurenkarte', 'Dein Weg durch die großen Fragen',
          () => const SpurenkarteScreen(), 'Notizen'),
      _w('ursprung', 'Muster der Planeten', 'Der Fünfstern der Venus',
          () => const PlanetenMusterScreen(), 'Blume der Venus Merkur Mars'),
      _w('ursprung', 'Heilkunde', 'Pflanzen, Hausmittel, Gesundheit',
          () => const HeilkundeScreen(), 'Naturheilkunde Gesundheit Medizin'),
      _w('ursprung', 'Heilpflanzen', 'Erkennen, verwechseln, anwenden',
          () => const PflanzenScreen(), 'Kräuter Lexikon Heilkräuter'),
      _w('ursprung', 'Kräuter-Jahr', 'Was du in welchem Monat sammelst',
          () => const KraeuterJahrScreen(), 'Wildkräuter sammeln Kalender'),
      _w('ursprung', 'Hausmittel', 'Beschwerden, und wann du zum Arzt gehst',
          () => const HausmittelScreen(), 'Krank Wickel Tee'),
      _w('ursprung', 'Heilkunde der Völker', 'Von Ägypten bis Australien',
          () => const TraditionenScreen(), 'Ayurveda TCM Klostermedizin'),
      _w('ursprung', 'Natürlich essen', 'Einfache Küche und Saisonkalender',
          () => const ErnaehrungScreen(), 'Ernährung Gemüse Obst'),
      _w('ursprung', 'Mein Tagesplan', 'Kleine Gewohnheiten zum Abhaken',
          () => const TagesplanScreen(), 'Gesundheit Alltag Kneipp'),
      _w('ursprung', 'Hausapotheke', 'Was du im Haus haben solltest',
          () => const HausapothekeScreen(), 'Giftnotruf Verbandszeug'),
      _w('ursprung', 'Studien zu Heilpflanzen', 'Neueste Forschungsarbeiten',
          () => const StudienScreen(), 'Europe PMC Forschung'),
      _w('ursprung', 'Naturorte', 'Wald, Meer, Moor und Höhle hören',
          () => const NaturePlacesScreen(), 'Übungen'),
      _w('ursprung', 'Draußen, jetzt', 'Wetter, Himmel und Arten bei dir',
          () => const DraussenScreen()),
      _w('ursprung', 'Gateway-Kammer', 'Geführte Meditation mit zwei Tönen',
          () => const GatewayRoomScreen(), 'Hemi-Sync Monroe'),
      _w('ursprung', 'Fernwahrnehmung', 'Verborgene Bilder erspüren',
          () => const RvTrainerScreen(), 'Remote Viewing RV-Trainer'),
      _w('ursprung', 'Artenvielfalt', 'Wo welche Tiere und Pflanzen leben',
          () => const BiodiversityScreen(), 'Tiere Lebendiger Planet'),
      _w('ursprung', 'Sternenhimmel heute', 'Sichtbare Planeten, Kalender',
          () => const NightSkyScreen(), 'Sterne Finsternis'),
      _w('ursprung', 'Naturphänomene', 'Stürme, Eis und Dürre weltweit',
          () => const NaturePhenomenaScreen(), 'Erdbeben Vulkan'),
      _w(
          'ursprung',
          'Völker der Erde',
          'Geschichten, Wörter und Wissen',
          () => const IndigenousLanguagesScreen(),
          'Naturvölker Indigene Sprachen'),
      _w('ursprung', 'Zeitleiste', 'Die Ursprünge der Menschheit',
          () => const UrsprungTimelineScreen(), 'Entdecken Alte Kulturen'),
      _w('ursprung', 'Alte Texte im Original', 'Urtext und Übersetzung',
          () => const AlteTexteScreen()),
      _w('ursprung', 'Ursprungs-Linie', 'Woher ein Wort kommt',
          () => const WortlinieScreen(), 'Etymologie Wortherkunft'),
      _w('ursprung', 'Quantenphysik', 'Doppelspalt, Tunneln und Unschärfe',
          () => const QuantenphysikScreen()),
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

class _FragenSeite extends StatelessWidget {
  const _FragenSeite();

  @override
  Widget build(BuildContext context) => WBScaffold(
        world: WBWorld.ursprung,
        appBar: AppBar(title: const Text('Ursprung')),
        body: const UrsprungResearchTab(),
      );
}
