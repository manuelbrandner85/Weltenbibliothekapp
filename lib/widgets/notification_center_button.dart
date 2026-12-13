// Bell with the number of unread notifications. A tap opens the one list for
// all four worlds.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../screens/shared/notification_center_screen.dart';
import '../services/nachrichten/neues_im_bestand.dart';
import '../services/supabase_service.dart';

class NotificationCenterButton extends StatefulWidget {
  final Color accent;

  const NotificationCenterButton(
      {super.key, this.accent = const Color(0xFFEBBE3A)});

  @override
  State<NotificationCenterButton> createState() =>
      _NotificationCenterButtonState();
}

class _NotificationCenterButtonState extends State<NotificationCenterButton> {
  int _unread = 0;
  RealtimeChannel? _channel;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _load();
    _subscribe();
    NeuesImBestand.instance.stand.addListener(_load);
    _poll = Timer.periodic(const Duration(minutes: 1), (_) => _load());
  }

  @override
  void dispose() {
    NeuesImBestand.instance.stand.removeListener(_load);
    _channel?.unsubscribe();
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final neues = await NeuesImBestand.instance.ungelesen();
    var server = 0;
    try {
      server = (await SupabaseNotificationService.instance
              .getNotifications(unreadOnly: true, limit: 100))
          .length;
    } catch (_) {
      // Not signed in or offline: only what the phone itself knows.
    }
    if (mounted) setState(() => _unread = neues + server);
  }

  void _subscribe() {
    try {
      _channel = SupabaseNotificationService.instance.subscribeToNotifications(
          onNotification: (_) {
        if (mounted) _load();
      });
    } catch (_) {
      // Nicht eingeloggt → keine Subscription möglich.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: 'Nachrichten',
          icon:
              const Icon(Icons.notifications_none_rounded, color: Colors.white),
          onPressed: () async {
            await Navigator.of(context).push<void>(MaterialPageRoute(
                builder: (_) => const NotificationCenterScreen()));
            _load();
          },
        ),
        if (_unread > 0)
          Positioned(
            top: 6,
            right: 6,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                decoration: WBBoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(8),
                  border:
                      Border.all(color: const Color(0xFF080706), width: 1.5),
                ),
                child: Text(
                  _unread > 99 ? '99+' : '$_unread',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
