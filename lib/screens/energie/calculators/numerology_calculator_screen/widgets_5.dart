// setState is called from an extension of the same State class.
// ignore_for_file: invalid_use_of_protected_member
part of '../numerology_calculator_screen.dart';

/// Splits a long text after a sentence end near [ziel] characters: the short
/// part stays visible, the rest can be opened.
(String, String) _teilen(String text, {int ziel = 220}) {
  final t = text.trim();
  if (t.length <= ziel + 80) return (t, '');
  final ende = RegExp(r'[.!?](\s|$)');
  for (final m in ende.allMatches(t)) {
    if (m.end >= ziel) {
      return (t.substring(0, m.end).trim(), t.substring(m.end).trim());
    }
  }
  return (t, '');
}

extension _Widgets5 on _NumerologyCalculatorScreenState {
  /// A section title and its text; long texts open with "Mehr lesen".
  Widget _abschnitt(String label, String text) {
    final (kurz, lang) = _teilen(text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: Color(0xFFBB85FF),
                fontSize: 14,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        if (lang.isEmpty)
          Text(kurz,
              style: const TextStyle(
                  color: Color(0xFFF3ECE0), fontSize: 16, height: 1.45))
        else
          AufklappText(kurz: kurz, lang: lang),
      ],
    );
  }

  /// Short sections as they are, long ones folded.
  Widget _abschnitte(NumberSections sections) {
    final kurz = [
      for (final s in sections)
        if (s.$2.length <= 300) s,
    ];
    final lang = [
      for (final s in sections)
        if (s.$2.length > 300) s,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (kurz.isNotEmpty) TextSections(kurz),
        for (final s in lang) ...[
          const SizedBox(height: 12),
          _abschnitt(s.$1, s.$2),
        ],
      ],
    );
  }

  /// Writes into the one Spirit diary as well. A failure there must not
  /// lose the numerology entry, which is already saved.
  Future<void> _insSpiritTagebuch(String titel, String text) async {
    if (_person != null) return;
    try {
      await SpiritTagebuch.eintragen(
          werkzeug: 'Numerologie', titel: titel, text: text);
    } catch (e) {
      debugPrint('Numerologie: Spirit-Tagebuch: $e');
    }
  }

  /// Value of the section [label] in [sections], or null.
  String? _abschnittText(NumberSections sections, String label) {
    for (final s in sections) {
      if (s.$1 == label) return s.$2;
    }
    return null;
  }

  // ── Zyklen ─────────────────────────────────────────────────────────────

  Map<String, dynamic>? _aktuell(
      List<Map<String, dynamic>>? phasen,
      int Function(Map<String, dynamic>) start,
      int? Function(Map<String, dynamic>) ende) {
    if (phasen == null) return null;
    for (final p in phasen) {
      final e = ende(p);
      if (_age >= start(p) && (e == null || _age < e)) return p;
    }
    return null;
  }

  Map<String, dynamic>? get _aktuellerAbschnitt => _aktuell(
        _lifeCycles,
        (c) => c['startAge'] as int,
        (c) => c['cycle'] == 3 ? null : c['endAge'] as int,
      );

  Map<String, dynamic>? get _aktuellerGipfel => _aktuell(
        _pinnacles,
        (p) => p['startAge'] as int,
        (p) => p['pinnacle'] == 4
            ? null
            : (p['startAge'] as int) + (p['duration'] as int),
      );

  List<Widget> _zyklenFuerDich() {
    final abschnitt = _aktuellerAbschnitt;
    final gipfel = _aktuellerGipfel;
    if (abschnitt == null || gipfel == null || _profile == null) return [];
    final aNr = abschnitt['number'] as int;
    final gNr = gipfel['number'] as int;
    final aStart = abschnitt['startAge'] as int;
    final aEnde = abschnitt['cycle'] == 3 ? null : abschnitt['endAge'] as int;
    final gStart = gipfel['startAge'] as int;
    final gEnde =
        gipfel['pinnacle'] == 4 ? null : gStart + (gipfel['duration'] as int);
    final aTexte = cycleSections(aNr, aStart, aEnde, _age);
    final gTexte = pinnacleSections(gNr, gStart, gEnde, _age);
    final aWorum = _abschnittText(aTexte, 'Hier stehst du gerade') ?? '';
    final gWorum = _abschnittText(gTexte, 'Hier stehst du gerade') ?? '';
    final schritt = _abschnittText(gTexte, 'Ein Schritt') ??
        _abschnittText(aTexte, 'Ein Schritt') ??
        'Schreib auf, was dich in diesem Jahr am meisten beschäftigt.';
    // The third challenge runs through the whole life.
    final ganz = _challenges?.firstWhere((c) => c['challenge'] == 3,
        orElse: () => const <String, dynamic>{});
    final hNr = ganz?['number'] as int?;
    final b = _profile!.birthDate;
    final bis =
        gEnde == null ? 'für den Rest des Lebens' : 'bis du $gEnde bist';
    return [
      const SizedBox(height: 12),
      RechenwegBox(
        tool: 'Numerologie',
        ueberlieferung: 'numerologie',
        accent: const Color(0xFFBB85FF),
        merken: _person == null,
        schritte: [
          RechenSchritt('Abschnitt jetzt', '$aNr',
              rechnung: switch (abschnitt['cycle'] as int) {
                1 => 'Aus dem Geburtsmonat ${b.month}, auf eine Ziffer '
                    'gekürzt. Gilt bis 28.',
                2 => 'Aus dem Geburtstag ${b.day}, auf eine Ziffer gekürzt. '
                    'Gilt von 28 bis 56.',
                _ => 'Aus dem Geburtsjahr ${b.year}, auf eine Ziffer '
                    'gekürzt. Gilt ab 56.',
              }),
          RechenSchritt('Gipfel jetzt', '$gNr',
              rechnung: switch (gipfel['pinnacle'] as int) {
                1 => 'Monat plus Tag, gekürzt. Der erste Gipfel dauert 36 '
                    'minus deine Lebenszahl, also bis $gEnde.',
                2 => 'Tag plus Jahr, gekürzt. Neun Jahre lang.',
                3 => 'Erster plus zweiter Gipfel, gekürzt. Neun Jahre lang.',
                _ => 'Monat plus Jahr, gekürzt. Gilt ab $gStart.',
              }),
          if (hNr != null)
            RechenSchritt('Übungsfeld fürs ganze Leben', '$hNr',
                merken: false,
                rechnung: 'Abstand zwischen dem ersten und dem zweiten '
                    'Übungsfeld.'),
        ],
      ),
      SpiritForYou(
        meaning: 'Du bist ${_person == null ? 'jetzt' : 'gerade'} $_age und '
            'damit im Abschnitt „${cycleTitle(aNr)}“: $aWorum Dazu kommt '
            '$bis der Gipfel „${pinnacleTitle(gNr)}“: $gWorum'
            '${hNr != null ? ' Dein Übungsfeld fürs ganze Leben: ${challengeTitle(hNr)}.' : ''}',
        today: schritt,
        question: 'Woran merkst du gerade, dass „${pinnacleTitle(gNr)}“ dein '
            'Thema ist?',
        source: 'Numerologie',
      ),
    ];
  }

  // ── Spezial ────────────────────────────────────────────────────────────

  List<Widget> _spezialFuerDich() {
    if (_profile == null) return [];
    final meister = _masterNumbers ?? const <int>[];
    final karma = _karmaNumbers ?? const <int>[];
    final chart = NumerologyEngine.calculateInclusionChart(
        _profile!.firstName, _profile!.lastName);
    final fehlend = (chart['missingNumbers'] as List).cast<int>();
    final uebungen =
        (chart['missingInterpretations'] as Map).cast<int, String>();
    final teile = <String>[
      if (meister.isNotEmpty)
        'Du trägst die Meisterzahl ${meister.join(' und ')}: '
            '${masterTitle(meister.first)}.',
      if (karma.isNotEmpty)
        'Die Karma-Zahl ${karma.join(' und ')} zeigt dein Lernthema: '
            '${_getKarmaNumberMeaning(karma.first)}.',
      if (fehlend.isNotEmpty)
        'In deinem Namen fehlt die ${fehlend.join(', ')}. Das sind Themen, '
            'die du üben darfst, keine Schwächen.',
    ];
    final meisterSchritt = meister.isEmpty
        ? null
        : _abschnittText(masterSections(meister.first), 'Ein Schritt');
    final today = fehlend.isNotEmpty
        ? (uebungen[fehlend.first] ?? '')
            .replaceFirst(RegExp(r'^.*?Übung: '), '')
        : meisterSchritt ??
            'Schau, welche Zahl in deinem Namen am häufigsten vorkommt, und '
                'nutze diese Stärke heute einmal bewusst.';
    return [
      const SizedBox(height: 12),
      SpiritForYou(
        meaning: teile.isEmpty
            ? 'Du hast keine Meister- und keine Karma-Zahl, und in deinem '
                'Namen kommen alle Zahlen von 1 bis 9 vor. Deine Zahlen sind '
                'ausgeglichen.'
            : teile.join(' '),
        today: today,
        source: 'Numerologie',
      ),
      const SizedBox(height: 12),
      _loShuLink(),
    ];
  }

  Widget _loShuLink() => WBPanel(
        world: WBWorld.energie,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Deine Geburtsziffern im Quadrat',
                style: TextStyle(
                    color: Color(0xFFF3ECE0),
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            const Text(
                'Das Lo-Shu-Quadrat zeigt, welche Ziffern in deinem '
                'Geburtsdatum oft vorkommen und welche fehlen. Das ergänzt '
                'die Zahlen aus deinem Namen.',
                style: TextStyle(
                    color: Colors.white70, fontSize: 14, height: 1.45)),
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFBB85FF),
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.only(right: 12),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const LoShuScreen()),
              ),
              icon: const Icon(Icons.grid_view_rounded, size: 19),
              label: const Text('Lo-Shu-Quadrat öffnen'),
            ),
          ],
        ),
      );

  // ── Kosmos ─────────────────────────────────────────────────────────────

  Widget _kosmosFuerDich(int lp, String sephira, String karte, String planet) =>
      SpiritForYou(
        meaning: 'Deine Lebenszahl $lp hat in anderen Lehren ihre eigenen '
            'Bilder: im Lebensbaum $sephira, im Tarot „$karte“, in der '
            'Astrologie $planet. Wo sich die Bilder gleichen, liegt dein '
            'Hauptthema.',
        today: 'Schau dir heute die Karte „$karte“ an und frag dich, wo ihr '
            'Thema in deinem Alltag gerade vorkommt.',
        question: 'Welches der Bilder passt am besten zu dir, und warum?',
        source: 'Numerologie',
      );

  // ── Reise ──────────────────────────────────────────────────────────────

  Widget _reiseFuerDich(int personalYear) {
    final now = DateTime.now();
    final monat = _profile == null
        ? 0
        : NumerologyEngine.calculatePersonalMonth(_profile!.birthDate, now);
    final m = monthTexts(monat);
    final gutFuer = _abschnittText(yearSections(personalYear), 'Gut für') ?? '';
    return SpiritForYou(
      meaning: 'Dein Jahr ${now.year} steht unter der $personalYear: '
          '${yearTitle(personalYear)}. ${gutFuer.isEmpty ? '' : 'Gut dafür: $gutFuer '}'
          '${m.$1.isEmpty ? '' : 'Im ${_getMonthName(now.month)} geht es um „${m.$1}“.'}',
      today: m.$2.isNotEmpty
          ? m.$2
          : (_abschnittText(yearSections(personalYear), 'Ein Schritt') ?? ''),
      question: 'Was soll am Ende von ${now.year} anders sein als heute?',
      source: 'Numerologie',
    );
  }
}
