// Compound interest and buying power. Both only calculate, they recommend
// nothing.

import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../widgets/welten/wissen_bausteine.dart';

const _gold = Color(0xFFEBBE3A);
const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const _sub = TextStyle(color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4);

/// 1234567.5 becomes "1.234.567,50".
String geldText(double v) {
  if (!v.isFinite || v >= 1e15) return 'mehr als eine Billiarde';
  final t = v.toStringAsFixed(v >= 100000 ? 0 : 2).split('.');
  final ganz = StringBuffer();
  for (var i = 0; i < t[0].length; i++) {
    if (i > 0 && (t[0].length - i) % 3 == 0) ganz.write('.');
    ganz.write(t[0][i]);
  }
  return t.length > 1 ? '$ganz,${t[1]}' : '$ganz';
}

double mitZinseszins(double betrag, double prozent, int jahre) =>
    betrag * math.pow(1 + prozent / 100, jahre);

double ohneZinseszins(double betrag, double prozent, int jahre) =>
    betrag * (1 + prozent / 100 * jahre);

class ReglerZeile extends StatelessWidget {
  const ReglerZeile({
    super.key,
    required this.name,
    required this.wert,
    required this.min,
    required this.max,
    required this.stufen,
    required this.anzeige,
    required this.onWert,
  });

  final String name;
  final double wert;
  final double min;
  final double max;
  final int stufen;
  final String anzeige;
  final ValueChanged<double> onWert;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$name: $anzeige', style: _text),
          Slider(
            value: wert.clamp(min, max),
            min: min,
            max: max,
            divisions: stufen,
            activeColor: _gold,
            label: anzeige,
            semanticFormatterCallback: (_) => '$name $anzeige',
            onChanged: onWert,
          ),
        ],
      );
}

class ZinsRechner extends StatefulWidget {
  const ZinsRechner({super.key});

  @override
  State<ZinsRechner> createState() => _ZinsRechnerState();
}

class _ZinsRechnerState extends State<ZinsRechner> {
  double _betrag = 1000;
  double _zins = 3;
  double _jahre = 30;
  bool _schulden = false;

  @override
  Widget build(BuildContext context) {
    final n = _jahre.round();
    final mit = mitZinseszins(_betrag, _zins, n);
    final ohne = ohneZinseszins(_betrag, _zins, n);
    final doppelt = math.log(2) / math.log(1 + _zins / 100);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const WissenTitel('Selbst ausrechnen'),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Als Schulden betrachten', style: _text),
          value: _schulden,
          onChanged: (v) => setState(() => _schulden = v),
        ),
        ReglerZeile(
          name: _schulden ? 'Schulden am Anfang' : 'Betrag am Anfang',
          wert: _betrag,
          min: 100,
          max: 20000,
          stufen: 199,
          anzeige: '${geldText(_betrag.roundToDouble())} Euro',
          onWert: (v) => setState(() => _betrag = v),
        ),
        ReglerZeile(
          name: 'Zins im Jahr',
          wert: _zins,
          min: 0.5,
          max: 15,
          stufen: 29,
          anzeige: '${_zins.toStringAsFixed(1).replaceAll('.', ',')} Prozent',
          onWert: (v) => setState(() => _zins = v),
        ),
        ReglerZeile(
          name: 'Dauer',
          wert: _jahre,
          min: 1,
          max: 100,
          stufen: 99,
          anzeige: n == 1 ? '1 Jahr' : '$n Jahre',
          onWert: (v) => setState(() => _jahre = v),
        ),
        const SizedBox(height: 4),
        Text(
          _schulden
              ? 'Wenn nichts zurückgezahlt wird, sind daraus nach '
                  '${n == 1 ? 'einem Jahr' : '$n Jahren'} '
                  '${geldText(mit)} Euro Schulden geworden.'
              : 'Nach ${n == 1 ? 'einem Jahr' : '$n Jahren'} stehen '
                  '${geldText(mit)} Euro auf dem Konto.',
          style: const TextStyle(
              color: _gold,
              fontSize: 18,
              height: 1.4,
              fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          'Ohne Zinsen auf die Zinsen wären es ${geldText(ohne)} Euro. '
          'Bei diesem Zinssatz verdoppelt sich der Betrag etwa alle '
          '${doppelt.round()} Jahre.',
          style: _text,
        ),
        const SizedBox(height: 8),
        const Text(
          'Gerechnet ohne Steuern, Gebühren und Geldentwertung. Das ist ein '
          'Rechenbeispiel und keine Empfehlung.',
          style: _sub,
        ),
      ],
    );
  }
}

const kaufkraftVon = 1873;

/// What one mark, reichsmark, D-mark or euro of a year bought, in euros of
/// 2025. Deutsche Bundesbank, January 2026. 0: no meaningful yearly value.
const kaufkraftWerte = <double>[
  8.1, 7.9, 8.2, 8.3, 8.5, 8.9, 9.2, 8.8, 8.9, 9.1, 8.9, 9.2, 8.9, 8.8, 8.8, //
  8.8, 8.5, 8.2, 8.1, 8.1, 8.5, 8.6, 8.7, 8.8, 8.7, 8.3, 8.5, 8.5, 8.3, 8.2, //
  8.2, 7.9, 7.8, 7.5, 7.4, 7.4, 7.2, 7.1, 6.9, 6.5, 6.6, 6.6, 4.9, 3.7, 2.9, //
  2.1, 1.4, 0.6, 0.5, 0, 0, 5.1, 4.7, 4.6, 4.5, 4.4, 4.3, 4.5, 4.8, 5.5, //
  5.6, 5.5, 5.4, 5.3, 5.3, 5.2, 5.2, 5.1, 5.0, 4.8, 4.8, 4.7, 4.6, 4.2, 3.9, //
  3.13, 3.16, 3.39, 3.15, 3.09, 3.13, 3.12, 3.07, 2.98, 2.93, 2.86, 2.85, //
  2.79, 2.72, 2.65, 2.58, 2.51, 2.43, 2.36, 2.32, 2.28, 2.24, 2.16, 2.06, //
  1.95, 1.82, 1.70, 1.61, 1.54, 1.49, 1.45, 1.39, 1.32, 1.24, 1.18, 1.14, //
  1.11, 1.09, 1.10, 1.09, 1.08, 1.05, 1.03, 0.99, 0.95, 0.92, 0.89, 0.88, //
  0.87, 0.85, 0.84, 0.84, 0.83, 0.81, 1.56, 1.54, 1.52, 1.50, 1.47, 1.44, //
  1.40, 1.40, 1.38, 1.35, 1.33, 1.31, 1.30, 1.29, 1.28, 1.26, 1.24, 1.23, //
  1.22, 1.18, 1.11, 1.04, 1.02, 1.00, //
];

String waehrungIm(int jahr) => jahr < 1924
    ? 'Mark'
    : jahr < 1948
        ? 'Reichsmark'
        : jahr < 2002
            ? 'D-Mark'
            : 'Euro';

class KaufkraftRechner extends StatefulWidget {
  const KaufkraftRechner({super.key});

  @override
  State<KaufkraftRechner> createState() => _KaufkraftRechnerState();
}

class _KaufkraftRechnerState extends State<KaufkraftRechner> {
  double _jahr = 1970;
  double _betrag = 100;

  @override
  Widget build(BuildContext context) {
    final jahr = _jahr.round();
    final wert = kaufkraftWerte[jahr - kaufkraftVon];
    final geld = '${_betrag.round()} ${waehrungIm(jahr)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const WissenTitel('Was war das Geld damals wert?'),
        ReglerZeile(
          name: 'Jahr',
          wert: _jahr,
          min: kaufkraftVon.toDouble(),
          max: (kaufkraftVon + kaufkraftWerte.length - 1).toDouble(),
          stufen: kaufkraftWerte.length - 1,
          anzeige: '$jahr',
          onWert: (v) => setState(() => _jahr = v),
        ),
        ReglerZeile(
          name: 'Betrag',
          wert: _betrag,
          min: 1,
          max: 1000,
          stufen: 999,
          anzeige: geld,
          onWert: (v) => setState(() => _betrag = v),
        ),
        Text(
          wert == 0
              ? 'Für $jahr gibt es keinen brauchbaren Jahreswert, weil das '
                  'Geld von Woche zu Woche verfiel.'
              : '$geld aus dem Jahr $jahr kauften ungefähr so viel wie '
                  '${geldText(_betrag.round() * wert)} Euro im Jahr 2025.',
          style: const TextStyle(
              color: _gold,
              fontSize: 18,
              height: 1.4,
              fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        const Text(
          'Die Bundesbank nennt die Werte vor 1950 sehr unsicher. Den Menschen '
          'standen damals andere Waren zur Verfügung als heute. Für 1948 gilt '
          'der Wert der D-Mark ab der Währungsreform.',
          style: _sub,
        ),
        const QuelleLink(
            'Deutsche Bundesbank, Kaufkraftäquivalente, Januar 2026',
            'https://www.bundesbank.de/resource/blob/615162/'
                '9bc61627b2eaf3491c5064f4bab7f0e2/'
                '472B63F073F071307366337C94F8C870/'
                'kaufkraftaequivalente-historischer-betraege-in-deutschen-'
                'waehrungen-data.pdf'),
      ],
    );
  }
}
