// One piece of news: photo, what it is, where to find it.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/neuigkeiten.dart';
import '../wb/wb_remote_picture.dart';

const _gold = Color(0xFFC9A84C);

class NewsItemCard extends StatelessWidget {
  const NewsItemCard(
      {super.key, required this.item, this.onTry, this.compact = false});

  final NewsItem item;

  /// Opens the new thing; no button when null.
  final VoidCallback? onTry;

  /// Smaller photo, for the update dialog.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final photoSide = compact ? 72.0 : 104.0;
    final fallback = Container(color: const Color(0xFF22242A));
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF15161A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.photo != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: WBRemotePicture(
                item.photo!,
                width: photoSide,
                height: photoSide * 1.23,
                fit: BoxFit.cover,
                fallback: fallback,
              ),
            ),
          if (item.photo != null) const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 15 : 17,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(item.what,
                    style: TextStyle(
                        color: Colors.white70,
                        fontSize: compact ? 13.5 : 14.5,
                        height: 1.45)),
                if (item.where.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child:
                            Icon(Icons.place_outlined, size: 16, color: _gold),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(item.where,
                            style: const TextStyle(
                                color: _gold, fontSize: 13.5, height: 1.35)),
                      ),
                    ],
                  ),
                ],
                if (onTry != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: onTry,
                      style: TextButton.styleFrom(
                        foregroundColor: _gold,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 40),
                      ),
                      child: const Text('Ausprobieren',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
