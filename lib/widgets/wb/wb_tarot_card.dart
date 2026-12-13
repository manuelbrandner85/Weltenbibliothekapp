// Photoreal tarot card (tools/blender/tarot.py, 360x560 incl. title).
//
// Ids: 'back', 'major_0'..'major_21' and '<suit>_1'..'<suit>_14', the same
// as TarotCard.fullId. [fallback] is the drawn card until the render is there.

import 'package:flutter/material.dart';

import '../../services/tarot_stil.dart';
import 'wb_bild_kachel.dart';
import 'wb_remote_picture.dart';

class WBTarotCard extends StatelessWidget {
  const WBTarotCard(
    this.id, {
    super.key,
    required this.height,
    required this.fallback,
    this.semanticLabel,
  });

  static const double aspect = 360 / 560;

  /// Major arcana in card order, for decks that only know the German name.
  static const List<String> _majorNames = [
    'Der Narr',
    'Der Magier',
    'Die Hohepriesterin',
    'Die Herrscherin',
    'Der Herrscher',
    'Der Hierophant',
    'Die Liebenden',
    'Der Wagen',
    'Die Kraft',
    'Der Eremit',
    'Das Rad',
    'Die Gerechtigkeit',
    'Der Gehängte',
    'Der Tod',
    'Die Mäßigung',
    'Der Teufel',
    'Der Turm',
    'Der Stern',
    'Der Mond',
    'Die Sonne',
    'Das Gericht',
    'Die Welt',
  ];

  /// Id for a German major arcana [name], or null if unknown.
  static String? idForMajor(String name) {
    final i = _majorNames.indexOf(name);
    return i < 0 ? null : 'major_$i';
  }

  final String id;
  final double height;
  final Widget fallback;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    // Only the faces are scanned.
    if (id == 'back') return _eigene();
    ladeTarotStil();
    return ValueListenableBuilder<bool>(
      valueListenable: tarotOriginal,
      builder: (_, original, __) => original
          ? WBBildKachel(
              'tarot/$id.webp',
              breite: height * aspect,
              hoehe: height,
              fit: BoxFit.contain,
              radius: 4,
              fallback: _eigene(),
              label: semanticLabel,
            )
          : _eigene(),
    );
  }

  Widget _eigene() => WBRemotePicture(
        'assets/images/tarot/$id.webp',
        width: height * aspect,
        height: height,
        fallback: fallback,
        semanticLabel: semanticLabel,
      );
}
