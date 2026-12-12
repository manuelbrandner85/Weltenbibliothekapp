// The books of a world: what was read last, then the shelf or a plain list.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/buecher/buch_katalog.dart';
import '../../../services/buecher_service.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_kit.dart';
import 'buchseite.dart';
import 'einband.dart';
import 'leser.dart';

/// Measures of `regal.webp` (1216 x 832), front view of one compartment.
abstract final class RegalBild {
  static const breite = 1216.0;

  /// Lower edge of the board, below it the next compartment begins.
  static const hoehe = 770.0;

  /// Where the front edge of a book touches the board.
  static const stand = 674.0;

  /// Free board between the side walls.
  static const links = 56.0;
  static const rechts = 1164.0;
}

/// One compartment of the bookcase, books go into [kinder].
class RegalFach extends StatelessWidget {
  const RegalFach({super.key, required this.massstab, required this.kinder});

  /// Logical pixels per pixel of the picture.
  final double massstab;
  final List<Widget> kinder;

  @override
  Widget build(BuildContext context) {
    final b = RegalBild.breite * massstab;
    return SizedBox(
      height: RegalBild.hoehe * massstab,
      child: ClipRect(
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned.fill(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minWidth: b,
                maxWidth: b,
                child: BuchBild(
                  'regal.webp',
                  pixel: RegalBild.breite.round(),
                  fit: BoxFit.fitWidth,
                  ausrichtung: Alignment.topCenter,
                  ersatz: const CustomPaint(
                    size: Size.infinite,
                    painter: _Holz(),
                  ),
                ),
              ),
            ),
            ...kinder,
          ],
        ),
      ),
    );
  }
}

/// Drawn walnut with the edges where the picture has them.
class _Holz extends CustomPainter {
  const _Holz();

  @override
  void paint(Canvas canvas, Size size) {
    final f = size.width / RegalBild.breite;
    void feld(double oben, double unten, List<Color> farben) {
      final r = Rect.fromLTRB(0, oben * f, size.width, unten * f);
      canvas.drawRect(
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: farben,
          ).createShader(r),
      );
    }

    feld(0, 590, const [Color(0xFF0C0706), Color(0xFF2E1A10)]);
    final fuge = Paint()
      ..strokeWidth = 1
      ..color = const Color(0x40000000);
    for (var x = 110.0; x < RegalBild.breite; x += 124) {
      canvas.drawLine(Offset(x * f, 0), Offset(x * f, 590 * f), fuge);
    }
    feld(590, 703, const [Color(0xFF24130B), Color(0xFF4A2A18)]);
    feld(703, 770, const [Color(0xFF6E4325), Color(0xFF3B2112)]);
    final maser = Paint()
      ..strokeWidth = 0.7
      ..color = const Color(0x33000000);
    for (var y = 600.0; y < 766; y += 9) {
      canvas.drawLine(
        Offset(0, y * f),
        Offset(size.width, (y + math.sin(y) * 5) * f),
        maser,
      );
    }
  }

  @override
  bool shouldRepaint(_Holz old) => false;
}

/// Shelf or list, "read last" above. Grows to its full height, the caller
/// scrolls.
class BuecherBereich extends StatefulWidget {
  const BuecherBereich({
    super.key,
    required this.welt,
    this.liste,
    this.onZurueck,
  });

  final String welt;

  /// Fixes the view (pictures); otherwise the last choice counts.
  final bool? liste;

  /// After a book was closed: place and bookmarks may have changed.
  final VoidCallback? onZurueck;

  @override
  State<BuecherBereich> createState() => _BuecherBereichState();
}

class _BuecherBereichState extends State<BuecherBereich> {
  static const _ansichtKey = 'buch_ansicht_liste';

  bool? _liste;
  List<BuchStand> _zuletzt = const [];
  Set<String> _hier = const {};
  String? _gezogen;

  BuecherService get _svc => BuecherService.instance;

  WBWorld get _welt => WBWorld.values.firstWhere(
        (w) => w.name == widget.welt,
        orElse: () => WBWorld.energie,
      );

  @override
  void initState() {
    super.initState();
    _liste = widget.liste;
    _laden();
  }

  Future<void> _laden() async {
    final zuletzt = await _svc.zuletzt(welt: widget.welt);
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _zuletzt = zuletzt;
      _liste ??= prefs.getBool(_ansichtKey);
    });
    final hier = await _svc.aufDemHandy();
    if (mounted) setState(() => _hier = hier);
  }

  Future<void> _waehle(bool liste) async {
    unawaited(HapticFeedback.selectionClick());
    setState(() => _liste = liste);
    await (await SharedPreferences.getInstance()).setBool(_ansichtKey, liste);
  }

  Future<void> _oeffne(Widget seite) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => seite),
    );
    if (!mounted) return;
    setState(() => _gezogen = null);
    widget.onZurueck?.call();
    await _laden();
  }

  Future<void> _ziehe(Buch buch) async {
    if (_gezogen != null) return;
    setState(() => _gezogen = buch.id);
    if (!MediaQuery.disableAnimationsOf(context)) {
      await Future<void>.delayed(const Duration(milliseconds: 260));
    }
    if (mounted) await _oeffne(BuchAnsicht(buch));
  }

  @override
  Widget build(BuildContext context) {
    // A screen reader gets on better with the list.
    final liste = _liste ?? MediaQuery.accessibleNavigationOf(context);
    final gruppen = buecherNachGruppe(widget.welt);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_zuletzt.isNotEmpty) ...[
          const _Ueberschrift('Zuletzt gelesen'),
          _zuletztReihe(),
        ],
        _Ueberschrift(
          'Bücher',
          rechts: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _wahl('Regal', !liste, () => _waehle(false)),
              _wahl('Liste', liste, () => _waehle(true)),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 4),
          child: Text(
            'Ganze Bücher zum Lesen, auch ohne Internet, wenn du sie einmal '
            'geöffnet hast.',
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.35),
          ),
        ),
        for (final g in gruppen.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Semantics(
              header: true,
              child: Text(
                g.key,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (liste)
            for (final b in g.value) _listenzeile(b)
          else
            _regal(g.value),
        ],
      ],
    );
  }

  Widget _wahl(String text, bool an, VoidCallback onTap) => Semantics(
        button: true,
        selected: an,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minWidth: 56, minHeight: 48),
            alignment: Alignment.center,
            child: Text(
              text,
              style: TextStyle(
                color: an ? context.wb.palette(_welt).primary : Colors.white70,
                fontSize: 14,
                fontWeight: an ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      );

  // ── Read last ─────────────────────────────────────────────────────────────

  Widget _zuletztReihe() => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 4, 8, 4),
        child: Row(
          children: [
            for (final s in _zuletzt.take(6))
              if (buchMitId(s.id) case final Buch b)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Semantics(
                    button: true,
                    label: '${b.titel} weiterlesen, ${s.prozent} gelesen',
                    excludeSemantics: true,
                    onTap: () => _oeffne(Leser(b)),
                    child: InkWell(
                      onTap: () => _oeffne(Leser(b)),
                      child: SizedBox(
                        width: 236,
                        child: Row(
                          children: [
                            Einband(b, breite: 62),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.ruecken,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      height: 1.25,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${s.prozent} gelesen',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      );

  // ── Shelf ─────────────────────────────────────────────────────────────────

  Widget _regal(List<Buch> buecher) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: LayoutBuilder(
            builder: (_, box) {
              final f = box.maxWidth / RegalBild.breite;
              final platz = (RegalBild.rechts - RegalBild.links) * f;
              final faecher = <List<Buch>>[[]];
              var belegt = 0.0;
              for (final b in buecher) {
                final dick = rueckendicke(b, f);
                if (belegt + dick > platz && faecher.last.isNotEmpty) {
                  faecher.add([]);
                  belegt = 0;
                }
                faecher.last.add(b);
                belegt += dick + 1;
              }
              return Column(
                children: [
                  for (final fach in faecher)
                    RegalFach(
                      massstab: f,
                      kinder: [
                        Positioned(
                          left: RegalBild.links * f,
                          right: 0,
                          top: 0,
                          height: RegalBild.stand * f,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [for (final b in fach) _stehend(b, f)],
                          ),
                        ),
                      ],
                    ),
                ],
              );
            },
          ),
        ),
      );

  Widget _stehend(Buch b, double f) {
    final dick = rueckendicke(b, f);
    // Slightly different sizes, always the same for the same book.
    final zufall = b.id.codeUnits.fold<int>(7, (a, c) => (a * 31 + c) % 997);
    final hoch = RegalBild.stand * f * (0.80 + 0.10 * (zufall % 100) / 100);
    final raus = _gezogen == b.id;
    const dauer = Duration(milliseconds: 240);
    return Padding(
      padding: const EdgeInsets.only(right: 1),
      child: Semantics(
        button: true,
        label: '${b.titel}, ${b.autor}',
        excludeSemantics: true,
        onTap: () => _ziehe(b),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _ziehe(b),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                left: -2,
                right: -3,
                bottom: -5.0 * math.max(1, f / 0.3),
                height: 10.0 * math.max(1, f / 0.3),
                child: Bodenschatten(breite: dick),
              ),
              // Tilted over its lower edge towards the reader, the way one
              // takes a book from a shelf.
              AnimatedScale(
                scale: raus ? 1.09 : 1,
                alignment: Alignment.bottomCenter,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : dauer,
                curve: Curves.easeOutCubic,
                child: Buchruecken(b, breite: dick, hoehe: hoch),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── List ──────────────────────────────────────────────────────────────────

  Widget _listenzeile(Buch b) {
    final stand = _zuletzt.where((s) => s.id == b.id).firstOrNull;
    final hinweise = [
      if (stand != null) '${stand.prozent} gelesen',
      if (_hier.contains(b.id)) 'auf dem Handy',
      if (stand == null) 'Lesezeit ${b.lesezeit}',
    ].join(', ');
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => _oeffne(BuchAnsicht(b)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Row(
              children: [
                Einband(b, breite: 60),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        b.titel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${b.autor}, ${b.jahr}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        hinweise,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Thickness of the spine by the length of the text. Never below 48, so every
/// book can be hit with the thumb.
double rueckendicke(Buch b, double f) {
  final anteil = math.sqrt(math.min(1, b.zeichen / 2500000));
  return 48.0 + 26.0 * anteil * math.max(1, f / 0.3);
}

class _Ueberschrift extends StatelessWidget {
  const _Ueberschrift(this.text, {this.rechts});

  final String text;
  final Widget? rechts;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 12, 2),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (rechts != null) rechts!,
          ],
        ),
      );
}
