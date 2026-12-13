// Dossiers: one subject with its claim, the sources, documents and pictures.
//
// No verdict anywhere: what is said and what documents, courts or the people
// involved say stand side by side, and the reader decides.

/// A page we opened and read ourselves.
class AktenQuelle {
  const AktenQuelle(this.name, this.url);
  final String name;
  final String url;
}

/// Picture or scanned page next to the web build (pages_extra/akten/).
class AktenBild {
  const AktenBild({
    required this.datei,
    required this.breite,
    required this.hoehe,
    required this.text,
    required this.herkunft,
    required this.url,
  });

  /// Path below pages_extra/, for example `akten/jonastal_1.webp`.
  final String datei;
  final int breite;
  final int hoehe;

  /// What the picture shows, also read out by a screen reader.
  final String text;

  /// Archive or author with licence, for example "Bundesarchiv, CC BY-SA 3.0".
  final String herkunft;
  final String url;
}

/// One stop on a line through time.
class AktenStation {
  const AktenStation(this.wann, this.text);
  final String wann;
  final String text;
}

class AktenAbschnitt {
  const AktenAbschnitt(this.titel, this.text,
      {this.quellen = const [], this.bilder = const []});
  final String titel;
  final String text;
  final List<AktenQuelle> quellen;
  final List<AktenBild> bilder;
}

class AktenThema {
  const AktenThema({
    required this.id,
    required this.titel,
    required this.zeit,
    required this.kurz,
    required this.erzaehlt,
    required this.unterlagen,
    this.erzaehltTitel = 'Was erzählt wird',
    this.unterlagenTitel = 'Was in den Unterlagen steht',
    this.abschnitte = const [],
    this.stationen = const [],
    this.titelbild,
    this.frage = '',
    this.quellen = const [],
  });

  final String id;
  final String titel;
  final String zeit;
  final String kurz;

  /// What videos, books and witnesses tell.
  final String erzaehlt;
  final String erzaehltTitel;

  /// What files, studies, courts or the people involved say.
  final String unterlagen;
  final String unterlagenTitel;
  final List<AktenAbschnitt> abschnitte;
  final List<AktenStation> stationen;
  final AktenBild? titelbild;

  /// One question to think on.
  final String frage;
  final List<AktenQuelle> quellen;
}

class AktenBereich {
  const AktenBereich({
    required this.id,
    required this.titel,
    required this.kurz,
    required this.einleitung,
    required this.foto,
    required this.themen,
    this.hinweis = '',
  });

  final String id;
  final String titel;
  final String kurz;
  final String einleitung;

  /// Photo asset of the app.
  final String foto;
  final List<AktenThema> themen;
  final String hinweis;
}
