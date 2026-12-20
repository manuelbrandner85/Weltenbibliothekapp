// Research tools as tiles, related tools are tabs of one tile.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../data/erklaert/erklaert_modell.dart';
import '../../../data/modul_intros.dart';
import '../../../services/frei/frei_links.dart';
import '../../../services/osint_history_service.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_modul_intro.dart';
import '../../../widgets/wb/wb_photo_tile.dart';
import '../../../widgets/wb/wb_tabs.dart';
import '../../research/cross_reference_screen.dart';
import '../../research/document_archive_screen.dart';
import '../../shared/erklaert/verweis_zeile.dart';
import '../conspiracy_network_screen.dart';
import '../critical_health_screen.dart';
import '../event_predictor_screen.dart';
import '../kaninchenbau/screens/investigation_board_screen.dart';
import '../power_network_mapper_screen.dart';
import '../research_archive_screen.dart';
import 'ai_detector_tool.dart';
import 'conflict_database_screen.dart';
import 'country_compare_tool.dart';
import 'crypto_tracker_tool.dart';
import 'cyber_threat_feed_screen.dart';
import 'domain_osint_tool.dart';
import 'economic_indicators_screen.dart';
import 'email_osint_tool.dart';
import 'eu_parliament_tracker_screen.dart';
import 'flight_tracker_screen.dart';
import 'frei/bildwerkstatt_tools.dart';
import 'frei/film_tool.dart';
import 'frei/frei_lesen_screens.dart';
import 'frei/freie_programme_tool.dart';
import 'frei/gestalten_tools.dart';
import 'frei/passwort_tool.dart';
import 'frei/rechner_tool.dart';
import 'gdelt_tone_screen.dart';
import 'geo_analysis_tool.dart';
import 'image_analysis_tool.dart';
import 'internet_outages_screen.dart';
import 'ip_osint_tool.dart';
import 'manipulation_analysis_screen.dart';
import 'person_osint_tool.dart';
import 'phone_osint_tool.dart';
import 'power_network_explorer_screen.dart';
import 'prediction_markets_screen.dart';
import 'propaganda_compare_screen.dart';
import 'study_analyst_screen.dart';
import 'travel_advisories_screen.dart';
import 'version_watcher_screen.dart';
import 'world_event_radar_screen.dart';
import '../../../widgets/restriction_gate.dart';

const _ink = Colors.white;
const _inkSoft = Color(0xFFC4BCBC);
const _accent = Color(0xFF1970FF);

/// One tool: a tab of a tile. [id] is also the key of its search history.
class MaterieTool {
  const MaterieTool(this.id, this.name, this.help, this.build);

  final String id;
  final String name;
  final String help;
  final Widget Function(String? query) build;
}

class MaterieToolTile {
  const MaterieToolTile(
      this.photo, this.icon, this.label, this.sub, this.tools);

  /// Name in assets/images/tools, without the world.
  final String photo;
  final IconData icon;
  final String label;
  final String sub;
  final List<MaterieTool> tools;
}

// Sorted by the question someone has, everyday questions first.
final kMaterieTools = <MaterieToolTile>[
  MaterieToolTile(
    'manipulation',
    Icons.image_search_rounded,
    'Ist dieses Bild echt?',
    'Bild prüfen: bearbeitet, alt oder woher?',
    [
      MaterieTool(
        'manipulation',
        'Bearbeitet?',
        'Wähle ein Bild vom Gerät. Geprüft wird, ob Spuren von Bearbeitung '
            'zu finden sind.',
        (_) => const ManipulationAnalysisScreen(),
      ),
      MaterieTool(
        'bild',
        'Herkunft',
        'Füge die Adresse eines Bildes aus dem Internet ein. Du siehst die '
            'Bilddaten und kannst suchen, wo das Bild sonst noch vorkommt.',
        (q) => ImageAnalysisTool(query: q),
      ),
    ],
  ),
  MaterieToolTile(
    'faelle',
    Icons.fact_check,
    'Stimmt diese Behauptung?',
    'In zwölf Quellen zugleich suchen, Originale in Archiven lesen',
    [
      MaterieTool(
        'quervergleich',
        'Quervergleich',
        'Sucht ein Thema gleichzeitig in zwölf offenen Quellen, zum Beispiel '
            'in Wikipedia, Wikidata, Studien, Nachrichten und im Internet '
            'Archive. So siehst du, wer darüber schreibt und wer nicht. '
            'Viele Treffer sind noch kein Beweis.',
        (q) => CrossReferenceScreen(query: q),
      ),
      MaterieTool(
        'archive',
        'Archive',
        'Führt zu Archiven, in denen Originale liegen: Bundesarchiv, '
            'Stasi-Unterlagen, FragDenStaat, CIA, FBI und viele mehr. Unter '
            '„Dokumente“ liegen PDFs, die Leser hinzugefügt haben. Was du '
            'dort hochlädst, können auch andere lesen.',
        (_) => const DocumentArchiveScreen(),
      ),
    ],
  ),
  MaterieToolTile(
    'netz',
    Icons.hub_rounded,
    'Wer steckt dahinter?',
    'Verflechtungen, Macht-Netz, Sanktionen, Leaks, Pinnwand',
    [
      MaterieTool(
        'netz',
        'Netz',
        'Zeigt Verbindungen zwischen Personen, Firmen und Gruppen als Netz. '
            'Gib einen Namen ein und tippe auf einen Punkt, um weiterzugehen. '
            'Die Daten kommen aus Wikidata.',
        (q) => ConspiracyNetworkScreen(roomId: 'materie-recherche', query: q),
      ),
      MaterieTool(
        'machtnetz',
        'Macht-Netz',
        'Zeigt bekannte Firmen, Banken, Behörden und Bündnisse und was sie '
            'verbindet: Eigentum, Mitgliedschaft, Leitung. Alle Verbindungen '
            'kommen aus Wikidata. Fehlt eine Linie, steht sie dort nicht; das '
            'heißt nicht, dass es keine Verbindung gibt.',
        (_) => const PowerNetworkMapperScreen(),
      ),
      MaterieTool(
        'power_network',
        'Sanktionen & Leaks',
        'Durchsucht mit einer Eingabe drei Quellen: die Sanktionsliste der UN, '
            'die Offshore-Leaks der ICIJ und LittleSis. Treffer kannst du dir '
            'merken. Ein Treffer allein ist kein Beweis für ein Vergehen.',
        (q) => PowerNetworkExplorerScreen(query: q),
      ),
      MaterieTool(
        'pinnwand',
        'Pinnwand',
        'Hefte Personen, Orte und Dokumente an deine eigene Wand und verbinde '
            'sie mit Linien. Das Ergebnis kannst du speichern und als Bild '
            'teilen.',
        (_) => const InvestigationBoardScreen(),
      ),
    ],
  ),
  MaterieToolTile(
    'ereignisse',
    Icons.public_rounded,
    'Was passiert gerade?',
    'Weltlage: Natur, Konflikte, Flüge, Ausfälle, Angriffe',
    [
      MaterieTool(
        'ereignisse',
        'Natur',
        'Erdbeben, Unwetter, Vulkane und andere Ereignisse, die gerade '
            'gemeldet werden.',
        (_) => const WorldEventRadarScreen(),
      ),
      MaterieTool(
        'konflikte',
        'Konflikte',
        'Aktuelle Meldungen zu Konflikten, nach Land sortiert. Die Quelle '
            'steht über der Liste.',
        (_) => const ConflictDatabaseScreen(),
      ),
      MaterieTool(
        'fluege',
        'Flüge',
        'Zeigt Flugzeuge, die gerade in der Luft sind. Quelle: OpenSky.',
        (_) => const FlightTrackerScreen(),
      ),
      MaterieTool(
        'ausfaelle',
        'Ausfälle',
        'Zeigt, in welchen Ländern das Internet zuletzt gestört oder '
            'gesperrt war.',
        (_) => const InternetOutagesScreen(),
      ),
      MaterieTool(
        'cyber',
        'Angriffe',
        'Firmen, die zuletzt erpresst wurden, und Server, die für Angriffe '
            'genutzt werden.',
        (_) => const CyberThreatFeedScreen(),
      ),
    ],
  ),
  MaterieToolTile(
    'medien',
    Icons.newspaper,
    'Kann ich diesem Text trauen?',
    'Medien prüfen: Tonfall, Wortwahl, KI-Texte',
    [
      MaterieTool(
        'medien',
        'Tonfall',
        'Zeigt, ob die Weltpresse über ein Thema eher freundlich oder eher '
            'ablehnend schreibt, und listet die Artikel dazu. Quelle: GDELT.',
        (q) => GdeltToneScreen(query: q),
      ),
      MaterieTool(
        'propaganda',
        'Texte vergleichen',
        'Füge einen oder zwei Texte zum selben Thema ein. Die KI zeigt, mit '
            'welchen sprachlichen Mitteln sie arbeiten, und belegt das mit '
            'Stellen aus dem Text.',
        (_) => const PropagandaCompareScreen(),
      ),
      MaterieTool(
        'ki_detektor',
        'KI-Text erkennen',
        'Schätzt, ob ein Text von einer KI stammt. Das Ergebnis ist ein '
            'Hinweis, kein Beweis.',
        (_) => const AiDetectorTool(),
      ),
    ],
  ),
  MaterieToolTile(
    'studien',
    Icons.biotech_rounded,
    'Was sagt die Forschung?',
    'Studien und gemeldete Nebenwirkungen',
    [
      MaterieTool(
        'studien',
        'Studien',
        'Sucht Studien in PubMed und Semantic Scholar. Die KI fasst eine '
            'Studie auf Wunsch kurz zusammen. Gemerkte Studien bleiben in '
            'deiner Literaturliste.',
        (q) => StudyAnalystScreen(query: q),
      ),
      MaterieTool(
        'freie_studien',
        'Ganz lesbar',
        'Sucht bei OpenAlex nach Studien, die du kostenlos im ganzen Wortlaut '
            'lesen kannst. Die meisten sind auf Englisch, deshalb finden '
            'englische Wörter mehr.',
        (_) => const ResearchArchiveScreen(roomId: 'recherche'),
      ),
      MaterieTool(
        'frei_studien',
        'Offene Zeitschriften',
        'Sucht in offenen Fachzeitschriften (DOAJ) und bei Vorabdrucken '
            '(arXiv). Alles darfst du ganz und kostenlos lesen.',
        (q) => FreieStudienTool(query: q),
      ),
      MaterieTool(
        'gesundheit',
        'Arzneimittel',
        'Zeigt, welche Nebenwirkungen der US-Behörde FDA gemeldet wurden, '
            'welche Studien zurückgezogen sind und wo Zahlungen von '
            'Herstellern an Ärzte stehen. Eine Meldung beweist noch nicht, '
            'dass das Mittel schuld war. Setz nichts ab, ohne mit einer '
            'Ärztin oder einem Arzt zu sprechen.',
        (_) => const CriticalHealthScreen(),
      ),
    ],
  ),
  MaterieToolTile(
    'personen',
    Icons.person_search_rounded,
    'Wer ist das?',
    'Person oder Telefonnummer nachschlagen',
    [
      MaterieTool(
        'personen',
        'Person',
        'Sucht Menschen des öffentlichen Lebens in Wikipedia.',
        (q) => PersonOsintTool(query: q),
      ),
      MaterieTool(
        'telefon',
        'Telefon',
        'Zeigt zu einer Nummer das Land und die Art des Anschlusses. Wem sie '
            'gehört, lässt sich nicht abfragen.',
        (q) => PhoneOsintTool(query: q),
      ),
    ],
  ),
  MaterieToolTile(
    'domain',
    Icons.language_rounded,
    'Was steckt hinter dieser Adresse?',
    'Webseite, Server, frühere Fassungen, Krypto-Adresse',
    [
      MaterieTool(
        'domain',
        'Adresse',
        'Zeigt, wann eine Internet-Adresse angemeldet wurde, bei wem und '
            'welche Server sie nutzt.',
        (q) => DomainOsintTool(query: q),
      ),
      MaterieTool(
        'ip',
        'Standort',
        'Zeigt zu einer IP-Adresse oder Webseite das Land, die Stadt und den '
            'Anbieter. Der Ort ist ungefähr.',
        (q) => IpOsintTool(query: q),
      ),
      MaterieTool(
        'versionen',
        'Frühere Fassungen',
        'Vergleicht zwei Fassungen einer Webseite aus dem Internet-Archiv. So '
            'siehst du, was geändert oder gelöscht wurde.',
        (q) => VersionWatcherScreen(query: q),
      ),
      MaterieTool(
        'krypto',
        'Krypto',
        'Zeigt zu einer Bitcoin- oder Ethereum-Adresse das Guthaben und die '
            'Bewegungen.',
        (q) => CryptoTrackerTool(query: q),
      ),
    ],
  ),
  MaterieToolTile(
    'cyber',
    Icons.security_rounded,
    'Sind meine Daten sicher?',
    'Passwort und E-Mail in Datenlecks suchen',
    [
      MaterieTool(
        'passwort',
        'Passwort',
        'Prüft, ob ein Passwort in einem bekannten Datenleck steckt. Das '
            'Passwort verlässt dein Handy nicht: Abgefragt werden nur fünf '
            'Zeichen eines daraus berechneten Prüfwerts.',
        (_) => const PasswortTool(),
      ),
      MaterieTool(
        'email',
        'E-Mail',
        'Prüft, ob eine E-Mail-Adresse in bekannten Datenlecks auftaucht.',
        (q) => EmailOsintTool(query: q),
      ),
    ],
  ),
  MaterieToolTile(
    'prognosen',
    Icons.insights,
    'Was könnte als Nächstes kommen?',
    'Vorhersagen mit echten Zahlen, Prognosen',
    [
      MaterieTool(
        'vorhersage',
        'Ereignis-Vorhersage',
        'Rechnet aus echten Messreihen aus, wie wahrscheinlich starke '
            'Erdbeben sind, und zeigt die Vorhersage für Sonnenstürme. Dazu '
            'offene Fragen, bei denen du mittippen kannst. Niemand kann die '
            'Zukunft sicher kennen; es sind Wahrscheinlichkeiten.',
        (_) => const EventPredictorScreen(),
      ),
      MaterieTool(
        'prognosen',
        'Prognosen',
        'Zeigt, für wie wahrscheinlich Menschen ein Ereignis halten, die Geld '
            'darauf setzen. Quelle: Polymarket. Hier kannst du nur lesen, '
            'nicht wetten.',
        (_) => const PredictionMarketsScreen(),
      ),
    ],
  ),
  MaterieToolTile(
    'laender',
    Icons.flag_rounded,
    'Was ist das für ein Land oder Ort?',
    'Länder, Wirtschaft, Reise, Lage, Seekabel',
    [
      MaterieTool(
        'laender',
        'Vergleich',
        'Stellt zwei Länder nebeneinander: Bevölkerung, Fläche, Sprachen und '
            'Verteilung des Einkommens.',
        (_) => const CountryCompareTool(),
      ),
      MaterieTool(
        'wirtschaft',
        'Wirtschaft',
        'Zeigt, wie sich Preise, Wirtschaftsleistung und Arbeitslosigkeit '
            'über die Jahre entwickelt haben.',
        (_) => const EconomicIndicatorsScreen(),
      ),
      MaterieTool(
        'reise',
        'Reisewarnungen',
        'Zeigt, wie sicher Reisen in ein Land gerade eingestuft werden.',
        (_) => const TravelAdvisoriesScreen(),
      ),
      MaterieTool(
        'geo',
        'Ort prüfen',
        'Gib einen Ort oder Koordinaten ein. Du bekommst die Lage und kannst '
            'sie auf der Karte öffnen.',
        (q) => GeoAnalysisTool(query: q),
      ),
      MaterieTool(
        'seekabel',
        'Seekabel',
        'Karte der Kabel am Meeresgrund, über die fast der gesamte '
            'Datenverkehr zwischen den Kontinenten läuft.',
        (_) => const MaterieWebSeite(
          'Seekabel',
          'https://www.submarinecablemap.com',
        ),
      ),
    ],
  ),
  MaterieToolTile(
    'eu_parlament',
    Icons.how_to_vote_rounded,
    'Wer hat wie abgestimmt?',
    'Abstimmungen im EU-Parlament',
    [
      MaterieTool(
        'eu_parlament',
        'EU-Parlament',
        'Zeigt Abstimmungen im Europäischen Parlament und die Abgeordneten. '
            'Stimm selbst ab und sieh, wer so denkt wie du.',
        (_) => const EuParliamentTrackerScreen(),
      ),
    ],
  ),
  MaterieToolTile(
    'frei_lesen',
    Icons.menu_book_rounded,
    'Wo kann ich das frei lesen?',
    'Bücher, Artikel und PDFs, legal und kostenlos',
    [
      MaterieTool(
        'frei_artikel',
        'Artikel frei',
        'Füge den Link oder die DOI eines Artikels ein. Du bekommst eine '
            'freie, erlaubte Fassung, falls es eine gibt, oder eine '
            'gespeicherte Kopie im Internet-Archiv. Bezahlschranken werden '
            'nicht umgangen.',
        (q) => ArtikelFreiTool(query: q),
      ),
      MaterieTool(
        'frei_buecher',
        'Bücher',
        'Sucht ganze Bücher, die frei sind oder kostenlos ausgeliehen werden '
            'dürfen: Project Gutenberg, Open Library und Internet Archive.',
        (q) => FreieBuecherTool(query: q),
      ),
      MaterieTool(
        'frei_pdf',
        'PDFs',
        'Zeigt nur Bücher und Studien, die du direkt und erlaubt als PDF '
            'laden kannst.',
        (q) => FreiePdfTool(query: q),
      ),
    ],
  ),
  MaterieToolTile(
    'freie_kultur',
    Icons.movie_filter_outlined,
    'Wo kann ich das sehen oder hören?',
    'Filme, Hörbücher und das Internet Archive',
    [
      MaterieTool(
        'filme',
        'Wo läuft das?',
        'Gib einen Film oder eine Serie ein. Du siehst Streamingdienste laut '
            'Wikidata, die Mediatheken von ARD, ZDF und arte und alte Filme, '
            'die frei im Internet Archive liegen.',
        (q) => FilmFinderTool(query: q),
      ),
      MaterieTool(
        'hoerbuecher',
        'Hörbücher',
        'Gemeinfreie Bücher, von Freiwilligen vorgelesen, von LibriVox und '
            'aus dem Internet Archive.',
        (q) => HoerbuecherTool(query: q),
      ),
      MaterieTool(
        'archiv',
        'Internet Archive',
        'Durchsucht Texte, Filme und Tonaufnahmen im Internet Archive.',
        (q) => ArchivSucheTool(query: q),
      ),
    ],
  ),
  MaterieToolTile(
    'rechnen',
    Icons.calculate_outlined,
    'Wie viel ist das?',
    'Rechnen: Aufgaben, Prozente, Einheiten',
    [
      MaterieTool(
        'rechner',
        'Rechner',
        'Schreib eine Aufgabe wie „19 % von 249“ oder „5 km in Meilen“. '
            'Der Rechner arbeitet auf deinem Handy, ohne Internet.',
        (q) => RechnerTool(query: q),
      ),
    ],
  ),
  MaterieToolTile(
    'bildwerkstatt',
    Icons.tune_rounded,
    'Wie ändere ich dieses Bild?',
    'Bearbeiten, verkleinern, freistellen, wegmalen',
    [
      MaterieTool(
        'bild_bearbeiten',
        'Bearbeiten',
        'Helligkeit, Kontrast, Farben, Filter, Drehen und Zuschneiden. Das '
            'Foto bleibt auf deinem Handy.',
        (_) => const BildBearbeitenTool(),
      ),
      MaterieTool(
        'bild_verkleinern',
        'Verkleinern',
        'Macht Fotos kleiner. Du siehst vorher, wie groß die Datei wird.',
        (_) => const BildVerkleinernTool(),
      ),
      MaterieTool(
        'freistellen',
        'Freistellen',
        'Entfernt einen ruhigen Hintergrund wie eine Wand oder den Himmel. '
            'Tippe auf Reste, um sie auch zu entfernen.',
        (_) => const FreistellenTool(),
      ),
      MaterieTool(
        'wegmalen',
        'Wegmalen',
        'Male über etwas Störendes. Die Stelle wird aus der Umgebung '
            'aufgefüllt.',
        (_) => const WegmalenTool(),
      ),
    ],
  ),
  MaterieToolTile(
    'gestalten',
    Icons.image_outlined,
    'Wie zeige ich etwas schön?',
    'Gestalten: Code als Bild, Mockups',
    [
      MaterieTool(
        'code_bild',
        'Code als Bild',
        'Macht aus Programmcode ein schönes Bild zum Teilen.',
        (_) => const CodeBildTool(),
      ),
      MaterieTool(
        'mockup',
        'Mockup',
        'Setzt einen Screenshot oder ein Foto in ein Handy, einen Laptop, '
            'einen Bilderrahmen oder als Poster an die Wand.',
        (_) => const MockupTool(),
      ),
    ],
  ),
  MaterieToolTile(
    'programme',
    Icons.apps_rounded,
    'Gibt es das auch kostenlos?',
    'Freie Programme statt bekannter mit Abo',
    [
      MaterieTool(
        'freie_programme',
        'Freie Programme',
        'Gib ein Programm ein, das du kennst. Du bekommst freie Alternativen '
            'ohne Abo, mit offenem Quelltext.',
        (q) => FreieProgrammeTool(query: q),
      ),
    ],
  ),
];

/// Background to a tool, shown under "So geht's".
const toolHintergrund = <String, List<Verweis>>{
  'netz': [Verweis('Netzwerke der Macht', 'erklaert', 'netzwerke')],
  'power_network': [Verweis('Netzwerke der Macht', 'erklaert', 'netzwerke')],
  'medien': [
    Verweis(
        'Wem gehören Zeitungen und Sender?', 'erklaert', 'netzwerke/medien'),
    Verweis('Woher die Nachrichten kommen', 'erklaert', 'netzwerke/agenturen'),
  ],
  'propaganda': [
    Verweis('Große Reden im Wortlaut', 'erklaert', 'reden'),
    Verweis('Feindbilder und alte Karten', 'erklaert', 'weltpolitik/feindbild'),
  ],
  'gesundheit': [Verweis('Akte: Arzneimittel', 'akte', 'pharma')],
  'ki_detektor': [
    Verweis('Wie Maschinen sehen lernen', 'erklaert', 'wissenschaft/sehen'),
  ],
  'wirtschaft': [Verweis('Geld einfach verstehen', 'erklaert', 'geld')],
  'krypto': [Verweis('Geld einfach verstehen', 'erklaert', 'geld')],
  'prognosen': [Verweis('Geld einfach verstehen', 'erklaert', 'geld')],
  'laender': [Verweis('Weltpolitik verstehen', 'erklaert', 'weltpolitik')],
  'konflikte': [Verweis('Weltpolitik verstehen', 'erklaert', 'weltpolitik')],
  'ereignisse': [
    Verweis('Das Magnetfeld und die wandernden Pole', 'erklaert',
        'wissenschaft/magnetfeld'),
  ],
  'archive': [
    Verweis('Zeitleiste der Enthüllungen', 'werkzeug',
        'materie/Zeitleiste der Enthüllungen'),
  ],
};

/// Opens the tile that holds the tool [id] on that tab.
void openMaterieTool(BuildContext context, String id, {String? query}) {
  final tile = kMaterieTools.firstWhere((t) => t.tools.any((x) => x.id == id));
  Navigator.push<void>(
    context,
    MaterialPageRoute(
      builder: (_) => MaterieToolHost(tile: tile, tool: id, query: query),
    ),
  );
}

/// Frame around an opened tool: tabs for related tools and "So geht's".
class MaterieToolHost extends StatefulWidget {
  const MaterieToolHost({
    super.key,
    required this.tile,
    this.tool,
    this.query,
    this.world = WBWorld.materie,
  });

  final MaterieToolTile tile;

  /// World whose colours the tabs use; the tool pages of Vorhang and
  /// Ursprung open in the same frame.
  final WBWorld world;
  final String? tool;
  final String? query;

  @override
  State<MaterieToolHost> createState() => _MaterieToolHostState();
}

class _MaterieToolHostState extends State<MaterieToolHost> {
  late MaterieTool _tool = widget.tile.tools.firstWhere(
    (t) => t.id == widget.tool,
    orElse: () => widget.tile.tools.first,
  );

  /// Pages opened so far. In Materie they stay alive, so a typed word and its
  /// results are still there when someone comes back from a neighbouring tab.
  /// The tools of Vorhang and Ursprung play sound that has to stop when they
  /// are left, so there only the open page exists.
  final _screens = <String, Widget>{};

  bool get _keep => widget.world == WBWorld.materie;

  @override
  void initState() {
    super.initState();
    _screens[_tool.id] = _tool.build(widget.query);
    WbModulIntro.showAfterFrame(
      context,
      modulIntroToolId(widget.world.name, widget.tile.tools.first.id),
    );
  }

  void _select(MaterieTool tool) {
    if (tool == _tool) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _tool = tool;
      if (!_keep) _screens.clear();
      // A topic also fits the neighbouring tools of the network tile.
      _screens[tool.id] ??=
          tool.build(widget.tile.photo == 'netz' ? widget.query : null);
    });
  }

  void _help() => showModalBottomSheet<void>(
        context: context,
        backgroundColor: const Color(0xFF121315),
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tool.name,
                  style: const TextStyle(
                      color: _ink, fontSize: 20, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                Text(
                  _tool.help,
                  style:
                      const TextStyle(color: _ink, fontSize: 16, height: 1.5),
                ),
                if (toolHintergrund[_tool.id] case final v?) ...[
                  const SizedBox(height: 12),
                  VerweisListe(v, titel: 'Zum Verstehen'),
                ],
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    // With the keyboard open the tool needs the whole height.
    final bar = MediaQuery.viewInsetsOf(context).bottom == 0;
    return Material(
      color: const Color(0xFF070808),
      child: Column(
        children: [
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: bar,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  for (final e in _screens.entries)
                    Offstage(
                      key: ValueKey(e.key),
                      offstage: e.key != _tool.id,
                      child: TickerMode(
                        enabled: e.key == _tool.id,
                        child: e.value,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (bar)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: widget.tile.tools.length < 2
                          ? const SizedBox()
                          : WBTabs(
                              world: widget.world,
                              labels: [
                                for (final t in widget.tile.tools) t.name,
                              ],
                              selected: widget.tile.tools.indexOf(_tool),
                              onSelected: (i) => _select(widget.tile.tools[i]),
                            ),
                    ),
                    IconButton(
                      tooltip: "So geht's",
                      icon: const Icon(Icons.help_outline, color: _inkSoft),
                      onPressed: _help,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class OsintToolsHub extends StatelessWidget {
  const OsintToolsHub({super.key});

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'research_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.materie,
      backgroundColor: const Color(0xFF070808),
      appBar: WBGlassAppBar(
        world: WBWorld.materie,
        title: 'Werkzeuge',
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded, color: _accent),
            tooltip: 'Deine letzten Suchen',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                  builder: (_) => const MaterieToolHistoryScreen()),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Text(
                'Such dir die Frage aus, die zu dir passt. Für alles zu einem '
                'Thema auf einmal nimm die Recherche.',
                style: TextStyle(color: _inkSoft, fontSize: 14, height: 1.4),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            sliver: SliverList.builder(
              itemCount: kMaterieTools.length,
              itemBuilder: (context, i) {
                final t = kMaterieTools[i];
                return WBPhotoRow(
                  photo: wbToolPhoto('materie_${t.photo}'),
                  icon: t.icon,
                  label: t.label,
                  sub: t.sub,
                  onTap: () => openMaterieTool(context, t.tools.first.id),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Last searches of all tools, newest first, starred ones on top.
class MaterieToolHistoryScreen extends StatefulWidget {
  const MaterieToolHistoryScreen({super.key});

  @override
  State<MaterieToolHistoryScreen> createState() =>
      _MaterieToolHistoryScreenState();
}

class _PastSearch {
  const _PastSearch(this.tool, this.entry);
  final MaterieTool tool;
  final OsintHistoryEntry entry;
}

class _MaterieToolHistoryScreenState extends State<MaterieToolHistoryScreen> {
  List<_PastSearch>? _entries;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = <_PastSearch>[
      for (final tile in kMaterieTools)
        for (final tool in tile.tools)
          for (final e in await OsintHistoryService.instance.list(tool.id))
            _PastSearch(tool, e),
    ]..sort((a, b) => a.entry.starred != b.entry.starred
        ? (a.entry.starred ? -1 : 1)
        : b.entry.timestamp.compareTo(a.entry.timestamp));
    if (mounted) setState(() => _entries = all);
  }

  Future<void> _clear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        title: const Text('Alle Suchen löschen?'),
        content: const Text('Auch die mit Stern werden gelöscht.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    for (final id in {for (final e in _entries!) e.tool.id}) {
      await OsintHistoryService.instance.clear(id);
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    return WBScaffold(
      world: WBWorld.materie,
      backgroundColor: const Color(0xFF070808),
      appBar: WBGlassAppBar(
        world: WBWorld.materie,
        title: 'Letzte Suchen',
        actions: [
          if (entries != null && entries.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined, color: _accent),
              tooltip: 'Alle löschen',
              onPressed: _clear,
            ),
        ],
      ),
      body: entries == null
          ? const SizedBox()
          : entries.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Hier stehen deine Suchen, sobald du ein Werkzeug '
                      'benutzt hast. Sie bleiben auf diesem Gerät.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _ink, fontSize: 16, height: 1.45),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: entries.length,
                  itemBuilder: (_, i) {
                    final e = entries[i];
                    return ListTile(
                      title: Text(
                        e.entry.query,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: _ink, fontSize: 16),
                      ),
                      subtitle: Text(e.tool.name,
                          style: const TextStyle(color: _inkSoft)),
                      trailing: IconButton(
                        tooltip:
                            e.entry.starred ? 'Stern entfernen' : 'Oben halten',
                        icon: Icon(
                          e.entry.starred
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: e.entry.starred ? Colors.amber : _inkSoft,
                        ),
                        onPressed: () async {
                          await OsintHistoryService.instance
                              .toggleStar(e.tool.id, e.entry.query);
                          await _load();
                        },
                      ),
                      onTap: () => openMaterieTool(context, e.tool.id,
                          query: e.entry.query),
                      onLongPress: () {
                        Clipboard.setData(ClipboardData(text: e.entry.query));
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Kopiert')));
                      },
                    );
                  },
                ),
    );
  }
}

/// A public web page shown inside the app.
class MaterieWebSeite extends StatefulWidget {
  const MaterieWebSeite(this.title, this.url, {super.key, this.nurHosts});
  final String title;
  final String url;

  /// When set, only https pages of these hosts (and their subdomains) open
  /// here; other links go to the system browser. Used for links that come
  /// from third-party answers.
  final Set<String>? nurHosts;

  @override
  State<MaterieWebSeite> createState() => _MaterieWebSeiteState();
}

class _MaterieWebSeiteState extends State<MaterieWebSeite> {
  late final WebViewController _ctrl;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _ctrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (r) {
          final hosts = widget.nurHosts;
          if (hosts == null) return NavigationDecision.navigate;
          if (hostErlaubt(r.url, hosts)) return NavigationDecision.navigate;
          // Frames of other sites may load only over https; main pages of
          // other sites open outside, other schemes never.
          if (!r.isMainFrame) {
            return r.url.startsWith('https://')
                ? NavigationDecision.navigate
                : NavigationDecision.prevent;
          }
          if (externErlaubt(r.url)) {
            launchUrl(Uri.parse(r.url), mode: LaunchMode.externalApplication)
                .catchError((Object _) => false);
          }
          return NavigationDecision.prevent;
        },
        onPageFinished: (_) {
          if (mounted) setState(() => _loading = false);
        },
        onWebResourceError: (e) {
          if (mounted && e.isForMainFrame != false) {
            setState(() {
              _loading = false;
              _failed = true;
            });
          }
        },
      ))
      ..loadRequest(Uri.parse(widget.url));
  }

  void _reload() {
    setState(() {
      _loading = true;
      _failed = false;
    });
    _ctrl.loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.materie,
      backgroundColor: const Color(0xFF070808),
      appBar: WBGlassAppBar(
        world: WBWorld.materie,
        title: widget.title,
        actions: [
          IconButton(
            tooltip: 'Neu laden',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _reload,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: _loading
              ? const LinearProgressIndicator(minHeight: 3, color: _accent)
              : const SizedBox(height: 3),
        ),
      ),
      body: _failed
          ? Center(
              child: TextButton(
                onPressed: _reload,
                child: const Text(
                    'Die Seite ist gerade nicht erreichbar. Noch einmal versuchen'),
              ),
            )
          : WebViewWidget(controller: _ctrl),
    );
  }
}
