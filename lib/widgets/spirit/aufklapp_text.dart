// Long Spirit texts: a short version on top, the rest opens on a tap.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

const _ink = Color(0xFFF3ECE0);
const _accent = Color(0xFFBB85FF);

class AufklappText extends StatefulWidget {
  const AufklappText({
    super.key,
    required this.kurz,
    required this.lang,
    this.titel,
  });

  /// Always visible, one to three sentences.
  final String kurz;

  /// Shown below [kurz] after "Mehr lesen".
  final String lang;

  /// Optional heading above the text.
  final String? titel;

  @override
  State<AufklappText> createState() => _AufklappTextState();
}

class _AufklappTextState extends State<AufklappText> {
  bool _offen = false;

  static const _text = TextStyle(color: _ink, fontSize: 16, height: 1.5);

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.titel case final titel? when titel.trim().isNotEmpty) ...[
          Text(
            titel,
            style: const TextStyle(
              color: _accent,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
        ],
        Text(widget.kurz, style: _text),
        if (lang.isNotEmpty) ...[
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _offen
                ? Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(lang, style: _text),
                  )
                : const SizedBox.shrink(),
          ),
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: _accent,
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.only(right: 12),
            ),
            onPressed: () => setState(() => _offen = !_offen),
            icon:
                Icon(_offen ? Icons.expand_less : Icons.expand_more, size: 20),
            label: Text(_offen ? 'Weniger anzeigen' : 'Mehr lesen'),
          ),
        ],
      ],
    );
  }
}
