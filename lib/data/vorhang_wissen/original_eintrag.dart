// One entry of the rooms with originals in the world Vorhang: what is told,
// what is proven, the scans themselves and what to look out for.

import '../../services/original_werk.dart';

const _ia = 'https://iiif.archive.org/iiif/3/';

/// Manifest of a work kept by the Internet Archive.
String archivManifest(String id) => '$_ia$id/manifest.json';

/// Page of a work at the Internet Archive.
String archivSeite(String id) => 'https://archive.org/details/$id';

class OriginalEintrag {
  const OriginalEintrag({
    required this.id,
    required this.titel,
    required this.kurz,
    required this.bild,
    required this.belegt,
    required this.werke,
    required this.quellen,
    this.erzaehlt = '',
    this.punkte = const [],
    this.punkteTitel = '',
    this.hinweis = '',
    this.bildText = '',
    this.ausleihe = '',
  });

  final String id;
  final String titel;

  /// Internet Archive item of a book still protected here: the reader
  /// opens it there and borrows it with an own account.
  final String ausleihe;

  /// One sentence for the list.
  final String kurz;

  /// Path below pages_extra/ or a full https address.
  final String bild;

  /// What the picture shows, also read out to people who cannot see it.
  final String bildText;

  /// What is told about it. Empty when there is no legend.
  final String erzaehlt;

  /// What is known from sources.
  final String belegt;
  final List<OriginalWerk> werke;

  /// Heading and text of single points, for example tricks.
  final List<(String, String)> punkte;
  final String punkteTitel;

  /// Name and address.
  final List<(String, String)> quellen;

  /// Calm remark at the end, for example on rights or on safety.
  final String hinweis;
}

/// Single page of a scan at the Internet Archive, for excerpts. [ausschnitt]
/// is an area in percent ("x,y,width,height").
OriginalSeite archivScan(String id, String name, int seite,
    {String label = '', String ausschnitt = ''}) {
  final n = '$seite'.padLeft(4, '0');
  final dienst = 'https://iiif.archive.org/image/iiif/3/$id%2F${name}_jp2.zip'
      '%2F${name}_jp2%2F${name}_$n.jp2';
  return ausschnitt.isEmpty
      ? OriginalSeite('$dienst/full/1100,/0/default.jpg',
          label: label, dienst: dienst)
      : OriginalSeite('$dienst/pct:$ausschnitt/1100,/0/default.jpg',
          label: label);
}
