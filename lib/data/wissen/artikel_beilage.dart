// What belongs to an article besides its text: pictures, sources and the
// places in the app that treat the subject further. Looked up by article id,
// so it always fits the installed version of the app.

import '../akten/akten_modell.dart';
import 'artikel_beilagen_energie.dart';
import 'artikel_beilagen_materie.dart';
import 'artikel_beilagen_ursprung.dart';

class ArtikelVerweis {
  const ArtikelVerweis(this.titel, this.ziel);
  final String titel;

  /// `artikel:<id>`, `akte:<subject id>` or `seite:<key>`, see
  /// lib/screens/wissen/artikel_verweise.dart.
  final String ziel;
}

class ArtikelBeilage {
  const ArtikelBeilage({
    this.bilder = const [],
    this.quellen = const [],
    this.weiter = const [],
  });

  /// The first one stands above the text.
  final List<AktenBild> bilder;
  final List<AktenQuelle> quellen;
  final List<ArtikelVerweis> weiter;
}

ArtikelBeilage beilageFuer(String artikelId) =>
    materieBeilagen[artikelId] ??
    energieBeilagen[artikelId] ??
    ursprungBeilagen[artikelId] ??
    const ArtikelBeilage();
