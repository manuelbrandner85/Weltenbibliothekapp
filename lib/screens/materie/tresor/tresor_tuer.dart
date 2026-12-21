// The vault door. Four layers cut from one photo: the wall with its round
// opening, the door, the wheel and the archive behind it. The wheel turns,
// the door swings towards the viewer, then the view moves into the archive.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../data/tresor/tresor_look.dart';
import '../../../services/tresor_ton.dart';
import '../../../widgets/cinematic/wb_remote_asset.dart';

// Places inside the photo, in its own pixels.
const _breite = 1088.0;
const _hoehe = 1920.0;
const _blatt = Rect.fromLTWH(76, 491, 940, 940);
const _rad = Rect.fromLTWH(251, 675, 600, 600);

class TresorTuer extends StatefulWidget {
  const TresorTuer({super.key, required this.onFertig, this.stand});

  /// The view stands in the archive, or the person skipped the door.
  final VoidCallback onFertig;

  /// Fixed moment between 0 and 1 for preview pictures.
  final double? stand;

  @override
  State<TresorTuer> createState() => _TresorTuerState();
}

class _TresorTuerState extends State<TresorTuer>
    with SingleTickerProviderStateMixin {
  late final _lauf = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 4200));
  Map<String, ImageProvider>? _bilder;
  bool _fertig = false;
  bool _tuerTon = false;

  static const _namen = ['raum', 'tuer_wand', 'tuer_blatt', 'tuer_rad'];

  @override
  void initState() {
    super.initState();
    _lauf
      ..addListener(() {
        if (!_tuerTon && _lauf.value > 0.38) {
          _tuerTon = true;
          unawaited(TresorTonService.instance.spiele(TresorTon.tuer));
        }
      })
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) _ende();
      });
    unawaited(_laden());
  }

  Future<void> _laden() async {
    try {
      final daten = await Future.wait([
        for (final n in _namen) WBRemoteAsset.bytes(tresorBild(n)),
      ]).timeout(const Duration(seconds: 6));
      if (!mounted) return;
      final bilder = <String, ImageProvider>{
        for (var i = 0; i < _namen.length; i++)
          _namen[i]: MemoryImage(daten[i]),
      };
      await Future.wait(
          [for (final b in bilder.values) precacheImage(b, context)]);
      if (!mounted || _fertig) return;
      setState(() => _bilder = bilder);
      if (widget.stand != null) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        // A calm still of the open door instead of the movement.
        _tuerTon = true;
        _lauf.value = 0.74;
        Timer(const Duration(milliseconds: 900), _ende);
        return;
      }
      unawaited(TresorTonService.instance.spiele(TresorTon.rad));
      unawaited(_lauf.forward());
    } catch (_) {
      // Without the photos (offline) the archive opens at once.
      _ende();
    }
  }

  void _ende() {
    if (_fertig || !mounted) return;
    _fertig = true;
    widget.onFertig();
  }

  void _ueberspringen() {
    unawaited(TresorTonService.instance.stopp());
    _ende();
  }

  @override
  void dispose() {
    _lauf.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bilder = _bilder;
    return Semantics(
      label: 'Die Tresortür öffnet sich',
      child: Material(
        color: const Color(0xFF0B0A09),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _ueberspringen,
          child: Stack(fit: StackFit.expand, children: [
            if (bilder == null)
              const Center(
                  child: CircularProgressIndicator(color: Color(0xFFE7C15A)))
            else
              ExcludeSemantics(
                child: AnimatedBuilder(
                  animation: _lauf,
                  builder: (_, __) =>
                      _buehne(bilder, widget.stand ?? _lauf.value),
                ),
              ),
            Align(
              alignment: Alignment.bottomRight,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextButton(
                    onPressed: _ueberspringen,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      backgroundColor: const Color(0x99000000),
                      foregroundColor: const Color(0xFFF6DE96),
                    ),
                    child: const Text('Überspringen'),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  double _teil(double t, double von, double bis, Curve kurve) =>
      kurve.transform(((t - von) / (bis - von)).clamp(0.0, 1.0));

  Widget _buehne(Map<String, ImageProvider> b, double t) {
    final rad = _teil(t, 0.03, 0.38, Curves.easeInOutCubic);
    final auf = _teil(t, 0.38, 0.76, Curves.easeInOutSine);
    final rein = _teil(t, 0.72, 1, Curves.easeInCubic);
    return Transform.scale(
      scale: 1 + rein * 1.5,
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: _breite,
          height: _hoehe,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Image(image: b['raum']!, fit: BoxFit.cover)),
            // The archive lies in the dark until the door lets light in.
            Positioned.fill(
              child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.7 * (1 - auf))),
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 1 - _teil(t, 0.86, 1, Curves.easeIn),
                child: Image(image: b['tuer_wand']!, fit: BoxFit.cover),
              ),
            ),
            if (rein < 0.9)
              Positioned.fromRect(
                rect: _blatt,
                child: Opacity(
                  opacity: 1 - _teil(t, 0.84, 0.96, Curves.easeIn),
                  child: _tuer(b, rad, auf),
                ),
              ),
          ]),
        ),
      ),
    );
  }

  /// The door on its hinge at the left. Copies behind it give it the
  /// thickness of a real vault door.
  Widget _tuer(Map<String, ImageProvider> b, double rad, double auf) {
    final winkel = auf * 87 * math.pi / 180;
    Matrix4 lage(double tiefe) => Matrix4.identity()
      ..setEntry(3, 2, 0.00042)
      ..rotateY(winkel)
      ..multiply(Matrix4.translationValues(0, 0, tiefe));
    return Stack(clipBehavior: Clip.none, children: [
      if (auf > 0)
        for (var z = 84.0; z > 0; z -= 7)
          Positioned.fill(
            child: Transform(
              transform: lage(z),
              alignment: Alignment.centerLeft,
              child: Image(
                image: b['tuer_blatt']!,
                color: Color.lerp(
                    const Color(0xFF8C6A2C), const Color(0xFF3A2C12), z / 84),
                colorBlendMode: BlendMode.srcATop,
              ),
            ),
          ),
      Positioned.fill(
        child: Transform(
          transform: lage(0),
          alignment: Alignment.centerLeft,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Image(image: b['tuer_blatt']!)),
            Positioned.fromRect(
              rect: _rad.shift(-_blatt.topLeft),
              child: Transform.rotate(
                angle: rad * 1.5 * 2 * math.pi,
                child: Image(image: b['tuer_rad']!),
              ),
            ),
            // Turned away from the lamp, the door gets darker.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.45 * auf),
                ),
              ),
            ),
          ]),
        ),
      ),
    ]);
  }
}
