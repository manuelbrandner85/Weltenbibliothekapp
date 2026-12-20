// "Die versiegelte Akte": one little known case per week, locked by a puzzle
// that is solved by looking closely at a real picture or scan.

import '../../services/original_werk.dart';
import '../akten/akten_modell.dart';

class VersiegelteAkte {
  const VersiegelteAkte({
    required this.id,
    required this.welt,
    required this.zeichen,
    required this.andeutung,
    required this.raetsel,
    required this.raetselBilder,
    required this.loesungen,
    required this.tipps,
    required this.aufloesung,
    required this.titel,
    required this.zeit,
    required this.kurz,
    required this.erzaehlt,
    required this.belegt,
    required this.abschnitte,
    required this.originale,
    required this.quellen,
    this.bilder = const [],
  });

  final String id;

  /// Name of the world, see WBWorld.
  final String welt;

  /// File number on the sealed cover. The title stays hidden until opened.
  final String zeichen;

  /// What may be said while the file is sealed.
  final String andeutung;

  final String raetsel;
  final List<AktenBild> raetselBilder;

  /// All accepted answers, compared after [raetselForm].
  final List<String> loesungen;

  /// Exactly two, the second one clearer than the first.
  final List<String> tipps;

  /// How the puzzle works out, shown in the opened file.
  final String aufloesung;

  final String titel;
  final String zeit;
  final String kurz;
  final String erzaehlt;
  final String belegt;
  final List<AktenAbschnitt> abschnitte;
  final List<AktenBild> bilder;
  final List<OriginalWerk> originale;
  final List<AktenQuelle> quellen;

  bool passt(String eingabe) {
    final form = raetselForm(eingabe);
    return form.isNotEmpty && loesungen.any((l) => raetselForm(l) == form);
  }
}

const _ersatz = {
  'ä': 'ae', 'ö': 'oe', 'ü': 'ue', 'ß': 'ss', 'é': 'e', 'è': 'e', 'ê': 'e',
  'à': 'a', 'á': 'a', 'â': 'a', 'î': 'i', 'í': 'i', 'ô': 'o', 'ó': 'o',
  'û': 'u', 'ú': 'u', 'ç': 'c', //
};

/// Letters and digits only, so that upper case, umlauts, accents, spaces and
/// punctuation never decide about right and wrong.
String raetselForm(String text) => text
    .toLowerCase()
    .split('')
    .map((c) => _ersatz[c] ?? c)
    .join()
    .replaceAll(RegExp('[^a-z0-9]'), '');
