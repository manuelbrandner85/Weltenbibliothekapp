/// Small label above the title of a card.
library;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

class WbCardLabel extends StatelessWidget {
  final String text;
  final Color color;

  const WbCardLabel(this.text, {super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
