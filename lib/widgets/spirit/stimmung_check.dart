// Short mood question before and after a practice: five steps, or skip.

import 'package:flutter/services.dart';

import '../../services/spirit_praxis.dart';
import '../wb/wb_material.dart';

/// Names of the five steps, 1 to 5.
const stimmungNamen = [
  'Sehr schwer',
  'Eher schwer',
  'Mittel',
  'Gut',
  'Sehr gut',
];

/// Name of [wert] 1..5, or an empty text.
String stimmungName(int? wert) =>
    wert != null && wert >= 1 && wert <= 5 ? stimmungNamen[wert - 1] : '';

/// Asks how you feel. 1 (sehr schwer) to 5 (sehr gut), null when skipped.
Future<int?> frageStimmung(BuildContext context, {required bool vorher}) =>
    showModalBottomSheet<int>(
      context: context,
      backgroundColor: const Color(0xFF16121C),
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _StimmungBlatt(vorher: vorher),
    );

/// After a practice of [sekunden]: asks how you feel now and keeps it in
/// "Deine Praxis". Less than half a minute is not kept.
Future<void> praxisAbschliessen(
  BuildContext context, {
  required String werkzeug,
  required int sekunden,
  int? vorher,
}) async {
  if (sekunden < 30) return;
  final nachher =
      context.mounted ? await frageStimmung(context, vorher: false) : null;
  await SpiritPraxis.eintragen(
    werkzeug: werkzeug,
    minuten: (sekunden / 60).round().clamp(1, 24 * 60),
    stimmungVorher: vorher,
    stimmungNachher: nachher,
  );
}

class _StimmungBlatt extends StatelessWidget {
  const _StimmungBlatt({required this.vorher});

  final bool vorher;

  static const _farben = [
    Color(0xFF8E7CA8),
    Color(0xFF9F8BC0),
    Color(0xFFB09BD6),
    Color(0xFFC3A6EC),
    Color(0xFFD9B8FF),
  ];

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                vorher ? 'Wie geht es dir gerade?' : 'Wie geht es dir jetzt?',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Text(
                vorher
                    ? 'Ein kurzer Blick nach innen. Nach der Übung fragen wir '
                        'noch einmal, so siehst du, was sie dir bringt.'
                    : 'Vergleich es ehrlich mit vorhin. Auch „gleich“ ist ein '
                        'gutes Ergebnis.',
                style: const TextStyle(
                    color: Colors.white70, fontSize: 15, height: 1.5),
              ),
              const SizedBox(height: 16),
              for (var i = 5; i >= 1; i--)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Semantics(
                    button: true,
                    label: 'Stufe $i von 5: ${stimmungNamen[i - 1]}',
                    excludeSemantics: true,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          Navigator.pop(context, i);
                        },
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 52),
                          child: Row(
                            children: [
                              const SizedBox(width: 14),
                              Container(
                                width: 30,
                                height: 30,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _farben[i - 1].withValues(alpha: 0.25),
                                  border: Border.all(color: _farben[i - 1]),
                                ),
                                child: Text('$i',
                                    style: TextStyle(
                                        color: _farben[i - 1],
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700)),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(stimmungNamen[i - 1],
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 16)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              TextButton(
                style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFBB85FF),
                    minimumSize: const Size(0, 48)),
                onPressed: () => Navigator.pop(context),
                child: const Text('Überspringen'),
              ),
            ],
          ),
        ),
      );
}
