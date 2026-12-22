// "Rechenweg": how a Spirit result was computed, what the tradition says
// about it, where that comes from and how well it is backed. Collapsed by
// default. Every result shown here is also noted for "Deine Muster", only on
// this phone.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/spirit_ueberlieferung.dart';
import '../../services/spirit_muster.dart';
import '../welten/wissen_bausteine.dart';

class RechenSchritt {
  const RechenSchritt(this.label, this.wert,
      {this.rechnung = '', this.merken = true});

  /// What it is, e.g. "Lebenszahl".
  final String label;

  /// The result, e.g. "5".
  final String wert;

  /// How it was computed, e.g. "1+7+0+5+1+9+9+0 = 32, 3+2 = 5".
  final String rechnung;

  /// False for helper values that are no result of their own.
  final bool merken;
}

class RechenwegBox extends StatefulWidget {
  const RechenwegBox({
    super.key,
    required this.tool,
    required this.ueberlieferung,
    required this.schritte,
    this.accent = const Color(0xFFEBBE3A),
    this.merken = true,
  });

  /// Name of the tool as shown in "Deine Muster".
  final String tool;

  /// Key in [ueberlieferungen].
  final String ueberlieferung;
  final List<RechenSchritt> schritte;
  final Color accent;

  /// False for the results of somebody else: "Deine Muster" is about the user.
  final bool merken;

  @override
  State<RechenwegBox> createState() => _RechenwegBoxState();
}

class _RechenwegBoxState extends State<RechenwegBox> {
  @override
  void initState() {
    super.initState();
    _note();
  }

  @override
  void didUpdateWidget(RechenwegBox old) {
    super.didUpdateWidget(old);
    final before = [for (final s in old.schritte) '${s.label}=${s.wert}'];
    final now = [for (final s in widget.schritte) '${s.label}=${s.wert}'];
    if (before.join('|') != now.join('|')) _note();
  }

  /// Notes the results for "Deine Muster". Failing to note never blocks the
  /// tool.
  Future<void> _note() async {
    if (!widget.merken) return;
    try {
      for (final s in widget.schritte) {
        if (s.merken) {
          await SpiritMusterLog.merken(widget.tool, s.label, s.wert);
        }
      }
    } catch (_) {
      // Storage full or unavailable: the result is still shown.
    }
  }

  /// "Lebenszahl 5" or "3 Schritte", shown while the box is closed.
  String get _summary {
    final shown = [
      for (final s in widget.schritte)
        if (s.merken) s,
    ];
    final first = shown.isNotEmpty
        ? shown.first
        : widget.schritte.isNotEmpty
            ? widget.schritte.first
            : null;
    if (first == null) return 'Woher das Ergebnis kommt';
    final n = widget.schritte.length;
    final steps = n == 1 ? '1 Schritt' : '$n Schritte';
    return '${first.label}: ${first.wert} · $steps zum Nachrechnen';
  }

  @override
  Widget build(BuildContext context) {
    final u = ueberlieferungen[widget.ueberlieferung];
    final accent = widget.accent;
    const body = TextStyle(color: Colors.white70, fontSize: 15, height: 1.5);
    const head = TextStyle(
        color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF15161A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        // Own Material: the box colour would hide the touch effect.
        child: Material(
          type: MaterialType.transparency,
          child: ExpansionTile(
            tilePadding: const EdgeInsets.fromLTRB(14, 4, 10, 4),
            childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            iconColor: accent,
            collapsedIconColor: accent,
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            title: Row(children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.calculate_outlined, size: 19, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Rechenweg und Überlieferung',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                      _summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: Colors.white60, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ]),
            children: [
              for (final (i, s) in widget.schritte.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        margin: const EdgeInsets.only(top: 1, right: 10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: accent.withValues(alpha: 0.6)),
                        ),
                        child: Text('${i + 1}',
                            style: TextStyle(
                                color: accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text.rich(
                              TextSpan(
                                text: '${s.label}: ',
                                children: [
                                  TextSpan(
                                    text: s.wert,
                                    style: TextStyle(color: accent),
                                  ),
                                ],
                              ),
                              style: head,
                            ),
                            if (s.rechnung.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(s.rechnung, style: body),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              if (u != null) ...[
                Divider(
                    color: Colors.white.withValues(alpha: 0.08), height: 20),
                const Text('Was die Überlieferung sagt', style: head),
                const SizedBox(height: 4),
                Text(u.tradition, style: body),
                const SizedBox(height: 12),
                const Text('Woher das kommt', style: head),
                const SizedBox(height: 4),
                Text(u.herkunft, style: body),
                const SizedBox(height: 12),
                const Text('Was man sicher weiß', style: head),
                const SizedBox(height: 4),
                Text(u.wirkung, style: body),
                QuelleLink(u.quelle, u.url),
              ],
              const SizedBox(height: 4),
              if (widget.merken && widget.schritte.any((s) => s.merken))
                const Text(
                  'Dieses Ergebnis steht jetzt auch in „Deine Muster“, '
                  'gespeichert nur auf diesem Handy. In den Götter-Dialog geht '
                  'es nur, wenn du das dort erlaubst.',
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Steps of reducing [n] to one digit, e.g. "32 → 3+2 = 5". With [master],
/// 11, 22 and 33 stay as they are. Returns the end value and the text.
(int, String) reduzierWeg(int n, {bool master = true}) {
  var v = n.abs();
  final parts = <String>['$v'];
  while (v > 9 && !(master && (v == 11 || v == 22 || v == 33))) {
    final digits = '$v'.split('');
    v = digits.fold<int>(0, (a, d) => a + int.parse(d));
    parts.add('${digits.join('+')} = $v');
  }
  return (v, parts.join(' → '));
}

/// Life path the way NumerologyEngine.calculateLifePath computes it.
String lebenszahlWeg(DateTime d) {
  final day = reduzierWeg(d.day);
  final month = reduzierWeg(d.month);
  final year = reduzierWeg(d.year);
  final sum = day.$1 + month.$1 + year.$1;
  final end = reduzierWeg(sum);
  return 'Tag ${day.$2}. Monat ${month.$2}. Jahr ${year.$2}. '
      'Zusammen ${day.$1} + ${month.$1} + ${year.$1} = ${end.$2}.';
}

/// Personal day the way NumerologyEngine.calculatePersonalDay computes it.
String persoenlicherTagWeg(DateTime birth, DateTime now) {
  int r(int n) => reduzierWeg(n, master: false).$1;
  final year = r(r(birth.day) + r(birth.month) + r(now.year));
  final month = r(year + r(now.month));
  final day = r(month + r(now.day));
  return 'Persönliches Jahr: Geburtstag ${r(birth.day)} + Geburtsmonat '
      '${r(birth.month)} + Jahr ${r(now.year)} → $year. Persönlicher Monat: '
      '$year + Monat ${r(now.month)} → $month. Persönlicher Tag: $month + '
      'Tag ${r(now.day)} → $day.';
}

const _zeichen = [
  'Widder',
  'Stier',
  'Zwillinge',
  'Krebs',
  'Löwe',
  'Jungfrau',
  'Waage',
  'Skorpion',
  'Schütze',
  'Steinbock',
  'Wassermann',
  'Fische',
];

/// Sign name for an ecliptic longitude in degrees.
String tierkreisName(double lon) => _zeichen[((lon % 360) ~/ 30) % 12];

/// "56,3° ÷ 30 = 1 Rest 26,3° → 2. Zeichen: Stier, 26,3°".
String tierkreisWeg(double lon) {
  final l = lon % 360;
  final i = (l ~/ 30) % 12;
  final rest = l - i * 30;
  String f(double v) => v.toStringAsFixed(1).replaceAll('.', ',');
  return 'Ekliptische Länge ${f(l)}°. ${f(l)} geteilt durch 30 ergibt $i, '
      'Rest ${f(rest)}°. Das ist das ${i + 1}. Zeichen ab Widder: '
      '${_zeichen[i]}, ${f(rest)}°.';
}
