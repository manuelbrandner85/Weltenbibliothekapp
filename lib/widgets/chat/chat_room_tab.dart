import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../wb/wb_box_decoration.dart';
import 'chat_unread_badge.dart';

/// Room name without its leading emoji and second half.
String chatRoomLabel(Object? name) => (name?.toString() ?? '')
    .replaceAll(RegExp(r'^[^\p{L}]+', unicode: true), '')
    .split('&')
    .first
    .trim();

/// One room in the calm row above a chat.
class ChatRoomTab extends StatelessWidget {
  const ChatRoomTab({
    super.key,
    required this.world,
    required this.name,
    required this.roomId,
    required this.selected,
  });

  final WBWorld world;
  final String name;
  final String roomId;
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(right: 22),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              width: 2,
              color: selected
                  ? context.wb.palette(world).primary
                  : Colors.transparent,
            ),
          ),
        ),
        child: Row(
          children: [
            Text(
              chatRoomLabel(name),
              style: TextStyle(
                color: selected ? Colors.white : Colors.white60,
                fontSize: 16,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            ChatUnreadBadge(roomId: roomId),
          ],
        ),
      );
}
