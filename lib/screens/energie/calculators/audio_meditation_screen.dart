import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/guided_sessions.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_photo_tile.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'guided_session_screen.dart';
import '../../../widgets/restriction_gate.dart';

/// The guided meditations.
class AudioMeditationScreen extends StatelessWidget {
  const AudioMeditationScreen({super.key});

  static const Map<String, String> _photos = {
    'atem': 'audio_meditation',
    'herz': 'affirmationen',
    'berg': 'erdung',
    'vergebung': 'transformation',
    'dank': 'meditation',
    'einschlafen': 'medi_einschlafen',
    'morgen': 'medi_morgen',
    'pause': 'medi_pause',
    'gehen': 'medi_gehen',
    'hoeren': 'medi_hoeren',
    'wurzeln': 'medi_wurzeln',
    'kerze': 'medi_kerze',
    'see': 'medi_see',
    'schwer': 'medi_schwer',
    'abend': 'medi_abend',
    'entscheidung': 'medi_entscheidung',
    'sterne': 'medi_sterne',
  };

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) => WBSubPage(
        world: WBWorld.energie,
        title: 'Geführte Meditation',
        children: [
          for (final s in guidedMeditations)
            WBPhotoRow(
              photo: 'assets/images/spirit/${_photos[s.key]}.webp',
              icon: Icons.self_improvement_rounded,
              label: s.title,
              sub: '${s.subtitle}, ${s.minutes} Minuten',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GuidedSessionScreen(
                    session: s,
                    photo: 'assets/images/spirit/${_photos[s.key]}.webp',
                  ),
                ),
              ),
            ),
        ],
      );
}
