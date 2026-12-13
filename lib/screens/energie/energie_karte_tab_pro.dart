import 'package:weltenbibliothek/widgets/wb/wb_satellite_map.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:math' as math;
import 'dart:ui';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/favorite.dart';
import '../../utils/map_clustering_helper.dart'; // 🗺️ MARKER-CLUSTERING
import '../../services/live_map_pins_service.dart'; // 📍 B9: Live-Pins
import '../../services/wikimedia_service.dart';
import '../../widgets/live_pins_layer.dart'; // 📍 B9: Live-Pins-Marker
import '../../widgets/karten/karten_bausteine.dart';
import '../../widgets/wb_cached_image.dart';
import '../../widgets/wb/wb_picture_credit.dart';
import '../../widgets/wb_segmented_tabs.dart'; // 🧭 Unified Tab-Bar
import '../../data/energie_kraftorte.dart';

/// ENERGIE-Karte Tab - Spirituelle Kraftorte & Ley-Lines
class EnergieKarteTabPro extends StatefulWidget {
  const EnergieKarteTabPro({super.key});

  @override
  State<EnergieKarteTabPro> createState() => _EnergieKarteTabProState();
}

class _EnergieKarteTabProState extends State<EnergieKarteTabPro>
    with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  // Filter State (Single-Select)
  EnergieCategory? _selectedCategory; // null = "Alle" ausgewählt
  String _searchQuery = '';
  EnergieLocationDetail? _selectedLocation;
  bool _showLeyLines = true;

  // Map Layer State
  String _currentMapLayer = 'satellite';

  // Feature E: Radial layer menu
  bool _layerMenuOpen = false;

  // Feature F: Collapsible header
  bool _headerCollapsed = false;

  // Feature A: Panel slide animation
  late AnimationController _panelSlideController;
  late Animation<Offset> _panelSlideAnimation;

  // Feature F: Gradient animation
  late AnimationController _gradientAnimController;
  late Animation<double> _gradientAnim;

  // Feature C: Image swiper
  PageController? _imagePageController;
  int _imagePage = 0;

  // Detail Panel Tab State
  int _detailTabIndex = 0;

  List<String> _wikiImages = const [];
  bool _wikiLoading = false;
  String _wikiLocationName = '';

  @override
  void initState() {
    super.initState();
    _selectedCategory = null;

    // Feature A: Panel slide
    _panelSlideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _panelSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _panelSlideController,
      curve: Curves.elasticOut,
    ));

    // Feature F: Gradient cycling
    _gradientAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
    _gradientAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      _gradientAnimController,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _panelSlideController.dispose();
    _gradientAnimController.dispose();
    _imagePageController?.dispose();
    super.dispose();
  }

  void _openPanel() {
    _imagePageController?.dispose();
    _imagePageController = PageController();
    _imagePage = 0;
    _panelSlideController.forward(from: 0);
  }

  Future<void> _loadWikimediaForLocation(String name) async {
    if (_wikiLocationName == name) return;
    if (!mounted) return;
    setState(() {
      _wikiLoading = true;
      _wikiLocationName = name;
    });
    final images = await WikimediaService.instance.searchImages(name);
    if (!mounted) return;
    setState(() {
      _wikiImages = images;
      _wikiLoading = false;
    });
  }

  List<EnergieLocationDetail> get _filteredLocations {
    var locations = allEnergieLocations;

    // Filter nach Kategorie (Single-Select)
    if (_selectedCategory != null) {
      locations =
          locations.where((loc) => loc.category == _selectedCategory).toList();
    }

    // Filter nach Such-Query
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      locations = locations
          .where((loc) =>
              loc.name.toLowerCase().contains(query) ||
              loc.description.toLowerCase().contains(query) ||
              loc.keywords.any((k) => k.toLowerCase().contains(query)))
          .toList();
    }

    return locations;
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      fullWidth: true,
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF070608),
      body: Stack(
        children: [
          // MAP
          // Feature E: close radial menu on background tap
          if (_layerMenuOpen)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _layerMenuOpen = false),
                child: Container(color: Colors.transparent),
              ),
            ),

          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(46.8182, 8.2275), // Schweiz Zentrum
              initialZoom: 5.0,
              minZoom: 2.0,
              maxZoom: 18.0,
              onPositionChanged: (camera, hasGesture) {
                if (hasGesture && !_headerCollapsed) {
                  setState(() => _headerCollapsed = true);
                }
              },
              // 📍 B9: Long-Press auf die Karte → Live-Pin-Modal öffnen
              onLongPress: (tapPos, latlng) =>
                  _showLivePinModal(context, latlng),
            ),
            children: [
              if (_currentMapLayer == 'satellite')
                ...wbSatelliteLayers(context)
              else
                TileLayer(
                  urlTemplate: _getMapLayerUrl(),
                  userAgentPackageName: 'com.weltenbibliothek.app',
                  maxZoom: 19,
                ),

              // 📍 B9: Live-Pins-Layer (gepulste Marker, auto-expire 5min)
              const LivePinsLayer(world: 'energie', accent: Color(0xFFAD22C5)),

              // LEY-LINES
              if (_showLeyLines)
                PolylineLayer(
                  polylines: _buildLeyLines(),
                ),

              // MARKERS mit Clustering — _buildMarkers() nur 1× pro Build
              // (vorher 2× → O(n²) bei vielen Markern)
              () {
                final markers = _buildMarkers();
                return MapClusteringHelper.createClusterLayer(
                  markers: markers,
                  clusterColor: const Color(0xFFAD22C5),
                  maxClusterRadius:
                      MapClusteringHelper.calculateOptimalClusterRadius(
                          markers.length),
                );
              }(),
            ],
          ),

          // EMPTY-STATE Overlay wenn aktiver Filter 0 Treffer hat
          if (_filteredLocations.isEmpty &&
              (_searchQuery.isNotEmpty || _selectedCategory != null))
            Positioned(
              top: MediaQuery.of(context).padding.top + 140,
              left: 24,
              right: 24,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: const Color(0xFF17131A).withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: const Color(0xFFAD22C5).withValues(alpha: 0.4)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.search_off,
                        color: Color(0xFFAD22C5), size: 32),
                    const SizedBox(height: 8),
                    Text(
                      _searchQuery.isNotEmpty
                          ? 'Keine Orte für "$_searchQuery" gefunden'
                          : 'Keine Orte in dieser Kategorie',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _searchQuery = '';
                          _selectedCategory = null;
                        });
                      },
                      icon: const Icon(Icons.clear, size: 16),
                      label: const Text('Filter zurücksetzen'),
                    ),
                  ],
                ),
              ),
            ),

          // Feature F: Animated gradient sky header (collapsible)
          SafeArea(
            child: AnimatedBuilder(
              animation: _gradientAnim,
              builder: (context, child) {
                final alpha = (0.06 * math.sin(_gradientAnim.value * math.pi));
                return Stack(
                  children: [
                    // Gradient background behind header
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: _headerCollapsed ? 0 : 120,
                        decoration: WBBoxDecoration(
                          world: WBWorld.energie,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              const Color(0xFFAD22C5)
                                  .withValues(alpha: alpha.clamp(0.0, 0.06)),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Collapsible header content
                    AnimatedSize(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeInOut,
                      clipBehavior: Clip.hardEdge,
                      child: _headerCollapsed
                          ? const SizedBox.shrink()
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildTopBar(),
                                const SizedBox(height: 12),
                                _buildFilterChips(),
                              ],
                            ),
                    ),

                    // Collapsed state: floating search pill
                    if (_headerCollapsed)
                      Positioned(
                        top: 8,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _headerCollapsed = false),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: BackdropFilter(
                                filter:
                                    ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                                child: Container(
                                  height: 32,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  decoration: WBBoxDecoration(
                                    world: WBWorld.energie,
                                    color: Colors.black.withValues(alpha: 0.45),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                        color: const Color(0xFFAD22C5)
                                            .withValues(alpha: 0.4)),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.search,
                                          color: Colors.white70, size: 16),
                                      SizedBox(width: 6),
                                      Text('Suchen…',
                                          style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 14)),
                                      SizedBox(width: 6),
                                      Icon(Icons.expand_more,
                                          color: Colors.white70, size: 16),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),

          // 🗺️ MAP LAYER SWITCHER (Bottom Left) — Feature E: Radial Menu
          Positioned(
            bottom: 100,
            left: 16,
            child: _buildRadialLayerMenu(),
          ),

          // DETAIL PANEL — Feature A: Blur + SlideTransition
          if (_selectedLocation != null) _buildDetailPanel(),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: const Color(0xB31A0F2E),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF9E38FF).withValues(alpha: 0.35),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF000000).withValues(alpha: 0.50),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: const Color(0xFF9E38FF).withValues(alpha: 0.14),
                  blurRadius: 32,
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.map, color: Colors.white, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Kraftorte, Chakren, Ley-Lines suchen...',
                      hintStyle: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                ),
                if (_searchQuery.isNotEmpty)
                  IconButton(
                    tooltip: 'Leeren',
                    icon: const Icon(Icons.clear,
                        color: Colors.white70, size: 20),
                    onPressed: () {
                      setState(() {
                        _searchController.clear();
                        _searchQuery = '';
                      });
                    },
                  ),
                IconButton(
                  icon: Icon(
                    _showLeyLines ? Icons.visibility : Icons.visibility_off,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() {
                      _showLeyLines = !_showLeyLines;
                    });
                  },
                  tooltip:
                      'Ley-Lines ${_showLeyLines ? 'ausblenden' : 'einblenden'}',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final total = allEnergieLocations.length;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // ALLE
          _buildFilterChip(
            label: 'Alle ($total)',
            icon: Icons.select_all,
            isSelected: _selectedCategory == null,
            onTap: () {
              setState(() {
                _selectedCategory = null; // "Alle" auswählen
              });
            },
            color: const Color(0xFFAD22C5),
          ),
          const SizedBox(width: 8),

          // KATEGORIEN
          ...EnergieCategory.values.map((cat) {
            final count =
                allEnergieLocations.where((l) => l.category == cat).length;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _buildFilterChip(
                label: '${cat.label} ($count)',
                icon: cat.icon,
                isSelected: _selectedCategory == cat,
                onTap: () {
                  setState(() {
                    _selectedCategory = cat; // Single-Select
                  });
                },
                color: cat.color,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    color.withValues(alpha: 0.40),
                    color.withValues(alpha: 0.18),
                  ],
                )
              : null,
          color: isSelected ? null : const Color(0xB30C1022),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? color : Colors.white.withValues(alpha: 0.10),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.45),
                    blurRadius: 16,
                    spreadRadius: 0,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Marker> _buildMarkers() {
    return _filteredLocations.map((location) {
      final isSelected = _selectedLocation?.name == location.name;
      return Marker(
        point: location.position,
        width: 64,
        height: 64,
        child: GestureDetector(
          onTap: () {
            setState(() {
              _selectedLocation = location;
              _detailTabIndex = 0;
              _wikiImages = const [];
              _wikiLocationName = '';
              _headerCollapsed = true;
            });
            _openPanel();
            _loadWikimediaForLocation(location.name);
          },
          child: WBMapPin(
            color: location.category.color,
            icon: location.category.icon,
            isSelected: isSelected,
            label: location.category.label,
          ),
        ),
      );
    }).toList();
  }

  /// v5.44.7: Extrapoliert eine Ley-Line ueber ihre genannten Orte hinaus.
  /// Eine Ley-Line ist konzeptionell eine durchgehende Linie um die Erde - die
  /// genannten Orte sind nur Markierungen auf der Linie, nicht End-Punkte.
  /// Daher: extrapoliere vor dem ersten und nach dem letzten Punkt um
  /// [extendFactor]-fache der Endsegment-Laenge, damit die Linie ueber den
  /// sichtbaren Kartenrand hinausgeht und der User keine "abgeschnittenen"
  /// Linien sieht.
  ///
  /// Einfache lineare Extrapolation in Lat/Lng (gut genug fuer Karten-Visual,
  /// Geodaeten-Mathematik wuerde Vincenty erfordern).
  List<LatLng> _extendLine(List<LatLng> points, {double extendFactor = 4.0}) {
    if (points.length < 2) return points;
    final out = <LatLng>[];
    // Vor dem ersten Punkt: rueckwaerts vom Vektor (points[1] -> points[0])
    final first = points.first;
    final second = points[1];
    out.add(LatLng(
      first.latitude + (first.latitude - second.latitude) * extendFactor,
      first.longitude + (first.longitude - second.longitude) * extendFactor,
    ));
    out.addAll(points);
    // Nach dem letzten Punkt: vorwaerts vom Vektor (last-1 -> last)
    final lastIdx = points.length - 1;
    final last = points[lastIdx];
    final secondLast = points[lastIdx - 1];
    out.add(LatLng(
      last.latitude + (last.latitude - secondLast.latitude) * extendFactor,
      last.longitude + (last.longitude - secondLast.longitude) * extendFactor,
    ));
    return out;
  }

  List<Polyline> _buildLeyLines() {
    // Quellen: John Michell "The View Over Atlantis" (St. Michael-Linie),
    // Paul Devereux "Ley Lines: The Greatest Landscape Mystery" (2007),
    // Alfred Watkins "The Old Straight Track" (1925), David Cowan
    // "Ancient Energies of the Earth", Hartmann-/Curry-Gitter-Mapper.
    // Esoterische Tradition — kein verifiziertes physikalisches Phänomen.
    return [
      // ━━━ ST. MICHAEL & APOLLO-LINIE (Europas berühmteste Leyline)
      // Sieben Michaelheiligtümer in gerader Linie quer durch Europa.
      Polyline(
        points: _extendLine([
          const LatLng(50.1689, -5.4759), // St. Michael's Mount, Cornwall
          const LatLng(51.1448, -2.6986), // Glastonbury Tor
          const LatLng(51.7548, 0.4715), // Bury St Edmunds
          const LatLng(48.6360, -1.5115), // Mont-Saint-Michel
          const LatLng(45.0975, 7.3429), // Sacra di San Michele
          const LatLng(41.7081, 15.9536), // Monte Sant'Angelo Gargano
          const LatLng(36.6147, 27.8358), // Symi-Insel
          const LatLng(32.8275, 34.9701), // Stella Maris Berg Karmel
        ]),
        strokeWidth: 2.5,
        color: const Color(0xFFFFEB3B).withAlpha((0.55 * 255).round()),
      ),

      // ━━━ ST. MARY-LINIE (parallel zu Michael, "weibliche" Linie)
      Polyline(
        points: _extendLine([
          const LatLng(
              51.1448, -2.6986), // Glastonbury (Schnittpunkt mit Michael)
          const LatLng(51.4286, -1.8542), // Avebury
          const LatLng(52.6864, 1.2934), // Norwich
        ]),
        strokeWidth: 2,
        color: const Color(0xFFE91E63).withAlpha((0.5 * 255).round()),
      ),

      // ━━━ ATLANTIS-ENERGIE-LINIE
      Polyline(
        points: _extendLine([
          const LatLng(27.9881, -15.4165), // Kanarische Inseln
          const LatLng(29.9792, 31.1342), // Gizeh
          const LatLng(31.7683, 35.2137), // Jerusalem
          const LatLng(37.9838, 23.7275), // Athen / Akropolis
          const LatLng(38.4824, 22.5010), // Delphi
        ]),
        strokeWidth: 2,
        color: const Color(0xFF00D3ED).withAlpha((0.5 * 255).round()),
      ),

      // ━━━ HIMALAYA-CHAKRA-LINIE
      Polyline(
        points: _extendLine([
          const LatLng(31.0667, 81.3125), // Mount Kailash
          const LatLng(27.9878, 86.9250), // Mount Everest
          const LatLng(29.6517, 91.1176), // Lhasa Potala
          const LatLng(27.1751, 78.0421), // Taj Mahal
          const LatLng(24.6961, 84.9911), // Bodhgaya
          const LatLng(25.3176, 82.9739), // Varanasi
          const LatLng(19.0760, 72.8777), // Mumbai
        ]),
        strokeWidth: 2,
        color: const Color(0xFFAD22C5).withAlpha((0.5 * 255).round()),
      ),

      // ━━━ HYPERBOREAN-LINIE (Nord-Süd durch Europa)
      // Watkins beschrieb diese als "alte Geraden Strecke" durch
      // mehrere britische und kontinentale Megalith-Plätze.
      Polyline(
        points: _extendLine([
          const LatLng(64.9631, -19.0208), // Þingvellir, Island
          const LatLng(58.9700, 5.7331), // Stavanger
          const LatLng(54.5973, -5.9301), // Belfast
          const LatLng(53.6948, -6.4753), // Newgrange
          const LatLng(51.1789, -1.8262), // Stonehenge
          const LatLng(43.5263, 5.4454), // Aix-en-Provence
        ]),
        strokeWidth: 2,
        color: const Color(0xFF4CAF50).withAlpha((0.45 * 255).round()),
      ),

      // ━━━ PAZIFIK-RING (Vulkangürtel als Energie-Ring, John Michell)
      Polyline(
        points: _extendLine([
          const LatLng(41.4099, -122.1949), // Mount Shasta
          const LatLng(34.8697, -111.7610), // Sedona
          const LatLng(19.4069, -155.2834), // Kilauea
          const LatLng(-25.3444, 131.0369), // Uluru
          const LatLng(-43.5950, 170.1418), // Aoraki / Mt Cook
          const LatLng(35.3606, 138.7274), // Mount Fuji
        ]),
        strokeWidth: 2,
        color: const Color(0xFFFF5722).withAlpha((0.45 * 255).round()),
      ),

      // ━━━ MAYA-INKA-LINIE (Mesoamerika)
      Polyline(
        points: _extendLine([
          const LatLng(19.6925, -98.8438), // Teotihuacán
          const LatLng(20.6843, -88.5678), // Chichén Itzá
          const LatLng(17.2229, -89.6230), // Tikal
          const LatLng(-13.1631, -72.5450), // Machu Picchu
          const LatLng(-14.6919, -75.1380), // Nazca-Linien
        ]),
        strokeWidth: 2,
        color: const Color(0xFFFF9800).withAlpha((0.45 * 255).round()),
      ),

      // ━━━ AFRIKA-EUROPA-LINIE (Sphinx-Akhenaten-Linie)
      Polyline(
        points: _extendLine([
          const LatLng(29.9753, 31.1376), // Sphinx Gizeh
          const LatLng(25.7188, 32.6573), // Karnak / Luxor
          const LatLng(-25.6833, 30.5000), // Adam's Calendar Südafrika
        ]),
        strokeWidth: 2,
        color: const Color(0xFFFFC107).withAlpha((0.45 * 255).round()),
      ),

      // ━━━ DEUTSCH-NORDISCHE LINIE (Wilhelm Teudt "Heilige Linien" 1929)
      Polyline(
        points: _extendLine([
          const LatLng(51.8689, 8.9152), // Externsteine
          const LatLng(53.2350, 9.2725), // Steinkreis von Boitin
          const LatLng(54.7833, 11.7000), // Hünengrab Fehmarn
          const LatLng(57.7089, 11.9746), // Göteborg
        ]),
        strokeWidth: 2,
        color: const Color(0xFFCDDC39).withAlpha((0.45 * 255).round()),
      ),

      // ━━━ PETRA-MEKKA-LINIE (semitisch-arabischer Korridor)
      Polyline(
        points: _extendLine([
          const LatLng(30.3285, 35.4444), // Petra
          const LatLng(31.7683, 35.2137), // Jerusalem
          const LatLng(21.4225, 39.8262), // Mekka Kaaba
          const LatLng(24.4670, 39.6118), // Medina
        ]),
        strokeWidth: 2,
        color: const Color(0xFF795548).withAlpha((0.5 * 255).round()),
      ),

      // ━━━ KELTISCH-IBERISCHE LINIE
      Polyline(
        points: _extendLine([
          const LatLng(43.5263, -1.5556), // Bayonne (keltisches Heiligtum)
          const LatLng(40.4168, -3.7038), // Madrid
          const LatLng(38.7223, -9.1393), // Lissabon
          const LatLng(38.7967, -9.3963), // Sintra Quinta da Regaleira
        ]),
        strokeWidth: 2,
        color: const Color(0xFF03A9F4).withAlpha((0.45 * 255).round()),
      ),

      // ━━━ ASIATISCH-OZEANISCHE LINIE
      Polyline(
        points: _extendLine([
          const LatLng(29.6557, 91.1170), // Lhasa Potala
          const LatLng(13.4125, 103.8670), // Angkor Wat
          const LatLng(-7.6079, 110.2038), // Borobudur
          const LatLng(-25.3444, 131.0369), // Uluru
        ]),
        strokeWidth: 2,
        color: const Color(0xFF6E39CD).withAlpha((0.45 * 255).round()),
      ),
    ];
  }

  Widget _buildDetailPanel() {
    // Defensiv: kann zwischen setState und Build null werden (Race)
    final location = _selectedLocation;
    if (location == null) return const SizedBox.shrink();

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: SlideTransition(
        position: _panelSlideAnimation,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.6,
              ),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Colors.black.withValues(alpha: 0.75),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border.all(
                  color: location.category.color.withValues(alpha: 0.4),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: location.category.color.withValues(alpha: 0.15),
                    blurRadius: 30,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  // Handle
                  Container(
                    margin: const EdgeInsets.only(top: 8, bottom: 12),
                    width: 40,
                    height: 4,
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: Colors.white.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),

                  // Header — Feature A: pulsing icon
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        _PulsingIconContainer(
                          color: location.category.color,
                          icon: location.category.icon,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                location.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                location.category.label,
                                style: TextStyle(
                                  color: location.category.color,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        KartenMerken(
                          key: ValueKey('merken_${location.name}'),
                          farbe: location.category.color,
                          alteIds: [
                            for (final n in location.alteNamen)
                              'map_energie_$n',
                          ],
                          favorit: Favorite(
                            id: 'map_energie_${location.name}',
                            type: FavoriteType.source,
                            title: location.name,
                            description: location.description,
                            createdAt: DateTime.now(),
                            metadata: {
                              'lat': location.position.latitude,
                              'lng': location.position.longitude,
                              'category': location.category.name,
                              'world': 'energie',
                            },
                          ),
                        ),
                        IconButton(
                          tooltip: 'Schließen',
                          icon: const Icon(Icons.close, color: Colors.white70),
                          onPressed: () {
                            setState(() {
                              _selectedLocation = null;
                              _detailTabIndex = 0;
                            });
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // TABS — immer alle 3 sichtbar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: WbSegmentedTabs(
                      style: WbTabsStyle.underline,
                      accent: Colors.white,
                      selectedIndex: _detailTabIndex,
                      onChanged: (i) => setState(() => _detailTabIndex = i),
                      items: const [
                        WbTabItem(label: 'Info', icon: Icons.info_outline),
                        WbTabItem(label: 'Bilder', icon: Icons.image_outlined),
                        WbTabItem(
                            label: 'Videos', icon: Icons.play_circle_outline),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildTabContent(location),
                    ),
                  ),
                ],
              ),
            ), // Container
          ), // BackdropFilter
        ), // ClipRRect
      ), // SlideTransition
    ); // Positioned
  }

  Widget _buildTabContent(EnergieLocationDetail location) {
    switch (_detailTabIndex) {
      case 0: // INFO
        return _buildInfoTab(location);
      case 1: // BILDER
        return _buildImagesTab(location);
      case 2: // VIDEOS
        return _buildVideosTab(location);
      default:
        return _buildInfoTab(location);
    }
  }

  Widget _buildInfoTab(EnergieLocationDetail location) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Description
        Text(
          location.description,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.white70,
            height: 1.5,
          ),
        ),

        if (location.detailedInfo.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.white.withAlpha((0.05 * 255).round()),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white12),
            ),
            child: Text(
              location.detailedInfo,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withAlpha((0.8 * 255).round()),
                height: 1.6,
              ),
            ),
          ),
        ],

        // Keywords
        if (location.keywords.isNotEmpty) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: location.keywords.map((keyword) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: location.category.color.withAlpha((0.2 * 255).round()),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        location.category.color.withAlpha((0.5 * 255).round()),
                  ),
                ),
                child: Text(
                  keyword,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              );
            }).toList(),
          ),
        ],

        KartenAkten(location.akten,
            world: WBWorld.energie, farbe: location.category.color),
        KartenAuch(location.auch, farbe: location.category.color),
        KartenQuellen(location.sources),

        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildImagesTab(EnergieLocationDetail location) {
    final allImages = [...location.imageUrls, ..._wikiImages];

    if (_wikiLoading && allImages.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFFAD22C5), strokeWidth: 2),
            SizedBox(height: 12),
            Text('Suche Bilder…',
                style: TextStyle(color: Colors.white54, fontSize: 14)),
          ],
        ),
      );
    }

    if (allImages.isEmpty) {
      return Container(
        height: 240,
        alignment: Alignment.center,
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF7C4DFF).withValues(alpha: 0.08),
              Colors.black.withValues(alpha: 0.4),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome,
                size: 48, color: Colors.white.withValues(alpha: 0.4)),
            const SizedBox(height: 12),
            Text(
              'Kein Bild verfügbar',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              location.name,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    // Feature C: Cinematic image swiper
    final maxDots = allImages.length.clamp(0, 6);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // PageView with parallax
        SizedBox(
          height: 220,
          child: Stack(
            children: [
              PageView.builder(
                controller: _imagePageController,
                itemCount: allImages.length,
                onPageChanged: (page) => setState(() => _imagePage = page),
                itemBuilder: (context, index) {
                  return AnimatedBuilder(
                    animation: _imagePageController!,
                    builder: (context, child) {
                      double pageOffset = 0;
                      if (_imagePageController!.hasClients &&
                          _imagePageController!.page != null) {
                        pageOffset = _imagePageController!.page!;
                      } else {
                        pageOffset = _imagePage.toDouble();
                      }
                      final offset = (index - pageOffset) * 30.0;
                      return GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          PageRouteBuilder(
                            opaque: false,
                            pageBuilder: (_, __, ___) => _FullscreenImageViewer(
                              images: allImages,
                              initialIndex: index,
                              locationName: location.name,
                            ),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: ClipRect(
                            child: Hero(
                              tag: 'map_image_${index}_${location.name}',
                              child: Transform.translate(
                                offset: Offset(offset, 0),
                                // PERF-FIX (#3): Karten-Bilder cachen.
                                child: WbCachedImage(
                                  allImages[index],
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: 220,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              // Counter badge top-right
              Positioned(
                top: 8,
                right: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_imagePage + 1} / ${allImages.length}',
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Dot indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(maxDots, (i) {
            final isCurrent = i == _imagePage.clamp(0, maxDots - 1);
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: isCurrent ? 10 : 7,
              height: isCurrent ? 10 : 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCurrent ? const Color(0xFFAD22C5) : Colors.transparent,
                border: Border.all(
                  color: const Color(0xFFAD22C5).withValues(alpha: 0.7),
                  width: 1.5,
                ),
              ),
            );
          }),
        ),
        WbPictureCredit(allImages[_imagePage.clamp(0, allImages.length - 1)]),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildVideosTab(EnergieLocationDetail location) => KartenVideos(
        key: ValueKey('videos_${location.name}'),
        ids: location.videoUrls,
        suche: location.name,
        farbe: location.category.color,
      );

  // 🗺️ MAP LAYER URL PROVIDER
  String _getMapLayerUrl() {
    switch (_currentMapLayer) {
      case 'street':
        return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
      case 'terrain':
        return 'https://tile.opentopomap.org/{z}/{x}/{y}.png';
      case 'topo':
        return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Topo_Map/MapServer/tile/{z}/{y}/{x}';
      default:
        return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
    }
  }

  // Feature E: Radial circular layer menu
  Widget _buildRadialLayerMenu() {
    const accent = Color(0xFF9E38FF);
    const layers = [
      ('street', Icons.map, 'Straße'),
      ('satellite', Icons.satellite, 'Satellit'),
      ('terrain', Icons.terrain, 'Gelände'),
      ('topo', Icons.layers, 'Topo'),
    ];

    return SizedBox(
      width: 160,
      height: 160,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Fan options — animate outward
          ...List.generate(layers.length, (i) {
            final (layerType, icon, label) = layers[i];
            final angle = math.pi + (i * (math.pi / 2) / (layers.length - 1));
            const radius = 68.0;
            final dx = math.cos(angle) * radius;
            final dy = math.sin(angle) * radius;
            final isSelected = _currentMapLayer == layerType;

            return AnimatedPositioned(
              duration: Duration(milliseconds: 150 + i * 80),
              curve: Curves.easeOutBack,
              bottom: _layerMenuOpen ? (56 - dy) : 0,
              left: _layerMenuOpen ? (0 + dx + 56) : 56,
              child: AnimatedOpacity(
                opacity: _layerMenuOpen ? 1.0 : 0.0,
                duration: Duration(milliseconds: 150 + i * 60),
                child: Tooltip(
                  message: label,
                  child: GestureDetector(
                    onTap: () => setState(() {
                      _currentMapLayer = layerType;
                      _layerMenuOpen = false;
                    }),
                    child: ClipOval(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? accent.withValues(alpha: 0.85)
                                : const Color(0xB31A0F2E),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.white.withValues(alpha: 0.85)
                                  : Colors.white.withValues(alpha: 0.12),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.45),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                              if (isSelected)
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.55),
                                  blurRadius: 18,
                                ),
                            ],
                          ),
                          child: Icon(icon,
                              size: 20,
                              color: isSelected
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.75)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),

          // Toggle FAB
          Positioned(
            bottom: 0,
            left: 0,
            child: GestureDetector(
              onTap: () => setState(() => _layerMenuOpen = !_layerMenuOpen),
              child: ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _layerMenuOpen
                          ? accent.withValues(alpha: 0.85)
                          : const Color(0xB31A0F2E),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.55),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                        BoxShadow(
                          color: accent.withValues(
                              alpha: _layerMenuOpen ? 0.55 : 0.25),
                          blurRadius: _layerMenuOpen ? 22 : 14,
                        ),
                      ],
                    ),
                    child: AnimatedRotation(
                      turns: _layerMenuOpen ? 0.125 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: Icon(
                        Icons.layers,
                        size: 24,
                        color: _layerMenuOpen ? Colors.white : accent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────
  // 📍 BUNDLE 9: LIVE MAP PINS (Energie-USP)
  // ───────────────────────────────────────────────────────────────────
  Future<void> _showLivePinModal(BuildContext context, LatLng latlng) async {
    final controller = TextEditingController();
    const accent = Color(0xFFAD22C5);
    final messenger = ScaffoldMessenger.of(context);
    final user = Supabase.instance.client.auth.currentUser;
    final userMeta = user?.userMetadata ?? const {};
    final authorName = (userMeta['username'] as String?) ??
        (userMeta['display_name'] as String?) ??
        user?.email?.split('@').first ??
        'Anonym';
    final avatarUrl = userMeta['avatar_url'] as String?;

    final result = await showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF100D12),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: Colors.white.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.location_on, color: accent, size: 22),
                const SizedBox(width: 8),
                const Text(
                  'Live-Pin senden',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${latlng.latitude.toStringAsFixed(4)}°, ${latlng.longitude.toStringAsFixed(4)}°  ·  Verschwindet nach 5 Min',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 14,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              autofocus: true,
              maxLength: 80,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Was willst du markieren? (optional)',
                hintStyle: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 14,
                ),
                filled: true,
                fillColor: accent.withValues(alpha: 0.06),
                border: WBInsetBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: accent.withValues(alpha: 0.25)),
                ),
                focusedBorder: WBInsetBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: accent, width: 1.5),
                ),
                enabledBorder: WBInsetBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: accent.withValues(alpha: 0.25)),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(ctx, null),
                    child: Text(
                      'Abbrechen',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(ctx, controller.text.trim()),
                    icon: const Icon(Icons.send, size: 18),
                    label: const Text('Pin senden'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: WBSlabShape(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (result == null || !mounted) return;

    await LiveMapPinsService.instance.sendPin(
      world: 'energie',
      lat: latlng.latitude,
      lon: latlng.longitude,
      label: result,
      authorName: authorName,
      authorAvatarUrl: avatarUrl,
    );
    if (mounted) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Live-Pin gesendet — alle sehen ihn live'),
          backgroundColor: accent,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Feature B: Animated pulsing marker
// ─────────────────────────────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────
// Feature A: Pulsing icon in panel header
// ─────────────────────────────────────────────────────────────────────────────
class _PulsingIconContainer extends StatefulWidget {
  final Color color;
  final IconData icon;
  const _PulsingIconContainer({required this.color, required this.icon});

  @override
  State<_PulsingIconContainer> createState() => _PulsingIconContainerState();
}

class _PulsingIconContainerState extends State<_PulsingIconContainer>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: widget.color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: widget.color.withValues(alpha: 0.5)),
        ),
        child: Icon(widget.icon, color: widget.color, size: 28),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Feature D: Fullscreen image viewer with Hero + swipe-down-to-close
// ─────────────────────────────────────────────────────────────────────────────
class _FullscreenImageViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;
  final String locationName;

  const _FullscreenImageViewer({
    required this.images,
    required this.initialIndex,
    required this.locationName,
  });

  @override
  State<_FullscreenImageViewer> createState() => _FullscreenImageViewerState();
}

class _FullscreenImageViewerState extends State<_FullscreenImageViewer>
    with SingleTickerProviderStateMixin {
  late PageController _pageCtrl;
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;
  double _dragOffset = 0;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController(initialPage: widget.initialIndex);
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(_fadeCtrl);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  void _close() {
    _fadeCtrl.reverse().then((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _fadeAnim.value,
      duration: Duration.zero,
      child: AnimatedBuilder(
        animation: _fadeAnim,
        builder: (context, child) {
          return Opacity(opacity: _fadeAnim.value, child: child);
        },
        child: GestureDetector(
          onVerticalDragUpdate: (d) {
            setState(() => _dragOffset += d.delta.dy);
          },
          onVerticalDragEnd: (d) {
            if (_dragOffset.abs() > 100 ||
                d.velocity.pixelsPerSecond.dy.abs() > 300) {
              _close();
            } else {
              setState(() => _dragOffset = 0);
            }
          },
          child: WBScaffold(
            world: WBWorld.energie,
            backgroundColor: Colors.black,
            body: Stack(
              children: [
                Transform.translate(
                  offset: Offset(0, _dragOffset),
                  child: PageView.builder(
                    controller: _pageCtrl,
                    itemCount: widget.images.length,
                    itemBuilder: (context, index) {
                      return InteractiveViewer(
                        minScale: 0.5,
                        maxScale: 4.0,
                        child: Hero(
                          tag: 'map_image_${index}_${widget.locationName}',
                          // PERF-FIX (#3): Fullscreen-Bild cachen.
                          child: WbCachedImage(
                            widget.images[index],
                            fit: BoxFit.contain,
                            errorWidget: const Icon(Icons.broken_image,
                                color: Colors.white30, size: 80),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Close button
                Positioned(
                  top: MediaQuery.of(context).padding.top + 8,
                  right: 16,
                  child: GestureDetector(
                    onTap: _close,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close,
                          color: Colors.white, size: 20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ENERGIE KATEGORIEN
enum EnergieCategory {
  leyLines,
  chakraPoints,
  kraftorte,
  meditationCenters,
  sacredSites,
  vortexPoints,
  crystalCaves,
  ancientTemples,
  // NEUE KATEGORIEN FÜR HISTORISCHE EVENTS
  ancientWisdom, // Antike Weisheit
  spiritualTeachings, // Spirituelle Lehren
  consciousnessShifts, // Bewusstseins-Shifts
  cosmicEvents, // Kosmische Ereignisse
  energyDisasters, // Energie-Katastrophen
  dimensionalPortals, // Dimensionale Portale
  collectiveTrauma, // Kollektive Traumata
  awakeningMoments, // Erwachensmomente
  darkEnergies, // Dunkle Energien
  lightWarriors, // Lichtkrieger
  truthSeekers, // Wahrheitssucher
  frequencyShifts; // Frequenz-Verschiebungen

  String get label {
    switch (this) {
      case EnergieCategory.leyLines:
        return 'Ley-Lines';
      case EnergieCategory.chakraPoints:
        return 'Chakra-Punkte';
      case EnergieCategory.kraftorte:
        return 'Kraftorte';
      case EnergieCategory.meditationCenters:
        return 'Meditation';
      case EnergieCategory.sacredSites:
        return 'Heilige Stätten';
      case EnergieCategory.vortexPoints:
        return 'Vortex-Punkte';
      case EnergieCategory.crystalCaves:
        return 'Kristall-Höhlen';
      case EnergieCategory.ancientTemples:
        return 'Alte Tempel';
      case EnergieCategory.ancientWisdom:
        return 'Antike Weisheit';
      case EnergieCategory.spiritualTeachings:
        return 'Spirituelle Lehren';
      case EnergieCategory.consciousnessShifts:
        return 'Bewusstseins-Shifts';
      case EnergieCategory.cosmicEvents:
        return 'Kosmische Ereignisse';
      case EnergieCategory.energyDisasters:
        return 'Energie-Katastrophen';
      case EnergieCategory.dimensionalPortals:
        return 'Dimensionale Portale';
      case EnergieCategory.collectiveTrauma:
        return 'Kollektive Traumata';
      case EnergieCategory.awakeningMoments:
        return 'Erwachensmomente';
      case EnergieCategory.darkEnergies:
        return 'Dunkle Energien';
      case EnergieCategory.lightWarriors:
        return 'Lichtkrieger';
      case EnergieCategory.truthSeekers:
        return 'Wahrheitssucher';
      case EnergieCategory.frequencyShifts:
        return 'Frequenz-Shifts';
    }
  }

  IconData get icon {
    switch (this) {
      case EnergieCategory.leyLines:
        return Icons.show_chart;
      case EnergieCategory.chakraPoints:
        return Icons.self_improvement;
      case EnergieCategory.kraftorte:
        return Icons.energy_savings_leaf;
      case EnergieCategory.meditationCenters:
        return Icons.spa;
      case EnergieCategory.sacredSites:
        return Icons.temple_buddhist;
      case EnergieCategory.vortexPoints:
        return Icons.cyclone;
      case EnergieCategory.crystalCaves:
        return Icons.diamond;
      case EnergieCategory.ancientTemples:
        return Icons.account_balance;
      case EnergieCategory.ancientWisdom:
        return Icons.auto_stories;
      case EnergieCategory.spiritualTeachings:
        return Icons.school;
      case EnergieCategory.consciousnessShifts:
        return Icons.psychology;
      case EnergieCategory.cosmicEvents:
        return Icons.auto_awesome;
      case EnergieCategory.energyDisasters:
        return Icons.flash_on;
      case EnergieCategory.dimensionalPortals:
        return Icons.all_inclusive;
      case EnergieCategory.collectiveTrauma:
        return Icons.healing;
      case EnergieCategory.awakeningMoments:
        return Icons.wb_sunny;
      case EnergieCategory.darkEnergies:
        return Icons.dark_mode;
      case EnergieCategory.lightWarriors:
        return Icons.shield;
      case EnergieCategory.truthSeekers:
        return Icons.search;
      case EnergieCategory.frequencyShifts:
        return Icons.vibration;
    }
  }

  Color get color {
    switch (this) {
      case EnergieCategory.leyLines:
        return const Color(0xFFFFEB3B); // Gelb
      case EnergieCategory.chakraPoints:
        return const Color(0xFFAD22C5); // Lila
      case EnergieCategory.kraftorte:
        return const Color(0xFF4CAF50); // Grün
      case EnergieCategory.meditationCenters:
        return const Color(0xFF00D3ED); // Cyan
      case EnergieCategory.sacredSites:
        return const Color(0xFFFF9800); // Orange
      case EnergieCategory.vortexPoints:
        return const Color(0xFFE91E63); // Pink
      case EnergieCategory.crystalCaves:
        return const Color(0xFF03A9F4); // Blau
      case EnergieCategory.ancientTemples:
        return const Color(0xFF795548); // Braun
      case EnergieCategory.ancientWisdom:
        return const Color(0xFF8BC34A); // Hellgrün
      case EnergieCategory.spiritualTeachings:
        return const Color(0xFF6E39CD); // Tiefviolett
      case EnergieCategory.consciousnessShifts:
        return const Color(0xFF00D3ED); // Türkis
      case EnergieCategory.cosmicEvents:
        return const Color(0xFFFFEB3B); // Gold
      case EnergieCategory.energyDisasters:
        return const Color(0xFFFF5722); // Tiefes Orange
      case EnergieCategory.dimensionalPortals:
        return const Color(0xFFAD22C5); // Magenta
      case EnergieCategory.collectiveTrauma:
        return const Color(0xFF607D8B); // Blaugrau
      case EnergieCategory.awakeningMoments:
        return const Color(0xFFFFC107); // Amber
      case EnergieCategory.darkEnergies:
        return const Color(0xFF424242); // Dunkelgrau
      case EnergieCategory.lightWarriors:
        return const Color(0xFFFFFFFF); // Weiß
      case EnergieCategory.truthSeekers:
        return const Color(0xFF2196F3); // Blau
      case EnergieCategory.frequencyShifts:
        return const Color(0xFFE91E63); // Pink
    }
  }
}

// ENERGIE LOCATION MODEL
class EnergieLocationDetail {
  final String name;
  final String description;
  final String detailedInfo;
  final LatLng position;
  final EnergieCategory category;
  final List<String> keywords;
  final List<String> imageUrls;
  final List<String> videoUrls; // YouTube Video IDs
  final List<String> sources;

  /// Ids of files, see data/akten/akten_katalog.dart.
  final List<String> akten;

  /// Names of entries that were merged into this one.
  final List<String> alteNamen;

  /// The same place on another map: "world|name".
  final List<String> auch;

  EnergieLocationDetail({
    required this.name,
    required this.description,
    required this.detailedInfo,
    required this.position,
    required this.category,
    this.keywords = const [],
    this.imageUrls = const [],
    this.videoUrls = const [],
    this.sources = const [],
    this.akten = const [],
    this.alteNamen = const [],
    this.auch = const [],
  });
}
