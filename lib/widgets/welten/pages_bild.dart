// Picture next to the web build (pages_extra), with a calm stand-in.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../cinematic/wb_remote_asset.dart';

class PagesBild extends StatelessWidget {
  const PagesBild(this.datei,
      {super.key, this.fit = BoxFit.cover, this.width, this.height});

  /// Path below pages_extra/.
  final String datei;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => Image.network(
        '${WBRemoteAsset.pagesBase}/$datei',
        fit: fit,
        width: width,
        height: height,
        excludeFromSemantics: true,
        errorBuilder: (_, __, ___) => SizedBox(
          width: width,
          height: height,
          child: const ColoredBox(
            color: Color(0xFF15161A),
            child: Center(
              child: Icon(Icons.image_outlined, color: Colors.white38),
            ),
          ),
        ),
      );
}
