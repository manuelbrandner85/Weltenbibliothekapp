/// Kaninchenbau Cinema-Look -- Vignette und feines Filmkorn als Ebenen
/// UEBER dem Inhalt.
///
/// Frueher lief hier ein Fragment-Shader, der den Inhalt jedes Bild
/// abfotografiert und neu gezeichnet hat (AnimatedSampler). Auf vielen
/// Android-GPUs kam dabei Schwarz heraus, und durchsichtige Stellen wurden
/// schwarz, weil der Shader die Deckkraft verwarf. Jetzt bleibt der Inhalt
/// unberuehrt: es liegen nur leichte, nicht klickbare Ebenen darueber.
/// Dadurch kann nichts mehr schwarz werden, und es kostet kaum Leistung.
///
/// "Auto" startet wie Subtil und schaltet sich bei dauerhaftem Ruckeln fuer
/// die Sitzung ab (keine Schwankung).
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/scheduler.dart';

import 'cinematic_settings.dart';
import 'wb_grain_overlay.dart';

/// Staerke der Ebenen je Stufe (ohne Dart-3-Records, siehe CLAUDE.md).
class CinemaLook {
  final double vignette; // Deckkraft am Rand 0..1
  final double grain; // Deckkraft des Korns 0..1
  const CinemaLook(this.vignette, this.grain);

  static CinemaLook forMaster(double master) {
    if (master <= 0) return const CinemaLook(0, 0);
    return CinemaLook(0.22 + 0.26 * master, 0.02 + 0.03 * master);
  }
}

class CinematicPostProcess extends StatefulWidget {
  final Widget child;

  /// Wenn false, werden keine Ebenen gezeichnet (z.B. waehrend des Ladens).
  final bool enabled;

  const CinematicPostProcess({
    super.key,
    required this.child,
    this.enabled = true,
  });

  @override
  State<CinematicPostProcess> createState() => _CinematicPostProcessState();
}

class _CinematicPostProcessState extends State<CinematicPostProcess> {
  // Auto-Watchdog
  double _emaFrameMs = 8.0;
  bool _autoDisabled = false;
  int _jankFrames = 0;
  bool _timingsHooked = false;

  @override
  void dispose() {
    if (_timingsHooked) {
      SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    }
    super.dispose();
  }

  void _onTimings(List<FrameTiming> timings) {
    if (_autoDisabled || !mounted) return;
    for (final t in timings) {
      final ms = t.totalSpan.inMicroseconds / 1000.0;
      _emaFrameMs = _emaFrameMs * 0.9 + ms * 0.1;
    }
    if (_emaFrameMs > 22.0) {
      _jankFrames++;
      if (_jankFrames > 40) {
        _autoDisabled = true;
        if (mounted) setState(() {});
      }
    } else {
      _jankFrames = (_jankFrames - 1).clamp(0, 1000);
    }
  }

  void _ensureTimingsHook(bool needed) {
    if (needed && !_timingsHooked) {
      SchedulerBinding.instance.addTimingsCallback(_onTimings);
      _timingsHooked = true;
    } else if (!needed && _timingsHooked) {
      SchedulerBinding.instance.removeTimingsCallback(_onTimings);
      _timingsHooked = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<CinematicQuality>(
      valueListenable: KbCinemaSettings.instance.quality,
      child: widget.child,
      builder: (context, quality, child) {
        final isAuto = quality == CinematicQuality.auto;
        _ensureTimingsHook(isAuto && widget.enabled);

        var master = widget.enabled ? quality.baseMaster : 0.0;
        if (isAuto && _autoDisabled) master = 0.0;
        final look = CinemaLook.forMaster(master);
        final still = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

        // Der Inhalt bleibt immer dasselbe Element im Baum (kein Neuaufbau
        // beim Umschalten), die Ebenen kommen nur dazu.
        return Stack(fit: StackFit.passthrough, children: [
          child!,
          if (look.vignette > 0)
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: DecoratedBox(
                    decoration: WBBoxDecoration(
                      gradient: RadialGradient(
                        radius: 1.1,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: look.vignette * 0.45),
                          Colors.black.withValues(alpha: look.vignette),
                        ],
                        stops: const [0.6, 0.88, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (look.grain > 0)
            Positioned.fill(
              child: WBGrainOverlay(opacity: look.grain, animate: !still),
            ),
        ]);
      },
    );
  }
}

/// Wiederverwendbarer Cinema-Qualitaets-Schalter (Aus/Subtil/Kino/Auto).
/// Steuert das globale [KbCinemaSettings] -- gilt fuer alle Screens.
class CinemaQualityChip extends StatelessWidget {
  final Color accent;
  final Color accentBright;
  const CinemaQualityChip({
    super.key,
    this.accent = const Color(0xFFE53935),
    this.accentBright = const Color(0xFFFF5277),
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<CinematicQuality>(
      valueListenable: KbCinemaSettings.instance.quality,
      builder: (context, q, _) {
        return PopupMenuButton<CinematicQuality>(
          tooltip: 'Cinema-Effekte',
          color: const Color(0xFF14141F),
          shape: WBSlabShape(borderRadius: BorderRadius.circular(12)),
          initialValue: q,
          onSelected: (val) => KbCinemaSettings.instance.set(val),
          itemBuilder: (_) => [
            for (final opt in CinematicQuality.values)
              PopupMenuItem<CinematicQuality>(
                value: opt,
                height: 38,
                child: Row(children: [
                  Icon(
                    opt == q
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: 16,
                    color: opt == q ? accentBright : Colors.white38,
                  ),
                  const SizedBox(width: 10),
                  Text(opt.label,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 14)),
                ]),
              ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: WBBoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: accent.withValues(alpha: 0.3)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(
                q == CinematicQuality.off
                    ? Icons.movie_filter_outlined
                    : Icons.movie_filter,
                size: 14,
                color:
                    q == CinematicQuality.off ? Colors.white38 : accentBright,
              ),
              const SizedBox(width: 5),
              Text(q.label,
                  style: const TextStyle(color: Colors.white70, fontSize: 14)),
            ]),
          ),
        );
      },
    );
  }
}
