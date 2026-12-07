part of '../new_spirit_tool_screens.dart';

class TransformationTrackerScreen extends StatefulWidget {
  const TransformationTrackerScreen({super.key});
  @override
  State<TransformationTrackerScreen> createState() =>
      _TransformationTrackerScreenState();
}

class _TransformationTrackerScreenState
    extends State<TransformationTrackerScreen> {
  final List<Map<String, dynamic>> _milestones = <Map<String, dynamic>>[
    {
      'title': 'Erste Meditation',
      'date': '2024-01-15',
      'category': 'Meditation',
      'description': 'Erste tiefe Meditationserfahrung - 20 Minuten',
      'level': 1,
    },
    {
      'title': 'Chakra-Öffnung',
      'date': '2024-02-03',
      'category': 'Energie',
      'description': 'Herzchakra-Aktivierung gespürt',
      'level': 2,
    },
    {
      'title': 'Luzider Traum',
      'date': '2024-03-12',
      'category': 'Bewusstsein',
      'description': 'Erster bewusster Traum - Flug-Erlebnis',
      'level': 3,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: '🦋 Transformation-Tracker',
      ),
      body: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            colors: [Color(0xFF00796B), Color(0xFF000000)],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.all(20),
          children: [
            // Info Card
            Container(
              padding: EdgeInsets.all(20),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(Icons.trending_up, size: 48, color: Colors.white),
                  SizedBox(height: 12),
                  Text(
                    'Deine spirituelle Reise',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Dokumentiere wichtige Meilensteine deiner Transformation',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            Text(
              'Bisherige Meilensteine',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 16),

            ..._milestones.map((milestone) => _buildMilestoneCard(milestone)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddMilestoneDialog,
        backgroundColor: Color(0xFF00796B),
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildMilestoneCard(Map<String, dynamic> milestone) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Color(0xFF00796B).withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                'L${milestone['level']}',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  milestone['title'],
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  milestone['description'],
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '${milestone['date']} • ${milestone['category']}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddMilestoneDialog() async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String category = 'Meditation';
    final nextLevel = _milestones.isEmpty
        ? 1
        : (_milestones
                .map((m) => (m['level'] as int?) ?? 0)
                .reduce((a, b) => a > b ? a : b)) +
            1;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => WBAlertDialog(
          backgroundColor: const Color(0xFF1E1922),
          title: const Text('Neuer Meilenstein',
              style: TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Titel',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: category,
                  dropdownColor: const Color(0xFF1E1922),
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Kategorie',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'Meditation', child: Text('Meditation')),
                    DropdownMenuItem(value: 'Energie', child: Text('Energie')),
                    DropdownMenuItem(
                        value: 'Bewusstsein', child: Text('Bewusstsein')),
                    DropdownMenuItem(value: 'Heilung', child: Text('Heilung')),
                    DropdownMenuItem(
                        value: 'Spirituell', child: Text('Spirituell')),
                  ],
                  onChanged: (v) {
                    if (v != null) setLocal(() => category = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Beschreibung',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Abbrechen'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00796B)),
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                Navigator.of(ctx).pop({
                  'title': titleCtrl.text.trim(),
                  'date': DateTime.now().toIso8601String().split('T').first,
                  'category': category,
                  'description': descCtrl.text.trim(),
                  'level': nextLevel,
                });
              },
              child: const Text('Speichern'),
            ),
          ],
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() => _milestones.add(result));
    }
  }
}

// ═══════════════════════════════════════════════════════════
// 13. 🌟 LICHTSPRACHE DECODER SCREEN (VOLLSTÄNDIG)
// ═══════════════════════════════════════════════════════════
