// Hidden knowledge of the world Materie: one case with both sides, its
// originals to leaf through and its recordings.

import '../../services/original_werk.dart';
import '../akten/akten_modell.dart';

/// One recording in an archive.
class VerborgenTon {
  const VerborgenTon({
    required this.titel,
    required this.ton,
    required this.herkunft,
    required this.url,
    required this.lizenz,
    this.text = '',
  });

  final String titel;

  /// Address of the sound file (mp3).
  final String ton;
  final String herkunft;
  final String url;
  final String lizenz;

  /// What is said or heard, in German.
  final String text;
}

/// One thing that opens directly: name, one sentence, address.
class VerborgenZiel {
  const VerborgenZiel(this.name, this.satz, this.url);
  final String name;
  final String satz;
  final String url;
}

class VerborgenFall {
  const VerborgenFall({
    required this.id,
    required this.titel,
    required this.zeit,
    required this.kurz,
    required this.quellen,
    this.erzaehlt = '',
    this.belegt = '',
    this.erzaehltTitel = 'Was erzählt wird',
    this.belegtTitel = 'Was belegt ist',
    this.bilder = const [],
    this.originale = const [],
    this.toene = const [],
    this.stationen = const [],
    this.abschnitte = const [],
  });

  final String id;
  final String titel;
  final String zeit;
  final String kurz;
  final String erzaehlt;
  final String belegt;
  final String erzaehltTitel;
  final String belegtTitel;
  final List<AktenBild> bilder;
  final List<OriginalWerk> originale;
  final List<VerborgenTon> toene;
  final List<AktenStation> stationen;
  final List<AktenAbschnitt> abschnitte;
  final List<AktenQuelle> quellen;
}
