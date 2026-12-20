// Erweiterung 3: unified "Vier-Welten-Karte" data layer.
//
// Adapts the places of the four worlds (karten_welten.dart) into ONE list of
// [UnifiedMapMarker]s grouped into toggleable map layers -- WITHOUT touching
// or duplicating the source data.
// The original per-world maps stay fully intact; this only re-projects their
// data for the shared layered map.

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../widgets/karten/karten_welten.dart';
import 'energie_kraftorte.dart';
import 'karten_modell.dart';
import 'materie_locations.dart';

/// A map layer definition (one per source world).
class MapLayer {
  final String id;
  final String label;
  final String world;
  final Color color;
  final IconData icon;

  const MapLayer({
    required this.id,
    required this.label,
    required this.world,
    required this.color,
    required this.icon,
  });
}

/// The layers of the four worlds.
class MapLayers {
  static const geopolitik = MapLayer(
    id: 'geopolitik',
    label: 'Geopolitik-Hotspots',
    world: 'materie',
    color: Color(0xFF1970FF),
    icon: Icons.public,
  );
  static const kraftorte = MapLayer(
    id: 'kraftorte',
    label: 'Kraftorte',
    world: 'energie',
    color: Color(0xFF9E38FF),
    icon: Icons.bolt,
  );
  static const symbolorte = MapLayer(
    id: 'symbol',
    label: 'Machtzentren',
    world: 'vorhang',
    color: Color(0xFFEBBE3A),
    icon: Icons.visibility,
  );
  static const historisch = MapLayer(
    id: 'historisch',
    label: 'Historische Orte',
    world: 'ursprung',
    color: Color(0xFF00E9BB),
    icon: Icons.account_balance,
  );

  static const forschung = MapLayer(
    id: 'forschung',
    label: 'Forschung und Überlieferung',
    world: 'ursprung',
    color: Color(0xFF7FB7A6),
    icon: Icons.psychology,
  );

  /// Places of the Tresor. Not in [all]: it shows only to people who may
  /// open the Tresor, and its pins come from the server.
  static const tresor = MapLayer(
    id: 'tresor',
    label: 'Tresor',
    world: 'materie',
    color: Color(0xFFEBBE3A),
    icon: Icons.lock_rounded,
  );

  static const List<MapLayer> all = [
    geopolitik,
    kraftorte,
    symbolorte,
    historisch,
    forschung,
  ];

  /// First layer of a world.
  static MapLayer forWorld(String world) =>
      all.firstWhere((l) => l.world == world, orElse: () => geopolitik);

  static MapLayer byId(String id) => id == tresor.id
      ? tresor
      : all.firstWhere((l) => l.id == id, orElse: () => geopolitik);

  /// Default-active layer ids per world (each world highlights its own data
  /// first; the others can be toggled on for the cross-world view).
  static Set<String> defaultsFor(String world) {
    switch (world) {
      case 'energie':
        return {kraftorte.id};
      case 'vorhang':
        return {symbolorte.id};
      case 'ursprung':
        return {historisch.id, forschung.id};
      case 'materie':
      default:
        return {geopolitik.id};
    }
  }
}

/// A single marker on the unified map, normalized from any source world.
/// Plain Dart class (NO Dart 3 record types).
class UnifiedMapMarker {
  final String layerId;
  final String name;
  final LatLng position;
  final String? subtitle;
  final String description;
  final List<String> alteNamen;

  /// The whole place with photo, facts and sources.
  final KartenOrt? ort;

  const UnifiedMapMarker({
    required this.layerId,
    required this.name,
    required this.position,
    this.subtitle,
    required this.description,
    this.alteNamen = const [],
    this.ort,
  });
}

/// Builds the full marker set across all four worlds.
List<UnifiedMapMarker> buildUnifiedMarkers() {
  final out = <UnifiedMapMarker>[];
  void welt(String welt, List<KartenOrt> orte, {int kurz = 0}) {
    for (final (i, o) in orte.indexed) {
      final layer = welt == 'ursprung' && o.category != 'archaeology'
          ? MapLayers.forschung
          : MapLayers.forWorld(welt);
      out.add(UnifiedMapMarker(
        layerId: layer.id,
        name: o.name,
        position: LatLng(o.lat, o.lng),
        subtitle: kartenKategorie(welt, o.category).label,
        description: i < kurz ? o.founded : o.description,
        alteNamen: o.alteNamen,
        ort: o,
      ));
    }
  }

  // Materie and Energie keep their short text in the first line.
  welt('materie', materieOrte, kurz: allMaterieLocations.length);
  welt('energie', energieOrte, kurz: allEnergieLocations.length);
  welt('vorhang', vorhangOrte);
  welt('ursprung', ursprungOrte);
  return out;
}
