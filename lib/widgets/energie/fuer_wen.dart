// Who a calculation is for: the user, or one of "Meine Menschen". One widget
// for every Spirit tool that works with a name or a birth date.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../screens/energie/spirit_people_screen.dart';
import '../../services/spirit_people.dart';

class FuerWen extends StatelessWidget {
  const FuerWen({super.key, required this.person, required this.onGewaehlt});

  /// Null stands for the user.
  final SpiritPerson? person;

  /// Called with null when the user wants the own result back.
  final ValueChanged<SpiritPerson?> onGewaehlt;

  @override
  Widget build(BuildContext context) {
    final p = person;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (p != null) ...[
          Text(
            'Für ${p.fullName.isEmpty ? 'diesen Menschen' : p.fullName}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Text(
            'Das „Du“ in den Texten meint jetzt diesen Menschen.',
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
          ),
        ],
        Wrap(
          children: [
            if (p != null)
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFBB85FF),
                  minimumSize: const Size(0, 48),
                ),
                icon: const Icon(Icons.person, size: 20),
                label: const Text('Zurück zu mir'),
                onPressed: () => onGewaehlt(null),
              ),
            SpiritPersonButton(
              onPicked: (x) => onGewaehlt(x.istIch ? null : x),
            ),
          ],
        ),
      ],
    );
  }
}
