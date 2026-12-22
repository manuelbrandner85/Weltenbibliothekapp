// Puzzles for the unsolved writings: real numbers and texts to work on.

import 'dart:math';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/vorhang_wissen/schriften.dart';
import '../../../services/vorhang/geheimschrift.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_remote_picture.dart';
import 'original_regal.dart';

/// The puzzle of a writing, null when it has none.
Widget? schriftRaetsel(String id) => switch (id) {
      'kryptos' => const KryptosRaetsel(),
      'beale' => const BealeRaetsel(),
      'linear_a' => const ZahlenRaetsel(),
      'phaistos' => const PhaistosRaetsel(),
      'voynich' || 'rohonc' || 'rongorongo' => const Strichliste(),
      _ => null,
    };

const _mono = TextStyle(
    color: Colors.white,
    fontSize: 17,
    height: 1.5,
    letterSpacing: 1.5,
    fontFamily: 'monospace');

final _hell = OutlinedButton.styleFrom(
  foregroundColor: Colors.white,
  minimumSize: const Size(48, 48),
  side: const BorderSide(color: Colors.white24),
);

class RaetselKarte extends StatelessWidget {
  const RaetselKarte({super.key, required this.titel, required this.children});
  final String titel;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => WBPanel(
        world: WBWorld.vorhang,
        child: SizedBox(
          width: double.infinity,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(titel,
                style: const TextStyle(
                    color: wissenGold,
                    fontSize: 18,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            ...children,
          ]),
        ),
      );
}

/// Bars of the letters in a text, most frequent first.
class HaeufigkeitsBalken extends StatelessWidget {
  const HaeufigkeitsBalken(this.text, {super.key, this.zeilen = 8});
  final String text;
  final int zeilen;

  @override
  Widget build(BuildContext context) {
    final counts = haeufigkeit(text);
    if (counts.isEmpty) {
      return const Text('Noch keine Buchstaben.', style: wissenSub);
    }
    final total = counts.fold(0, (sum, e) => sum + e.$2);
    final top = counts.first.$2;
    return Column(children: [
      for (final (letter, n) in counts.take(zeilen))
        Semantics(
          label: '$letter kommt $n Mal vor',
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(children: [
              SizedBox(
                  width: 28,
                  child: Text(letter,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600))),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: n / top,
                    child: Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: wissenGold,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text('$n · ${(n * 100 / total).round()} %', style: wissenSub),
            ]),
          ),
        ),
    ]);
  }
}

class KryptosRaetsel extends StatefulWidget {
  const KryptosRaetsel({super.key});

  @override
  State<KryptosRaetsel> createState() => _KryptosRaetselState();
}

class _KryptosRaetselState extends State<KryptosRaetsel> {
  final _wort = TextEditingController();
  int _tipps = 0;

  static const _tippTexte = [
    'Das Alphabet beginnt mit KRYPTOS. Das haben wir für dich schon '
        'eingestellt. Es fehlt nur das Schlüsselwort.',
    'Das Wort hat zehn Buchstaben. Es bezeichnet ein Pergament, das '
        'abgeschabt und neu beschrieben wurde. Das Alte schimmert noch durch.',
    'Es beginnt mit PALIMP.',
  ];

  @override
  void dispose() {
    _wort.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final klar = vigenere(kryptos1, _wort.text,
        zurueck: true, reihe: schluesselAlphabet(kryptosAlphabet));
    final geloest = nurBuchstaben(_wort.text) == kryptosSchluessel;
    return Column(children: [
      RaetselKarte(titel: 'Teil 1 selbst entschlüsseln', children: [
        const Text(
            'Oben auf der Skulptur stehen diese 63 Buchstaben. Gib ein '
            'Schlüsselwort ein und sieh, wie sich der Text verändert.',
            style: wissenText),
        const SizedBox(height: 12),
        TextField(
          controller: _wort,
          textCapitalization: TextCapitalization.characters,
          style: const TextStyle(color: Colors.white, fontSize: 18),
          decoration: const InputDecoration(
            labelText: 'Schlüsselwort',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        Semantics(label: 'Ergebnis', child: Text(klar, style: _mono)),
        if (geloest) ...[
          const SizedBox(height: 12),
          const Text(
              'Gelöst! „Between subtle shading and the absence of light lies '
              'the nuance of iqlusion.“ Auf Deutsch etwa: Zwischen zarter '
              'Schattierung und fehlendem Licht liegt die Nuance der '
              'Täuschung. „Iqlusion“ steht wirklich so da, mit Schreibfehler.',
              style: wissenText),
        ] else ...[
          for (var i = 0; i < _tipps; i++)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text('Tipp ${i + 1}: ${_tippTexte[i]}', style: wissenSub),
            ),
          if (_tipps < _tippTexte.length) ...[
            const SizedBox(height: 10),
            OutlinedButton(
              style: _hell,
              onPressed: () => setState(() => _tipps++),
              child: const Text('Tipp zeigen'),
            ),
          ],
        ],
      ]),
      const SizedBox(height: 12),
      RaetselKarte(titel: 'Teil 4: noch offen', children: [
        const Text(
            'Diese 97 Zeichen hat öffentlich noch niemand gelöst. Markiert '
            'sind die Stellen, deren Klartext der Künstler verraten hat.',
            style: wissenText),
        const SizedBox(height: 10),
        Text.rich(
          TextSpan(style: _mono, children: [
            for (var i = 0; i < kryptos4.length; i++)
              TextSpan(
                text: kryptos4[i],
                style: kryptos4Hinweise
                        .any((h) => i + 1 >= h.$1 && i + 1 < h.$1 + h.$2.length)
                    ? const TextStyle(
                        color: wissenGold, fontWeight: FontWeight.w700)
                    : null,
              ),
          ]),
        ),
        const SizedBox(height: 10),
        for (final (ab, wort) in kryptos4Hinweise)
          Text(
              'Zeichen $ab bis ${ab + wort.length - 1}: '
              '${kryptos4.substring(ab - 1, ab - 1 + wort.length)} heißt $wort',
              style: wissenSub),
        const SizedBox(height: 14),
        const Text('So oft kommen die Buchstaben vor:', style: wissenText),
        const SizedBox(height: 6),
        const HaeufigkeitsBalken(kryptos4),
        const SizedBox(height: 8),
        const Text(
            'In einem gewöhnlichen Text ragt ein Buchstabe weit heraus, im '
            'Deutschen und Englischen das E. Hier ist fast alles gleich hoch. '
            'Einfaches Austauschen der Buchstaben scheidet damit aus.',
            style: wissenSub),
      ]),
    ]);
  }
}

class BealeRaetsel extends StatefulWidget {
  const BealeRaetsel({super.key});

  @override
  State<BealeRaetsel> createState() => _BealeRaetselState();
}

class _BealeRaetselState extends State<BealeRaetsel> {
  static final _worte = bealeText.split(' ');
  final _offen = <int>{
    for (var i = 0; i < bealeZahlen.length; i++)
      if (bealeZahlen[i] > _worte.length) i,
  };
  int _jetzt = 0;
  int? _falsch;

  void _tippen(int wort) {
    if (wort == bealeZahlen[_jetzt]) {
      setState(() {
        _falsch = null;
        _offen.add(_jetzt);
        for (var i = 0; i < bealeZahlen.length; i++) {
          if (!_offen.contains(i)) {
            _jetzt = i;
            return;
          }
        }
      });
    } else {
      setState(() => _falsch = wort);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fertig = _offen.length == bealeZahlen.length;
    return RaetselKarte(titel: 'Das zweite Papier lösen', children: [
      const Text(
          'Jede Zahl ist ein Wort der Unabhängigkeitserklärung. Sein erster '
          'Buchstabe zählt. Suche das Wort und tippe es an. Sehr hohe Zahlen '
          'sind schon gelöst.',
          style: wissenText),
      const SizedBox(height: 12),
      Wrap(spacing: 4, runSpacing: 4, children: [
        for (var i = 0; i < bealeZahlen.length; i++)
          Container(
            constraints: const BoxConstraints(minWidth: 40),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                  color: i == _jetzt && !fertig ? wissenGold : Colors.white12),
            ),
            child: Column(children: [
              Text(_offen.contains(i) ? bealeLoesung[i] : '·',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
              Text('${bealeZahlen[i]}',
                  style: const TextStyle(color: Colors.white60, fontSize: 12)),
            ]),
          ),
      ]),
      const SizedBox(height: 14),
      if (fertig)
        const Text(
            'Geschafft: „I have deposited in the county of Bed…“. Auf Deutsch: '
            'Ich habe im Bezirk Bedford vergraben. So geht das ganze Papier '
            'weiter. Für Blatt 1 und 3 passt die Erklärung nicht, dort fehlt '
            'bis heute der richtige Text.',
            style: wissenText)
      else ...[
        Text('Gesucht ist Wort ${bealeZahlen[_jetzt]}.',
            style: const TextStyle(
                color: wissenGold, fontSize: 17, fontWeight: FontWeight.w600)),
        if (_falsch != null)
          Text(
              '„${_worte[_falsch! - 1]}“ ist Wort $_falsch. '
              '${_falsch! < bealeZahlen[_jetzt] ? 'Weiter hinten.' : 'Weiter vorn.'}',
              style: wissenSub),
        const SizedBox(height: 8),
        Wrap(children: [
          for (var i = 0; i < _worte.length; i++)
            Semantics(
              button: true,
              child: InkWell(
                onTap: () => _tippen(i + 1),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  child: Text.rich(TextSpan(children: [
                    TextSpan(
                        text: _worte[i],
                        style:
                            const TextStyle(color: Colors.white, fontSize: 16)),
                    if ((i + 1) % 10 == 0)
                      TextSpan(
                          text: ' (${i + 1})',
                          style:
                              const TextStyle(color: wissenGold, fontSize: 13)),
                  ])),
                ),
              ),
            ),
        ]),
      ],
    ]);
  }
}

/// Minoan numbers: strokes for ones, dashes for tens, circles for hundreds,
/// circles with rays for thousands.
class ZahlenRaetsel extends StatefulWidget {
  const ZahlenRaetsel({super.key, this.zufall});
  final Random? zufall;

  @override
  State<ZahlenRaetsel> createState() => _ZahlenRaetselState();
}

class _ZahlenRaetselState extends State<ZahlenRaetsel> {
  late final _zufall = widget.zufall ?? Random();
  final _eingabe = TextEditingController();
  int _stufe = 0;
  late int _zahl = _neu();
  String _antwort = '';

  int _neu() => switch (_stufe) {
        0 => 11 + _zufall.nextInt(88),
        1 => 101 + _zufall.nextInt(898),
        _ => 1001 + _zufall.nextInt(3998),
      };

  @override
  void dispose() {
    _eingabe.dispose();
    super.dispose();
  }

  void _pruefen() {
    final n = int.tryParse(_eingabe.text.trim());
    setState(() {
      if (n == null) {
        _antwort = 'Bitte gib eine Zahl ein.';
      } else if (n == _zahl) {
        _stufe++;
        _antwort = 'Richtig, das war $_zahl. Hier kommt die nächste.';
        _zahl = _neu();
        _eingabe.clear();
      } else {
        _antwort = n < _zahl ? 'Es ist mehr.' : 'Es ist weniger.';
      }
    });
  }

  @override
  Widget build(BuildContext context) =>
      RaetselKarte(titel: 'Minoische Zahlen lesen', children: [
        const Text(
            'Das kannst du schon: ein senkrechter Strich ist 1, ein '
            'waagerechter 10, ein Kreis 100, ein Kreis mit Strahlen 1.000. '
            'Alles wird zusammengezählt.',
            style: wissenText),
        const SizedBox(height: 12),
        Semantics(
          image: true,
          label: 'Minoische Zahl aus ${_zahl ~/ 1000} Strahlenkreisen, '
              '${_zahl ~/ 100 % 10} Kreisen, ${_zahl ~/ 10 % 10} waagerechten '
              'und ${_zahl % 10} senkrechten Strichen',
          // Signs pressed into a photographed tablet of fired clay.
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 120,
              width: double.infinity,
              child: Stack(fit: StackFit.expand, children: [
                LayoutBuilder(
                  builder: (_, box) => WBRemotePicture(
                    'pages:vorhang/ton_tafel.webp',
                    width: box.maxWidth,
                    height: box.maxHeight,
                    fit: BoxFit.cover,
                    fallback: const ColoredBox(color: Color(0xFFB98B5E)),
                  ),
                ),
                CustomPaint(painter: _ZahlenMaler(_zahl)),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: TextField(
              controller: _eingabe,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white, fontSize: 18),
              decoration: const InputDecoration(
                  labelText: 'Deine Zahl', border: OutlineInputBorder()),
              onSubmitted: (_) => _pruefen(),
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: _pruefen,
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 52),
              backgroundColor: wissenGold,
              foregroundColor: const Color(0xFF15161A),
            ),
            child: const Text('Prüfen'),
          ),
        ]),
        if (_antwort.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(_antwort, style: wissenText),
        ],
      ]);
}

class _ZahlenMaler extends CustomPainter {
  const _ZahlenMaler(this.zahl);
  final int zahl;

  @override
  void paint(Canvas canvas, Size size) {
    // A groove in clay: its lower edge catches the light from the upper
    // left, so a light line lies just below the dark one.
    final licht = Paint()
      ..color = const Color(0x8CFFE6C4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    final p = Paint()
      ..color = const Color(0xFF3B2413)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    final stellen = [
      zahl ~/ 1000,
      zahl ~/ 100 % 10,
      zahl ~/ 10 % 10,
      zahl % 10,
    ];
    final used = [
      for (var i = 0; i < 4; i++)
        if (stellen[i] > 0) i
    ];
    final breite = min(size.width / used.length, 90.0);
    for (final (stift, versatz) in [(licht, 1.4), (p, 0.0)]) {
      var x = (size.width - breite * used.length) / 2;
      for (final art in used) {
        _gruppe(
            canvas,
            stift,
            Rect.fromLTWH(x + versatz, versatz, breite, size.height),
            art,
            stellen[art]);
        x += breite;
      }
    }
  }

  void _gruppe(Canvas canvas, Paint p, Rect box, int art, int n) {
    // Up to three per row, as the tablets bundle them.
    final rows = (n / 3).ceil();
    for (var i = 0; i < n; i++) {
      final row = i ~/ 3;
      final inRow = min(3, n - row * 3);
      final c = Offset(
        box.center.dx + (i % 3 - (inRow - 1) / 2) * (box.width / 3.6),
        box.center.dy + (row - (rows - 1) / 2) * 32,
      );
      switch (art) {
        case 3:
          canvas.drawLine(c.translate(0, -11), c.translate(0, 11), p);
        case 2:
          canvas.drawLine(c.translate(-8, 0), c.translate(8, 0), p);
        case 1:
          canvas.drawCircle(c, 8, p);
        default:
          canvas.drawCircle(c, 6, p);
          for (var a = 0; a < 4; a++) {
            final d = Offset.fromDirection(a * pi / 2);
            canvas.drawLine(c + d * 7, c + d * 12, p);
          }
      }
    }
  }

  @override
  bool shouldRepaint(_ZahlenMaler old) => old.zahl != zahl;
}

class PhaistosRaetsel extends StatefulWidget {
  const PhaistosRaetsel({super.key});

  @override
  State<PhaistosRaetsel> createState() => _PhaistosRaetselState();
}

class _PhaistosRaetselState extends State<PhaistosRaetsel> {
  int? _antwort;

  @override
  Widget build(BuildContext context) => Column(children: [
        RaetselKarte(titel: 'Der Kopf mit dem Federschmuck', children: [
          const Text(
              'Ein Kopf mit gezacktem Haar oder Federn kommt am häufigsten '
              'vor. Öffne die Umzeichnung und zähle ihn auf Seite A. Die '
              'Strichliste darunter hilft dir.',
              style: wissenText),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final n in const [6, 10, 14, 22])
              OutlinedButton(
                style: _hell,
                onPressed: () => setState(() => _antwort = n),
                child: Text('$n Mal'),
              ),
          ]),
          if (_antwort != null) ...[
            const SizedBox(height: 12),
            Text(
                _antwort == 14
                    ? 'Richtig! 14 Mal auf Seite A und 5 Mal auf Seite B. '
                        'Auffällig: Auf diesen Kopf folgt 13 Mal der runde '
                        'Schild. So finden Forscher Muster, auch ohne ein Wort '
                        'zu verstehen.'
                    : 'Noch nicht. Gehe die Spirale langsam von außen nach '
                        'innen entlang.',
                style: wissenText),
          ],
        ]),
        const SizedBox(height: 12),
        const Strichliste(),
      ]);
}

/// Tally for signs of an unknown writing.
class Strichliste extends StatefulWidget {
  const Strichliste({super.key});

  @override
  State<Strichliste> createState() => _StrichlisteState();
}

class _StrichlisteState extends State<Strichliste> {
  final _zahl = List.filled(6, 0);
  static const _marken = [
    ('Zeichen A', Color(0xFFEBBE3A)),
    ('Zeichen B', Color(0xFF7FB7E6)),
    ('Zeichen C', Color(0xFFE08A7B)),
    ('Zeichen D', Color(0xFF8FCB9B)),
    ('Zeichen E', Color(0xFFC6A6E8)),
    ('Zeichen F', Color(0xFFD9D4C7)),
  ];

  @override
  Widget build(BuildContext context) {
    final summe = _zahl.reduce((a, b) => a + b);
    final hoch = _zahl.reduce(max);
    return RaetselKarte(titel: 'Strichliste: Zeichen zählen', children: [
      const Text(
          'So beginnt jede Entzifferung: Suche dir bis zu sechs Zeichen aus '
          'und zähle sie auf einer Seite. Tippe für jeden Fund einmal.',
          style: wissenText),
      const SizedBox(height: 10),
      for (var i = 0; i < _marken.length; i++)
        Semantics(
          button: true,
          label: '${_marken[i].$1}, ${_zahl[i]} Mal gezählt',
          excludeSemantics: true,
          onTap: () => setState(() => _zahl[i]++),
          child: InkWell(
            onTap: () => setState(() => _zahl[i]++),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(children: [
                SizedBox(
                  width: 110,
                  child: Text(_marken[i].$1,
                      style: TextStyle(
                          color: _marken[i].$2,
                          fontSize: 16,
                          fontWeight: FontWeight.w600)),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: hoch == 0 ? 0 : _zahl[i] / hoch,
                      child: Container(
                          height: 12,
                          decoration: BoxDecoration(
                              color: _marken[i].$2,
                              borderRadius: BorderRadius.circular(3))),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                    summe == 0
                        ? '0'
                        : '${_zahl[i]} · ${(_zahl[i] * 100 / summe).round()} %',
                    style: wissenSub),
              ]),
            ),
          ),
        ),
      if (summe > 0) ...[
        const SizedBox(height: 8),
        Text(
            summe < 30
                ? '$summe Zeichen gezählt. Ab etwa 30 zeigt sich ein Muster.'
                : '$summe Zeichen gezählt. Sind die Balken sehr verschieden '
                    'lang? Das ist typisch für echte Schrift: Manche Laute '
                    'braucht man ständig, andere selten.',
            style: wissenSub),
        const SizedBox(height: 8),
        OutlinedButton(
          style: _hell,
          onPressed: () => setState(() => _zahl.fillRange(0, 6, 0)),
          child: const Text('Von vorn'),
        ),
      ],
    ]);
  }
}
