// Letters of the books.
//
// GoogleFonts fetches its fonts at runtime. Where that is switched off (tests,
// pictures) or fails, the serif font of the phone takes over. For the reader
// the decision is made once per session: pages are only measured when it is
// clear which font they are painted with.

import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../data/buecher/buch_katalog.dart';

class Leseschrift {
  const Leseschrift(this.normal, this.kursiv, this.fett);

  static const system = Leseschrift('serif', 'serif', 'serif');

  final String normal;
  final String kursiv;
  final String fett;
}

abstract final class BuchSchrift {
  static bool get _ladbar => GoogleFonts.config.allowRuntimeFetching;

  /// Title on cover and spine.
  static TextStyle einband(BuchSchriftart art, double groesse, Color farbe) {
    final basis = TextStyle(
      fontSize: groesse,
      height: 1.14,
      color: farbe,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    );
    final stil = !_ladbar
        ? basis.copyWith(fontFamily: 'serif')
        : switch (art) {
            BuchSchriftart.klassisch =>
              GoogleFonts.ebGaramond(textStyle: basis),
            BuchSchriftart.gebrochen =>
              GoogleFonts.grenzeGotisch(textStyle: basis),
            BuchSchriftart.jugendstil => GoogleFonts.marcellus(
                textStyle: basis.copyWith(fontWeight: FontWeight.w400),
              ),
            BuchSchriftart.sachlich =>
              GoogleFonts.josefinSans(textStyle: basis),
          };
    return stil.copyWith(fontFamilyFallback: const ['serif']);
  }

  /// Title page, contents and running heads; they may change their font while
  /// they are shown.
  static TextStyle druck(
    double groesse,
    Color farbe, {
    bool fett = false,
    bool kursiv = false,
    double hoehe = 1.35,
  }) {
    final basis = TextStyle(
      fontSize: groesse,
      height: hoehe,
      color: farbe,
      fontWeight: fett ? FontWeight.w600 : FontWeight.w400,
      fontStyle: kursiv ? FontStyle.italic : FontStyle.normal,
      letterSpacing: 0,
    );
    final stil = _ladbar
        ? GoogleFonts.ebGaramond(textStyle: basis)
        : basis.copyWith(fontFamily: 'serif');
    return stil.copyWith(fontFamilyFallback: const ['serif']);
  }

  static Leseschrift? _bereit;

  /// The font of the pages, after it can really be used.
  static Future<Leseschrift> lesen() async {
    if (_bereit != null) return _bereit!;
    if (!_ladbar) return Leseschrift.system;
    final schrift = Leseschrift(
      GoogleFonts.ebGaramond().fontFamily ?? 'serif',
      GoogleFonts.ebGaramond(fontStyle: FontStyle.italic).fontFamily ?? 'serif',
      GoogleFonts.ebGaramond(fontWeight: FontWeight.w600).fontFamily ?? 'serif',
    );
    for (var i = 0; i < 30; i++) {
      if (_da(schrift.normal, FontWeight.w400, FontStyle.normal) &&
          _da(schrift.kursiv, FontWeight.w400, FontStyle.italic) &&
          _da(schrift.fett, FontWeight.w600, FontStyle.normal)) {
        return _bereit = schrift;
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    return Leseschrift.system;
  }

  /// A font that is not there yet measures exactly like its replacement.
  static bool _da(String familie, FontWeight gewicht, FontStyle art) {
    double breite(String f) {
      final p = TextPainter(
        text: TextSpan(
          text: 'Hamburgefonstiv, Wüste und Quelle 1234567890',
          style: TextStyle(
            fontFamily: f,
            fontFamilyFallback: const ['serif'],
            fontSize: 64,
            fontWeight: gewicht,
            fontStyle: art,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final b = p.width;
      p.dispose();
      return b;
    }

    return (breite(familie) - breite('serif')).abs() > 1;
  }
}
