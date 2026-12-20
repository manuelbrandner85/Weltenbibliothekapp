// Strip above every screen while something written without internet has not
// been sent. A tap opens the page with the entries.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../core/app_navigator_key.dart';
import '../screens/shared/noch_nicht_gesendet_screen.dart';
import '../services/sende_status.dart';
import 'wb_offline_banner.dart';

/// Opens the page once, also from above the navigator.
void oeffneNochNichtGesendet() {
  if (NochNichtGesendetScreen.offen) return;
  appNavigatorKey.currentState?.push<void>(
      MaterialPageRoute(builder: (_) => const NochNichtGesendetScreen()));
}

class SendeLeiste extends StatefulWidget {
  const SendeLeiste({super.key, required this.child});
  final Widget child;

  @override
  State<SendeLeiste> createState() => _SendeLeisteState();
}

class _SendeLeisteState extends State<SendeLeiste> {
  /// With internet an entry is usually gone within a moment. Only what stays
  /// longer is worth a strip.
  static const _geduld = Duration(seconds: 5);
  Timer? _timer;
  bool _lange = false;

  @override
  void initState() {
    super.initState();
    SendeStatus.instance.addListener(_neu);
    WBOfflineBanner.offline.addListener(_neu);
    WidgetsBinding.instance.addPostFrameCallback((_) => _neu());
  }

  @override
  void dispose() {
    _timer?.cancel();
    SendeStatus.instance.removeListener(_neu);
    WBOfflineBanner.offline.removeListener(_neu);
    super.dispose();
  }

  void _neu() {
    if (!mounted) return;
    if (SendeStatus.instance.warten == 0) {
      _timer?.cancel();
      _timer = null;
      _lange = false;
    } else if (!_lange && _timer == null) {
      _timer = Timer(_geduld, () {
        if (mounted) setState(() => _lange = true);
      });
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = SendeStatus.instance;
    final offline = WBOfflineBanner.offline.value;
    final text = s.fehler > 0
        ? fehlerText(s.fehler)
        : s.warten > 0 && (offline || _lange)
            ? wartetText(s.warten)
            : null;
    final media = MediaQuery.of(context);
    return Column(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          alignment: Alignment.topCenter,
          child: text == null
              ? const SizedBox(width: double.infinity)
              : _streifen(text, s.fehler > 0, media.padding.top),
        ),
        Expanded(
          child: MediaQuery(
            data: text == null ? media : media.removePadding(removeTop: true),
            child: widget.child,
          ),
        ),
      ],
    );
  }

  Widget _streifen(String text, bool fehler, double oben) => Semantics(
        button: true,
        liveRegion: true,
        child: Material(
          color: const Color(0xFF211D19),
          child: InkWell(
            onTap: oeffneNochNichtGesendet,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, oben, 16, 0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    Icon(
                        fehler
                            ? Icons.error_outline_rounded
                            : Icons.schedule_rounded,
                        size: 18,
                        color: fehler
                            ? const Color(0xFFFFA58A)
                            : const Color(0xFFE3C58A)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(text,
                          style: const TextStyle(
                              color: Color(0xFFECE8DF), fontSize: 14)),
                    ),
                    const Text('Ansehen',
                        style: TextStyle(
                            color: Color(0xFFE3C58A),
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
