// A great question: five levels to go deeper and doors to other questions.

import '../akten/akten_modell.dart';
import '../erklaert/erklaert_modell.dart';

/// Names of the five levels, the same for every question.
const ebenenNamen = [
  'Die Frage',
  'Was erzählt wird',
  'Was Forscher fanden',
  'Wo es hakt',
  'Was bleibt',
];

/// A door at the end of level [ab] to level [ebene] of another question.
class FragenSprung {
  const FragenSprung(this.ab, this.text, this.frage, this.ebene);
  final int ab;
  final String text;
  final String frage;
  final int ebene;
}

class GrosseFrage {
  const GrosseFrage({
    required this.id,
    required this.titel,
    required this.kurz,
    required this.ebenen,
    this.titelbild,
    this.spruenge = const [],
    this.verweise = const [],
  });

  final String id;
  final String titel;
  final String kurz;

  /// Always five.
  final List<AktenAbschnitt> ebenen;
  final AktenBild? titelbild;
  final List<FragenSprung> spruenge;
  final List<Verweis> verweise;
}
