// Shapes of the feature "Mystiker und Eingeweihte".

import '../akten/akten_modell.dart';
import '../verborgene_lehren/modell.dart';

class MystikKapitel {
  const MystikKapitel(this.titel, this.text);
  final String titel;
  final String text;
}

/// A sentence out of an old edition. [deutsch] was translated for this app,
/// or stays empty when the edition already is German.
class MystikWort {
  const MystikWort(this.original, this.fund, {this.deutsch = '', this.wo = ''});

  final String original;
  final String deutsch;
  final Fund fund;

  /// Where the sentence belongs, in a few words.
  final String wo;

  String get text => deutsch.isEmpty ? original : deutsch;
}

class MystikSchritt {
  const MystikSchritt(this.titel, this.text, this.sekunden);
  final String titel;
  final String text;
  final int sekunden;
}

class MystikUebung {
  const MystikUebung({
    required this.titel,
    required this.herkunft,
    required this.vorher,
    required this.schritte,
    required this.heisst,
    required this.heute,
    required this.frage,
  });

  final String titel;

  /// What of it is old and what was adapted for the app.
  final String herkunft;
  final String vorher;
  final List<MystikSchritt> schritte;
  final String heisst;
  final String heute;

  /// Goes into the diary after the practice.
  final String frage;

  int get minuten =>
      (schritte.fold<int>(0, (s, e) => s + e.sekunden) / 60).ceil();
}

class MystikWeg {
  const MystikWeg(this.text, this.ziel);
  final String text;

  /// 'meister:id', 'schrift:id' or anything that oeffneLehrZiel knows.
  final String ziel;
}

class Mystiker {
  const Mystiker({
    required this.id,
    required this.name,
    required this.wann,
    required this.geboren,
    required this.kurz,
    required this.stimme,
    required this.bild,
    required this.kapitel,
    required this.stationen,
    required this.worte,
    required this.uebung,
    required this.strittig,
    required this.quellen,
    this.wege = const [],
  });

  final String id;
  final String name;
  final String wann;

  /// Year of birth, used to sort the line through time.
  final int geboren;
  final String kurz;

  /// Result of the quiz: why this voice may fit.
  final String stimme;
  final AktenBild bild;
  final List<MystikKapitel> kapitel;
  final List<AktenStation> stationen;
  final List<MystikWort> worte;
  final MystikUebung uebung;

  /// What is legend, disputed or dark.
  final String strittig;
  final List<MystikWeg> wege;
  final List<AktenQuelle> quellen;
}
