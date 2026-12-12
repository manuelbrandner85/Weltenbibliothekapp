// Short label with its sentence below, several of them in a row.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

class TextSections extends StatelessWidget {
  const TextSections(this.sections, {super.key});

  final List<(String, String)> sections;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, (label, text)) in sections.indexed) ...[
            if (i > 0) const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFBB85FF),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              text,
              style: const TextStyle(
                color: Color(0xFFF3ECE0),
                fontSize: 16,
                height: 1.45,
              ),
            ),
          ],
        ],
      );
}
