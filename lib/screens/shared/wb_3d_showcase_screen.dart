import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../widgets/cinematic/wb_turntable.dart';

/// 3D-Galerie: in Blender gerenderte Modelle als drehbare Turntables
/// (tools/blender). Wischen dreht das Modell.
class Wb3DShowcaseScreen extends StatefulWidget {
  const Wb3DShowcaseScreen({super.key});

  @override
  State<Wb3DShowcaseScreen> createState() => _Wb3DShowcaseScreenState();
}

class _Wb3DShowcaseScreenState extends State<Wb3DShowcaseScreen> {
  // (Label, Atlas, Akzentfarbe, Frames, Spalten)
  static const _models = <(String, String, Color, int, int)>[
    (
      'Chakra-Körper',
      'assets/models/turntables/chakra_body.webp',
      Color(0xFFC084FC),
      36,
      6
    ),
    (
      'Erde',
      'assets/models/turntables/globe_materie.webp',
      Color(0xFF2F7DFF),
      36,
      6
    ),
    (
      'Merkaba',
      'assets/models/turntables/sacred_merkaba.webp',
      Color(0xFFFFD479),
      36,
      6
    ),
    (
      'Metatron',
      'assets/models/turntables/sacred_metatron.webp',
      Color(0xFF5EEAD4),
      36,
      6
    ),
    (
      'Blume des Lebens',
      'assets/models/turntables/sacred_flower_of_life.webp',
      Color(0xFFFFD479),
      36,
      6
    ),
    (
      'Dodekaeder',
      'assets/models/turntables/sacred_dodecahedron.webp',
      Color(0xFFC084FC),
      36,
      6
    ),
    (
      'Amethyst',
      'assets/models/turntables/crystal_amethyst.webp',
      Color(0xFFB14DFF),
      24,
      6
    ),
  ];

  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final m = _models[_i];
    return WBScaffold(
      backgroundColor: const Color(0xFF000004),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Text('3D-Schaufenster'),
      ),
      body: Column(
        children: [
          Expanded(
            child: WBTurntableStage(
              atlas: m.$2,
              frames: m.$4,
              columns: m.$5,
              accent: m.$3,
              semanticLabel: '3D-Modell ${m.$1}',
            ),
          ),
          SafeArea(
            top: false,
            child: SizedBox(
              height: 56,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _models.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final sel = i == _i;
                  final c = _models[i].$3;
                  return Center(
                    child: GestureDetector(
                      onTap: () => setState(() => _i = i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        height: 38,
                        alignment: Alignment.center,
                        decoration: WBBoxDecoration(
                          color: sel
                              ? c.withValues(alpha: 0.20)
                              : Colors.white.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(19),
                          border: Border.all(color: sel ? c : Colors.white12),
                        ),
                        child: Text(
                          _models[i].$1,
                          style: TextStyle(
                            color: sel ? c : Colors.white54,
                            fontSize: 14,
                            fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
