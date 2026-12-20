// Shared pieces of the hidden teachings: a place in a scanned book that opens
// directly in the reader.

import '../../services/original_werk.dart';
import '../akten/akten_modell.dart';

/// One page of a scanned book at the Internet Archive.
class Fund {
  const Fund(this.id, this.seite, this.titel,
      {this.herkunft = 'Internet Archive, gemeinfrei', this.nurLink = false});

  final String id;

  /// Page of the scan, counted from 0.
  final int seite;

  /// Book and edition in plain words.
  final String titel;
  final String herkunft;

  /// The edition may still be protected here: quoted and linked, not shown.
  /// The link opens the archive page, where it can be read or borrowed.
  final bool nurLink;

  String get url => 'https://archive.org/details/$id';

  OriginalWerk werk(
          {String satz = '', Map<int, String> erklaerungen = const {}}) =>
      OriginalWerk(
        titel: titel,
        herkunft: herkunft,
        url: url,
        manifest: 'https://iiif.archive.org/iiif/3/$id/manifest.json',
        start: seite,
        satz: satz,
        erklaerungen: erklaerungen,
      );
}

/// One line of an old text with an explanation in plain German.
class LehrZeile {
  const LehrZeile(this.seite, this.original, this.einfach);

  /// Page of the scan, counted from 0.
  final int seite;
  final String original;
  final String einfach;
}

/// An old teaching, read line by line.
class Geheimschrift {
  const Geheimschrift({
    required this.id,
    required this.titel,
    required this.wer,
    required this.kurz,
    required this.hintergrund,
    required this.zeilen,
    required this.fund,
    required this.bild,
    required this.quellen,
  });

  final String id;
  final String titel;

  /// Author and time, for example "Meister Eckhart, um 1300".
  final String wer;
  final String kurz;
  final String hintergrund;
  final List<LehrZeile> zeilen;
  final Fund fund;
  final AktenBild bild;
  final List<AktenQuelle> quellen;

  /// Explanations for the reader, collected by page.
  Map<int, String> get erklaerungen {
    final out = <int, String>{};
    for (final z in zeilen) {
      final text = '„${z.original}“\n${z.einfach}';
      out[z.seite] =
          out.containsKey(z.seite) ? '${out[z.seite]}\n\n$text' : text;
    }
    return out;
  }
}
