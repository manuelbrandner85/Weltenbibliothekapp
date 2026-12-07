import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../services/connectivity_helper.dart';

/// Thin strip above every screen while the device has no network. It pushes
/// the screen down instead of covering it.
class WBOfflineBanner extends StatefulWidget {
  const WBOfflineBanner({super.key, required this.child, this.online});

  final Widget child;

  /// True while the strip is shown.
  static final ValueNotifier<bool> offline = ValueNotifier(false);

  /// Network state, replaceable in tests.
  final Stream<bool>? online;

  @override
  State<WBOfflineBanner> createState() => _WBOfflineBannerState();
}

class _WBOfflineBannerState extends State<WBOfflineBanner> {
  StreamSubscription<bool>? _sub;
  Timer? _delay;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    _sub = (widget.online ?? ConnectivityHelper.onlineChanges())
        .listen(_onChange, onError: (Object _) {});
  }

  void _onChange(bool online) {
    _delay?.cancel();
    if (online) {
      _set(false);
      return;
    }
    // Switching between Wi-Fi and mobile reports a short gap: wait it out.
    _delay = Timer(const Duration(seconds: 2), () => _set(true));
  }

  void _set(bool offline) {
    if (!mounted || offline == _offline) return;
    setState(() => _offline = offline);
    WBOfflineBanner.offline.value = offline;
  }

  @override
  void dispose() {
    _delay?.cancel();
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Column(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          alignment: Alignment.topCenter,
          child: _offline
              ? _strip(media.padding.top)
              : const SizedBox(width: double.infinity),
        ),
        Expanded(
          child: MediaQuery(
            data: _offline ? media.removePadding(removeTop: true) : media,
            child: widget.child,
          ),
        ),
      ],
    );
  }

  Widget _strip(double top) => Semantics(
        liveRegion: true,
        child: Material(
          color: const Color(0xFF211D19),
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, top + 6, 16, 8),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_off_outlined,
                    size: 16, color: Color(0xFFE3C58A)),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Kein Internet. Gespeicherte Inhalte bleiben nutzbar.',
                    style: TextStyle(color: Color(0xFFECE8DF), fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
