// "Ereignis-Vorhersage": calculated chances (earthquakes, sun), open
// questions to tip on, live data, the tips of everybody and the archive with
// verified outcomes. Nothing here is invented: every number names its source.

import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/utils/link_helfer.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/ereignis_aussichten.dart';
import '../../services/free_api_service.dart';
import '../../services/prediction_outcome_service.dart';
import '../../services/supabase_service.dart';
import '../../widgets/restriction_gate.dart';
import '../../widgets/wb/wb_behalten.dart';
import '../../widgets/wb_empty_text.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import 'kaninchenbau/services/kb_result.dart';
import 'kaninchenbau/widgets/kb_result_list.dart';
import 'recherche_tief/tiefer_graben_screen.dart';
import 'tools/prediction_markets_screen.dart';

const _accent = Color(0xFF1970FF);

/// Light blue for text on dark ground.
const _hell = Color(0xFF8FB8FF);

/// The tips of everybody and the own ones (true = yes).
class TippDaten {
  const TippDaten(this.stand, [this.meine = const {}]);
  final Map<String, TippStand> stand;
  final Map<String, bool> meine;
}

/// Reads and writes the tips. Tests and pictures bring their own.
class TippQuelle {
  const TippQuelle();

  bool get angemeldet => supabase.auth.currentUser != null;

  Future<TippDaten> laden() async {
    final zeilen = await supabase
        .from('prediction_votes')
        .select('prediction_id, vote')
        .order('updated_at', ascending: false)
        .limit(1000);
    final ich = supabase.auth.currentUser?.id;
    final eigene = ich == null
        ? const <Map<String, dynamic>>[]
        : await supabase
            .from('prediction_votes')
            .select('prediction_id, vote')
            .eq('user_id', ich);
    return TippDaten(zaehleTipps(zeilen), {
      for (final z in eigene)
        kbText(z['prediction_id']): (kbInt(z['vote']) ?? 0) > 0,
    });
  }

  /// One tip per person and question, a later one replaces it.
  Future<void> tippen(String frage, bool ja) =>
      supabase.from('prediction_votes').upsert({
        'prediction_id': frage,
        'vote': ja ? 1 : 0,
        'user_id': supabase.auth.currentUser!.id,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, onConflict: 'prediction_id,user_id');
}

class EventPredictorScreen extends StatefulWidget {
  const EventPredictorScreen({
    super.key,
    this.aussichten = const EreignisAussichten(),
    this.tipps = const TippQuelle(),
    this.reiter = 0,
  });

  final EreignisAussichten aussichten;
  final TippQuelle tipps;

  /// Tab to open first.
  final int reiter;

  @override
  State<EventPredictorScreen> createState() => _EventPredictorScreenState();
}

class _EventPredictorScreenState extends State<EventPredictorScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab =
      TabController(length: 5, vsync: this, initialIndex: widget.reiter);

  TippDaten? _daten;
  bool _tippFehler = false;

  /// Admins (admin/root_admin) can record what became of a question.
  bool _canResolve = false;

  /// Bumped after a saved verdict so the archive reloads.
  final _archiveVersion = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _ladeTipps();
    PredictionOutcomeService().currentUserCanResolve().then((can) {
      if (mounted && can) setState(() => _canResolve = true);
    }).catchError((Object e) {
      if (kDebugMode) debugPrint('predictor admin check: $e');
    });
  }

  @override
  void dispose() {
    _archiveVersion.dispose();
    _tab.dispose();
    super.dispose();
  }

  Future<void> _ladeTipps() async {
    if (_tippFehler) setState(() => _tippFehler = false);
    try {
      final daten = await widget.tipps.laden();
      if (mounted) setState(() => _daten = daten);
    } catch (e) {
      if (kDebugMode) debugPrint('prediction votes: $e');
      if (mounted) setState(() => _tippFehler = true);
    }
  }

  void _sage(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _tippen(OffeneFrage frage, bool ja) async {
    try {
      if (!widget.tipps.angemeldet) {
        _sage('Zum Tippen musst du angemeldet sein.');
        return;
      }
      await widget.tipps.tippen(frage.id, ja);
      if (!mounted) return;
      _sage('Dein Tipp ist gespeichert: ${ja ? 'Ja' : 'Nein'}.');
      await _ladeTipps();
    } catch (e) {
      if (kDebugMode) debugPrint('vote err: $e');
      if (mounted) {
        _sage('Dein Tipp wurde nicht gespeichert. '
            'Bitte versuch es später noch einmal.');
      }
    }
  }

  Future<void> _showResolveSheet(
      String id, String title, String timeframe) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      isScrollControlled: true,
      shape: const WBSlabShape(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => _ResolveSheet(
        predictionId: id,
        title: title,
        timeframe: timeframe,
      ),
    );
    if (saved != true || !mounted) return;
    _archiveVersion.value++;
    _sage('Ausgang gespeichert. Steht jetzt im Archiv.');
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'research_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.materie,
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.materie),
        backgroundColor: const Color(0xFF0549B4),
        elevation: 0,
        title: const Text('Ereignis-Vorhersage',
            maxLines: 1, overflow: TextOverflow.ellipsis),
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          indicatorColor: _accent,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 0),
          tabs: const [
            Tab(text: 'Aussichten'),
            Tab(text: 'Tippen'),
            Tab(text: 'Live'),
            Tab(text: 'Alle Tipps'),
            Tab(text: 'Archiv'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          WBBehalten(child: _AussichtenTab(widget.aussichten)),
          WBBehalten(
            child: _FragenTab(
              daten: _daten,
              fehler: _tippFehler,
              neuLaden: _ladeTipps,
              tippen: _tippen,
              eintragen: _canResolve ? _showResolveSheet : null,
            ),
          ),
          const WBBehalten(child: _LiveIndicatorsTab()),
          _AlleTippsTab(
              daten: _daten, fehler: _tippFehler, neuLaden: _ladeTipps),
          WBBehalten(child: _ArchivTab(version: _archiveVersion)),
        ],
      ),
    );
  }
}

/// Dark card of this page.
class _Karte extends StatelessWidget {
  const _Karte({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );
}

const _titel = TextStyle(
    color: Colors.white,
    fontSize: 17,
    height: 1.3,
    fontWeight: FontWeight.w700);
const _text = TextStyle(color: Colors.white70, fontSize: 14, height: 1.45);

/// A share between 0 and 1 as a calm bar.
class _Balken extends StatelessWidget {
  const _Balken(this.anteil);
  final double anteil;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: anteil.clamp(0.0, 1.0),
            minHeight: 6,
            color: _hell,
            backgroundColor: Colors.white12,
          ),
        ),
      );
}

// ─── AUSSICHTEN ──────────────────────────────────────────────────────────────

class _AussichtenTab extends StatefulWidget {
  const _AussichtenTab(this.quelle);
  final EreignisAussichten quelle;

  @override
  State<_AussichtenTab> createState() => _AussichtenTabState();
}

class _AussichtenTabState extends State<_AussichtenTab> {
  late Future<List<BebenAussicht>> _beben;
  late Future<SonnenAussicht> _sonne;
  late Future<SturmAussicht> _sturm;

  @override
  void initState() {
    super.initState();
    _starte();
  }

  void _starte() {
    // The cards show errors; ignore() only keeps them out of the log.
    _beben = widget.quelle.beben()..ignore();
    _sonne = widget.quelle.sonne()..ignore();
    _sturm = widget.quelle.sturm()..ignore();
  }

  Future<void> _neu() async {
    setState(_starte);
    for (final f in [_beben, _sonne, _sturm]) {
      try {
        await f;
      } catch (_) {
        // The card shows it.
      }
    }
  }

  Widget _lade<T>(Future<T> was, String fehler, Widget Function(T) zeige) =>
      FutureBuilder<T>(
        future: was,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const WissenLaden('Messwerte werden geladen …');
          }
          final wert = snap.data;
          if (snap.hasError || wert == null) {
            return WissenFehler(fehler, onRetry: _neu);
          }
          return zeige(wert);
        },
      );

  Widget _wert(String was, String zusatz, double prozent) => Padding(
        padding: const EdgeInsets.only(top: 14),
        child: MergeSemantics(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Text(was,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 15, height: 1.35)),
              ),
              const SizedBox(width: 12),
              Text(prozentText(prozent),
                  style: const TextStyle(
                      color: _hell, fontSize: 17, fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 6),
            _Balken(prozent / 100),
            const SizedBox(height: 6),
            Text(zusatz, style: _text),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _neu,
      color: _accent,
      child: ListView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const Text(
            'Diese Zahlen sind aus Messreihen gerechnet oder kommen vom '
            'Wetterdienst für das Weltall. Sie sagen, wie wahrscheinlich '
            'etwas ist, nicht, dass es passiert.',
            style: _text,
          ),
          const SizedBox(height: 16),
          _Karte(children: [
            const Text('Starke Erdbeben', style: _titel),
            _lade<List<BebenAussicht>>(
              _beben,
              'Die Erdbebenwarte antwortet gerade nicht.',
              (liste) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final b in liste)
                      _wert(
                          b.was,
                          'Mindestens eines ${b.zeitraum}. Seit $bebenSeit gab es '
                          '${b.anzahl} solche Beben.',
                          b.prozent),
                  ]),
            ),
            const SizedBox(height: 12),
            const Text(
              'Ort und Tag eines einzelnen Bebens kann niemand vorhersagen. '
              'Die Rechnung nimmt an, dass Beben so häufig bleiben wie bisher '
              'und nicht voneinander abhängen.',
              style: _text,
            ),
            const QuelleLink(
                'USGS', 'https://earthquake.usgs.gov/earthquakes/search/'),
          ]),
          _Karte(children: [
            const Text('Ausbrüche auf der Sonne', style: _titel),
            _lade<SonnenAussicht>(
              _sonne,
              'Die Vorhersage für die Sonne ist gerade nicht erreichbar.',
              (s) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _wert(
                        'Starker Ausbruch (Klasse M) innerhalb eines Tages',
                        'Einen Tag später: ${prozentText(s.stark[1].toDouble())}, '
                            'zwei Tage später: ${prozentText(s.stark[2].toDouble())}.',
                        s.stark[0].toDouble()),
                    _wert(
                        'Sehr starker Ausbruch (Klasse X) innerhalb eines Tages',
                        'Einen Tag später: '
                            '${prozentText(s.sehrStark[1].toDouble())}, zwei Tage '
                            'später: ${prozentText(s.sehrStark[2].toDouble())}.',
                        s.sehrStark[0].toDouble()),
                    const SizedBox(height: 10),
                    Text('Vorhersage vom ${kbDay(s.datum)}', style: _text),
                  ]),
            ),
            const QuelleLink(
                'NOAA', 'https://www.spaceweather.gov/products/3-day-forecast'),
          ]),
          _Karte(children: [
            const Text('Sonnensturm und Polarlicht', style: _titel),
            _lade<SturmAussicht>(
              _sturm,
              'Die Vorhersage für das Magnetfeld ist gerade nicht erreichbar.',
              (s) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(s.text,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 15, height: 1.45)),
                    const SizedBox(height: 8),
                    Text(
                      'Höchster Wert der nächsten Tage: '
                      'Kp ${s.kp.toStringAsFixed(1).replaceFirst('.', ',')} von 9, '
                      'am ${kbDay(s.wann)}.',
                      style: _text,
                    ),
                  ]),
            ),
            const QuelleLink('NOAA',
                'https://www.spaceweather.gov/products/planetary-k-index'),
          ]),
          _Karte(children: [
            const Text('Was andere erwarten', style: _titel),
            const SizedBox(height: 6),
            const Text(
              'Auf Wettmärkten setzen Menschen Geld auf Politik, Wirtschaft '
              'und Sport. Daraus entsteht ein Meinungsbild, kein Wissen. Hier '
              'kannst du nur lesen, nicht wetten.',
              style: _text,
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                  foregroundColor: _hell,
                  side: const BorderSide(color: Colors.white24),
                  minimumSize: const Size(48, 48)),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const PredictionMarketsScreen())),
              child: const Text('Prognosen ansehen'),
            ),
          ]),
        ],
      ),
    );
  }
}

// ─── TIPPEN ──────────────────────────────────────────────────────────────────

class _FragenTab extends StatefulWidget {
  const _FragenTab({
    required this.daten,
    required this.fehler,
    required this.neuLaden,
    required this.tippen,
    this.eintragen,
  });

  final TippDaten? daten;
  final bool fehler;
  final Future<void> Function() neuLaden;
  final Future<void> Function(OffeneFrage frage, bool ja) tippen;

  /// Admins only: record the outcome (id, title, period).
  final Future<void> Function(String id, String titel, String zeitraum)?
      eintragen;

  @override
  State<_FragenTab> createState() => _FragenTabState();
}

class _FragenTabState extends State<_FragenTab> {
  final _suche = TextEditingController();
  FragenThema? _thema;
  String? _speichert;

  @override
  void dispose() {
    _suche.dispose();
    super.dispose();
  }

  List<OffeneFrage> get _sichtbar {
    final q = _suche.text.trim().toLowerCase();
    return [
      for (final f in offeneFragen)
        if ((_thema == null || f.thema == _thema) &&
            (q.isEmpty ||
                '${f.titel} ${f.messung} ${f.suche}'.toLowerCase().contains(q)))
          f,
    ];
  }

  Future<void> _tippe(OffeneFrage f, bool ja) async {
    setState(() => _speichert = f.id);
    await widget.tippen(f, ja);
    if (mounted) setState(() => _speichert = null);
  }

  Widget _chip(String label, FragenThema? thema) => ChoiceChip(
        label: Text(label),
        selected: _thema == thema,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        onSelected: (_) => setState(() => _thema = thema),
      );

  Widget _antwort(OffeneFrage f, bool ja) {
    final meine = widget.daten?.meine[f.id] == ja;
    final style = FilledButton.styleFrom(
      backgroundColor: meine ? _accent : Colors.white.withValues(alpha: 0.08),
      foregroundColor: Colors.white,
      disabledForegroundColor: Colors.white60,
      minimumSize: const Size(48, 48),
    );
    return Expanded(
      child: Semantics(
        selected: meine,
        child: FilledButton(
          style: style,
          onPressed: _speichert != null ? null : () => _tippe(f, ja),
          child: Text(ja ? 'Ja' : 'Nein'),
        ),
      ),
    );
  }

  Widget _karte(OffeneFrage f) {
    final stand = widget.daten?.stand[f.id];
    final laeuft = f.laeuft(DateTime.now());
    final meine = widget.daten?.meine[f.id];
    return _Karte(children: [
      Text('${f.thema.label} · bis ${kbDay(f.letzterTag)}', style: _text),
      const SizedBox(height: 4),
      Text(f.titel, style: _titel),
      const SizedBox(height: 10),
      Text('So wird entschieden: ${f.messung}', style: _text),
      const SizedBox(height: 8),
      Text('Bisher: ${f.bisher}', style: _text),
      QuelleLink(f.quelle, f.url),
      const SizedBox(height: 8),
      if (laeuft)
        Row(children: [
          _antwort(f, true),
          const SizedBox(width: 10),
          _antwort(f, false),
        ])
      else
        const Text(
            'Der Zeitraum ist vorbei. Der Ausgang steht im Archiv, sobald er '
            'geprüft ist.',
            style: _text),
      const SizedBox(height: 10),
      if (stand != null && stand.alle > 0) ...[
        _Balken(stand.anteilJa),
        const SizedBox(height: 6),
      ],
      Text(
        [
          if (meine != null) 'Dein Tipp: ${meine ? 'Ja' : 'Nein'}',
          if (stand != null && stand.alle > 0)
            '${stand.ja} für Ja, ${stand.nein} für Nein'
          else if (widget.daten != null)
            'Noch kein Tipp',
        ].join(' · '),
        style: _text,
      ),
      Wrap(children: [
        TextButton(
          style: TextButton.styleFrom(
              foregroundColor: _hell,
              padding: EdgeInsets.zero,
              minimumSize: const Size(48, 48)),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => TieferGrabenScreen(topic: f.suche))),
          child: const Text('Quellen dazu suchen'),
        ),
        if (widget.eintragen != null) ...[
          const SizedBox(width: 16),
          _eintragen(f.id, f.titel, 'bis ${kbDay(f.letzterTag)}'),
        ],
      ]),
    ]);
  }

  Widget _eintragen(String id, String titel, String zeitraum) =>
      TextButton.icon(
        icon: const Icon(Icons.edit_note, size: 18),
        label: const Text('Ausgang eintragen (Admin)'),
        style: TextButton.styleFrom(
            foregroundColor: Colors.amber,
            padding: EdgeInsets.zero,
            minimumSize: const Size(48, 48)),
        onPressed: () => widget.eintragen!(id, titel, zeitraum),
      );

  @override
  Widget build(BuildContext context) {
    final fragen = _sichtbar;
    return RefreshIndicator(
      onRefresh: widget.neuLaden,
      color: _accent,
      child: ListView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const Text(
            'Was glaubst du? Jede Frage hat ein festes Ende und eine Quelle, '
            'an der sich der Ausgang prüfen lässt. Deinen Tipp kannst du bis '
            'dahin ändern.',
            style: _text,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _suche,
            style: const TextStyle(color: Colors.white),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Frage suchen',
              hintStyle: const TextStyle(color: Colors.white60),
              prefixIcon: const Icon(Icons.search, color: Colors.white54),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.white12),
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, children: [
            _chip('Alle', null),
            for (final t in FragenThema.values) _chip(t.label, t),
          ]),
          const SizedBox(height: 10),
          if (widget.fehler)
            WissenFehler('Die Tipps konnten nicht geladen werden.',
                onRetry: widget.neuLaden),
          if (fragen.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('Dazu gibt es keine Frage.', style: _text),
            ),
          for (final f in fragen) _karte(f),
          if (_thema == null && _suche.text.trim().isEmpty)
            _Karte(children: [
              const Text('Frühere Themen', style: _titel),
              const SizedBox(height: 6),
              const Text(
                'Diese Themen waren zu ungenau, um sie klar zu entscheiden. '
                'Tippen geht hier nicht mehr. Geprüfte Ausgänge stehen im '
                'Archiv.',
                style: _text,
              ),
              for (final e in frueheresThema.entries) ...[
                const SizedBox(height: 12),
                Text('${e.value.$1} (${e.value.$2})',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 15, height: 1.4)),
                if (widget.eintragen != null)
                  _eintragen(e.key, e.value.$1, e.value.$2),
              ],
            ]),
        ],
      ),
    );
  }
}

// ─── LIVE-INDIKATOREN-TAB ────────────────────────────────────────────────────

class _LiveIndicatorsTab extends StatefulWidget {
  const _LiveIndicatorsTab();

  @override
  State<_LiveIndicatorsTab> createState() => _LiveIndicatorsTabState();
}

class _LiveIndicatorsTabState extends State<_LiveIndicatorsTab>
    with SingleTickerProviderStateMixin {
  late final TabController _sub;
  final _api = FreeApiService.instance;

  KbResult<GdeltArticle>? _gdelt;
  KbResult<Earthquake>? _quakes;
  KbResult<Map<String, dynamic>>? _flares;
  KbResult<GuardianArticle>? _news;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _sub = TabController(length: 4, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _sub.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final gdelt = guardKb<GdeltArticle>(() async => KbResult(
        await _api.fetchGdeltEvents(
            query: '(crisis OR election OR conflict)',
            limit: 50,
            strict: true)));
    final quakes = guardKb<Earthquake>(
        () async => KbResult(await _api.fetchEarthquakes(strict: true)));
    final flares = guardKb<Map<String, dynamic>>(() async {
      final data = await kbGetJson(Uri.parse(
              'https://services.swpc.noaa.gov/json/goes/primary/xray-flares-7-day.json'))
          as List;
      return KbResult(data.whereType<Map<String, dynamic>>().toList().reversed);
    });
    final news = guardKb<GuardianArticle>(() async => KbResult(
        await _api.fetchGuardianNews('forecast', limit: 50, strict: true)));
    final gdeltResult = await gdelt;
    final quakeResult = await quakes;
    final flareResult = await flares;
    final newsResult = await news;
    if (!mounted) return;
    setState(() {
      _gdelt = gdeltResult;
      _quakes = quakeResult;
      _flares = flareResult;
      _news = newsResult;
      _loading = false;
    });
  }

  static String _count(KbResult<Object?>? items) =>
      items == null || items.failed ? '–' : kbCount(items);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.black54,
          child: TabBar(
            controller: _sub,
            indicatorColor: _accent,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            isScrollable: true,
            labelStyle:
                const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            tabs: [
              Tab(text: 'GDELT (${_count(_gdelt)})'),
              Tab(text: 'Beben (${_count(_quakes)})'),
              Tab(text: 'Sonne (${_count(_flares)})'),
              Tab(text: 'Guardian (${_count(_news)})'),
            ],
          ),
        ),
        if (_loading) const LinearProgressIndicator(color: _accent),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            color: _accent,
            child: TabBarView(
              controller: _sub,
              children: [
                _gdeltList(),
                _quakeList(),
                _flareList(),
                _newsList(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _list<T>(
    KbResult<T>? items,
    String empty,
    Widget Function(T item) builder,
  ) =>
      ListView(
        padding: const EdgeInsets.all(12),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (items != null)
            KbResultList<T>(
              items: items,
              first: 20,
              builder: builder,
              empty: _empty(empty),
            ),
        ],
      );

  Widget _gdeltList() => _list<GdeltArticle>(
        _gdelt,
        'Keine GDELT-Meldungen.',
        (a) => _tile(
            title: a.title,
            subtitle: '${a.domain} - ${a.seendate}',
            url: a.url,
            icon: Icons.public,
            color: Colors.orange),
      );

  Widget _quakeList() => _list<Earthquake>(
        _quakes,
        'Keine signifikanten Beben in den letzten 7 Tagen.',
        (q) => _tile(
            title: '${q.magnitudeLabel} M${q.magnitude.toStringAsFixed(1)}',
            subtitle:
                '${q.place} - ${q.time.toIso8601String().substring(0, 16)}',
            url: q.url,
            icon: Icons.terrain,
            color: q.magnitude >= 7
                ? Colors.red
                : q.magnitude >= 6
                    ? Colors.orange
                    : Colors.yellow),
      );

  Widget _flareList() => _list<Map<String, dynamic>>(
        _flares,
        'Keine Sonneneruptionen in den letzten 7 Tagen.',
        (f) => _tile(
            title: 'Sonneneruption Klasse ${f['max_class'] ?? 'unbekannt'}',
            subtitle: '${kbText(f['begin_time']).replaceFirst('T', ' ')}'
                ' - NOAA GOES-${f['satellite'] ?? ''}',
            url: 'https://www.swpc.noaa.gov/products/goes-x-ray-flux',
            icon: Icons.wb_sunny,
            color: Colors.amber),
      );

  Widget _newsList() => _list<GuardianArticle>(
        _news,
        'Keine Guardian-Artikel.',
        (a) => _tile(
            title: a.webTitle,
            subtitle: [
              a.sectionName ?? '',
              kbDay(DateTime.tryParse(a.webPublicationDate ?? '')),
            ].where((t) => t.isNotEmpty).join(' - '),
            url: a.webUrl,
            icon: Icons.article,
            color: Colors.cyan),
      );

  Widget _tile({
    required String title,
    required String subtitle,
    required String? url,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: WBBoxDecoration(
        world: WBWorld.materie,
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title,
            style: const TextStyle(color: Colors.white, fontSize: 14)),
        subtitle: Text(subtitle,
            style: const TextStyle(color: Colors.white60, fontSize: 14)),
        trailing: url == null
            ? null
            : const Icon(Icons.open_in_new, color: Colors.white38, size: 16),
        onTap: url == null
            ? null
            : () async {
                final uri = Uri.parse(url);
                if (await kannOeffnen(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
      ),
    );
  }

  Widget _empty(String msg) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(msg,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5), fontSize: 14)),
        ),
      );
}

// ─── ALLE TIPPS ──────────────────────────────────────────────────────────────

class _AlleTippsTab extends StatelessWidget {
  const _AlleTippsTab({
    required this.daten,
    required this.fehler,
    required this.neuLaden,
  });

  final TippDaten? daten;
  final bool fehler;
  final Future<void> Function() neuLaden;

  @override
  Widget build(BuildContext context) {
    final d = daten;
    if (d == null && !fehler) return const WBLoading(world: WBWorld.materie);
    final rang = (d?.stand.entries.toList() ?? [])
      ..sort((a, b) => b.value.alle.compareTo(a.value.alle));
    return RefreshIndicator(
      onRefresh: neuLaden,
      color: _accent,
      child: ListView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (fehler)
            WissenFehler('Die Tipps konnten nicht geladen werden.',
                onRetry: neuLaden)
          else if (rang.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'Noch hat niemand getippt. Unter „Tippen“ kannst du den '
                'Anfang machen.',
                style: _text,
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.only(bottom: 14),
              child: Text(
                'Das glauben die Menschen in der App. Ein Meinungsbild, keine '
                'Vorhersage.',
                style: _text,
              ),
            ),
          for (final e in rang)
            _Karte(children: [
              Text(fragenTitel(e.key), style: _titel),
              const SizedBox(height: 10),
              _Balken(e.value.anteilJa),
              const SizedBox(height: 6),
              Text('${e.value.ja} für Ja, ${e.value.nein} für Nein',
                  style: _text),
            ]),
        ],
      ),
    );
  }
}

// ─── ARCHIV-TAB ──────────────────────────────────────────────────────────────

class _ArchivTab extends StatefulWidget {
  const _ArchivTab({required this.version});

  /// Changes after an admin saved a verdict.
  final ValueListenable<int> version;

  @override
  State<_ArchivTab> createState() => _ArchivTabState();
}

class _ArchivTabState extends State<_ArchivTab> {
  List<Map<String, dynamic>> _outcomes = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.version.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    widget.version.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final client = supabase;
      final res = await client
          .from('prediction_outcomes')
          .select()
          // Columns per v97: outcome, evidence_text, evidence_url,
          // verified_at. resolved_at/was_correct/notes never existed.
          .order('created_at', ascending: false)
          .limit(50);
      if (!mounted) return;
      setState(() {
        _outcomes = (res as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        _loading = false;
      });
    } catch (e) {
      if (kDebugMode) debugPrint('prediction outcomes: $e');
      if (!mounted) return;
      setState(() {
        _outcomes = [];
        _loading = false;
        _error = 'Das Archiv konnte nicht geladen werden. '
            'Zum Neuladen nach unten ziehen.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const WBLoading(world: WBWorld.materie);
    }
    if (_outcomes.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        color: const Color(0xFF2196F3),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Column(
                children: [
                  Icon(Icons.archive_outlined,
                      color: Colors.white.withValues(alpha: 0.3), size: 64),
                  const SizedBox(height: 12),
                  WBEmptyText(
                      _error ??
                          'Noch keine aufgelösten Vorhersagen. '
                              'Sobald ein Admin den Ausgang einer Vorhersage '
                              'einträgt, steht sie hier.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      color: const Color(0xFF2196F3),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _outcomes.length,
        itemBuilder: (_, i) {
          final o = _outcomes[i];
          final outcome = o['outcome']?.toString() ?? 'offen';
          final correct = outcome == 'eingetreten';
          final color = switch (outcome) {
            'eingetreten' => Colors.green,
            'nicht_eingetreten' => Colors.red,
            'teilweise' => Colors.amber,
            _ => Colors.blueGrey,
          };
          final date = DateTime.tryParse(
              (o['verified_at'] ?? o['created_at'] ?? '').toString());
          final evidence = o['evidence_text']?.toString();
          final source = o['evidence_url']?.toString();
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: WBBoxDecoration(
              world: WBWorld.materie,
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                        correct
                            ? Icons.check_circle
                            : outcome == 'nicht_eingetreten'
                                ? Icons.cancel
                                : outcome == 'teilweise'
                                    ? Icons.remove_circle_outline
                                    : Icons.help_outline,
                        color: color,
                        size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        fragenTitel(kbText(o['prediction_id'])),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(
                        date == null
                            ? ''
                            : '${date.day.toString().padLeft(2, '0')}.'
                                '${date.month.toString().padLeft(2, '0')}.'
                                '${date.year}',
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                    switch (outcome) {
                      'eingetreten' => 'Eingetreten',
                      'nicht_eingetreten' => 'Nicht eingetreten',
                      'teilweise' => 'Teilweise eingetreten',
                      _ => 'Noch offen',
                    },
                    style: TextStyle(color: color, fontSize: 13)),
                if (evidence != null && evidence.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(evidence,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 14)),
                ],
                if (source != null && source.startsWith('http')) ...[
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () => launchUrl(Uri.parse(source),
                        mode: LaunchMode.externalApplication),
                    child: Row(children: [
                      const Icon(Icons.link, color: Colors.white54, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                            'Quelle: ${Uri.tryParse(source)?.host ?? source}',
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 13)),
                      ),
                    ]),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─── ADMIN: AUSGANG EINTRAGEN ────────────────────────────────────────────────

/// Admin sheet: pick what became of a prediction, give a reason or source,
/// save through the worker. Pops `true` once saved.
class _ResolveSheet extends StatefulWidget {
  const _ResolveSheet({
    required this.predictionId,
    required this.title,
    required this.timeframe,
  });

  final String predictionId;
  final String title;
  final String timeframe;

  @override
  State<_ResolveSheet> createState() => _ResolveSheetState();
}

class _ResolveSheetState extends State<_ResolveSheet> {
  final _text = TextEditingController();
  final _url = TextEditingController();
  String _outcome = 'eingetreten';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    _url.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_outcome != 'offen' &&
        _text.text.trim().isEmpty &&
        _url.text.trim().isEmpty) {
      setState(() => _error = 'Bitte nenne eine Begründung oder eine Quelle.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await PredictionOutcomeService().save(
        predictionId: widget.predictionId,
        outcome: _outcome,
        evidenceText: _text.text,
        evidenceUrl: _url.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on PredictionOutcomeException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.message;
        });
      }
    }
  }

  InputDecoration _field(String label, String hint) => InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: Colors.white70),
        hintStyle: const TextStyle(color: Colors.white60),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Ausgang eintragen',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('${widget.title} (${widget.timeframe})',
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in predictionOutcomeLabels.entries)
                  ChoiceChip(
                    label: Text(e.value),
                    selected: _outcome == e.key,
                    onSelected:
                        _busy ? null : (_) => setState(() => _outcome = e.key),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _text,
              enabled: !_busy,
              maxLines: 3,
              maxLength: 1000,
              style: const TextStyle(color: Colors.white),
              decoration: _field('Begründung',
                  'Was ist tatsächlich passiert? Kurz und belegbar.'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _url,
              enabled: !_busy,
              keyboardType: TextInputType.url,
              style: const TextStyle(color: Colors.white),
              decoration: _field('Quelle (Link)', 'https://...'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!,
                  style: const TextStyle(color: Colors.amber, fontSize: 14)),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(_busy ? 'Speichert ...' : 'Speichern'),
            ),
          ],
        ),
      ),
    );
  }
}
