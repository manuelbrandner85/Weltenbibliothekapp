import 'package:flutter/material.dart';

import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_tabs.dart';
import '../shared/guild_list_screen.dart';
import '../shared/private_rooms_screen.dart';
import '../shared/world_posts_screen.dart';
import '../shared/welt_live_chat_screen.dart';

/// Chat, posts and guilds of the world Energie.
class EnergieCommunityTabModern extends StatelessWidget {
  const EnergieCommunityTabModern({super.key});

  @override
  Widget build(BuildContext context) => const WBTabbedView(
        world: WBWorld.energie,
        labels: ['Chat', 'Beiträge', 'Privat', 'Gilden'],
        pages: [
          WeltLiveChatScreen(world: WBWorld.energie),
          WorldPostsScreen(world: WBWorld.energie),
          PrivateRoomsScreen(world: 'energie', embedded: true),
          GuildListScreen(world: WBWorld.energie),
        ],
      );
}
