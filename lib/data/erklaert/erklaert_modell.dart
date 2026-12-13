// Things explained in small steps: money, world politics, science, networks.
//
// Pictures, sources and stations are the ones of the Akten, so both kinds of
// pages look alike. A subject that stands elsewhere in the app is linked with
// a [Verweis] instead of being told twice.

import '../akten/akten_modell.dart';

/// A way to another page of the app: source and id of the search register.
/// The source `artikel` stands for an article of the knowledge tab.
class Verweis {
  const Verweis(this.text, this.quelle, this.id);
  final String text;
  final String quelle;
  final String id;
}

/// Something to try on the page itself.
enum Mitmachen { nichts, zinsen, kaufkraft, pendel, zeit, magnetpol }

class ErklaertThema {
  const ErklaertThema({
    required this.id,
    required this.titel,
    required this.kurz,
    required this.abschnitte,
    this.gruppe = '',
    this.titelbild,
    this.stationen = const [],
    this.stationenTitel = 'Der Reihe nach',
    this.mitmachen = Mitmachen.nichts,
    this.verweise = const [],
    this.frage = '',
  });

  final String id;
  final String titel;
  final String kurz;

  /// Filter on the page of the area, empty without one.
  final String gruppe;
  final AktenBild? titelbild;
  final List<AktenAbschnitt> abschnitte;
  final List<AktenStation> stationen;
  final String stationenTitel;
  final Mitmachen mitmachen;
  final List<Verweis> verweise;
  final String frage;
}

class ErklaertBereich {
  const ErklaertBereich({
    required this.id,
    required this.titel,
    required this.kurz,
    required this.einleitung,
    required this.foto,
    required this.themen,
    this.hinweis = '',
    this.verweise = const [],
  });

  final String id;
  final String titel;
  final String kurz;
  final String einleitung;

  /// Photo asset of the app.
  final String foto;
  final List<ErklaertThema> themen;
  final String hinweis;
  final List<Verweis> verweise;

  List<String> get gruppen => {
        for (final t in themen)
          if (t.gruppe.isNotEmpty) t.gruppe,
      }.toList();
}
