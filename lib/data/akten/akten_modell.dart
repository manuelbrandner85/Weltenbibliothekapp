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

/// A person who was there or left, in their own words.
class AktenZeuge {
  const AktenZeuge({
    required this.name,
    required this.rolle,
    required this.text,
    required this.quelle,
    this.wann = '',
    this.original = '',
    this.aufnahme = '',
  });
  final String name;

  /// What the person was at the time.
  final String rolle;

  /// German; a translation when [original] is set.
  final String text;
  final String original;
  final String wann;
  final AktenQuelle quelle;

  /// Page with the recording, if there is one.
  final String aufnahme;
}

/// Denied first, admitted later.
class AktenWende {
  const AktenWende({
    required this.geleugnetWann,
    required this.geleugnet,
    required this.bestaetigtWann,
    required this.bestaetigt,
    required this.quelle,
  });
  final String geleugnetWann;

  /// Who denied what, with name or office.
  final String geleugnet;
  final String bestaetigtWann;
  final String bestaetigt;
  final AktenQuelle quelle;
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
    this.zeugen = const [],
    this.offen = const [],
    this.geld = '',
    this.wende,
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

  final List<AktenZeuge> zeugen;

  /// What nobody has answered yet.
  final List<String> offen;

  /// Who paid and who earned.
  final String geld;
  final AktenWende? wende;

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
