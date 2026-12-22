// setState is called from an extension of the same State class.
// ignore_for_file: invalid_use_of_protected_member
part of '../numerology_calculator_screen.dart';

extension _Widgets3 on _NumerologyCalculatorScreenState {
  Widget _buildKarmaNumberCard(int number) {
    final name = _profile?.firstName ?? 'Du';

    return HoverGlowCard(
      glowColor: const Color(0xFF9E38FF),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            colors: [
              const Color(0xFF9E38FF).withValues(alpha: 0.2),
              const Color(0xFF1E1E1E),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF9E38FF).withValues(alpha: 0.5),
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.school, color: Color(0xFF9E38FF), size: 28),
                const SizedBox(width: 12),
                const Text(
                  'Karmische Lernaufgabe',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF9E38FF),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: WBCoinDecoration(Color(0xFF9E38FF)),
                  child: Text(
                    number.toString(),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: WBCoinDecoration.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    _getKarmaNumberMeaning(number),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: const Color(0xFF0D0D0D).withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Builder(builder: (context) {
                final text = _getKarmaNumberPersonalText(number, name);
                final i = text.indexOf('\n\n');
                if (i < 0) {
                  return _FormattedNumerologyText(
                    text: text,
                    accent: const Color(0xFF9E38FF),
                    baseFontSize: 13.5,
                  );
                }
                return AufklappText(
                  kurz: text.substring(0, i).trim(),
                  lang: text.substring(i).trim(),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCard(String message, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(icon, color: Colors.white.withValues(alpha: 0.3), size: 48),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.5),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Color(0xFFBB85FF),
        letterSpacing: 0,
      ),
    );
  }

  Widget _buildIntro(String text) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          text,
          style: const TextStyle(
              color: Colors.white70, fontSize: 14, height: 1.45),
        ),
      );

  // 🆕 JAHRESPROGNOSE-TIMELINE
  Widget _buildYearForecastTimeline() {
    final currentYear = DateTime.now().year;
    final currentMonth = DateTime.now().month;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(
          colors: [Colors.deepPurple.shade900, Color(0xFF9E38FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF9E38FF).withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.timeline,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Monat für Monat',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Dein Jahr $currentYear',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Timeline für 12 Monate
          ...List.generate(12, (index) {
            final month = index + 1;
            final monthName = _getMonthName(month);
            final personalMonth = NumerologyEngine.calculatePersonalMonth(
                _profile!.birthDate, DateTime(currentYear, month));
            final isCurrentMonth = month == currentMonth;
            final isPastMonth = month < currentMonth;

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildMonthTimelineItem(
                monthName,
                personalMonth,
                isCurrentMonth,
                isPastMonth,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMonthTimelineItem(
    String monthName,
    int personalMonth,
    bool isCurrentMonth,
    bool isPastMonth,
  ) {
    final (theme, step) = monthTexts(personalMonth);
    final Color backgroundColor = isCurrentMonth
        ? Color(0xFFBB85FF)
        : isPastMonth
            ? Colors.white.withValues(alpha: 0.1)
            : Colors.white.withValues(alpha: 0.15);
    final Color textColor = isCurrentMonth ? Colors.black : Colors.white;
    final Color accentColor = _getNumberColor(personalMonth);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrentMonth
              ? Color(0xFFBB85FF)
              : accentColor.withValues(alpha: 0.3),
          width: isCurrentMonth ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          // Timeline-Indikator
          Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: WBCoinDecoration(accentColor),
                child: Center(
                  child: Text(
                    '$personalMonth',
                    style: const TextStyle(
                      color: WBCoinDecoration.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              if (isCurrentMonth)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Icon(
                    Icons.arrow_upward,
                    color: textColor,
                    size: 20,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),

          // Monats-Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      monthName,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0,
                      ),
                    ),
                    if (isCurrentMonth) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: WBBoxDecoration(
                          world: WBWorld.energie,
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Jetzt',
                          style: TextStyle(
                            color: Color(0xFFBB85FF),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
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
                    color: textColor.withValues(alpha: 0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  step,
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.7),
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

  Widget _buildPartnerTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, _topInset(context), 20, _bottomInset()),
      child: WBPanel(
        world: WBWorld.energie,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Du und ein anderer Mensch',
              style: TextStyle(
                color: Color(0xFFF3ECE0),
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Auf der Seite „Ihr zwei“ siehst du, was zwischen euch leicht '
              'läuft, worüber ihr reden solltet und was diese Woche passt.',
              style: TextStyle(
                  color: Color(0xFFF3ECE0), fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFBB85FF),
                foregroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 48),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                    builder: (_) => const SpiritPairScreen()),
              ),
              child: const Text('Ihr zwei öffnen'),
            ),
          ],
        ),
      ),
    );
  }

  /// Neue Personal Year Journey erstellen
  Future<void> _createPersonalYearJourney() async {
    if (_profile == null || _personalYear == null) return;

    final now = DateTime.now();
    final journey = {
      'year': now.year,
      'personalYear': _personalYear!,
      'createdAt': now.toIso8601String(),
      'monthlyEnergies': _calculateMonthlyEnergies(),
    };

    await StorageService().savePersonalYearJourney(journey);
    if (!mounted) return;
    setState(() => _currentYearJourney = journey);
  }

  /// Personal Year Journey Tab bauen
  Widget _buildPersonalYearJourneyTab() {
    if (_isLoadingJourney) {
      return const WBLoading(world: WBWorld.energie);
    }

    if (_currentYearJourney == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.calendar_month,
                size: 64, color: Color(0xFFBB85FF)),
            const SizedBox(height: 16),
            const Text(
              'Deine Jahresreise wird geladen …',
              style: TextStyle(fontSize: 20, color: Colors.white70),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadPersonalYearJourney,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFBB85FF),
                foregroundColor: Colors.black,
              ),
              child: const Text('Noch einmal laden'),
            ),
          ],
        ),
      );
    }

    final year = _currentYearJourney!['year'] as int;
    final personalYear = _currentYearJourney!['personalYear'] as int;
    // Computed fresh: the stored list keeps the month of its first day.
    final monthlyEnergies = _calculateMonthlyEnergies();

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, _topInset(context), 20, _bottomInset()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFBB85FF).withValues(alpha: 0.3),
                  const Color(0xFF1E1E1E),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFBB85FF).withValues(alpha: 0.5),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        color: Color(0xFFBB85FF), size: 32),
                    const SizedBox(width: 12),
                    Text(
                      'Deine Reise $year',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFBB85FF),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Jahr $personalYear',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  yearTitle(personalYear),
                  style: const TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 14),
                TextSections(yearSections(personalYear).skip(1).toList()),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Monatliche Energien
          _buildSectionTitle('Deine zwölf Monate'),
          const SizedBox(height: 16),

          ...monthlyEnergies.map(_buildMonthEnergyCard),

          const SizedBox(height: 12),
          _reiseFuerDich(personalYear),

          // Milestones and diary belong to the user.
          if (_person == null) ..._buildJourneyNotes(),
        ],
      ),
    );
  }

  List<Widget> _buildJourneyNotes() => [
        const SizedBox(height: 24),

        // Meilensteine
        _buildSectionTitle('Meilensteine'),
        const SizedBox(height: 16),

        if (_milestones.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text(
                'Was war in diesem Jahr wichtig? Halte es hier fest.',
                style: TextStyle(color: Colors.white60),
              ),
            ),
          )
        else
          ..._milestones.map((milestone) => _buildMilestoneCard(milestone)),

        const SizedBox(height: 24),

        // Journal Einträge
        _buildSectionTitle('Tagebuch'),
        const SizedBox(height: 16),

        if (_journalEntries.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text(
                'Noch keine Einträge',
                style: TextStyle(color: Colors.white60),
              ),
            ),
          )
        else
          ..._journalEntries
              .take(5)
              .map((entry) => _buildJournalEntryCard(entry)),

        const SizedBox(height: 24),

        // Action Buttons
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _showAddMilestoneDialog,
                icon: const Icon(Icons.flag),
                label: const Text('Meilenstein'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFBB85FF),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _showAddJournalDialog,
                icon: const Icon(Icons.edit),
                label: const Text('Tagebuch'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9E38FF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ];
}
