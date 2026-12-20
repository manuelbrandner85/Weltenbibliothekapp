import 'package:flutter/material.dart';

import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_tabs.dart';
import '../shared/guild_list_screen.dart';
import '../shared/private_rooms_screen.dart';
import '../shared/world_posts_screen.dart';
import 'ursprung_live_chat_screen.dart';

/// Chat, posts and guilds of the world Ursprung.
class UrsprungCommunityTab extends StatelessWidget {
  const UrsprungCommunityTab({super.key});

  @override
  Widget build(BuildContext context) => const WBTabbedView(
        world: WBWorld.ursprung,
        labels: ['Chat', 'Beiträge', 'Privat', 'Gilden'],
        pages: [
          UrsprungLiveChatScreen(),
          WorldPostsScreen(world: WBWorld.ursprung),
          PrivateRoomsScreen(world: 'ursprung', embedded: true),
          GuildListScreen(world: WBWorld.ursprung),
        ],
      );
}
