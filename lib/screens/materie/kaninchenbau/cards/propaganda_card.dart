/// 🎭 PROPAGANDA-LINSEN — wie wird das Thema medial geframt?
///
/// Quelle: Groq Llama 3.3 70B analysiert RSS-Items aus 20 deutschen Quellen
/// nach politischen Lagern (Mainstream, Alt-Links, Alt-Rechts, Investigativ).
///
/// Liefert: Kernnarrativ, Gegen-Narrativ, Auslassungen, Propaganda-Muster,
/// Recherche-Empfehlung — alles in 5 prägnanten Sätzen.
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import '../widgets/kb_design.dart';

class PropagandaCard extends StatelessWidget {
  final String? analysis;
  final bool loading;

  const PropagandaCard({
    super.key,
    required this.analysis,
    required this.loading,
  });

  static const _accent = Color(0xFF2F7DFF);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(tint: _accent, opacity: 0.12),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology, color: Color(0xFFBF73CC), size: 18),
              const SizedBox(width: 8),
              const Text(
                'Propaganda-Linsen',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: WBBoxDecoration(
                  world: WBWorld.materie,
                  color: _accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'KI',
                  style: TextStyle(
                    color: const Color(0xFFBF73CC),
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'KI-Einschätzung anhand der Schlagzeilen, keine geprüfte Analyse',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.45), fontSize: 14),
          ),
          const SizedBox(height: 14),
          if (loading)
            _buildLoading()
          else if (analysis == null || analysis!.isEmpty)
            _buildEmpty()
          else
            _buildAnalysis(analysis!),
        ],
      ),
    );
  }

  Widget _buildLoading() => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 28,
                height: 28,
                child:
                    CircularProgressIndicator(color: _accent, strokeWidth: 2),
              ),
              const SizedBox(height: 10),
              Text(
                'KI vergleicht Berichterstattung …',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.45), fontSize: 14),
              ),
            ],
          ),
        ),
      );

  Widget _buildEmpty() => Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          'Keine Analyse verfügbar. Sie braucht aktuelle Schlagzeilen zum '
          'Thema und eine Antwort der KI.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
        ),
      );

  Widget _buildAnalysis(String text) {
    // Split nach den 5 erwarteten Sektionen
    final sections = <_Section>[];
    final patterns = {
      'KERNNARRATIV': Icons.menu_book,
      'GEGEN-NARRATIV': Icons.alternate_email,
      'AUSGELASSEN': Icons.gpp_bad,
      'PROPAGANDA-MUSTER': Icons.fingerprint,
      'EMPFEHLUNG': Icons.travel_explore,
    };

    for (final entry in patterns.entries) {
      final regex = RegExp(
          '${entry.key}[^:]*:\\s*([^\\n]+(?:\\n(?!${patterns.keys.join("|")}).+)*)',
          caseSensitive: false);
      final match = regex.firstMatch(text);
      if (match != null) {
        sections.add(_Section(
          label: entry.key,
          icon: entry.value,
          text: match.group(1)?.trim() ?? '',
        ));
      }
    }

    if (sections.isEmpty) {
      // Fallback: Roh-Text anzeigen
      return Text(
        text,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.85),
          fontSize: 14,
          height: 1.5,
        ),
      );
    }

    return Column(
      children: sections.map((s) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: WBBoxDecoration(
              world: WBWorld.materie,
              color: Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _accent.withValues(alpha: 0.18)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(s.icon, color: const Color(0xFFBF73CC), size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.label,
                        style: const TextStyle(
                          color: Color(0xFFBF73CC),
                          fontSize: 12,
                          letterSpacing: 0,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.text,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _Section {
  final String label;
  final IconData icon;
  final String text;
  const _Section({required this.label, required this.icon, required this.text});
}
