// Choose one of several words.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

class SpiritChoice extends StatelessWidget {
  const SpiritChoice({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        children: [
          for (final l in labels)
            ChoiceChip(
              label: Text(l),
              labelStyle: const TextStyle(color: Colors.white, fontSize: 14),
              selected: l == selected,
              showCheckmark: false,
              selectedColor: const Color(0xFF6D3FA8),
              backgroundColor: const Color(0xFF1E1922),
              onSelected: (_) => onSelected(l),
            ),
        ],
      );
}
