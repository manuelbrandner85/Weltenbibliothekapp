// Generated picture from pages_extra/. Shows nothing at all while it is
// loading, missing or offline, so a page never has an empty frame.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../cinematic/wb_remote_asset.dart';

class KiBild extends StatelessWidget {
  const KiBild(this.datei,
      {super.key, this.text = 'Nachgestellt mit KI', this.verhaeltnis = 1});

  /// Path below pages_extra/.
  final String datei;

  /// Caption; has to say that the picture is made with AI.
  final String text;
  final double verhaeltnis;

  @override
  Widget build(BuildContext context) => Image.network(
        '${WBRemoteAsset.pagesBase}/$datei',
        excludeFromSemantics: true,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        frameBuilder: (_, child, frame, sync) => frame == null && !sync
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AspectRatio(
                        aspectRatio: verhaeltnis,
                        child: FittedBox(
                          fit: BoxFit.cover,
                          clipBehavior: Clip.hardEdge,
                          child: child,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(text,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14, height: 1.4)),
                  ],
                ),
              ),
      );
}
