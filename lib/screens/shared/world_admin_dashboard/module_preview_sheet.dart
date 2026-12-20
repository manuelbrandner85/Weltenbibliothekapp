part of '../world_admin_dashboard.dart';

// W6: Modul-Vorschau im Reader-Layout (Markdown gerendert wie im Lern-Screen).
class _ModulePreviewSheet extends StatelessWidget {
  final Map<String, dynamic> m;
  final Color accent;
  const _ModulePreviewSheet({required this.m, required this.accent});

  @override
  Widget build(BuildContext context) {
    final tq = (m['test_questions'] is List)
        ? (m['test_questions'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList()
        : <Map<String, dynamic>>[];
    final sources = (m['sources'] is List)
        ? (m['sources'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList()
        : <Map<String, dynamic>>[];

    Widget section(String title, String body) {
      if (body.trim().isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 18),
          Text(title.toUpperCase(),
              style: TextStyle(
                  color: accent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5)),
          const SizedBox(height: 6),
          ChatMarkdownText(
            body,
            style:
                const TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
          ),
        ],
      );
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: WBBoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Icon(Icons.menu_book_rounded, color: accent, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                (m['title'] as String?) ?? 'Vorschau',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ]),
          if ((m['subtitle'] as String?)?.isNotEmpty ?? false) ...[
            const SizedBox(height: 4),
            Text(m['subtitle'].toString(),
                style: const TextStyle(color: Colors.white60, fontSize: 14)),
          ],
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            if ((m['branch'] as String?)?.isNotEmpty ?? false)
              _chip(m['branch'].toString(), accent),
            _chip('${m['xp_reward'] ?? 100} XP', Colors.amber),
          ]),
          section('Theorie', m['theory_content']?.toString() ?? ''),
          section('Fallstudie', m['case_study']?.toString() ?? ''),
          section('Übung', m['exercise_description']?.toString() ?? ''),
          // Quiz
          if (tq.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('QUIZ (${tq.length})',
                style: TextStyle(
                    color: accent,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5)),
            for (var i = 0; i < tq.length; i++) _quizPreview(tq[i], i),
          ],
          // Quellen
          if (sources.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('QUELLEN',
                style: TextStyle(
                    color: accent,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5)),
            const SizedBox(height: 6),
            for (final s in sources)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '• ${s['title']}${(s['url']?.toString().isNotEmpty ?? false) ? " — ${s['url']}" : ""}',
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _chip(String label, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: WBBoxDecoration(
          color: c.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.withValues(alpha: 0.4)),
        ),
        child: Text(label, style: TextStyle(color: c, fontSize: 12)),
      );

  Widget _quizPreview(Map<String, dynamic> q, int i) {
    final options = (q['options'] is List)
        ? (q['options'] as List).map((e) => e.toString()).toList()
        : <String>[];
    final ans = _quizSolution(q);
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(10),
      decoration: WBBoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${i + 1}. ${q['question']}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          for (var o = 0; o < options.length; o++)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(children: [
                Icon(
                  o == ans ? Icons.check_circle : Icons.radio_button_unchecked,
                  size: 14,
                  color: o == ans ? Colors.green : Colors.white24,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(options[o],
                      style: TextStyle(
                          color: o == ans ? Colors.green : Colors.white60,
                          fontSize: 12)),
                ),
              ]),
            ),
        ],
      ),
    );
  }
}
