// Shows the admin's notice (maintenance or world banner) as a card at the
// top of [child]. Closing it hides it until the admin changes the text.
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

  @override
  void initState() {
    super.initState();
    _switches.addListener(_changed);
    _loadClosed();
    _switches.refresh();
  }

  @override
  void dispose() {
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

  @override
  Widget build(BuildContext context) {
    final n = _switches.noticeFor(widget.world);
    if (n == null || _closed.contains(n.id)) return widget.child;
    final color =
        n.maintenance ? const Color(0xFFFFB347) : const Color(0xFF8FB8FF);
    return Stack(
      children: [
        widget.child,
        Positioned(
          left: 12,
          right: 12,
          top: MediaQuery.paddingOf(context).top + 8,
          child: Semantics(
            liveRegion: true,
            child: Material(
              color: const Color(0xF2161311),
              elevation: 8,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: color.withValues(alpha: 0.45)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                          n.maintenance
                              ? Icons.construction_rounded
                              : Icons.announcement_rounded,
                          color: color,
                          size: 20),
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
                                  color: Colors.white,
                                  fontSize: 14,
                                  height: 1.35)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Hinweis schließen',
                      onPressed: () => _close(n),
                      icon: const Icon(Icons.close_rounded,
                          color: Colors.white70, size: 20),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
