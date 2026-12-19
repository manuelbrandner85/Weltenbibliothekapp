// Energie map: places of power, temples, caves and ley lines. Uses the
// shared world map (KartenTab) with the Energie colours and categories,
// the ley lines as an extra layer, live pins on long press and the earlier
// bookmarks. The category enum and the data class of the places stay here.

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/karten_modell.dart';
import '../../widgets/karten/energie_ley_linien.dart';
import '../../widgets/karten/karten_tab.dart';
import '../../widgets/karten/karten_welten.dart';

/// ENERGIE-Karte Tab - Spirituelle Kraftorte & Ley-Lines
class EnergieKarteTabPro extends StatefulWidget {
  const EnergieKarteTabPro({super.key, this.start});

  /// Name of the place to open first.
  final String? start;

  @override
  State<EnergieKarteTabPro> createState() => _EnergieKarteTabProState();
}

class _EnergieKarteTabProState extends State<EnergieKarteTabPro> {
  static const _farbe = Color(0xFFAD22C5);
  static const _flaeche = Color(0xFF17131A);

  bool _leyLinien = true;
  late final List<Polyline> _linien = energieLeyLinien();

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      fullWidth: true,
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF070608),
      body: KartenTab(
        world: WBWorld.energie,
        titel: 'Kraftorte und heilige Stätten',
        orte: energieOrte,
        kategorien: energieKategorien,
        farbe: _farbe,
        flaeche: _flaeche,
        punkteTitel: 'Wichtige Punkte',
        leuteTitel: 'Personen',
        start: widget.start,
        startMitte: const LatLng(46.8182, 8.2275),
        startZoom: 5,
        livePins: true,
        suchHinweis: 'Kraftorte, Tempel, Ley-Lines suchen',
        zusatzLagen: [
          if (_leyLinien) PolylineLayer(polylines: _linien),
        ],
        kopfZusatz: [
          FilterChip(
            selected: _leyLinien,
            showCheckmark: false,
            avatar: Icon(_leyLinien ? Icons.visibility : Icons.visibility_off,
                size: 18, color: Colors.white),
            label: Text(_leyLinien ? 'Ley-Lines an' : 'Ley-Lines aus'),
            tooltip: 'Ley-Lines sind eine esoterische Überlieferung, '
                'keine gemessene Erscheinung.',
            onSelected: (v) => setState(() => _leyLinien = v),
            selectedColor: _farbe.withValues(alpha: 0.35),
            backgroundColor: _flaeche.withValues(alpha: 0.9),
            labelStyle: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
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

  /// Year it began, negative before Christ.
  final int? jahr;

  /// People who matter here.
  final List<String> leute;

  /// Links to other places of the Energie map, with year and source.
  final List<KartenVerbindung> verbindungen;

  /// Short time line, each line "year: what happened".
  final List<String> zeitleiste;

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
    this.jahr,
    this.leute = const [],
    this.verbindungen = const [],
    this.zeitleiste = const [],
  });
}
