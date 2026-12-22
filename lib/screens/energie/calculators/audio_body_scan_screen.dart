import 'package:flutter/material.dart';

import '../../../data/guided_sessions.dart';
import 'guided_session_screen.dart';
import '../../../widgets/restriction_gate.dart';

/// The one "Körperreise" of the app: from the feet to the crown, with a
/// recorded voice. The Meditation page opens it too.
class AudioBodyScanScreen extends StatelessWidget {
  const AudioBodyScanScreen({super.key});

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) => const GuidedSessionScreen(
        session: guidedBodyScan,
        photo: 'assets/images/spirit/audio_koerperscan.webp',
        werkzeug: 'Körperreise',
      );
}
