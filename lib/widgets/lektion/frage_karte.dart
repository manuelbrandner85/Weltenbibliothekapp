// One test question with its answers. After handing in, the right answer is
// marked and explained, with the section of the lesson to read again.

import '../../services/lektion_fragen.dart';
import '../wb/wb_box_decoration.dart';
import '../wb/wb_material.dart';

class FrageKarte extends StatelessWidget {
  const FrageKarte({
    super.key,
    required this.world,
    required this.farbe,
    required this.nummer,
    required this.frage,
    required this.gewaehlt,
    required this.ausgewertet,
    required this.onWahl,
    this.abschnitt = '',
  });

  final WBWorld world;
  final Color farbe;

  /// Number shown in front of the question, starting at 1.
  final int nummer;
  final LektionsFrage frage;
  final int? gewaehlt;
  final bool ausgewertet;
  final ValueChanged<int> onWahl;

  /// Section of the theory that holds the answer.
  final String abschnitt;

  static const _gruen = Color(0xFF8BD6A5);
  static const _rot = Color(0xFFE79A8F);

  @override
  Widget build(BuildContext context) {
    final richtig = gewaehlt == frage.richtig;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: world,
        borderRadius: BorderRadius.circular(12),
        color: const Color(0x8016110D),
        border: Border.all(color: farbe.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$nummer. ${frage.frage}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < frage.antworten.length; i++) _antwort(i),
          if (ausgewertet) ...[
            const SizedBox(height: 6),
            Text(
              [
                if (!richtig) 'Richtig ist: ${frage.loesung}',
                if (frage.erklaerung.isNotEmpty) frage.erklaerung,
                if (!richtig && abschnitt.isNotEmpty)
                  'Nachlesen kannst du das in der Theorie im Abschnitt '
                      '„$abschnitt“.',
              ].join('\n\n'),
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _antwort(int i) {
    final gewaehltHier = gewaehlt == i;
    var rand = gewaehltHier ? farbe : Colors.white24;
    var icon = gewaehltHier
        ? Icons.radio_button_checked
        : Icons.radio_button_off;
    var hinweis = '';
    if (ausgewertet && i == frage.richtig) {
      rand = _gruen;
      icon = Icons.check_circle;
      hinweis = 'richtige Antwort';
    } else if (ausgewertet && gewaehltHier) {
      rand = _rot;
      icon = Icons.cancel;
      hinweis = 'deine Antwort, falsch';
    }
    final betont = gewaehltHier || hinweis.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: gewaehltHier,
        hint: hinweis.isEmpty ? null : hinweis,
        child: InkWell(
          onTap: ausgewertet ? null : () => onWahl(i),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: betont ? rand.withValues(alpha: 0.12) : null,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: rand),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: betont ? rand : Colors.white54),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    frage.antworten[i],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
