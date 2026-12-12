// "Dein Himmel heute": the three strongest influences on the own birth chart.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../screens/shared/profile_editor_screen.dart';
import '../services/personal_transits.dart';
import 'wb/wb_box_decoration.dart';
import 'wb/wb_panel.dart';

const _light = Color(0xFFBB85FF);
const _ink = Color(0xFFF3ECE0);
const _soft = Color(0xFFC9BFB0);
const _head =
    TextStyle(color: _light, fontSize: 16, fontWeight: FontWeight.w600);

class PersonalTransitsPanel extends StatelessWidget {
  const PersonalTransitsPanel({
    super.key,
    required this.transits,
    required this.timeKnown,
  });

  final List<PersonalTransit> transits;
  final bool timeKnown;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return WBPanel(
      world: WBWorld.energie,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Dein Himmel heute', style: _head),
          const SizedBox(height: 4),
          const Text(
            'So stehen die Planeten heute zu deinem Geburtshoroskop.',
            style: TextStyle(color: _soft, fontSize: 14, height: 1.4),
          ),
          for (var i = 0; i < transits.length; i++)
            _influence(transits[i], now, open: i == 0),
          if (!timeKnown)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Ohne Geburtszeit rechnen wir ohne Mond und Aszendent. '
                'Die Tage können etwas abweichen.',
                style: TextStyle(color: _soft, fontSize: 14, height: 1.4),
              ),
            ),
        ],
      ),
    );
  }

  Widget _influence(PersonalTransit t, DateTime now, {required bool open}) =>
      ExpansionTile(
        key: ValueKey('${t.planet}-${t.angle}-${t.point}'),
        initiallyExpanded: open,
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: _light,
        collapsedIconColor: _light,
        title: Text(
          t.title,
          style: const TextStyle(
              color: _ink, fontSize: 16, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          t.when(now),
          style: const TextStyle(color: _soft, fontSize: 14, height: 1.4),
        ),
        children: [
          Text(t.text,
              style: const TextStyle(color: _ink, fontSize: 16, height: 1.5)),
          const SizedBox(height: 8),
          const Text('Kleiner Schritt',
              style: TextStyle(
                  color: _light, fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(t.step,
              style: const TextStyle(color: _ink, fontSize: 16, height: 1.5)),
          const SizedBox(height: 8),
          Text('In der Astrologie heißt dieser Winkel ${t.aspectName}.',
              style: const TextStyle(color: _soft, fontSize: 14)),
        ],
      );
}

/// Shown instead of a personal result while the birth date is missing.
class BirthDateHint extends StatelessWidget {
  const BirthDateHint({super.key, required this.text, required this.onReturn});

  final String text;

  /// Called after the profile was open.
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) => WBPanel(
        world: WBWorld.energie,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Dein Geburtsdatum fehlt noch', style: _head),
            const SizedBox(height: 4),
            Text(text,
                style: const TextStyle(color: _ink, fontSize: 16, height: 1.5)),
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: _light,
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.only(right: 12),
              ),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const ProfileEditorScreen(world: 'energie'),
                  ),
                );
                if (context.mounted) onReturn();
              },
              icon: const Icon(Icons.edit, size: 19),
              label: const Text('Profil ausfüllen'),
            ),
          ],
        ),
      );
}
