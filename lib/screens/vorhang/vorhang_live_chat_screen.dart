import 'package:flutter/material.dart';

import '../../theme/wb_cinematic_tokens.dart';
import '../shared/world_chat_screen.dart';

class VorhangLiveChatScreen extends StatelessWidget {
  const VorhangLiveChatScreen({super.key});

  @override
  Widget build(BuildContext context) => const WorldChatScreen(
        world: WBWorld.vorhang,
        accent: Color(0xFFC9A84C),
      );
}
