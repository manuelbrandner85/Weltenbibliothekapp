// Drawn parts of the workshop for secret writing: pigpen signs, the square of
// Polybius and the way through the rotors.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/vorhang/geheimschrift.dart';
import '../../../widgets/wb/wb_craft.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'original_regal.dart';

/// Square of Polybius with its row and column numbers.
class PolybiosTafel extends StatelessWidget {
  const PolybiosTafel({super.key});

  @override
  Widget build(BuildContext context) {
    Widget feld(String t, {bool rand = false}) => SizedBox(
          width: 40,
          height: 36,
          child: Center(
            child: Text(t,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                    color: rand ? wissenGold : Colors.white,
                    fontSize: 17,
                    fontWeight: rand ? FontWeight.w700 : FontWeight.w500)),
          ),
        );
    return Semantics(
      image: true,
      label: 'Quadrat mit fünf Zeilen und fünf Spalten, A bis Z ohne J',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            feld(''),
            for (var s = 1; s <= 5; s++) feld('$s', rand: true),
          ]),
          for (var z = 0; z < 5; z++)
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              feld('${z + 1}', rand: true),
              for (var s = 0; s < 5; s++) feld(polybiosQuadrat[z * 5 + s]),
            ]),
        ]),
      ),
    );
  }
}

/// All 26 pigpen signs with their letters.
class FreimaurerTafel extends StatelessWidget {
  const FreimaurerTafel({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        // Chalk signs on a photographed slate.
        child: WBBoard.slate(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Wrap(spacing: 12, runSpacing: 10, children: [
              for (final c in alphabet.split(''))
                Column(mainAxisSize: MainAxisSize.min, children: [
                  CustomPaint(
                      size: const Size.square(26),
                      painter: FreimaurerMaler(c, const Color(0xFFF2EEE4))),
                  Text(c, style: wissenSub),
                ]),
            ]),
          ),
        ),
      );
}

/// Types letters by tapping their signs.
class FreimaurerTastatur extends StatelessWidget {
  const FreimaurerTastatur(this.text, this.onNeu, {super.key});
  final TextEditingController text;
  final VoidCallback onNeu;

  void _setze(String neu) {
    text.text = neu;
    onNeu();
  }

  @override
  Widget build(BuildContext context) {
    final t = text.text;
    final stil = TextButton.styleFrom(
        foregroundColor: Colors.white, minimumSize: const Size(48, 48));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Tippe die Zeichen an, die du bekommen hast.',
          style: wissenText),
      const SizedBox(height: 10),
      Wrap(spacing: 4, runSpacing: 4, children: [
        for (final c in alphabet.split(''))
          Semantics(
            button: true,
            label: 'Zeichen für $c',
            child: InkWell(
              onTap: () => _setze(t + c),
              // Chalk on a small photographed slate.
              child: SizedBox(
                width: 48,
                height: 48,
                child: WBBoard.slate(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: CustomPaint(
                        painter: FreimaurerMaler(c, const Color(0xFFF2EEE4)),
                        child: const SizedBox.expand()),
                  ),
                ),
              ),
            ),
          ),
      ]),
      const SizedBox(height: 12),
      Text(t.isEmpty ? 'Noch leer' : inGrossbuchstaben(t),
          style: const TextStyle(
              color: wissenGold,
              fontSize: 20,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, children: [
        TextButton(
            style: stil,
            onPressed: () => _setze('$t '),
            child: const Text('Leerzeichen')),
        TextButton(
            style: stil,
            onPressed:
                t.isEmpty ? null : () => _setze(t.substring(0, t.length - 1)),
            child: const Text('Zurück')),
        TextButton(
            style: stil,
            onPressed: t.isEmpty ? null : () => _setze(''),
            child: const Text('Leeren')),
      ]),
    ]);
  }
}

/// A message in pigpen signs on paper, also used as the picture to share.
class FreimaurerText extends StatelessWidget {
  const FreimaurerText(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final worte = [
      for (final w in inGrossbuchstaben(text).split(RegExp(r'\s+')))
        nurBuchstaben(w),
    ].where((w) => w.isNotEmpty);
    return Semantics(
      image: true,
      label: 'Nachricht in Freimaurer-Zeichen',
      // Ink on a photographed sheet of paper.
      child: WBBoard.paper(
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 80),
          padding: const EdgeInsets.all(18),
          child: Wrap(spacing: 24, runSpacing: 16, children: [
            for (final w in worte)
              Wrap(spacing: 8, runSpacing: 10, children: [
                for (final c in w.split(''))
                  CustomPaint(
                      size: const Size.square(22),
                      painter: FreimaurerMaler(c, wbInk)),
              ]),
          ]),
        ),
      ),
    );
  }
}

class FreimaurerMaler extends CustomPainter {
  const FreimaurerMaler(this.buchstabe, this.farbe);
  final String buchstabe;
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final z = freimaurerZeichen(buchstabe);
    if (z == null) return;
    final w = size.width;
    // Light colour is chalk on slate: a soft dusty edge under a stroke that
    // is not quite solid. Dark colour is ink on paper and stays crisp.
    final kreide = farbe.computeLuminance() > 0.6;
    if (kreide) {
      final staub = Paint()
        ..color = farbe.withValues(alpha: 0.28)
        ..strokeWidth = w / 6
        ..strokeCap = StrokeCap.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w / 28);
      _zeichne(canvas, size, z, staub);
    }
    final p = Paint()
      ..color = kreide ? farbe.withValues(alpha: 0.88) : farbe
      ..strokeWidth = w / 10
      ..strokeCap = StrokeCap.round;
    _zeichne(canvas, size, z, p);
  }

  void _zeichne(Canvas canvas, Size size, FreimaurerZeichen z, Paint p) {
    final w = size.width;
    final h = size.height;
    var punkt = Offset(w / 2, h / 2);
    if (z.kreuz) {
      // Wedges of the cross: top, left, right, bottom.
      final (a, spitze, b) = switch (z.feld) {
        0 => (Offset(0, h * .15), Offset(w / 2, h * .85), Offset(w, h * .15)),
        1 => (Offset(w * .15, 0), Offset(w * .85, h / 2), Offset(w * .15, h)),
        2 => (Offset(w * .85, 0), Offset(w * .15, h / 2), Offset(w * .85, h)),
        _ => (Offset(0, h * .85), Offset(w / 2, h * .15), Offset(w, h * .85)),
      };
      canvas
        ..drawLine(a, spitze, p)
        ..drawLine(spitze, b, p);
      punkt = Offset.lerp(Offset.lerp(a, b, .5), spitze, .35)!;
    } else {
      final zeile = z.feld ~/ 3;
      final spalte = z.feld % 3;
      if (zeile > 0) canvas.drawLine(Offset.zero, Offset(w, 0), p);
      if (zeile < 2) canvas.drawLine(Offset(0, h), Offset(w, h), p);
      if (spalte > 0) canvas.drawLine(Offset.zero, Offset(0, h), p);
      if (spalte < 2) canvas.drawLine(Offset(w, 0), Offset(w, h), p);
    }
    if (z.punkt) canvas.drawCircle(punkt, w / 9, p);
  }

  @override
  bool shouldRepaint(FreimaurerMaler old) =>
      old.buchstabe != buchstabe || old.farbe != farbe;
}

/// The way of the last letter through the rotors.
class EnigmaWeg extends StatelessWidget {
  const EnigmaWeg(this.stellung, this.text, {super.key});
  final String stellung;
  final String text;

  static const _stationen = [
    'Taste',
    'Walze III',
    'Walze II',
    'Walze I',
    'Umkehrwalze',
    'Walze I',
    'Walze II',
    'Lampe',
  ];

  @override
  Widget build(BuildContext context) {
    final b = nurBuchstaben(text);
    if (b.isEmpty) return const SizedBox.shrink();
    final e = Enigma(stellung)..schreibe(b.substring(0, b.length - 1));
    final weg = e.weg(b[b.length - 1]);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const WissenTitel('Der Weg deines letzten Buchstabens'),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (var i = 0; i < weg.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF1D1E23),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(weg[i],
                  style: TextStyle(
                      color: i == 0 || i == weg.length - 1
                          ? wissenGold
                          : Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700)),
              Text(_stationen[i], style: wissenSub),
            ]),
          ),
      ]),
      const SizedBox(height: 8),
      Text('Danach stehen die Walzen auf ${e.stellung}.', style: wissenSub),
    ]);
  }
}
