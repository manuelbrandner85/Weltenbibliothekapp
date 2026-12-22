// setState is called from an extension of the same State class.
// ignore_for_file: invalid_use_of_protected_member
part of '../numerology_calculator_screen.dart';

extension _Widgets1 on _NumerologyCalculatorScreenState {
  void _calculateAll() {
    if (_profile == null) return;

    final now = DateTime.now();

    // Tool-Nutzung tracken (+5 Punkte)
    StreakTrackingService().trackToolUsage('numerology');

    setState(() {
      // Kern-Zahlen
      _lifePath = NumerologyEngine.calculateLifePath(_profile!.birthDate);
      _soul = NumerologyEngine.calculateSoulNumber(
          _profile!.firstName, _profile!.lastName);
      _expression = NumerologyEngine.calculateExpressionNumber(
          _profile!.firstName, _profile!.lastName);
      _personality = NumerologyEngine.calculatePersonalityNumber(
          _profile!.firstName, _profile!.lastName);

      // Zeit-Zahlen
      _personalYear =
          NumerologyEngine.calculatePersonalYear(_profile!.birthDate, now);
      _personalMonth =
          NumerologyEngine.calculatePersonalMonth(_profile!.birthDate, now);
      _personalDay =
          NumerologyEngine.calculatePersonalDay(_profile!.birthDate, now);

      // Zyklen
      _lifeCycles = NumerologyEngine.calculateLifeCycles(_profile!.birthDate);
      _pinnacles =
          NumerologyEngine.calculatePinnacleCycles(_profile!.birthDate);
      _challenges = NumerologyEngine.calculateChallenges(_profile!.birthDate);

      // Spezielle Zahlen
      _masterNumbers = NumerologyEngine.findMasterNumbers(
        _profile!.firstName,
        _profile!.lastName,
        _profile!.birthDate,
      );
      _karmaNumbers = NumerologyEngine.findKarmaNumbers(
        _profile!.firstName,
        _profile!.lastName,
        _profile!.birthDate,
      );
    });
  }

  Widget _buildCoreNumbersTab() {
    // Aktuelle Werte basierend auf System-Toggle:
    // Lebenszahl bleibt immer pythagoraeisch (basiert auf Datum, nicht Name).
    final soul = _chaldeanMode && _profile != null
        ? NumerologyEngine.calculateChaldeanSoul(
            _profile!.firstName, _profile!.lastName)
        : (_soul ?? 0);
    final expression = _chaldeanMode && _profile != null
        ? NumerologyEngine.calculateChaldeanName(
            _profile!.firstName, _profile!.lastName)
        : (_expression ?? 0);
    final personality = _chaldeanMode && _profile != null
        ? NumerologyEngine.calculateChaldeanPersonality(
            _profile!.firstName, _profile!.lastName)
        : (_personality ?? 0);
    final lifePath = _lifePath ?? 0;
    final path = lifePathTexts(lifePath);
    final together = togetherSections(lifePath, soul, expression, personality);
    String weg(bool? vokale, String label, String gezaehlt) => _method(
        gezaehlt,
        NumerologyEngine.explainNameNumber(
            _profile!.firstName, _profile!.lastName,
            vowelsOnly: vokale, label: label, chaldean: _chaldeanMode));

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, _topInset(context), 20, _bottomInset()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kompakter Profil-Header (immer sichtbar -- ersetzt das
          // gelegentlich unsichtbare HoverGlowCard).
          _buildProfileHeader(),
          FuerWen(person: _person, onGewaehlt: _choose),
          const SizedBox(height: 14),
          _buildSystemToggle(),
          const SizedBox(height: 16),
          _buildSectionTitle(_chaldeanMode
              ? 'Chaldäisch gerechnet'
              : 'Pythagoreisch gerechnet'),
          const SizedBox(height: 16),
          _buildNumberCard(
            'Lebenszahl',
            lifePath,
            'Dein Weg, aus deinem Geburtsdatum',
            const Color(0xFF9E38FF),
            Icons.my_location,
            sections: [
              ...lifePathSections(lifePath),
              if (lifePath > 0)
                (
                  'Ganz persönlich',
                  lifePathStory(_profile?.firstName ?? 'Du', lifePath)
                ),
            ],
          ),
          const SizedBox(height: 12),
          _buildNumberCard(
            'Seelenzahl',
            soul,
            'Was du dir wünschst, aus den Vokalen deines Namens',
            const Color(0xFF9E38FF),
            Icons.favorite,
            sections: [
              ...soulSections(soul),
              if (soul > 0)
                (
                  'Ganz persönlich',
                  soulStory(_profile?.firstName ?? 'Du', soul)
                ),
            ],
          ),
          const SizedBox(height: 12),
          _buildNumberCard(
            'Ausdruckszahl',
            expression,
            'Was du gut kannst, aus allen Buchstaben',
            const Color(0xFF9E38FF),
            Icons.stars,
            sections: [
              ...expressionSections(expression),
              if (expression > 0)
                (
                  'Ganz persönlich',
                  expressionStory(_profile?.firstName ?? 'Du', expression)
                ),
            ],
          ),
          const SizedBox(height: 12),
          _buildNumberCard(
            'Persönlichkeitszahl',
            personality,
            'Wie du auf andere wirkst, aus den Konsonanten',
            const Color(0xFF871AB5),
            Icons.person,
            sections: [
              ...personalitySections(personality),
              if (personality > 0)
                (
                  'Ganz persönlich',
                  personalityStory(_profile?.firstName ?? 'Du', personality)
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (together.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildSectionTitle('Deine Zahlen zusammen'),
            const SizedBox(height: 12),
            WBPanel(
              world: WBWorld.energie,
              child: SizedBox(
                width: double.infinity,
                child: TextSections(together),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (_profile?.forCalculation != null && lifePath > 0)
            RechenwegBox(
              tool: 'Numerologie',
              ueberlieferung: 'numerologie',
              accent: const Color(0xFFBB85FF),
              merken: _person == null,
              schritte: [
                RechenSchritt('Lebenszahl', '$lifePath',
                    rechnung: 'Tag, Monat und Jahr werden einzeln '
                        'zusammengezählt, dann alles zusammen. 11, 22 und 33 '
                        'bleiben stehen. ${lebenszahlWeg(_profile!.birthDate)}'),
                if (expression > 0)
                  RechenSchritt('Ausdruckszahl', '$expression',
                      rechnung: weg(null, 'Ausdruckszahl',
                          'Gezählt werden alle Buchstaben deines Namens.')),
                if (soul > 0)
                  RechenSchritt('Seelenzahl', '$soul',
                      rechnung: weg(true, 'Seelenzahl',
                          'Gezählt werden nur die Vokale deines Namens.')),
                if (personality > 0)
                  RechenSchritt('Persönlichkeitszahl', '$personality',
                      rechnung: weg(false, 'Persönlichkeitszahl',
                          'Gezählt werden nur die Konsonanten deines Namens.')),
              ],
            ),
          SoulReadingCard(person: _person),
          if (path != null)
            SpiritForYou(
              meaning: 'Mit der Lebenszahl $lifePath brauchst du vor allem '
                  '${path.$1}. Achte darauf, dass dafür im Alltag Platz ist.',
              today: path.$2,
              question: path.$3,
              source: 'Numerologie',
            ),
          _buildCalculationExpander(
            _chaldeanMode
                ? NumerologyEngine.chaldeanSystemInfo
                : NumerologyEngine.pythagoreanSystemInfo,
            const Color(0xFFBB85FF),
            title: 'Woher kommt diese Rechenart?',
          ),
          // Vergleichskarte: Geburtsname vs. aktueller Name (Verbesserung 2)
          if (_profile?.hasDifferentBirthName ?? false) ...[
            const SizedBox(height: 24),
            _buildBirthNameComparisonCard(),
          ],
        ],
      ),
    );
  }

  // ── Kompakter Profil-Header (v95 ersetzt _buildProfileCard im KERN-Tab,
  // der durch HoverGlowCard manchmal unsichtbar blieb) ───────────────────
  Widget _buildProfileHeader() {
    final p = _profile;
    final firstName = (p?.firstName.trim().isNotEmpty ?? false)
        ? p!.firstName
        : (p?.username.trim().isNotEmpty ?? false ? p!.username : 'Explorer');
    final fullName = '${p?.firstName ?? ''} ${p?.lastName ?? ''}'.trim();
    final birth = p == null
        ? ''
        : '${p.birthDate.day.toString().padLeft(2, '0')}.'
            '${p.birthDate.month.toString().padLeft(2, '0')}.'
            '${p.birthDate.year}';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF7C4DFF).withValues(alpha: 0.22),
            const Color(0xFF9E38FF).withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: const Color(0xFFBB85FF).withValues(alpha: 0.45), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C4DFF).withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFF9E38FF), Color(0xFFBB85FF)],
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              p?.avatarEmoji?.isNotEmpty == true
                  ? p!.avatarEmoji!
                  : firstName[0].toUpperCase(),
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 24),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName.isEmpty ? firstName : fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                if (birth.isNotEmpty)
                  Text('Geboren: $birth',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 14,
                          fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: const Color(0xFF7C4DFF).withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: const Color(0xFFBB85FF).withValues(alpha: 0.6)),
            ),
            child: Text(
              _chaldeanMode ? 'Chaldäisch' : 'Pythagoreisch',
              style: const TextStyle(
                  color: Color(0xFFEA80FC),
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSystemToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border:
            Border.all(color: const Color(0xFF7C4DFF).withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Expanded(
              child: _toggleButton(
                  label: 'Pythagoreisch',
                  active: !_chaldeanMode,
                  onTap: () => setState(() => _chaldeanMode = false))),
          Expanded(
              child: _toggleButton(
                  label: 'Chaldäisch',
                  active: _chaldeanMode,
                  onTap: () => setState(() => _chaldeanMode = true))),
        ],
      ),
    );
  }

  Widget _toggleButton({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: active
              ? const Color(0xFF7C4DFF).withValues(alpha: 0.32)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: const Color(0xFF7C4DFF).withValues(alpha: 0.4),
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : Colors.white70,
            fontSize: 14,
            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }

  // Vergleichskarte Geburtsname vs. aktueller Name (Verbesserung 2)
  Widget _buildBirthNameComparisonCard() {
    if (_profile == null) return const SizedBox.shrink();
    final cmp = NumerologyEngine.compareNameVibrations(
      _profile!.birthFirstName ?? _profile!.firstName,
      _profile!.birthMiddleNames,
      _profile!.birthLastName ?? _profile!.lastName,
      _profile!.firstName,
      _profile!.lastName,
    );
    final shift = cmp['vibrationShift'] as int;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: const Color(0xFFEBBE3A).withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.compare_arrows_rounded,
                      color: Color(0xFFEBBE3A), size: 20),
                  SizedBox(width: 8),
                  Text('Geburtsname und heutiger Name',
                      style: TextStyle(
                          color: Color(0xFFEBBE3A),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                      child: _comparisonColumn(
                          'Geburtsname',
                          cmp['birthExpression'] as int,
                          cmp['birthSoul'] as int)),
                  Container(
                    width: 1.2,
                    height: 60,
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                  Expanded(
                      child: _comparisonColumn(
                          'Heute',
                          cmp['currentExpression'] as int,
                          cmp['currentSoul'] as int)),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: const Color(0xFFEBBE3A).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('Unterschied: $shift',
                    style: const TextStyle(
                        color: Color(0xFFEBBE3A),
                        fontSize: 14,
                        fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 10),
              Text(
                cmp['shiftInterpretation'] as String,
                style: const TextStyle(
                    color: Colors.white, fontSize: 14, height: 1.45),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _comparisonColumn(String label, int expression, int soul) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(
                color: Colors.white60,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 0)),
        const SizedBox(height: 6),
        Text('Ausdruck $expression  ·  Seele $soul',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildTimeNumbersTab() {
    final day = _personalDay ?? 0;
    final month = monthTexts(_personalMonth ?? 0);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, _topInset(context), 20, _bottomInset()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Dein Jahr, dein Monat, dein Tag'),
          const SizedBox(height: 16),
          _buildNumberCard(
            'Persönliches Jahr ${DateTime.now().year}',
            _personalYear ?? 0,
            'Das Thema des ganzen Jahres',
            const Color(0xFF9E38FF),
            Icons.calendar_today,
            sections: yearSections(_personalYear ?? 0),
          ),
          const SizedBox(height: 12),
          _buildNumberCard(
            'Persönlicher Monat',
            _personalMonth ?? 0,
            'Das passt in den nächsten Wochen',
            const Color(0xFF9E38FF),
            Icons.event,
            sections: [
              ('Thema', '${month.$1}.'),
              ('Diesen Monat', month.$2),
            ],
          ),
          const SizedBox(height: 12),
          _buildNumberCard(
            'Persönlicher Tag',
            day,
            'Nur für heute',
            const Color(0xFFBB85FF),
            Icons.today,
            sections: [
              if (day >= 1 && day <= 9) ('Heute', spiritDayTexts[day - 1]),
            ],
          ),
          if (day >= 1 && day <= 9) ...[
            const SizedBox(height: 12),
            if (_profile?.forCalculation != null)
              RechenwegBox(
                tool: 'Numerologie',
                ueberlieferung: 'numerologie',
                accent: const Color(0xFFBB85FF),
                merken: _person == null,
                schritte: [
                  RechenSchritt('Persönliches Jahr', '${_personalYear ?? 0}'),
                  RechenSchritt('Persönlicher Tag', '$day',
                      rechnung: persoenlicherTagWeg(
                          _profile!.birthDate, DateTime.now()),
                      merken: false),
                ],
              ),
            SpiritForYou(
              meaning: '${spiritDayTexts[day - 1]} Dein Thema in diesem Monat: '
                  '${month.$1}.',
              today: spiritDaySteps[day - 1],
              source: 'Numerologie',
            ),
          ],
          const SizedBox(height: 24),
          _build9YearCycleCard(),
          const SizedBox(height: 24),
          _buildYearForecastTimeline(),
        ],
      ),
    );
  }

  Widget _buildCyclesTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, _topInset(context), 20, _bottomInset()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Drei große Abschnitte'),
          _buildIntro('Dein Leben in drei Teilen, jeder mit einem Grundton. '
              'Gerechnet aus Geburtsmonat, Tag und Jahr.'),
          const SizedBox(height: 16),
          if (_lifeCycles != null)
            ..._lifeCycles!.map((cycle) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildCycleCard(cycle),
                )),
          const SizedBox(height: 24),
          _buildSectionTitle('Vier Gipfel'),
          _buildIntro('Vier Zeiten, in denen eine Aufgabe besonders wichtig '
              'ist. In Büchern heißen sie „Pinnacles“.'),
          const SizedBox(height: 16),
          if (_pinnacles != null)
            ..._pinnacles!.map((pinnacle) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildPinnacleCard(pinnacle),
                )),
          const SizedBox(height: 24),
          _buildSectionTitle('Vier Übungsfelder'),
          _buildIntro('Was dir schwerer fallen kann, und eine kleine Übung '
              'dazu.'),
          const SizedBox(height: 16),
          if (_challenges != null)
            ..._challenges!.map((challenge) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildChallengeCard(challenge),
                )),
          ..._zyklenFuerDich(),
        ],
      ),
    );
  }

  // ── KOSMOS-Tab (Verbesserung 8) ──────────────────────────────────────
  Widget _buildKosmosTab() {
    final lp = _lifePath ?? 0;
    if (lp == 0) {
      return _buildEmptyCard('Dafür brauchen wir dein Geburtsdatum im Profil.',
          Icons.public_rounded);
    }
    final kab = CrossSystemEngine.getKabbalisticCorrespondence(lp);
    final hebrew = CrossSystemEngine.getHebrewLetterCorrespondence(lp);
    final tarot = CrossSystemEngine.getTarotCorrespondence(lp);
    final planet = CrossSystemEngine.getPlanetaryCorrespondence(lp);
    final freq = CrossSystemEngine.getResonanceFrequency(lp);
    final freqEffect = CrossSystemEngine.getFrequencyEffect(lp);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, _topInset(context), 20, _bottomInset()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Die $lp in anderen Überlieferungen'),
          const SizedBox(height: 6),
          const Text(
            'Andere Lehren verbinden mit derselben Zahl eigene Bilder.',
            style: TextStyle(color: Colors.white60, fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 16),
          _kosmosCard(
            icon: Icons.account_tree_rounded,
            iconLabel: kab['symbol'] as String,
            title: 'Kabbala · ${kab['sephira']}',
            subtitle: kab['sephiraName'] as String,
            body: kab['description'] as String,
            accent: const Color(0xFFEBBE3A),
          ),
          const SizedBox(height: 12),
          _kosmosCard(
            icon: Icons.translate_rounded,
            iconLabel: hebrew['symbol'] as String,
            title: 'Hebräischer Buchstabe · ${hebrew['letter']}',
            subtitle: 'Element: ${hebrew['element']} · ${hebrew['tarot']}',
            body: hebrew['description'] as String,
            accent: const Color(0xFF7C4DFF),
          ),
          const SizedBox(height: 12),
          _kosmosCard(
            icon: Icons.style_rounded,
            iconLabel: tarot['roman'] as String,
            title: 'Tarot · ${tarot['card']}',
            subtitle: 'Große Arkana',
            body: tarot['description'] as String,
            accent: const Color(0xFFBB85FF),
          ),
          const SizedBox(height: 12),
          _kosmosCard(
            icon: Icons.public_rounded,
            iconLabel: planet['symbol'] as String,
            title: 'Planet · ${planet['planet']}',
            subtitle: 'So ordnet die Astrologie ihn zu',
            body: planet['description'] as String,
            accent: const Color(0xFF4FC3F7),
          ),
          const SizedBox(height: 12),
          _kosmosCard(
            icon: Icons.graphic_eq_rounded,
            iconLabel: '${freq.toInt()} Hz',
            title: 'Solfeggio-Frequenz',
            subtitle: 'So ordnet die Überlieferung sie der $lp zu',
            body: freqEffect,
            accent: const Color(0xFF80FFE0),
          ),
          const SizedBox(height: 12),
          _kosmosFuerDich(lp, kab['sephira'] as String,
              tarot['card'] as String, planet['planet'] as String),
        ],
      ),
    );
  }

  Widget _kosmosCard({
    required IconData icon,
    required String iconLabel,
    required String title,
    required String subtitle,
    required String body,
    required Color accent,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            gradient: LinearGradient(
              colors: [
                accent.withValues(alpha: 0.14),
                accent.withValues(alpha: 0.04),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: accent.withValues(alpha: 0.45)),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: WBCoinDecoration(accent),
                alignment: Alignment.center,
                child: Text(
                  iconLabel,
                  style: const TextStyle(
                      color: WBCoinDecoration.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(icon, color: accent, size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(title,
                              style: TextStyle(
                                  color: accent,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.3)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 14)),
                    const SizedBox(height: 6),
                    Text(body,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 14, height: 1.45)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialNumbersTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, _topInset(context), 20, _bottomInset()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Meisterzahlen'),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Was ist eine ',
                    style: TextStyle(color: Colors.white70, fontSize: 14)),
                Fachwort('Meisterzahl',
                    erklaerung: 'Eine Meisterzahl ist eine 11, 22 oder 33, '
                        'die beim Zusammenzählen herauskommt. Sie wird nicht '
                        'weiter gekürzt. Die Numerologie liest sie als '
                        'verstärkte Form ihrer Grundzahl: 11 als starke 2, '
                        '22 als starke 4, 33 als starke 6.',
                    style: const TextStyle(color: Colors.white, fontSize: 14)),
                const Text('?',
                    style: TextStyle(color: Colors.white70, fontSize: 14)),
              ],
            ),
          ),
          _buildIntro('11, 22 und 33 gelten als verstärkte Zahlen und werden '
              'nicht weiter zusammengezählt.'),
          const SizedBox(height: 16),
          if (_masterNumbers != null && _masterNumbers!.isNotEmpty)
            ..._masterNumbers!.map((numItem) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildMasterNumberCard(numItem),
                ))
          else
            _buildEmptyCard(
                'Du hast keine Meisterzahl. Das geht den meisten so.',
                Icons.info_outline),
          const SizedBox(height: 24),
          _buildSectionTitle('Karma-Zahlen'),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Was ist eine ',
                    style: TextStyle(color: Colors.white70, fontSize: 14)),
                Fachwort('Karma-Zahl',
                    erklaerung: 'Karma-Zahlen sind 13, 14, 16 und 19. Wir '
                        'suchen sie in den Zwischensummen deiner Rechnung, '
                        'bevor gekürzt wird. Die Numerologie deutet sie als '
                        'Lernaufgaben. Dass sie aus früheren Leben stammen, '
                        'ist ein Glaube, kein Beleg.',
                    style: const TextStyle(color: Colors.white, fontSize: 14)),
                const Text('?',
                    style: TextStyle(color: Colors.white70, fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_karmaNumbers != null && _karmaNumbers!.isNotEmpty)
            ..._karmaNumbers!.map((numItem) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildKarmaNumberCard(numItem),
                ))
          else
            _buildEmptyCard(
                'Keine Karma-Zahlen gefunden', Icons.check_circle_outline),
          const SizedBox(height: 24),
          _buildSectionTitle('Brückenzahlen'),
          _buildIntro('Der Abstand zwischen zwei deiner Zahlen. Er zeigt, was '
              'beide Seiten verbindet. 11, 22 und 33 zählen hier als 2, 4 und '
              '6.'),
          const SizedBox(height: 12),
          _buildBridgeNumbersSection(),
          const SizedBox(height: 24),
          _buildSectionTitle('Die Zahlen in deinem Namen'),
          _buildIntro('So oft steckt jede Zahl in den Buchstaben deines '
              'Namens.'),
          const SizedBox(height: 12),
          _buildInclusionChartSection(),
          ..._spezialFuerDich(),
        ],
      ),
    );
  }

  // ── PDF Share (Verbesserung 7) ───────────────────────────────────────
  Future<void> _shareSoulPortrait() async {
    if (_profile == null ||
        _lifePath == null ||
        _expression == null ||
        _soul == null ||
        _personality == null ||
        _personalYear == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Numerologie wird noch berechnet ...')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Erstelle PDF ...')),
    );
    final owner = _person == null
        ? 'Mein numerologisches'
        : '${_profile!.firstName}, numerologisches';
    try {
      final inclusion = NumerologyEngine.calculateInclusionChart(
          _profile!.firstName, _profile!.lastName);
      final bridges = NumerologyEngine.calculateBridgeNumbers(
          _lifePath!, _expression!, _soul!, _personality!);
      final bytes = await NumerologyPdfService.generateSoulPortrait(
        profile: _profile!,
        lifePath: _lifePath!,
        soul: _soul!,
        expression: _expression!,
        personality: _personality!,
        personalYear: _personalYear!,
        masterNumbers: _masterNumbers ?? const [],
        karmaNumbers: _karmaNumbers ?? const [],
        inclusionChart: inclusion,
        bridgeNumbers: bridges,
      );
      StreakTrackingService().trackToolUsage('numerology_pdf');
      // Achievements: erstes PDF + 5-Shares-Progress
      final svc = AchievementService();
      await svc.incrementProgress('numerology_pdf_first');
      await svc.incrementProgress('numerology_pdf_share_5');
      // v95: ActivityLog -- Echtzeit-Sync zu Backend + UI-Event.
      await ActivityLogService.instance.logPdfShared(type: 'soul_portrait');
      if (kIsWeb) {
        await Share.shareXFiles(
          [
            XFile.fromData(bytes,
                mimeType: 'application/pdf', name: 'seelenportrait.pdf')
          ],
          text: '$owner Seelenporträt',
        );
        return;
      }
      final dir = await getTemporaryDirectory();
      final safeName =
          _profile!.firstName.replaceAll(RegExp(r'[^A-Za-z0-9]'), '_');
      final file = File('${dir.path}/seelenporträt_$safeName.pdf');
      await file.writeAsBytes(bytes);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/pdf')],
        text: '$owner Seelenporträt, erstellt mit Weltenbibliothek.',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'PDF konnte nicht geteilt werden. Bitte erneut versuchen.')),
      );
    }
  }

  // ── BRUECKENZAHLEN (Verbesserung 3) ──────────────────────────────────
  Widget _buildBridgeNumbersSection() {
    if (_lifePath == null ||
        _expression == null ||
        _soul == null ||
        _personality == null) {
      return _buildEmptyCard('Dafür brauchen wir deinen Namen im Profil.',
          Icons.hourglass_empty_rounded);
    }
    final bridges = NumerologyEngine.calculateBridgeNumbers(
      _lifePath!,
      _expression!,
      _soul!,
      _personality!,
    );
    return Column(
      children: bridges
          .map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color:
                              const Color(0xFFBB85FF).withValues(alpha: 0.35)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _miniNumber(
                                b['numberA'] as int, const Color(0xFF7C4DFF)),
                            const SizedBox(width: 8),
                            Container(
                              width: 36,
                              height: 1.5,
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                            const SizedBox(width: 6),
                            _miniNumber(
                              b['bridge'] as int,
                              const Color(0xFFEBBE3A),
                              outline: true,
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 36,
                              height: 1.5,
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                            const SizedBox(width: 8),
                            _miniNumber(
                                b['numberB'] as int, const Color(0xFF7C4DFF)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${b['labelA']} und ${b['labelB']}',
                          style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          (b['interpretation'] as String?) ?? '',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14, height: 1.45),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _miniNumber(int n, Color c, {bool outline = false}) {
    return Container(
      width: 36,
      height: 36,
      decoration: WBCoinDecoration(c),
      alignment: Alignment.center,
      child: Text(
        '$n',
        style: TextStyle(
            color: WBCoinDecoration.ink,
            fontWeight: FontWeight.w900,
            fontSize: 14),
      ),
    );
  }
}
