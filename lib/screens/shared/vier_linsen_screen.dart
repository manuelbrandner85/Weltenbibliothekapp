// "Vier Linsen": one subject with its picture, seen from all four worlds.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/erklaert/erklaert_modell.dart';
import '../../data/vier_linsen.dart';
import '../../services/cross_world_topics_service.dart';
import '../../widgets/global_search_sheet.dart';
import '../../widgets/wb/wb_world_home.dart';
import 'akten/akten_screen.dart';
import 'erklaert/verweis_zeile.dart';

class VierLinsenScreen extends StatelessWidget {
  final CrossWorldTopic topic;
  const VierLinsenScreen({super.key, required this.topic});

  // World order and colors, same identity as the rest of the app.
  static const _welten = [
    'materie',
    'energie',
    'vorhang',
    'ursprung',
  ];
  static const _farben = {
    'materie': Color(0xFF1970FF),
    'energie': Color(0xFF9E38FF),
    'vorhang': Color(0xFFEBBE3A),
    'ursprung': Color(0xFF00E9BB),
  };
  static const _namen = {
    'materie': 'Materie',
    'energie': 'Energie',
    'vorhang': 'Vorhang',
    'ursprung': 'Ursprung',
  };
  static const _worum = {
    'materie': 'Was man sehen und messen kann',
    'energie': 'Was man spüren und üben kann',
    'vorhang': 'Was dahintersteckt',
    'ursprung': 'Was die Alten erzählten',
  };

  @override
  Widget build(BuildContext context) {
    final linse = linseZu(topic.slug);
    final bild = linse?.bild;
    final kurz = topic.subtitle;
    return WBSubPage(
      world: WBWorld.neutral,
      title: topic.title,
      children: [
        if (bild != null) AktenBildKarte(WBWorld.neutral, bild),
        if (kurz != null && kurz.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Text(
              kurz,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.86),
                fontSize: 17,
                height: 1.4,
              ),
            ),
          ),
        for (final w in _welten)
          if (topic.lenses[w] case final text?)
            _blick(w, text, linse?.wege[w]),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            icon: const Icon(Icons.search, color: Colors.white70),
            label: Text(
              'Alles zu „${topic.title}“ in der App',
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
            onPressed: () =>
                GlobalSearchSheet.open(context, frage: topic.title),
          ),
        ),
      ],
    );
  }

  Widget _blick(String welt, String text, Verweis? weg) {
    final farbe = _farben[welt] ?? Colors.white;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DecoratedBox(
        decoration: WBBoxDecoration(
          color: const Color(0xFF101114),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 2,
                children: [
                  Text(
                    _namen[welt] ?? welt,
                    style: TextStyle(
                      color: Color.lerp(farbe, Colors.white, 0.35),
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    _worum[welt] ?? '',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                text,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.86),
                  fontSize: 15.5,
                  height: 1.5,
                ),
              ),
              if (weg != null && verweisGibtEs(weg)) VerweisZeile(weg),
            ],
          ),
        ),
      ),
    );
  }
}
