import 'package:flutter/material.dart';

import '../../theme/wb_cinematic_tokens.dart';
import '../materie/materie_live_chat_screen.dart';

class UrsprungLiveChatScreen extends StatelessWidget {
  const UrsprungLiveChatScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const MaterieLiveChatScreen(world: WBWorld.ursprung);
}
