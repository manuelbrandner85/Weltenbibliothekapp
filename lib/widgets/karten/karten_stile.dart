// Map styles of all world maps. Only free tile sources whose terms allow
// use in an app, each with its required credit on the map:
// - Satellite: Sentinel-2 cloudless 2016 by EOX, CC BY 4.0.
// - Terrain: OpenTopoMap, CC BY-SA, data from OpenStreetMap and SRTM.
//   Its terms ask for moderate use; tiles are cached by flutter_map.
// - Night: NASA Earth Observatory "Black Marble" city lights via NASA GIBS,
//   free to use with credit. Native zoom ends at 8.
// - Street: OpenStreetMap standard tiles with OSM credit, following the
//   OSM tile usage policy (own user agent, no bulk download).
// Esri World Topo Map was dropped: its terms need an ArcGIS account.

import 'package:flutter_map/flutter_map.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:weltenbibliothek/widgets/wb/wb_satellite_map.dart';

class KartenStil {
  const KartenStil(this.id, this.label, this.icon, this.nachweis);
  final String id;
  final String label;
  final IconData icon;

  /// Credit that must stay visible on the map.
  final String nachweis;
}

const kartenStile = <KartenStil>[
  KartenStil(
    'satellit',
    'Satellit',
    Icons.satellite,
    'Sentinel-2 cloudless 2016 von EOX, CC BY 4.0 · © OpenStreetMap',
  ),
  KartenStil(
    'gelaende',
    'Gelände',
    Icons.terrain,
    '© OpenStreetMap-Mitwirkende, SRTM · Kartenstil © OpenTopoMap (CC BY-SA)',
  ),
  KartenStil(
    'nacht',
    'Nacht',
    Icons.nightlight_round,
    'Lichter der Städte: NASA Earth Observatory, NASA GIBS',
  ),
  KartenStil(
    'strasse',
    'Straße',
    Icons.map,
    '© OpenStreetMap-Mitwirkende',
  ),
];

KartenStil kartenStil(String id) =>
    kartenStile.firstWhere((s) => s.id == id, orElse: () => kartenStile.first);

const _agent = 'com.weltenbibliothek.app';

/// Tile layers of a style, for [FlutterMap.children] below the markers.
List<Widget> kartenStilLagen(BuildContext context, String id) {
  switch (id) {
    case 'gelaende':
      return [
        TileLayer(
          urlTemplate: 'https://tile.opentopomap.org/{z}/{x}/{y}.png',
          userAgentPackageName: _agent,
          maxNativeZoom: 17,
          maxZoom: 19,
        ),
        _KartenNachweis(kartenStil(id).nachweis),
      ];
    case 'nacht':
      return [
        TileLayer(
          urlTemplate: 'https://gibs.earthdata.nasa.gov/wmts/epsg3857/best/'
              'VIIRS_CityLights_2012/default/2012-01-01/'
              'GoogleMapsCompatible_Level8/{z}/{y}/{x}.jpg',
          userAgentPackageName: _agent,
          maxNativeZoom: 8,
          maxZoom: 19,
        ),
        _KartenNachweis(kartenStil(id).nachweis),
      ];
    case 'strasse':
      return [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: _agent,
          maxNativeZoom: 19,
          maxZoom: 19,
        ),
        _KartenNachweis(kartenStil(id).nachweis),
      ];
    default:
      return wbSatelliteLayers(context);
  }
}

class _KartenNachweis extends StatelessWidget {
  const _KartenNachweis(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerRight,
        child: RotatedBox(
          quarterTurns: 3,
          child: Container(
            color: const Color(0x80000000),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: Text(
              text,
              style: const TextStyle(color: Color(0xD9FFFFFF), fontSize: 12),
            ),
          ),
        ),
      );
}
