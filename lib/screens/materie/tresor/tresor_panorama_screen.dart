// Looking around an archive room: a wide photo to swipe through, with
// glowing marks on the shelves that open their files. Also the progress of a
// person per room: what is read, solved, investigated and still open.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_ermitteln.dart';
import '../../../data/tresor/tresor_interaktiv.dart';
import '../../../data/tresor/tresor_look.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../services/tresor_ermittler_service.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/cinematic/wb_remote_asset.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'tresor_bausteine.dart';
import 'tresor_ermitteln_screen.dart';
import 'tresor_ermittler_bausteine.dart';
import 'tresor_faelle_screen.dart';
import 'tresor_raum.dart';
import 'tresor_screen.dart';

/// Places for a room photo that is not a panorama: the plan of the wide
/// photos does not fit there, so the names stay general.
const _ohnePanorama = [
  TresorRegalPunkt(0.14, 0.42, 'Regal links'),
  TresorRegalPunkt(0.14, 0.66, 'Regal links, unten'),
  TresorRegalPunkt(0.5, 0.7, 'Tisch in der Mitte'),
  TresorRegalPunkt(0.86, 0.5, 'Regal rechts'),
];

class TresorPanoramaScreen extends StatefulWidget {
  const TresorPanoramaScreen(this.raum,
      {super.key, this.service, this.vorschau = false, this.stand});
  final TresorGruppe raum;
  final TresorService? service;
  final bool vorschau;
  final TresorFortschritt? stand;

  @override
  State<TresorPanoramaScreen> createState() => _TresorPanoramaScreenState();
}

class _TresorPanoramaScreenState extends State<TresorPanoramaScreen>
    with SingleTickerProviderStateMixin {
  ui.Image? _bild;
  bool _panorama = false;
  bool _fehlt = false;
  final _scroll = ScrollController();
  late final AnimationController _puls = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1800));
  bool _hinweis = true;

  String get _key => tresorRaum(widget.raum.rubrik);

  @override
  void initState() {
    super.initState();
    if (!widget.vorschau) unawaited(_puls.repeat(reverse: true));
    unawaited(_laden());
    _scroll.addListener(() {
      if (_hinweis && _scroll.offset > 24) setState(() => _hinweis = false);
    });
  }

  @override
  void dispose() {
    _puls.dispose();
    _scroll.dispose();
    _bild?.dispose();
    super.dispose();
  }

  Future<void> _laden() async {
    ui.Image? bild;
    var panorama = false;
    try {
      // A slow line gets the smaller photo of the room instead.
      bild = await WBRemoteAsset.image(tresorPanoramaBild(_key))
          .timeout(const Duration(seconds: 20));
      panorama = true;
    } catch (_) {
      try {
        bild = await WBRemoteAsset.image(tresorRaumBild(widget.raum.rubrik));
      } catch (_) {
        bild = null;
      }
    }
    if (!mounted) {
      bild?.dispose();
      return;
    }
    setState(() {
      _bild = bild;
      _panorama = panorama;
      _fehlt = bild == null;
    });
    // Start in the middle of the room, as if one just stepped in.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent * 0.3);
      }
    });
  }

  void _regal(TresorRegalPunkt p, List<TresorAkte> akten) {
    unawaited(showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.92,
        builder: (context, scroll) => TresorWand(
          child: ListView(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Text(p.name,
                  style: verborgenName.copyWith(
                      color: verborgenGold, fontSize: 18)),
              const SizedBox(height: 4),
              Text(
                  akten.length == 1
                      ? '1 Akte liegt hier.'
                      : '${akten.length} Akten liegen hier.',
                  style: verborgenSub),
              const SizedBox(height: 8),
              for (final a in akten)
                TresorAkteZeile(a,
                    gelesen: (widget.stand ??
                            (widget.service ?? TresorService.instance)
                                .fortschritt
                                .value)
                        .gelesen
                        .contains(a.id),
                    onTap: () => verborgenGeh(
                        context,
                        TresorAkteScreen(a,
                            service: widget.service,
                            vorschau: widget.vorschau))),
            ],
          ),
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final bild = _bild;
    final punkte = _panorama ? tresorRaumPunkte(_key) : _ohnePanorama;
    final regale = tresorAufRegale(widget.raum.eintraege, punkte.length);
    return Scaffold(
      backgroundColor: const Color(0xFF0B0806),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: const Color(0x66000000),
        foregroundColor: const Color(0xFFF6DE96),
        elevation: 0,
        title: Text(widget.raum.rubrik),
      ),
      body: _fehlt
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: TresorHinweis(
                    'Das Bild des Raums lässt sich gerade nicht laden. Bitte '
                    'prüfe dein Internet.'),
              ),
            )
          : bild == null
              ? tresorLaden
              : LayoutBuilder(builder: (context, c) {
                  final hoehe = c.maxHeight;
                  final seite = bild.width / bild.height;
                  final breite = math.max(hoehe * seite, c.maxWidth);
                  return Stack(children: [
                    SingleChildScrollView(
                      controller: _scroll,
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: SizedBox(
                        width: breite,
                        height: hoehe,
                        child: Stack(children: [
                          Positioned.fill(
                            child: Semantics(
                              image: true,
                              label: 'Archivraum ${widget.raum.rubrik}',
                              child: RawImage(
                                  image: bild,
                                  fit: BoxFit.cover,
                                  filterQuality: FilterQuality.medium),
                            ),
                          ),
                          // A soft vignette, like a room lit by lamps.
                          const Positioned.fill(
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: RadialGradient(
                                    radius: 1.1,
                                    colors: [
                                      Color(0x00000000),
                                      Color(0x99000000)
                                    ],
                                    stops: [0.55, 1],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          for (var i = 0; i < punkte.length; i++)
                            if (regale[i].isNotEmpty)
                              Positioned(
                                left: breite * punkte[i].x - 70,
                                top: hoehe * punkte[i].y - 26,
                                width: 140,
                                child: _Marke(
                                    punkt: punkte[i],
                                    anzahl: regale[i].length,
                                    puls: _puls,
                                    onTap: () => _regal(punkte[i], regale[i])),
                              ),
                        ]),
                      ),
                    ),
                    if (_hinweis)
                      const Positioned(
                        left: 0,
                        right: 0,
                        bottom: 28,
                        child: IgnorePointer(
                          child: Center(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Color(0xCC000000),
                                borderRadius:
                                    BorderRadius.all(Radius.circular(24)),
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.touch_app,
                                          color: verborgenGold),
                                      SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                            'Wische, um dich umzusehen. '
                                            'Tipp auf ein Licht.',
                                            style: verborgenText),
                                      ),
                                    ]),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ]);
                }),
    );
  }
}

/// A warm light on a shelf with its name and the number of files.
class _Marke extends StatelessWidget {
  const _Marke(
      {required this.punkt,
      required this.anzahl,
      required this.puls,
      required this.onTap});
  final TresorRegalPunkt punkt;
  final int anzahl;
  final Animation<double> puls;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: '${punkt.name}: $anzahl Akten',
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            AnimatedBuilder(
              animation: puls,
              builder: (_, __) {
                final t = puls.value;
                return Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      const Color(0xFFFFE7A3).withValues(alpha: 0.95),
                      const Color(0xFFE7B045)
                          .withValues(alpha: 0.55 + 0.25 * t),
                      const Color(0x00E7B045),
                    ], stops: const [
                      0.18,
                      0.42,
                      1
                    ]),
                  ),
                  child: Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF2A1A08),
                      border: Border.all(
                          color: const Color(0xFFF6DE96), width: 1.5),
                    ),
                    child: Text('$anzahl',
                        style: const TextStyle(
                            color: Color(0xFFF6DE96),
                            fontSize: 12,
                            fontWeight: FontWeight.w800)),
                  ),
                );
              },
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xD9120D08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0x99EBBE3A)),
              ),
              child: Text(punkt.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Color(0xFFF6DE96),
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
      );
}

// ── Progress per room ────────────────────────────────────────────────────

/// Three figures and a bar: read, solved, investigated in one room.
class TresorRaumStandKarte extends StatelessWidget {
  const TresorRaumStandKarte(this.stand,
      {super.key, this.onOffen, this.titel = 'Dein Stand in diesem Raum'});
  final TresorRaumStand stand;

  /// Heading of the card.
  final String titel;

  /// Opens what is still open.
  final VoidCallback? onOffen;

  Widget _zahl(String zahl, String text) => Expanded(
        child: Column(children: [
          Text(zahl,
              style:
                  verborgenName.copyWith(color: verborgenGold, fontSize: 20)),
          Text(text,
              textAlign: TextAlign.center,
              style: verborgenSub.copyWith(fontSize: 13)),
        ]),
      );

  @override
  Widget build(BuildContext context) => WBPanel(
        world: WBWorld.materie,
        child: SizedBox(
          width: double.infinity,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.insights, color: verborgenGold, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(titel, style: verborgenName.copyWith(fontSize: 15)),
              ),
              Text('${(stand.anteil * 100).round()} %',
                  style: verborgenName.copyWith(color: verborgenGold)),
            ]),
            const SizedBox(height: 10),
            Semantics(
              label: 'Fortschritt im Raum',
              value: '${(stand.anteil * 100).round()} Prozent',
              child: LinearProgressIndicator(
                value: stand.anteil,
                minHeight: 6,
                color: verborgenGold,
                backgroundColor: const Color(0x22FFFFFF),
              ),
            ),
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _zahl('${stand.gelesen}/${stand.akten}', 'Akten gelesen'),
              _zahl('${stand.geloest}/${stand.faelle}', 'Fälle gelöst'),
              _zahl('${stand.ermittelt}/${stand.akten}', 'Selbst ermittelt'),
            ]),
            if (onOffen != null) ...[
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onOffen,
                  icon: Icon(
                      stand.fertig ? Icons.military_tech : Icons.flag_outlined,
                      size: 18),
                  label: Text(
                      stand.fertig ? 'Alles erledigt' : 'Was noch offen ist'),
                ),
              ),
            ],
          ]),
        ),
      );
}

/// The head of a room: look around, the progress and what is still open.
class TresorRaumErmittler extends StatefulWidget {
  const TresorRaumErmittler(this.raum,
      {super.key,
      this.service,
      this.ermittler,
      this.vorschau = false,
      this.stand,
      this.faelle});
  final TresorGruppe raum;
  final TresorService? service;
  final TresorErmittlerService? ermittler;
  final bool vorschau;
  final TresorFortschritt? stand;
  final List<TresorFall>? faelle;

  @override
  State<TresorRaumErmittler> createState() => _TresorRaumErmittlerState();
}

class _TresorRaumErmittlerState extends State<TresorRaumErmittler> {
  List<TresorFall> _faelle = const [];

  @override
  void initState() {
    super.initState();
    final fest = widget.faelle;
    if (fest != null) {
      _faelle = fest;
    } else if (!widget.vorschau) {
      unawaited((widget.ermittler ?? TresorErmittlerService.instance)
          .faelle()
          .then((f) {
        if (mounted) setState(() => _faelle = f);
      }, onError: (Object _) {}));
    }
  }

  Widget _inhalt(TresorFortschritt stand) {
    final r = widget.raum;
    final s = tresorRaumStand(r.eintraege, stand, faelle: _faelle);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TresorGoldKnopf(Icons.explore, 'Im Raum umsehen',
          onTap: () => verborgenGeh(
              context,
              TresorPanoramaScreen(r,
                  service: widget.service,
                  vorschau: widget.vorschau,
                  stand: widget.stand))),
      const SizedBox(height: 12),
      TresorRaumStandKarte(s,
          onOffen: () => verborgenGeh(
              context,
              TresorOffenScreen(r,
                  stand: s,
                  service: widget.service,
                  ermittler: widget.ermittler))),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final fest = widget.stand;
    if (fest != null || widget.vorschau) {
      return _inhalt(fest ?? const TresorFortschritt());
    }
    return ValueListenableBuilder<TresorFortschritt>(
      valueListenable: (widget.service ?? TresorService.instance).fortschritt,
      builder: (_, stand, __) => _inhalt(stand),
    );
  }
}

/// What is still open in one room.
class TresorOffenScreen extends StatelessWidget {
  const TresorOffenScreen(this.raum,
      {super.key, required this.stand, this.service, this.ermittler});
  final TresorGruppe raum;
  final TresorRaumStand stand;
  final TresorService? service;
  final TresorErmittlerService? ermittler;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.materie,
        title: 'Offen: ${raum.rubrik}',
        grund: tresorGrund,
        children: [
          TresorRaumStandKarte(stand),
          if (stand.fertig)
            const TresorHinweis(
                'In diesem Raum ist alles gelesen, gelöst und ermittelt.',
                icon: Icons.military_tech),
          if (stand.offeneFaelle.isNotEmpty) ...[
            TresorTitel('Fälle zu lösen (${stand.offeneFaelle.length})'),
            for (final f in stand.offeneFaelle)
              VerborgenZeile(
                titel: f.titel,
                satz: '${f.schritte.length} Fragen · bis zu ${f.punkte} Punkte',
                onTap: () => verborgenGeh(
                    context,
                    TresorFallScreen(f,
                        akten: raum.eintraege, service: service)),
              ),
          ],
          if (stand.offeneAkten.isNotEmpty) ...[
            TresorTitel('Noch nicht gelesen (${stand.offeneAkten.length})'),
            for (final a in stand.offeneAkten)
              TresorAkteZeile(a,
                  onTap: () => verborgenGeh(
                      context, TresorAkteScreen(a, service: service))),
          ],
          if (stand.nichtErmittelt.isNotEmpty) ...[
            TresorTitel(
                'Noch nicht selbst ermittelt (${stand.nichtErmittelt.length})'),
            for (final a in stand.nichtErmittelt)
              VerborgenZeile(
                titel: a.titel,
                satz: 'Spuren aufdecken und selbst urteilen',
                onTap: () => verborgenGeh(
                    context,
                    TresorErmittelnScreen(a,
                        service: service, ermittler: ermittler)),
              ),
          ],
          const SizedBox(height: 24),
        ],
      );
}

/// Progress over all rooms of the archive.
class TresorFortschrittScreen extends StatefulWidget {
  const TresorFortschrittScreen(
      {super.key,
      required this.akten,
      this.service,
      this.ermittler,
      this.stand,
      this.faelle});
  final List<TresorAkte> akten;
  final TresorService? service;
  final TresorErmittlerService? ermittler;
  final TresorFortschritt? stand;
  final List<TresorFall>? faelle;

  @override
  State<TresorFortschrittScreen> createState() =>
      _TresorFortschrittScreenState();
}

class _TresorFortschrittScreenState extends State<TresorFortschrittScreen> {
  List<TresorFall> _faelle = const [];

  @override
  void initState() {
    super.initState();
    final fest = widget.faelle;
    if (fest != null) {
      _faelle = fest;
    } else {
      unawaited((widget.ermittler ?? TresorErmittlerService.instance)
          .faelle()
          .then((f) {
        if (mounted) setState(() => _faelle = f);
      }, onError: (Object _) {}));
    }
  }

  Widget _liste(TresorFortschritt stand) {
    final gruppen = tresorGruppen(widget.akten);
    final gesamt = tresorRaumStand(widget.akten, stand, faelle: _faelle);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TresorRaumStandKarte(gesamt, titel: 'Dein Stand im ganzen Tresor'),
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
            'Rang: ${tresorRangFuer(stand.punkte).name} · ${stand.punkte} Punkte',
            style: verborgenSub),
      ),
      const TresorTitel('Nach Räumen'),
      for (final g in gruppen) _raum(g, stand),
    ]);
  }

  Widget _raum(TresorGruppe g, TresorFortschritt stand) {
    final s = tresorRaumStand(g.eintraege, stand, faelle: _faelle);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        label: '${g.rubrik}: ${(s.anteil * 100).round()} Prozent',
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => verborgenGeh(
              context,
              TresorRaumScreen(g,
                  service: widget.service, stand: widget.stand)),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xB3120D08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x55EBBE3A)),
            ),
            child: Row(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                    width: 74,
                    height: 52,
                    child: TresorFlaechenBild(tresorRaumBild(g.rubrik))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(g.rubrik,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: verborgenName.copyWith(fontSize: 15)),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: s.anteil,
                        minHeight: 5,
                        color: verborgenGold,
                        backgroundColor: const Color(0x22FFFFFF),
                      ),
                      const SizedBox(height: 4),
                      Text(
                          'Gelesen ${s.gelesen}/${s.akten} · Fälle ${s.geloest}/${s.faelle} · '
                          'Ermittelt ${s.ermittelt}/${s.akten}',
                          style: verborgenSub.copyWith(fontSize: 12.5)),
                    ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fest = widget.stand;
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Ermittler-Fortschritt',
      grund: tresorGrund,
      children: [
        const Text(
            'Was du in jedem Raum gelesen, gelöst und selbst ermittelt hast. '
            'Tipp auf einen Raum, um weiterzumachen.',
            style: verborgenSub),
        const SizedBox(height: 12),
        if (fest != null)
          _liste(fest)
        else
          ValueListenableBuilder<TresorFortschritt>(
            valueListenable:
                (widget.service ?? TresorService.instance).fortschritt,
            builder: (_, stand, __) => _liste(stand),
          ),
        const SizedBox(height: 24),
      ],
    );
  }
}
