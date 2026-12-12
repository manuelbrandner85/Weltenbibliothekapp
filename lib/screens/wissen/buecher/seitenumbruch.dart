// Breaks a chapter into printed pages.
//
// Every block is laid out once as a whole paragraph. A page then shows a range
// of lines of these paragraphs by painting the very same TextPainter clipped
// to them. Measuring and showing cannot drift apart, and a paragraph that
// goes on over the page stays justified down to its last line.
//
// The initial works the same way: the paragraph is laid out in a narrow
// column, its first lines are shown beside the letter, and the text continues
// from the first character that did not fit, in the full width.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../services/buecher_service.dart';

/// Size of the printed area and the letters in it.
class Satzspiegel {
  const Satzspiegel({
    required this.breite,
    required this.hoehe,
    required this.groesse,
    this.familie = 'serif',
    this.kursiv,
    this.fett,
    this.ersatz = const ['serif'],
    this.farbe = const Color(0xFF2A2117),
    this.blass = const Color(0xFF6B5A43),
  });

  final double breite;
  final double hoehe;
  final double groesse;

  /// The downloaded fonts are a family of their own for every cut.
  final String familie;
  final String? kursiv;
  final String? fett;
  final List<String> ersatz;
  final Color farbe;
  final Color blass;

  /// Justified lines need about 13 letters' width, below that the gaps
  /// between the words become ugly.
  bool get blocksatz => breite / groesse >= 13;

  @override
  bool operator ==(Object other) =>
      other is Satzspiegel &&
      other.breite == breite &&
      other.hoehe == hoehe &&
      other.groesse == groesse &&
      other.familie == familie &&
      other.farbe == farbe;

  @override
  int get hashCode => Object.hash(breite, hoehe, groesse, familie, farbe);
}

/// One painted strip: lines [oben]..[unten] of [satz], at [x].
class _Streifen {
  _Streifen(this.satz, this.x, this.oben, this.unten, [this.versatz = 0]);

  final TextPainter satz;
  final double x;

  /// Range within the paragraph that is shown.
  final double oben;
  final double unten;

  /// Extra distance from the top of the row (initial letter).
  final double versatz;
}

/// What may not be torn apart: a line, or the lines beside an initial.
class _Zeile {
  _Zeile({
    required this.streifen,
    required this.hoehe,
    required this.start,
    required this.ende,
    this.davor = 0,
    this.haelt = false,
    this.nr = 0,
    this.von = 1,
  });

  final List<_Streifen> streifen;
  final double hoehe;

  /// Characters of the chapter this row shows.
  final int start;
  final int ende;

  /// Space above, dropped at the top of a page.
  final double davor;

  /// Headings stay with the text that follows.
  final bool haelt;

  /// Line [nr] of [von] lines of its paragraph.
  final int nr;
  final int von;
}

class _Platziert {
  const _Platziert(this.zeile, this.y);
  final _Zeile zeile;
  final double y;
}

class Buchseite {
  Buchseite._(this._zeilen, this.start, this.ende);

  final List<_Platziert> _zeilen;

  /// Characters of the chapter on this page.
  final int start;
  final int ende;

  /// Lowest painted edge.
  double get unterkante =>
      _zeilen.isEmpty ? 0 : _zeilen.last.y + _zeilen.last.zeile.hoehe;

  int get zeilen => _zeilen.length;

  void male(Canvas canvas, double breite) {
    for (final p in _zeilen) {
      for (final s in p.zeile.streifen) {
        final oben = p.y + s.versatz;
        canvas.save();
        // Sideways there is room for letters that lean out of their box.
        canvas.clipRect(
          Rect.fromLTRB(-12, oben, breite + 12, oben + s.unten - s.oben),
        );
        s.satz.paint(canvas, Offset(s.x, oben - s.oben));
        canvas.restore();
      }
    }
  }

  /// Boxes around the characters [von] to [bis] of the chapter, for hits.
  List<Rect> rahmen(KapitelSatz satz, int von, int bis) => [
        for (final p in _zeilen)
          if (p.zeile.ende > von && p.zeile.start < bis)
            for (final s in p.zeile.streifen)
              if (satz._start[s.satz] case final int basis)
                for (final b in s.satz.getBoxesForSelection(
                  TextSelection(
                    baseOffset:
                        math.max(0, math.max(von, p.zeile.start) - basis),
                    extentOffset:
                        math.max(0, math.min(bis, p.zeile.ende) - basis),
                  ),
                ))
                  if ((b.top + b.bottom) / 2 > s.oben &&
                      (b.top + b.bottom) / 2 < s.unten)
                    b.toRect().shift(Offset(s.x, p.y + s.versatz - s.oben)),
      ];
}

class KapitelSatz {
  KapitelSatz._(this.kapitel, this.spiegel);

  final BuchKapitel kapitel;
  final Satzspiegel spiegel;
  late final List<Buchseite> seiten;

  /// Chapter position of the first character of a paragraph's painter. With
  /// an indent the painter holds one extra character in front.
  final Map<TextPainter, int> _start = Map.identity();

  /// Page that shows the character [zeichen] of the chapter.
  int seiteMit(int zeichen) {
    for (var i = seiten.length - 1; i > 0; i--) {
      if (seiten[i].start <= zeichen) return i;
    }
    return 0;
  }

  /// Text of the characters [von] to [bis], as it stands in the book.
  String text(int von, int bis) {
    final teile = StringBuffer();
    var ab = 0;
    for (final b in kapitel.bloecke) {
      final ende = ab + b.text.length;
      if (ende > von && ab < bis) {
        if (teile.isNotEmpty) teile.write('\n');
        teile.write(
          b.text.substring(math.max(0, von - ab), math.min(bis, ende) - ab),
        );
      }
      ab = ende + 1;
      if (ab >= bis) break;
    }
    return teile.toString();
  }

  String seitentext(int seite) => text(seiten[seite].start, seiten[seite].ende);

  /// All at once, for tests and short texts.
  static KapitelSatz jetzt(BuchKapitel kapitel, Satzspiegel spiegel) {
    final setzer = _Setzer(kapitel, spiegel);
    while (setzer.weiter()) {}
    return setzer.fertig();
  }

  /// In small portions between two frames. Null if [abbruch] says so.
  static Future<KapitelSatz?> nachUndNach(
    BuchKapitel kapitel,
    Satzspiegel spiegel, {
    bool Function()? abbruch,
  }) async {
    final setzer = _Setzer(kapitel, spiegel);
    final uhr = Stopwatch()..start();
    while (setzer.weiter()) {
      if (uhr.elapsedMilliseconds < 6) continue;
      await Future<void>.delayed(const Duration(milliseconds: 1));
      if (abbruch?.call() ?? false) return null;
      uhr
        ..reset()
        ..start();
    }
    return setzer.fertig();
  }
}

class _Setzer {
  _Setzer(BuchKapitel kapitel, this.s) : satz = KapitelSatz._(kapitel, s);

  final KapitelSatz satz;
  final Satzspiegel s;
  final List<_Zeile> _zeilen = [];
  int _block = -1;
  int _zeichen = 0;

  static const _zeilenhoehe = 1.5;
  static const _einzugZeichen = 1;
  static final _initiale =
      RegExp(r'^[»«„“”"‚‘’›‹(]?\p{Lu}(?=[\p{L}’]|\s)', unicode: true);

  double get _em => s.groesse;

  /// Sets the next block, false when there is none left.
  bool weiter() {
    final bloecke = satz.kapitel.bloecke;
    if (_block < 0) {
      _block = 0;
      _titel(satz.kapitel);
      return true;
    }
    if (_block >= bloecke.length) return false;
    final b = bloecke[_block];
    final davor = _block == 0 ? null : bloecke[_block - 1];
    final erste = _block == 0 || davor!.art == 'h';
    switch (b.art) {
      case 'h':
        _absatz(
          b,
          stil: _stil(_em * 1.08, fett: true),
          ausrichtung: TextAlign.center,
          links: _em,
          rand: _em,
          davor: _em * 1.5,
          haelt: true,
        );
      case 'v':
        _absatz(
          b,
          stil: _stil(_em),
          ausrichtung: TextAlign.left,
          links: s.breite > _em * 18 ? _em * 1.6 : _em * 0.4,
          davor: _em * 0.8,
        );
      case 'q':
        _absatz(
          b,
          stil: _stil(_em * 0.94),
          links: _em * 1.2,
          rand: _em * 1.2,
          davor: _em * 0.7,
        );
      case 'n':
        _absatz(
          b,
          stil: _stil(_em * 0.82, farbe: s.blass),
          davor: davor?.art == 'n' ? _em * 0.25 : _em * 0.9,
        );
      default:
        final einzug = !erste && davor!.art == 'p';
        final gesetzt = _block == 0 && _mitInitiale(b);
        if (!gesetzt) {
          _absatz(
            b,
            stil: _stil(_em),
            einzug: einzug ? _em * 1.3 : 0,
            davor: einzug || erste ? 0 : _em * 0.8,
          );
        }
    }
    _zeichen += b.text.length + 1;
    _block++;
    return true;
  }

  TextStyle _stil(double groesse, {bool fett = false, Color? farbe}) =>
      TextStyle(
        fontFamily: fett ? s.fett ?? s.familie : s.familie,
        fontFamilyFallback: s.ersatz,
        fontSize: groesse,
        height: _zeilenhoehe,
        color: farbe ?? s.farbe,
        fontWeight: fett ? FontWeight.w600 : FontWeight.w400,
        letterSpacing: 0,
      );

  TextPainter _painter(
    InlineSpan span,
    TextStyle stil,
    TextAlign ausrichtung, {
    double einzug = 0,
  }) {
    final p = TextPainter(
      text: span,
      textAlign: ausrichtung,
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.noScaling,
      // Every line gets the same height, whatever signs are in it.
      strutStyle: StrutStyle(
        fontFamily: stil.fontFamily,
        fontFamilyFallback: stil.fontFamilyFallback,
        fontSize: stil.fontSize,
        height: stil.height,
        forceStrutHeight: true,
      ),
    );
    if (einzug > 0) {
      p.setPlaceholderDimensions([
        PlaceholderDimensions(
          size: Size(einzug, 1),
          alignment: PlaceholderAlignment.bottom,
        ),
      ]);
    }
    return p;
  }

  /// Plain and emphasised runs of [b] from character [ab] on.
  List<InlineSpan> _spans(BuchBlock b, int ab) {
    final spans = <InlineSpan>[];
    var pos = ab;
    for (var i = 0; i + 1 < b.kursiv.length; i += 2) {
      final von = math.max(b.kursiv[i], ab);
      final bis = b.kursiv[i + 1];
      if (bis <= pos) continue;
      if (von > pos) spans.add(TextSpan(text: b.text.substring(pos, von)));
      spans.add(
        TextSpan(
          text: b.text.substring(von, bis),
          style: TextStyle(
            fontFamily: s.kursiv ?? s.familie,
            fontStyle: FontStyle.italic,
          ),
        ),
      );
      pos = bis;
    }
    if (pos < b.text.length) spans.add(TextSpan(text: b.text.substring(pos)));
    return spans;
  }

  /// Tops of all lines plus the lower edge of the last one.
  static List<double> _kanten(TextPainter p) {
    final zeilen = p.computeLineMetrics();
    if (zeilen.isEmpty) return const [];
    return [
      for (final z in zeilen) z.baseline - zeilen.first.baseline,
      p.height,
    ];
  }

  /// First character of every line plus the length of the text.
  static List<int> _anfaenge(TextPainter p, List<double> kanten, int laenge) {
    final anfaenge = <int>[0];
    for (var i = 1; i < kanten.length - 1; i++) {
      final mitte = (kanten[i] + kanten[i + 1]) / 2;
      final pos = p.getPositionForOffset(Offset(0, mitte)).offset;
      anfaenge.add(math.min(laenge, math.max(anfaenge.last, pos)));
    }
    return anfaenge..add(laenge);
  }

  void _titel(BuchKapitel k) {
    if (k.titel.isEmpty) return;
    final stil = _stil(_em * (k.ebene == 1 ? 1.45 : 1.25), fett: true)
        .copyWith(height: 1.3);
    final p = _painter(
      TextSpan(text: k.titel, style: stil),
      stil,
      TextAlign.center,
    )..layout(minWidth: s.breite, maxWidth: s.breite);
    final kanten = _kanten(p);
    for (var i = 0; i + 1 < kanten.length; i++) {
      _zeilen.add(
        _Zeile(
          streifen: [_Streifen(p, 0, kanten[i], kanten[i + 1])],
          hoehe: kanten[i + 1] - kanten[i],
          start: 0,
          ende: 0,
          haelt: true,
        ),
      );
    }
    // Air between the heading and the first line, part of the next row.
    _abstand = _em * 1.4;
  }

  double _abstand = 0;

  double _nimmAbstand(double davor) {
    final a = math.max(_abstand, davor);
    _abstand = 0;
    return a;
  }

  void _absatz(
    BuchBlock b, {
    required TextStyle stil,
    TextAlign? ausrichtung,
    int ab = 0,
    double links = 0,
    double rand = 0,
    double einzug = 0,
    double davor = 0,
    bool haelt = false,
  }) {
    final breite = math.max(_em * 4, s.breite - links - rand);
    final versatz = einzug > 0 ? _einzugZeichen : 0;
    final p = _painter(
      TextSpan(
        style: stil,
        children: [
          if (einzug > 0)
            WidgetSpan(
              alignment: PlaceholderAlignment.bottom,
              child: SizedBox(width: einzug, height: 1),
            ),
          ..._spans(b, ab),
        ],
      ),
      stil,
      ausrichtung ?? (s.blocksatz ? TextAlign.justify : TextAlign.left),
      einzug: einzug,
    )..layout(minWidth: breite, maxWidth: breite);
    satz._start[p] = _zeichen + ab - versatz;
    final kanten = _kanten(p);
    final laenge = b.text.length - ab;
    final anfaenge = _anfaenge(p, kanten, laenge + versatz);
    final n = kanten.length - 1;
    for (var i = 0; i < n; i++) {
      final start = i == 0 ? 0 : math.max(0, anfaenge[i] - versatz);
      final ende = math.max(0, anfaenge[i + 1] - versatz);
      _zeilen.add(
        _Zeile(
          streifen: [_Streifen(p, links, kanten[i], kanten[i + 1])],
          hoehe: kanten[i + 1] - kanten[i],
          start: _zeichen + ab + start,
          // The end of the block belongs to its last line.
          ende: _zeichen + ab + ende + (i == n - 1 ? 1 : 0),
          davor: i == 0 ? _nimmAbstand(davor) : 0,
          haelt: haelt,
          nr: i,
          von: n,
        ),
      );
    }
  }

  /// First paragraph of a chapter with a letter over three lines. False when
  /// the text does not lend itself to it.
  bool _mitInitiale(BuchBlock b) {
    const zeilen = 3;
    final kopf = _initiale.stringMatch(b.text);
    if (kopf == null || b.text.length < 160) return false;
    final stil = _stil(_em);
    final hoehe = _em * _zeilenhoehe;

    // Capitals are about 0.65 em high; the letter reaches from the top of the
    // small letters in line one to the baseline of line three.
    final gross = (hoehe * (zeilen - 1) + _em * 0.62) / 0.65;
    final stilGross = _stil(gross).copyWith(height: 1);
    final buchstabe = _painter(
      TextSpan(text: kopf, style: stilGross),
      stilGross,
      TextAlign.left,
    )..layout();
    final schmal = s.breite - buchstabe.width - _em * 0.35;
    if (schmal < _em * 7) return false;

    final rest = kopf.length;
    final neben = _painter(
      TextSpan(style: stil, children: _spans(b, rest)),
      stil,
      s.blocksatz ? TextAlign.justify : TextAlign.left,
    )..layout(minWidth: schmal, maxWidth: schmal);
    final kanten = _kanten(neben);
    if (kanten.length < zeilen + 2) return false;
    final weiter = _anfaenge(neben, kanten, b.text.length - rest)[zeilen];
    // The line really has to start with this character.
    final y =
        neben.getOffsetForCaret(TextPosition(offset: weiter), Rect.zero).dy;
    if (weiter <= 0 || y < kanten[zeilen] - 2) return false;

    satz._start[neben] = _zeichen + rest;
    final grundlinie = neben.computeLineMetrics()[zeilen - 1].baseline;
    final grundlinieGross = buchstabe.computeLineMetrics().first.baseline;
    final ab = rest + weiter;
    _zeilen.add(
      _Zeile(
        streifen: [
          _Streifen(neben, s.breite - schmal, 0, kanten[zeilen]),
          _Streifen(
            buchstabe,
            0,
            0,
            buchstabe.height,
            grundlinie - grundlinieGross,
          ),
        ],
        hoehe: kanten[zeilen],
        start: _zeichen,
        ende: _zeichen + ab,
        davor: _nimmAbstand(0),
      ),
    );
    _absatz(b, stil: stil, ab: ab);
    return true;
  }

  KapitelSatz fertig() {
    final seiten = <Buchseite>[];
    var ab = 0;
    while (ab < _zeilen.length) {
      final auf = <_Platziert>[];
      var y = 0.0;
      var i = ab;
      while (i < _zeilen.length) {
        final z = _zeilen[i];
        final oben = i == ab ? 0.0 : y + z.davor;
        if (i > ab && oben + z.hoehe > s.hoehe + 0.5) break;
        auf.add(_Platziert(z, oben));
        y = oben + z.hoehe;
        i++;
      }
      if (i < _zeilen.length) {
        final bis = ab + _ende(ab, i);
        auf.removeRange(bis - ab, auf.length);
        i = bis;
      }
      seiten.add(
        Buchseite._(auf, auf.first.zeile.start, auf.last.zeile.ende),
      );
      ab = i;
    }
    if (seiten.isEmpty) seiten.add(Buchseite._(const [], 0, 0));
    return satz..seiten = seiten;
  }

  /// Number of rows for a page from row [ab] when row [naechste] no longer
  /// fits: no heading at the foot, no single line of a paragraph left alone.
  int _ende(int ab, int naechste) {
    var i = naechste;
    final z = _zeilen[i];
    if (z.nr > 0 && z.nr == z.von - 1 && z.von > 3) {
      i--; // the last line takes one along
    } else if (z.nr == 1 && z.von > 2) {
      i--; // the first line does not stay behind alone
    }
    while (i > ab && _zeilen[i - 1].haelt) {
      i--;
    }
    // A page that would be emptied by this is simply filled.
    return i - ab < (naechste - ab) / 2 ? naechste - ab : i - ab;
  }
}
