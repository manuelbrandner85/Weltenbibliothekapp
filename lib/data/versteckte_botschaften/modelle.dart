// "Versteckte Botschaften" (Vorhang): what a case and a document topic hold.
//
// No verdict anywhere: the claim and the answer of the people involved stand
// side by side, each with its sources, and the reader decides.

import '../akten/akten_modell.dart';

/// A page we opened and read ourselves.
class BotschaftQuelle {
  const BotschaftQuelle(this.name, this.url);
  final String name;
  final String url;
}

/// A page to read or watch on your own. [hinweis] says plainly what it is and
/// whether we could open it. Never used as support for a statement.
class BotschaftLink {
  const BotschaftLink(this.name, this.url, this.hinweis);
  final String name;
  final String url;
  final String hinweis;
}

/// Own drawings for what only tapping explains: timelines, the route of the
/// journey, the letters of the eye chart read as words.
enum BotschaftBild { rueckruf, geruecht, sehtafel, reise }

/// Protected pictures are quoted: small, unchanged, next to the text about
/// them, and never as a preview.
bool istBildzitat(AktenBild bild) => bild.herkunft.startsWith('Bildzitat');

class BotschaftFall {
  const BotschaftFall({
    required this.id,
    required this.titel,
    required this.jahr,
    required this.kurz,
    this.sehenTitel = 'Was zu sehen ist',
    required this.sehen,
    required this.behauptung,
    required this.stellungnahme,
    required this.danach,
    required this.quellen,
    this.originale = const [],
    this.bilder = const [],
    this.abstimmung = true,
  });

  final String id;
  final String titel;
  final String jahr;
  final String kurz;
  final String sehenTitel;
  final String sehen;
  final String behauptung;

  /// What Disney, the artists or other people involved say about it.
  final String stellungnahme;
  final String danach;
  final List<BotschaftQuelle> quellen;

  /// Photos and picture quotations, with author and licence.
  final List<AktenBild> originale;
  final List<BotschaftBild> bilder;

  /// Small picture for the list, null if there are only quotations.
  AktenBild? get vorschau {
    for (final b in originale) {
      if (!istBildzitat(b)) return b;
    }
    return null;
  }

  /// Only cases whose reading is open are put to the vote. The worker knows
  /// exactly these ids.
  final bool abstimmung;
}

class DokumentAbschnitt {
  const DokumentAbschnitt(this.titel, this.text, this.quellen,
      {this.originale = const []});
  final String titel;
  final String text;
  final List<BotschaftQuelle> quellen;
  final List<AktenBild> originale;
}

class DokumentThema {
  const DokumentThema({
    required this.id,
    required this.titel,
    required this.kurz,
    required this.foto,
    required this.abschnitte,
    this.links = const [],
    this.originale = const [],
    this.bilder = const [],
    this.mitCiaPapier = false,
  });

  final String id;
  final String titel;
  final String kurz;

  /// Photo asset of the app, not a picture from a film.
  final String foto;
  final List<DokumentAbschnitt> abschnitte;
  final List<BotschaftLink> links;
  final List<AktenBild> originale;
  final List<BotschaftBild> bilder;
  final bool mitCiaPapier;
}

class BotschaftKapitel {
  const BotschaftKapitel({
    required this.titel,
    required this.kurz,
    required this.foto,
    this.faelle = const [],
    this.themen = const [],
  });

  final String titel;
  final String kurz;
  final String foto;
  final List<BotschaftFall> faelle;
  final List<DokumentThema> themen;
}

/// One stop of a timeline drawing.
class BotschaftStation {
  const BotschaftStation(this.wann, this.text);
  final String wann;
  final String text;
}
