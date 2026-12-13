// One station on the timeline of mankind.

import '../akten/akten_modell.dart';
import '../erklaert/erklaert_modell.dart' show Verweis;

class ZeitEintrag {
  const ZeitEintrag({
    required this.id,
    required this.gruppe,
    required this.jahr,
    required this.wann,
    required this.titel,
    required this.kurz,
    required this.text,
    this.quellen = const [],
    this.bilder = const [],
    this.verweise = const [],
  });

  /// Also the slug of the table ursprung_timeline.
  final String id;
  final String gruppe;

  /// Year for the order, negative before our era. Open questions come last.
  final double jahr;
  final String wann;
  final String titel;
  final String kurz;

  /// Paragraphs are separated by an empty line.
  final String text;
  final List<AktenQuelle> quellen;
  final List<AktenBild> bilder;
  final List<Verweis> verweise;
}
