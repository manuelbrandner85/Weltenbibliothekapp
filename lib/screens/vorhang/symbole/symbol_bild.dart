// Symbol-Lexikon: the picture of a symbol. A render from the app, a free
// picture from Wikimedia Commons, the sign itself or a calm icon, whatever is
// there, so nothing is ever blank offline.

import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/symbole/symbol_lexikon.dart';
import '../../../widgets/wb/wb_craft.dart';
import '../../../widgets/wb/wb_remote_picture.dart';

/// Off in tests: pictures from the net are replaced by their stand-in.
bool symbolBilderAusNetz = true;

const _platte = Color(0xFF1B1416);

/// Commons drawings are often black on transparent, so they lie on paper.
const _papier = Color(0xFFEFE9DC);

class SymbolBildFlaeche extends StatelessWidget {
  const SymbolBildFlaeche({
    super.key,
    required this.width,
    required this.height,
    this.asset = '',
    this.zeichen = '',
    this.url = '',
    this.icon = Icons.category_outlined,
    this.netzZuerst = false,
    this.foto = false,
    this.radius = 12,
    this.label,
  });

  /// Small picture: the photo of an original comes first, then the render in
  /// the app, which works offline, then a drawing from Commons.
  SymbolBildFlaeche.klein(
    Symbolzeichen s, {
    Key? key,
    required double width,
    required double height,
  }) : this(
          key: key,
          width: width,
          height: height,
          asset: s.asset,
          zeichen: s.zeichen,
          url: s.bild?.vorschau ?? '',
          icon: symbolGruppe(s.gruppe)?.icon ?? Icons.category_outlined,
          netzZuerst: s.bild != null && s.bild!.foto && !s.bild!.uebersicht,
          foto: s.bild?.foto ?? false,
        );

  /// Large picture: the real thing from Commons comes first.
  SymbolBildFlaeche.gross(
    Symbolzeichen s, {
    Key? key,
    required double height,
  }) : this(
          key: key,
          width: double.infinity,
          height: height,
          asset: s.asset,
          zeichen: s.zeichen,
          url: s.bild?.voll ?? '',
          icon: symbolGruppe(s.gruppe)?.icon ?? Icons.category_outlined,
          netzZuerst: true,
          foto: s.bild?.foto ?? false,
          radius: 16,
          label: s.ohneBild ? null : 'Bild: ${s.name}',
        );

  final double width;
  final double height;
  final String asset;
  final String zeichen;
  final String url;
  final IconData icon;

  /// The picture from the net wins over the one in the app.
  final bool netzZuerst;

  /// Photos fill small tiles, drawings lie on paper.
  final bool foto;
  final double radius;

  /// Spoken description; without one the picture is decoration.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final ersatz = Center(child: _ersatz());
    final netz =
        symbolBilderAusNetz && url.isNotEmpty && (netzZuerst || asset.isEmpty);
    final flaeche = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: width,
        height: height,
        color: _platte,
        child: !netz
            ? ersatz
            : CachedNetworkImage(
                imageUrl: url,
                placeholder: (_, __) => ersatz,
                errorWidget: (_, __, ___) => ersatz,
                imageBuilder: (_, bild) => Container(
                  width: width,
                  height: height,
                  color: foto ? _platte : _papier,
                  padding: EdgeInsets.all(foto
                      ? 0
                      : height > 150
                          ? 14
                          : 6),
                  alignment: Alignment.center,
                  child: Image(
                    image: bild,
                    width: foto ? width : null,
                    height: foto ? height : null,
                    fit: foto && height <= 150 ? BoxFit.cover : BoxFit.contain,
                    filterQuality: FilterQuality.medium,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
      ),
    );
    final text = label;
    return text == null
        ? ExcludeSemantics(child: flaeche)
        : Semantics(
            image: true,
            label: text,
            child: ExcludeSemantics(child: flaeche),
          );
  }

  Widget _ersatz() {
    if (asset.startsWith('gezeichnet:')) {
      return SizedBox.square(
        dimension: height * 0.66,
        child: const CustomPaint(painter: ZirkelUndWinkel()),
      );
    }
    final zeichenOderIcon = _zeichenOderIcon();
    if (asset.isEmpty) return zeichenOderIcon;
    return WBRemotePicture(
      asset,
      width: height * 0.78,
      height: height * 0.78,
      fallback: Center(child: zeichenOderIcon),
    );
  }

  Widget _zeichenOderIcon() {
    // Below 20 px an icon stays a plain sign, larger ones become pictures.
    if (zeichen.isEmpty) {
      return Transform.scale(
        scale: (height / 48).clamp(1, 3).toDouble(),
        child: Icon(icon, size: 19, color: Colors.white38),
      );
    }
    final eigen = wbGlyph(zeichen);
    if (eigen != null) unawaited(loadWBSymbols());
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text.rich(
        TextSpan(text: eigen ?? zeichen),
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontSize: height * 0.5,
          height: 1.2,
          color: const Color(0xFFEBBE3A),
          fontFamily: eigen == null ? null : kWBSymbolFamily,
        ),
      ),
    );
  }
}

/// Square and compasses, laid out of brass and silver rods.
class ZirkelUndWinkel extends CustomPainter {
  const ZirkelUndWinkel();

  @override
  void paint(Canvas canvas, Size size) {
    Path line(List<double> p) => Path()
      ..moveTo(p[0] * size.width, p[1] * size.height)
      ..lineTo(p[2] * size.width, p[3] * size.height)
      ..lineTo(p[4] * size.width, p[5] * size.height);
    final dicke = size.shortestSide * 0.1;
    craftRod(canvas, line([0.08, 0.42, 0.5, 0.92, 0.92, 0.42]), dicke,
        metal: WBMetal.silber);
    craftRod(canvas, line([0.18, 0.88, 0.5, 0.08, 0.82, 0.88]), dicke);
  }

  @override
  bool shouldRepaint(ZirkelUndWinkel old) => false;
}
