import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/chat/read_receipt_service.dart';

/// Small "read by N" mark under OWN messages, live from
/// [ReadReceiptService].
///
/// - 0 readers: nothing; the bubble already shows the sent tick
/// - 1+ readers: double tick in [readColor] and the number of readers
class ChatReadReceiptIndicator extends StatelessWidget {
  const ChatReadReceiptIndicator({
    super.key,
    required this.messageCreatedAt,
    required this.ownUserId,
    this.readColor = const Color(0xFF4ADE80),
    this.pendingColor = Colors.white38,
  });

  final DateTime messageCreatedAt;
  final String ownUserId;
  final Color readColor;

  /// Kept for callers; unread messages no longer draw a line.
  final Color pendingColor;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ReadReceiptService.instance,
      builder: (_, __) {
        final readers = ReadReceiptService.instance.readersCountAtOrAfter(
          messageCreatedAt: messageCreatedAt,
          ownUserId: ownUserId,
        );
        if (readers <= 0) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.done_all, size: 13, color: readColor),
              const SizedBox(width: 4),
              Text(
                '$readers',
                semanticsLabel: 'Gelesen von $readers',
                style: const TextStyle(
                  color: Color(0xB3FFFFFF),
                  fontSize: 12,
                  height: 1.2,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
