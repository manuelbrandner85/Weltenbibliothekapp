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
            Border.all(color: const Color(0xFF9E38FF).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: PlainText(
                  '${calc['name'] ?? ''}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Löschen',
                onPressed: () => _deleteCalculation(calc['id']),
                icon: const Icon(Icons.delete_outline,
                    color: Colors.red, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildValueChip(
                  'Hebräisch ${calc['hebrew']}', const Color(0xFFBB85FF)),
              _buildValueChip(
                  'Lateinisch ${calc['latin']}', const Color(0xFF9E38FF)),
              _buildValueChip(
                  'Englisch ${calc['english']}', const Color(0xFF00D3ED)),
              _buildValueChip('Pythagoreisch ${calc['pythagorean']}',
                  const Color(0xFF9E38FF)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _formatTimestamp(calc['timestamp']),
            style: const TextStyle(color: Colors.white54, fontSize: 14),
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
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildCalculatorResults() {
    return Column(
      children: [
        _buildResultCard('Hebräisch', _hebrewMethod, _calcHebrew,
            const Color(0xFFBB85FF), '🔯'),
        const SizedBox(height: 12),
        _buildResultCard('Lateinisch', _latinMethod, _calcLatin,
            const Color(0xFF9E38FF), '📝'),
        const SizedBox(height: 12),
        _buildResultCard('Englisch', 'Der lateinische Wert mal 6.',
            _calcEnglish, const Color(0xFF00D3ED), '🔤'),
        const SizedBox(height: 12),
        _buildResultCard(
            'Pythagoreisch',
            'Die Ziffern des lateinischen Werts zusammengezählt, bis eine '
                'Ziffer oder 11, 22, 33 bleibt.',
            _calcPythagorean,
            const Color(0xFF9E38FF),
            '🔢'),
        const SizedBox(height: 12),
        PlainText(
          'Hebräische Umschrift: ${GematriaEngine.toHebrew(_calcName)}\n'
          'Buchstabe für Buchstabe übertragen. Eine andere Schreibweise ergibt einen anderen Wert.',
          style:
              const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildResultCard(
      String label, String method, int value, Color color, String icon) {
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
        children: [
          WBEmojiIcon(icon, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  method,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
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
          _buildSectionTitle('Zwei Namen vergleichen',
              'Was zwei Namen verbindet und was sie unterscheidet'),
          const SizedBox(height: 20),
          SpiritPersonButton(
              onPicked: (p) =>
                  setState(() => _name1Controller.text = p.fullName)),
          TextField(
            controller: _name1Controller,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              labelText: 'Erster Name',
              labelStyle: const TextStyle(color: Color(0xFF9E38FF)),
              filled: true,
              fillColor: const Color(0x66000000),
              border: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF9E38FF)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SpiritPersonButton(
              onPicked: (p) =>
                  setState(() => _name2Controller.text = p.fullName)),
          TextField(
            controller: _name2Controller,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              labelText: 'Zweiter Name',
              labelStyle: const TextStyle(color: Color(0xFF9E38FF)),
              filled: true,
              fillColor: const Color(0x66000000),
              border: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF9E38FF)),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: ElevatedButton(
              onPressed: _calculateCompatibility,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9E38FF),
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: WBSlabShape(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Namen vergleichen',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          if (_pair case final pair?) ...[
            const SizedBox(height: 24),
            WBPanel(
              world: WBWorld.energie,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow('Erster Name',
                      '${pair.valueA}, Grundzahl ${gematriaDigit(pair.valueA)}'),
                  _buildDetailRow('Zweiter Name',
                      '${pair.valueB}, Grundzahl ${gematriaDigit(pair.valueB)}'),
                  _buildDetailRow('Gemeinsame Buchstaben',
                      pair.letters.isEmpty ? 'keine' : pair.letters.join(', ')),
                  const SizedBox(height: 8),
                  Text(
                    '${pair.differenceText}\n\n'
                    'Zum ersten Namen: ${wordMatchText(pair.valueA)}\n\n'
                    'Zum zweiten Namen: ${wordMatchText(pair.valueB)}\n\n'
                    'Lateinisch gerechnet. $_latinMethod Ob zwei Menschen '
                    'zusammenpassen, kann keine Zahl sagen.',
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 14, height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _forYou(
              pair.valueA,
              meaning: pair.meaning,
              today: 'Sag dem anderen Menschen heute eine Sache, die du an '
                  'ihm schätzt.',
              question: 'Was könnt ihr voneinander lernen?',
              tool: 'Ihr zwei',
            ),
          ],
          if (_compatibilityHistory.isNotEmpty) ...[
            const SizedBox(height: 32),
            _buildSectionTitle(
                'Letzte Vergleiche', 'Tippe auf ein Paar, um es neu zu sehen'),
            const SizedBox(height: 12),
            for (final e in _compatibilityHistory)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: WBPanel(
                  world: WBWorld.energie,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  onTap: () {
                    _name1Controller.text = '${e['name1']}';
                    _name2Controller.text = '${e['name2']}';
                    _compareNames();
                  },
                  child: SizedBox(
                    width: double.infinity,
                    child: PlainText(
                      '${e['name1']} und ${e['name2']}',
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Color(0xFFBB85FF),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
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
            Border.all(color: const Color(0xFF9E38FF).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              WBEmojiIcon(icon, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: Color(0xFFBB85FF),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    PlainText(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildValueChip('Hebräisch $hebrew', const Color(0xFFBB85FF)),
              _buildValueChip('Lateinisch $latin', const Color(0xFFBB85FF)),
              _buildValueChip('Kleine Zahl $soul', const Color(0xFFBB85FF)),
            ],
          ),
          if (latin > 0) ...[
            const SizedBox(height: 8),
            Text(
              'Grundzahl ${gematriaDigit(latin)} aus dem lateinischen Wert: '
              '${numberMeaning(latin).theme}',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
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
          _buildSectionTitle(
              'Tag, Monat und Jahr', 'Welche Zahl in einem Datum steckt'),
          const SizedBox(height: 20),

          // Date Picker Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF9E38FF)),
            ),
            child: Column(
              children: [
                const Text(
                  'Datum wählen',
                  style: TextStyle(
                    color: Color(0xFFBB85FF),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.calendar_today,
                        color: Color(0xFF9E38FF), size: 20),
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
                              primary: Color(0xFF9E38FF),
                              onPrimary: Colors.white,
                              surface: Color(0xFF1E1E1E),
                              onSurface: Colors.white,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (picked != null && mounted) {
                      setState(() {
                        _selectedDate = picked;
                      });
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9E38FF),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    shape: WBSlabShape(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.edit_calendar, size: 18),
                  label: const Text('Datum ändern'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _buildTimeCard('Der Tag', '$day.$month.$year', todayValue, '📅',
              'Summe: $day + $month + $year = ${day + month + year} → $todayValue'),
          const SizedBox(height: 12),
          _dayForYou(_digit(todayValue)),
          const SizedBox(height: 12),
          _buildTimeCard('Der Monat', 'Monat $month / $year', monthValue, '🌙',
              'Summe: $month + $year = ${month + year} → $monthValue'),
          const SizedBox(height: 12),
          _buildTimeCard('Das Jahr', '$year', yearValue, '🌟',
              'Quersumme: ${yearDigits.join(' + ')} = ${yearDigits.reduce((a, b) => a + b)} → $yearValue'),
        ],
      ),
    );
  }

  Widget _dayForYou(int number) {
    final step = spiritDaySteps[number - 1];
    return _forYou(
      number,
      meaning: 'Der Tag hat die Grundzahl $number, '
          '${numberMeaning(number).theme}. ${spiritDayTexts[number - 1]}',
      today: DateUtils.isSameDay(_selectedDate, DateTime.now())
          ? step
          : 'Trag dir für den gewählten Tag ein: $step',
    );
  }

  Widget _buildTimeCard(String label, String dateStr, int value, String icon,
      String calculation) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: const LinearGradient(
          colors: [Color(0xFF9E38FF), Color(0xFF1E1E1E)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF9E38FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              WBEmojiIcon(icon, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: Color(0xFFBB85FF),
                        fontSize: 14,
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
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$calculation',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ergebnis:',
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
                  color: const Color(0xFF9E38FF),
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
          _buildSectionTitle('Geheimschrift', 'Mach aus Worten Zahlen'),
          const SizedBox(height: 8),
          const Text(
            'Jedes Wort wird zu seinem lateinischen Wert. $_latinMethod Zurück '
            'in Worte geht es nicht, denn viele Worte haben denselben Wert.',
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _encoderController,
            maxLines: 3,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              labelText: 'Nachricht eingeben',
              labelStyle: const TextStyle(color: Color(0xFF9E38FF)),
              filled: true,
              fillColor: const Color(0x66000000),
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
                  _encodedValue = GematriaEngine.calculateLatinGematria(
                      _encoderController.text);
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9E38FF),
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: WBSlabShape(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Verschlüsseln',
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
                border: Border.all(color: const Color(0xFFBB85FF)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Verschlüsselte Nachricht:',
                    style: TextStyle(
                      color: Color(0xFFBB85FF),
                      fontSize: 14,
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
            if (_encodedValue > 0) ...[
              const SizedBox(height: 16),
              _forYou(
                _encodedValue,
                meaning: 'Deine Nachricht hat zusammen den Wert '
                    '$_encodedValue und die Grundzahl ${_digit(_encodedValue)}, '
                    '${_meaningOf(_encodedValue).theme}. '
                    '${wordMatchText(_encodedValue)}',
                today: 'Schreib die Zahlen auf einen Zettel und leg ihn '
                    'dorthin, wo du ihn heute noch einmal siehst.',
                question: 'Was ist dir an dieser Nachricht wichtig?',
              ),
            ],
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
            Border.all(color: const Color(0xFF9E38FF).withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: const LinearGradient(
                colors: [Color(0xFF9E38FF), Color(0xFF9E38FF)],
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
                    color: Color(0xFFBB85FF),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  meaning,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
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
    // Only the letters of the text count: A=1 to Z=26. Earlier versions
    // added date and mood to it, which gave a number without meaning.
    final textValue =
        GematriaEngine.calculateLatinGematria(_journalController.text);

    final entry = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'timestamp': now.toIso8601String(),
      'date': '${now.day}.${now.month}.${now.year}',
      'mood': _journalMood,
      'text': _journalController.text,
      'textValue': textValue,
      // Old key, read by older versions: now the same honest value.
      'totalVibration': textValue,
    };

    final box = await StorageService().getBox('gematria_journal');
    await box.put(entry['id'], entry);

    try {
      await SpiritTagebuch.eintragen(
        werkzeug: 'Gematria',
        titel: 'Gematria-Tagebuch, Buchstabenwert $textValue',
        text: '${_getMoodEmoji(_journalMood)} ${entry['text']}',
      );
    } catch (e) {
      // The entry is saved here already; the shared diary may come later.
      if (kDebugMode) debugPrint('Gematria: Spirit-Tagebuch: $e');
    }

    _journalController.clear();
    _loadJournalEntries();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tagebuch-Eintrag gespeichert!'),
          backgroundColor: meldungErfolg,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _deleteJournalEntry(String id) async {
    final box = await StorageService().getBox('gematria_journal');
    final weg = box.get(id);
    await box.delete(id);
    _loadJournalEntries();

    if (mounted) {
      zeigeRueckgaengig(ScaffoldMessenger.of(context), 'Eintrag gelöscht.',
          () async {
        await box.put(id, weg);
        if (mounted) _loadJournalEntries();
      });
    }
  }

  /// Letter value of the text. Old entries also stored a sum with date and
  /// mood; that one is not shown any more.
  int _eintragWert(Map<String, dynamic> entry) =>
      ((entry['textValue'] ?? entry['totalVibration']) as num? ?? 0).toInt();

  Widget _journalForYou() {
    final value = _journalEntries.isEmpty
        ? 0
        : _eintragWert(_journalEntries.first);
    final number = value > 0
        ? _digit(value)
        : spiritDayNumber(_profile, DateTime.now()) ?? _digit(_personalYear);
    final text = value > 0
        ? 'Die Buchstaben deines letzten Eintrags ergeben $value, die '
            'Grundzahl ist $number'
        : 'Deine Zahl für heute ist die $number';
    return SpiritForYou(
      meaning: '$text. Sie steht für ${numberMeaning(number).theme}.',
      today: 'Beantworte oben in zwei Sätzen: '
          '${numberMeaning(number).question}',
    );
  }

  Widget _buildJournalTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Tagebuch', 'Halte deinen Tag fest'),
          const SizedBox(height: 12),

          Text(
            'Schreib kurz auf, wie dein Tag war. Die App zählt die Buchstaben deines Textes zusammen (A=1 bis Z=26), wie im Rechner. Datum und Stimmung zählen nicht mit. Der Eintrag steht auch in deinem Spirit-Tagebuch.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 14,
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
                colors: [Color(0xFF9E38FF), Color(0xFF1E1E1E)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF9E38FF)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Neuer Eintrag',
                  style: TextStyle(
                    color: Color(0xFFBB85FF),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Mood Selector
                const Text(
                  'Heutige Stimmung:',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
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
                            selectedColor: const Color(0xFF9E38FF),
                            backgroundColor: Colors.white10,
                            labelStyle: TextStyle(
                              color: _journalMood == mood.split(' ')[1]
                                  ? Colors.white
                                  : Colors.white70,
                              fontSize: 14,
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
                        fontSize: 14),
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
                    label: const Text('Eintrag speichern'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9E38FF),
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

          _journalForYou(),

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
                    color: const Color(0xFF9E38FF).withValues(alpha: 0.3)),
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
                    'Ein Satz über heute reicht schon.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 14,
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
                  'Meine Einträge (${_journalEntries.length})',
                  style: const TextStyle(
                    color: Color(0xFFBB85FF),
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
                                const Color(0xFF9E38FF).withValues(alpha: 0.3)),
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
                                      color: const Color(0xFF9E38FF)
                                          .withValues(alpha: 0.3),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      entry['date'],
                                      style: const TextStyle(
                                        color: Color(0xFFBB85FF),
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _getMoodEmoji(entry['mood']),
                                    style: const TextStyle(fontSize: 20),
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
                                          Color(0xFF9E38FF),
                                          Color(0xFF9E38FF)
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'Wert ${_eintragWert(entry)}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Löschen',
                                    icon: const Icon(Icons.delete_outline,
                                        size: 18),
                                    color: Colors.white60,
                                    onPressed: () =>
                                        _deleteJournalEntry(entry['id']),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          PlainText(
                            entry['text'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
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
