// "What do you need?": one theme, one mantra, how to say it, practise now.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../data/mantras_extended.dart';
import '../data/spirit_practice.dart';
import 'spirit_for_you.dart';
import 'wb/wb_box_decoration.dart';
import 'wb/wb_panel.dart';
import 'wb/wb_tabs.dart';

/// Opens Mantra-Praxis with [mantra]. Nothing without the Spirit tab.
class PractiseMantraButton extends StatelessWidget {
  const PractiseMantraButton(this.mantra, {super.key});

  final MantraEntry mantra;

  @override
  Widget build(BuildContext context) {
    final open = openSpiritTool;
    if (open == null) return const SizedBox.shrink();
    return FilledButton.icon(
      onPressed: () {
        mantraToPractice = mantra;
        open(context, 'Mantra-Praxis');
      },
      icon: const Icon(Icons.play_arrow_rounded),
      label: const Text('Jetzt üben'),
    );
  }
}

class MantraThemePicker extends StatefulWidget {
  const MantraThemePicker({super.key});

  @override
  State<MantraThemePicker> createState() => _MantraThemePickerState();
}

class _MantraThemePickerState extends State<MantraThemePicker> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final theme = mantraThemes[_index];
    final m = mantraOf(theme);
    const text = TextStyle(color: Colors.white70, fontSize: 16, height: 1.4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Was brauchst du gerade?',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        WBTabs(
          world: WBWorld.energie,
          labels: [for (final t in mantraThemes) t.label],
          selected: _index,
          onSelected: (i) => setState(() => _index = i),
        ),
        const SizedBox(height: 12),
        WBPanel(
          world: WBWorld.energie,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                m.translit,
                style: const TextStyle(
                  color: Color(0xFFF3ECE0),
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(m.simpleTranslation.replaceFirst(' -- ', ', '), style: text),
              const SizedBox(height: 10),
              Text('So sprichst du es: ${m.pronunciation}', style: text),
              const SizedBox(height: 10),
              const Text(
                'Setz dich bequem hin. Atme ein und sprich das Mantra beim '
                'Ausatmen, erst laut, dann leise. Neun Wiederholungen reichen '
                'für den Anfang.',
                style: text,
              ),
              const SizedBox(height: 12),
              PractiseMantraButton(m),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SpiritForYou(meaning: theme.meaning, today: theme.today),
      ],
    );
  }
}
