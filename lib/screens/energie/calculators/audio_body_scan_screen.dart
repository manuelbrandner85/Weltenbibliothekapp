import 'package:flutter/material.dart';

import '../../../data/guided_sessions.dart';
import 'guided_session_screen.dart';

class AudioBodyScanScreen extends StatelessWidget {
  const AudioBodyScanScreen({super.key});

  @override
  Widget build(BuildContext context) => const GuidedSessionScreen(
        session: guidedBodyScan,
        photo: 'assets/images/spirit/audio_koerperscan.webp',
      );
}
