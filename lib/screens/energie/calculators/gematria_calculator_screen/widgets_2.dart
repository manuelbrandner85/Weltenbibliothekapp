// setState is called from an extension of the same State class.
// ignore_for_file: invalid_use_of_protected_member
part of '../gematria_calculator_screen.dart';

extension _Widgets2 on _GematriaCalculatorScreenState {
  Widget _buildHistoryCard(Map<String, dynamic> calc) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: const Color(0xFF673AB7).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  calc['name'] ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Löschen',
                onPressed: () => _deleteCalculation(calc['id']),
                icon: const Icon(Icons.delete_outline,
                    color: Colors.red, size: 20),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildValueChip('🔯 ${calc['hebrew']}', const Color(0xFFFFD700)),
              _buildValueChip('📝 ${calc['latin']}', const Color(0xFF9C27B0)),
              _buildValueChip('🔤 ${calc['english']}', const Color(0xFF00BCD4)),
              _buildValueChip(
                  '🔢 ${calc['pythagorean']}', const Color(0xFFE91E63)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _formatTimestamp(calc['timestamp']),
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildValueChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildCalculatorResults() {
    return Column(
      children: [
        _buildResultCard(
            'HEBRÄISCH (Standard)', _calcHebrew, const Color(0xFFFFD700), '🔯'),
        const SizedBox(height: 12),
        _buildResultCard(
            'LATEINISCH (Simple)', _calcLatin, const Color(0xFF9C27B0), '📝'),
        const SizedBox(height: 12),
        _buildResultCard(
            'ENGLISCH (Gematria)', _calcEnglish, const Color(0xFF00BCD4), '🔤'),
        const SizedBox(height: 12),
        _buildResultCard(
            'PYTHAGORÄISCH', _calcPythagorean, const Color(0xFFE91E63), '🔢'),
        const SizedBox(height: 12),
        Text(
          'Hebräische Umschrift: ${GematriaEngine.toHebrew(_calcName)}\n'
          'Buchstabe für Buchstabe übertragen. Eine andere Schreibweise ergibt einen anderen Wert.',
          style:
              const TextStyle(color: Colors.white70, fontSize: 12, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildResultCard(String label, int value, Color color, String icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.2), const Color(0xFF1E1E1E)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              WBEmojiIcon(icon, size: 24),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$value',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompatibilityTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('💕 NAMENS-KOMPATIBILITÄT',
              'Berechne die Harmonie zwischen zwei Namen'),
          const SizedBox(height: 20),
          TextField(
            controller: _name1Controller,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              labelText: 'Erster Name',
              labelStyle: const TextStyle(color: Color(0xFFE91E63)),
              filled: true,
              fillColor: const Color(0xFF1E1E1E),
              border: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE91E63)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name2Controller,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              labelText: 'Zweiter Name',
              labelStyle: const TextStyle(color: Color(0xFF9C27B0)),
              filled: true,
              fillColor: const Color(0xFF1E1E1E),
              border: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF9C27B0)),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: ElevatedButton(
              onPressed: _calculateCompatibility,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE91E63),
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: WBSlabShape(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'KOMPATIBILITÄT BERECHNEN',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          if (_compatibilityScore > 0 && _compatibilityDetails != null) ...[
            const SizedBox(height: 24),
            _buildCompatibilityResult(),

            // Details anzeigen
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: const Color(0xFFE91E63).withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📊 DETAILLIERTE ANALYSE',
                    style: TextStyle(
                      color: Color(0xFFFFD700),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow('Gematria-Wert 1:',
                      '${_compatibilityDetails!['name1Value']}'),
                  _buildDetailRow('Gematria-Wert 2:',
                      '${_compatibilityDetails!['name2Value']}'),
                  _buildDetailRow(
                      'Seelenzahl 1:', '${_compatibilityDetails!['soul1']}'),
                  _buildDetailRow(
                      'Seelenzahl 2:', '${_compatibilityDetails!['soul2']}'),
                  _buildDetailRow(
                      'Resonanz:', '${_compatibilityDetails!['resonance']}/10'),
                  _buildDetailRow('Gemeinsame Buchstaben:',
                      '${_compatibilityDetails!['commonLetters']}'),
                  _buildDetailRow('Harmonie-Bonus:',
                      '+${_compatibilityDetails!['harmonyBonus']}%'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFE91E63),
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompatibilityResult() {
    Color scoreColor;
    String scoreLabel;
    String scoreIcon;

    if (_compatibilityScore >= 80) {
      scoreColor = const Color(0xFF4CAF50);
      scoreLabel = 'PERFEKTE HARMONIE';
      scoreIcon = '💚';
    } else if (_compatibilityScore >= 60) {
      scoreColor = const Color(0xFFFFEB3B);
      scoreLabel = 'GUTE VERBINDUNG';
      scoreIcon = '💛';
    } else if (_compatibilityScore >= 40) {
      scoreColor = const Color(0xFFFF9800);
      scoreLabel = 'AUSGEGLICHEN';
      scoreIcon = '🧡';
    } else {
      scoreColor = const Color(0xFFF44336);
      scoreLabel = 'HERAUSFORDERND';
      scoreIcon = '❤️';
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(
          colors: [scoreColor.withValues(alpha: 0.2), const Color(0xFF1E1E1E)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scoreColor),
      ),
      child: Column(
        children: [
          WBEmojiIcon(scoreIcon, size: 48),
          const SizedBox(height: 16),
          Text(
            '$_compatibilityScore%',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: scoreColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            scoreLabel,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: scoreColor,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVariantCard(
      String icon, String label, String name, int hebrew, int latin, int soul) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: const Color(0xFF673AB7).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              WBEmojiIcon(icon, size: 24),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xFFFFD700),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildValueChip('🔯 $hebrew', const Color(0xFFFFD700)),
              _buildValueChip('📝 $latin', const Color(0xFF9C27B0)),
              _buildValueChip('💫 $soul', const Color(0xFFE91E63)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeCyclesTab() {
    // 🔥 ECHTE BERECHNUNG: Tag + Monat + Jahr
    final day = _selectedDate.day;
    final month = _selectedDate.month;
    final year = _selectedDate.year;

    // Berechne Tages-Gematria (Summe aller Ziffern)
    final todayValue = _reduceToSingleDigit(day + month + year);
    final monthValue = _reduceToSingleDigit(month + year);

    // Jahr als Quersumme
    final yearDigits = year.toString().split('').map(int.parse).toList();
    final yearValue = _reduceToSingleDigit(yearDigits.reduce((a, b) => a + b));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('⏰ ZEIT-ZYKLEN', 'Gematria von Datum & Zeit'),
          const SizedBox(height: 20),

          // Date Picker Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF673AB7)),
            ),
            child: Column(
              children: [
                const Text(
                  '📅 DATUM WÄHLEN',
                  style: TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.calendar_today,
                        color: Color(0xFFE91E63), size: 20),
                    const SizedBox(width: 12),
                    Text(
                      '${_selectedDate.day}.${_selectedDate.month}.${_selectedDate.year}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2100),
                      builder: (context, child) {
                        return Theme(
                          data: ThemeData.dark().copyWith(
                            colorScheme: const ColorScheme.dark(
                              primary: Color(0xFF673AB7),
                              onPrimary: Colors.white,
                              surface: Color(0xFF1E1E1E),
                              onSurface: Colors.white,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (picked != null) {
                      setState(() {
                        _selectedDate = picked;
                      });
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF673AB7),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    shape: WBSlabShape(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.edit_calendar, size: 18),
                  label: const Text('DATUM ÄNDERN'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _buildTimeCard(
              'TAGES-SCHWINGUNG',
              '$day.$month.$year',
              todayValue,
              '📅',
              'Summe: $day + $month + $year = ${day + month + year} → $todayValue'),
          const SizedBox(height: 12),
          _buildTimeCard('MONATS-ENERGIE', 'Monat $month / $year', monthValue,
              '🌙', 'Summe: $month + $year = ${month + year} → $monthValue'),
          const SizedBox(height: 12),
          _buildTimeCard('JAHRES-KRAFT', '$year', yearValue, '🌟',
              'Quersumme: ${yearDigits.join(' + ')} = ${yearDigits.reduce((a, b) => a + b)} → $yearValue'),
        ],
      ),
    );
  }

  Widget _buildTimeCard(String label, String dateStr, int value, String icon,
      String calculation) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: const LinearGradient(
          colors: [Color(0xFF673AB7), Color(0xFF1E1E1E)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF673AB7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              WBEmojiIcon(icon, size: 32),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xFFFFD700),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    dateStr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '🧮 $calculation',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'GEMATRIA-WERT:',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: const Color(0xFFE91E63),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$value',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEncoderTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
              '🔐 GEMATRIA ENCODER', 'Verschlüssle Nachrichten mit Zahlen'),
          const SizedBox(height: 20),
          TextField(
            controller: _encoderController,
            maxLines: 3,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              labelText: 'Nachricht eingeben',
              labelStyle: const TextStyle(color: Color(0xFFE91E63)),
              filled: true,
              fillColor: const Color(0xFF1E1E1E),
              border: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  _encodedMessage = _encodeMessage(_encoderController.text);
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE91E63),
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: WBSlabShape(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'VERSCHLÜSSELN',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          if (_encodedMessage.isNotEmpty) ...[
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFD700)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🔒 VERSCHLÜSSELTE NACHRICHT:',
                    style: TextStyle(
                      color: Color(0xFFFFD700),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    _encodedMessage,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLexiconCard(int number, String meaning, String icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: const Color(0xFF673AB7).withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: const LinearGradient(
                colors: [Color(0xFF673AB7), Color(0xFFE91E63)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: WBEmojiIcon(icon, size: 32),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Zahl $number',
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  meaning,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveJournalEntry() async {
    if (_journalController.text.isEmpty) return;

    final now = DateTime.now();
    final dateValue = now.day + now.month + now.year;
    final moodValue = GematriaEngine.calculateLatinGematria(_journalMood);
    final textValue =
        GematriaEngine.calculateLatinGematria(_journalController.text);
    final totalVibration = dateValue + moodValue + textValue;

    final entry = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'timestamp': now.toIso8601String(),
      'date': '${now.day}.${now.month}.${now.year}',
      'mood': _journalMood,
      'text': _journalController.text,
      'dateValue': dateValue,
      'moodValue': moodValue,
      'textValue': textValue,
      'totalVibration': totalVibration,
    };

    final box = await StorageService().getBox('gematria_journal');
    await box.put(entry['id'], entry);

    _journalController.clear();
    _loadJournalEntries();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Tagebuch-Eintrag gespeichert!'),
          backgroundColor: Color(0xFF4CAF50),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _deleteJournalEntry(String id) async {
    final box = await StorageService().getBox('gematria_journal');
    await box.delete(id);
    _loadJournalEntries();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🗑️ Eintrag gelöscht'),
          backgroundColor: Color(0xFFF44336),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Widget _buildJournalTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
              '📔 GEMATRIA TAGEBUCH', 'Tracke deine täglichen Schwingungen'),
          const SizedBox(height: 12),

          Text(
            'Dokumentiere deine Tage und entdecke Muster in deiner Lebensschwingung. Jeder Eintrag wird automatisch mit Gematria-Werten analysiert.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 13,
              height: 1.6,
            ),
          ),

          const SizedBox(height: 24),

          // Journal Input Form
          Container(
            padding: const EdgeInsets.all(20),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: const LinearGradient(
                colors: [Color(0xFF673AB7), Color(0xFF1E1E1E)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF673AB7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '✍️ NEUER EINTRAG',
                  style: TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Mood Selector
                const Text(
                  'Heutige Stimmung:',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    '😊 Glücklich',
                    '😌 Neutral',
                    '😔 Traurig',
                    '😠 Wütend',
                    '😰 Ängstlich',
                    '🥰 Liebevoll'
                  ]
                      .map((mood) => ChoiceChip(
                            label: Text(mood),
                            selected: _journalMood == mood.split(' ')[1],
                            onSelected: (selected) {
                              setState(() => _journalMood = mood.split(' ')[1]);
                            },
                            selectedColor: const Color(0xFFE91E63),
                            backgroundColor: Colors.white10,
                            labelStyle: TextStyle(
                              color: _journalMood == mood.split(' ')[1]
                                  ? Colors.white
                                  : Colors.white70,
                              fontSize: 11,
                            ),
                          ))
                      .toList(),
                ),

                const SizedBox(height: 16),

                // Text Input
                TextField(
                  controller: _journalController,
                  maxLines: 4,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Was ist heute passiert? Wie fühlst du dich?',
                    hintStyle: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 13),
                    filled: true,
                    fillColor: const Color(0xFF0D0D0D).withValues(alpha: 0.5),
                    border: WBInsetBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saveJournalEntry,
                    icon: const Icon(Icons.save, size: 18),
                    label: const Text('EINTRAG SPEICHERN'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE91E63),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: WBSlabShape(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Journal Entries List
          if (_journalEntries.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: const Color(0xFF673AB7).withValues(alpha: 0.3)),
              ),
              child: const Column(
                children: [
                  Icon(Icons.book_outlined, size: 48, color: Colors.white30),
                  SizedBox(height: 12),
                  Text(
                    'Noch keine Einträge',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Erstelle deinen ersten Tagebuch-Eintrag!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white30,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '📖 MEINE EINTRÄGE (${_journalEntries.length})',
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...(_journalEntries.map((entry) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: WBBoxDecoration(
                        world: WBWorld.energie,
                        color: const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color:
                                const Color(0xFF673AB7).withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: WBBoxDecoration(
                                      world: WBWorld.energie,
                                      color: const Color(0xFF673AB7)
                                          .withValues(alpha: 0.3),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      entry['date'],
                                      style: const TextStyle(
                                        color: Color(0xFFFFD700),
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _getMoodEmoji(entry['mood']),
                                    style: const TextStyle(fontSize: 18),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: WBBoxDecoration(
                                      world: WBWorld.energie,
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF673AB7),
                                          Color(0xFFE91E63)
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      '${entry['totalVibration']}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Löschen',
                                    icon: const Icon(Icons.delete_outline,
                                        size: 18),
                                    color: Colors.white30,
                                    onPressed: () =>
                                        _deleteJournalEntry(entry['id']),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            entry['text'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            children: [
                              _buildVibeChip('Datum', entry['dateValue']),
                              _buildVibeChip('Stimmung', entry['moodValue']),
                              _buildVibeChip('Text', entry['textValue']),
                            ],
                          ),
                        ],
                      ),
                    ))),
              ],
            ),
        ],
      ),
    );
  }
}
