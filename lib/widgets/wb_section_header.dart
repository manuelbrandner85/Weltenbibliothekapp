/// Section heading of the world pages: one plain white line.
library;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

class WbSectionHeader extends StatelessWidget {
  final String label;

  /// Optional muted hint at the end of the line.
  final String? trailing;

  const WbSectionHeader({super.key, required this.label, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          Text(
            trailing!,
            style: const TextStyle(color: Colors.white60, fontSize: 14),
          ),
        ],
      ],
    );
  }
}
