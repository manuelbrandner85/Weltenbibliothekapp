// Data of the area Heilkunde. Traditional use stands beside what experts
// write, and every entry names its risks. No promise of healing anywhere.

import '../akten/akten_modell.dart';

/// A plant that is easily mistaken for another one.
class Doppelgaenger {
  const Doppelgaenger(this.name, this.lat, this.unterschied,
      {this.giftig = false, this.bild});
  final String name;
  final String lat;
  final String unterschied;
  final bool giftig;
  final AktenBild? bild;
}

class HeilPflanze {
  const HeilPflanze({
    required this.id,
    required this.name,
    required this.lat,
    required this.weitere,
    required this.familie,
    required this.erkennen,
    required this.ort,
    required this.monate,
    required this.teile,
    required this.schutz,
    required this.doppel,
    required this.nutzen,
    required this.zubereitung,
    required this.achtung,
    required this.fachleute,
    required this.hilft,
    required this.jahr,
    required this.bild,
  });
  final String id;
  final String name;
  final String lat;
  final List<String> weitere;
  final String familie;
  final String erkennen;
  final String ort;

  /// Months to gather it. Empty when it should not be taken from the wild.
  final List<int> monate;
  final String teile;

  /// Nature protection and where to get it instead.
  final String schutz;
  final List<Doppelgaenger> doppel;
  final String nutzen;
  final String zubereitung;
  final String achtung;
  final String fachleute;

  /// Keys of [beschwerden].
  final List<String> hilft;
  final String jahr;
  final AktenBild bild;
}

class Hausmittel {
  const Hausmittel(this.name, this.soGehtEs, this.hinweis);
  final String name;
  final String soGehtEs;
  final String hinweis;
}

class HausmittelThema {
  const HausmittelThema({
    required this.id,
    required this.name,
    required this.kurz,
    required this.mittel,
    required this.pflanzen,
    required this.arzt,
    required this.notruf,
  });
  final String id;
  final String name;
  final String kurz;
  final List<Hausmittel> mittel;

  /// Ids of matching plants.
  final List<String> pflanzen;
  final String arzt;

  /// When to call 112. Empty when it hardly ever applies.
  final String notruf;
}

class Heiltradition {
  const Heiltradition({
    required this.id,
    required this.name,
    required this.ort,
    required this.zeit,
    required this.text,
    required this.heute,
    required this.bild,
    required this.quellen,
  });
  final String id;
  final String name;
  final String ort;
  final String zeit;
  final List<String> text;
  final String heute;
  final AktenBild bild;
  final List<AktenQuelle> quellen;
}

class ErnaehrungThema {
  const ErnaehrungThema({
    required this.id,
    required this.name,
    required this.kurz,
    required this.text,
    required this.probier,
    required this.achtung,
    required this.bild,
  });
  final String id;
  final String name;
  final String kurz;
  final List<String> text;
  final String probier;
  final String achtung;
  final AktenBild bild;
}

class ApothekeDing {
  const ApothekeDing(this.name, this.wozu, this.hinweis);
  final String name;
  final String wozu;
  final String hinweis;
}

class ApothekeGruppe {
  const ApothekeGruppe(this.name, this.dinge);
  final String name;
  final List<ApothekeDing> dinge;
}

class Gewohnheit {
  const Gewohnheit(this.zeit, this.name, this.text, this.minuten);
  final String zeit;
  final String name;
  final String text;
  final int minuten;
}

/// What a plant is traditionally used for.
const beschwerden = {
  'erkaeltung': 'Erkältung',
  'husten': 'Husten',
  'hals': 'Hals',
  'mund': 'Mund',
  'magen': 'Magen',
  'verdauung': 'Verdauung',
  'schlaf': 'Schlaf',
  'unruhe': 'Unruhe',
  'kopf': 'Kopf',
  'haut': 'Haut',
  'wunden': 'Wunden',
  'gelenke': 'Muskeln und Gelenke',
  'blase': 'Blase',
  'frauen': 'Regel',
  'kreislauf': 'Herz und Kreislauf',
};

const monatsnamen = [
  'Januar',
  'Februar',
  'März',
  'April',
  'Mai',
  'Juni',
  'Juli',
  'August',
  'September',
  'Oktober',
  'November',
  'Dezember',
];
