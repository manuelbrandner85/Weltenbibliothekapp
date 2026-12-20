// Model for the rooms "Vergessenes Wissen" and "Versunkene Zeiten": one find
// with real pictures, what is proven, how it is explained, and its originals.

import '../../../services/original_werk.dart';

/// A real picture with its author and free licence.
class FundBild {
  const FundBild(this.datei, this.text, this.urheber, this.lizenz, this.url);

  /// File below pages_extra/vergessen/.
  final String datei;
  final String text;
  final String urheber;
  final String lizenz;
  final String url;

  String get pfad => 'vergessen/$datei.webp';
}

class FundAbschnitt {
  const FundAbschnitt(this.titel, this.text);
  final String titel;
  final String text;
}

class FundQuelle {
  const FundQuelle(this.name, this.url);
  final String name;
  final String url;
}

/// One explanation people have given, and what speaks for and against it.
class FundDeutung {
  const FundDeutung(this.titel, this.dafuer, this.dagegen, this.stand);
  final String titel;
  final String dafuer;
  final String dagegen;

  /// Where research stands, in a few words.
  final String stand;
}

/// A moving picture made of single frames that the reader turns by hand.
class FundDrehung {
  const FundDrehung({
    required this.ordner,
    required this.bilder,
    required this.text,
    required this.urheber,
    required this.lizenz,
    required this.url,
    this.breite = 16,
    this.hoehe = 9,
  });

  /// Files vergessen/[ordner]/01.webp and so on.
  final String ordner;
  final int bilder;
  final String text;
  final String urheber;
  final String lizenz;
  final String url;
  final double breite;
  final double hoehe;

  String pfad(int i) =>
      'vergessen/$ordner/${(i + 1).toString().padLeft(2, '0')}.webp';
}

class Fund {
  const Fund({
    required this.id,
    required this.titel,
    required this.zeit,
    required this.kurz,
    required this.abschnitte,
    required this.quellen,
    this.bilder = const [],
    this.deutungen = const [],
    this.originale = const [],
    this.buecher = const [],
    this.drehung,
  });

  final String id;
  final String titel;

  /// Year or span, for example "um 1600".
  final String zeit;
  final String kurz;
  final List<FundAbschnitt> abschnitte;
  final List<FundBild> bilder;
  final List<FundDeutung> deutungen;
  final List<OriginalWerk> originale;

  /// Ids of books that are complete in the library of the app.
  final List<String> buecher;
  final List<FundQuelle> quellen;
  final FundDrehung? drehung;

  /// Everything readable, for the search of the app.
  String get worte => [
        zeit,
        for (final a in abschnitte) '${a.titel} ${a.text}',
        for (final d in deutungen) '${d.titel} ${d.dafuer} ${d.dagegen}',
        for (final o in originale) o.titel,
      ].join(' ');
}

/// Work at the Internet Archive, opened page by page.
String archivManifest(String id) =>
    'https://iiif.archive.org/iiif/3/$id/manifest.json';

/// A work of the Internet Archive for the reader. [start] counts from 0.
OriginalWerk archivWerk(String id, String titel, String satz,
        {int start = 0}) =>
    OriginalWerk(
      titel: titel,
      herkunft: 'Internet Archive, gemeinfrei',
      url: 'https://archive.org/details/$id',
      manifest: archivManifest(id),
      satz: satz,
      start: start,
    );
