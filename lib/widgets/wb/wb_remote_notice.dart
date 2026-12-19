// Shows the admin's notice (maintenance or world notice) as a card at the
// top of [child]. Closing it hides it until the admin changes it. A notice
// with an automatic end disappears by itself at that time.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/remote_switches.dart';

class WbRemoteNotice extends StatefulWidget {
  const WbRemoteNotice({super.key, required this.child, this.world});

  final Widget child;

  /// null = start screen (only maintenance).
  final String? world;

  @override
  State<WbRemoteNotice> createState() => _WbRemoteNoticeState();
}

class _WbRemoteNoticeState extends State<WbRemoteNotice> {
  static const _prefKey = 'remote_notice_closed_v1';
  final _switches = RemoteSwitches.instance;
  Set<String> _closed = <String>{};
  Timer? _expiry;

  @override
  void initState() {
    super.initState();
    _switches.addListener(_changed);
    _loadClosed();
    _switches.refresh();
  }

  @override
  void dispose() {
    _expiry?.cancel();
    _switches.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _loadClosed() async {
    try {
      final p = await SharedPreferences.getInstance();
      final list = p.getStringList(_prefKey) ?? const <String>[];
      if (mounted) setState(() => _closed = list.toSet());
    } catch (_) {/* nothing closed yet */}
  }

  Future<void> _close(RemoteNotice n) async {
    setState(() => _closed = {..._closed, n.id});
    try {
      final p = await SharedPreferences.getInstance();
      // Keep the list short: only the latest closed notices matter.
      final list = _closed.toList();
      await p.setStringList(
          _prefKey, list.length > 20 ? list.sublist(list.length - 20) : list);
    } catch (_) {/* stays closed for this session */}
  }

  /// Rebuilds when the shown notice reaches its automatic end.
  void _watchExpiry(RemoteNotice? n) {
    _expiry?.cancel();
    _expiry = null;
    final until = n?.until;
    if (until == null) return;
    final wait = until.difference(DateTime.now());
    // Timers far in the future are not needed: the screen is rebuilt long
    // before that anyway.
    if (wait.isNegative || wait > const Duration(days: 2)) return;
    _expiry = Timer(wait + const Duration(seconds: 1), _changed);
  }

  @override
  Widget build(BuildContext context) {
    final n = _switches.noticeFor(widget.world);
    _watchExpiry(n);
    if (n == null || _closed.contains(n.id)) return widget.child;
    return Stack(
      children: [
        widget.child,
        Positioned(
          left: 12,
          right: 12,
          top: MediaQuery.paddingOf(context).top + 8,
          child: WbRemoteNoticeCard(notice: n, onClose: () => _close(n)),
        ),
      ],
    );
  }
}

/// The notice card exactly as users see it. Also used by the admin preview.
class WbRemoteNoticeCard extends StatelessWidget {
  const WbRemoteNoticeCard({super.key, required this.notice, this.onClose});

  final RemoteNotice notice;

  /// null hides the close button (admin preview).
  final VoidCallback? onClose;

  /// Accent colour per kind.
  static Color colorFor(String kind) {
    switch (kind) {
      case NoticeKind.maintenance:
        return const Color(0xFFFFB347);
      case NoticeKind.warn:
        return const Color(0xFFFFD25E);
      case NoticeKind.good:
        return const Color(0xFF7FDB9A);
      default:
        return const Color(0xFF8FB8FF);
    }
  }

  static IconData iconFor(String kind) {
    switch (kind) {
      case NoticeKind.maintenance:
        return Icons.construction_rounded;
      case NoticeKind.warn:
        return Icons.warning_amber_rounded;
      case NoticeKind.good:
        return Icons.check_circle_rounded;
      default:
        return Icons.info_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final n = notice;
    final color = colorFor(n.kind);
    final now = DateTime.now();
    final end = n.end;
    final showEnd = n.maintenance && end != null && end.isAfter(now);
    return Semantics(
      liveRegion: true,
      child: Material(
        color: const Color(0xF2161311),
        elevation: 8,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.fromLTRB(14, 12, onClose == null ? 14 : 4, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.45)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(iconFor(n.kind), color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(n.title,
                        style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w700,
                            fontSize: 14)),
                    const SizedBox(height: 3),
                    Text(n.text,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 14, height: 1.35)),
                    if (showEnd) ...[
                      const SizedBox(height: 4),
                      Text(
                          'Voraussichtlich bis '
                          '${NoticeValue.timeLabel(end, now)}',
                          style: TextStyle(
                              color: color,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                    ],
                  ],
                ),
              ),
              if (onClose != null)
                IconButton(
                  tooltip: 'Hinweis schließen',
                  onPressed: onClose,
                  icon: const Icon(Icons.close_rounded,
                      color: Colors.white70, size: 20),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
