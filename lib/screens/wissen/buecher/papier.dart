// The sheets of a book: paper, title page, text page.

import 'dart:ui' as ui;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/buecher/buch_katalog.dart';
import '../../../services/buecher_service.dart';
import 'buch_schrift.dart';
import 'seitenumbruch.dart';

/// Paper and ink. Both inks keep at least 4.5:1 on their paper.
class Lesefarben {
  const Lesefarben(this.papier, this.tinte, this.blass, this.marke);

  static const hell = Lesefarben(
    Color(0xFFF8EFDA),
    Color(0xFF2A2117),
    Color(0xFF66553D),
    Color(0x66E8A93A),
  );
  static const sepia = Lesefarben(
    Color(0xFFE6CFA3),
    Color(0xFF33210E),
    Color(0xFF5B4220),
    Color(0x80C9822B),
  );
  static const nacht = Lesefarben(
    Color(0xFF221E19),
    Color(0xFFD3C8B2),
    Color(0xFFA99C83),
    Color(0x66C08A35),
  );

  static Lesefarben fuer(String name) => switch (name) {
        'sepia' => sepia,
        'nacht' => nacht,
        _ => hell,
      };

  final Color papier;
  final Color tinte;
  final Color blass;

  /// Behind a place that was searched for.
  final Color marke;
}

/// A sheet of an open book: fibres, the valley at the spine on the left, the
/// edges of the pages below on the right.
class Papier extends StatelessWidget {
  const Papier({
    super.key,
    required this.farben,
    this.struktur,
    required this.child,
  });

  final Lesefarben farben;
  final ui.Image? struktur;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _PapierMaler(farben, struktur),
        child: child,
      );
}

class _PapierMaler extends CustomPainter {
  const _PapierMaler(this.farben, this.struktur);

  final Lesefarben farben;
  final ui.Image? struktur;

  @override
  void paint(Canvas canvas, Size size) {
    final flaeche = Offset.zero & size;
    canvas.drawRect(flaeche, Paint()..color = farben.papier);
    final bild = struktur;
    if (bild != null) {
      // Cover fit; the picture only lends its fibres and toning.
      final b = bild.width.toDouble();
      final h = bild.height.toDouble();
      final quelle = size.width / size.height > b / h
          ? Size(b, b * size.height / size.width)
          : Size(h * size.width / size.height, h);
      canvas.drawImageRect(
        bild,
        Alignment.center.inscribe(quelle, Offset.zero & Size(b, h)),
        flaeche,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = ColorFilter.mode(farben.papier, BlendMode.modulate),
      );
    }
    const dunkel = Color(0xFF1C1206);
    // Valley towards the spine.
    canvas.drawRect(
      flaeche,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          const Offset(46, 0),
          [
            dunkel.withValues(alpha: 0.42),
            dunkel.withValues(alpha: 0.16),
            dunkel.withValues(alpha: 0.05),
            dunkel.withValues(alpha: 0),
          ],
          const [0, 0.18, 0.5, 1],
        ),
    );
    // The sheets below.
    final kante = Paint()
      ..strokeWidth = 0.7
      ..color = dunkel.withValues(alpha: 0.20);
    for (var i = 0; i < 3; i++) {
      final x = size.width - 1 - i * 1.8;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), kante);
    }
  }

  @override
  bool shouldRepaint(_PapierMaler old) =>
      old.farben != farben || old.struktur != struktur;
}

/// Margins of a page on a screen of size [schirm].
class Seitenmasse {
  Seitenmasse(Size schirm, EdgeInsets rand)
      : oben = rand.top + 46,
        unten = rand.bottom + 42 {
    const aussen = 24.0;
    const innen = 30.0;
    final frei = schirm.width - rand.horizontal - aussen - innen;
    breite = frei > 600 ? 600 : frei;
    links = rand.left + innen + (frei - breite) / 2;
    hoehe = (schirm.height - oben - unten).clamp(120.0, double.infinity);
  }

  final double oben;
  final double unten;
  late final double links;
  late final double breite;
  late final double hoehe;
}

/// A printed page: running head, text, page number.
class Textseite extends StatelessWidget {
  const Textseite({
    super.key,
    required this.satz,
    required this.seite,
    required this.masse,
    required this.farben,
    this.struktur,
    required this.kolumnentitel,
    required this.prozent,
    this.lesezeichen = false,
    this.treffer,
  });

  /// Null while the chapter is still being set.
  final KapitelSatz? satz;
  final int seite;
  final Seitenmasse masse;
  final Lesefarben farben;
  final ui.Image? struktur;
  final String kolumnentitel;
  final int prozent;
  final bool lesezeichen;

  /// Start and end of a found place in the chapter.
  final (int, int)? treffer;

  @override
  Widget build(BuildContext context) {
    final satz = this.satz;
    final stil = BuchSchrift.druck(14, farben.blass, hoehe: 1.2);
    final zeile = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2);
    return Papier(
      farben: farben,
      struktur: struktur,
      child: Stack(
        children: [
          // The first page of a chapter carries its title already.
          if (satz != null && seite > 0)
            Positioned(
              left: masse.links,
              width: masse.breite,
              top: masse.oben - 32,
              child: ExcludeSemantics(
                child: PlainText(
                  kolumnentitel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  textScaler: zeile,
                  style: stil,
                ),
              ),
            ),
          if (satz != null)
            Positioned(
              left: masse.links,
              top: masse.oben,
              width: masse.breite,
              height: masse.hoehe,
              child: Semantics(
                label: [
                  if (seite == 0) satz.kapitel.titel,
                  satz.seitentext(seite),
                ].join('\n'),
                child: CustomPaint(
                  painter: _Druck(satz, seite, treffer, farben.marke),
                ),
              ),
            ),
          if (satz != null)
            Positioned(
              left: masse.links,
              width: masse.breite,
              bottom: masse.unten - 30,
              child: Row(
                children: [
                  const SizedBox(width: 44),
                  Expanded(
                    child: PlainText(
                      '${seite + 1} von ${satz.seiten.length}',
                      semanticsLabel:
                          'Seite ${seite + 1} von ${satz.seiten.length} im '
                          'Kapitel',
                      textAlign: TextAlign.center,
                      textScaler: zeile,
                      style: stil,
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    child: PlainText(
                      '$prozent %',
                      semanticsLabel: '$prozent Prozent des Buches',
                      textAlign: TextAlign.end,
                      textScaler: zeile,
                      style: stil,
                    ),
                  ),
                ],
              ),
            ),
          if (lesezeichen)
            Positioned(
              right: 18,
              top: 0,
              child: Semantics(
                label: 'Lesezeichen auf dieser Seite',
                child: CustomPaint(
                  size: Size(16, masse.oben - 2),
                  painter: const _Band(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Druck extends CustomPainter {
  const _Druck(this.satz, this.seite, this.treffer, this.marke);

  final KapitelSatz satz;
  final int seite;
  final (int, int)? treffer;
  final Color marke;

  @override
  void paint(Canvas canvas, Size size) {
    final blatt = satz.seiten[seite];
    if (treffer case (final int von, final int bis)) {
      final farbe = Paint()..color = marke;
      for (final r in blatt.rahmen(satz, von, bis)) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(r.inflate(1.5), const Radius.circular(2)),
          farbe,
        );
      }
    }
    blatt.male(canvas, size.width);
  }

  @override
  bool shouldRepaint(_Druck old) =>
      old.satz != satz || old.seite != seite || old.treffer != treffer;
}

/// Silk ribbon that hangs over the page.
class _Band extends CustomPainter {
  const _Band();

  @override
  void paint(Canvas canvas, Size size) {
    final form = Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width / 2, size.height - 7)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(
        form.shift(const Offset(1.5, 2)),
        Paint()
          ..color = const Color(0x66000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      )
      ..drawPath(
        form,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            Offset(size.width, 0),
            const [Color(0xFF6E1A1C), Color(0xFFA02F30), Color(0xFF761D1F)],
            const [0, 0.45, 1],
          ),
      );
  }

  @override
  bool shouldRepaint(_Band old) => false;
}

/// First page of the book, set like the title page of a printed one.
class Titelblatt extends StatelessWidget {
  const Titelblatt({
    super.key,
    required this.buch,
    required this.inhalt,
    required this.masse,
    required this.farben,
    this.struktur,
    required this.onInhalt,
    required this.onStart,
  });

  final Buch buch;
  final BuchInhalt inhalt;
  final Seitenmasse masse;
  final Lesefarben farben;
  final ui.Image? struktur;
  final VoidCallback onInhalt;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final b = masse.breite;
    final tinte = farben.tinte;
    Widget zeile(String t, double g,
            {bool kursiv = false, bool fett = false}) =>
        PlainText(
          t,
          textAlign: TextAlign.center,
          style: BuchSchrift.druck(g, tinte, kursiv: kursiv, fett: fett),
        );
    final knopf = TextButton.styleFrom(
      foregroundColor: tinte,
      minimumSize: const Size(48, 48),
    );
    final quelle = inhalt.quelle.isEmpty ? buch.quelle : inhalt.quelle;
    return Papier(
      farben: farben,
      struktur: struktur,
      child: Padding(
        padding: EdgeInsets.fromLTRB(masse.links, masse.oben, 0, masse.unten),
        child: Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: b,
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    zeile(buch.autor, 20),
                    const SizedBox(height: 26),
                    Semantics(
                      header: true,
                      child: zeile(
                        buch.titelOhneBand,
                        buch.titelOhneBand.length > 34 ? 27 : 33,
                        fett: true,
                      ),
                    ),
                    if (inhalt.untertitel.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      zeile(inhalt.untertitel, 18, kursiv: true),
                    ],
                    if (buch.band != null) ...[
                      const SizedBox(height: 12),
                      zeile(buch.band!, 20),
                    ],
                    const SizedBox(height: 24),
                    CustomPaint(
                      size: Size(b, 12),
                      painter: _Zierlinie(farben.blass),
                    ),
                    const SizedBox(height: 24),
                    if (buch.uebersetzer != null)
                      zeile(buch.uebersetzer!, 17, kursiv: true),
                    zeile(buch.jahr, 18),
                    const SizedBox(height: 26),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: onInhalt,
                          style: knopf,
                          child: zeile('Inhaltsverzeichnis', 18),
                        ),
                        TextButton(
                          onPressed: onStart,
                          style: knopf,
                          child: zeile('Zum Anfang', 18),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    PlainText(
                      'Vollständiger Text, gemeinfrei\n$quelle',
                      textAlign: TextAlign.center,
                      style: BuchSchrift.druck(14, farben.blass),
                    ),
                    const SizedBox(height: 18),
                    PlainText(
                      'Zum Blättern wischen oder am Rand tippen.\n'
                      'In die Mitte tippen für Suche, Lesezeichen und Schrift.',
                      textAlign: TextAlign.center,
                      style: BuchSchrift.druck(14, farben.blass),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Swelling rule with a small lozenge, as printers used it.
class _Zierlinie extends CustomPainter {
  const _Zierlinie(this.farbe);

  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final m = size.center(Offset.zero);
    final b = size.width * 0.22;
    final stift = Paint()..color = farbe;
    for (final r in const [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(m.dx + r * 9, m.dy - 0.9)
          ..lineTo(m.dx + r * b, m.dy)
          ..lineTo(m.dx + r * 9, m.dy + 0.9)
          ..close(),
        stift,
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(m.dx, m.dy - 4)
        ..lineTo(m.dx + 4, m.dy)
        ..lineTo(m.dx, m.dy + 4)
        ..lineTo(m.dx - 4, m.dy)
        ..close(),
      stift,
    );
  }

  @override
  bool shouldRepaint(_Zierlinie old) => old.farbe != farbe;
}
