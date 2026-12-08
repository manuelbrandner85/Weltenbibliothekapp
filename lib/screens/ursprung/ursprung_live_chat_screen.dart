import 'package:flutter/material.dart';

import '../../theme/wb_cinematic_tokens.dart';
import '../shared/world_chat_screen.dart';

class UrsprungLiveChatScreen extends StatelessWidget {
  const UrsprungLiveChatScreen({super.key});

  @override
  Widget build(BuildContext context) => const WorldChatScreen(
        world: WBWorld.ursprung,
        accent: Color(0xFF00D4AA),
      );
}
