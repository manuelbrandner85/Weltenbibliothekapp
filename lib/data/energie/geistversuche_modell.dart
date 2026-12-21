// Building blocks of "Geheime Versuche mit dem Geist".
// Papers and links are the same as in "Unterdrückte Heilmethoden".

import '../akten/akten_modell.dart';
import 'heilmethoden_modell.dart';

/// What the reader can try out: two tools of the world Ursprung and two
/// tests of this feature.
enum GvUebung {
  fernwahrnehmung('Fernwahrnehmung üben',
      'Ein verschlossenes Ziel, deine Eindrücke, vier Bilder zur Wahl.'),
  gateway('In den Gateway-Raum',
      'Mit Kopfhörern in die Stille, so wie es Monroe gelehrt hat.'),
  gedanken('Gedanken übertragen, zu zweit',
      'Einer sendet ein Bild, der andere empfängt es. Mit echter Zählung.'),
  zufall(
      'Den Zufall lenken',
      'Zweitausend Münzwürfe und dein Wille, nach dem Vorbild von '
          'Princeton.');

  const GvUebung(this.titel, this.text);
  final String titel;
  final String text;
}

/// One event for the common time line.
class GvStation {
  const GvStation(this.jahr, this.wann, this.text);
  final int jahr;
  final String wann;
  final String text;
}

class GeistVersuch {
  const GeistVersuch({
    required this.id,
    required this.titel,
    required this.wer,
    required this.wann,
    required this.jahr,
    required this.kurz,
    required this.bild,
    required this.erzaehlung,
    required this.stationen,
    required this.dokumente,
    required this.andere,
    required this.offiziell,
    required this.offen,
    required this.uebungen,
    required this.heisst,
    required this.tun,
    this.seiten = false,
    this.wege = const [],
    required this.quellen,
  });

  final String id;
  final String titel;
  final String wer;
  final String wann;

  /// Place in the list, oldest first.
  final int jahr;
  final String kurz;
  final AktenBild bild;
  final List<String> erzaehlung;
  final List<GvStation> stationen;
  final List<HeilDokument> dokumente;
  final String andere;
  final String offiziell;
  final List<String> offen;
  final List<GvUebung> uebungen;
  final String heisst;
  final String tun;

  /// Shows the ten pages of the Gateway report.
  final bool seiten;
  final List<HeilWeg> wege;
  final List<AktenQuelle> quellen;
}
