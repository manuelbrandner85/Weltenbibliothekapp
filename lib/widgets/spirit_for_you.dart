// Last card of every Spirit result: what it means and one thing to do today.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../screens/energie/spirit_diary_screen.dart';
import 'wb/wb_box_decoration.dart';
import 'wb/wb_panel.dart';

/// Opens a Spirit tool by its title. Set by the Spirit tab.
void Function(BuildContext context, String title)? openSpiritTool;

class SpiritForYou extends StatelessWidget {
  const SpiritForYou({
    super.key,
    required this.meaning,
    required this.today,
    this.question,
    this.source,
    this.tool,
    this.toolLabel,
  });

  /// "Das heißt für dich", one to three plain sentences.
  final String meaning;

  /// "Das kannst du heute tun", one small concrete step.
  final String today;

  /// Asks for an answer that goes into the diary.
  final String? question;

  /// Name of the tool in the diary.
  final String? source;

  /// Title of the Spirit tool that helps with the step, and its button.
  final String? tool;
  final String? toolLabel;

  static const _head = TextStyle(
    color: Color(0xFFBB85FF),
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );
  static const _text =
      TextStyle(color: Color(0xFFF3ECE0), fontSize: 16, height: 1.5);

  Future<void> _answer(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await showSpiritNoteSheet(
      context,
      title: question!,
      tool: source,
      result: '$meaning\n$question',
    );
    if (saved) {
      messenger.showSnackBar(SnackBar(
          content: Text('Deine Antwort steht jetzt in deinem Tagebuch.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final open = openSpiritTool;
    return WBPanel(
      world: WBWorld.energie,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Das heißt für dich', style: _head),
            const SizedBox(height: 4),
            Text(meaning, style: _text),
            const SizedBox(height: 14),
            const Text('Das kannst du heute tun', style: _head),
            const SizedBox(height: 4),
            Text(today, style: _text),
            if (question != null) ...[
              const SizedBox(height: 14),
              const Text('Frage an dich', style: _head),
              const SizedBox(height: 4),
              Text(question!, style: _text),
            ],
            if (question != null || (tool != null && open != null))
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Wrap(
                  spacing: 8,
                  children: [
                    if (tool != null && open != null)
                      _button(Icons.play_arrow_rounded, toolLabel ?? tool!,
                          () => open(context, tool!)),
                    if (question != null)
                      _button(Icons.edit, 'Antwort aufschreiben',
                          () => _answer(context)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _button(IconData icon, String label, VoidCallback onTap) =>
      TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFFBB85FF),
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.only(right: 12),
        ),
        onPressed: onTap,
        icon: Icon(icon, size: 19),
        label: Text(label),
      );
}
