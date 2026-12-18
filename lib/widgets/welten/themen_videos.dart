// "Videos dazu": archive videos linked to one page through
// archive_videos.module_code (for example 'unseen:Poltergeist' or
// 'akte:raetsel_nuernberg'). Shows nothing when no video is linked.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../screens/shared/mediathek_screen.dart' show ArchivVideoScreen;
import '../../services/archive_video_service.dart';

class ThemenVideos extends StatefulWidget {
  const ThemenVideos({
    super.key,
    required this.code,
    this.farbe = const Color(0xFFE8D6A0),
  });

  /// Value of archive_videos.module_code for this page.
  final String code;
  final Color farbe;

  @override
  State<ThemenVideos> createState() => _ThemenVideosState();
}

class _ThemenVideosState extends State<ThemenVideos> {
  late final Future<List<ArchiveVideo>> _videos =
      ArchiveVideoService.instance.fetchForPage(widget.code);

  @override
  Widget build(BuildContext context) => FutureBuilder<List<ArchiveVideo>>(
        future: _videos,
        builder: (context, snap) {
          final list = snap.data ?? const <ArchiveVideo>[];
          if (list.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                'Videos dazu',
                style: TextStyle(color: widget.farbe, fontSize: 16),
              ),
              const SizedBox(height: 8),
              for (final v in list) _VideoZeile(video: v, farbe: widget.farbe),
            ],
          );
        },
      );
}

class _VideoZeile extends StatelessWidget {
  const _VideoZeile({required this.video, required this.farbe});

  final ArchiveVideo video;
  final Color farbe;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Video abspielen: ${video.title}',
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => ArchivVideoScreen(video: video, primary: farbe),
          )),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 128,
                    height: 72,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: video.effectiveThumbnail,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) =>
                              const ColoredBox(color: Colors.black26),
                        ),
                        const Center(
                          child: Icon(
                            Icons.play_circle_fill,
                            color: Colors.white70,
                            size: 30,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    video.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 14, height: 1.3),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
