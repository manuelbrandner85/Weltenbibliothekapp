// Shared parts of the four world maps.

/// A checked YouTube video: it exists, may be embedded and fits the place.
class KartenVideo {
  const KartenVideo(this.titel, this.kanal);
  final String titel;
  final String kanal;
}

/// A link between two centres of power, with year and source.
class KartenVerbindung {
  const KartenVerbindung(this.ziel, this.was, this.jahr, this.quelle);

  /// Name of the other place. Must exist on the same map.
  final String ziel;
  final String was;
  final String jahr;

  /// "Name | https://..."
  final String quelle;
}

/// A source line is "Name | https://..." or just a book title.
class KartenQuelle {
  const KartenQuelle(this.name, this.url);

  factory KartenQuelle.lesen(String zeile) {
    final i = zeile.lastIndexOf(' | http');
    if (i < 0) return KartenQuelle(zeile.trim(), '');
    return KartenQuelle(
        zeile.substring(0, i).trim(), zeile.substring(i + 3).trim());
  }

  final String name;
  final String url;
}

/// A place of any world map. Vorhang and Ursprung keep their places in this
/// form, Materie and Energie are read into it by kartenOrtFinden.
class KartenOrt {
  const KartenOrt({
    required this.name,
    required this.badge,
    required this.founded,
    required this.description,
    required this.category,
    required this.land,
    required this.lat,
    required this.lng,
    this.influence = '',
    this.punkte = const [],
    this.leute = const [],
    this.verbindungen = const [],
    this.quellen = const [],
    this.videos = const [],
    this.akten = const [],
    this.alteNamen = const [],
    this.auch = const [],
    this.imageUrl,
    this.jahr,
    this.zeitleiste = const [],
    this.stichworte = const [],
    this.bilder = const [],
  });

  final String name;
  final String badge;

  /// When and by whom it began.
  final String founded;
  final String description;

  /// What it is about, in a few words.
  final String influence;
  final String category;
  final String land;
  final double lat;
  final double lng;

  /// Short facts and figures.
  final List<String> punkte;
  final List<String> leute;
  final List<KartenVerbindung> verbindungen;

  /// "Name | https://..."
  final List<String> quellen;

  /// YouTube ids from karten_videos.dart.
  final List<String> videos;

  /// Ids of files, see akten_katalog.dart.
  final List<String> akten;

  /// Earlier names, so that old bookmarks still count.
  final List<String> alteNamen;

  /// The same place on another map: "world|name".
  final List<String> auch;
  final String? imageUrl;

  /// Year it began or happened, negative before Christ. When null the year
  /// is read from [founded], see kartenJahr in karten_logik.dart.
  final int? jahr;

  /// Short time line, each line "year: what happened".
  final List<String> zeitleiste;

  /// Extra search words.
  final List<String> stichworte;

  /// More checked pictures after [imageUrl].
  final List<String> bilder;

  bool passt(String suche) {
    final s = suche.trim().toLowerCase();
    if (s.isEmpty) return true;
    return [name, badge, land, influence, ...leute, ...alteNamen, ...stichworte]
        .any((t) => t.toLowerCase().contains(s));
  }
}
