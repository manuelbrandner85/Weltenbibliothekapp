import 'package:flutter/material.dart';

import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_tabs.dart';
import '../shared/private_rooms_screen.dart';
import '../shared/world_posts_screen.dart';
import 'ursprung_live_chat_screen.dart';

/// Chat and posts of the world Ursprung.
class UrsprungCommunityTab extends StatelessWidget {
  const UrsprungCommunityTab({super.key});

  @override
  Widget build(BuildContext context) => const WBTabbedView(
        world: WBWorld.ursprung,
        labels: ['Chat', 'Beiträge', 'Privat'],
        pages: [
          UrsprungLiveChatScreen(),
          WorldPostsScreen(world: WBWorld.ursprung),
          PrivateRoomsScreen(world: 'ursprung', embedded: true),
        ],
      );
}
