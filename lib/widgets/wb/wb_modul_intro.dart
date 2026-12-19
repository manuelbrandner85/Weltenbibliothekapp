// Short intro on every opening of a module: a photo with a slow camera
// move, the name of the module and one sentence. Tap to skip.

import 'dart:async';
import 'dart:io' show File;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/modul_intros.dart';
import '../../services/modul_intro_service.dart';
import '../../theme/wb_cinematic_tokens.dart';

/// How long the photo stays before the intro fades out by itself.
const kModulIntroHold = Duration(milliseconds: 2600);

const _fade = Duration(milliseconds: 420);

class WbModulIntro {
  const WbModulIntro._();

  static bool _open = false;

  /// Shows the intro of [id] over the screen that was just opened, if the
  /// intros are on and its photo is on the device. Otherwise it only gets the
  /// photo ready for the next time. Safe to call for any id.
  static void show(BuildContext context, String id) {
    final intro = modulIntroById(id);
    if (intro == null) return;
    final service = ModulIntroService.instance;
    final path = service.pathToShow(id);
    if (path == null || _open) {
      unawaited(service.prepare(id));
      return;
    }
    final navigator = Navigator.maybeOf(context);
    if (navigator == null) return;
    _open = true;
    navigator
        .push(PageRouteBuilder<void>(
          opaque: false,
          barrierDismissible: false,
          transitionDuration: _fade,
          reverseTransitionDuration: _fade,
          pageBuilder: (context, animation, secondary) => ModulIntroView(
            intro: intro,
            image: FileImage(File(path)),
            onShown: () => service.markSeen(id),
          ),
          transitionsBuilder: (context, animation, secondary, child) =>
              FadeTransition(opacity: animation, child: child),
        ))
        .whenComplete(() => _open = false);
  }

  /// Same as [show], one frame later: for screens that call it from
  /// initState, when their own route is not on screen yet.
  static void showAfterFrame(BuildContext context, String id) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) show(context, id);
    });
  }
}

/// The intro itself. [image] is the photo; [onShown] runs once it is on
/// screen. With [hold] null it stays until tapped (preview pictures).
class ModulIntroView extends StatefulWidget {
  const ModulIntroView({
    super.key,
    required this.intro,
    required this.image,
    this.onShown,
    this.hold = kModulIntroHold,
  });

  final ModulIntro intro;
  final ImageProvider image;
  final VoidCallback? onShown;
  final Duration? hold;

  @override
  State<ModulIntroView> createState() => _ModulIntroViewState();
}

class _ModulIntroViewState extends State<ModulIntroView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _move = AnimationController(
    vsync: this,
    duration: (widget.hold ?? kModulIntroHold) + _fade * 2,
  );
  Timer? _timer;
  bool _shown = false;
  bool _closed = false;

  WBWorld get _world => WBWorld.values.firstWhere(
        (w) => w.name == widget.intro.world,
        orElse: () => WBWorld.neutral,
      );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _move.value = 0;
    } else if (!_move.isAnimating && !_shown) {
      _move.forward();
    }
  }

  void _onFrame() {
    if (_shown) return;
    _shown = true;
    // A screen that opened late may cover the intro: then it is not seen.
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) {
      _close();
      return;
    }
    widget.onShown?.call();
    final hold = widget.hold;
    if (hold != null) _timer = Timer(hold, _close);
  }

  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    _timer?.cancel();
    final route = ModalRoute.of(context);
    if (route == null) return;
    final navigator = Navigator.of(context);
    if (route.isCurrent) {
      navigator.pop();
    } else if (route.isActive) {
      navigator.removeRoute(route);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final accent = context.wb.palette(_world).primary;
    final pad = MediaQuery.paddingOf(context);
    final name = widget.intro.world;
    // The intro is its own route without a Scaffold: a transparent Material
    // gives the texts a real text style (no yellow debug underline).
    return Material(
      type: MaterialType.transparency,
      child: Semantics(
        button: true,
        label: '${widget.intro.title}. ${widget.intro.sentence}',
        hint: 'Tippen zum Überspringen',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _close,
          child: ColoredBox(
            color: Colors.black,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedBuilder(
                  animation: _move,
                  builder: (context, child) {
                    final t = Curves.easeOut.transform(_move.value);
                    return Transform.scale(
                      scale: still ? 1.0 : 1.0 + 0.08 * t,
                      alignment: Alignment(0.3 - 0.6 * t, -0.2 + 0.3 * t),
                      child: child,
                    );
                  },
                  child: Image(
                    image: widget.image,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    frameBuilder: (context, child, frame, sync) {
                      if (frame != null) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) _onFrame();
                        });
                      }
                      return child;
                    },
                    // A photo that went missing: leave quietly, not seen.
                    errorBuilder: (context, error, stack) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          _shown = true;
                          _close();
                        }
                      });
                      return const SizedBox.shrink();
                    },
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0, 0.45, 1],
                      colors: [
                        Color(0x33000000),
                        Color(0x00000000),
                        Color(0xE6000000),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 28,
                  right: 28,
                  bottom: 56 + pad.bottom,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(width: 22, height: 2, color: accent),
                          const SizedBox(width: 10),
                          Text(
                            name.toUpperCase(),
                            style: TextStyle(
                              color: accent,
                              fontSize: 13,
                              letterSpacing: 3.2,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.none,
                              shadows: const [
                                Shadow(
                                    blurRadius: 10, color: Color(0xCC000000)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        widget.intro.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          height: 1.12,
                          fontWeight: FontWeight.w300,
                          letterSpacing: -0.3,
                          decoration: TextDecoration.none,
                          shadows: [
                            Shadow(blurRadius: 24, color: Color(0xB3000000)),
                            Shadow(blurRadius: 4, color: Color(0x80000000)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.intro.sentence,
                        style: const TextStyle(
                          color: Color(0xE6FFFFFF),
                          fontSize: 17,
                          height: 1.45,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0.1,
                          decoration: TextDecoration.none,
                          shadows: [
                            Shadow(blurRadius: 14, color: Color(0xB3000000)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 20,
                  top: 16 + pad.top,
                  child: const Text(
                    'Tippen zum Überspringen',
                    style: TextStyle(
                      color: Color(0xB3FFFFFF),
                      fontSize: 13,
                      letterSpacing: 0.4,
                      decoration: TextDecoration.none,
                      shadows: [
                        Shadow(blurRadius: 10, color: Color(0xB3000000))
                      ],
                    ),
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

/// Entry in the settings: switches the module intros on or off (on by
/// default, they show on every opening of a module).
class ModulIntrosResetTile extends StatefulWidget {
  const ModulIntrosResetTile({super.key, this.service});

  /// For tests; the app uses [ModulIntroService.instance].
  final ModulIntroService? service;

  @override
  State<ModulIntrosResetTile> createState() => _ModulIntrosResetTileState();
}

class _ModulIntrosResetTileState extends State<ModulIntrosResetTile> {
  ModulIntroService get _service =>
      widget.service ?? ModulIntroService.instance;
  bool _on = true;

  @override
  void initState() {
    super.initState();
    _service.load().then((_) {
      if (mounted) setState(() => _on = _service.showIntros);
    });
  }

  Future<void> _set(bool on) async {
    setState(() => _on = on);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await _service.setShowIntros(on);
    } catch (_) {
      if (mounted) setState(() => _on = !on);
      messenger?.showSnackBar(const SnackBar(
          content: Text('Das hat nicht geklappt. Bitte erneut versuchen.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Own transparent Material so the ink splash shows inside decorated cards.
    return Material(
      type: MaterialType.transparency,
      child: SwitchListTile(
        secondary: const Icon(Icons.movie_filter, color: Color(0xFFE7C77A)),
        title: const Text('Modul-Intros zeigen',
            style: TextStyle(color: Colors.white, fontSize: 14)),
        subtitle: const Text(
            'Kurzes Foto mit Titel bei jedem Öffnen eines Bereichs.',
            style: TextStyle(color: Colors.white60, fontSize: 14)),
        value: _on,
        activeThumbColor: const Color(0xFFE7C77A),
        onChanged: _set,
      ),
    );
  }
}
