// setState is called from an extension of the same State class.
// ignore_for_file: invalid_use_of_protected_member
part of '../gematria_calculator_screen.dart';

extension _Widgets1 on _GematriaCalculatorScreenState {
  void _calculateGematria() {
    if (_profile == null) return;

    final fullName = '${_profile!.firstName} ${_profile!.lastName}';

    // Gematria Berechnungen
    _hebrewFullName = GematriaEngine.calculateHebrewGematria(fullName);
    _latinFullName = GematriaEngine.calculateLatinGematria(fullName);
    _hebrewFirstName =
        GematriaEngine.calculateHebrewGematria(_profile!.firstName);
    _hebrewLastName =
        GematriaEngine.calculateHebrewGematria(_profile!.lastName);
    _latinFirstName =
        GematriaEngine.calculateLatinGematria(_profile!.firstName);
    _latinLastName = GematriaEngine.calculateLatinGematria(_profile!.lastName);
    _soulNumber = _reduceToSingleDigit(_hebrewFullName);
    _destinyNumber = _reduceToSingleDigit(_latinFullName);

    // Numerologie Berechnungen
    _lifePathNumber = NumerologyEngine.calculateLifePath(_profile!.birthDate);
    _expressionNumber = NumerologyEngine.calculateExpressionNumber(
        _profile!.firstName, _profile!.lastName);
    _personalityNumber = NumerologyEngine.calculatePersonalityNumber(
        _profile!.firstName, _profile!.lastName);
    _personalYear = NumerologyEngine.calculatePersonalYear(
        _profile!.birthDate, DateTime.now());
  }

  Widget _buildMysticHeader() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: const LinearGradient(
          colors: [Color(0xFF673AB7), Color(0xFF9C27B0), Color(0xFF4A148C)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF673AB7).withValues(alpha: 0.4),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.auto_stories,
                  color: Color(0xFFFFD700), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${_profile!.firstName} ${_profile!.lastName}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Hebr + Lat als kompakte Chips rechts
              _miniNumber('HE', _hebrewFullName, const Color(0xFFFFD700)),
              const SizedBox(width: 6),
              _miniNumber('LAT', _latinFullName, const Color(0xFFE91E63)),
            ],
          ),
          const SizedBox(height: 10),
          _buildMultiTraditionRow(),
        ],
      ),
    );
  }

  Widget _miniNumber(String label, int value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Column(
        children: [
          Text(label,
              style: TextStyle(
                color: color,
                fontSize: 8,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              )),
          Text('$value',
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                height: 1,
              )),
        ],
      ),
    );
  }

  Widget _buildMultiTraditionRow() {
    final fullName = '${_profile?.firstName ?? ''} ${_profile?.lastName ?? ''}';
    final hebrew = GematriaEngine.toHebrew(fullName);
    final greekName = GematriaEngine.toGreek(fullName);
    final arabicName = GematriaEngine.toArabic(fullName);
    final gadol = GematriaEngine.calculateHebrewGadol(hebrew);
    final katan = GematriaEngine.calculateHebrewKatan(hebrew);
    final siduri = GematriaEngine.calculateHebrewSiduri(hebrew);
    final greek = GematriaEngine.calculateGreekIsopsephy(greekName);
    final arabic = GematriaEngine.calculateArabicAbjad(arabicName);
    // Kompakte horizontale Chips-Zeile mit Tap-to-Info statt Block-Layout.
    return SizedBox(
      height: 26,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _traditionChip('Gadol', gadol, const Color(0xFFFFC400)),
          const SizedBox(width: 6),
          _traditionChip('Katan', katan, const Color(0xFFFFAB00)),
          const SizedBox(width: 6),
          _traditionChip('Siduri', siduri, const Color(0xFFFF8F00)),
          const SizedBox(width: 6),
          _traditionChip('Griechisch', greek, const Color(0xFF00BCD4)),
          const SizedBox(width: 6),
          _traditionChip('Abjad', arabic, const Color(0xFF7C4DFF)),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () => showDialog(
              context: context,
              builder: (_) => WBAlertDialog(
                backgroundColor: const Color(0xFF1E1922),
                title: const Text('Multi-Tradition-Gematria',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
                content: Text(
                  'Hebräisch ist Standard-Mispar-Hechrachi.\n\n'
                  'Gadol nutzt erweiterte Endbuchstaben-Werte (Kaf-Sofit=500 statt 20 usw.).\n\n'
                  'Katan = reduzierter Wert (1-9).\n\n'
                  'Siduri = Ordinalwert (1-22).\n\n'
                  'Lateinische Namen werden Buchstabe für Buchstabe in die andere Schrift übertragen. Andere Umschriften ergeben andere Werte.\n\n'
                  'Hebräisch: $hebrew\nGriechisch: $greekName\nArabisch: $arabicName',
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 13, height: 1.5),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('OK',
                        style: TextStyle(color: Color(0xFFFFD700))),
                  ),
                ],
              ),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.info_outline,
                  size: 14, color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  Widget _traditionChip(String label, int value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              )),
          const SizedBox(width: 6),
          Text('$value',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              )),
        ],
      ),
    );
  }

  Widget _buildHeaderNumber(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withValues(alpha: 0.7),
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$value',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        indicator: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: const LinearGradient(
            colors: [Color(0xFF673AB7), Color(0xFFE91E63)],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white54,
        labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
        tabs: const [
          // ✅ ORIGINAL 5 TABS (bleiben erhalten)
          Tab(text: 'ÜBERSICHT'),
          Tab(text: 'VERGANGENHEIT'),
          Tab(text: 'GEGENWART'),
          Tab(text: 'ZUKUNFT'),
          Tab(text: 'LEBENSABSCHNITTE'),

          // 🆕 NEUE 9 FEATURES
          Tab(icon: Icon(Icons.calculate, size: 18), text: 'RECHNER'),
          Tab(icon: Icon(Icons.favorite, size: 18), text: 'KOMPATIBILITÄT'),
          Tab(icon: Icon(Icons.swap_horiz, size: 18), text: 'VARIANTEN'),
          Tab(icon: Icon(Icons.access_time, size: 18), text: 'ZEITZYKLEN'),
          Tab(icon: Icon(Icons.lock, size: 18), text: 'ENCODER'),
          Tab(icon: Icon(Icons.book, size: 18), text: 'LEXIKON'),
          Tab(icon: Icon(Icons.bar_chart, size: 18), text: 'CHARTS'),
          Tab(icon: Icon(Icons.book_outlined, size: 18), text: 'TAGEBUCH'),
          Tab(icon: Icon(Icons.people, size: 18), text: 'COMMUNITY'),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMysticIntro(),
          const SizedBox(height: 24),
          _buildNameVibrationsCard(),
          const SizedBox(height: 24),
          _buildSoulDestinyCard(),
        ],
      ),
    );
  }

  Widget _buildMysticIntro() {
    final name = _profile!.firstName;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFFD700).withValues(alpha: 0.1),
            const Color(0xFF1E1E1E),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.menu_book, color: Color(0xFFFFD700), size: 24),
              SizedBox(width: 12),
              Text(
                'DEINE NAMENS-SAGA',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFFD700),
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '$name, dein Name ist nicht nur ein Wort – er ist eine heilige Formel, ein kabbalistischer Code, der deine gesamte Lebensreise enthält. Jeder Buchstabe trägt eine numerische Schwingung, und zusammen erzählen sie die Geschichte deiner Seele.\n\nDie Gematria ist die uralte Wissenschaft, mit der Mystiker seit Jahrtausenden die verborgenen Bedeutungen hinter Worten und Namen entschlüsseln. Dein Name ${_profile!.firstName} ${_profile!.lastName} schwingt mit der Frequenz $_hebrewFullName (hebräisch) und $_latinFullName (lateinisch).\n\nDiese Zahlen sind der Schlüssel zu deiner Vergangenheit, deiner Gegenwart und deiner Zukunft. Lass uns gemeinsam das Buch deines Lebens öffnen...',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNameVibrationsCard() {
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
          const Row(
            children: [
              Icon(Icons.vibration, color: Color(0xFFCE93D8), size: 24),
              SizedBox(width: 12),
              Text(
                'DIE SCHWINGUNG DEINES NAMENS',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFCE93D8),
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildVibrationRow('Vorname (ICH-Essenz)', _profile!.firstName,
              GematriaEngine.calculateHebrewGematria(_profile!.firstName)),
          const SizedBox(height: 12),
          _buildVibrationRow('Nachname (Erbe)', _profile!.lastName,
              GematriaEngine.calculateHebrewGematria(_profile!.lastName)),
          const SizedBox(height: 12),
          _buildVibrationRow('Voller Name (Lebensauftrag)',
              '${_profile!.firstName} ${_profile!.lastName}', _hebrewFullName),
        ],
      ),
    );
  }

  Widget _buildVibrationRow(String label, String name, int value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: const Color(0xFF0D0D0D).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFFFD700),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: const LinearGradient(
                colors: [Color(0xFF673AB7), Color(0xFFE91E63)],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$value',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSoulDestinyCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: const LinearGradient(
          colors: [Color(0xFFE91E63), Color(0xFF1E1E1E)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE91E63)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.my_location, color: Color(0xFFFFD700), size: 24),
              SizedBox(width: 12),
              Text(
                'SEELEN-ZAHL & SCHICKSALS-ZAHL',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFFD700),
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildNumberCircle(
                    'SEELE', _soulNumber, const Color(0xFF9C27B0)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildNumberCircle(
                    'SCHICKSAL', _destinyNumber, const Color(0xFFE91E63)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: const Color(0xFF0D0D0D).withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Deine Seelen-Zahl $_soulNumber zeigt deine innere Essenz. Deine Schicksals-Zahl $_destinyNumber offenbart deinen äußeren Lebensweg. Zusammen bilden sie die vollständige Symphonie deines Seins.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.white.withValues(alpha: 0.9),
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumberCircle(String label, int number, Color color) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [color, color.withValues(alpha: 0.6)],
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.5),
                blurRadius: 15,
              ),
            ],
          ),
          child: Center(
            child: Text(
              '$number',
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildPastTab() {
    final name = _profile!.firstName;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStorySection(
            '🌙 DIE VERGANGENHEIT - WOHER DU KOMMST',
            _getPastStoryText(name, _hebrewFullName),
            const Color(0xFF673AB7),
          ),
          const SizedBox(height: 24),
          _buildStorySection(
            '👶 KINDHEIT & PRÄGUNG (0-21 Jahre)',
            _getChildhoodText(name, _soulNumber),
            const Color(0xFF9C27B0),
          ),
          const SizedBox(height: 24),
          _buildStorySection(
            '🌱 FRÜHE ERWACHSENENZEIT (21-35 Jahre)',
            _getYoungAdultText(name, _destinyNumber),
            const Color(0xFF7B1FA2),
          ),
        ],
      ),
    );
  }

  Widget _buildPresentTab() {
    final name = _profile!.firstName;
    final currentAge = DateTime.now().year - _profile!.birthDate.year;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStorySection(
            '⭐ DIE GEGENWART - WO DU JETZT STEHST',
            _getPresentStoryText(name, currentAge, _latinFullName),
            const Color(0xFFFFD700),
          ),
          const SizedBox(height: 24),
          _buildStorySection(
            '🎯 DEINE AKTUELLE LEBENSAUFGABE',
            _getCurrentMissionText(name, _soulNumber, _destinyNumber),
            const Color(0xFFE91E63),
          ),
          const SizedBox(height: 24),
          _buildStorySection(
            '💎 VERBORGENE TALENTE (JETZT AKTIVIEREN!)',
            _getHiddenTalentsText(name, _hebrewFullName),
            const Color(0xFF00BCD4),
          ),
        ],
      ),
    );
  }

  Widget _buildFutureTab() {
    final name = _profile!.firstName;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStorySection(
            '🔮 DIE ZUKUNFT - WOHIN DU GEHST',
            _getFutureStoryText(name, _latinFullName),
            const Color(0xFF9C27B0),
          ),
          const SizedBox(height: 24),
          _buildStorySection(
            '🌟 DEIN HÖCHSTES POTENZIAL',
            _getHighestPotentialText(name, _soulNumber),
            const Color(0xFFFFD700),
          ),
          const SizedBox(height: 24),
          _buildStorySection(
            '⚠️ WARNUNG VOR FALLSTRICKEN',
            _getFutureWarningsText(name, _destinyNumber),
            const Color(0xFFE91E63),
          ),
          const SizedBox(height: 24),
          _buildStorySection(
            '🏆 DEIN VERMÄCHTNIS',
            _getLegacyText(name, _hebrewFullName),
            const Color(0xFF673AB7),
          ),
        ],
      ),
    );
  }

  Widget _buildLifePhasesTab() {
    final name = _profile!.firstName;
    final birthYear = _profile!.birthDate.year;
    final currentAge = DateTime.now().year - birthYear;
    final currentYear = DateTime.now().year;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Jugend-Phase (immer anzeigen)
          _buildPhaseCard(
            'JUGEND-PHASE',
            currentAge < 28
                ? '$birthYear-$currentYear'
                : '$birthYear-${birthYear + 28}',
            currentAge < 28 ? '0-$currentAge Jahre' : '0-28 Jahre',
            _getYouthPhaseText(name, _soulNumber, currentAge),
            const Color(0xFFE91E63),
            isActive: currentAge < 28,
            isPast: currentAge >= 28,
          ),
          const SizedBox(height: 16),
          // Reife-Phase
          _buildPhaseCard(
            'REIFE-PHASE',
            currentAge < 28
                ? '${birthYear + 28}-${birthYear + 56}'
                : (currentAge < 56
                    ? '${birthYear + 28}-$currentYear'
                    : '${birthYear + 28}-${birthYear + 56}'),
            currentAge < 28
                ? '28-56 Jahre'
                : (currentAge < 56 ? '28-$currentAge Jahre' : '28-56 Jahre'),
            _getMaturityPhaseText(name, _destinyNumber, currentAge),
            const Color(0xFF9C27B0),
            isActive: currentAge >= 28 && currentAge < 56,
            isPast: currentAge >= 56,
            isFuture: currentAge < 28,
          ),
          const SizedBox(height: 16),
          // Weisheits-Phase
          _buildPhaseCard(
            'WEISHEITS-PHASE',
            currentAge < 56
                ? '${birthYear + 56}+'
                : '${birthYear + 56}-$currentYear',
            currentAge < 56 ? '56+ Jahre' : '$currentAge+ Jahre',
            _getWisdomPhaseText(name, _hebrewFullName, currentAge),
            const Color(0xFFFFD700),
            isActive: currentAge >= 56,
            isFuture: currentAge < 56,
          ),
          const SizedBox(height: 24),
          _buildStorySection(
            '♾️ DIE EWIGE WIEDERKEHR',
            _getCyclicPatternText(name, _latinFullName, currentAge),
            const Color(0xFF673AB7),
          ),
        ],
      ),
    );
  }

  Widget _buildStorySection(String title, String content, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.2),
            const Color(0xFF1E1E1E),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 24,
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: color,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhaseCard(
      String phase, String years, String age, String description, Color color,
      {bool isActive = false, bool isPast = false, bool isFuture = false}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: isActive ? 0.5 : (isPast ? 0.2 : 0.3)),
            const Color(0xFF1E1E1E),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color,
          width: isActive ? 3 : 2,
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.5),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  if (isActive)
                    Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: WBBoxDecoration(
                        world: WBWorld.energie,
                        gradient: LinearGradient(
                          colors: [color, color.withValues(alpha: 0.7)],
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'JETZT',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  Text(
                    phase,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: color,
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
                  color: color.withValues(alpha: isActive ? 0.5 : 0.3),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color),
                ),
                child: Text(
                  age,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (isPast)
                const Icon(Icons.check_circle,
                    color: Color(0xFF4CAF50), size: 16),
              if (isFuture)
                const Icon(Icons.access_time,
                    color: Color(0xFFFFD700), size: 16),
              if (isPast || isFuture) const SizedBox(width: 6),
              Text(
                years,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            description,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractiveCalculatorTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('🔢 INTERAKTIVER NAME-RECHNER',
              'Berechne Gematria für beliebige Namen'),
          const SizedBox(height: 20),

          // Input Field
          TextField(
            controller: _calculatorController,
            style: const TextStyle(color: Colors.white, fontSize: 18),
            decoration: InputDecoration(
              hintText: 'Name oder Wort eingeben...',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
              filled: true,
              fillColor: const Color(0x66000000),
              border: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF673AB7)),
              ),
              enabledBorder: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF673AB7)),
              ),
              focusedBorder: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFE91E63), width: 2),
              ),
            ),
            onChanged: (value) {
              setState(() {
                _calcName = value;
                _calcHebrew = GematriaEngine.calculateHebrewGematria(value);
                _calcLatin = GematriaEngine.calculateLatinGematria(value);
                _calcEnglish = GematriaEngine.calculateEnglishGematria(value);
                _calcPythagorean = GematriaEngine.calculatePythagorean(value);
              });
            },
          ),

          if (_calcName.isNotEmpty) ...[
            const SizedBox(height: 24),
            _buildCalculatorResults(),

            // Save Button
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton.icon(
                onPressed: () =>
                    _saveCalculationToHistory(_calcName, _calcHebrew),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: WBSlabShape(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.save, size: 20),
                label: const Text('BERECHNUNG SPEICHERN',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              ),
            ),
          ],

          // History Section
          if (_calculationHistory.isNotEmpty) ...[
            const SizedBox(height: 32),
            _buildSectionTitle(
                '📜 LETZTE BERECHNUNGEN', 'Deine gespeicherten Gematria-Werte'),
            const SizedBox(height: 16),
            ..._calculationHistory.map((calc) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildHistoryCard(calc),
                )),
          ],
        ],
      ),
    );
  }
}
