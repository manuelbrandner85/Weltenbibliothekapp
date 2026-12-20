// Pictures of map places and the round photo markers.
// A picture is either a Wikimedia Commons address or, where Commons has no
// free photo, a picture made with a local image AI that ships with the app
// (assets/images/karten/...). Those are labelled "KI-Bild".

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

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

/// Preview of a Wikimedia picture in another width. Only widths Wikimedia
/// serves are allowed, see karten_bildnachweise.dart. Other addresses stay.
String kartenVorschau(String url, int breite) {
  if (!url.contains('wikimedia.org') || !url.contains('/thumb/')) return url;
  return url.replaceFirstMapped(
      RegExp(r'/((?:[a-z0-9-]+-)?)(\d+)px-([^/]+)$'), (m) {
    final da = int.parse(m[2]!);
    return da <= breite ? m[0]! : '/${m[1]}${breite}px-${m[3]}';
  });
}

/// Size of a place marker. The tip of the pin stands [kartenMarkerSpitze]
/// below the top; the name hangs under it.
const kartenMarkerBreite = 128.0;
const kartenMarkerHoehe = 112.0;
const kartenMarkerSpitze = 72.0;

/// Puts the tip of the pin, not its middle, on the place.
const kartenMarkerLage = Alignment(
    0, 2 * (kartenMarkerHoehe - kartenMarkerSpitze) / kartenMarkerHoehe - 1);

/// Marker of a place: a photo in a steel pin that stands on the map, with
/// the sign of its category, a tick once the place was visited, and below
/// it the name with year or country.
class KartenMarker extends StatelessWidget {
  const KartenMarker({
    super.key,
    required this.farbe,
    required this.icon,
    this.bild,
    this.name = '',
    this.zeile = '',
    this.weltFarbe,
    this.gewaehlt = false,
    this.besucht = false,
    this.leise = false,
  });

  final Color farbe;
  final IconData icon;
  final String? bild;
  final String name;

  /// Second line under the name: year, country.
  final String zeile;

  /// Ring in the colour of the world, on the map of all four worlds.
  final Color? weltFarbe;
  final bool gewaehlt;
  final bool besucht;

  /// Places outside the current tour or answer are shown faint.
  final bool leise;

  @override
  Widget build(BuildContext context) {
    final b = bild;
    final ring = weltFarbe ?? farbe;
    return Opacity(
      opacity: leise ? 0.35 : 1,
      child: SizedBox(
        width: kartenMarkerBreite,
        height: kartenMarkerHoehe,
        child: Column(children: [
          AnimatedScale(
            scale: gewaehlt ? 1.0 : 0.86,
            alignment: Alignment.bottomCenter,
            duration: const Duration(milliseconds: 180),
            child: SizedBox(
              width: 64,
              height: kartenMarkerSpitze,
              child: CustomPaint(
                painter: _NadelMaler(ring, gewaehlt),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: 8,
                    top: 7,
                    child: SizedBox.square(
                      dimension: 48,
                      child: ClipOval(
                        child: Stack(fit: StackFit.expand, children: [
                          _emaille(),
                          if (b != null)
                            KartenFoto(kartenVorschau(b, 250),
                                width: 48, height: 48),
                          const _Glanz(),
                        ]),
                      ),
                    ),
                  ),
                  if (b != null)
                    Positioned(
                      right: -2,
                      bottom: 14,
                      child: _siegel(icon, farbe, _dunkel(farbe)),
                    ),
                  if (besucht)
                    Positioned(
                      left: -2,
                      top: 0,
                      child: _siegel(Icons.check, Colors.white, Colors.black),
                    ),
                ]),
              ),
            ),
          ),
          if (name.isNotEmpty) Flexible(child: _schild()),
        ]),
      ),
    );
  }

  static Color _dunkel(Color f) =>
      f.computeLuminance() > 0.35 ? Colors.black : Colors.white;

  /// Enamel disc with the category sign; the photo lies above it.
  Widget _emaille() {
    final hsl = HSLColor.fromColor(farbe.withValues(alpha: 1));
    final grund = hsl
        .withSaturation(hsl.saturation * 0.7)
        .withLightness(hsl.lightness.clamp(0.26, 0.4))
        .toColor();
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-0.4, -0.5),
          radius: 1.1,
          colors: [
            Color.lerp(grund, Colors.white, 0.3)!,
            grund,
            Color.lerp(grund, Colors.black, 0.5)!,
          ],
          stops: const [0, 0.45, 1],
        ),
      ),
      child: Icon(icon, color: Colors.white, size: 24),
    );
  }

  Widget _siegel(IconData zeichen, Color grund, Color vorn) => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(grund, Colors.white, 0.35)!,
              grund,
              Color.lerp(grund, Colors.black, 0.3)!,
            ],
          ),
          border: Border.all(color: const Color(0xFF15130F), width: 1.5),
          boxShadow: const [
            BoxShadow(
                color: Color(0x80000000), blurRadius: 3, offset: Offset(1, 2)),
          ],
        ),
        child: Icon(zeichen, size: 13, color: vorn),
      );

  Widget _schild() => Container(
        margin: const EdgeInsets.only(top: 2),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xD9100F0D),
          borderRadius: BorderRadius.circular(6),
        ),
        // Names on a map keep their size, like the names printed on it.
        child: MediaQuery.withNoTextScaling(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    height: 1.2,
                    fontWeight: FontWeight.w600)),
            if (zeile.isNotEmpty)
              Text(zeile,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Color(0xFFD5CFC4), fontSize: 11, height: 1.2)),
          ]),
        ),
      );
}

/// Light falling on the glass over the photo.
class _Glanz extends StatelessWidget {
  const _Glanz();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0x40FFFFFF), Color(0x00FFFFFF), Color(0x33000000)],
            stops: [0, 0.42, 1],
          ),
        ),
      );
}

/// Steel pin with a coloured inner ring, its shadow lying on the ground.
class _NadelMaler extends CustomPainter {
  const _NadelMaler(this.farbe, this.gewaehlt);
  final Color farbe;
  final bool gewaehlt;

  @override
  void paint(Canvas canvas, Size size) {
    final mitte = Offset(size.width / 2, 31);
    const r = 29.0;
    final spitze = Offset(size.width / 2, size.height - 2);

    // The sun stands top left, so the shadow falls to the right.
    canvas.save();
    canvas.translate(spitze.dx, spitze.dy);
    canvas.skew(-0.55, 0);
    canvas.scale(1, 0.36);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(2, -26), width: 34, height: 58),
      Paint()
        ..color = const Color(0x8C000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.restore();

    final form = Path()
      ..moveTo(spitze.dx, spitze.dy)
      ..quadraticBezierTo(
          mitte.dx - 5, mitte.dy + r + 2, mitte.dx - 17, mitte.dy + 23)
      ..arcToPoint(Offset(mitte.dx + 17, mitte.dy + 23),
          radius: const Radius.circular(r), largeArc: true)
      ..quadraticBezierTo(
          mitte.dx + 5, mitte.dy + r + 2, spitze.dx, spitze.dy)
      ..close();
    if (gewaehlt) {
      canvas.drawPath(
        form,
        Paint()
          ..color = farbe.withValues(alpha: 0.9)
          ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 10),
      );
    }
    canvas.drawPath(
      form,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF4F2EC),
            Color(0xFFA7A49E),
            Color(0xFF5A5854),
            Color(0xFFCBC8C1),
            Color(0xFF6B6964),
          ],
          stops: [0, 0.3, 0.6, 0.82, 1],
        ).createShader(form.getBounds()),
    );
    canvas.drawPath(
      form,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = const Color(0xB3000000),
    );
    canvas.drawCircle(mitte, 25.6, Paint()..color = farbe);
    canvas.drawCircle(
      mitte,
      24.2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0x99000000),
    );
  }

  @override
  bool shouldRepaint(_NadelMaler alt) =>
      alt.farbe != farbe || alt.gewaehlt != gewaehlt;
}

/// Several places close together: up to three of their photos in a fan and
/// how many there are.
class KartenStapel extends StatelessWidget {
  const KartenStapel({
    super.key,
    required this.bilder,
    required this.anzahl,
    required this.farbe,
  });

  final List<String> bilder;
  final int anzahl;
  final Color farbe;

  static const groesse = Size(76, 76);

  @override
  Widget build(BuildContext context) {
    final b = bilder.take(3).toList();
    const lagen = [Offset(10, 4), Offset(-10, 4), Offset(0, -6)];
    const dreh = [0.2, -0.2, 0.0];
    return Semantics(
      button: true,
      label: '$anzahl Orte nah beieinander, antippen zum Vergrößern',
      excludeSemantics: true,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < 3; i++)
            Transform.translate(
              offset: lagen[i],
              child: Transform.rotate(
                angle: dreh[i],
                child: Container(
                  width: 44,
                  height: 44,
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFEBE2),
                    borderRadius: BorderRadius.circular(7),
                    boxShadow: const [
                      BoxShadow(
                          color: Color(0x99000000),
                          blurRadius: 5,
                          offset: Offset(2, 3)),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: ColoredBox(
                      color: Color.lerp(farbe, Colors.black, 0.45)!,
                      child: i + b.length >= 3
                          ? KartenFoto(
                              kartenVorschau(b[i + b.length - 3], 120),
                              width: 39,
                              height: 39)
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: 2,
            child: Container(
              constraints: const BoxConstraints(minWidth: 30, minHeight: 22),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: const Color(0xF2141310),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: farbe, width: 1.5),
              ),
              child: MediaQuery.withNoTextScaling(
                child: Text('$anzahl',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        height: 1.2,
                        fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A marker that remembers its picture, so a cluster can show it.
class KartenPunkt extends Marker {
  const KartenPunkt({
    required super.point,
    required super.child,
    super.key,
    this.bild,
  }) : super(
          width: kartenMarkerBreite,
          height: kartenMarkerHoehe,
          alignment: kartenMarkerLage,
        );

  final String? bild;
}

/// Marker layer of all world maps: pins that gather into photo stacks.
Widget kartenMarkerLageBauen(List<KartenPunkt> punkte, Color farbe) =>
    MarkerClusterLayerWidget(
      options: MarkerClusterLayerOptions(
        maxClusterRadius: punkte.length < 10 ? 40 : 96,
        size: KartenStapel.groesse,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(64),
        maxZoom: 15,
        markers: punkte,
        builder: (context, marker) => KartenStapel(
          bilder: [
            for (final m in marker)
              if (m is KartenPunkt && m.bild != null) m.bild!,
          ],
          anzahl: marker.length,
          farbe: farbe,
        ),
      ),
    );
