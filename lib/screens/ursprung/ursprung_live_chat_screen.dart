import 'package:flutter/material.dart';

import '../../theme/wb_cinematic_tokens.dart';
import '../shared/welt_live_chat_screen.dart';

class UrsprungLiveChatScreen extends StatelessWidget {
  const UrsprungLiveChatScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const WeltLiveChatScreen(world: WBWorld.ursprung);
}
