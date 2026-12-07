// setState is called from an extension of the same State class.
// ignore_for_file: invalid_use_of_protected_member
part of '../numerology_calculator_screen.dart';

extension _Widgets2 on _NumerologyCalculatorScreenState {
  // ── INCLUSION CHART (Verbesserung 4) ─────────────────────────────────
  Widget _buildInclusionChartSection() {
    if (_profile == null) {
      return _buildEmptyCard('Inclusion-Chart erscheint nach Profil-Load.',
          Icons.hourglass_empty_rounded);
    }
    final chart = NumerologyEngine.calculateInclusionChart(
        _profile!.firstName, _profile!.lastName);
    final counts = (chart['numberCounts'] as Map).cast<int, int>();
    final missing = (chart['missingNumbers'] as List).cast<int>();
    final missingTexts =
        (chart['missingInterpretations'] as Map).cast<int, String>();

    Color cellColor(int c) {
      if (c == 0) return Colors.redAccent;
      if (c >= 3) return const Color(0xFFFFD54F);
      if (c >= 2) return Colors.lightGreenAccent;
      return Colors.white54;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.2,
          ),
          itemCount: 9,
          itemBuilder: (_, i) {
            final n = i + 1;
            final c = counts[n] ?? 0;
            final color = cellColor(c);
            return Container(
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: color.withValues(alpha: 0.6), width: 1.2),
                boxShadow: c >= 3
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.4),
                          blurRadius: 14,
                        ),
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('$n',
                      style: TextStyle(
                        color: color,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      )),
                  Text('${c}x',
                      style: TextStyle(
                        color: color.withValues(alpha: 0.85),
                        fontSize: 10,
                      )),
                ],
              ),
            );
          },
        ),
        if (missing.isNotEmpty) ...[
          const SizedBox(height: 14),
          const Text('Karmische Lektionen',
              style: TextStyle(
                  color: Colors.redAccent,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0)),
          const SizedBox(height: 6),
          ...missing.map((n) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: Colors.red.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: Colors.redAccent.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.redAccent.withValues(alpha: 0.2),
                        ),
                        child: Text('$n',
                            style: const TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          missingTexts[n] ?? '',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              height: 1.45),
                        ),
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ],
    );
  }

  // ignore: unused_element
  Widget _buildProfileCard() {
    return HoverGlowCard(
      glowColor: const Color(0xFF9C27B0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            colors: [
              const Color(0xFF9C27B0).withValues(alpha: 0.3),
              const Color(0xFF1E1E1E),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF9C27B0).withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF9C27B0), Color(0xFFFFD700)],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person, color: Colors.white, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_profile!.firstName} ${_profile!.lastName}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Geboren: ${_profile!.birthDate.day}.${_profile!.birthDate.month}.${_profile!.birthDate.year}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberCard(
      String title, int number, String description, Color color, IconData icon,
      {String? calculation}) {
    return HoverGlowCard(
      glowColor: color,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              // 🎨 Hyperrealistic glass card: 3-stop gradient + inner glow
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: const [0.0, 0.55, 1.0],
                colors: [
                  color.withValues(alpha: 0.32),
                  Colors.white.withValues(alpha: 0.04),
                  const Color(0xFF0A0613).withValues(alpha: 0.85),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: color.withValues(alpha: 0.55),
                width: 1.2,
              ),
              boxShadow: [
                // Außen-Glow
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 32,
                  spreadRadius: -4,
                  offset: const Offset(0, 6),
                ),
                // Innerer Tiefen-Schatten
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.55),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Glowing-Ring-Icon mit Doppel-Layer
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            color.withValues(alpha: 0.55),
                            color.withValues(alpha: 0.10),
                          ],
                        ),
                        border: Border.all(
                          color: color.withValues(alpha: 0.7),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.55),
                            blurRadius: 18,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Icon(icon, color: Colors.white, size: 26),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title.toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.75),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 3.0,
                            ),
                          ),
                          const SizedBox(height: 6),
                          // Cinematic Zahl mit Gradient-Shader + Glow
                          ShaderMask(
                            shaderCallback: (rect) => LinearGradient(
                              colors: [
                                Colors.white,
                                color.withValues(alpha: 0.9),
                              ],
                            ).createShader(rect),
                            child: Text(
                              number.toString(),
                              style: TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.w200,
                                color: Colors.white,
                                height: 1.0,
                                shadows: [
                                  Shadow(
                                    color: color.withValues(alpha: 0.85),
                                    blurRadius: 22,
                                  ),
                                  Shadow(
                                    color: color.withValues(alpha: 0.4),
                                    blurRadius: 40,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: color.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        // v95: Wenn description vom Caller gesetzt ist (z.B.
                        // CORE-Tab mit System-Prefix), nutze die. Sonst
                        // fallback auf die personalisierte Standard-Variante.
                        description.isNotEmpty
                            ? '$description\n\n${_getPersonalizedNumberText(title, number)}'
                            : _getPersonalizedNumberText(title, number),
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white.withValues(alpha: 0.94),
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                if (calculation != null && calculation.isNotEmpty)
                  _buildCalculationExpander(calculation, color),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // E1: Aufklappbarer "So wird gerechnet"-Block fuer Transparenz.
  Widget _buildCalculationExpander(String calculation, Color color) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(top: 4, bottom: 8),
        iconColor: color,
        collapsedIconColor: color.withValues(alpha: 0.7),
        title: Row(
          children: [
            Icon(Icons.calculate_outlined,
                size: 16, color: color.withValues(alpha: 0.85)),
            const SizedBox(width: 8),
            Text(
              'So wird gerechnet',
              style: TextStyle(
                fontSize: 12,
                color: color.withValues(alpha: 0.85),
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.black.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Text(
              calculation,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                fontFamily: 'monospace',
                color: Colors.white70,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrequencyCard() {
    return HoverGlowCard(
      glowColor: const Color(0xFFFFD700),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: const LinearGradient(
            colors: [Color(0xFF9C27B0), Color(0xFF4A148C)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFFFD700).withValues(alpha: 0.4),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            const Icon(Icons.graphic_eq, color: Color(0xFFFFD700), size: 48),
            const SizedBox(height: 16),
            Text(
              '${_coreFrequency?.toStringAsFixed(2) ?? '0.00'} Hz',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFFD700),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'DEINE KERNFREQUENZ',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Die Durchschnittsschwingung deiner wichtigsten Zahlen',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _build9YearCycleCard() {
    final year = _personalYear ?? 1;
    return HoverGlowCard(
      glowColor: const Color(0xFF673AB7),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF673AB7).withValues(alpha: 0.4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.repeat, color: Color(0xFF673AB7), size: 24),
                SizedBox(width: 12),
                Text(
                  '9-JAHRES-ZYKLUS',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFFCE93D8),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(9, (index) {
                final yearNum = index + 1;
                final isActive = yearNum == year;
                return Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isActive
                        ? const Color(0xFF9C27B0)
                        : const Color(0xFF673AB7).withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isActive
                          ? const Color(0xFFFFD700)
                          : const Color(0xFF673AB7).withValues(alpha: 0.5),
                      width: isActive ? 2 : 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      yearNum.toString(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isActive ? FontWeight.bold : FontWeight.w600,
                        color: isActive ? Colors.white : Colors.white60,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            Text(
              'Du befindest dich im Jahr $year von 9',
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCycleCard(Map<String, dynamic> cycle) {
    final colors = [
      const Color(0xFFE91E63),
      const Color(0xFF9C27B0),
      const Color(0xFF673AB7),
    ];
    final color = colors[cycle['cycle'] - 1];
    final cycleNames = ['JUGEND', 'REIFE', 'WEISHEIT'];

    return HoverGlowCard(
      glowColor: color,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            colors: [color.withValues(alpha: 0.2), const Color(0xFF1E1E1E)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(_getCycleIcon(cycle['cycle']), color: color, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      cycleNames[cycle['cycle'] - 1],
                      style: TextStyle(
                        fontSize: 14,
                        color: color,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: color.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${cycle['startAge']}-${cycle['endAge']} Jahre',
                    style: TextStyle(
                      fontSize: 12,
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    cycle['number'].toString(),
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cycle['theme'],
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: WBBoxDecoration(
                          world: WBWorld.energie,
                          color: const Color(0xFF0D0D0D).withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: _FormattedNumerologyText(
                          text: _getCyclePersonalizedText(cycle['cycle'],
                              cycle['number'], _profile?.firstName ?? 'Du'),
                          accent: color,
                          baseFontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPinnacleCard(Map<String, dynamic> pinnacle) {
    const color = Color(0xFFFFD700);
    final name = _profile?.firstName ?? 'Du';

    return HoverGlowCard(
      glowColor: color,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            colors: [color.withValues(alpha: 0.2), const Color(0xFF1E1E1E)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.star, color: Color(0xFFFFD700), size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'GIPFELPUNKT ${pinnacle['pinnacle']}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFFFFD700),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: color.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    'Ab ${pinnacle['startAge']} Jahren',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFFFFD700),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        color.withValues(alpha: 0.3),
                        color.withValues(alpha: 0.1)
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    pinnacle['number'].toString(),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFD700),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pinnacle['theme'],
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: WBBoxDecoration(
                          world: WBWorld.energie,
                          color: const Color(0xFF0D0D0D).withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: _FormattedNumerologyText(
                          text: _getPinnaclePersonalText(
                              pinnacle['pinnacle'] as int,
                              pinnacle['number'] as int,
                              pinnacle['startAge'] as int,
                              name),
                          accent: color,
                          baseFontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChallengeCard(Map<String, dynamic> challenge) {
    const color = Color(0xFFE91E63);
    final name = _profile?.firstName ?? 'Du';
    final challengeNum = challenge['challenge'] as int;
    final number = challenge['number'] as int;
    final stage = _challengeStageLabel(challengeNum);

    return HoverGlowCard(
      glowColor: color,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            colors: [color.withValues(alpha: 0.18), const Color(0xFF1E1E1E)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.fitness_center, color: color, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HERAUSFORDERUNG $challengeNum · $stage',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: color,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            number.toString(),
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                              color: color,
                              height: 1,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              challenge['theme'] as String,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: const Color(0xFF0D0D0D).withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _FormattedNumerologyText(
                text: _getChallengePersonalText(challengeNum, number, name),
                accent: color,
                baseFontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMasterNumberCard(int number) {
    final name = _profile?.firstName ?? 'Du';

    return HoverGlowCard(
      glowColor: const Color(0xFFFFD700),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF9C27B0), Color(0xFF673AB7), Color(0xFF4A148C)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFFFD700).withValues(alpha: 0.6),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFD700).withValues(alpha: 0.3),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome,
                    color: Color(0xFFFFD700), size: 32),
                const SizedBox(width: 12),
                const Text(
                  'MEISTERZAHL ENTDECKT!',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFFFFD700),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFFFD700), width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFD700).withValues(alpha: 0.5),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: Text(
                  number.toString(),
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFD700),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: const Color(0xFF000000).withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getMasterNumberTitle(number),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFD700),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _FormattedNumerologyText(
                    text: _getMasterNumberPersonalText(number, name),
                    accent: const Color(0xFFFFD700),
                    baseFontSize: 14,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
