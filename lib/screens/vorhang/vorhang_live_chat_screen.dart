import 'package:flutter/material.dart';

import '../../theme/wb_cinematic_tokens.dart';
import '../materie/materie_live_chat_screen.dart';

class VorhangLiveChatScreen extends StatelessWidget {
  const VorhangLiveChatScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const MaterieLiveChatScreen(world: WBWorld.vorhang);
}
