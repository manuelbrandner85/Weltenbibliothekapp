// Sacred geometry in six steps that build on each other. Tap moves the centre,
// drag changes the size, long press turns by 30 degrees.
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:math' as math;
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';

import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../services/spirit_reading_service.dart';
import '../../../core/storage/unified_storage_service.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../geometry_gaze.dart';
import '../../../widgets/restriction_gate.dart';

class SacredGeometryConstructorScreen extends StatefulWidget {
  const SacredGeometryConstructorScreen({super.key, this.eingebettet = false});

  /// Inside the tabs of "Heilige Geometrie": the buttons of the title bar
  /// stand in a row at the top.
  final bool eingebettet;

  @override
  State<SacredGeometryConstructorScreen> createState() =>
      _SacredGeometryConstructorScreenState();
}

class _SacredGeometryConstructorScreenState
    extends State<SacredGeometryConstructorScreen>
    with TickerProviderStateMixin {
  static const Color _bgDark = Color(0xFF0B090C);

  /// Theme-aware background. Light-Mode liefert helle `context.wb.bgVoid`,
  /// Dark-Mode behält den Original-Ton.
  Color _bg(BuildContext context) {
    final wb = Theme.of(context).extension<WBCinematic>();
    return wb?.bgVoid ?? _bgDark;
  }

  static const Color _primary = Color(0xFF9E38FF); // cyan
  static const Color _accent = Color(0xFF9E38FF); // magenta-violet
  static const Color _gold = Color(0xFFBB85FF);

  // ── State ───────────────────────────────────────────────────────────────
  int _stage = 0; // 0..5
  Offset _center = const Offset(0.5, 0.5); // normiert 0..1
  double _radius = 0.16; // normiert relativ zur kleineren Achse
  double _rotation = 0.0; // in Radians
  final double _reveal = 1.0; // 0..1 — Stroke-Reveal-Animation

  late final AnimationController _glowCtrl;
  late final AnimationController _revealCtrl;
  bool _isMeditation = false;
  final GlobalKey _picture = GlobalKey();

  /// Keys of the closing words, by stage.
  static const List<String> _shapes = [
    'vesica', 'seed', 'egg', 'flower', 'fruit', 'metatron', //
  ];

  static const List<_StageInfo> _stages = [
    _StageInfo(
      name: 'Vesica Piscis',
      tagline: 'Schnittpunkt zweier Welten',
      symbol: '✶',
      mythos:
          'Die Vesica Piscis ("Fischblase") entsteht, wenn zwei gleich große Kreise jeweils durch die Mitte des anderen laufen. In der christlichen Kunst kennt man die Form als Mandorla, den mandelförmigen Rahmen um Christus- und Heiligenbilder. Ihr Verhältnis von Höhe zu Breite ist die Wurzel aus 3; dass Pythagoras sie besonders verehrt habe, wird oft erzählt, ist aber nicht belegt.',
      meditation:
          'Atme tief in die Mandelform zwischen den Kreisen. Stell dir vor: linker Kreis = du, rechter Kreis = die Welt, Schnittfläche = Begegnung. Halte den Blick weich.',
      element: 'Wasser',
    ),
    _StageInfo(
      name: 'Seed of Life',
      tagline: 'Sieben Tage der Schöpfung',
      symbol: '✸',
      mythos:
          'Setzt man um einen Kreis sechs gleich große Kreise, entsteht die Saat des Lebens. In der Esoterik werden die sieben Kreise gern mit den sieben Schöpfungstagen der Bibel verbunden. Das Muster aus sich überschneidenden Kreisen ist alt und kommt in vielen Kulturen als Schmuck vor; der Name "Saat des Lebens" ist dagegen neu.',
      meditation:
          'Zähle beim Atmen jeden der 6 Kreise einzeln. Jeder ist ein Tag, ein Aspekt, ein Bewusstseinszustand. Im siebten — dem Zentrum — bist du.',
      element: 'Äther',
    ),
    _StageInfo(
      name: 'Egg of Life',
      tagline: 'Embryo der Realität',
      symbol: '◐',
      mythos:
          'Das Ei des Lebens zeigt acht Kugeln. Der Esoterik-Autor Drunvalo Melchizedek vergleicht es mit dem frühen Embryo nach drei Zellteilungen, wenn er aus acht Zellen besteht. Das ist ein Bild, mit dem du arbeiten kannst, keine Aussage der Biologie über die DNA.',
      meditation:
          'Lege die Hand aufs Herz. Spüre den ursprünglichen Embryo-Impuls — die erste Teilung die du je vollzogen hast. Aus 1 wurde 2, aus 2 wurde 4, aus 4 wurde 8.',
      element: 'Erde',
    ),
    _StageInfo(
      name: 'Flower of Life',
      tagline: 'Blume aller Möglichkeiten',
      symbol: '❀',
      mythos:
          'Mit 19 Kreisen wird die Saat zur Blume des Lebens. Ein bekanntes Beispiel ist im Osireion von Abydos in Ägypten auf eine Säule gezeichnet; wann das geschah, ist umstritten, vermutlich viel später als der Bau. Leonardo da Vinci hat das Muster in seinen Skizzen untersucht, und auch in Asien kommt es als Schmuck vor. Dass die Blume alle platonischen Körper enthält, ist eine Deutung aus der neueren Esoterik.',
      meditation:
          'Lass den Blick auf die Mitte fallen, ohne scharf zu stellen. Nimm den Rand mit wahr. Nach einer Weile kann das Muster zu flimmern oder zu pulsieren scheinen; das machen die Augen bei feinen, gleichmäßigen Linien. Bleib einfach beim Atmen.',
      element: 'Licht',
    ),
    _StageInfo(
      name: 'Fruit of Life',
      tagline: 'Dreizehn Aspekte der Schöpfung',
      symbol: '❉',
      mythos:
          'Nimmt man aus der Blume des Lebens nur 13 Kreise heraus, entsteht die Frucht des Lebens. Verbindet man ihre 13 Mittelpunkte, entsteht Metatrons Würfel. Manche verbinden die Zahl 13 mit den 13 Eigenschaften der Barmherzigkeit Gottes aus der jüdischen Überlieferung; das ist eine heutige Deutung, kein alter Bezug.',
      meditation:
          'Zähle die 13 Kreise. Frage dich bei jedem: Welcher Lebensbereich ist das? Familie, Arbeit, Geist, Körper, Beziehung… 13 Säulen tragen dein Leben.',
      element: 'Geist',
    ),
    _StageInfo(
      name: 'Metatron\'s Cube',
      tagline: 'Bauplan der platonischen Körper',
      symbol: '✦',
      mythos:
          'Verbindet man jeden der 13 Mittelpunkte der Frucht des Lebens mit jedem anderen, entsteht Metatrons Würfel. Darin lassen sich Umrisse von Würfel, Tetraeder und Oktaeder als flache Bilder finden; für Dodekaeder und Ikosaeder braucht man zusätzliche Punkte. Metatron ist in der jüdischen Überlieferung ein Engel und Schreiber im Himmel. Mit der Akasha-Chronik und mit dieser Zeichnung verbindet ihn erst die moderne Esoterik.',
      meditation:
          'Atme die 5 Elemente: Tetraeder = Feuer, Hexaeder = Erde, Oktaeder = Luft, Dodekaeder = Äther/Universum, Ikosaeder = Wasser. Jeder Zug zeichnet eine andere Form ein.',
      element: 'Alles',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);
    _revealCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _replayReveal();
    _loadLast();
  }

  /// The last saved shape, to bring it back.
  SpiritReading? _last;

  Future<void> _loadLast() async {
    try {
      final userId =
          await UnifiedStorageService().getCurrentUserId() ?? 'anonym';
      final list = await SpiritReadingService.instance
          .getHistory(userId, 'geometry', limit: 1);
      if (mounted && list.isNotEmpty) setState(() => _last = list.first);
    } catch (_) {
      // Without saved shapes there is just no button to bring one back.
    }
  }

  void _restore(SpiritReading r) {
    final m = r.result;
    double num0(String k, double fallback) =>
        (m[k] is num) ? (m[k] as num).toDouble() : fallback;
    final stage = (m['stage'] is int) ? m['stage'] as int : 0;
    setState(() {
      _stage = stage.clamp(0, _stages.length - 1);
      _center = Offset(
        num0('center_x', 0.5).clamp(0.15, 0.85),
        num0('center_y', 0.5).clamp(0.15, 0.85),
      );
      _radius = num0('radius', 0.16).clamp(0.05, 0.32);
      _rotation = num0('rotation', 0);
    });
    _replayReveal();
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    _revealCtrl.dispose();
    super.dispose();
  }

  void _replayReveal() {
    _revealCtrl.forward(from: 0);
  }

  void _setStage(int s) {
    if (s < 0 || s > 5) return;
    HapticFeedback.selectionClick();
    setState(() => _stage = s);
    _replayReveal();
  }

  void _gaze() => openShapeGaze(
        context,
        shape: _shapes[_stage],
        title: _stages[_stage].name,
        source: 'Heilige Geometrie',
        picture: CustomPaint(
          size: const Size.square(260),
          painter: _SacredGeometryPainter(
            stage: _stage,
            center: const Offset(0.5, 0.5),
            radius: 0.16,
            rotation: _rotation,
            reveal: 1,
            glow: 1,
            meditation: true,
            primary: _primary,
            accent: _accent,
            gold: _gold,
          ),
        ),
      );

  void _showInfo() {
    final info = _stages[_stage];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF110E13),
      isScrollControlled: true,
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 32),
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: WBEmojiIcon(info.symbol, size: 70),
            ),
            const SizedBox(height: 8),
            Center(
              child: ShaderMask(
                shaderCallback: (r) => const LinearGradient(
                  colors: [_gold, _accent],
                ).createShader(r),
                child: Text(
                  info.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ),
            Center(
              child: Text(info.tagline,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 14,
                      fontStyle: FontStyle.italic)),
            ),
            const SizedBox(height: 22),
            _chipRow([
              '🜂 ${info.element}',
              'Stufe ${_stage + 1}/6',
              info.name == 'Metatron\'s Cube' ? '★ Vollendung' : '↑ Weiter',
            ]),
            const SizedBox(height: 22),
            shapeForYou(_shapes[_stage], 'Heilige Geometrie'),
            const SizedBox(height: 22),
            _sectionLabel('Mythos'),
            const SizedBox(height: 8),
            SelectableText(info.mythos,
                style: const TextStyle(
                    color: Colors.white, fontSize: 14, height: 1.6)),
            const SizedBox(height: 22),
            _sectionLabel('Meditation'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: _accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _accent.withValues(alpha: 0.3)),
              ),
              child: SelectableText(info.meditation,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.6,
                      fontStyle: FontStyle.italic)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chipRow(List<String> chips) => Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: chips
            .map((c) => Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: _primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _primary.withValues(alpha: 0.4)),
                  ),
                  child: Text(c,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                ))
            .toList(),
      );

  Widget _sectionLabel(String t) => Text(t,
      style: const TextStyle(
          color: _gold,
          fontSize: 14,
          letterSpacing: 0,
          fontWeight: FontWeight.w700));

  Future<void> _saveSnapshot() async {
    final info = _stages[_stage];
    final username = UnifiedStorageService().getUsername('energie');
    final userId = await UnifiedStorageService().getCurrentUserId() ?? 'anonym';
    final saved = await SpiritReadingService.instance.save(
      userId: userId,
      username: username,
      tool: 'geometry',
      summary: '${info.symbol} ${info.name}',
      result: {
        'stage': _stage,
        'stage_name': info.name,
        'center_x': _center.dx,
        'center_y': _center.dy,
        'radius': _radius,
        'rotation': _rotation,
        'element': info.element,
      },
    );
    if (!mounted) return;
    final ok = saved != null;
    if (ok) setState(() => _last = saved);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok
          ? '${info.name} gespeichert'
          : 'Das Speichern hat nicht geklappt. Versuch es noch einmal.'),
      backgroundColor: ok ? _primary : Colors.redAccent,
      duration: const Duration(seconds: 3),
    ));
  }

  void _toggleMeditation() {
    HapticFeedback.mediumImpact();
    setState(() => _isMeditation = !_isMeditation);
  }

  void _handleCanvasTap(TapDownDetails details, Size canvasSize) {
    HapticFeedback.selectionClick();
    setState(() {
      _center = Offset(
        (details.localPosition.dx / canvasSize.width).clamp(0.15, 0.85),
        (details.localPosition.dy / canvasSize.height).clamp(0.15, 0.85),
      );
    });
  }

  void _handleCanvasPan(DragUpdateDetails details, Size canvasSize) {
    final delta = details.delta.dx + details.delta.dy;
    setState(() {
      _radius = (_radius + delta / 1200).clamp(0.05, 0.32);
    });
  }

  void _handleLongPress() {
    HapticFeedback.heavyImpact();
    setState(() {
      _rotation += math.pi / 6; // 30°
    });
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  List<Widget> _actions() {
    final info = _stages[_stage];
    return [
          IconButton(
            icon: const Icon(Icons.share_rounded, color: Colors.white),
            tooltip: 'Bild speichern oder teilen',
            onPressed: () => shareShape(context, _picture, info.name),
          ),
          IconButton(
            icon: const Icon(Icons.info_outline_rounded, color: Colors.white),
            tooltip: 'Bedeutung',
            onPressed: _showInfo,
          ),
          IconButton(
            icon: Icon(
                _isMeditation
                    ? Icons.self_improvement_rounded
                    : Icons.brightness_4_rounded,
                color: _gold),
            tooltip:
                _isMeditation ? 'Konstruktion zeigen' : 'Meditations-Modus',
            onPressed: _toggleMeditation,
          ),
    ];
  }

  Widget _openPage(BuildContext context) {
    final info = _stages[_stage];

    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg(context),
      extendBodyBehindAppBar: !widget.eingebettet,
      appBar: widget.eingebettet
          ? null
          : WBGlassAppBar(
              world: WBWorld.energie,
              title: 'Geometrie-Konstruktor',
              actions: _actions(),
            ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Layer 1: Radial-Nebula-BG
          Container(
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: RadialGradient(
                center: Alignment(_center.dx * 2 - 1, _center.dy * 2 - 1),
                radius: 1.4,
                colors: [
                  _accent.withValues(alpha: 0.25),
                  const Color(0xFF19151C).withValues(alpha: 0.5),
                  _bg(context),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),

          // Layer 2: CineOrbs hinter dem Canvas (subtil)

          // Layer 3: Ambient particles
          const IgnorePointer(
              child: WBAmbientParticles(world: WBWorld.energie, count: 36)),

          // Layer 4: Interaktiver Canvas
          SafeArea(
            child: Column(
              children: [
                if (widget.eingebettet)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                        mainAxisSize: MainAxisSize.min, children: _actions()),
                  )
                else
                  const SizedBox(height: 8),
                // Tagline-Karte
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: WBBoxDecoration(
                          world: WBWorld.energie,
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.1)),
                        ),
                        child: Row(
                          children: [
                            WBEmojiIcon(info.symbol, size: 28),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(info.name,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.5)),
                                  Text(info.tagline,
                                      style: TextStyle(
                                          color: Colors.white
                                              .withValues(alpha: 0.65),
                                          fontSize: 14,
                                          fontStyle: FontStyle.italic)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: WBBoxDecoration(
                                world: WBWorld.energie,
                                color: _gold.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: _gold.withValues(alpha: 0.4)),
                              ),
                              child: Text('${_stage + 1}/6',
                                  style: const TextStyle(
                                      color: _gold,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Canvas (Square)
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: LayoutBuilder(
                          builder: (_, constraints) {
                            final size = Size(
                                constraints.maxWidth, constraints.maxHeight);
                            return GestureDetector(
                              onTapDown: (d) => _handleCanvasTap(d, size),
                              onPanUpdate: (d) => _handleCanvasPan(d, size),
                              onLongPress: _handleLongPress,
                              child: RepaintBoundary(
                                key: _picture,
                                child: ColoredBox(
                                  color: _bg(context),
                                  child: Stack(children: [
                                    const Positioned.fill(
                                        child: WBBoard.slate()),
                                    // Geometrie selbst
                                    AnimatedBuilder(
                                      animation: Listenable.merge(
                                          [_glowCtrl, _revealCtrl]),
                                      builder: (_, __) => CustomPaint(
                                        painter: _SacredGeometryPainter(
                                          stage: _stage,
                                          center: _center,
                                          radius: _radius,
                                          rotation: _rotation,
                                          reveal: _revealCtrl.value,
                                          glow: _glowCtrl.value,
                                          meditation: _isMeditation,
                                          primary: _primary,
                                          accent: _accent,
                                          gold: _gold,
                                        ),
                                        size: size,
                                      ),
                                    ),
                                  ]),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),

                // Stage-Stepper + Aktionen
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
                        decoration: WBBoxDecoration(
                          world: WBWorld.energie,
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.08)),
                        ),
                        child: Column(
                          children: [
                            // Stage-Auswahl als horizontale Pills
                            SizedBox(
                              height: 46,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: _stages.length,
                                itemBuilder: (_, i) {
                                  final sel = i == _stage;
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4),
                                    child: GestureDetector(
                                      onTap: () => _setStage(i),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 250),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 6),
                                        decoration: WBBoxDecoration(
                                          world: WBWorld.energie,
                                          gradient: sel
                                              ? LinearGradient(
                                                  colors: [_primary, _accent])
                                              : null,
                                          color: sel
                                              ? null
                                              : Colors.white
                                                  .withValues(alpha: 0.05),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                              color: sel
                                                  ? Colors.transparent
                                                  : Colors.white12),
                                        ),
                                        child: Row(children: [
                                          WBEmojiIcon(_stages[i].symbol,
                                              size: 14),
                                          const SizedBox(width: 6),
                                          Text(_stages[i].name,
                                              style: TextStyle(
                                                  color: sel
                                                      ? Colors.white
                                                      : Colors.white60,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 0.5)),
                                        ]),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Tippen: verschieben · Ziehen: Größe · Lange drücken: drehen',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.white60, fontSize: 14),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: _gaze,
                                child:
                                    const Text('2 Minuten schauen und atmen'),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _replayReveal,
                                    icon: const Icon(Icons.replay_rounded,
                                        size: 16),
                                    label: const Text('Animation'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white70,
                                      side: BorderSide(
                                          color:
                                              _primary.withValues(alpha: 0.5)),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: _saveSnapshot,
                                    icon: const Icon(
                                        Icons.bookmark_added_rounded,
                                        size: 16),
                                    label: const Text('Speichern'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _accent,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_last case final last?)
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                    foregroundColor: Colors.white70,
                                    minimumSize: const Size(0, 44)),
                                onPressed: () => _restore(last),
                                icon: const Icon(Icons.history_rounded,
                                    size: 18),
                                label: Text(
                                    'Gespeicherte Form laden: '
                                    '${last.result['stage_name'] ?? 'Form'}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Layer 5: Vignette
          const IgnorePointer(child: WBVignette()),
        ],
      ),
    );
  }
}

class _StageInfo {
  final String name;
  final String tagline;
  final String symbol;
  final String mythos;
  final String meditation;
  final String element;
  const _StageInfo({
    required this.name,
    required this.tagline,
    required this.symbol,
    required this.mythos,
    required this.meditation,
    required this.element,
  });
}

// ── PAINTER: Sacred Geometry ────────────────────────────────────────────────
class _SacredGeometryPainter extends CustomPainter {
  final int stage;
  final Offset center;
  final double radius; // normiert
  final double rotation;
  final double reveal; // 0..1
  final double glow; // 0..1 für puls
  final bool meditation;
  final Color primary, accent, gold;

  _SacredGeometryPainter({
    required this.stage,
    required this.center,
    required this.radius,
    required this.rotation,
    required this.reveal,
    required this.glow,
    required this.meditation,
    required this.primary,
    required this.accent,
    required this.gold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(center.dx * size.width, center.dy * size.height);
    final r = radius * math.min(size.width, size.height);

    // Sammle alle Zentren für die aktuelle Stufe
    final centers = _collectCenters(c, r);

    // Berechne wie viele Kreise gerade gemalt werden sollen (Stroke-Reveal-Animation)
    final visibleCount = (centers.length * reveal).ceil();

    Path turned(Path p) =>
        p.shift(-c).transform(Matrix4.rotationZ(rotation).storage).shift(c);
    final rings = Path();
    for (int i = 0; i < visibleCount && i < centers.length; i++) {
      rings.addOval(Rect.fromCircle(center: centers[i], radius: r));
    }

    // Stage 5: Metatron's Cube — Linien zwischen allen Zentren
    if (stage == 5 && reveal > 0.4) {
      final lineProgress = ((reveal - 0.4) / 0.6).clamp(0.0, 1.0);
      final connections = <Offset>[];
      for (int i = 0; i < centers.length; i++) {
        for (int j = i + 1; j < centers.length; j++) {
          connections.add(centers[i]);
          connections.add(centers[j]);
        }
      }
      final lineCount = (connections.length / 2 * lineProgress).floor() * 2;
      final lines = Path();
      for (int i = 0; i + 1 < connections.length && i < lineCount; i += 2) {
        lines
          ..moveTo(connections[i].dx, connections[i].dy)
          ..lineTo(connections[i + 1].dx, connections[i + 1].dy);
      }
      craftRod(canvas, turned(lines), 2);
    }
    craftRod(canvas, turned(rings), 3.5);

    // Brass pins in the middle of each ring.
    if (!meditation) {
      final pins = Path();
      for (int i = 0; i < visibleCount && i < centers.length; i++) {
        pins
          ..moveTo(centers[i].dx, centers[i].dy)
          ..lineTo(centers[i].dx + 0.1, centers[i].dy);
      }
      craftRod(canvas, turned(pins), 7);
    }
  }

  // Liefert die Zentren aller Kreise für die aktuelle Stufe.
  // Reihenfolge ist die Construction-Order (für Stroke-Reveal-Animation).
  List<Offset> _collectCenters(Offset c, double r) {
    final out = <Offset>[c];

    if (stage == 0) {
      // Vesica Piscis: 1 zentraler + 1 verschoben
      out.add(Offset(c.dx + r, c.dy));
    } else if (stage >= 1) {
      // Seed of Life (und höher): zentraler Kreis + 6 ringsherum auf Hexagon-Positionen
      for (int i = 0; i < 6; i++) {
        final angle = i * math.pi / 3;
        out.add(Offset(c.dx + r * math.cos(angle), c.dy + r * math.sin(angle)));
      }
    }
    if (stage == 2) {
      // Egg: 8 Kreise (1 + 7)
      out.add(Offset(c.dx, c.dy + r * 2));
    }
    if (stage >= 3) {
      // Flower of Life: weitere 12 äußere Kreise (insgesamt 19)
      for (int i = 0; i < 6; i++) {
        final angle = i * math.pi / 3 + math.pi / 6;
        out.add(Offset(
          c.dx + r * math.sqrt(3) * math.cos(angle),
          c.dy + r * math.sqrt(3) * math.sin(angle),
        ));
      }
      for (int i = 0; i < 6; i++) {
        final angle = i * math.pi / 3;
        out.add(Offset(
          c.dx + r * 2 * math.cos(angle),
          c.dy + r * 2 * math.sin(angle),
        ));
      }
    }
    if (stage >= 4) {
      // Fruit of Life: nur die 13 zentralen behalten (entferne die 6 äußersten und Vesica-Partner)
      // Reset: 1 zentral + 6 inner + 6 hex-pos = 13
      out.clear();
      out.add(c);
      for (int i = 0; i < 6; i++) {
        final angle = i * math.pi / 3;
        out.add(Offset(c.dx + r * math.cos(angle), c.dy + r * math.sin(angle)));
      }
      for (int i = 0; i < 6; i++) {
        final angle = i * math.pi / 3;
        out.add(Offset(
          c.dx + r * 2 * math.cos(angle),
          c.dy + r * 2 * math.sin(angle),
        ));
      }
    }
    // stage 5 nutzt dieselben 13 Zentren, nur mit Linien verbunden
    return out;
  }

  @override
  bool shouldRepaint(_SacredGeometryPainter old) =>
      old.stage != stage ||
      old.center != center ||
      old.radius != radius ||
      old.rotation != rotation ||
      old.reveal != reveal ||
      old.glow != glow ||
      old.meditation != meditation;
}

// ── PAINTER: Subtle CineOrbs ────────────────────────────────────────────────
