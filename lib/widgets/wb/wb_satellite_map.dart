// Satellite map for all worlds: cloudless Sentinel-2 mosaic by EOX.
//
// Only the 2016 layer (s2cloudless_3857) is CC BY 4.0; newer ones are for
// non-commercial use. The credit must stay visible on the map.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter_map/flutter_map.dart';

const _base = 'https://tiles.maps.eox.at/wmts/1.0.0';

const wbSatelliteCreditText =
    'Sentinel-2 cloudless 2016 (cloudless.eox.at) von EOX, CC BY 4.0, '
    'enthält veränderte Copernicus-Daten · © OpenStreetMap';

/// Map layers for [FlutterMap.children], below the markers. With [credit]
/// off, the page shows [wbSatelliteCreditText] right next to the map.
List<Widget> wbSatelliteLayers(BuildContext context, {bool credit = true}) => [
      TileLayer(
        urlTemplate: '$_base/s2cloudless_3857/default/g/{z}/{y}/{x}.jpg',
        userAgentPackageName: 'com.weltenbibliothek.app',
        maxNativeZoom: 14,
        maxZoom: 19,
        retinaMode: RetinaMode.isHighDensity(context),
      ),
      // Borders and names.
      Opacity(
        opacity: 0.6,
        child: TileLayer(
          urlTemplate: '$_base/overlay_bright_3857/default/g/{z}/{y}/{x}.png',
          userAgentPackageName: 'com.weltenbibliothek.app',
          maxNativeZoom: 14,
          maxZoom: 19,
        ),
      ),
      if (credit) const WBSatelliteCredit(),
    ];

class WBSatelliteCredit extends StatelessWidget {
  const WBSatelliteCredit({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: RotatedBox(
        quarterTurns: 3,
        child: Container(
          color: const Color(0x80000000),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: const Text(
            wbSatelliteCreditText,
            style: TextStyle(color: Color(0xD9FFFFFF), fontSize: 12),
          ),
        ),
      ),
    );
  }
}

/// Enamel pin in a steel bezel.
class WBMapPin extends StatelessWidget {
  const WBMapPin({
    super.key,
    required this.color,
    this.icon,
    this.text,
    this.textColor,
    this.isSelected = false,
    this.label = '',
  });

  final Color color;
  final IconData? icon;

  /// Number on a cluster.
  final String? text;
  final Color? textColor;
  final bool isSelected;
  final String label;

  @override
  Widget build(BuildContext context) {
    // Calm enamel instead of signal colours.
    final hsl = HSLColor.fromColor(color.withValues(alpha: 1));
    final enamel = hsl
        .withSaturation(hsl.saturation * 0.72)
        .withLightness(hsl.lightness.clamp(0.28, 0.42))
        .toColor();
    final pin = Container(
      width: 38,
      height: 38,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF1EFEA),
            Color(0xFF8E8C88),
            Color(0xFF4A4947),
            Color(0xFFB9B6B0),
          ],
          stops: [0, 0.4, 0.72, 1],
        ),
        boxShadow: [
          const BoxShadow(
            color: Color(0xA6000000),
            blurRadius: 6,
            offset: Offset(2, 4),
          ),
          if (isSelected)
            const BoxShadow(color: Color(0x99FFF3D6), blurRadius: 12),
        ],
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-0.4, -0.5),
            radius: 1.05,
            colors: [
              Color.lerp(enamel, Colors.white, 0.38)!,
              enamel,
              Color.lerp(enamel, Colors.black, 0.45)!,
            ],
            stops: const [0, 0.45, 1],
          ),
        ),
        child: Center(
          child: text == null
              ? Icon(
                  icon,
                  color: Colors.white,
                  size: 18,
                  shadows: const [
                    Shadow(color: Color(0x99000000), offset: Offset(0, 1)),
                  ],
                )
              : Text(
                  text!,
                  style: TextStyle(
                    color: textColor ?? Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
        ),
      ),
    );
    return AnimatedScale(
      scale: isSelected ? 1.3 : 1,
      duration: const Duration(milliseconds: 180),
      child: label.isEmpty
          ? Center(child: pin)
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  pin,
                  const SizedBox(height: 2),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xCC111214),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      label.length > 10 ? '${label.substring(0, 9)}…' : label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
