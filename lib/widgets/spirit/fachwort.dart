// A technical word with a dotted line below it. A tap explains it in plain
// words. Explanations come from the caller, often from data/spirit_glossar.dart.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

const _ink = Color(0xFFF3ECE0);
const _accent = Color(0xFFBB85FF);

/// Opens a sheet that explains [wort].
void zeigeFachwort(BuildContext context, String wort, String erklaerung) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF16121C),
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Was heißt das?',
              style: TextStyle(
                color: _accent,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              wort,
              style: const TextStyle(
                color: _ink,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              erklaerung,
              style: const TextStyle(color: _ink, fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: _accent,
                  minimumSize: const Size(88, 44),
                ),
                onPressed: () => Navigator.pop(sheet),
                child: const Text('Verstanden'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class Fachwort extends StatelessWidget {
  const Fachwort(
    this.wort, {
    super.key,
    required this.erklaerung,
    this.style,
  });

  final String wort;
  final String erklaerung;

  /// Text style of the word; the dotted line is added on top.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = style ??
        DefaultTextStyle.of(context).style.copyWith(color: _ink, fontSize: 16);
    return Semantics(
      button: true,
      hint: 'Erklärung öffnen',
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () => zeigeFachwort(context, wort, erklaerung),
        child: Padding(
          // A larger target without moving the text much.
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            wort,
            style: base.copyWith(
              decoration: TextDecoration.underline,
              decorationStyle: TextDecorationStyle.dotted,
              decorationColor: (base.color ?? _ink).withValues(alpha: 0.7),
              decorationThickness: 1.6,
            ),
          ),
        ),
      ),
    );
  }
}
