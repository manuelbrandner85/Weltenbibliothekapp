// The money trail and "who knew what and when", both drawn in ink on a sheet
// of the archive: payments as bands between payer and payee, knowledge as
// lanes along the years. Every band and every mark opens its source.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_ermitteln.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../services/tresor_ermittler_service.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'tresor_bausteine.dart';
import 'tresor_ermittler_bausteine.dart';
import 'tresor_mappe.dart';
import 'tresor_raum.dart';

const _sepia = Color(0xFF6B3E17);
const _tinteBlau = Color(0xFF23395B);
const _linie = Color(0x332F4A66);
const _rand = Color(0x669B1C1C);

TextPainter _schrift(String text, double breite,
    {double groesse = 12,
    Color farbe = tresorTinte,
    FontWeight dicke = FontWeight.w600,
    int zeilen = 3,
    TextAlign ausrichtung = TextAlign.left}) {
  final tp = TextPainter(
    text: TextSpan(
        text: text,
        style: TextStyle(
            fontFamily: 'Roboto',
            color: farbe,
            fontSize: groesse,
            fontWeight: dicke,
            height: 1.2)),
    textDirection: TextDirection.ltr,
    textAlign: ausrichtung,
    maxLines: zeilen,
    ellipsis: '…',
  )..layout(maxWidth: math.max(10, breite));
  return tp;
}

/// Thin blue rulings and the red margin of a ledger.
void _kassenbuch(Canvas c, Size s, {double abstand = 26}) {
  final p = Paint()
    ..color = _linie
    ..strokeWidth = 0.8;
  for (var y = abstand; y < s.height; y += abstand) {
    c.drawLine(Offset(0, y), Offset(s.width, y), p);
  }
  c.drawLine(
      Offset(s.width * 0.07, 0),
      Offset(s.width * 0.07, s.height),
      Paint()
        ..color = _rand
        ..strokeWidth = 1.2);
}

// ── Money trail ──────────────────────────────────────────────────────────

class _GeldMaler extends CustomPainter {
  _GeldMaler(this.layout, this.oben, this.spalte, this.gewaehlt);
  final TresorGeldLayout layout;
  final double oben;
  final double spalte;
  final TresorGeldBand? gewaehlt;

  @override
  void paint(Canvas c, Size s) {
    _kassenbuch(c, s);
    final x0 = spalte;
    final x1 = s.width - spalte;
    // Bands first, so the tags lie on top like paper on ink.
    for (final b in layout.baender) {
      final aktiv = gewaehlt == null || identical(b, gewaehlt);
      final pfad = Path();
      const n = 24;
      for (var i = 0; i <= n; i++) {
        final x = x0 + (x1 - x0) * i / n;
        final y = oben + tresorBandMitte(b, x, x0, x1) - b.dicke / 2;
        if (i == 0) {
          pfad.moveTo(x, y);
        } else {
          pfad.lineTo(x, y);
        }
      }
      for (var i = n; i >= 0; i--) {
        final x = x0 + (x1 - x0) * i / n;
        final y = oben + tresorBandMitte(b, x, x0, x1) + b.dicke / 2;
        pfad.lineTo(x, y);
      }
      pfad.close();
      final grund = aktiv ? _sepia : _sepia.withValues(alpha: 0.25);
      // Ink soaks into paper: darker at the edges, lighter inside.
      c.drawPath(
          pfad,
          Paint()
            ..shader = ui.Gradient.linear(
              Offset(x0, 0),
              Offset(x1, 0),
              [
                grund.withValues(alpha: aktiv ? 0.62 : 0.18),
                grund.withValues(alpha: aktiv ? 0.42 : 0.12),
                grund.withValues(alpha: aktiv ? 0.58 : 0.16),
              ],
              const [0, 0.5, 1],
            )
            ..blendMode = BlendMode.multiply);
      c.drawPath(
          pfad,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = identical(b, gewaehlt) ? 2 : 0.9
            ..color = identical(b, gewaehlt)
                ? const Color(0xFF8A1F12)
                : const Color(0x995A3210));
      // The amount in the middle of a band thick enough to hold it.
      final mitte = oben + tresorBandMitte(b, (x0 + x1) / 2, x0, x1);
      final t = _schrift(b.fluss.betragText, x1 - x0 - 12,
          groesse: 11,
          farbe: aktiv ? const Color(0xFF2A1708) : const Color(0x662A1708),
          dicke: FontWeight.w700,
          zeilen: 1,
          ausrichtung: TextAlign.center);
      final hinter = Rect.fromCenter(
          center: Offset((x0 + x1) / 2, mitte),
          width: t.width + 10,
          height: t.height + 4);
      c.drawRRect(
          RRect.fromRectAndRadius(hinter, const Radius.circular(3)),
          Paint()
            ..color = const Color(0xE6EFE3C4)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.6));
      t.paint(c, Offset(hinter.left + 5, hinter.top + 2));
    }
    void schild(TresorGeldKnoten k, double links, double breite) {
      final r = Rect.fromLTWH(links, oben + k.oben, breite, k.hoehe);
      final rr = RRect.fromRectAndRadius(r, const Radius.circular(3));
      c.drawRRect(
          rr.shift(const Offset(1.5, 2.5)),
          Paint()
            ..color = const Color(0x55000000)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
      c.drawRRect(
          rr,
          Paint()
            ..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [
              Color(0xFFF6EDD6),
              Color(0xFFE6D5AF),
            ]));
      c.drawRRect(
          rr,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8
            ..color = const Color(0x886E3F12));
      // Long German words like ministries need a little less size.
      final name = _schrift(k.name, breite - 10,
          groesse: k.name.split(' ').any((w) => w.length > 14) ? 10.5 : 12,
          zeilen: 3);
      final summe = _schrift(k.summe, breite - 10,
          groesse: 10.5, farbe: _tinteBlau, dicke: FontWeight.w500, zeilen: 2);
      final hoehe = name.height + 2 + summe.height;
      var y = r.top + math.max(3, (r.height - hoehe) / 2);
      name.paint(c, Offset(r.left + 5, y));
      y += name.height + 2;
      if (y + summe.height <= r.bottom + 2)
        summe.paint(c, Offset(r.left + 5, y));
    }

    for (final k in layout.links) {
      schild(k, 4, spalte - 8);
    }
    for (final k in layout.rechts) {
      schild(k, s.width - spalte + 4, spalte - 8);
    }
  }

  @override
  bool shouldRepaint(_GeldMaler alt) =>
      alt.layout != layout || alt.gewaehlt != gewaehlt || alt.spalte != spalte;
}

/// Bands of the payments of one file, drawn on paper. Tap a band for its
/// source.
class TresorGeldBild extends StatefulWidget {
  const TresorGeldBild(this.fluesse, {super.key});
  final List<TresorGeldFluss> fluesse;

  @override
  State<TresorGeldBild> createState() => _TresorGeldBildState();
}

class _TresorGeldBildState extends State<TresorGeldBild> {
  TresorGeldBand? _gewaehlt;
  static const _oben = 34.0;
  late TresorGeldLayout _layout = _bauen();

  TresorGeldLayout _bauen() => tresorGeldLayout(widget.fluesse,
      duenn: 5, dick: 28, luecke: 16, mindest: 46);

  @override
  void didUpdateWidget(TresorGeldBild alt) {
    super.didUpdateWidget(alt);
    if (alt.fluesse != widget.fluesse) {
      _layout = _bauen();
      _gewaehlt = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final layout = _layout;
    return LayoutBuilder(builder: (context, c) {
      final breite = c.maxWidth;
      final spalte = (breite * 0.31).clamp(96.0, 220.0);
      final hoehe = layout.hoehe + _oben + 18;
      return TresorPapier(
        padding: EdgeInsets.zero,
        child: Semantics(
          label: 'Geldströme: ${widget.fluesse.length} Zahlungen. '
              'Die Liste darunter nennt jede einzeln.',
          child: GestureDetector(
            onTapUp: (d) {
              final b = tresorGeldBandBei(layout, d.localPosition.dx,
                  d.localPosition.dy - _oben, spalte, breite - spalte);
              if (b == null) return;
              setState(() => _gewaehlt = b);
              unawaited(zeigeTresorGeldFluss(context, b.fluss).then((_) {
                if (mounted) setState(() => _gewaehlt = null);
              }));
            },
            child: SizedBox(
              width: breite,
              height: hoehe,
              child: Stack(children: [
                Positioned.fill(
                  child: CustomPaint(
                      painter: _GeldMaler(layout, _oben, spalte, _gewaehlt)),
                ),
                Positioned(
                  left: 8,
                  top: 8,
                  width: spalte - 8,
                  child: const Text('Wer zahlt',
                      style: TextStyle(
                          color: Color(0xFF8A3B1E),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2)),
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  width: spalte - 8,
                  child: const Text('Wer bekommt',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                          color: Color(0xFF8A3B1E),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2)),
                ),
              ]),
            ),
          ),
        ),
      );
    });
  }
}

/// Sheet with one payment and the exhibit that proves it.
Future<void> zeigeTresorGeldFluss(BuildContext context, TresorGeldFluss f) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        maxChildSize: 0.9,
        builder: (context, scroll) => TresorPapier(
          child: ListView(controller: scroll, children: [
            Text('${f.von}  →  ${f.an}', style: tresorTinteTitel),
            const SizedBox(height: 6),
            Text(
                [
                  if (f.zusatz.isNotEmpty) f.zusatz,
                  f.betragText,
                  if (f.jahr.isNotEmpty) f.jahr,
                ].join(' · '),
                style: tresorTinteText.copyWith(
                    fontWeight: FontWeight.w700, fontSize: 18)),
            const SizedBox(height: 14),
            Text(f.stueckTitel, style: tresorTinteTitel),
            const SizedBox(height: 4),
            Text(f.stueckText, style: tresorTinteText),
            TresorQuellenZeile(f.quelleTitel, f.quelleUrl),
          ]),
        ),
      ),
    );

/// One payment as a line of text, the same as a band in the drawing.
class TresorGeldZeile extends StatelessWidget {
  const TresorGeldZeile(this.fluss, {super.key});
  final TresorGeldFluss fluss;

  @override
  Widget build(BuildContext context) => VerborgenZeile(
        titel: '${fluss.von} → ${fluss.an}',
        satz: [
          if (fluss.zusatz.isNotEmpty) fluss.zusatz,
          fluss.betragText,
          if (fluss.jahr.isNotEmpty) fluss.jahr,
        ].join(' · '),
        onTap: () => unawaited(zeigeTresorGeldFluss(context, fluss)),
      );
}

/// The money trail of one file or of all files.
class TresorGeldScreen extends StatefulWidget {
  const TresorGeldScreen(
      {super.key,
      this.titel = 'Geldströme',
      this.beweise,
      this.akten,
      this.service,
      this.ermittler,
      this.start});
  final String titel;

  /// Exhibits of one file; without them all files with payments load.
  final List<TresorBeweis>? beweise;
  final List<TresorAkte>? akten;
  final TresorService? service;
  final TresorErmittlerService? ermittler;

  /// File shown first.
  final String? start;

  @override
  State<TresorGeldScreen> createState() => _TresorGeldScreenState();
}

class _TresorGeldScreenState extends State<TresorGeldScreen> {
  TresorErmittlerService get _e =>
      widget.ermittler ?? TresorErmittlerService.instance;
  Map<String, List<TresorGeldFluss>>? _nachAkte;
  Map<String, String> _titel = const {};
  String? _akte;
  String? _fehler;

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    try {
      final beweise = widget.beweise ?? await _e.geld();
      var akten = widget.akten;
      if (akten == null && widget.beweise == null) {
        try {
          akten = await (widget.service ?? TresorService.instance).eintraege();
        } on TresorFehler {
          akten = const [];
        }
      }
      final nach = tresorGeldNachAkte(beweise);
      if (!mounted) return;
      setState(() {
        _nachAkte = nach;
        _titel = {for (final a in akten ?? const <TresorAkte>[]) a.id: a.titel};
        _akte = nach.containsKey(widget.start)
            ? widget.start
            : (nach.isEmpty ? null : nach.keys.first);
      });
    } on TresorFehler catch (e) {
      if (mounted) setState(() => _fehler = e.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nach = _nachAkte;
    final akte = _akte;
    final fluesse = akte == null ? const <TresorGeldFluss>[] : nach![akte]!;
    return WBSubPage(
      world: WBWorld.materie,
      title: widget.titel,
      grund: tresorGrund,
      children: [
        const Text(
            'Wer zahlte wem wie viel. Jedes Band ist eine belegte Zahlung, '
            'die Breite folgt der Größe der Summe. Tipp auf ein Band für die '
            'Quelle.',
            style: verborgenSub),
        const SizedBox(height: 12),
        if (_fehler != null)
          TresorHinweis(_fehler!)
        else if (nach == null)
          tresorLaden
        else if (nach.isEmpty)
          const TresorHinweis(
              'Hier sind noch keine Zahlungen so belegt, dass Zahler, '
              'Empfänger und Summe sicher feststehen.',
              icon: Icons.search_off)
        else ...[
          if (nach.length > 1) ...[
            Text('${nach.length} Akten mit belegten Zahlungen',
                style: verborgenSub),
            const SizedBox(height: 6),
            SizedBox(
              height: 44,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                for (final id in nach.keys)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_titel[id] ?? id),
                      selected: id == akte,
                      onSelected: (_) => setState(() => _akte = id),
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 10),
          ],
          if (akte != null && _titel[akte] != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(_titel[akte]!,
                  style: verborgenName.copyWith(color: verborgenGold)),
            ),
          TresorGeldBild(fluesse, key: ValueKey(akte)),
          const TresorTitel('Alle Zahlungen dieser Akte'),
          for (final f in fluesse) TresorGeldZeile(f),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}

// ── Who knew what and when ───────────────────────────────────────────────

const _spurHoehe = 58.0;
const _achse = 34.0;

class _WissenMaler extends CustomPainter {
  _WissenMaler(this.bild, this.gewaehlt);
  final TresorWissensBild bild;
  final TresorWissen? gewaehlt;

  static const links = 14.0;
  static const rechts = 14.0;

  @override
  void paint(Canvas c, Size s) {
    _kassenbuch(c, s, abstand: _spurHoehe / 2);
    final breite = s.width - links - rechts;
    double x(double wert) => links + breite * bild.anteil(wert);
    final unten = s.height - _achse;
    // The years along the bottom.
    final achse = Paint()
      ..color = const Color(0xAA2A2017)
      ..strokeWidth = 1.2;
    c.drawLine(Offset(links, unten), Offset(s.width - rechts, unten), achse);
    for (final j in bild.jahre()) {
      final px = x(j.toDouble());
      c.drawLine(Offset(px, unten), Offset(px, unten + 5), achse);
      final t = _schrift('$j', 60, groesse: 11, farbe: tresorTinteLeise);
      // The first and last year stay on the paper.
      final lx =
          math.max(2.0, math.min(px - t.width / 2, s.width - t.width - 2));
      t.paint(c, Offset(lx, unten + 7));
    }
    for (final m in bild.marken) {
      final px = x(m);
      c.drawLine(
          Offset(px, unten - 4),
          Offset(px, unten),
          Paint()
            ..color = const Color(0x886E3F12)
            ..strokeWidth = 1);
    }
    for (var i = 0; i < bild.spuren.length; i++) {
      final spur = bild.spuren[i];
      final oben = i * _spurHoehe;
      final name = _schrift(spur.wer, breite, groesse: 13, zeilen: 1);
      name.paint(c, Offset(links, oben + 6));
      final y = oben + 34;
      final start = x(spur.ab);
      // A highlighter stroke: from the first knowing until the end.
      final strich = RRect.fromLTRBR(
          start, y - 7, s.width - rechts, y + 7, const Radius.circular(7));
      c.drawRRect(
          strich,
          Paint()
            ..shader = ui.Gradient.linear(
              Offset(start, y),
              Offset(s.width - rechts, y),
              const [Color(0x99C9962B), Color(0x33C9962B)],
            )
            ..blendMode = BlendMode.multiply);
      for (final e in spur.eintraege) {
        final px = x(e.wert!);
        final aktiv = identical(e, gewaehlt);
        c.drawCircle(
            Offset(px + 1, y + 2),
            8,
            Paint()
              ..color = const Color(0x55000000)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5));
        c.drawCircle(
            Offset(px, y),
            aktiv ? 9 : 7.5,
            Paint()
              ..shader = ui.Gradient.radial(Offset(px - 2, y - 2), 9, [
                aktiv ? const Color(0xFFE05A3A) : const Color(0xFFC0392B),
                const Color(0xFF6E1A10),
              ]));
        c.drawCircle(Offset(px - 2.4, y - 2.4), 2,
            Paint()..color = const Color(0x88FFFFFF));
      }
    }
  }

  @override
  bool shouldRepaint(_WissenMaler alt) =>
      alt.bild != bild || alt.gewaehlt != gewaehlt;
}

/// The lanes of who knew what, on paper. Tap a pin for its source.
class TresorWissenBild extends StatefulWidget {
  const TresorWissenBild(this.wissen, {super.key, this.stationen = const []});
  final List<TresorWissen> wissen;
  final List<String> stationen;

  @override
  State<TresorWissenBild> createState() => _TresorWissenBildState();
}

class _TresorWissenBildState extends State<TresorWissenBild> {
  TresorWissen? _gewaehlt;

  @override
  Widget build(BuildContext context) {
    final bild = tresorWissensBild(widget.wissen, stationen: widget.stationen);
    final hoehe = bild.spuren.length * _spurHoehe + _achse + 8;
    return LayoutBuilder(builder: (context, c) {
      final breite = c.maxWidth;
      return TresorPapier(
        padding: const EdgeInsets.fromLTRB(0, 10, 0, 6),
        child: Semantics(
          label: 'Wer wusste was wann: ${bild.spuren.length} Beteiligte. '
              'Die Liste darunter nennt jeden Eintrag.',
          child: GestureDetector(
            onTapUp: (d) {
              final i = (d.localPosition.dy / _spurHoehe).floor();
              if (i < 0 || i >= bild.spuren.length) return;
              final spur = bild.spuren[i];
              final innen = breite - _WissenMaler.links - _WissenMaler.rechts;
              // The nearest pin of that lane.
              TresorWissen? best;
              var abstand = double.infinity;
              for (final e in spur.eintraege) {
                final px = _WissenMaler.links + innen * bild.anteil(e.wert!);
                final a = (px - d.localPosition.dx).abs();
                if (a < abstand) {
                  abstand = a;
                  best = e;
                }
              }
              final treffer = best;
              if (treffer == null) return;
              setState(() => _gewaehlt = treffer);
              unawaited(zeigeTresorWissen(context, treffer).then((_) {
                if (mounted) setState(() => _gewaehlt = null);
              }));
            },
            child: SizedBox(
              width: breite,
              height: hoehe,
              child: CustomPaint(painter: _WissenMaler(bild, _gewaehlt)),
            ),
          ),
        ),
      );
    });
  }
}

/// German date of 1976-07-14, 1984-06 or 1961.
String tresorDatumText(String ab) {
  const monate = [
    'Januar',
    'Februar',
    'März',
    'April',
    'Mai',
    'Juni',
    'Juli',
    'August',
    'September',
    'Oktober',
    'November',
    'Dezember',
  ];
  final t = ab.split('-');
  final j = t.first;
  final m = t.length > 1 ? int.tryParse(t[1]) ?? 0 : 0;
  final d = t.length > 2 ? int.tryParse(t[2]) ?? 0 : 0;
  if (m < 1 || m > 12) return j;
  if (d < 1) return '${monate[m - 1]} $j';
  return '$d. ${monate[m - 1]} $j';
}

Future<void> zeigeTresorWissen(BuildContext context, TresorWissen w) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        maxChildSize: 0.9,
        builder: (context, scroll) => TresorPapier(
          child: ListView(controller: scroll, children: [
            Text('${w.wer} · ab ${tresorDatumText(w.ab)}',
                style: tresorTinteTitel),
            const SizedBox(height: 6),
            Text(w.was,
                style: tresorTinteText.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            Text(
                [if (w.zeitText.isNotEmpty) w.zeitText, w.stueckTitel]
                    .join(' · '),
                style: tresorTinteTitel),
            const SizedBox(height: 4),
            Text(w.stueckText, style: tresorTinteText),
            TresorQuellenZeile(w.quelleTitel, w.quelleUrl),
          ]),
        ),
      ),
    );

/// Who knew what and when, for one file or for all.
class TresorWissenScreen extends StatefulWidget {
  const TresorWissenScreen(
      {super.key,
      this.titel,
      this.beweise,
      this.akten,
      this.service,
      this.ermittler});

  /// Title of the one file shown; null for all files.
  final String? titel;
  final List<TresorBeweis>? beweise;
  final List<TresorAkte>? akten;
  final TresorService? service;
  final TresorErmittlerService? ermittler;

  @override
  State<TresorWissenScreen> createState() => _TresorWissenScreenState();
}

class _TresorWissenScreenState extends State<TresorWissenScreen> {
  TresorErmittlerService get _e =>
      widget.ermittler ?? TresorErmittlerService.instance;
  Map<String, List<TresorBeweis>>? _nachAkte;
  Map<String, String> _titel = const {};
  String? _akte;
  String? _fehler;

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    try {
      final beweise = widget.beweise ?? await _e.wissen();
      var akten = widget.akten;
      if (akten == null && widget.beweise == null) {
        try {
          akten = await (widget.service ?? TresorService.instance).eintraege();
        } on TresorFehler {
          akten = const [];
        }
      }
      final nach = <String, List<TresorBeweis>>{};
      for (final b in beweise) {
        nach.putIfAbsent(b.akteId, () => []).add(b);
      }
      nach.removeWhere((_, v) => !v.any((b) => b.wissen.isNotEmpty));
      int zahl(String id) =>
          nach[id]!.fold<int>(0, (n, b) => n + b.wissen.length);
      // The file with the most known facts first.
      final reihe = nach.keys.toList()
        ..sort((a, b) {
          final z = zahl(b).compareTo(zahl(a));
          return z != 0 ? z : a.compareTo(b);
        });
      if (!mounted) return;
      setState(() {
        _nachAkte = {for (final k in reihe) k: nach[k]!};
        _titel = {for (final a in akten ?? const <TresorAkte>[]) a.id: a.titel};
        _akte = reihe.isEmpty ? null : reihe.first;
      });
    } on TresorFehler catch (e) {
      if (mounted) setState(() => _fehler = e.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nach = _nachAkte;
    final akte = _akte;
    final beweise = akte == null ? const <TresorBeweis>[] : nach![akte]!;
    final wissen = [for (final b in beweise) ...b.wissen]
      ..sort((a, b) => a.wert!.compareTo(b.wert!));
    final stationen = [
      for (final b in beweise)
        if (b.stueck.teil == 'zeit' && b.datum.isNotEmpty) b.datum,
    ];
    return WBSubPage(
      world: WBWorld.materie,
      title: widget.titel == null ? 'Wer wusste was wann' : 'Wer wusste was',
      grund: tresorGrund,
      children: [
        if (widget.titel != null)
          Text(widget.titel!,
              style: verborgenName.copyWith(color: verborgenGold)),
        const Text(
            'Ab wann wusste wer Bescheid? Jede Spur beginnt an dem Tag, an '
            'dem es belegt ist. Tipp auf eine Nadel für die Quelle.',
            style: verborgenSub),
        const SizedBox(height: 12),
        if (_fehler != null)
          TresorHinweis(_fehler!)
        else if (nach == null)
          tresorLaden
        else if (nach.isEmpty)
          const TresorHinweis(
              'Hier ist noch nicht belegt, wer was ab wann wusste.',
              icon: Icons.search_off)
        else ...[
          if (nach.length > 1) ...[
            SizedBox(
              height: 44,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                for (final id in nach.keys)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_titel[id] ?? id),
                      selected: id == akte,
                      onSelected: (_) => setState(() => _akte = id),
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 10),
          ],
          TresorWissenBild(wissen, stationen: stationen, key: ValueKey(akte)),
          const TresorTitel('Der Reihe nach'),
          for (final w in wissen)
            VerborgenZeile(
              titel: '${tresorDatumText(w.ab)}: ${w.wer}',
              satz: w.was,
              onTap: () => unawaited(zeigeTresorWissen(context, w)),
            ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}
