import 'package:flutter/material.dart';

import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_tabs.dart';
import '../shared/guild_list_screen.dart';
import '../shared/private_rooms_screen.dart';
import '../shared/world_posts_screen.dart';
import 'vorhang_live_chat_screen.dart';

/// Chat, posts and guilds of the world Vorhang.
class VorhangCommunityTab extends StatelessWidget {
  const VorhangCommunityTab({super.key});

  @override
  Widget build(BuildContext context) => const WBTabbedView(
        world: WBWorld.vorhang,
        labels: ['Chat', 'Beiträge', 'Privat', 'Gilden'],
        pages: [
          VorhangLiveChatScreen(),
          WorldPostsScreen(world: WBWorld.vorhang),
          PrivateRoomsScreen(world: 'vorhang', embedded: true),
          GuildListScreen(world: WBWorld.vorhang),
        ],
      );
}
