import 'dart:async';
import 'dart:convert';

import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:weltenbibliothek/widgets/wb/wb_satellite_map.dart';

import '../../../config/api_config.dart';
import '../../../utils/map_clustering_helper.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/materie/osint_source_banner.dart';
import '../../../widgets/wb_skeleton.dart';
import 'naturphaenomene_detail.dart';
import 'naturphaenomene_wissen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Naturphaenomene (Welt Ursprung, "Lebendiger Planet").
// N1 world map + filters, N3 earthquakes (USGS) + volcanoes (Smithsonian GVP),
// N2 detail pages, N4 explanations. Three independent sources: if one fails,
// the others keep working.
// ─────────────────────────────────────────────────────────────────────────────

/// One earthquake from `/api/planet/quakes`.
class QuakeItem {
  const QuakeItem({
    required this.id,
    required this.mag,
    required this.place,
    required this.time,
    required this.depthKm,
    required this.lat,
    required this.lon,
    required this.tsunami,
    required this.felt,
    required this.alert,
    required this.url,
  });

  final String id;
  final double mag;
  final String place;
  final DateTime? time;
  final double? depthKm;
  final double? lat;
  final double? lon;
  final bool tsunami;
  final int? felt;
  final String alert;
  final String url;

  bool get hasPosition => npValidLatLon(lat, lon);

  static QuakeItem fromJson(Map<String, dynamic> j) {
    final placeDe = (j['placeDe'] ?? '').toString();
    final t = j['tsunami'];
    final felt = j['felt'];
    return QuakeItem(
      id: (j['id'] ?? '').toString(),
      mag: npDouble(j['mag']) ?? 0,
      place: placeDe.isNotEmpty ? placeDe : (j['place'] ?? '').toString(),
      time: npParseDate(j['time']),
      depthKm: npDouble(j['depthKm']),
      lat: npDouble(j['lat']),
      lon: npDouble(j['lon']),
      tsunami: t == true || t == 1 || t == '1' || t == 'true',
      felt: felt is num ? felt.toInt() : null,
      alert: (j['alert'] ?? '').toString(),
      url: (j['url'] ?? '').toString(),
    );
  }
}

/// One volcano report from `/api/planet/volcanoes`.
class VolcanoItem {
  const VolcanoItem({
    required this.name,
    required this.country,
    required this.lat,
    required this.lon,
    required this.summary,
    required this.dateRaw,
    required this.date,
    required this.url,
  });

  final String name;
  final String country;
  final double? lat;
  final double? lon;
  final String summary;
  final String dateRaw;
  final DateTime? date;
  final String url;

  bool get hasPosition => npValidLatLon(lat, lon);

  String get dateText => date != null ? npFormatDate(date!) : dateRaw;

  static VolcanoItem fromJson(Map<String, dynamic> j) {
    final raw = (j['date'] ?? '').toString();
    return VolcanoItem(
      name: (j['name'] ?? '').toString(),
      country: (j['country'] ?? '').toString(),
      lat: npDouble(j['lat']),
      lon: npDouble(j['lon']),
      summary: (j['summary'] ?? '').toString(),
      dateRaw: raw,
      date: npParseDate(raw),
      url: (j['url'] ?? '').toString(),
    );
  }
}

/// Load state of one source.
class _Feed<T> {
  bool loading = true;
  String? error;
  List<T> items = <T>[];
  String source = '';
}

/// "vor 2 Std."
String npRelativeTime(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.isNegative || d.inMinutes < 1) return 'gerade eben';
  if (d.inMinutes < 60) return 'vor ${d.inMinutes} Min.';
  if (d.inHours < 24) return 'vor ${d.inHours} Std.';
  if (d.inDays == 1) return 'vor 1 Tag';
  if (d.inDays < 7) return 'vor ${d.inDays} Tagen';
  return npFormatDate(t.toLocal());
}

String _clockTime(DateTime t) {
  final l = t.toLocal();
  return '${npFormatDate(l)}, ${l.hour.toString().padLeft(2, '0')}:'
      '${l.minute.toString().padLeft(2, '0')} Uhr';
}

/// Sortable row in the combined list.
class _ListEntry {
  const _ListEntry(this.date, this.child);
  final DateTime? date;
  final Widget child;
}

class NaturePhenomenaScreen extends StatefulWidget {
  const NaturePhenomenaScreen({super.key});

  @override
  State<NaturePhenomenaScreen> createState() => _NaturePhenomenaScreenState();
}

class _NaturePhenomenaScreenState extends State<NaturePhenomenaScreen> {
  final _Feed<NatureEvent> _events = _Feed<NatureEvent>();
  final _Feed<QuakeItem> _quakes = _Feed<QuakeItem>();
  final _Feed<VolcanoItem> _volcanoes = _Feed<VolcanoItem>();

  bool _showMap = true;

  /// null = all kinds; otherwise a [PhenomenonKind.id].
  String? _filter;

  /// false = last day from M 2.5, true = last week from M 4.5.
  bool _quakeWeek = false;
  int _quakeRequest = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_loadAll());
  }

  Future<void> _loadAll() async {
    await Future.wait<void>([_loadEvents(), _loadQuakes(), _loadVolcanoes()]);
  }

  /// GET worker JSON. Throws on HTTP or format errors.
  Future<Map<String, dynamic>> _getJson(String path) async {
    final uri = Uri.parse('${ApiConfig.workerUrl}$path');
    final resp = await http.get(uri).timeout(const Duration(seconds: 25));
    if (resp.statusCode != 200) throw Exception('HTTP ${resp.statusCode}');
    final data = jsonDecode(resp.body);
    if (data is! Map) throw const FormatException('Unerwartete Antwort');
    return Map<String, dynamic>.from(data);
  }

  /// Reads `items` with [map]; a server `error` with no items counts as error.
  List<T> _parseItems<T>(
      Map<String, dynamic> data, T Function(Map<String, dynamic>) map) {
    final list = data['items'];
    final items = <T>[];
    if (list is List) {
      for (final e in list.whereType<Map>()) {
        try {
          items.add(map(Map<String, dynamic>.from(e)));
        } catch (_) {
          // Skip a single malformed entry instead of losing the whole list.
        }
      }
    }
    final err = (data['error'] ?? '').toString();
    if (items.isEmpty && err.isNotEmpty) throw _ServerError(err);
    return items;
  }

  String _errorText(Object e, String what) {
    if (e is _ServerError) return '$what: ${e.message}';
    if (e is TimeoutException) {
      return '$what: Zeitüberschreitung. Bitte erneut versuchen.';
    }
    return '$what konnten nicht geladen werden. Bitte Verbindung prüfen.';
  }

  Future<void> _loadEvents() async {
    if (mounted) {
      setState(() {
        _events.loading = true;
        _events.error = null;
      });
    }
    try {
      final data = await _getJson('/api/planet/events');
      final items = _parseItems(data, NatureEvent.fromJson);
      items.sort((a, b) => _cmpDateDesc(a.last ?? a.start, b.last ?? b.start));
      if (!mounted) return;
      setState(() {
        _events.items = items;
        _events.source = (data['source'] ?? 'NASA EONET').toString();
      });
    } catch (e) {
      if (mounted) {
        setState(() => _events.error = _errorText(e, 'Naturereignisse'));
      }
    } finally {
      if (mounted) setState(() => _events.loading = false);
    }
  }

  Future<void> _loadQuakes() async {
    final req = ++_quakeRequest;
    if (mounted) {
      setState(() {
        _quakes.loading = true;
        _quakes.error = null;
      });
    }
    final path = _quakeWeek
        ? '/api/planet/quakes?min=4.5&period=week'
        : '/api/planet/quakes?min=2.5&period=day';
    try {
      final data = await _getJson(path);
      final items = _parseItems(data, QuakeItem.fromJson);
      items.sort((a, b) => _cmpDateDesc(a.time, b.time));
      if (!mounted || req != _quakeRequest) return;
      setState(() {
        _quakes.items = items;
        _quakes.source = (data['source'] ?? 'USGS').toString();
      });
    } catch (e) {
      if (mounted && req == _quakeRequest) {
        setState(() {
          _quakes.items = <QuakeItem>[];
          _quakes.error = _errorText(e, 'Erdbeben');
        });
      }
    } finally {
      if (mounted && req == _quakeRequest) {
        setState(() => _quakes.loading = false);
      }
    }
  }

  Future<void> _loadVolcanoes() async {
    if (mounted) {
      setState(() {
        _volcanoes.loading = true;
        _volcanoes.error = null;
      });
    }
    try {
      final data = await _getJson('/api/planet/volcanoes');
      final items = _parseItems(data, VolcanoItem.fromJson);
      items.sort((a, b) => _cmpDateDesc(a.date, b.date));
      if (!mounted) return;
      setState(() {
        _volcanoes.items = items;
        _volcanoes.source =
            (data['source'] ?? 'Smithsonian Global Volcanism Program')
                .toString();
      });
    } catch (e) {
      if (mounted) {
        setState(() => _volcanoes.error = _errorText(e, 'Vulkanberichte'));
      }
    } finally {
      if (mounted) setState(() => _volcanoes.loading = false);
    }
  }

  static int _cmpDateDesc(DateTime? a, DateTime? b) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return b.compareTo(a);
  }

  void _setQuakeWeek(bool week) {
    if (week == _quakeWeek) return;
    setState(() => _quakeWeek = week);
    unawaited(_loadQuakes());
  }

  // ── Filtering ─────────────────────────────────────────────────────────────

  bool get _showQuakes => _filter == null || _filter == kKindQuake.id;
  bool get _showVolcanoes => _filter == null || _filter == kKindVolcano.id;

  List<NatureEvent> get _visibleEvents => _filter == null
      ? _events.items
      : _events.items.where((e) => e.category == _filter).toList();

  int _countFor(PhenomenonKind k) {
    var n = _events.items.where((e) => e.category == k.id).length;
    if (k.id == kKindQuake.id) n += _quakes.items.length;
    if (k.id == kKindVolcano.id) n += _volcanoes.items.length;
    return n;
  }

  // ── Navigation / sheets ───────────────────────────────────────────────────

  void _openEvent(NatureEvent e) {
    unawaited(Navigator.of(context).push(
      MaterialPageRoute<void>(
          builder: (_) => NatureEventDetailScreen(event: e)),
    ));
  }

  void _openQuake(QuakeItem q) {
    final alertLabel = quakeAlertLabel(q.alert);
    unawaited(_showSheet(
      icon: kKindQuake.icon,
      color: quakeMagColor(q.mag),
      title: 'Erdbeben der Stärke ${npNum(q.mag)}',
      lines: [
        if (q.place.isNotEmpty) q.place,
        if (q.time != null)
          '${_clockTime(q.time!)} (${npRelativeTime(q.time!)})',
        if (q.depthKm != null) 'Herdtiefe: ${npNum(q.depthKm!)} km',
        if (q.hasPosition) npFormatCoords(q.lat!, q.lon!),
        if (q.felt != null && q.felt! > 0)
          'Gespürt-Meldungen bei USGS: ${q.felt}',
        if (q.tsunami)
          'Tsunami-Hinweis: Beben im Meer, von den Warnzentren geprüft.',
        if (alertLabel.isNotEmpty) alertLabel,
      ],
      url: q.url,
      linkLabel: 'Bericht bei USGS öffnen',
      kind: kKindQuake,
      extra: kQuakeExtraNote,
      sourceText: 'Quelle: U.S. Geological Survey (USGS), '
          'Earthquake Hazards Program.',
    ));
  }

  void _openVolcano(VolcanoItem v) {
    unawaited(_showSheet(
      icon: kKindVolcano.icon,
      color: kKindVolcano.color,
      title: v.name.isEmpty ? 'Vulkan' : v.name,
      lines: [
        if (v.country.isNotEmpty) v.country,
        if (v.dateText.isNotEmpty) 'Bericht: ${v.dateText}',
        if (v.hasPosition) npFormatCoords(v.lat!, v.lon!),
        if (v.summary.isNotEmpty) v.summary,
      ],
      url: v.url,
      linkLabel: 'Wochenbericht beim Smithsonian GVP öffnen',
      kind: kKindVolcano,
      sourceText: 'Quelle: Smithsonian Institution, Global Volcanism '
          'Program - Weekly Volcanic Activity Report (mit USGS).',
    ));
  }

  Future<void> _showSheet({
    required IconData icon,
    required Color color,
    required String title,
    required List<String> lines,
    required String url,
    required String linkLabel,
    required PhenomenonKind kind,
    required String sourceText,
    String? extra,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: kNpSurface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.85,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(icon, color: color, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                  ),
                ]),
                const SizedBox(height: 12),
                for (final l in lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(l,
                        style: const TextStyle(
                            color: kNpMuted, fontSize: 15, height: 1.45)),
                  ),
                if (url.startsWith('http')) ...[
                  const SizedBox(height: 6),
                  TextButton.icon(
                    onPressed: () => npOpenLink(ctx, url),
                    icon: const Icon(Icons.open_in_new_rounded,
                        color: kNpCyan, size: 18),
                    label: Text(linkLabel,
                        style: const TextStyle(color: kNpCyan, fontSize: 14)),
                  ),
                ],
                const SizedBox(height: 10),
                PhenomenonInfoCard(kind: kind, extra: extra),
                Text(sourceText,
                    style: const TextStyle(
                        color: kNpMuted, fontSize: 14, height: 1.4)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final anyLoading = _events.loading || _quakes.loading || _volcanoes.loading;
    return WBScaffold(
      world: WBWorld.ursprung,
      backgroundColor: kNpBg,
      appBar: WBGlassAppBar(
        world: WBWorld.ursprung,
        titleWidget: const Row(children: [
          Icon(Icons.public_rounded, color: kNpCyan, size: 18),
          SizedBox(width: 8),
          Flexible(
            child: Text('Naturphänomene',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: kNpCyan),
            tooltip: 'Aktualisieren',
            onPressed: anyLoading ? null : _loadAll,
          ),
        ],
      ),
      body: Column(
        children: [
          _controls(),
          _statusStrip(),
          Expanded(child: _showMap ? _mapView() : _listView()),
        ],
      ),
    );
  }

  Widget _controls() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _SegmentToggle(
                labels: const ['Karte', 'Liste'],
                icons: const [Icons.map_rounded, Icons.list],
                selected: _showMap ? 0 : 1,
                semanticsPrefix: 'Ansicht',
                onChanged: (i) => setState(() => _showMap = i == 0),
              ),
              if (_showQuakes)
                _SegmentToggle(
                  labels: const ['Tag ab 2,5', 'Woche ab 4,5'],
                  selected: _quakeWeek ? 1 : 0,
                  semanticsPrefix: 'Erdbeben-Zeitraum',
                  onChanged: (i) => _setQuakeWeek(i == 1),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 30 + MediaQuery.textScalerOf(context).scale(18),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _FilterChipButton(
                  label: 'Alle',
                  icon: Icons.public_rounded,
                  color: kNpCyan,
                  selected: _filter == null,
                  onTap: () => setState(() => _filter = null),
                ),
                for (final k in kPhenomenonKinds)
                  _FilterChipButton(
                    label: k.label,
                    icon: k.icon,
                    color: k.color,
                    count: _countFor(k),
                    selected: _filter == k.id,
                    onTap: () =>
                        setState(() => _filter = _filter == k.id ? null : k.id),
                    onInfo: () => showPhenomenonInfo(context, k),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Per-source status: loading line or error with retry. Hidden when all ok.
  Widget _statusStrip() {
    final rows = <Widget>[];
    final failed = <Future<void> Function()>[];
    final errors = <Widget>[];
    void add(_Feed<Object?> f, String name, Future<void> Function() retry,
        bool relevant) {
      if (!relevant) return;
      if (f.error != null && !f.loading) {
        failed.add(retry);
        errors.add(_StatusRow(text: f.error!, isError: true, onRetry: retry));
      } else if (f.loading && _showMap) {
        rows.add(_StatusRow(text: '$name werden geladen …'));
      }
    }

    add(_events, 'Naturereignisse', _loadEvents, true);
    add(_quakes, 'Erdbeben', _loadQuakes, _showQuakes);
    add(_volcanoes, 'Vulkanberichte', _loadVolcanoes, _showVolcanoes);
    // One message instead of a stack when several sources are unreachable.
    if (errors.length > 1) {
      rows.add(_StatusRow(
        text: 'Mehrere Quellen sind gerade nicht erreichbar. '
            'Bitte Verbindung prüfen.',
        isError: true,
        onRetry: () async {
          await Future.wait([for (final retry in failed) retry()]);
        },
      ));
    } else {
      rows.addAll(errors);
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: Column(children: rows),
    );
  }

  // ── Map (N1/N3) ───────────────────────────────────────────────────────────

  List<Marker> _markers() {
    final markers = <Marker>[];
    for (final e in _visibleEvents) {
      if (!e.hasPosition) continue;
      final k = e.kind;
      markers.add(Marker(
        point: LatLng(e.lat!, e.lon!),
        width: 46,
        height: 46,
        child: Semantics(
          button: true,
          label: '${k.label}: ${e.title}',
          child: GestureDetector(
            onTap: () => _openEvent(e),
            child: WBMapPin(color: k.color, icon: k.icon),
          ),
        ),
      ));
    }
    if (_showQuakes) {
      for (final q in _quakes.items) {
        if (!q.hasPosition) continue;
        markers.add(Marker(
          point: LatLng(q.lat!, q.lon!),
          width: 46,
          height: 46,
          child: Semantics(
            button: true,
            label: 'Erdbeben Stärke ${npNum(q.mag)}, ${q.place}',
            child: GestureDetector(
              onTap: () => _openQuake(q),
              child: WBMapPin(color: quakeMagColor(q.mag), text: npNum(q.mag)),
            ),
          ),
        ));
      }
    }
    if (_showVolcanoes) {
      for (final v in _volcanoes.items) {
        if (!v.hasPosition) continue;
        markers.add(Marker(
          point: LatLng(v.lat!, v.lon!),
          width: 46,
          height: 46,
          child: Semantics(
            button: true,
            label: 'Vulkan ${v.name}',
            child: GestureDetector(
              onTap: () => _openVolcano(v),
              child:
                  WBMapPin(color: kKindVolcano.color, icon: kKindVolcano.icon),
            ),
          ),
        ));
      }
    }
    return markers;
  }

  Widget _mapView() {
    final markers = _markers();
    final anyLoading = _events.loading || _quakes.loading || _volcanoes.loading;
    final anyError = _events.error != null ||
        _quakes.error != null ||
        _volcanoes.error != null;
    return Column(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Semantics(
                label: 'Weltkarte mit ${markers.length} Naturereignissen',
                child: FlutterMap(
                  options: const MapOptions(
                    initialCenter: LatLng(20, 0),
                    initialZoom: 1.6,
                    minZoom: 1,
                    maxZoom: 12,
                    backgroundColor: kNpBg,
                  ),
                  children: [
                    ...wbSatelliteLayers(context),
                    MapClusteringHelper.createClusterLayer(
                      markers: markers,
                      clusterColor: kNpCyan.withValues(alpha: 0.85),
                      textColor: Colors.white,
                      maxClusterRadius:
                          MapClusteringHelper.calculateOptimalClusterRadius(
                              markers.length),
                      showPopup: false,
                    ),
                  ],
                ),
              ),
              if (markers.isEmpty && !anyLoading && !anyError)
                Center(
                  child: Container(
                    margin: const EdgeInsets.all(24),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xE60E0A08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kNpCyan.withValues(alpha: 0.3)),
                    ),
                    child: const Text(
                      'Für diese Auswahl gibt es gerade keine Einträge '
                      'mit Ortsangabe.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kNpMuted, fontSize: 14),
                    ),
                  ),
                ),
            ],
          ),
        ),
        _sourceFooter(),
      ],
    );
  }

  Widget _sourceFooter() {
    return Container(
      width: double.infinity,
      color: kNpSurface,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: const Text(
        'Daten: NASA EONET · USGS · Smithsonian GVP · '
        'Satellitenbilder: NASA GIBS',
        style: TextStyle(color: kNpMuted, fontSize: 14),
      ),
    );
  }

  // ── List (N1/N3) ──────────────────────────────────────────────────────────

  Widget _listView() {
    final entries = <_ListEntry>[
      for (final e in _visibleEvents)
        _ListEntry(e.last ?? e.start, _eventCard(e)),
      if (_showQuakes)
        for (final q in _quakes.items) _ListEntry(q.time, _quakeCard(q)),
      if (_showVolcanoes)
        for (final v in _volcanoes.items) _ListEntry(v.date, _volcanoCard(v)),
    ]..sort((a, b) => _cmpDateDesc(a.date, b.date));

    final loadingRelevant = _events.loading ||
        (_showQuakes && _quakes.loading) ||
        (_showVolcanoes && _volcanoes.loading);
    final kind = _filter == null ? null : phenomenonKindFor(_filter!);

    return RefreshIndicator(
      color: kNpCyan,
      backgroundColor: kNpSurface,
      onRefresh: _loadAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
        children: [
          const OsintSourceBanner(
            source: 'Laufende Naturereignisse aus dem NASA Earth Observatory '
                '(EONET), Erdbeben vom U.S. Geological Survey (USGS), '
                'Vulkanaktivität aus dem Wochenbericht des Smithsonian Global '
                'Volcanism Program, Satellitenbilder von NASA GIBS. '
                'Sortiert nach Aktualität.',
            accent: kNpCyan,
            sources: [
              OsintSource('NASA EONET', 'https://eonet.gsfc.nasa.gov'),
              OsintSource('USGS', 'https://earthquake.usgs.gov'),
              OsintSource('Smithsonian GVP', 'https://volcano.si.edu'),
              OsintSource('NASA GIBS', 'https://www.earthdata.nasa.gov/gibs'),
            ],
          ),
          if (kind != null)
            PhenomenonInfoCard(
              kind: kind,
              extra: kind.id == kKindQuake.id ? kQuakeExtraNote : null,
            ),
          if (entries.isEmpty && loadingRelevant)
            ...List<Widget>.generate(
              5,
              (_) => const WBSkeletonCard(
                height: 76,
                accent: kNpCyan,
                margin: EdgeInsets.only(bottom: 8),
              ),
            )
          else if (entries.isEmpty)
            _emptyBox()
          else ...[
            Padding(
              padding: const EdgeInsets.only(left: 2, bottom: 8),
              child: Text(
                '${entries.length} Einträge'
                '${loadingRelevant ? ' - weitere werden geladen …' : ''}',
                style: const TextStyle(color: kNpMuted, fontSize: 14),
              ),
            ),
            ...entries.map((e) => e.child),
          ],
        ],
      ),
    );
  }

  Widget _emptyBox() {
    final allFailed = _events.error != null &&
        (!_showQuakes || _quakes.error != null) &&
        (!_showVolcanoes || _volcanoes.error != null);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.ursprung,
        color: kNpSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kNpCyan.withValues(alpha: 0.22)),
      ),
      child: Text(
        allFailed
            ? 'Gerade sind keine Daten erreichbar. Die Erklärungen zu den '
                'Phänomenen (Symbol „i“ an den Filtern) sind trotzdem lesbar.'
            : 'Für diese Auswahl gibt es gerade keine aktuellen Einträge.',
        style: const TextStyle(color: kNpMuted, fontSize: 14, height: 1.4),
      ),
    );
  }

  Widget _card({
    required String semantics,
    required VoidCallback onTap,
    required Widget leading,
    required String title,
    required List<String> lines,
    List<Widget> tags = const [],
  }) {
    return Semantics(
      button: true,
      label: semantics,
      excludeSemantics: true,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: WBBoxDecoration(
          world: WBWorld.ursprung,
          color: kNpSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kNpCyan.withValues(alpha: 0.18)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                leading,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              height: 1.3)),
                      for (final l in lines)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(l,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: kNpMuted, fontSize: 14, height: 1.35)),
                        ),
                      if (tags.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Wrap(spacing: 6, runSpacing: 6, children: tags),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _iconBox(IconData icon, Color color) => Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Icon(icon, color: color, size: 18),
      );

  Widget _eventCard(NatureEvent e) {
    final k = e.kind;
    final date = e.last ?? e.start;
    final lines = <String>[
      [
        e.categoryDe.isNotEmpty ? e.categoryDe : k.label,
        if (date != null) 'zuletzt ${npFormatDate(date)}',
      ].join(' · '),
      if (e.hasPosition) npFormatCoords(e.lat!, e.lon!),
    ];
    return _card(
      semantics: '${k.label}: ${e.title}. ${lines.join('. ')}. '
          '${e.magnitudeText}. Details öffnen.',
      onTap: () => _openEvent(e),
      leading: _iconBox(k.icon, k.color),
      title: e.title,
      lines: lines,
      tags: [
        if (e.magnitudeText.isNotEmpty) _SmallTag(e.magnitudeText, k.color),
      ],
    );
  }

  Widget _quakeCard(QuakeItem q) {
    final c = quakeMagColor(q.mag);
    final lines = <String>[
      [
        if (q.time != null) npRelativeTime(q.time!),
        if (q.depthKm != null) 'Tiefe ${npNum(q.depthKm!)} km',
      ].join(' · '),
      if (q.hasPosition) npFormatCoords(q.lat!, q.lon!),
    ].where((s) => s.isNotEmpty).toList();
    final alertLabel = quakeAlertLabel(q.alert);
    return _card(
      semantics: 'Erdbeben Stärke ${npNum(q.mag)}, ${q.place}. '
          '${lines.join('. ')}. '
          '${q.tsunami ? 'Tsunami-Hinweis. ' : ''}$alertLabel',
      onTap: () => _openQuake(q),
      leading: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.withValues(alpha: 0.22),
          border: Border.all(color: c, width: 2),
        ),
        child: Text(npNum(q.mag),
            style:
                TextStyle(color: c, fontSize: 14, fontWeight: FontWeight.bold)),
      ),
      title: q.place.isEmpty ? 'Erdbeben' : q.place,
      lines: lines,
      tags: [
        if (q.tsunami) const _SmallTag('Tsunami-Hinweis', Color(0xFF5F9FD9)),
        if (alertLabel.isNotEmpty)
          _SmallTag(alertLabel, quakeAlertColor(q.alert)),
      ],
    );
  }

  Widget _volcanoCard(VolcanoItem v) {
    final head = [
      if (v.country.isNotEmpty) v.country,
      if (v.dateText.isNotEmpty) 'Bericht ${v.dateText}',
    ].join(' · ');
    return _card(
      semantics: 'Vulkan ${v.name}. $head. ${v.summary}',
      onTap: () => _openVolcano(v),
      leading: _iconBox(kKindVolcano.icon, kKindVolcano.color),
      title: v.name.isEmpty ? 'Vulkan' : v.name,
      lines: [
        if (head.isNotEmpty) head,
        if (v.summary.isNotEmpty) v.summary,
      ],
      tags: [
        if (!v.hasPosition)
          const _SmallTag('ohne Kartenposition', Color(0xFF9A9A9A)),
      ],
    );
  }
}

class _ServerError implements Exception {
  const _ServerError(this.message);
  final String message;
}

// ── Small building blocks ───────────────────────────────────────────────────

class _SmallTag extends StatelessWidget {
  const _SmallTag(this.text, this.color);
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 14, fontWeight: FontWeight.w600)),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.text, this.isError = false, this.onRetry});
  final String text;
  final bool isError;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    final color = isError ? const Color(0xFFD9A04F) : kNpMuted;
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.fromLTRB(10, 4, 4, 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(children: [
          Icon(isError ? Icons.warning_amber_rounded : Icons.schedule_rounded,
              color: color, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(color: color, fontSize: 14)),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: () => onRetry!(),
              child: const Text('Erneut',
                  style: TextStyle(color: kNpCyan, fontSize: 14)),
            )
          else
            const SizedBox(height: 36),
        ]),
      ),
    );
  }
}

class _SegmentToggle extends StatelessWidget {
  const _SegmentToggle({
    required this.labels,
    required this.selected,
    required this.onChanged,
    required this.semanticsPrefix,
    this.icons = const [],
  });

  final List<String> labels;
  final List<IconData> icons;
  final int selected;
  final ValueChanged<int> onChanged;
  final String semanticsPrefix;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: kNpSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kNpCyan.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < labels.length; i++)
            Semantics(
              button: true,
              selected: i == selected,
              label: '$semanticsPrefix: ${labels[i]}',
              excludeSemantics: true,
              onTap: () => onChanged(i),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => onChanged(i),
                child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      constraints: const BoxConstraints(minHeight: 36),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: i == selected
                            ? kNpCyan.withValues(alpha: 0.18)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        if (i < icons.length) ...[
                          Icon(icons[i],
                              color: i == selected ? kNpCyan : kNpMuted,
                              size: 16),
                          const SizedBox(width: 6),
                        ],
                        Text(labels[i],
                            style: TextStyle(
                                color: i == selected ? kNpCyan : kNpMuted,
                                fontSize: 14,
                                fontWeight: i == selected
                                    ? FontWeight.w600
                                    : FontWeight.normal)),
                      ]),
                    )),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
    this.count,
    this.onInfo,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  final int? count;
  final VoidCallback? onInfo;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? color : Colors.white;
    final text = count == null || count == 0 ? label : '$label $count';
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Container(
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.16) : kNpSurface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
              color: selected ? color : color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              button: true,
              selected: selected,
              label: 'Filter $label${count != null ? ', $count Einträge' : ''}',
              excludeSemantics: true,
              onTap: onTap,
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: onTap,
                child: Padding(
                  padding:
                      EdgeInsets.fromLTRB(12, 8, onInfo == null ? 14 : 4, 8),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(icon, color: color, size: 16),
                    const SizedBox(width: 6),
                    Text(text,
                        style: TextStyle(
                            color: fg,
                            fontSize: 14,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.normal)),
                  ]),
                ),
              ),
            ),
            if (onInfo != null)
              Semantics(
                button: true,
                label: 'Erklärung: $label',
                excludeSemantics: true,
                onTap: onInfo,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onInfo,
                  child: const Padding(
                    padding: EdgeInsets.fromLTRB(10, 15, 20, 15),
                    child: Icon(Icons.info_outline_rounded,
                        color: kNpMuted, size: 18),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
