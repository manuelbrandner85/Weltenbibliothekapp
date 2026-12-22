// setState is called from an extension of the same State class.
// ignore_for_file: invalid_use_of_protected_member
part of '../numerology_calculator_screen.dart';

extension _Widgets4 on _NumerologyCalculatorScreenState {
  /// Monats-Energie Card
  Widget _buildMonthEnergyCard(Map<String, dynamic> monthData) {
    final month = monthData['month'] as int;
    final monthName = monthData['monthName'] as String;
    final energy = monthData['energy'] as int;
    final theme = monthData['theme'] as String;
    final isCurrent = monthData['isCurrent'] as bool;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: isCurrent
            ? LinearGradient(
                colors: [
                  const Color(0xFFBB85FF).withValues(alpha: 0.3),
                  const Color(0xFF2A2A2A),
                ],
              )
            : null,
        color: isCurrent ? null : const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
        border: isCurrent
            ? Border.all(color: const Color(0xFFBB85FF), width: 2)
            : null,
      ),
      child: Row(
        children: [
          // Month Number
          Container(
            width: 48,
            height: 48,
            decoration: WBCoinDecoration(Color(0xFF8552CB)),
            child: Center(
              child: Text(
                month.toString().padLeft(2, '0'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: WBCoinDecoration.ink,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Month Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      monthName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if (isCurrent) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: WBBoxDecoration(
                          world: WBWorld.energie,
                          color: const Color(0xFFBB85FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Aktuell',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  theme,
                  style: TextStyle(
                    fontSize: 14,
                    color: _getEnergyColor(energy).withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),

          // Energy Number Badge
          Container(
            width: 40,
            height: 40,
            decoration: WBCoinDecoration(Color(0xFF8552CB)),
            child: Center(
              child: Text(
                energy.toString(),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _getEnergyColor(energy),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Meilenstein Card
  Widget _buildMilestoneCard(Map<String, dynamic> milestone) {
    final title = milestone['title'] as String;
    final date = milestone['date'] as String;
    final description = milestone['description'] as String?;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFBB85FF).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.flag, color: Color(0xFFBB85FF), size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFFBB85FF),
                  ),
                ),
                if (description != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Journal Entry Card
  Widget _buildJournalEntryCard(Map<String, dynamic> entry) {
    final timestamp = entry['timestamp'] as String;
    final content = entry['content'] as String;
    final mood = entry['mood'] as String?;

    final date = DateTime.parse(timestamp);
    final dateStr = '${date.day}.${date.month}.${date.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.edit, color: Color(0xFF9E38FF), size: 20),
              const SizedBox(width: 8),
              Text(
                dateStr,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF9E38FF),
                ),
              ),
              if (mood != null) ...[
                const Spacer(),
                Text(
                  _getMoodEmoji(mood),
                  style: const TextStyle(fontSize: 20),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// Show Add Milestone Dialog
  void _showAddMilestoneDialog() {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => WBAlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: const Text(
          'Meilenstein hinzufügen',
          style: TextStyle(color: Color(0xFFBB85FF)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Titel',
                labelStyle: TextStyle(color: Colors.white60),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFBB85FF)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descriptionController,
              style: const TextStyle(color: Colors.white),
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Beschreibung (optional)',
                labelStyle: TextStyle(color: Colors.white60),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFBB85FF)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Abbrechen',
                style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.trim().isEmpty) return;

              final milestone = {
                'id': DateTime.now().millisecondsSinceEpoch.toString(),
                'title': titleController.text.trim(),
                'description': descriptionController.text.trim().isEmpty
                    ? null
                    : descriptionController.text.trim(),
                'date': DateTime.now().toIso8601String(),
              };

              // FIX v5.28.0: Navigator aus dem Dialog-Context nutzen
              final nav = Navigator.of(context);
              await StorageService().saveNumerologyMilestone(milestone);
              await _insSpiritTagebuch(
                  'Meilenstein: ${milestone['title']}',
                  (milestone['description'] as String?) ??
                      'Meilenstein in deinem persönlichen Jahr '
                          '${_personalYear ?? ''}.');
              await _loadPersonalYearJourney();
              nav.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFBB85FF),
              foregroundColor: Colors.black,
            ),
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
  }

  /// Show Add Journal Dialog
  void _showAddJournalDialog() {
    final contentController = TextEditingController();
    String selectedMood = 'neutral';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => WBAlertDialog(
          backgroundColor: const Color(0xFF2A2A2A),
          title: const Text(
            'Tagebuch-Eintrag',
            style: TextStyle(color: Color(0xFF9E38FF)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Mood Selector
              const Text(
                'Stimmung:',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  'happy',
                  'neutral',
                  'sad',
                  'excited',
                  'anxious',
                  'peaceful'
                ]
                    .map((mood) => GestureDetector(
                          onTap: () =>
                              setDialogState(() => selectedMood = mood),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: WBBoxDecoration(
                              world: WBWorld.energie,
                              color: selectedMood == mood
                                  ? const Color(0xFF9E38FF)
                                      .withValues(alpha: 0.3)
                                  : Colors.transparent,
                              border: Border.all(
                                color: selectedMood == mood
                                    ? const Color(0xFF9E38FF)
                                    : Colors.white24,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _getMoodEmoji(mood),
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: contentController,
                style: const TextStyle(color: Colors.white),
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Was möchtest du festhalten?',
                  labelStyle: TextStyle(color: Colors.white60),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF9E38FF)),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Abbrechen',
                  style: TextStyle(color: Colors.white60)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (contentController.text.trim().isEmpty) return;

                final entry = {
                  'id': DateTime.now().millisecondsSinceEpoch.toString(),
                  'content': contentController.text.trim(),
                  'mood': selectedMood,
                  'timestamp': DateTime.now().toIso8601String(),
                };

                // FIX v5.28.0: Navigator aus dem Dialog-Context nutzen
                final nav = Navigator.of(context);
                await StorageService().saveNumerologyJournalEntry(entry);
                await _insSpiritTagebuch(
                    'Numerologie-Tagebuch, persönliches Jahr '
                        '${_personalYear ?? ''}',
                    '${_getMoodEmoji(selectedMood)} ${entry['content']}');
                await _loadPersonalYearJourney();
                nav.pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9E38FF),
                foregroundColor: Colors.white,
              ),
              child: const Text('Speichern'),
            ),
          ],
        ),
      ),
    );
  }
}
