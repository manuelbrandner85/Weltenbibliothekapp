// All topics of "Geheime Versuche mit dem Geist" and the common time line.

import 'geistversuche_akten1.dart';
import 'geistversuche_akten2.dart';
import 'geistversuche_modell.dart';

export 'geistversuche_modell.dart';

const _reihe = <GeistVersuch>[
  gvStargate,
  gvSwann,
  gvPrice,
  gvPuthoff,
  gvMcMoneagle,
  gvMars,
  gvGateway,
  gvWassiljew,
  gvKirlian,
  gvKulagina,
  gvMkultra,
  gvPear,
  gvGanzfeld,
];

/// The three parts of the overview.
enum GvTeil {
  usa('Die Seher der US-Regierung', 0, 7),
  sowjet('Hinter dem Eisernen Vorhang', 7, 10),
  labor('Drogen, Maschinen, rotes Licht', 10, 13);

  const GvTeil(this.titel, this.von, this.bis);
  final String titel;
  final int von;
  final int bis;

  List<GeistVersuch> get versuche => _reihe.sublist(von, bis);
}

const List<GeistVersuch> geistVersuche = _reihe;

GeistVersuch? geistVersuchMitId(String id) {
  for (final v in _reihe) {
    if (v.id == id) return v;
  }
  return null;
}

/// One line of the common time line with the topic behind it.
class GvEreignis {
  const GvEreignis(this.station, this.versuch);
  final GvStation station;
  final GeistVersuch versuch;
}

/// All events, oldest first. Events of the same year keep their order.
List<GvEreignis> geistZeitlinie() {
  final alle = [
    for (final v in _reihe)
      for (final s in v.stationen) GvEreignis(s, v),
  ];
  final nr = {for (var i = 0; i < alle.length; i++) alle[i]: i};
  return alle
    ..sort((a, b) {
      final jahr = a.station.jahr.compareTo(b.station.jahr);
      return jahr != 0 ? jahr : nr[a]!.compareTo(nr[b]!);
    });
}
