// "Durchschaut?": everyday scenes, find the trick, then a good answer.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/everyday_tricks.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/live/live_picture.dart';
import 'bilder_luegen_screen.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/ki_bild.dart';

const _gold = Color(0xFFEBBE3A);

/// Picture, text and choices of a scene. [count] shows how others answered.
class TrickSceneView extends StatelessWidget {
  const TrickSceneView({
    super.key,
    required this.scene,
    required this.chosen,
    required this.onChoose,
    this.count,
  });

  final TrickScene scene;
  final String? chosen;
  final ValueChanged<String> onChoose;
  final int Function(String trick)? count;

  @override
  Widget build(BuildContext context) {
    final right = tricks[scene.trick]!;
    const text = TextStyle(color: Colors.white, fontSize: 16, height: 1.4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (scene.ki case final ki?)
          KiBild(ki, verhaeltnis: 4 / 3)
        else ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 960 / 657,
              child: LivePicture(scene.asset, shade: 0),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(scene.text, style: text),
        const SizedBox(height: 8),
        for (final key in scene.choices)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                alignment: Alignment.centerLeft,
                minimumSize: const Size.fromHeight(48),
                foregroundColor: Colors.white,
                disabledForegroundColor:
                    key == scene.trick ? Colors.white : Colors.white60,
                side: BorderSide(
                  width: chosen != null && key == scene.trick ? 2 : 1,
                  color: chosen != null && key == scene.trick
                      ? _gold
                      : Colors.white24,
                ),
              ),
              onPressed: chosen == null ? () => onChoose(key) : null,
              child: Text([
                tricks[key]!.name,
                if (chosen != null && key == scene.trick) 'richtig',
                if (chosen == key && key != scene.trick) 'deine Wahl',
                if (chosen != null && count != null) '${count!(key)} ×',
              ].join(', ')),
            ),
          ),
        if (chosen != null) ...[
          const SizedBox(height: 12),
          Text(right.explain, style: text),
          const SizedBox(height: 8),
          Text('Gute Antwort: „${right.answers.first}“', style: text),
          const SizedBox(height: 14),
          const Text('So wäre es weitergegangen',
              style: TextStyle(
                  color: _gold, fontSize: 16, fontWeight: FontWeight.w600)),
          for (final key in [
            chosen!,
            for (final k in scene.choices)
              if (k != chosen) k,
          ])
            if (scene.folgen[key] case final folge?)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(
                        text: '${tricks[key]!.name}'
                            '${key == chosen ? ' (deine Wahl)' : ''}: ',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    TextSpan(text: folge),
                  ]),
                  style: text,
                ),
              ),
        ],
      ],
    );
  }
}

class SeeThroughScreen extends StatefulWidget {
  const SeeThroughScreen({super.key});

  @override
  State<SeeThroughScreen> createState() => _SeeThroughScreenState();
}

class _SeeThroughScreenState extends State<SeeThroughScreen> {
  int _at = 0;
  int _right = 0;
  String? _chosen;

  void _choose(String key) => setState(() {
        _chosen = key;
        if (key == trickScenes[_at].trick) _right++;
      });

  @override
  Widget build(BuildContext context) {
    final done = _at >= trickScenes.length;
    const text = TextStyle(color: Colors.white, fontSize: 18, height: 1.4);
    final button = FilledButton.styleFrom(
      backgroundColor: _gold,
      foregroundColor: Colors.black,
      minimumSize: const Size.fromHeight(52),
    );
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Durchschaut?',
      children: done
          ? [
              Text(
                'Du hast $_right von ${trickScenes.length} Szenen durchschaut.',
                style: text,
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: button,
                onPressed: () => setState(() {
                  _at = 0;
                  _right = 0;
                }),
                child: const Text('Noch einmal'),
              ),
              const SizedBox(height: 12),
              WBLinkRow(
                accent: _gold,
                link: WBTodayLink(
                  icon: Icons.photo_library_outlined,
                  label: 'Wenn Bilder lügen',
                  sub: 'Das zweite Spiel: gefälschte Fotos durchschauen',
                  onTap: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const BilderLuegenScreen()),
                  ),
                ),
              ),
            ]
          : [
              Text(
                'Szene ${_at + 1} von ${trickScenes.length}: '
                '${trickScenes[_at].title}',
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 12),
              TrickSceneView(
                key: ValueKey(_at),
                scene: trickScenes[_at],
                chosen: _chosen,
                onChoose: _choose,
              ),
              if (_chosen != null) ...[
                const SizedBox(height: 16),
                FilledButton(
                  style: button,
                  onPressed: () => setState(() {
                    _at++;
                    _chosen = null;
                  }),
                  child: const Text('Weiter'),
                ),
              ],
            ],
    );
  }
}
