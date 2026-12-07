// setState is called from an extension of the same State class.
// ignore_for_file: invalid_use_of_protected_member
part of '../numerology_calculator_screen.dart';

extension _Widgets3 on _NumerologyCalculatorScreenState {
  Widget _buildKarmaNumberCard(int number) {
    final name = _profile?.firstName ?? 'Du';

    return HoverGlowCard(
      glowColor: const Color(0xFFE91E63),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFFE91E63).withValues(alpha: 0.2),
              const Color(0xFF1E1E1E),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE91E63).withValues(alpha: 0.5),
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.school, color: Color(0xFFE91E63), size: 28),
                const SizedBox(width: 12),
                const Text(
                  'KARMISCHE LERNAUFGABE',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFFE91E63),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE91E63).withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    number.toString(),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFE91E63),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    _getKarmaNumberMeaning(number),
                    style: const TextStyle(
                      fontSize: 13,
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
              decoration: BoxDecoration(
                color: const Color(0xFF0D0D0D).withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _FormattedNumerologyText(
                text: _getKarmaNumberPersonalText(number, name),
                accent: const Color(0xFFE91E63),
                baseFontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCard(String message, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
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
        color: Color(0xFFCE93D8),
        letterSpacing: 1.5,
      ),
    );
  }

  // 🆕 JAHRESPROGNOSE-TIMELINE
  Widget _buildYearForecastTimeline() {
    final currentYear = DateTime.now().year;
    final currentMonth = DateTime.now().month;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.deepPurple.shade900, Colors.purple.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withValues(alpha: 0.3),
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
                decoration: BoxDecoration(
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
                      'JAHRESPROGNOSE',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Deine 12-Monats-Timeline $currentYear',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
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
            final personalMonth = _calculatePersonalMonthForYear(month);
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
    final monthData = _getMonthThemeAndEnergy(personalMonth);
    final Color backgroundColor = isCurrentMonth
        ? Colors.amber.shade700
        : isPastMonth
            ? Colors.white.withValues(alpha: 0.1)
            : Colors.white.withValues(alpha: 0.15);
    final Color textColor = isCurrentMonth ? Colors.black : Colors.white;
    final Color accentColor = _getNumberColor(personalMonth);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrentMonth
              ? Colors.amber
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
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    '$personalMonth',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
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
                      monthName.toUpperCase(),
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                    if (isCurrentMonth) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'JETZT',
                          style: TextStyle(
                            color: Colors.amber,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  monthData['theme']!,
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.9),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  monthData['energy']!,
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.7),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          // Energie-Level-Indikator
          _buildEnergyLevelIndicator(personalMonth, textColor),
        ],
      ),
    );
  }

  Widget _buildEnergyLevelIndicator(int personalMonth, Color textColor) {
    final energyLevel = _getEnergyLevel(personalMonth);
    final bars = (energyLevel * 5).round();

    return Column(
      children: [
        Row(
          children: List.generate(5, (index) {
            return Container(
              margin: const EdgeInsets.only(left: 2),
              width: 4,
              height: 20 - (index * 3),
              decoration: BoxDecoration(
                color: index < bars
                    ? textColor.withValues(alpha: 0.8)
                    : textColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
        ),
        const SizedBox(height: 4),
        Text(
          '${(energyLevel * 100).toInt()}%',
          style: TextStyle(
            color: textColor.withValues(alpha: 0.7),
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // 🆕 PARTNER-KOMPATIBILITÄTS-TAB
  Widget _buildPartnerCompatibilityTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, _topInset(context), 20, _bottomInset()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('PARTNER-KOMPATIBILITÄT'),
          const SizedBox(height: 16),

          // Partner auswählen/laden Button
          if (_partnerProfile == null)
            _buildLoadPartnerButton()
          else
            _buildPartnerInfoCard(),

          const SizedBox(height: 24),

          // Kompatibilitäts-Score
          if (_compatibilityScore != null) ...[
            _buildCompatibilityScoreCard(),
            const SizedBox(height: 24),

            // Harmonische Aspekte
            _buildSectionTitle('HARMONISCHE ASPEKTE ✨'),
            const SizedBox(height: 12),
            if (_harmonicAspects != null)
              ..._harmonicAspects!
                  .map((aspect) => _buildAspectCard(aspect, true)),

            const SizedBox(height: 24),

            // Herausfordernde Aspekte
            _buildSectionTitle('HERAUSFORDERNDE ASPEKTE ⚠️'),
            const SizedBox(height: 12),
            if (_challengingAspects != null)
              ..._challengingAspects!
                  .map((aspect) => _buildAspectCard(aspect, false)),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadPartnerButton() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Icon(Icons.favorite, size: 48, color: Color(0xFFE91E63)),
          const SizedBox(height: 16),
          Text(
            'Partner-Profil laden',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Lade ein zweites Profil, um die numerologische Kompatibilität zu berechnen',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white60,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _loadPartnerProfile,
            icon: Icon(Icons.person_add),
            label: Text('Partner laden'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFE91E63),
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPartnerInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFE91E63), Color(0xFF9C27B0)],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.favorite, color: Colors.white, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_partnerProfile!.firstName} ${_partnerProfile!.lastName}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Lebenszahl: $_partnerLifePath',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Schließen',
            onPressed: _clearPartnerProfile,
            icon: Icon(Icons.close, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildCompatibilityScoreCard() {
    final score = _compatibilityScore ?? 0;
    final percentage = (score / 10 * 100).round();
    final scoreColor = score >= 8
        ? Colors.green
        : score >= 6
            ? Colors.orange
            : Colors.red;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            scoreColor.withValues(alpha: 0.3),
            scoreColor.withValues(alpha: 0.1)
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scoreColor, width: 2),
      ),
      child: Column(
        children: [
          Text(
            'KOMPATIBILITÄTS-SCORE',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white70,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$score',
                style: TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                  color: scoreColor,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 16, left: 4),
                child: Text(
                  '/10',
                  style: TextStyle(
                    fontSize: 24,
                    color: Colors.white60,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$percentage% Kompatibilität',
            style: TextStyle(
              fontSize: 18,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _getCompatibilityDescription(score),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAspectCard(String aspect, bool isHarmonic) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isHarmonic
            ? Colors.green.withValues(alpha: 0.1)
            : Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHarmonic ? Colors.green : Colors.orange,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isHarmonic ? Icons.check_circle : Icons.warning,
            color: isHarmonic ? Colors.green : Colors.orange,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              aspect,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _clearPartnerProfile() {
    setState(() {
      _partnerProfile = null;
      _partnerLifePath = null;
      _partnerSoul = null;
      _partnerExpression = null;
      _compatibilityScore = null;
      _harmonicAspects = null;
      _challengingAspects = null;
    });
  }

  void _calculatePartnerCompatibility() {
    if (_partnerProfile == null || _profile == null) return;

    // Partner-Zahlen berechnen
    _partnerLifePath =
        NumerologyEngine.calculateLifePath(_partnerProfile!.birthDate);
    _partnerSoul = NumerologyEngine.calculateSoulNumber(
      _partnerProfile!.firstName,
      _partnerProfile!.lastName,
    );
    _partnerExpression = NumerologyEngine.calculateExpressionNumber(
      _partnerProfile!.firstName,
      _partnerProfile!.lastName,
    );

    // Kompatibilität berechnen
    int score = 0;
    _harmonicAspects = [];
    _challengingAspects = [];

    // Lebenszahl-Kompatibilität (40% Gewichtung)
    final lifePathDiff = (_lifePath! - _partnerLifePath!).abs();
    if (lifePathDiff == 0) {
      score += 4;
      _harmonicAspects!.add('Identische Lebenszahlen (${{
        _lifePath
      }}) - Tiefes gegenseitiges Verständnis');
    } else if (lifePathDiff <= 2) {
      score += 3;
      _harmonicAspects!.add(
          'Ähnliche Lebenswege ($_lifePath & $_partnerLifePath) - Gute Harmonie');
    } else if (lifePathDiff >= 5) {
      score += 1;
      _challengingAspects!
          .add('Unterschiedliche Lebenszahlen - Ergänzung durch Gegensätze');
    } else {
      score += 2;
    }

    // Seelenzahl-Kompatibilität (30% Gewichtung)
    final soulDiff = (_soul! - _partnerSoul!).abs();
    if (soulDiff == 0) {
      score += 3;
      _harmonicAspects!.add('Gleiche Seelenzahlen - Emotionale Verbindung');
    } else if (soulDiff <= 2) {
      score += 2;
      _harmonicAspects!
          .add('Harmonische Seelenzahlen - Emotionales Verständnis');
    } else {
      score += 1;
      _challengingAspects!.add(
          'Unterschiedliche emotionale Bedürfnisse - Kommunikation wichtig');
    }

    // Ausdruckszahl-Kompatibilität (30% Gewichtung)
    final expressionDiff = (_expression! - _partnerExpression!).abs();
    if (expressionDiff == 0) {
      score += 3;
      _harmonicAspects!
          .add('Identische Ausdruckszahlen - Gleiche Kommunikationsweise');
    } else if (expressionDiff <= 2) {
      score += 2;
      _harmonicAspects!.add('Ähnlicher Ausdruck - Gute Verständigung');
    } else {
      score += 1;
      _challengingAspects!
          .add('Unterschiedliche Kommunikationsstile - Toleranz fördern');
    }

    setState(() {
      _compatibilityScore = score;
    });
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
                size: 64, color: Color(0xFFFFD700)),
            const SizedBox(height: 16),
            const Text(
              'Personal Year Journey wird geladen...',
              style: TextStyle(fontSize: 18, color: Colors.white70),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadPersonalYearJourney,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                foregroundColor: Colors.black,
              ),
              child: const Text('Journey laden'),
            ),
          ],
        ),
      );
    }

    final year = _currentYearJourney!['year'] as int;
    final personalYear = _currentYearJourney!['personalYear'] as int;
    final monthlyEnergies =
        _currentYearJourney!['monthlyEnergies'] as List<dynamic>;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, _topInset(context), 20, _bottomInset()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFFFD700).withValues(alpha: 0.3),
                  const Color(0xFF1E1E1E),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFFFD700).withValues(alpha: 0.5),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        color: Color(0xFFFFD700), size: 32),
                    const SizedBox(width: 12),
                    Text(
                      'DEINE REISE $year',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFFD700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Personal Year: $personalYear',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _getYearThemeDescription(personalYear),
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Monatliche Energien
          _buildSectionTitle('MONATLICHE ENERGIEN'),
          const SizedBox(height: 16),

          ...monthlyEnergies
              .map((monthData) => _buildMonthEnergyCard(monthData)),

          const SizedBox(height: 24),

          // Meilensteine
          _buildSectionTitle('MEILENSTEINE'),
          const SizedBox(height: 16),

          if (_milestones.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text(
                  'Noch keine Meilensteine erfasst',
                  style: TextStyle(color: Colors.white60),
                ),
              ),
            )
          else
            ..._milestones.map((milestone) => _buildMilestoneCard(milestone)),

          const SizedBox(height: 24),

          // Journal Einträge
          _buildSectionTitle('JOURNAL'),
          const SizedBox(height: 16),

          if (_journalEntries.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text(
                  'Noch keine Journal-Einträge',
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
                    backgroundColor: const Color(0xFFFFD700),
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
                  label: const Text('Journal'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9C27B0),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
