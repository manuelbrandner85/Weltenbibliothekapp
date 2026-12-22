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
          colors: [Color(0xFF9E38FF), Color(0xFF9E38FF), Color(0xFF4A148C)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF9E38FF).withValues(alpha: 0.4),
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
                  color: Color(0xFFBB85FF), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: PlainText(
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
              _miniNumber('Hebr.', _hebrewFullName, const Color(0xFFBB85FF)),
              const SizedBox(width: 6),
              _miniNumber('Lat.', _latinFullName, const Color(0xFF9E38FF)),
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
                fontSize: 14,
                fontWeight: FontWeight.w800,
                letterSpacing: 0,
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
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _traditionChip('Großer Wert', gadol, const Color(0xFFBB85FF)),
          const SizedBox(width: 6),
          _traditionChip('Kleiner Wert', katan, const Color(0xFFBB85FF)),
          const SizedBox(width: 6),
          _traditionChip('Reihenfolge', siduri, const Color(0xFFBB85FF)),
          const SizedBox(width: 6),
          _traditionChip('Griechisch', greek, const Color(0xFFBB85FF)),
          const SizedBox(width: 6),
          _traditionChip('Arabisch', arabic, const Color(0xFF7C4DFF)),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () => showDialog(
              context: context,
              builder: (_) => WBAlertDialog(
                backgroundColor: const Color(0xFF1E1922),
                title: const Text('So wird gerechnet',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
                scrollable: true,
                content: Text(
                  'Hebräisch: $_hebrewMethod\n\n'
                  'Lateinisch: $_latinMethod\n\n'
                  'Großer Wert (Gadol): Fünf Buchstaben zählen am Wortende mehr, Kaf zum Beispiel 500 statt 20.\n\n'
                  'Kleiner Wert (Katan): die Ziffern des hebräischen Werts zusammengezählt, bis eine kleine Zahl bleibt.\n\n'
                  'Reihenfolge (Siduri): der Platz im Alphabet, von 1 bis 22.\n\n'
                  'Arabisch (Abjad) und Griechisch: Auch dort hat jeder Buchstabe einen Zahlenwert.\n\n'
                  'Lateinische Namen werden Buchstabe für Buchstabe in die andere Schrift übertragen. Andere Umschriften ergeben andere Werte.\n\n'
                  'Hebräisch: $hebrew\nGriechisch: $greekName\nArabisch: $arabicName',
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 14, height: 1.5),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('OK',
                        style: TextStyle(color: Color(0xFFBB85FF))),
                  ),
                ],
              ),
            ),
            child: Container(
              width: 44,
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.info_outline,
                  size: 20, color: Colors.white70),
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
                fontSize: 14,
                fontWeight: FontWeight.w700,
              )),
          const SizedBox(width: 6),
          Text('$value',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              )),
        ],
      ),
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
            colors: [Color(0xFF9E38FF), Color(0xFF9E38FF)],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white54,
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        tabs: const [
          // ✅ ORIGINAL 5 TABS (bleiben erhalten)
          Tab(icon: Icon(Icons.calculate, size: 18), text: 'Rechner'),
          Tab(text: 'Übersicht'),
          Tab(text: 'Vergangenheit'),
          Tab(text: 'Gegenwart'),
          Tab(text: 'Zukunft'),
          Tab(text: 'Lebensabschnitte'),

          // 🆕 NEUE 9 FEATURES
          Tab(icon: Icon(Icons.favorite, size: 18), text: 'Zwei Namen'),
          Tab(icon: Icon(Icons.swap_horiz, size: 18), text: 'Varianten'),
          Tab(icon: Icon(Icons.access_time, size: 18), text: 'Zeitzyklen'),
          Tab(icon: Icon(Icons.lock, size: 18), text: 'Geheimschrift'),
          Tab(icon: Icon(Icons.book, size: 18), text: 'Lexikon'),
          Tab(icon: Icon(Icons.bar_chart, size: 18), text: 'Buchstaben'),
          Tab(icon: Icon(Icons.book_outlined, size: 18), text: 'Tagebuch'),
          Tab(icon: Icon(Icons.people, size: 18), text: 'Teilen'),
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
          FuerWen(person: _person, onGewaehlt: _choose),
          const SizedBox(height: 8),
          _buildSoulDestinyCard(),
          const SizedBox(height: 24),
          SoulReadingCard(person: _person),
          _forYou(
            _destinyNumber,
            meaning: _latinFullName == 0
                ? 'Deine Lebenszahl $_lifePathNumber steht für '
                    '${_meaningOf(_lifePathNumber).theme}. '
                    '${_meaningOf(_lifePathNumber).sentence}'
                : 'Dein Name hat lateinisch den Wert $_latinFullName. Das '
                    'führt zur Grundzahl ${_digit(_latinFullName)}, '
                    '${_meaningOf(_latinFullName).theme}. '
                    '${_meaningOf(_latinFullName).sentence} '
                    '${wordMatchText(_latinFullName)}',
            tool: 'Numerologie',
          ),
          const SizedBox(height: 24),
          _buildNameVibrationsCard(),
          const SizedBox(height: 24),
          _buildMysticIntro(),
        ],
      ),
    );
  }

  Widget _buildMysticIntro() {
    final saga = nameSaga(_profile!.firstName);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(
          colors: [
            const Color(0xFFBB85FF).withValues(alpha: 0.1),
            const Color(0xFF1E1E1E),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: const Color(0xFFBB85FF).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.menu_book, color: Color(0xFFBB85FF), size: 24),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Deine Namens-Saga',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFBB85FF),
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (saga.isEmpty)
            const Text(
              'Dafür brauchen wir deinen Vornamen in lateinischen oder '
              'hebräischen Buchstaben.',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            )
          else ...[
            const Text(
              'Im Hebräischen ist jeder Buchstabe auch eine Zahl, und sein '
              'Name hat oft eine eigene Bedeutung. So liest sich dein Vorname:',
              style:
                  TextStyle(color: Colors.white70, fontSize: 14, height: 1.45),
            ),
            const SizedBox(height: 14),
            TextSections(saga),
          ],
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
          colors: [Color(0xFF9E38FF), Color(0xFF1E1E1E)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF9E38FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.vibration, color: Color(0xFFBB85FF), size: 24),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Der Zahlenwert deines Namens',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFBB85FF),
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildVibrationRow('Vorname', _profile!.firstName,
              GematriaEngine.calculateHebrewGematria(_profile!.firstName)),
          const SizedBox(height: 12),
          _buildVibrationRow('Nachname', _profile!.lastName,
              GematriaEngine.calculateHebrewGematria(_profile!.lastName)),
          const SizedBox(height: 12),
          _buildVibrationRow('Ganzer Name',
              '${_profile!.firstName} ${_profile!.lastName}', _hebrewFullName),
          const SizedBox(height: 12),
          const Text(
            'Hebräisch: $_hebrewMethod\nLateinisch: $_latinMethod',
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
          ),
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
                    fontSize: 14,
                    color: Color(0xFFBB85FF),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                PlainText(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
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
                colors: [Color(0xFF9E38FF), Color(0xFF9E38FF)],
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
          colors: [Color(0xFF9E38FF), Color(0xFF1E1E1E)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF9E38FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.my_location, color: Color(0xFFBB85FF), size: 24),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Seelenzahl und Schicksalszahl',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFBB85FF),
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildNumberCircle(
                    'Seele', _soulNumber, const Color(0xFF9E38FF)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildNumberCircle(
                    'Schicksal', _destinyNumber, const Color(0xFF9E38FF)),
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
              _soulNumber == 0 || _destinyNumber == 0
                  ? 'Dafür brauchen wir deinen Namen in lateinischen Buchstaben.'
                  : 'Innen: Die Seelenzahl $_soulNumber steht für '
                      '${_meaningOf(_soulNumber).theme}.\n'
                      'Außen: Die Schicksalszahl $_destinyNumber steht für '
                      '${_meaningOf(_destinyNumber).theme}.',
              style: TextStyle(
                fontSize: 14,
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
          decoration: WBCoinDecoration(color),
          child: Center(
            child: Text(
              '$number',
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: WBCoinDecoration.ink,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
            letterSpacing: 0,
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
            'Die Vergangenheit - woher du kommst',
            _getPastStoryText(name, _hebrewFullName),
            const Color(0xFF9E38FF),
          ),
          const SizedBox(height: 24),
          _forYou(
            _soulNumber,
            meaning:
                '${_hebrewFullName == 0 ? 'Deine Lebenszahl ist die $_lifePathNumber' : 'Deine Seelen-Zahl ist die $_soulNumber, aus dem hebräischen Wert $_hebrewFullName'}. '
                'Sie steht für ${_meaningOf(_soulNumber).theme}. In der '
                'Gematria begleitet dich das Thema von klein auf.',
            today: 'Such ein altes Foto von dir heraus. Schreib auf, was du '
                'heute noch von diesem Kind in dir hast.',
            question: _meaningOf(_soulNumber).past,
          ),
          const SizedBox(height: 24),
          _buildStorySection(
            'KINDHEIT & PRÄGUNG (0-21 Jahre)',
            _getChildhoodText(name, _soulNumber),
            const Color(0xFF9E38FF),
          ),
          const SizedBox(height: 24),
          _buildStorySection(
            'FRÜHE ERWACHSENENZEIT (21-35 Jahre)',
            _getYoungAdultText(name, _destinyNumber),
            const Color(0xFF871AB5),
          ),
        ],
      ),
    );
  }

  Widget _buildPresentTab() {
    final name = _profile!.firstName;
    final currentAge = _age;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStorySection(
            'Die Gegenwart - wo du jetzt stehst',
            _getPresentStoryText(name, currentAge, _latinFullName),
            const Color(0xFFBB85FF),
          ),
          const SizedBox(height: 24),
          _forYou(
            _personalYear,
            meaning: 'Du bist im persönlichen Jahr $_personalYear. Das ist '
                '${personalYearText(_personalYear)}.',
            today: personalYearStep(_personalYear),
          ),
          const SizedBox(height: 24),
          _buildStorySection(
            'Deine aktuelle Lebensaufgabe',
            _getCurrentMissionText(name, _soulNumber, _destinyNumber),
            const Color(0xFF9E38FF),
          ),
          const SizedBox(height: 24),
          _buildStorySection(
            'Verborgene Talente (jetzt aktivieren!)',
            _getHiddenTalentsText(name, _hebrewFullName),
            const Color(0xFF00D3ED),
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
            'Die Zukunft - wohin du gehst',
            _getFutureStoryText(name, _latinFullName),
            const Color(0xFF9E38FF),
          ),
          const SizedBox(height: 24),
          _forYou(
            _destinyNumber,
            meaning: 'Deine Grundzahl ${_digit(_destinyNumber)} steht für '
                '${_meaningOf(_destinyNumber).theme}. Dein nächstes '
                'persönliches Jahr ist die $_nextYear, '
                '${personalYearText(_nextYear)}.',
            question: 'Was möchtest du in einem Jahr geschafft haben?',
          ),
          const SizedBox(height: 24),
          _buildStorySection(
            'Dein höchstes Potenzial',
            _getHighestPotentialText(name, _soulNumber),
            const Color(0xFFBB85FF),
          ),
          const SizedBox(height: 24),
          _buildStorySection(
            'Warnung vor Fallstricken',
            _getFutureWarningsText(name, _destinyNumber),
            const Color(0xFF9E38FF),
          ),
          const SizedBox(height: 24),
          _buildStorySection(
            'Dein Vermächtnis',
            _getLegacyText(name, _hebrewFullName),
            const Color(0xFF9E38FF),
          ),
        ],
      ),
    );
  }

  Widget _buildLifePhasesTab() {
    final name = _profile!.firstName;
    final birthYear = _profile!.birthDate.year;
    final currentAge = _age;
    final currentYear = DateTime.now().year;
    final phaseNumber =
        currentAge >= 28 && currentAge < 56 ? _destinyNumber : _soulNumber;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _forYou(
            phaseNumber,
            meaning: 'Du bist $currentAge. Das ist Jahr ${currentAge % 7 + 1} '
                'von 7 in deinem ${currentAge ~/ 7 + 1}. Lebensabschnitt. '
                'Deine Zahl für diese Zeit ist die ${_digit(phaseNumber)}, '
                '${_meaningOf(phaseNumber).theme}.',
            question: 'Welches Thema kehrt in deinem Leben immer wieder?',
          ),
          const SizedBox(height: 24),
          // Jugend-Phase (immer anzeigen)
          _buildPhaseCard(
            'Jugend-Phase',
            currentAge < 28
                ? '$birthYear-$currentYear'
                : '$birthYear-${birthYear + 28}',
            currentAge < 28 ? '0-$currentAge Jahre' : '0-28 Jahre',
            _getYouthPhaseText(name, _soulNumber, currentAge),
            const Color(0xFF9E38FF),
            isActive: currentAge < 28,
            isPast: currentAge >= 28,
          ),
          const SizedBox(height: 16),
          // Reife-Phase
          _buildPhaseCard(
            'Reife-Phase',
            currentAge < 28
                ? '${birthYear + 28}-${birthYear + 56}'
                : (currentAge < 56
                    ? '${birthYear + 28}-$currentYear'
                    : '${birthYear + 28}-${birthYear + 56}'),
            currentAge < 28
                ? '28-56 Jahre'
                : (currentAge < 56 ? '28-$currentAge Jahre' : '28-56 Jahre'),
            _getMaturityPhaseText(name, _destinyNumber, currentAge),
            const Color(0xFF9E38FF),
            isActive: currentAge >= 28 && currentAge < 56,
            isPast: currentAge >= 56,
            isFuture: currentAge < 28,
          ),
          const SizedBox(height: 16),
          // Weisheits-Phase
          _buildPhaseCard(
            'Weisheits-Phase',
            currentAge < 56
                ? '${birthYear + 56}+'
                : '${birthYear + 56}-$currentYear',
            currentAge < 56 ? '56+ Jahre' : '$currentAge+ Jahre',
            _getWisdomPhaseText(name, _hebrewFullName, currentAge),
            const Color(0xFFBB85FF),
            isActive: currentAge >= 56,
            isFuture: currentAge < 56,
          ),
          const SizedBox(height: 24),
          _buildStorySection(
            'Die ewige Wiederkehr',
            _getCyclicPatternText(name, _latinFullName, currentAge),
            const Color(0xFF9E38FF),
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
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Long readings: first paragraph visible, the rest folds open.
          Builder(builder: (context) {
            final schnitt = content.indexOf('\n\n');
            if (content.length < 400 || schnitt < 0) {
              return Text(
                content,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.9),
                  height: 1.8,
                ),
              );
            }
            return AufklappText(
              kurz: content.substring(0, schnitt),
              lang: content.substring(schnitt + 2),
            );
          }),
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
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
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
                        'Jetzt',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  Text(
                    phase,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: color,
                      letterSpacing: 0,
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
                    fontSize: 14,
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
                    color: Color(0xFFBB85FF), size: 16),
              if (isPast || isFuture) const SizedBox(width: 6),
              Text(
                years,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            description,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }

  Widget _calculatorForYou() {
    final value = _calcLatin > 0 ? _calcLatin : _calcHebrew;
    if (value == 0) {
      return const Text(
        'Gib mindestens einen Buchstaben ein.',
        style: TextStyle(color: Colors.white70, fontSize: 14),
      );
    }
    return _forYou(
      value,
      meaning: 'Das Wort hat den Wert $value und die Grundzahl '
          '${_digit(value)}, ${_meaningOf(value).theme}.'
          '${_calcLatin > 0 ? ' ${wordMatchText(value)}' : ''}',
      question: 'Was verbindest du mit diesem Wort?',
    );
  }

  void _calculateWord(String value) => setState(() {
        _calcName = value;
        _calcHebrew = GematriaEngine.calculateHebrewGematria(value);
        _calcLatin = GematriaEngine.calculateLatinGematria(value);
        _calcEnglish = GematriaEngine.calculateEnglishGematria(value);
        _calcPythagorean = GematriaEngine.calculatePythagorean(value);
      });

  Widget _buildInteractiveCalculatorTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Interaktiver Name-Rechner',
              'Berechne Gematria für beliebige Namen'),
          const SizedBox(height: 20),

          SpiritPersonButton(
            onPicked: (p) {
              _calculatorController.text = p.fullName;
              _calculateWord(p.fullName);
            },
          ),
          // Input Field
          TextField(
            controller: _calculatorController,
            style: const TextStyle(color: Colors.white, fontSize: 20),
            decoration: InputDecoration(
              hintText: 'Name oder Wort eingeben...',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
              filled: true,
              fillColor: const Color(0x66000000),
              border: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF9E38FF)),
              ),
              enabledBorder: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF9E38FF)),
              ),
              focusedBorder: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFF9E38FF), width: 2),
              ),
            ),
            onChanged: _calculateWord,
          ),

          if (_calcName.isNotEmpty) ...[
            const SizedBox(height: 24),
            _buildCalculatorResults(),
            const SizedBox(height: 16),
            _calculatorForYou(),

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
                label: const Text('Berechnung speichern',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              ),
            ),
          ],

          // History Section
          if (_calculationHistory.isNotEmpty) ...[
            const SizedBox(height: 32),
            _buildSectionTitle(
                'Letzte Berechnungen', 'Deine gespeicherten Gematria-Werte'),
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
