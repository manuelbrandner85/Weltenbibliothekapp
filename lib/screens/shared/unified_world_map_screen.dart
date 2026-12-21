// Erweiterung 3: unified "Vier-Welten-Karte" with toggleable layers.
//
// Additive feature -- the four per-world maps stay intact. This screen shows
// the places of all worlds on ONE map, organized into toggleable layers in
// the menu on the left. Each world opens it with its own layer active by
// default; the others can be toggled on to compare across worlds.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../data/tresor/tresor_modell.dart';
import '../../data/unified_map_data.dart';
import '../../services/haptic_service.dart';
import '../../services/tresor_service.dart';
import '../../widgets/karten/energie_ley_linien.dart';
import '../../widgets/karten/karten_foto.dart';
import '../../widgets/karten/karten_logik.dart';
import '../../widgets/karten/karten_menue.dart';
import '../../widgets/karten/karten_stile.dart';
import '../../widgets/karten/karten_tab.dart';
import '../../widgets/karten/karten_welten.dart';
import '../../widgets/karten/karten_werkzeuge.dart';
import '../../widgets/welten/wissenskarte_blatt.dart';
import '../materie/tresor/tresor_screen.dart';

class UnifiedWorldMapScreen extends StatefulWidget {
  /// Calling world -- decides which layer is active by default + accent color.
  final String world;

  /// Place to show first, marked with a pin.
  final double? lat;
  final double? lon;

  /// Map pictures from the tile servers. Off only in preview tests.
  final bool kacheln;

  /// Entries of the Tresor with a place. Without them they are loaded for
  /// people who may open the Tresor; others never see the layer.
  final List<TresorAkte>? tresorAkten;

  /// Opens with the Tresor layer switched on.
  final bool tresorZuerst;
  const UnifiedWorldMapScreen(
      {super.key,
      required this.world,
      this.lat,
      this.lon,
      this.kacheln = true,
      this.tresorAkten,
      this.tresorZuerst = false});

  LatLng? get place => lat == null || lon == null ? null : LatLng(lat!, lon!);

  @override
  State<UnifiedWorldMapScreen> createState() => _UnifiedWorldMapScreenState();
}

class _UnifiedWorldMapScreenState extends State<UnifiedWorldMapScreen> {
  final MapController _mapController = MapController();

  late List<UnifiedMapMarker> _allMarkers;
  late Set<String> _activeLayers;
  String _stil = 'satellit';
  late bool _leyLinien = widget.world == 'energie';

  /// Built once per choice of layers: 2,000 pins are not rebuilt on every
  /// frame.
  List<KartenPunkt>? _punkte;

  /// Entries of the Tresor with a place; empty for everybody else.
  List<TresorAkte> _tresor = const [];
  final _tresorVon = <UnifiedMapMarker, TresorAkte>{};

  @override
  void initState() {
    super.initState();
    _allMarkers = buildUnifiedMarkers();
    _activeLayers = MapLayers.defaultsFor(widget.world);
    if (widget.tresorZuerst) _activeLayers = {MapLayers.tresor.id};
    final fest = widget.tresorAkten;
    if (fest != null) {
      _tresorSetzen(fest);
    } else if (widget.kacheln) {
      unawaited(_tresorLaden());
    }
  }

  Future<void> _tresorLaden() async {
    try {
      final s = TresorService.instance;
      if (!(await s.status()).darf) return;
      final a = await s.eintraege();
      if (mounted) setState(() => _tresorSetzen(a));
    } catch (_) {
      // No Tresor on the map: the other layers work as before.
    }
  }

  void _tresorSetzen(List<TresorAkte> akten) {
    _tresor = [
      for (final a in akten)
        if (a.hatOrt) a
    ];
    _tresorVon.clear();
    for (final a in _tresor) {
      _tresorVon[UnifiedMapMarker(
        layerId: MapLayers.tresor.id,
        name: a.titel,
        position: LatLng(a.lat!, a.lng!),
        subtitle: a.ortName ?? a.kopfzeile,
        description: a.kurz,
      )] = a;
    }
    _allMarkers = [
      for (final m in _allMarkers)
        if (m.layerId != MapLayers.tresor.id) m,
      ..._tresorVon.keys,
    ];
    _punkte = null;
  }

  static const _flaeche = Color(0xFF12100D);

  Color get _accent {
    switch (widget.world) {
      case 'energie':
        return const Color(0xFF9E38FF);
      case 'vorhang':
        return const Color(0xFFEBBE3A);
      case 'ursprung':
        return const Color(0xFF00E9BB);
      case 'materie':
      default:
        return const Color(0xFF1970FF);
    }
  }

  List<UnifiedMapMarker> get _visible =>
      _allMarkers.where((m) => _activeLayers.contains(m.layerId)).toList();

  void _toggleLayer(String id) {
    HapticService.selectionClick();
    setState(() {
      _punkte = null;
      if (_activeLayers.contains(id)) {
        _activeLayers.remove(id);
      } else {
        _activeLayers.add(id);
      }
    });
  }

  List<KartenPunkt> _buildMarkers() => [
        for (final m in _visible) _punkt(m, MapLayers.byId(m.layerId)),
      ];

  KartenPunkt _punkt(UnifiedMapMarker m, MapLayer layer) {
    if (layer.id == MapLayers.tresor.id) return _tresorPunkt(m, layer);
    final o = m.ort;
    final art = o == null ? null : kartenKategorie(layer.world, o.category);
    final jahr = o == null ? null : kartenJahr(o);
    return KartenPunkt(
      point: m.position,
      bild: o?.imageUrl,
      child: Semantics(
        button: true,
        excludeSemantics: true,
        label: '${m.name}, ${layer.label}',
        child: GestureDetector(
          onTap: () => _openDetail(m, layer),
          child: KartenMarker(
            farbe: art?.farbe ?? layer.color,
            weltFarbe: layer.color,
            icon: art?.icon ?? layer.icon,
            bild: o?.imageUrl,
            name: m.name,
            zeile: [
              if (jahr != null) kartenJahrText(jahr),
              if (o != null && o.land.isNotEmpty)
                o.land
              else
                art?.label ?? layer.label,
            ].join(' · '),
          ),
        ),
      ),
    );
  }

  KartenPunkt _tresorPunkt(UnifiedMapMarker m, MapLayer layer) => KartenPunkt(
        point: m.position,
        child: Semantics(
          button: true,
          excludeSemantics: true,
          label: '${m.name}, Akte im Tresor',
          child: GestureDetector(
            onTap: () {
              final a = _tresorVon[m];
              if (a == null) return;
              HapticService.selectionClick();
              Navigator.push<void>(context,
                  MaterialPageRoute(builder: (_) => TresorAkteScreen(a)));
            },
            child: KartenMarker(
              farbe: layer.color,
              weltFarbe: layer.color,
              icon: layer.icon,
              name: m.name,
              zeile: m.subtitle ?? layer.label,
            ),
          ),
        ),
      );

  Future<void> _stilWaehlen() async {
    final s = await kartenStilWaehlen(context,
        aktuell: _stil, farbe: _accent, flaeche: _flaeche);
    if (s != null && mounted) setState(() => _stil = s);
  }

  void _openDetail(UnifiedMapMarker marker, MapLayer layer) {
    HapticService.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _MarkerDetailSheet(
        marker: marker,
        layer: layer,
        onAlles: () {
          Navigator.pop(context);
          _openOrt(marker.name, marker.position);
        },
      ),
    );
  }

  /// Everything about a place from all worlds, with the year slider.
  void _openOrt(String name, LatLng p, {String? suchName}) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => WissenskarteBlatt(
          name: name, ort: p, marker: _allMarkers, suchName: suchName),
    );
  }

  /// Long press anywhere: named after the nearest marker, if one is close.
  void _onLongPress(LatLng p) {
    HapticService.selectionClick();
    final near = markerInDerNaehe(_allMarkers, p, km: 30);
    _openOrt(near.isEmpty ? 'Dieser Ort' : 'Bei ${near.first.name}', p,
        suchName: near.isEmpty ? null : near.first.name);
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      fullWidth: true,
      backgroundColor: const Color(0xFF070605),
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(),
        backgroundColor: const Color(0xFF070605),
        elevation: 0,
        iconTheme: IconThemeData(color: _accent),
        title: Text('Vier-Welten-Karte',
            maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.place ?? const LatLng(30, 10),
              initialZoom: widget.place == null ? 2.2 : 6,
              minZoom: 1.5,
              maxZoom: 16,
              onLongPress: (_, p) => _onLongPress(p),
            ),
            children: [
              if (widget.kacheln) ...kartenStilLagen(context, _stil),
              if (_leyLinien)
                LeyLinienLage(
                    onLinie: (l) => leyLinieErklaeren(context, l, _flaeche)),
              kartenMarkerLageBauen(_punkte ??= _buildMarkers(), _accent),
              if (widget.place case final LatLng p)
                MarkerLayer(markers: [
                  Marker(
                    point: p,
                    width: 44,
                    height: 44,
                    alignment: Alignment.topCenter,
                    child: const Icon(Icons.location_on,
                        color: Colors.redAccent, size: 44),
                  ),
                ]),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 12,
            bottom: 12,
            child: _menue(),
          ),
          _buildCountBadge(),
        ],
      ),
    );
  }

  Widget _menue() {
    final stil = kartenStil(_stil);
    return KartenMenue(
      farbe: _accent,
      flaeche: _flaeche,
      themenTitel: 'Welten',
      mehrfach: true,
      onThema: (id) {
        if (id != null) _toggleLayer(id);
      },
      themen: [
        if (_tresor.isNotEmpty) MapLayers.tresor,
        for (final layer in MapLayers.all) layer,
      ]
          .map((layer) => KartenThema(
                id: layer.id,
                label: layer.label,
                icon: layer.icon,
                farbe: layer.color,
                anzahl: _allMarkers.where((m) => m.layerId == layer.id).length,
                an: _activeLayers.contains(layer.id),
              ))
          .toList(),
      werkzeuge: [
        KartenWerkzeug(
          icon: stil.icon,
          label: 'Ansicht',
          hilfe: 'Kartenansicht: ${stil.label}',
          onTap: _stilWaehlen,
        ),
        KartenWerkzeug(
          icon: _leyLinien ? Icons.visibility : Icons.visibility_off,
          label: 'Ley-Lines',
          hilfe: leyHinweis,
          an: _leyLinien,
          onTap: () => setState(() => _leyLinien = !_leyLinien),
        ),
      ],
    );
  }

  Widget _buildCountBadge() {
    return Positioned(
      bottom: 20,
      right: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: WBBoxDecoration(
          color: Colors.black.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _accent.withValues(alpha: 0.4)),
        ),
        child: Text(
          '${_visible.length} Orte',
          style: TextStyle(
            color: _accent,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// A place with photo, facts and sources, and which world it belongs to.
class _MarkerDetailSheet extends StatelessWidget {
  final UnifiedMapMarker marker;
  final MapLayer layer;
  final VoidCallback onAlles;
  const _MarkerDetailSheet(
      {required this.marker, required this.layer, required this.onAlles});

  @override
  Widget build(BuildContext context) {
    final ort = marker.ort;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      maxChildSize: 0.95,
      builder: (context, scroll) => DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0xFF0F0D0B),
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: layer.color.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              marker.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                height: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Row(children: [
              Icon(layer.icon, color: layer.color, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  layer.label,
                  style: TextStyle(
                      color: layer.color,
                      fontSize: 14,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            if (ort == null)
              Text(
                marker.description,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 15, height: 1.5),
              )
            else
              KartenOrtText(
                ort: ort,
                world: WBWorld.values.byName(layer.world),
                farbe: layer.color,
                kategorie: marker.subtitle ?? '',
                punkteTitel: 'Was dazu bekannt ist',
                leuteTitel: 'Personen',
              ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onAlles,
              icon: const Icon(Icons.layers_outlined),
              label: const Text('Alles an diesem Ort, mit Zeitregler'),
            ),
            const SizedBox(height: 12),
            const Text(
              'Tipp: Im Menü links kannst du unter „Welten“ weitere Welten '
              'einblenden. Lang drücken auf die Karte zeigt alles zu jedem Ort.',
              style:
                  TextStyle(color: Colors.white60, fontSize: 14, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
