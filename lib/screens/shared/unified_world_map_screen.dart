// Erweiterung 3: unified "Vier-Welten-Karte" with toggleable layers.
//
// Additive feature -- the four per-world maps stay intact. This screen shows
// all 258+ markers on ONE map, organized into four toggleable layers
// (Kraftorte, Geopolitik-Hotspots, Symbol-Orte, historische Orte). Each world
// opens it with its own layer active by default; the others can be toggled on
// to compare across worlds.

import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_satellite_map.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';

import '../../data/unified_map_data.dart';
import '../../utils/map_clustering_helper.dart';
import '../../services/haptic_service.dart';
import '../../widgets/welten/wissenskarte_blatt.dart';

class UnifiedWorldMapScreen extends StatefulWidget {
  /// Calling world -- decides which layer is active by default + accent color.
  final String world;

  /// Place to show first, marked with a pin.
  final double? lat;
  final double? lon;
  const UnifiedWorldMapScreen(
      {super.key, required this.world, this.lat, this.lon});

  LatLng? get place => lat == null || lon == null ? null : LatLng(lat!, lon!);

  @override
  State<UnifiedWorldMapScreen> createState() => _UnifiedWorldMapScreenState();
}

class _UnifiedWorldMapScreenState extends State<UnifiedWorldMapScreen> {
  final MapController _mapController = MapController();

  late List<UnifiedMapMarker> _allMarkers;
  late Set<String> _activeLayers;

  @override
  void initState() {
    super.initState();
    _allMarkers = buildUnifiedMarkers();
    _activeLayers = MapLayers.defaultsFor(widget.world);
  }

  Color get _accent {
    switch (widget.world) {
      case 'energie':
        return const Color(0xFFA855F7);
      case 'vorhang':
        return const Color(0xFFC9A84C);
      case 'ursprung':
        return const Color(0xFF00D4AA);
      case 'materie':
      default:
        return const Color(0xFF3B82F6);
    }
  }

  List<UnifiedMapMarker> get _visible =>
      _allMarkers.where((m) => _activeLayers.contains(m.layerId)).toList();

  void _toggleLayer(String id) {
    HapticService.selectionClick();
    setState(() {
      if (_activeLayers.contains(id)) {
        _activeLayers.remove(id);
      } else {
        _activeLayers.add(id);
      }
    });
  }

  List<Marker> _buildMarkers() {
    return _visible.map((m) {
      final layer = MapLayers.byId(m.layerId);
      return MapClusteringHelper.createMarker(
        point: m.position,
        id: '${m.layerId}_${m.name}',
        onTap: () => _openDetail(m, layer),
        child: _MarkerPin(color: layer.color, icon: layer.icon),
      );
    }).toList();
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
      builder: (_) =>
          WissenskarteBlatt(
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
        title: Text(
          'Vier-Welten-Karte',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w300,
            fontSize: 16,
            letterSpacing: 0,
            color: Colors.white,
          ),
        ),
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
              ...wbSatelliteLayers(context),
              MapClusteringHelper.createClusterLayer(
                markers: _buildMarkers(),
                clusterColor: _accent.withValues(alpha: 0.85),
                maxClusterRadius: 80,
                showPopup: false,
              ),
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
          _buildLayerBar(),
          _buildCountBadge(),
        ],
      ),
    );
  }

  Widget _buildLayerBar() {
    return Positioned(
      top: 8,
      left: 0,
      right: 0,
      child: SizedBox(
        height: 44,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: [
            for (final layer in MapLayers.all) _layerChip(layer),
          ],
        ),
      ),
    );
  }

  Widget _layerChip(MapLayer layer) {
    final active = _activeLayers.contains(layer.id);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => _toggleLayer(layer.id),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: WBBoxDecoration(
              borderRadius: BorderRadius.circular(22),
              color: active
                  ? layer.color.withValues(alpha: 0.22)
                  : Colors.black.withValues(alpha: 0.55),
              border: Border.all(
                color:
                    active ? layer.color : Colors.white.withValues(alpha: 0.15),
                width: active ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(layer.icon,
                    size: 14,
                    color: active
                        ? layer.color
                        : Colors.white.withValues(alpha: 0.6)),
                const SizedBox(width: 6),
                Text(
                  layer.label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                    color: active
                        ? layer.color
                        : Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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

/// Colored circular pin with the layer's icon.
class _MarkerPin extends StatelessWidget {
  final Color color;
  final IconData icon;
  const _MarkerPin({required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.9),
        border:
            Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1.5),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 8),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 18),
    );
  }
}

/// Bottom sheet with the marker's details + which layer/world it belongs to.
class _MarkerDetailSheet extends StatelessWidget {
  final UnifiedMapMarker marker;
  final MapLayer layer;
  final VoidCallback onAlles;
  const _MarkerDetailSheet(
      {required this.marker, required this.layer, required this.onAlles});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const WBBoxDecoration(
        color: Color(0xFF0F0D0B),
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: WBBoxDecoration(
                color: layer.color.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: WBCoinDecoration(layer.color),
                child: Icon(layer.icon, color: WBCoinDecoration.ink, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      marker.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      layer.label,
                      style: TextStyle(
                        color: layer.color,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (marker.subtitle != null && marker.subtitle!.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: WBBoxDecoration(
                color: layer.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                marker.subtitle!,
                style: TextStyle(
                  color: layer.color,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Text(
            marker.description,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 14,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onAlles,
            icon: const Icon(Icons.layers_outlined),
            label: const Text('Alles an diesem Ort, mit Zeitregler'),
          ),
          const SizedBox(height: 12),
          Text(
            'Tipp: Im Layer-Menü oben kannst du weitere Welten einblenden und '
            'dasselbe Gebiet aus mehreren Perspektiven sehen. Lang drücken '
            'auf die Karte zeigt alles zu jedem Ort.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.4),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
