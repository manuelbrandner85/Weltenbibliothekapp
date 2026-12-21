// A file as a real folder: the leather cover opens, inside lie aged paper, a
// clipped photo with its credit, a stamp and pages to turn.

import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../data/tresor/tresor_heft.dart';
import '../../../data/tresor/tresor_look.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../services/tresor_ton.dart';
import '../../../widgets/cinematic/wb_remote_asset.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_remote_picture.dart';
import 'tresor_hoeren_screen.dart';
import 'tresor_lupe.dart';
import 'tresor_markier_text.dart';
import 'tresor_raum.dart';

/// Off in tests: photos from the net are replaced by their stand-in.
bool tresorBilderAusNetz = true;

const tresorTinte = Color(0xFF2A2017);
const tresorTinteLeise = Color(0xFF5C4B38);
const _tinteText = TextStyle(color: tresorTinte, fontSize: 16, height: 1.5);
const _tinteTitel = TextStyle(
    color: Color(0xFF6E3F12), fontSize: 17, fontWeight: FontWeight.w700);

/// A sheet of aged paper.
class TresorPapier extends StatelessWidget {
  const TresorPapier(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.fromLTRB(20, 20, 20, 18)});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0xFFE9DCBE),
          boxShadow: [
            BoxShadow(
                color: Color(0xAA000000), blurRadius: 12, offset: Offset(0, 6)),
          ],
        ),
        child: Stack(children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: WBRemotePicture(
                tresorBild('papier'),
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.fill,
                fallback: const ColoredBox(color: Color(0xFFE9DCBE)),
              ),
            ),
          ),
          Padding(padding: padding, child: child),
        ]),
      );
}

/// Heading and text in ink.
class TresorTinte extends StatelessWidget {
  const TresorTinte(this.titel, this.text, {super.key});
  final String titel;
  final String text;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titel, style: _tinteTitel),
          const SizedBox(height: 6),
          // Markable inside a file; plain text anywhere else.
          TresorMarkierText(text,
              stil: _tinteText,
              ort: tresorOrtKurz(titel),
              ortTitel: titel == 'Im Original' || titel == 'Auf Deutsch'
                  ? 'Original · $titel'
                  : 'Kurzfassung · $titel'),
        ],
      );
}

/// Stamp with the state of the sources.
class TresorStempel extends StatelessWidget {
  const TresorStempel(this.beleg, {super.key});
  final String beleg;

  @override
  Widget build(BuildContext context) {
    final farbe = switch (beleg) {
      'faelschung' => const Color(0xFF9B1C1C),
      'widerlegt' => const Color(0xFF2F4A66),
      'umstritten' => const Color(0xFF9A4E0B),
      _ => const Color(0xFF2C5E33),
    };
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: -0.12,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: farbe.withValues(alpha: 0.8), width: 2.5),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            (tresorBelege[beleg] ?? beleg).toUpperCase(),
            style: TextStyle(
              color: farbe.withValues(alpha: 0.85),
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
        ),
      ),
    );
  }
}

/// A photo of a file, from the own pages or from the net.
Widget tresorNetzBild(String url,
    {BoxFit fit = BoxFit.cover, bool scharf = false}) {
  const leer = ColoredBox(
    color: Color(0xFFCBBB98),
    child: Center(
      child: Icon(Icons.image_outlined, color: tresorTinteLeise, size: 32),
    ),
  );
  const eigene = '${WBRemoteAsset.pagesBase}/';
  if (url.startsWith(eigene)) {
    return WBRemotePicture(
      '${WBRemoteAsset.pagesPrefix}${url.substring(eigene.length)}',
      width: double.infinity,
      height: double.infinity,
      fit: fit,
      fallback: leer,
    );
  }
  if (!tresorBilderAusNetz || url.isEmpty) return leer;
  return CachedNetworkImage(
    imageUrl: url,
    width: double.infinity,
    height: double.infinity,
    memCacheWidth: scharf ? null : 1000,
    fit: fit,
    placeholder: (_, __) => leer,
    errorWidget: (_, __, ___) => leer,
  );
}

/// Real photo of the file, held by a paper clip, with its credit below.
class TresorFoto extends StatelessWidget {
  const TresorFoto(this.akte, {super.key});
  final TresorAkte akte;

  @override
  Widget build(BuildContext context) {
    final bild = tresorNetzBild(akte.bildUrl);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Stack(clipBehavior: Clip.none, children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: const BoxDecoration(
            color: Color(0xFFF7F3E8),
            boxShadow: [
              BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 5,
                  offset: Offset(1, 3)),
            ],
          ),
          child: SizedBox(
            height: 210,
            width: double.infinity,
            child: Semantics(
              image: true,
              button: true,
              label: 'Foto zu: ${akte.titel}. Zum Vergrößern tippen.',
              child: GestureDetector(
                onTap: () => verborgenGeh(
                    context,
                    TresorLupeScreen(akte.titel, akte.bildUrl,
                        nachweis: akte.bildQuelle)),
                child: bild,
              ),
            ),
          ),
        ),
        const Positioned(
          left: 24,
          top: -13,
          child: ExcludeSemantics(
            child: CustomPaint(size: Size(17, 48), painter: _Klammer()),
          ),
        ),
      ]),
      const SizedBox(height: 8),
      Text('Bild: ${akte.bildQuelle}',
          style: const TextStyle(color: tresorTinteLeise, fontSize: 13)),
    ]);
  }
}

/// A steel paper clip.
class _Klammer extends CustomPainter {
  const _Klammer();

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final weg = Path()
      ..moveTo(w * 0.28, h * 0.34)
      ..lineTo(w * 0.28, h * 0.78)
      ..arcToPoint(Offset(w * 0.72, h * 0.78),
          radius: Radius.circular(w * 0.22), clockwise: false)
      ..lineTo(w * 0.72, h * 0.16)
      ..arcToPoint(Offset(w * 0.08, h * 0.16),
          radius: Radius.circular(w * 0.32), clockwise: false)
      ..lineTo(w * 0.08, h * 0.88);
    Paint strich(Color c, double b) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = b;
    canvas.drawPath(
        weg.shift(const Offset(1, 1.5)), strich(const Color(0x55000000), 2.6));
    canvas.drawPath(weg, strich(const Color(0xFF7D8287), 2.4));
    canvas.drawPath(weg.shift(const Offset(-0.4, -0.4)),
        strich(const Color(0xFFE4E8EB), 0.9));
  }

  @override
  bool shouldRepaint(_Klammer old) => false;
}

/// Cuts [text] into pieces that fit on a page of [breite] by [hoehe]. Always
/// at the end of a line, nothing is lost.
List<String> tresorSeitenSchnitt(String text, TextStyle stil, double breite,
    double hoehe, TextScaler skala) {
  final seiten = <String>[];
  var rest = text.trim();
  final p = TextPainter(textDirection: TextDirection.ltr, textScaler: skala);
  while (rest.isNotEmpty) {
    p
      ..text = TextSpan(text: rest, style: stil)
      ..layout(maxWidth: breite);
    if (p.height <= hoehe) {
      seiten.add(rest);
      break;
    }
    var unten = 0.0, mitte = 0.0;
    for (final z in p.computeLineMetrics()) {
      if (unten + z.height > hoehe && unten > 0) break;
      mitte = unten + z.height / 2;
      unten += z.height;
    }
    final stelle = p.getPositionForOffset(Offset(breite, mitte));
    final ende = p.getLineBoundary(stelle).end.clamp(1, rest.length).toInt();
    seiten.add(rest.substring(0, ende).trimRight());
    rest = rest.substring(ende).trimLeft();
  }
  p.dispose();
  return seiten;
}

/// One page: its words and where they stand in the chapter.
class _Seite {
  const _Seite(this.titel, this.text, this.quelle, this.versatz);
  final String titel;
  final String text;
  final String quelle;
  final int versatz;
}

/// Sheets to turn. Wipe, or use the buttons below.
class TresorBlaettern extends StatefulWidget {
  const TresorBlaettern(this.kapitel, {super.key, this.startSeite = 0});
  final List<TresorKapitel> kapitel;
  final int startSeite;

  @override
  State<TresorBlaettern> createState() => _TresorBlaetternState();
}

class _TresorBlaetternState extends State<TresorBlaettern>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dreh;
  late int _seite = widget.startSeite;

  /// The page being turned, null when all lie still.
  int? _oben;

  // Not lazily: closed without turning a page, the first use would be in
  // dispose, where a ticker can no longer be made.
  @override
  void initState() {
    super.initState();
    _dreh = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 620));
  }

  @override
  void dispose() {
    _dreh.dispose();
    super.dispose();
  }

  Future<void> _gehe(int ziel, int anzahl) async {
    if (_oben != null || ziel < 0 || ziel >= anzahl || ziel == _seite) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      setState(() => _seite = ziel);
      return;
    }
    unawaited(TresorTonService.instance.spiele(TresorTon.papier));
    final vor = ziel > _seite;
    setState(() {
      _oben = vor ? _seite : ziel;
      if (vor) _seite = ziel;
    });
    try {
      vor
          ? await _dreh.forward(from: 0).orCancel
          : await _dreh.reverse(from: 1).orCancel;
    } on TickerCanceled {
      return;
    }
    if (mounted) {
      setState(() {
        _oben = null;
        _seite = ziel;
      });
    }
  }

  /// Opens the page the notebook asked for, once.
  void _springe(BuildContext context, List<_Seite> seiten) {
    final ziel = tresorSprung;
    final akte = TresorAkteBezug.von(context);
    if (ziel == null || akte == null || ziel.akteId != akte.id) return;
    final i = seiten.indexWhere((s) =>
        tresorOrtKapitel(s.titel) == ziel.ort &&
        ziel.start < s.versatz + s.text.length);
    if (i < 0) return;
    tresorSprung = null;
    _seite = i;
  }

  @override
  Widget build(BuildContext context) {
    final hoehe =
        (MediaQuery.sizeOf(context).height * 0.56).clamp(340.0, 620.0);
    final skala = MediaQuery.textScalerOf(context);
    // Measured in the very font that is painted.
    final schrift = DefaultTextStyle.of(context).style.merge(_tinteText);
    return LayoutBuilder(builder: (context, c) {
      const rand = EdgeInsets.fromLTRB(20, 18, 20, 12);
      final kopf = skala.scale(17) * 1.4 + 10;
      final seiten = <_Seite>[];
      for (final k in widget.kapitel) {
        final quelle = k.text.trim();
        var lauf = 0;
        for (final t in tresorSeitenSchnitt(
            k.text,
            schrift,
            c.maxWidth - rand.horizontal,
            math.max(80, hoehe - rand.vertical - kopf),
            skala)) {
          // Where the page stands in its chapter, for the marker pen.
          final at = quelle.indexOf(t, lauf);
          final versatz = at < 0 ? lauf : at;
          seiten.add(_Seite(k.titel, t, quelle, versatz));
          lauf = versatz + t.length;
        }
      }
      if (seiten.isEmpty) return const SizedBox.shrink();
      _springe(context, seiten);
      final n = seiten.length;
      final jetzt = _seite.clamp(0, n - 1);
      Widget blatt(int i) => SizedBox(
            height: hoehe,
            width: c.maxWidth,
            child: TresorPapier(
              padding: rand,
              child: SizedBox.expand(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: kopf,
                        child: Text(seiten[i].titel,
                            style: _tinteTitel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                      Expanded(
                        child: ClipRect(
                          child: OverflowBox(
                            alignment: Alignment.topLeft,
                            maxHeight: double.infinity,
                            child: SizedBox(
                              width: double.infinity,
                              child: TresorMarkierText(seiten[i].text,
                                  stil: schrift,
                                  ort: tresorOrtKapitel(seiten[i].titel),
                                  ortTitel:
                                      'Ganze Geschichte · ${seiten[i].titel}',
                                  quelle: seiten[i].quelle,
                                  versatz: seiten[i].versatz),
                            ),
                          ),
                        ),
                      ),
                    ]),
              ),
            ),
          );
      final oben = _oben;
      return Column(children: [
        GestureDetector(
          onHorizontalDragEnd: (d) {
            final v = d.primaryVelocity ?? 0;
            if (v < -120) unawaited(_gehe(jetzt + 1, n));
            if (v > 120) unawaited(_gehe(jetzt - 1, n));
          },
          child: Stack(clipBehavior: Clip.none, children: [
            blatt(jetzt),
            if (oben != null)
              ExcludeSemantics(
                child: AnimatedBuilder(
                  animation: _dreh,
                  child: blatt(oben.clamp(0, n - 1)),
                  builder: (_, kind) {
                    final t = Curves.easeInOutCubic.transform(_dreh.value);
                    return Transform(
                      alignment: Alignment.centerLeft,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0009)
                        ..rotateY(t * math.pi / 2),
                      child: kind,
                    );
                  },
                ),
              ),
          ]),
        ),
        const SizedBox(height: 10),
        Row(children: [
          IconButton(
            tooltip: 'Seite zurück',
            onPressed: jetzt == 0 ? null : () => unawaited(_gehe(jetzt - 1, n)),
            color: verborgenGold,
            icon: const Icon(Icons.chevron_left, size: 30),
          ),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text('Seite ${jetzt + 1} von $n',
                  textAlign: TextAlign.center, style: verborgenSub),
            ),
          ),
          IconButton(
            tooltip: 'Seite umblättern',
            onPressed:
                jetzt == n - 1 ? null : () => unawaited(_gehe(jetzt + 1, n)),
            color: verborgenGold,
            icon: const Icon(Icons.chevron_right_rounded, size: 30),
          ),
        ]),
      ]);
    });
  }
}

/// The cover of the folder. Lies on the page for a moment and opens to the
/// left like a book.
class TresorMappenDeckel extends StatefulWidget {
  const TresorMappenDeckel(
      {super.key,
      required this.titel,
      required this.child,
      this.stand,
      this.akte});
  final String titel;
  final Widget child;

  /// The file inside: makes its texts markable and offers to listen to it.
  final TresorAkte? akte;

  /// Fixed moment between 0 and 1 for preview pictures.
  final double? stand;

  @override
  State<TresorMappenDeckel> createState() => _TresorMappenDeckelState();
}

class _TresorMappenDeckelState extends State<TresorMappenDeckel>
    with SingleTickerProviderStateMixin {
  late final _auf = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1500));
  bool _gestartet = false;

  /// Near the end of the page the listen button steps aside.
  bool _amEnde = false;

  @override
  void initState() {
    super.initState();
    _auf.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_gestartet) return;
    _gestartet = true;
    final stand = widget.stand;
    if (stand != null) {
      _auf.value = stand;
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _auf.value = 1;
    } else {
      unawaited(TresorTonService.instance.spiele(TresorTon.papier));
      unawaited(_auf.forward());
    }
  }

  @override
  void dispose() {
    _auf.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final akte = widget.akte;
    return Stack(fit: StackFit.expand, children: [
        if (akte == null)
          widget.child
        else
          NotificationListener<ScrollMetricsNotification>(
            onNotification: (n) {
              if (n.depth == 0) _ende(n.metrics);
              return false;
            },
            child: NotificationListener<ScrollUpdateNotification>(
              onNotification: (n) {
                if (n.depth == 0) _ende(n.metrics);
                return false;
              },
              child: TresorAkteBezug(akte: akte, child: widget.child),
            ),
          ),
        if (akte != null && _auf.isCompleted)
          Positioned(
            right: 16,
            bottom: 16 + MediaQuery.paddingOf(context).bottom,
            child: AnimatedSlide(
              offset: _amEnde ? const Offset(0, 2) : Offset.zero,
              duration: const Duration(milliseconds: 220),
              child: FloatingActionButton.extended(
                heroTag: null,
                onPressed: () =>
                    verborgenGeh(context, TresorHoerenScreen(akte)),
                backgroundColor: verborgenGold,
                foregroundColor: const Color(0xFF1A140D),
                icon: const Icon(Icons.headphones),
                label: const Text('Akte anhören'),
              ),
            ),
          ),
        if (!_auf.isCompleted)
          ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _auf.value = 1,
              child: AnimatedBuilder(
                animation: _auf,
                child: _deckel(),
                builder: (_, deckel) {
                  final t = Curves.easeInOutCubic
                      .transform(((_auf.value - 0.3) / 0.7).clamp(0.0, 1.0));
                  return Stack(fit: StackFit.expand, children: [
                    Opacity(
                      opacity: (1 - t * 1.4).clamp(0.0, 1.0),
                      child: TresorFlaechenBild(tresorBild('leder')),
                    ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Transform(
                          alignment: Alignment.centerLeft,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.0009)
                            ..rotateY(t * math.pi / 2),
                          child: deckel,
                        ),
                      ),
                    ),
                  ]);
                },
              ),
            ),
          ),
      ]);
  }

  void _ende(ScrollMetrics m) {
    if (m.axis != Axis.vertical) return;
    final ende = m.maxScrollExtent > 0 && m.extentAfter < 72;
    if (ende != _amEnde) setState(() => _amEnde = ende);
  }

  Widget _deckel() => AspectRatio(
        aspectRatio: 760 / 1347,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LayoutBuilder(
            builder: (_, c) => Stack(fit: StackFit.expand, children: [
              TresorFlaechenBild(tresorBild('mappe')),
              Positioned(
                left: c.maxWidth * 0.24,
                width: c.maxWidth * 0.55,
                top: c.maxHeight * 0.147,
                height: c.maxHeight * 0.143,
                child: Center(
                  child: DefaultTextStyle(
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: const Color(0xFF2B1D06),
                        fontSize: 15,
                        height: 1.2,
                        fontWeight: FontWeight.w700),
                    textAlign: TextAlign.center,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    child:
                        MediaQuery.withNoTextScaling(child: Text(widget.titel)),
                  ),
                ),
              ),
            ]),
          ),
        ),
      );
}
