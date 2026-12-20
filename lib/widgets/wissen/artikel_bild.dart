// The picture at the top of an article, with its credit line below.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../utils/wb_network_image.dart';

class ArtikelBild extends StatelessWidget {
  const ArtikelBild({super.key, required this.url, this.nachweis = ''});

  final String url;
  final String nachweis;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image(
                image: wbNetworkImage(url),
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, __, ___) => const ColoredBox(
                  color: Color(0xFF1C1A18),
                  child: Center(
                    child: Icon(Icons.image_outlined,
                        color: Colors.white38, size: 32),
                  ),
                ),
              ),
            ),
          ),
          if (nachweis.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(nachweis,
                  style: const TextStyle(color: Colors.white60, fontSize: 12)),
            ),
        ],
      );
}
