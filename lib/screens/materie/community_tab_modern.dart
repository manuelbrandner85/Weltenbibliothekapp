import 'package:flutter/material.dart';

import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_tabs.dart';
import '../shared/world_posts_screen.dart';
import 'materie_live_chat_screen.dart';

/// Chat and posts of the world Materie.
class MaterieCommunityTabModern extends StatelessWidget {
  const MaterieCommunityTabModern({super.key});

  @override
  Widget build(BuildContext context) => const WBTabbedView(
        world: WBWorld.materie,
        labels: ['Chat', 'Beiträge'],
        pages: [
          MaterieLiveChatScreen(),
          WorldPostsScreen(world: WBWorld.materie),
        ],
      );
}
