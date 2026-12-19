import 'package:latlong2/latlong.dart';
import '../data/karten_modell.dart';
import 'location_category.dart';

/// Detaillierte Location-Information für Materie-Weltkarte
///
/// Enthält alle Informationen zu einem Location-Marker:
/// - Basis-Infos (Name, Beschreibung, Position)
/// - Kategorisierung (category, keywords, date)
/// - Medien (Bilder, Videos, Quellen)
/// - Alternative Sichtweisen (official/alternative/evidence)
class MaterieLocationDetail {
  final String name;
  final String description;
  final String detailedInfo;
  final LatLng position;
  final LocationCategory category;
  final List<String> keywords;
  final DateTime? date;
  final List<String> imageUrls;
  final List<String> videoUrls; // YouTube Video IDs
  final List<String> sources;

  /// Ids of files, see data/akten/akten_katalog.dart.
  final List<String> akten;

  /// The same place on another map: "world|name".
  final List<String> auch;

  /// People who matter here.
  final List<String> leute;

  /// Links to other places of the Materie map, with year and source.
  final List<KartenVerbindung> verbindungen;

  /// Short time line, each line "year: what happened".
  final List<String> zeitleiste;

  // 🔥 NEUE FELDER: Alternative Sichtweisen
  final String? officialNarrative; // Offizielle Version/Mainstream-Narrative
  final String?
      alternativeView; // Alternative/Verschwörungstheoretische Sichtweise
  final String? evidence; // Beweise/Indizien für alternative Sichtweise

  const MaterieLocationDetail({
    required this.name,
    required this.description,
    required this.detailedInfo,
    required this.position,
    required this.category,
    this.keywords = const [],
    this.date,
    this.imageUrls = const [],
    this.videoUrls = const [],
    this.sources = const [],
    this.akten = const [],
    this.auch = const [],
    this.leute = const [],
    this.verbindungen = const [],
    this.zeitleiste = const [],
    this.officialNarrative,
    this.alternativeView,
    this.evidence,
  });
}
