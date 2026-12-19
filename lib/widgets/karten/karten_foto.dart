// Pictures of map places and the round photo markers.
// A picture is either a Wikimedia Commons address or, where Commons has no
// free photo, a picture made with a local image AI that ships with the app
// (assets/images/karten/...). Those are labelled "KI-Bild".

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:weltenbibliothek/widgets/wb/wb_satellite_map.dart';

import '../wb/wb_picture_credit.dart';
import '../wb_cached_image.dart';

bool kartenIstKiBild(String? url) =>
    url != null && url.startsWith('assets/images/karten/');

/// A picture of a place, from the app or from the network.
class KartenFoto extends StatelessWidget {
  const KartenFoto(
    this.url, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    if (kartenIstKiBild(url)) {
      final bild = Image.asset(
        url,
        width: width,
        height: height,
        fit: fit,
        cacheWidth:
            width == null || width!.isInfinite ? null : (width! * 3).round(),
        errorBuilder: (context, error, stack) =>
            SizedBox(width: width, height: height),
      );
      return borderRadius == null
          ? bild
          : ClipRRect(borderRadius: borderRadius!, child: bild);
    }
    return WbCachedImage(
      url,
      width: width,
      height: height,
      fit: fit,
      borderRadius: borderRadius,
      errorWidget: SizedBox(width: width, height: height),
    );
  }
}

/// Who made a picture: the Commons credit, or the KI note.
class KartenFotoNachweis extends StatelessWidget {
  const KartenFotoNachweis(this.url, {super.key});
  final String url;

  @override
  Widget build(BuildContext context) {
    if (!kartenIstKiBild(url)) return WbPictureCredit(url);
    return const Padding(
      padding: EdgeInsets.only(top: 4, bottom: 8),
      child: Text(
        'KI-Bild: mit einer lokalen Bild-KI gemacht, weil es kein freies Foto gibt.',
        style: TextStyle(color: Colors.white54, fontSize: 12),
      ),
    );
  }
}

/// Marker of a place: a small round photo in the colour of its category,
/// with the category icon and a tick once the place was visited.
class KartenMarker extends StatelessWidget {
  const KartenMarker({
    super.key,
    required this.farbe,
    required this.icon,
    this.bild,
    this.gewaehlt = false,
    this.besucht = false,
    this.leise = false,
  });

  final Color farbe;
  final IconData icon;
  final String? bild;
  final bool gewaehlt;
  final bool besucht;

  /// Places outside the current tour or answer are shown faint.
  final bool leise;

  @override
  Widget build(BuildContext context) {
    final b = bild;
    final groesse = gewaehlt ? 50.0 : 42.0;
    final innen = b == null
        ? WBMapPin(color: farbe, icon: icon, isSelected: gewaehlt)
        : Container(
            width: groesse,
            height: groesse,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black,
              border: Border.all(color: farbe, width: gewaehlt ? 3 : 2),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x99000000),
                    blurRadius: 6,
                    offset: Offset(0, 2)),
              ],
            ),
            child: ClipOval(
              child: KartenFoto(b, width: groesse, height: groesse),
            ),
          );
    return Opacity(
      opacity: leise ? 0.35 : 1,
      child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            innen,
            if (b != null)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: farbe,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black, width: 1.5),
                  ),
                  child: Icon(icon, size: 11, color: Colors.black),
                ),
              ),
            if (besucht)
              Positioned(
                left: 0,
                top: 0,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: farbe, width: 1.5),
                  ),
                  child: Icon(Icons.check, size: 12, color: farbe),
                ),
              ),
          ]),
    );
  }
}
