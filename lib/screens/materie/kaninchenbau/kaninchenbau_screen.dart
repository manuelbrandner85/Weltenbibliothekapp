/// Recherche zu einem Thema: Startseite, Ladeansicht und Ergebnis.
library;

import 'package:weltenbibliothek/config/meldungsfarben.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:math' as math;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';

import '../../../utils/kaninchenbau_markdown_export.dart'; // 📄 C1
import '../../../services/wissensraum/kb_spurbaum.dart';
import '../../wissensraum/kb_spuren_screen.dart';
import '../recherche_tief/tiefer_graben_screen.dart';
import '../tools/gdelt_tone_screen.dart';
import '../tools/osint_tools_hub.dart';
import '../tools/power_network_explorer_screen.dart';
import '../tools/study_analyst_screen.dart';
import 'cards/abgeordnete_card.dart';
import 'cards/abstimmungen_card.dart';
import 'cards/academic_card.dart';
import 'cards/ai_insight_card.dart';
import 'cards/aleph_card.dart';
import 'cards/annotations_card.dart';
import 'cards/archiv_verlauf_card.dart';
import 'cards/companies_card.dart';
import 'cards/core_card.dart';
import 'cards/deep_research_card.dart';
import 'cards/documents_card.dart';
import 'cards/eu_abgeordnete_card.dart';
import 'cards/eu_votes_card.dart';
import 'cards/fact_check_card.dart';
import 'cards/global_impact_card.dart';
import 'cards/identity_card.dart';
import 'cards/key_persons_card.dart';
import 'cards/lobbying_card.dart';
import 'cards/media_compass_card.dart';
import 'cards/money_flow_card.dart';
import 'cards/nebentaetigkeiten_card.dart';
import 'cards/network_card.dart';
import 'cards/offshore_card.dart';
import 'cards/power_relations_card.dart';
import 'cards/propaganda_card.dart';
import 'cards/pubmed_card.dart';
import 'cards/rabbit_hole_paths_card.dart';
import 'cards/related_paths_card.dart';
import 'cards/rss_mentions_card.dart';
import 'cards/sanctions_card.dart';
import 'cards/semantic_papers_card.dart';
import 'cards/sherlock_card.dart';
import 'cards/skandale_card.dart';
import 'cards/sources_card.dart';
import 'cards/statistik_card.dart';
import 'cards/ted_card.dart';
import 'cards/timeline_card.dart';
import 'cards/wayback_card.dart';
// ── Mindblow-Tier (18 Tiefenquellen) ──
import 'cards/usaspending_card.dart';
import 'cards/worldbank_card.dart';
import 'cards/openownership_card.dart';
import 'cards/openspending_card.dart';
import 'cards/courtlistener_card.dart';
import 'cards/muckrock_card.dart';
import 'cards/hudoc_card.dart';
import 'cards/eucuria_card.dart';
import 'cards/opensecrets_card.dart';
import 'cards/fec_card.dart';
import 'cards/littlesis_card.dart';
import 'cards/everypolitician_card.dart';
import 'cards/documentcloud_card.dart';
import 'cards/wikileaks_card.dart';
import 'cards/ciacrest_card.dart';
import 'cards/snowden_card.dart';
import 'cards/oc_network_card.dart';
import 'cards/corpwatch_card.dart';
import 'services/kb_history_service.dart';
import 'services/osint_apis.dart';
import '../../../widgets/wb/wb_back_home.dart';
import 'services/saved_threads_service.dart';
import 'models/kb_sources.dart';
import 'models/thread.dart';
import 'services/kaninchenbau_service.dart';
import 'services/kb_result.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'widgets/breadcrumb_bar.dart';
import 'widgets/cinematic_intro.dart';
import '../../../widgets/cinematic/cinematic_post_process.dart';
import '../../../widgets/cinematic/cinematic_settings.dart';
import 'widgets/kb_design.dart';
import 'widgets/kb_result_list.dart';
import 'widgets/kb_shaft.dart';
import 'widgets/kb_source_group.dart';
import 'widgets/rote_faden_line.dart';
import 'widgets/virgil_orb.dart';
import 'widgets/virgil_panel.dart';
import 'widgets/youtube_card.dart';
import '../../../widgets/restriction_gate.dart';

class KaninchenbauScreen extends StatefulWidget {
  final String? initialTopic;

  /// Shown inside the research tab, not as a page of its own.
  final bool embedded;

  /// Saved trail to dig on (item 30); [initialTopic] is a step of it.
  final KbSpur? spur;
  const KaninchenbauScreen({
    super.key,
    this.initialTopic,
    this.embedded = false,
    this.spur,
  });

  @override
  State<KaninchenbauScreen> createState() => _KaninchenbauScreenState();
}

/// One counter chip in the dossier summary (replaces a Dart record type).
class _DossierItem {
  final String label;
  final int count;
  final IconData icon;
  const _DossierItem(this.label, this.count, this.icon);
}

class _KaninchenbauScreenState extends State<KaninchenbauScreen> {
  final _service = KaninchenbauService();
  final _osint = OsintApis.instance;
  final _saved = SavedThreadsService.instance;
  final _scroll = ScrollController();
  final List<_ThreadState> _stack = [];
  final Set<String> _savedTopics = {};
  bool _virgilOpen = false;

  // Item 30: every branch of the dig, with sources per step.
  KbSpur? _spur;

  @override
  void initState() {
    super.initState();
    _spur = widget.spur;
    KbCinemaSettings.instance.load(); // Cinema-Qualitaet laden (persistent)
    if (widget.initialTopic != null && widget.initialTopic!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openThread(widget.initialTopic!);
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _openThread(String topic) async {
    final t = topic.trim();
    if (t.isEmpty) return;

    // G — im Verlauf speichern
    KbHistoryService.addTopic(t);

    // Item 30: remember the step in the trail tree.
    _spurSchritt(t);

    final state = _ThreadState(topic: t);
    setState(() => _stack.add(state));

    if (_scroll.hasClients) _scroll.jumpTo(0);

    // B — Ladeoverlay nach max. 3 s ausblenden (Fallback)
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && !state.disposed) {
        setState(() => state.showLoadingOverlay = false);
      }
    });

    _loadCards(state);
  }

  Future<void> _loadIdentity(_ThreadState s) async {
    Map<String, dynamic>? data;
    var failed = false;
    try {
      data = await _service.fetchIdentity(s.topic);
    } catch (e) {
      debugPrint('Identität: $e');
      failed = true;
    }
    if (!mounted || s.disposed) return;
    setState(() {
      s.identityData = data;
      s.identityFailed = failed;
      s.identityLoading = false;
    });
  }

  void _retryIdentity(_ThreadState s) {
    setState(() => s.identityLoading = true);
    _loadIdentity(s);
  }

  Future<void> _loadNetwork(_ThreadState s) async {
    final graph = await _service.fetchNetworkGraph(s.topic);
    if (!mounted || s.disposed) return;
    setState(() {
      s.networkBase = graph;
      _applyNetworkEdges(s);
      s.networkLoading = false;
    });
  }

  /// Wikidata-Netzwerk vom Server und Beteiligungen laut GLEIF und Wikidata
  /// kommen zum Netzwerk dazu, sobald sie da sind. Aufruf in setState.
  void _applyNetworkEdges(_ThreadState s) {
    final base = s.networkBase;
    if (base == null) return;
    final graph = KaninchenbauService.withEdges(
      base,
      [...s.wikidataEdges, ...s.openOwnership],
      s.topic,
    );
    s.networkNodes = graph.nodes;
    s.networkEdges = graph.edges;
    s.networkFailed = graph.failed;
  }

  void _retryNetwork(_ThreadState s) {
    setState(() => s.networkLoading = true);
    _loadNetwork(s);
  }

  Future<void> _loadCards(_ThreadState s) async {
    // Identity — sobald geladen, Overlay nach kurzer Transition ausblenden
    _loadIdentity(s).then((_) {
      if (!mounted || s.disposed) return;
      setState(() => s.loadedApiCount++);
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted && !s.disposed) {
          setState(() => s.showLoadingOverlay = false);
        }
      });
    });

    _loadNetwork(s).then((_) {
      if (!mounted || s.disposed) return;
      setState(() => s.loadedApiCount++);
    });

    _service.fetchSources(s.topic).then((src) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.sources = src;
        s.sourcesLoading = false;
        s.loadedApiCount++;
      });
    });

    _service.fetchTimeline(s.topic).then((entries) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.timelineEntries = entries;
        s.timelineLoading = false;
        s.loadedApiCount++;
      });
    });

    _service.fetchRelatedTopics(s.topic).then((topics) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.relatedTopics = topics;
        s.relatedLoading = false;
        s.loadedApiCount++;
      });
    });

    // A1: KI-Kaninchenbau-Pfade laden
    _service.fetchRabbitHolePaths(s.topic).then((paths) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.rabbitPaths = paths;
        s.rabbitLoading = false;
        s.loadedApiCount++;
      });
    });

    _service.fetchMoneyFlows(s.topic).then((flows) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.moneyFlows = flows;
        s.moneyLoading = false;
        s.loadedApiCount++;
      });
    });

    _service.fetchMediaCompass(s.topic).then((points) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.compassPoints = points;
        s.compassLoading = false;
        s.loadedApiCount++;
      });
    });

    _service.fetchLeakedDocuments(s.topic).then((docs) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.documents = docs;
        s.documentsLoading = false;
        s.loadedApiCount++;
      });
    });

    _service.fetchGlobalImpact(s.topic).then((impacts) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.globalImpacts = impacts;
        s.globalLoading = false;
        s.loadedApiCount++;
      });
    });

    _osint.fetchOpenAlexPapers(s.topic).then((papers) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.academicPapers = papers;
        s.academicLoading = false;
        s.loadedApiCount++;
      });
    });

    _osint.fetchSanctions(s.topic).then((sanctions) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.sanctions = sanctions;
        s.sanctionsLoading = false;
        s.loadedApiCount++;
      });
    });

    _osint.fetchLittleSisRelations(s.topic).then((rels) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.powerRelations = rels;
        s.powerRelationsLoading = false;
        s.loadedApiCount++;
      });
    });

    _osint.fetchWaybackSnapshots(s.topic).then((snaps) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.waybackSnapshots = snaps;
        s.waybackLoading = false;
        s.loadedApiCount++;
      });
    });

    _osint.fetchFactChecks(s.topic).then((fcs) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.factChecks = fcs;
        s.factCheckLoading = false;
        s.loadedApiCount++;
      });
    });

    _service.fetchRssAggregate(s.topic).then((rss) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.rssItems = rss;
        s.rssLoading = false;
        s.loadedApiCount++;
      });
      _service.fetchPropagandaAnalysis(s.topic, rss).then((analysis) {
        if (!mounted || s.disposed) return;
        setState(() {
          s.propagandaAnalysis = analysis;
          s.propagandaLoading = false;
        });
      });
    });

    _service.fetchKeyPersons(s.topic).then((persons) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.keyPersons = persons;
        s.keyPersonsLoading = false;
        s.loadedApiCount++;
      });
    });

    _service.fetchLobbying(s.topic).then((entries) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.lobbyEntries = entries;
        s.lobbyLoading = false;
        s.loadedApiCount++;
      });
    });

    _service.fetchAbgeordnete(s.topic).then((pols) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.abgeordnete = pols;
        s.abgeordneteLoading = false;
        s.loadedApiCount++;
      });
    });

    _service.fetchSkandale(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.skandale = items;
        s.skandaleLoading = false;
        s.loadedApiCount++;
      });
    });

    // ── DEEP-API LAYER ──────────────────────────────────────────────────────
    _service.fetchOffshoreLeaks(s.topic).then((entities) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.offshoreEntities = entities;
        s.offshoreLoading = false;
        s.loadedApiCount++;
      });
    });

    _service.fetchCompanies(s.topic).then((companies) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.companies = companies;
        s.companiesLoading = false;
        s.loadedApiCount++;
      });
    });

    _service.fetchAleph(s.topic).then((docs) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.alephDocs = docs;
        s.alephLoading = false;
        s.loadedApiCount++;
      });
    });

    _service.fetchPubMed(s.topic).then((papers) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.pubmedPapers = papers;
        s.pubmedLoading = false;
        s.loadedApiCount++;
      });
    });

    _service.fetchSemanticPapers(s.topic).then((papers) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.semanticPapers = papers;
        s.semanticLoading = false;
        s.loadedApiCount++;
      });
    });

    _service.fetchEuVotes(s.topic).then((votes) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.euVotes = votes;
        s.euVotesLoading = false;
        s.loadedApiCount++;
      });
    });

    // ── MINDBLOW-TIER (18 Tiefenquellen) ───────────────────────────────────
    _service.fetchUsaSpending(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.usaSpending = items;
        s.usaSpendingLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchWorldBank(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.worldBank = items;
        s.worldBankLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchOpenOwnership(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.openOwnership = items;
        s.openOwnershipLoading = false;
        _applyNetworkEdges(s);
        s.loadedApiCount++;
      });
    });
    _service.fetchOpenSpending(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.openSpending = items;
        s.openSpendingLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchCourtListener(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.courtListener = items;
        s.courtListenerLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchMuckRock(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.muckRock = items;
        s.muckRockLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchHudoc(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.hudoc = items;
        s.hudocLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchEuCuria(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.euCuria = items;
        s.euCuriaLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchOpenSecrets(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.openSecrets = items;
        s.openSecretsLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchFec(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.fec = items;
        s.fecLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchLittleSis(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.littleSis = items;
        s.littleSisLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchEveryPolitician(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.everyPolitician = items;
        s.everyPoliticianLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchDocumentCloud(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.documentCloud = items;
        s.documentCloudLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchWikiLeaks(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.wikiLeaks = items;
        s.wikiLeaksLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchCiaCrest(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.ciaCrest = items;
        s.ciaCrestLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchSnowden(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.snowden = items;
        s.snowdenLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchOcNetwork(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.ocNetwork = items;
        s.ocNetworkLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchCorpWatch(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.corpWatch = items;
        s.corpWatchLoading = false;
        s.loadedApiCount++;
      });
    });

    // ── Quellen vom 11.12.2026 ─────────────────────────────────────────────
    _service.fetchWikidataNetwork(s.topic).then((edges) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.wikidataEdges = edges;
        _applyNetworkEdges(s);
      });
    });
    _service.fetchNebentaetigkeiten(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.nebentaetigkeiten = items;
        s.nebentaetigkeitenLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchAbstimmungen(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.abstimmungen = items;
        s.abstimmungenLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchEuAbgeordnete(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.euAbgeordnete = items;
        s.euAbgeordneteLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchTed(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.ted = items;
        s.tedLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchStatistik(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.statistik = items;
        s.statistikLoading = false;
        s.loadedApiCount++;
      });
    });
    _service.fetchCore(s.topic).then((items) {
      if (!mounted || s.disposed) return;
      setState(() {
        s.corePapers = items;
        s.coreLoading = false;
        s.loadedApiCount++;
      });
    });
    if (s.isWebAddress) {
      _service.fetchArchivVerlauf(s.topic).then((items) {
        if (!mounted || s.disposed) return;
        setState(() {
          s.archivVerlauf = items;
          s.archivVerlaufLoading = false;
          s.loadedApiCount++;
        });
      });
    }

    // NOTE: Die Geldfluss-/Medien-/Dokument-/Impact- und OSINT-Layer-Fetches
    // werden bereits im oberen Block (mit loadedApiCount-Tracking) angestossen.
    // Der frueher hier duplizierte Block wurde entfernt (doppelte API-Calls).

    // AI Insight (etwas verzögert, damit Kontext vorhanden ist)
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted || s.disposed) return;
      _service.fetchAiInsight(s.topic).then((text) {
        if (!mounted || s.disposed) return;
        setState(() {
          s.aiInsight = text;
          s.aiLoading = false;
        });
      });
    });
  }

  void _jumpToBreadcrumb(int index) {
    if (index >= _stack.length - 1) return;
    _spurQuellen(_stack.last);
    setState(() {
      for (var i = _stack.length - 1; i > index; i--) {
        _stack[i].disposed = true;
        _stack.removeAt(i);
      }
    });
    _spur?.oeffne(_stack.last.topic);
    _spurSichern();
  }

  // ── Item 30: trail tree ────────────────────────────────────────────────

  /// Why a topic was opened, from the cards of the step before.
  String _grundFuer(String topic) {
    if (_stack.isEmpty) return '';
    final vorher = _stack.last;
    final n = topic.trim().toLowerCase();
    for (final p in vorher.rabbitPaths) {
      if (p.query.trim().toLowerCase() == n ||
          p.label.trim().toLowerCase() == n) {
        return 'KI-Pfad: ${p.label}';
      }
    }
    if (vorher.relatedTopics.any((r) => r.trim().toLowerCase() == n)) {
      return 'Verwandtes Thema';
    }
    if (vorher.networkNodes.any((x) => x.label.trim().toLowerCase() == n)) {
      return 'Aus dem Netzwerk';
    }
    return 'Eigene Suche';
  }

  void _spurSchritt(String topic) {
    if (_stack.isNotEmpty) _spurQuellen(_stack.last);
    final spur = _spur;
    if (spur == null || _stack.isEmpty && widget.spur == null) {
      _spur = KbSpur.neu(topic);
    } else {
      spur.oeffne(topic, grund: _grundFuer(topic));
    }
    _spurSichern();
  }

  /// Keeps the sources that were open at a step.
  void _spurQuellen(_ThreadState s) {
    final spur = _spur;
    if (spur == null) return;
    SpurKnoten? k;
    for (final x in spur.pfad(spur.aktiv)) {
      if (x.thema.toLowerCase() == s.topic.toLowerCase()) k = x;
    }
    if (k == null) return;
    final neu = quellenListe([
      ...k.quellen,
      for (final q in s.sources) SpurQuelle(q.title, q.url),
      for (final d in s.documents) SpurQuelle(d.title, d.url),
      for (final a in s.academicPapers)
        if (a.url != null) SpurQuelle(a.title, a.url!),
      for (final f in s.factChecks)
        if (f.url != null) SpurQuelle('${f.publisher}: ${f.claim}', f.url!),
    ]);
    if (neu.isNotEmpty) k.quellen = neu;
  }

  void _spurSichern() {
    final spur = _spur;
    if (spur != null) KbSpurSpeicher.sichern(spur);
  }

  Future<void> _meineSpuren() async {
    final wahl = await Navigator.of(context).push<KbSpurWahl>(
      MaterialPageRoute(builder: (_) => const KbSpurenScreen()),
    );
    if (wahl == null || !mounted) return;
    _spur = wahl.spur..gehe(wahl.knoten.id);
    final state = _ThreadState(topic: wahl.knoten.thema);
    setState(() => _stack.add(state));
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && !state.disposed) {
        setState(() => state.showLoadingOverlay = false);
      }
    });
    _loadCards(state);
  }

  Future<void> _zeigeSpur() async {
    final spur = _spur;
    if (spur == null) return;
    if (_stack.isNotEmpty) _spurQuellen(_stack.last);
    _spurSichern();
    final ziel = await Navigator.of(context).push<SpurKnoten>(
      MaterialPageRoute(
          builder: (_) => KbSpurScreen(spur: spur, waehlen: true)),
    );
    if (ziel == null || !mounted) return;
    // Dig on at the chosen step; the tree keeps its way from the start.
    spur.gehe(ziel.id);
    setState(() {
      for (final s in _stack) {
        s.disposed = true;
      }
      _stack.clear();
    });
    final state = _ThreadState(topic: ziel.thema);
    setState(() => _stack.add(state));
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && !state.disposed) {
        setState(() => state.showLoadingOverlay = false);
      }
    });
    _loadCards(state);
    _spurSichern();
  }

  void _close() {
    if (_virgilOpen) {
      setState(() => _virgilOpen = false);
      return;
    }
    if (_stack.isEmpty) {
      Navigator.of(context).maybePop();
    } else {
      HapticFeedback.selectionClick();
      _spurQuellen(_stack.last);
      setState(() {
        _stack.last.disposed = true;
        _stack.removeLast();
      });
      if (_stack.isNotEmpty) {
        _spur?.oeffne(_stack.last.topic);
      }
      _spurSichern();
      if (_stack.isEmpty && widget.spur == null) _spur = null;
    }
  }

  // 📄 C1: Voller Markdown-Export einer Investigation
  Future<void> _exportMarkdown(_ThreadState s) async {
    final md = KaninchenbauMarkdownExport.toMarkdown(
      topic: s.topic,
      identity: s.identityData,
      networkNodes: s.networkNodes
          .map((n) => <String, dynamic>{
                'label': n.label,
                'id': n.id,
                'type': n.label.contains('Person') ? 'Person' : 'Entity',
              })
          .toList(),
      keyPersons: s.keyPersons
          .map((p) => <String, dynamic>{
                'name': p.name,
                'role': p.role,
              })
          .toList(),
      rssItems: s.rssItems
          .map((i) => <String, dynamic>{
                'title': i.title,
                'url': i.url,
                'source': i.source,
              })
          .toList(),
      skandale: s.skandale
          .map((sk) => <String, dynamic>{
                'title': sk.title,
                'description': sk.domain,
              })
          .toList(),
      aiInsight: s.aiInsight,
      documents: s.documents
          .map((d) => <String, dynamic>{'title': d.title, 'url': d.url})
          .toList(),
      sanctions: s.sanctions
          .map((e) => <String, dynamic>{
                'name': e.name,
                'program': 'UN-Sanktionsliste',
              })
          .toList(),
      moneyFlow: s.moneyFlows
          .map((f) => <String, dynamic>{
                'from': f.from,
                'to': f.to,
                'amount': '${kbMoney(f.amount, f.currency)}, '
                    '${f.source}: ${f.url}',
              })
          .toList(),
    );
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0B0C0D),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.ios_share, color: Colors.white70, size: 18),
              const SizedBox(width: 8),
              Text('Recherche exportieren: ${s.topic}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14),
                  overflow: TextOverflow.ellipsis),
            ]),
            const SizedBox(height: 4),
            Text(
              '${md.split('\n').length} Zeilen Markdown',
              style: const TextStyle(color: Colors.white60, fontSize: 14),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text('Kopieren'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white70,
                    side: const BorderSide(color: Colors.white24),
                  ),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await KaninchenbauMarkdownExport.copyToClipboard(
                        context, md);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.share_rounded, size: 16),
                  label: const Text('Teilen'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KbDesign.neonRed,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    if (!mounted) return;
                    await KaninchenbauMarkdownExport.shareMarkdown(
                        context, md, s.topic);
                  },
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'research_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    // Behind another tab the back button belongs to that tab.
    final mine = _stack.isNotEmpty && TickerMode.of(context);
    return PopScope(
      canPop: !mine,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || !mine) return;
        WBBackHome.taken(context);
        _close();
      },
      child: WBScaffold(
        world: WBWorld.materie,
        backgroundColor: KbDesign.voidBlack,
        body: _stack.isEmpty
            ? Stack(children: [
                Positioned.fill(
                  child: CinematicIntro(
                    onSubmit: _openThread,
                    showClose: !widget.embedded,
                  ),
                ),
                // Item 30: saved trails with all their branches.
                Positioned(
                  top: MediaQuery.of(context).padding.top + 8,
                  right: 8,
                  child: TextButton.icon(
                    onPressed: _meineSpuren,
                    icon: const Icon(Icons.account_tree_rounded,
                        color: Colors.white70, size: 20),
                    label: const Text('Meine Spuren',
                        style: TextStyle(color: Colors.white70, fontSize: 15)),
                  ),
                ),
              ])
            : _buildThread(_stack.last),
      ),
    );
  }

  Widget _buildThread(_ThreadState s) {
    final path = _stack.map((e) => e.topic).toList();
    return Stack(
      children: [
        Column(
          children: [
            BreadcrumbBar(
              path: path,
              onJump: _jumpToBreadcrumb,
              onClose: _close,
              saved: _savedTopics.contains(s.topic.toLowerCase()),
              onSave: () => _saveCurrentThread(s),
              onExport: () => _exportMarkdown(s),
              onSpur: _spur == null ? null : _zeigeSpur,
            ),
            Expanded(
              // B — AnimatedSwitcher: Loading-Overlay → Karten
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 700),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeIn,
                child: s.showLoadingOverlay
                    ? _ResearchLoadingOverlay(
                        key: const ValueKey('loading'),
                        topic: s.topic,
                        loadedCount: s.loadedApiCount,
                        totalCount: s.isWebAddress ? 51 : 50,
                      )
                    : CinematicPostProcess(
                        key: const ValueKey('content'),
                        child: _buildScrollContent(s),
                      ),
              ),
            ),
          ],
        ),
        // Cinema-Qualitaets-Schalter oben rechts (nur wenn Inhalt sichtbar)
        if (!s.showLoadingOverlay)
          Positioned(
            right: 10,
            top: 6,
            child: _buildCinemaQualityButton(),
          ),
        // Virgil-Orb unten rechts — öffnet Full-Panel beim Tap
        Positioned(
          right: 18,
          bottom: 18,
          child: VirgilOrb(
            insight: s.aiInsight,
            thinking: s.aiLoading,
            onTap: () => setState(() => _virgilOpen = true),
          ),
        ),
        // Virgil Full-Panel
        if (_virgilOpen)
          VirgilPanel(
            topic: s.topic,
            initialInsight: s.aiInsight,
            cardContext: _buildCardContext(s),
            onClose: () => setState(() => _virgilOpen = false),
          ),
      ],
    );
  }

  Future<void> _saveCurrentThread(_ThreadState s) async {
    final result = await _saved.saveThread(
      topic: s.topic,
      path: _stack.map((e) => e.topic).toList(),
    );
    if (!mounted) return;
    if (result != null) {
      setState(() => _savedTopics.add(s.topic.toLowerCase()));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recherche gespeichert'),
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_saved.signedIn
              ? 'Speichern hat nicht geklappt. Bitte noch einmal versuchen.'
              : 'Zum Speichern bitte zuerst anmelden.'),
        ),
      );
    }
  }

  /// Aggregiert den Inhalt aller geladenen Karten als Kontext für Virgil.
  Widget _buildCinemaQualityButton() {
    return ValueListenableBuilder<CinematicQuality>(
      valueListenable: KbCinemaSettings.instance.quality,
      builder: (context, q, _) {
        return PopupMenuButton<CinematicQuality>(
          tooltip: 'Cinema-Effekte',
          color: const Color(0xFF141517),
          shape: WBSlabShape(borderRadius: BorderRadius.circular(12)),
          initialValue: q,
          onSelected: (val) => KbCinemaSettings.instance.set(val),
          itemBuilder: (_) => [
            for (final opt in CinematicQuality.values)
              PopupMenuItem<CinematicQuality>(
                value: opt,
                height: 38,
                child: Row(children: [
                  Icon(
                    opt == q
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: 16,
                    color: opt == q ? KbDesign.neonRedSoft : Colors.white38,
                  ),
                  const SizedBox(width: 10),
                  Text(opt.label,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 14)),
                ]),
              ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: WBBoxDecoration(
              world: WBWorld.materie,
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: KbDesign.neonRed.withValues(alpha: 0.3)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(
                q == CinematicQuality.off
                    ? Icons.movie_filter_outlined
                    : Icons.movie_filter,
                size: 14,
                color: q == CinematicQuality.off
                    ? Colors.white38
                    : KbDesign.neonRedSoft,
              ),
              const SizedBox(width: 5),
              Text(q.label,
                  style: const TextStyle(color: Colors.white70, fontSize: 14)),
            ]),
          ),
        );
      },
    );
  }

  String _buildCardContext(_ThreadState s) {
    final parts = <String>[];
    if (s.identityData != null) {
      final d = s.identityData!;
      parts.add('Identität: ${d['label']} — ${d['description']}');
    }
    if (s.networkNodes.isNotEmpty) {
      final names = s.networkNodes
          .where((n) => n.id != 'center')
          .map((n) => n.label)
          .take(8)
          .join(', ');
      if (names.isNotEmpty) parts.add('Netzwerk: $names');
    }
    if (s.timelineEntries.isNotEmpty) {
      final events = s.timelineEntries
          .take(5)
          .map((e) => '${e.year}: ${e.title}')
          .join(' | ');
      parts.add('Zeitstrahl: $events');
    }
    if (s.sources.isNotEmpty) {
      final titles = s.sources.take(4).map((src) => src.title).join(' | ');
      parts.add('Quellen: $titles');
    }
    return parts.join(' || ');
  }

  Widget _buildDossierCard(_ThreadState s) {
    final items = <_DossierItem>[
      _DossierItem(
        'Netzwerk',
        s.networkNodes.where((n) => n.id != 'center').length,
        Icons.hub_rounded,
      ),
      _DossierItem('Personen', s.keyPersons.length, Icons.people_rounded),
      _DossierItem('Nachrichten', s.rssItems.length, Icons.feed_rounded),
      _DossierItem(
        'Sanktionen',
        s.sanctions.length,
        Icons.gavel_rounded,
      ),
      _DossierItem(
        'Urteile',
        s.courtListener.length + s.hudoc.length + s.euCuria.length,
        Icons.account_balance_rounded,
      ),
      _DossierItem(
        'Dokumente',
        s.documents.length +
            s.documentCloud.length +
            s.wikiLeaks.length +
            s.ciaCrest.length,
        Icons.description_rounded,
      ),
      _DossierItem('Lobbying', s.lobbyEntries.length, Icons.handshake_rounded),
      _DossierItem(
        'Studien',
        s.academicPapers.length +
            s.pubmedPapers.length +
            s.semanticPapers.length +
            s.corePapers.length,
        Icons.biotech_rounded,
      ),
    ].where((e) => e.count > 0).toList();

    if (items.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.materie,
        color: const Color(0xFF050606),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: KbDesign.neonRed.withValues(alpha: 0.25)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            KbDesign.neonRed.withValues(alpha: 0.06),
            Colors.transparent,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.folder_special_rounded,
                color: KbDesign.neonRed, size: 14),
            const SizedBox(width: 6),
            Text(
              'Dossier: ${s.topic}',
              style: const TextStyle(
                color: KbDesign.neonRed,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: items.map((e) {
              final label = e.label;
              final count = e.count;
              final icon = e.icon;
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: WBBoxDecoration(
                  world: WBWorld.materie,
                  color: Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(20),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 12, color: Colors.white54),
                    const SizedBox(width: 4),
                    Text(
                      '$count',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 4),
                    Text(label,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 14)),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDossierTab(_ThreadState s) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (s.aiDossier != null) _buildAiDossier(s.aiDossier!),
          TextButton(
            onPressed: s.dossierGenerating ? null : () => _generateDossier(s),
            child: Text(s.dossierGenerating
                ? 'Die KI schreibt das Dossier …'
                : s.aiDossier == null
                    ? 'Ausführliches Dossier schreiben lassen'
                    : 'Dossier neu schreiben lassen'),
          ),
        ],
      );

  Future<void> _generateDossier(_ThreadState s) async {
    setState(() => s.dossierGenerating = true);
    final dossier = await _service.generateDossier(
      s.topic,
      context: _buildCardContext(s),
    );
    if (!mounted || s.disposed) return;
    setState(() {
      s.aiDossier = dossier;
      s.dossierGenerating = false;
    });
    if (dossier == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Dossier konnte nicht erstellt werden'),
        backgroundColor: meldungFehler,
      ));
    }
  }

  Widget _buildAiDossier(Dossier d) {
    Widget section(String title, List<Widget> children) {
      if (children.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Text(title,
              style: const TextStyle(
                  color: KbDesign.neonRedSoft,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0)),
          const SizedBox(height: 4),
          ...children,
        ],
      );
    }

    Widget bullet(String text) => Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('• ', style: TextStyle(color: Colors.white54)),
            Expanded(
              child: Text(text,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 14, height: 1.35)),
            ),
          ]),
        );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
        world: WBWorld.materie,
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: KbDesign.neonRed.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.psychology_rounded,
                color: KbDesign.neonRedSoft, size: 14),
            const SizedBox(width: 6),
            const Expanded(
              child: Text('KI-Dossier',
                  style: TextStyle(
                      color: KbDesign.neonRedSoft,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0)),
            ),
            IconButton(
              icon: const Icon(Icons.copy_rounded,
                  size: 16, color: Colors.white60),
              tooltip: 'Als Markdown kopieren',
              onPressed: () {
                Clipboard.setData(ClipboardData(
                    text: d.markdown.isNotEmpty ? d.markdown : d.summary));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Dossier kopiert'),
                  duration: Duration(seconds: 2),
                ));
              },
            ),
          ]),
          if (d.summary.isNotEmpty)
            Text(d.summary,
                style: const TextStyle(
                    color: Colors.white, fontSize: 14, height: 1.4)),
          section(
              'Wichtige Beteiligte',
              d.actors
                  .map((a) => bullet(
                      '${a.name}${a.role.isNotEmpty ? " — ${a.role}" : ""}'))
                  .toList()),
          section('Geld und Macht', d.money.map(bullet).toList()),
          section('Widersprüche', d.contradictions.map(bullet).toList()),
          section('Offene Fragen', d.openQuestions.map(bullet).toList()),
        ],
      ),
    );
  }

  List<KbSourceGroup> _groups(_ThreadState s) => [
        KbSourceGroup(
            key: ValueKey('${s.topic} Einordnung'),
            title: 'Einordnung',
            sources: [
              KbSource('Kurz erklärt',
                  AiInsightCard(insight: s.aiInsight, loading: s.aiLoading)),
              KbSource('Dossier', _buildDossierTab(s)),
              KbSource('Nachschlagen', DeepResearchCard(topic: s.topic)),
              KbSource('Videos', YoutubeCard(topic: s.topic)),
            ]),
        KbSourceGroup(
            key: ValueKey('${s.topic} Menschen'),
            title: 'Menschen',
            sources: [
              KbSource(
                  'Netzwerk',
                  NetworkCard(
                      nodes: s.networkNodes,
                      edges: s.networkEdges,
                      loading: s.networkLoading,
                      onTapNode: _openThread,
                      topic: s.topic,
                      failed: s.networkFailed,
                      onRetry: () => _retryNetwork(s))),
              KbSource(
                  'Personen',
                  KeyPersonsCard(
                      persons: s.keyPersons,
                      loading: s.keyPersonsLoading,
                      onTapPerson: _openThread),
                  items: s.keyPersons,
                  loading: s.keyPersonsLoading),
              KbSource(
                  'Abgeordnete',
                  AbgeordneteCard(
                      politicians: s.abgeordnete,
                      loading: s.abgeordneteLoading),
                  items: s.abgeordnete,
                  loading: s.abgeordneteLoading),
              KbSource(
                  'Politiker weltweit',
                  EveryPoliticianCard(
                      items: s.everyPolitician,
                      loading: s.everyPoliticianLoading),
                  items: s.everyPolitician,
                  loading: s.everyPoliticianLoading),
            ]),
        KbSourceGroup(
            key: ValueKey('${s.topic} Verbindungen'),
            title: 'Verbindungen',
            sources: [
              KbSource(
                  'Beziehungen',
                  PowerRelationsCard(
                      relations: s.powerRelations,
                      loading: s.powerRelationsLoading),
                  items: s.powerRelations,
                  loading: s.powerRelationsLoading),
              KbSource(
                  'Vorstände',
                  OcNetworkCard(
                      items: s.ocNetwork, loading: s.ocNetworkLoading),
                  items: s.ocNetwork,
                  loading: s.ocNetworkLoading),
              KbSource(
                  'Beteiligungen',
                  OpenOwnershipCard(
                      items: s.openOwnership, loading: s.openOwnershipLoading),
                  items: s.openOwnership,
                  loading: s.openOwnershipLoading),
              KbSource(
                  'Einträge',
                  LittleSisCard(
                      items: s.littleSis, loading: s.littleSisLoading),
                  items: s.littleSis,
                  loading: s.littleSisLoading),
            ]),
        KbSourceGroup(
            key: ValueKey('${s.topic} Geld und Firmen'),
            title: 'Geld und Firmen',
            sources: [
              KbSource('Geldflüsse',
                  MoneyFlowCard(flows: s.moneyFlows, loading: s.moneyLoading),
                  items: s.moneyFlows, loading: s.moneyLoading),
              KbSource(
                  'Firmen',
                  CompaniesCard(
                      companies: s.companies, loading: s.companiesLoading),
                  items: s.companies,
                  loading: s.companiesLoading),
              KbSource(
                  'Offshore',
                  OffshoreCard(
                      entities: s.offshoreEntities, loading: s.offshoreLoading),
                  items: s.offshoreEntities,
                  loading: s.offshoreLoading),
              KbSource(
                  'Sanktionen',
                  SanctionsCard(
                      entries: s.sanctions, loading: s.sanctionsLoading),
                  items: s.sanctions,
                  loading: s.sanctionsLoading),
              KbSource(
                  'US-Aufträge',
                  UsaSpendingCard(
                      items: s.usaSpending, loading: s.usaSpendingLoading),
                  items: s.usaSpending,
                  loading: s.usaSpendingLoading),
              KbSource(
                  'EU-Aufträge', TedCard(items: s.ted, loading: s.tedLoading),
                  items: s.ted, loading: s.tedLoading),
              KbSource(
                  'Weltbank',
                  WorldBankCard(
                      items: s.worldBank, loading: s.worldBankLoading),
                  items: s.worldBank,
                  loading: s.worldBankLoading),
              KbSource(
                  'Haushalte',
                  OpenSpendingCard(
                      items: s.openSpending, loading: s.openSpendingLoading),
                  items: s.openSpending,
                  loading: s.openSpendingLoading),
              KbSource(
                  'Firmenskandale',
                  CorpWatchCard(
                      items: s.corpWatch, loading: s.corpWatchLoading),
                  items: s.corpWatch,
                  loading: s.corpWatchLoading),
            ]),
        KbSourceGroup(
            key: ValueKey('${s.topic} Politik'),
            title: 'Politik',
            sources: [
              KbSource(
                  'Lobbyregister',
                  LobbyingCard(
                      entries: s.lobbyEntries, loading: s.lobbyLoading),
                  items: s.lobbyEntries,
                  loading: s.lobbyLoading),
              KbSource(
                  'Nebentätigkeiten',
                  NebentaetigkeitenCard(
                      items: s.nebentaetigkeiten,
                      loading: s.nebentaetigkeitenLoading),
                  items: s.nebentaetigkeiten,
                  loading: s.nebentaetigkeitenLoading),
              KbSource(
                  'Abstimmungen',
                  AbstimmungenCard(
                      items: s.abstimmungen, loading: s.abstimmungenLoading),
                  items: s.abstimmungen,
                  loading: s.abstimmungenLoading),
              KbSource(
                  'EU-Abgeordnete',
                  EuAbgeordneteCard(
                      items: s.euAbgeordnete, loading: s.euAbgeordneteLoading),
                  items: s.euAbgeordnete,
                  loading: s.euAbgeordneteLoading),
              KbSource('EU-Abstimmungen',
                  EuVotesCard(votes: s.euVotes, loading: s.euVotesLoading),
                  items: s.euVotes, loading: s.euVotesLoading),
              KbSource(
                  'US-Wahlen', FecCard(items: s.fec, loading: s.fecLoading),
                  items: s.fec, loading: s.fecLoading),
              KbSource(
                  'US-Lobbying',
                  OpenSecretsCard(
                      items: s.openSecrets, loading: s.openSecretsLoading),
                  items: s.openSecrets,
                  loading: s.openSecretsLoading),
            ]),
        KbSourceGroup(
            key: ValueKey('${s.topic} Nachrichten'),
            title: 'Nachrichten',
            sources: [
              KbSource('Meldungen',
                  RssMentionsCard(items: s.rssItems, loading: s.rssLoading),
                  items: s.rssItems, loading: s.rssLoading),
              KbSource(
                  'Nach Datum',
                  TimelineCard(
                      entries: s.timelineEntries, loading: s.timelineLoading),
                  items: s.timelineEntries,
                  loading: s.timelineLoading),
              KbSource('Kritische Berichte',
                  SkandaleCard(items: s.skandale, loading: s.skandaleLoading),
                  items: s.skandale, loading: s.skandaleLoading),
              KbSource(
                  'Quellenlage',
                  FactCheckCard(
                      checks: s.factChecks, loading: s.factCheckLoading),
                  items: s.factChecks,
                  loading: s.factCheckLoading),
              KbSource(
                  'Weltweit',
                  GlobalImpactCard(
                      impacts: s.globalImpacts, loading: s.globalLoading),
                  items: s.globalImpacts,
                  loading: s.globalLoading),
              KbSource(
                  'Wortwahl',
                  PropagandaCard(
                      analysis: s.propagandaAnalysis,
                      loading: s.propagandaLoading)),
              KbSource(
                  'Medien einordnen',
                  MediaCompassCard(
                      points: s.compassPoints,
                      mentioned: {
                        for (final i in s.rssItems)
                          if (i.source.isNotEmpty) i.source
                      },
                      loading: s.compassLoading)),
            ]),
        KbSourceGroup(
            key: ValueKey('${s.topic} Studien und Artikel'),
            title: 'Studien und Artikel',
            sources: [
              KbSource(
                  'Alle Fächer',
                  AcademicCard(
                      papers: s.academicPapers, loading: s.academicLoading),
                  items: s.academicPapers,
                  loading: s.academicLoading),
              KbSource('Medizin',
                  PubMedCard(papers: s.pubmedPapers, loading: s.pubmedLoading),
                  items: s.pubmedPapers, loading: s.pubmedLoading),
              KbSource(
                  'Semantic Scholar',
                  SemanticPapersCard(
                      papers: s.semanticPapers, loading: s.semanticLoading),
                  items: s.semanticPapers,
                  loading: s.semanticLoading),
              KbSource('Offene Studien',
                  CoreCard(items: s.corePapers, loading: s.coreLoading),
                  items: s.corePapers, loading: s.coreLoading),
              KbSource('Guardian und CrossRef',
                  SourcesCard(sources: s.sources, loading: s.sourcesLoading),
                  items: s.sources, loading: s.sourcesLoading),
              KbSource(
                  'Amtliche Zahlen',
                  StatistikCard(
                      items: s.statistik, loading: s.statistikLoading),
                  items: s.statistik,
                  loading: s.statistikLoading),
            ]),
        KbSourceGroup(
            key: ValueKey('${s.topic} Akten und Urteile'),
            title: 'Akten und Urteile',
            sources: [
              KbSource('Internet Archive',
                  DocumentsCard(docs: s.documents, loading: s.documentsLoading),
                  items: s.documents, loading: s.documentsLoading),
              KbSource(
                  'DocumentCloud',
                  DocumentCloudCard(
                      items: s.documentCloud, loading: s.documentCloudLoading),
                  items: s.documentCloud,
                  loading: s.documentCloudLoading),
              KbSource(
                  'WikiLeaks',
                  WikiLeaksCard(
                      items: s.wikiLeaks, loading: s.wikiLeaksLoading),
                  items: s.wikiLeaks,
                  loading: s.wikiLeaksLoading),
              KbSource('CIA',
                  CiaCrestCard(items: s.ciaCrest, loading: s.ciaCrestLoading),
                  items: s.ciaCrest, loading: s.ciaCrestLoading),
              KbSource('Snowden',
                  SnowdenCard(items: s.snowden, loading: s.snowdenLoading),
                  items: s.snowden, loading: s.snowdenLoading),
              KbSource('Behördenanfragen',
                  MuckRockCard(items: s.muckRock, loading: s.muckRockLoading),
                  items: s.muckRock, loading: s.muckRockLoading),
              KbSource('Menschenrechtsgericht',
                  HudocCard(items: s.hudoc, loading: s.hudocLoading),
                  items: s.hudoc, loading: s.hudocLoading),
              KbSource('EU-Gerichtshof',
                  EuCuriaCard(items: s.euCuria, loading: s.euCuriaLoading),
                  items: s.euCuria, loading: s.euCuriaLoading),
              KbSource(
                  'US-Gerichte',
                  CourtListenerCard(
                      items: s.courtListener, loading: s.courtListenerLoading),
                  items: s.courtListener,
                  loading: s.courtListenerLoading),
              KbSource('Aleph',
                  AlephCard(documents: s.alephDocs, loading: s.alephLoading),
                  items: s.alephDocs, loading: s.alephLoading),
              KbSource(
                  'Alte Webseiten',
                  WaybackCard(
                      snapshots: s.waybackSnapshots, loading: s.waybackLoading),
                  items: s.waybackSnapshots,
                  loading: s.waybackLoading),
              if (s.isWebAddress)
                KbSource(
                    'Archiv-Verlauf',
                    ArchivVerlaufCard(
                        items: s.archivVerlauf,
                        loading: s.archivVerlaufLoading),
                    items: s.archivVerlauf,
                    loading: s.archivVerlaufLoading),
            ]),
        KbSourceGroup(
            key: ValueKey('${s.topic} Weiterforschen'),
            title: 'Weiterforschen',
            sources: [
              KbSource(
                  'Nächste Spuren',
                  RabbitHolePathsCard(
                      paths: s.rabbitPaths,
                      loading: s.rabbitLoading,
                      onTap: _openThread),
                  items: s.rabbitPaths,
                  loading: s.rabbitLoading),
              KbSource(
                  'Verwandte Themen',
                  RelatedPathsCard(
                      topics: s.relatedTopics,
                      loading: s.relatedLoading,
                      onTap: _openThread),
                  items: s.relatedTopics,
                  loading: s.relatedLoading),
              KbSource('Benutzernamen', SherlockCard(topic: s.topic)),
              KbSource('Öffentliche Hinweise', AnnotationsCard(topic: s.topic)),
            ]),
      ];

  Widget _buildScrollContent(_ThreadState s) {
    final groups = _groups(s);
    return LayoutBuilder(
      builder: (_, c) {
        return Stack(
          children: [
            Positioned(
              left: 6,
              top: 0,
              bottom: 0,
              child: RoteFadenLine(scroll: _scroll, maxHeight: c.maxHeight),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 28, right: 16),
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.only(top: 16, bottom: 130),
                children: [
                  _buildDossierCard(s),
                  _stag(
                      0,
                      IdentityCard(
                        topic: s.topic,
                        data: s.identityData,
                        loading: s.identityLoading,
                        failed: s.identityFailed,
                        onRetry: () => _retryIdentity(s),
                      )),
                  // Right under the summary, so nobody has to scroll through
                  // all sources to find it.
                  WBLinkRow(
                    accent: context.wb.palette(WBWorld.materie).primary,
                    link: WBTodayLink(
                      icon: Icons.travel_explore,
                      label: 'Tiefer graben',
                      sub:
                          'Originalquellen, Widersprüche, andere Seite, Geldgeber',
                      onTap: () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TieferGrabenScreen(topic: s.topic),
                        ),
                      ),
                    ),
                  ),
                  for (var i = 0; i < groups.length; i++)
                    _stag(80 * (i + 1), groups[i]),
                  _buildLinks(groups),
                  _buildBottomToolsSection(s),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  static const _groupTitle = TextStyle(
    color: Colors.white,
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );

  /// Sources without open data, once, as links to their own search.
  Widget _buildLinks(List<KbSourceGroup> groups) {
    // Links, die schon in einer Karte stehen, kommen hier nicht noch einmal.
    final shown = <String>{
      for (final g in groups)
        for (final source in g.sources)
          if (!source.linksOnly && source.items is KbResult)
            for (final l in (source.items! as KbResult).links) l.url,
    };
    final links = <String, KbLink>{
      for (final g in groups)
        for (final source in g.sources)
          if (source.linksOnly)
            for (final l in (source.items! as KbResult).links)
              if (!shown.contains(l.url)) l.url: l,
    };
    if (links.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Weiter suchen bei', style: _groupTitle),
          const SizedBox(height: 6),
          const Text(
            'Diese Quellen geben ihre Daten nicht an Apps weiter. '
            'Die Suche öffnet sich direkt dort.',
            style: TextStyle(color: Colors.white60, fontSize: 14, height: 1.4),
          ),
          for (final l in links.values)
            WBLinkRow(
              accent: context.wb.palette(WBWorld.materie).primary,
              link: WBTodayLink(
                icon: Icons.open_in_new_rounded,
                label: l.title.replaceFirst('Suchlink ', ''),
                sub: l.description,
                onTap: () => openKbUrl(l.url),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomToolsSection(_ThreadState s) {
    Widget tool(IconData icon, String label, String sub, Widget screen) =>
        WBLinkRow(
          accent: context.wb.palette(WBWorld.materie).primary,
          link: WBTodayLink(
            icon: icon,
            label: label,
            sub: sub,
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => screen),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Selbst nachprüfen', style: _groupTitle),
          tool(Icons.hub_outlined, 'Machtnetz', 'Verbindungen zu ${s.topic}',
              PowerNetworkExplorerScreen(query: s.topic)),
          tool(
              Icons.science_outlined,
              'Studien prüfen',
              'Was die Forschung dazu sagt',
              StudyAnalystScreen(query: s.topic)),
          tool(
              Icons.insights,
              'Medien-Ton',
              'Wie die Weltpresse darüber schreibt',
              GdeltToneScreen(query: s.topic)),
          tool(Icons.build_outlined, 'Alle Werkzeuge',
              'Einzelne Dinge selbst prüfen', const OsintToolsHub()),
        ],
      ),
    );
  }

  Widget _stag(int ms, Widget child) => _StaggeredCard(
        delay: Duration(milliseconds: ms),
        child: child,
      );
}

// ═══════════════════════════════════════════════════════════════════════════
// B — CINEMATIC LOADING OVERLAY
// ═══════════════════════════════════════════════════════════════════════════

class _ResearchLoadingOverlay extends StatefulWidget {
  final String topic;
  final int loadedCount;
  final int totalCount;

  const _ResearchLoadingOverlay({
    super.key,
    required this.topic,
    required this.loadedCount,
    required this.totalCount,
  });

  @override
  State<_ResearchLoadingOverlay> createState() =>
      _ResearchLoadingOverlayState();
}

class _ResearchLoadingOverlayState extends State<_ResearchLoadingOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _ring;
  int _msgIdx = 0;

  static const _msgs = [
    'Wikidata wird befragt …',
    'Netzwerk-Verbindungen kartiert …',
    'Historische Events durchsucht …',
    'Sanktionslisten geprüft …',
    'Lobbying-Register abgefragt …',
    'Offshore-Leaks überprüft …',
    'Firmenregister abgefragt …',
    'PubMed Studien geladen …',
    'Internet Archive durchsucht …',
    'EU-Abstimmungen abgerufen …',
    'Akademische Paper durchsucht …',
    'Schlagzeilen verglichen …',
    'Vergangene Snapshots geladen …',
    'USASpending durchsucht …',
    'Weltbank-Projekte geladen …',
    'Eigentümer geprüft …',
    'FOIA-Dokumente durchsucht …',
    'EGMR-Urteile geladen …',
    'LittleSis-Netzwerk …',
    'DocumentCloud durchsucht …',
    'WikiLeaks-Archiv …',
    'CIA-Dokumente durchsucht …',
    'Snowden-Files …',
    'Vorstands-Verflechtungen …',
    'Virgil denkt nach …',
  ];

  @override
  void initState() {
    super.initState();
    _ring =
        AnimationController(vsync: this, duration: const Duration(seconds: 5))
          ..repeat();
    _advanceMsg();
  }

  Future<void> _advanceMsg() async {
    while (mounted) {
      await Future.delayed(const Duration(milliseconds: 1600));
      if (!mounted) return;
      setState(() => _msgIdx = (_msgIdx + 1) % _msgs.length);
    }
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.totalCount > 0
        ? (widget.loadedCount / widget.totalCount).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      key: const ValueKey('loading'),
      color: KbDesign.voidBlack,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const KbShaft(),
          AnimatedBuilder(
            animation: _ring,
            builder: (_, __) {
              final ring = _ring.value;
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Topic-Label
                    Text(
                      widget.topic,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome,
                            size: 11,
                            color: KbDesign.goldAccent.withValues(alpha: 0.7)),
                        const SizedBox(width: 5),
                        Text(
                          'Recherche läuft',
                          style: TextStyle(
                            color: KbDesign.goldAccent.withValues(alpha: 0.65),
                            fontSize: 12,
                            letterSpacing: 0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 48),
                    // Glow-Ring + Fortschritt
                    SizedBox(
                      width: 160,
                      height: 160,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Rotating arc background
                          CustomPaint(
                            size: const Size(160, 160),
                            painter: _RingPainter(
                              progress: progress,
                              rotation: ring * 2 * math.pi,
                              color: KbDesign.goldAccent,
                            ),
                          ),
                          const KbHare(size: 124),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Ticker-Nachricht
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(0, 0.3),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: anim,
                            curve: Curves.easeOut,
                          )),
                          child: child,
                        ),
                      ),
                      child: Text(
                        _msgs[_msgIdx],
                        key: ValueKey(_msgIdx),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.65),
                          fontSize: 14,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Fortschrittsanzeige
                    Text(
                      '${widget.loadedCount} / ${widget.totalCount} Quellen',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 14,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double rotation;
  final Color color;

  _RingPainter({
    required this.progress,
    required this.rotation,
    required this.color,
  }) : super(repaint: WBCraftParts.ready);

  @override
  void paint(Canvas canvas, Size size) {
    craftArc(canvas, size.center(Offset.zero), size.width / 2 - 8, 7, progress,
        color);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.rotation != rotation;
}

// ═══════════════════════════════════════════════════════════════════════════
// THREAD STATE
// ═══════════════════════════════════════════════════════════════════════════

class _ThreadState {
  final String topic;
  bool disposed = false;

  // B — Loading-Overlay
  bool showLoadingOverlay = true;
  int loadedApiCount = 0;

  Map<String, dynamic>? identityData;
  bool identityLoading = true;
  bool identityFailed = false;

  List<NetworkNode> networkNodes = const [];
  List<NetworkEdge> networkEdges = const [];
  bool networkLoading = true;
  bool networkFailed = false;

  List<SourceItem> sources = const [];
  bool sourcesLoading = true;

  List<TimelineEntry> timelineEntries = const [];
  bool timelineLoading = true;

  List<String> relatedTopics = const [];
  bool relatedLoading = true;

  // A1: KI-Kaninchenbau-Pfade
  List<RabbitPath> rabbitPaths = const [];
  bool rabbitLoading = true;

  // A2: KI-Dossier
  Dossier? aiDossier;
  bool dossierGenerating = false;

  String? aiInsight;
  bool aiLoading = true;

  List<MoneyFlow> moneyFlows = const [];
  bool moneyLoading = true;

  List<MediaCompassPoint> compassPoints = const [];
  bool compassLoading = true;

  List<LeakedDocument> documents = const [];
  bool documentsLoading = true;

  List<GlobalImpact> globalImpacts = const [];
  bool globalLoading = true;

  List<AcademicPaper> academicPapers = const [];
  bool academicLoading = true;

  List<SanctionEntry> sanctions = const [];
  bool sanctionsLoading = true;

  List<PowerRelation> powerRelations = const [];
  bool powerRelationsLoading = true;

  List<WaybackSnapshot> waybackSnapshots = const [];
  bool waybackLoading = true;

  List<FactCheck> factChecks = const [];
  bool factCheckLoading = true;

  List<RssItem> rssItems = const [];
  bool rssLoading = true;

  // ── Mindblow-Tier ──────────────────────────────────────────────────────
  List<UsaSpendingAward> usaSpending = const [];
  bool usaSpendingLoading = true;

  List<WorldBankProject> worldBank = const [];
  bool worldBankLoading = true;

  List<OpenOwnershipEntity> openOwnership = const [];
  bool openOwnershipLoading = true;

  List<OpenSpendingEntry> openSpending = const [];
  bool openSpendingLoading = true;

  List<CourtListenerCase> courtListener = const [];
  bool courtListenerLoading = true;

  List<MuckRockFoia> muckRock = const [];
  bool muckRockLoading = true;

  List<HudocCase> hudoc = const [];
  bool hudocLoading = true;

  List<EuCuriaCase> euCuria = const [];
  bool euCuriaLoading = true;

  List<OpenSecretsOrg> openSecrets = const [];
  bool openSecretsLoading = true;

  List<FecCandidate> fec = const [];
  bool fecLoading = true;

  List<LittleSisEntity> littleSis = const [];
  bool littleSisLoading = true;

  List<EveryPolitician> everyPolitician = const [];
  bool everyPoliticianLoading = true;

  List<DocumentCloudDoc> documentCloud = const [];
  bool documentCloudLoading = true;

  List<WikiLeaksDoc> wikiLeaks = const [];
  bool wikiLeaksLoading = true;

  List<CiaCrestDoc> ciaCrest = const [];
  bool ciaCrestLoading = true;

  List<SnowdenDoc> snowden = const [];
  bool snowdenLoading = true;

  List<OcNetworkOfficer> ocNetwork = const [];
  bool ocNetworkLoading = true;

  List<CorpWatchArticle> corpWatch = const [];
  bool corpWatchLoading = true;

  // ── Extra fields used by Deep-API layer ────────────────────────────────────
  String? propagandaAnalysis;
  bool propagandaLoading = true;

  List<KeyPerson> keyPersons = const [];
  bool keyPersonsLoading = true;

  List<LobbyEntry> lobbyEntries = const [];
  bool lobbyLoading = true;

  List<Abgeordneter> abgeordnete = const [];
  bool abgeordneteLoading = true;

  List<Skandal> skandale = const [];
  bool skandaleLoading = true;

  List<OffshoreEntity> offshoreEntities = const [];
  bool offshoreLoading = true;

  List<CompanyEntry> companies = const [];
  bool companiesLoading = true;

  List<AlephDocument> alephDocs = const [];
  bool alephLoading = true;

  List<PubMedPaper> pubmedPapers = const [];
  bool pubmedLoading = true;

  List<SemanticPaper> semanticPapers = const [];
  bool semanticLoading = true;

  List<EuVote> euVotes = const [];
  bool euVotesLoading = true;

  // ── Quellen vom 11.12.2026 ─────────────────────────────────────────────
  /// Netzwerk aus Wikidata ohne die nachgeladenen Kanten.
  NetworkGraph? networkBase;
  List<OpenOwnershipEntity> wikidataEdges = const [];

  List<AwSidejob> nebentaetigkeiten = const [];
  bool nebentaetigkeitenLoading = true;

  List<AwVote> abstimmungen = const [];
  bool abstimmungenLoading = true;

  List<EuAbgeordneter> euAbgeordnete = const [];
  bool euAbgeordneteLoading = true;

  List<TedNotice> ted = const [];
  bool tedLoading = true;

  List<StatTable> statistik = const [];
  bool statistikLoading = true;

  List<CorePaper> corePapers = const [];
  bool coreLoading = true;

  /// Den Archiv-Verlauf gibt es nur für Themen wie "bundestag.de".
  late final bool isWebAddress = kbWebAddress(topic) != null;
  List<WaybackSnapshot> archivVerlauf = const [];
  bool archivVerlaufLoading = true;

  _ThreadState({required this.topic});
}

// ═══════════════════════════════════════════════════════════════════════════
// STAGGERED CARD ANIMATION
// ═══════════════════════════════════════════════════════════════════════════

class _StaggeredCard extends StatefulWidget {
  final Widget child;
  final Duration delay;

  const _StaggeredCard({required this.child, required this.delay});

  @override
  State<_StaggeredCard> createState() => _StaggeredCardState();
}

class _StaggeredCardState extends State<_StaggeredCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _slide = Tween(begin: 24.0, end: 0.0).animate(
      CurvedAnimation(parent: _c, curve: Curves.easeOutCubic),
    );
    _fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    Future.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Transform.translate(
        offset: Offset(0, _slide.value),
        child: Opacity(opacity: _fade.value, child: widget.child),
      ),
    );
  }
}
