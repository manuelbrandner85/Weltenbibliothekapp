// Erweiterung 2 "Vier Linsen": shows a single topic through all four worlds.
// Pure presentation -- one colored panel per world with its perspective.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/app_suche/app_suche_quellen.dart';
import '../../services/cross_world_topics_service.dart';
import '../../widgets/global_search_sheet.dart';
import '../../widgets/wb/wb_emoji_icon.dart';

/// Where the sentence of Ursprung leads, per topic: source and id of the
/// search register, then the words on the button.
const ursprungZiele = {
  'mond': ('werkzeug', 'ursprung/Sternenhimmel heute', 'Den Mond heute sehen'),
  'schlange': ('lehre', 'gilgamesch/7', 'Gilgamesch und die Schlange'),
  'wasser': ('lehre', 'gilgamesch/6', 'Die Sintflut im Gilgamesch-Epos'),
  'tod-wiedergeburt': ('lehre', 'upanishaden/4', 'Karma in den Upanishaden'),
};

class VierLinsenScreen extends StatelessWidget {
  final CrossWorldTopic topic;
  const VierLinsenScreen({super.key, required this.topic});

  // World order + colors + labels (same identity as the rest of the app).
  static const List<String> _worldOrder = [
    'materie',
    'energie',
    'vorhang',
    'ursprung',
  ];
  static const Map<String, Color> _worldColors = {
    'materie': Color(0xFF1970FF),
    'energie': Color(0xFF9E38FF),
    'vorhang': Color(0xFFEBBE3A),
    'ursprung': Color(0xFF00E9BB),
  };
  static const Map<String, String> _worldLabels = {
    'materie': 'MATERIE',
    'energie': 'ENERGIE',
    'vorhang': 'VORHANG',
    'ursprung': 'URSPRUNG',
  };
  static const Map<String, String> _worldTaglines = {
    'materie': 'Das Sichtbare & Belegbare',
    'energie': 'Das Spirituelle & Energetische',
    'vorhang': 'Das Verborgene & Symbolische',
    'ursprung': 'Das Ursprüngliche & Mythische',
  };

  @override
  Widget build(BuildContext context) {
    final entries = _worldOrder.where((w) => topic.lenses[w] != null).toList();
    return WBScaffold(
      backgroundColor: const Color(0xFF050505),
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(),
        backgroundColor: const Color(0xFF050505),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'Vier Blickwinkel',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w300,
            fontSize: 16,
            letterSpacing: 0,
            color: Colors.white,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          for (final w in entries) ...[
            _buildLensPanel(context, w, topic.lenses[w]!),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        WBEmojiIcon(topic.emoji ?? '🔆', size: 48),
        const SizedBox(height: 12),
        Text(
          topic.title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (topic.subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            topic.subtitle!,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text(
          'Ein Thema, vier Blickwinkel.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: 14,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }

  /// Straight to the content, or to the search when there is no fixed one.
  Widget _weiter(BuildContext context, Color color) {
    final ziel = ursprungZiele[topic.slug];
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        icon: Icon(Icons.arrow_forward_rounded, color: color),
        label: Text(
          ziel?.$3 ?? 'Alles zu „${topic.title}“ in der App',
          style: const TextStyle(color: Colors.white, fontSize: 15),
        ),
        onPressed: () async {
          if (ziel != null &&
              await appSuche.oeffne(context, ziel.$1, ziel.$2)) {
            return;
          }
          if (!context.mounted) return;
          await GlobalSearchSheet.open(context, frage: topic.title);
        },
      ),
    );
  }

  Widget _buildLensPanel(BuildContext context, String world, String text) {
    final color = _worldColors[world] ?? Colors.white;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: WBBoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.14),
            color.withValues(alpha: 0.04),
            const Color(0xFF0A0A0A),
          ],
        ),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.12),
            blurRadius: 22,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 16,
                decoration: WBBoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [BoxShadow(color: color, blurRadius: 8)],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                _worldLabels[world] ?? world,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 13),
            child: Text(
              _worldTaglines[world] ?? '',
              style: TextStyle(
                color: color.withValues(alpha: 0.7),
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            text,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 14,
              height: 1.6,
            ),
          ),
          if (world == 'ursprung') _weiter(context, color),
        ],
      ),
    );
  }
}
