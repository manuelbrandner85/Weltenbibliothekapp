/// 🔢 NUMEROLOGIE-BERECHNUNGS-ENGINE
///
/// Western numerology of the early 20th century (L. Dow Balliett and
/// followers, named after Pythagoras) and the "Chaldean" values from the books
/// of Cheiro.
///
/// Berechnungsmethoden:
/// - Lebenszahl (Life Path): Geburtsdatum reduziert
/// - Seelenzahl (Soul Urge): Vokale des Namens
/// - Ausdruckszahl (Expression): Gesamter Name
/// - Persönlichkeitszahl (Personality): Konsonanten
/// - Schicksalszahl (Destiny): Alternative zur Ausdruckszahl
/// - Namenszahl (Name Number): Gesamtname-Schwingung
/// - Herzenswunschzahl: Tiefste Wünsche (Vokale)
/// - Persönliches Jahr/Monat/Tag: Zeitzyklen
/// - Lebenszyklen: 3 große Phasen
/// - Pinnacle-Zyklen: 4 Höhepunkte
/// - Herausforderungszahlen: 4 Lernthemen
/// - Meisterzahlen: 11, 22, 33
/// - Karma-Zahlen: 13, 14, 16, 19
library;

import 'letter_normalizer.dart';

/// Wie nah sich zwei Zahlen stehen, siehe [NumerologyEngine.compatibilityKind].
enum ZahlenNaehe { gleich, verwandt, verschieden }

class NumerologyEngine {
  /// Uppercase + fold German umlauts/accents to their base letters so that
  /// letters like Ü/Ö/Ä/ß are counted instead of silently dropped.
  static String _normName(String input) => normalizeLetters(input);

  /// Pythagorean Letter Values (A=1, B=2, ..., I=9, J=1, K=2, ...)
  static const Map<String, int> _pythagoreanValues = {
    'A': 1,
    'J': 1,
    'S': 1,
    'B': 2,
    'K': 2,
    'T': 2,
    'C': 3,
    'L': 3,
    'U': 3,
    'D': 4,
    'M': 4,
    'V': 4,
    'E': 5,
    'N': 5,
    'W': 5,
    'F': 6,
    'O': 6,
    'X': 6,
    'G': 7,
    'P': 7,
    'Y': 7,
    'H': 8,
    'Q': 8,
    'Z': 8,
    'I': 9,
    'R': 9,
  };

  /// "Chaldean" letter values as printed by Cheiro. No letter counts 9.
  static const Map<String, int> _chaldeanValues = {
    'A': 1,
    'I': 1,
    'J': 1,
    'Q': 1,
    'Y': 1,
    'B': 2,
    'K': 2,
    'R': 2,
    'C': 3,
    'G': 3,
    'L': 3,
    'S': 3,
    'D': 4,
    'M': 4,
    'T': 4,
    'E': 5,
    'H': 5,
    'N': 5,
    'X': 5,
    'U': 6,
    'V': 6,
    'W': 6,
    'O': 7,
    'Z': 7,
    'F': 8,
    'P': 8,
  };

  static const List<String> _vowels = ['A', 'E', 'I', 'O', 'U'];
  static const List<int> _masterNumbers = [11, 22, 33];
  static const List<int> _karmaNumbers = [13, 14, 16, 19];

  /// Berechne Lebenszahl (Life Path Number)
  /// Methode: Geburtsdatum (Tag + Monat + Jahr) auf eine Ziffer reduzieren
  /// Beispiel: 15.03.1985 → (1+5) + (0+3) + (1+9+8+5) = 6 + 3 + 23 = 32 → 3+2 = 5
  static int calculateLifePath(DateTime birthDate) {
    final day = _reduceToSingleDigit(birthDate.day, keepMaster: true);
    final month = _reduceToSingleDigit(birthDate.month, keepMaster: true);
    final year = _reduceToSingleDigit(birthDate.year, keepMaster: true);

    final sum = day + month + year;
    return _reduceToSingleDigit(sum, keepMaster: true);
  }

  /// Berechne Seelenzahl (Soul Urge / Heart's Desire)
  /// Methode: Nur Vokale des vollständigen Namens
  static int calculateSoulNumber(String firstName, String lastName) {
    final fullName = _normName('$firstName $lastName');
    int sum = 0;

    for (int i = 0; i < fullName.length; i++) {
      final char = fullName[i];
      if (_vowels.contains(char) && _pythagoreanValues.containsKey(char)) {
        sum += _pythagoreanValues[char]!;
      }
    }

    return _reduceToSingleDigit(sum, keepMaster: true);
  }

  /// Berechne Ausdruckszahl (Expression / Destiny)
  /// Methode: Alle Buchstaben des vollständigen Namens
  static int calculateExpressionNumber(String firstName, String lastName) {
    final fullName = _normName('$firstName $lastName');
    int sum = 0;

    for (int i = 0; i < fullName.length; i++) {
      final char = fullName[i];
      if (_pythagoreanValues.containsKey(char)) {
        sum += _pythagoreanValues[char]!;
      }
    }

    return _reduceToSingleDigit(sum, keepMaster: true);
  }

  /// Berechne Persönlichkeitszahl (Personality Number)
  /// Methode: Nur Konsonanten des Namens
  static int calculatePersonalityNumber(String firstName, String lastName) {
    final fullName = _normName('$firstName $lastName');
    int sum = 0;

    for (int i = 0; i < fullName.length; i++) {
      final char = fullName[i];
      if (!_vowels.contains(char) && _pythagoreanValues.containsKey(char)) {
        sum += _pythagoreanValues[char]!;
      }
    }

    return _reduceToSingleDigit(sum, keepMaster: true);
  }

  /// Berechne Namenszahl (Name Vibration)
  /// Identisch mit Ausdruckszahl, separate Methode für Klarheit
  static int calculateNameNumber(String firstName, String lastName) {
    return calculateExpressionNumber(firstName, lastName);
  }

  /// Berechne Persönliches Jahr (Personal Year)
  /// Methode: Geburtstag + Geburtsmonat + aktuelles Jahr
  static int calculatePersonalYear(DateTime birthDate, DateTime currentDate) {
    final birthDay = _reduceToSingleDigit(birthDate.day, keepMaster: false);
    final birthMonth = _reduceToSingleDigit(birthDate.month, keepMaster: false);
    final currentYear = _reduceToSingleDigit(
      currentDate.year,
      keepMaster: false,
    );

    final sum = birthDay + birthMonth + currentYear;
    return _reduceToSingleDigit(sum, keepMaster: false);
  }

  /// Berechne Persönlichen Monat (Personal Month)
  /// Methode: Persönliches Jahr + aktueller Monat
  static int calculatePersonalMonth(DateTime birthDate, DateTime currentDate) {
    final personalYear = calculatePersonalYear(birthDate, currentDate);
    final currentMonth = _reduceToSingleDigit(
      currentDate.month,
      keepMaster: false,
    );

    final sum = personalYear + currentMonth;
    return _reduceToSingleDigit(sum, keepMaster: false);
  }

  /// Berechne Persönlichen Tag (Personal Day)
  /// Methode: Persönlicher Monat + aktueller Tag
  static int calculatePersonalDay(DateTime birthDate, DateTime currentDate) {
    final personalMonth = calculatePersonalMonth(birthDate, currentDate);
    final currentDay = _reduceToSingleDigit(currentDate.day, keepMaster: false);

    final sum = personalMonth + currentDay;
    return _reduceToSingleDigit(sum, keepMaster: false);
  }

  /// Berechne Lebenszyklen (3 große Phasen)
  /// Zyklus 1: Geburt bis ~28 Jahre
  /// Zyklus 2: ~28 bis ~56 Jahre
  /// Zyklus 3: ~56 Jahre bis Lebensende
  static List<Map<String, dynamic>> calculateLifeCycles(DateTime birthDate) {
    final month = _reduceToSingleDigit(birthDate.month, keepMaster: false);
    final day = _reduceToSingleDigit(birthDate.day, keepMaster: false);
    final year = _reduceToSingleDigit(birthDate.year, keepMaster: false);

    return [
      {
        'cycle': 1,
        'number': month,
        'startAge': 0,
        'endAge': 28,
      },
      {
        'cycle': 2,
        'number': day,
        'startAge': 28,
        'endAge': 56,
      },
      {
        'cycle': 3,
        'number': year,
        'startAge': 56,
        'endAge': 100,
      },
    ];
  }

  /// Berechne Pinnacle-Zyklen (4 Höhepunkte)
  static List<Map<String, dynamic>> calculatePinnacleCycles(
    DateTime birthDate,
  ) {
    // Die Dauer rechnet mit der einstelligen Lebenszahl (11 zählt als 2).
    final lifePathNumber = reduceMaster(calculateLifePath(birthDate));
    final month = _reduceToSingleDigit(birthDate.month, keepMaster: false);
    final day = _reduceToSingleDigit(birthDate.day, keepMaster: false);
    final year = _reduceToSingleDigit(birthDate.year, keepMaster: false);

    final firstDuration = 36 - lifePathNumber;

    final pinnacle1 = _reduceToSingleDigit(month + day, keepMaster: false);
    final pinnacle2 = _reduceToSingleDigit(day + year, keepMaster: false);
    final pinnacle3 = _reduceToSingleDigit(
      pinnacle1 + pinnacle2,
      keepMaster: false,
    );
    final pinnacle4 = _reduceToSingleDigit(month + year, keepMaster: false);

    return [
      {
        'pinnacle': 1,
        'number': pinnacle1,
        'startAge': 0,
        'duration': firstDuration,
      },
      {
        'pinnacle': 2,
        'number': pinnacle2,
        'startAge': firstDuration,
        'duration': 9,
      },
      {
        'pinnacle': 3,
        'number': pinnacle3,
        'startAge': firstDuration + 9,
        'duration': 9,
      },
      {
        'pinnacle': 4,
        'number': pinnacle4,
        'startAge': firstDuration + 18,
        'duration': 100,
      },
    ];
  }

  /// Berechne Herausforderungszahlen (4 Challenges)
  static List<Map<String, dynamic>> calculateChallenges(DateTime birthDate) {
    final month = birthDate.month;
    final day = birthDate.day;
    final year = birthDate.year;

    final monthReduced = _reduceToSingleDigit(month, keepMaster: false);
    final dayReduced = _reduceToSingleDigit(day, keepMaster: false);
    final yearReduced = _reduceToSingleDigit(year, keepMaster: false);

    final challenge1 = (monthReduced - dayReduced).abs();
    final challenge2 = (dayReduced - yearReduced).abs();
    final challenge3 = (challenge1 - challenge2).abs();
    final challenge4 = (monthReduced - yearReduced).abs();

    return [
      {
        'challenge': 1,
        'number': challenge1,
      },
      {
        'challenge': 2,
        'number': challenge2,
      },
      {
        'challenge': 3,
        'number': challenge3,
      },
      {
        'challenge': 4,
        'number': challenge4,
      },
    ];
  }

  /// Prüfe auf Meisterzahlen im Namen oder Geburtsdatum
  static List<int> findMasterNumbers(
    String firstName,
    String lastName,
    DateTime birthDate,
  ) {
    final found = <int>{};

    // Life path from birth date (uses proper digit-reduction preserving masters)
    final lp = calculateLifePath(birthDate);
    if (_masterNumbers.contains(lp)) found.add(lp);

    // Expression number (all letters, already reduces correctly)
    final expr = calculateExpressionNumber(firstName, lastName);
    if (_masterNumbers.contains(expr)) found.add(expr);

    // Soul urge (vowels only, already reduces correctly)
    final soul = calculateSoulNumber(firstName, lastName);
    if (_masterNumbers.contains(soul)) found.add(soul);

    return found.toList()..sort();
  }

  /// Prüfe auf Karma-Zahlen
  static List<int> findKarmaNumbers(
    String firstName,
    String lastName,
    DateTime birthDate,
  ) {
    // Karmic debt (Decoz method): a core number carries karmic debt when
    // its UNREDUCED total passes through 13, 14, 16 or 19 while reducing.
    // Core numbers: expression (all letters), soul urge (vowels),
    // personality (consonants), birthday (day) and life path (sum of the
    // separately reduced day, month and year). Order-independent.
    final karmaNumbers = <int>[];
    void collect(int total) {
      var n = total;
      while (n > 9) {
        if (_karmaNumbers.contains(n) && !karmaNumbers.contains(n)) {
          karmaNumbers.add(n);
        }
        n = n.toString().split('').fold<int>(0, (a, d) => a + int.parse(d));
      }
    }

    final fullName = _normName('$firstName $lastName');
    var expression = 0;
    var soul = 0;
    var personality = 0;
    for (int i = 0; i < fullName.length; i++) {
      final v = _pythagoreanValues[fullName[i]];
      if (v == null) continue;
      expression += v;
      if (_vowels.contains(fullName[i])) {
        soul += v;
      } else {
        personality += v;
      }
    }
    collect(expression);
    collect(soul);
    collect(personality);
    collect(birthDate.day);
    collect(
      _reduceToSingleDigit(birthDate.day, keepMaster: true) +
          _reduceToSingleDigit(birthDate.month, keepMaster: true) +
          _reduceToSingleDigit(birthDate.year, keepMaster: true),
    );
    karmaNumbers.sort();

    return karmaNumbers;
  }

  /// Berechne Kernfrequenz (Durchschnitt der wichtigsten Zahlen)
  static double calculateCoreFrequency(
    int lifePath,
    int soul,
    int expression,
    int personality,
  ) {
    return (lifePath + soul + expression + personality) / 4.0;
  }

  // ════════════════════════════════════════════════════════════════════
  // 🏛️ CHALDÄISCHES SYSTEM (Verbesserung 1)
  // ════════════════════════════════════════════════════════════════════

  /// Chaldean Name Number (gesamter Name).
  static int calculateChaldeanName(String firstName, String lastName) {
    final fullName = _normName('$firstName $lastName');
    int sum = 0;
    for (int i = 0; i < fullName.length; i++) {
      final v = _chaldeanValues[fullName[i]];
      if (v != null) sum += v;
    }
    return _reduceToSingleDigit(sum, keepMaster: true);
  }

  /// Chaldean Soul Number (nur Vokale).
  static int calculateChaldeanSoul(String firstName, String lastName) {
    final fullName = _normName('$firstName $lastName');
    int sum = 0;
    for (int i = 0; i < fullName.length; i++) {
      final c = fullName[i];
      if (_vowels.contains(c)) {
        final v = _chaldeanValues[c];
        if (v != null) sum += v;
      }
    }
    return _reduceToSingleDigit(sum, keepMaster: true);
  }

  /// Chaldean Personality Number (nur Konsonanten).
  static int calculateChaldeanPersonality(String firstName, String lastName) {
    final fullName = _normName('$firstName $lastName');
    int sum = 0;
    for (int i = 0; i < fullName.length; i++) {
      final c = fullName[i];
      if (!_vowels.contains(c)) {
        final v = _chaldeanValues[c];
        if (v != null) sum += v;
      }
    }
    return _reduceToSingleDigit(sum, keepMaster: true);
  }

  static const String pythagoreanSystemInfo =
      'Diese Rechenart ist nach Pythagoras benannt. Von ihm selbst ist sie '
      'nicht überliefert. So, wie wir sie hier benutzen, ist sie gut hundert '
      'Jahre alt und wurde in den USA durch die Bücher von L. Dow Balliett '
      'bekannt.';

  static const String chaldeanSystemInfo =
      'Diese Rechenart ist nach den Chaldäern benannt, einem Volk im alten '
      'Babylonien. Ein Fund von dort, der sie belegt, ist nicht bekannt. '
      'Verbreitet wurde sie vor rund hundert Jahren durch die Bücher von '
      'Cheiro. Kein Buchstabe zählt hier 9. Deine Lebenszahl bleibt gleich, '
      'weil sie aus dem Geburtsdatum kommt.';

  // ════════════════════════════════════════════════════════════════════
  // 👰 GEBURTSNAME VS. AKTUELLER NAME (Verbesserung 2)
  // ════════════════════════════════════════════════════════════════════

  /// Vergleicht Schwingung des Geburtsnamens mit aktuellem Namen.
  /// Liefert beide Sets + Shift + Deutung.
  static Map<String, dynamic> compareNameVibrations(
    String birthFirst,
    String? birthMiddle,
    String birthLast,
    String currentFirst,
    String currentLast,
  ) {
    // Geburtsname kombiniert Vor- + Zweit- + Nachname.
    final birthFullFirst = (birthMiddle?.trim().isNotEmpty ?? false)
        ? '$birthFirst $birthMiddle'
        : birthFirst;

    final birthExpression = calculateExpressionNumber(
      birthFullFirst,
      birthLast,
    );
    final birthSoul = calculateSoulNumber(birthFullFirst, birthLast);
    final birthPersonality = calculatePersonalityNumber(
      birthFullFirst,
      birthLast,
    );

    final currentExpression = calculateExpressionNumber(
      currentFirst,
      currentLast,
    );
    final currentSoul = calculateSoulNumber(currentFirst, currentLast);
    final currentPersonality = calculatePersonalityNumber(
      currentFirst,
      currentLast,
    );

    final shift = (birthExpression - currentExpression).abs();

    return {
      'birthExpression': birthExpression,
      'currentExpression': currentExpression,
      'birthSoul': birthSoul,
      'currentSoul': currentSoul,
      'birthPersonality': birthPersonality,
      'currentPersonality': currentPersonality,
      'vibrationShift': shift,
      'shiftInterpretation': _interpretShift(
        birthExpression,
        currentExpression,
        birthSoul,
        currentSoul,
      ),
    };
  }

  static String _interpretShift(
    int birthExp,
    int currentExp,
    int birthSoul,
    int currentSoul,
  ) {
    if (birthExp == currentExp && birthSoul == currentSoul) {
      return 'Beide Namen ergeben dieselben Zahlen. An deinen Talenten und '
          'Wünschen ändert der neue Name hier nichts.';
    }
    if (birthExp == currentExp) {
      return 'Dein Talent ist gleich geblieben, deine Seelenzahl hat sich '
          'geändert. Frag dich: Was wünsche ich mir heute, das mir früher '
          'nicht wichtig war?';
    }
    if (birthSoul == currentSoul) {
      return 'Dein innerer Wunsch ist gleich geblieben, deine Ausdruckszahl hat '
          'sich geändert. Frag dich: Was kann ich heute, das ich mir früher '
          'nicht zugetraut habe?';
    }
    return 'Mit dem neuen Namen haben sich beide Zahlen geändert. Lies sie als '
        'zwei Seiten von dir: Der Geburtsname steht für das, was du mitbringst, '
        'der heutige für das, was dazugekommen ist.';
  }

  // ════════════════════════════════════════════════════════════════════
  // 🌉 BRÜCKENZAHLEN (Verbesserung 3)
  // ════════════════════════════════════════════════════════════════════

  /// Bridge Numbers: Differenzen zwischen Kernzahlen mit Ratschlaegen.
  /// Eine Bruecke = die Energie, die zwei Aspekte verbindet.
  static List<Map<String, dynamic>> calculateBridgeNumbers(
    int lifePath,
    int expression,
    int soul,
    int personality,
  ) {
    return [
      _buildBridge('Lebenszahl', lifePath, 'Ausdruckszahl', expression),
      _buildBridge('Seelenzahl', soul, 'Persönlichkeitszahl', personality),
      _buildBridge('Lebenszahl', lifePath, 'Seelenzahl', soul),
      _buildBridge(
        'Ausdruckszahl',
        expression,
        'Persönlichkeitszahl',
        personality,
      ),
    ];
  }

  static Map<String, dynamic> _buildBridge(
    String labelA,
    int a,
    String labelB,
    int b,
  ) {
    final bridge = (reduceMaster(a) - reduceMaster(b)).abs();
    return {
      'labelA': labelA,
      'numberA': a,
      'labelB': labelB,
      'numberB': b,
      'bridge': bridge,
      'interpretation': _getBridgeInterpretation(bridge),
    };
  }

  static String _getBridgeInterpretation(int bridge) => const [
        'Beide Seiten ziehen in dieselbe Richtung. Hier musst du nichts tun.',
        'Es hilft, öfter selbst zu entscheiden.',
        'Es hilft, mit jemandem darüber zu reden.',
        'Es hilft, zu zeigen oder aufzuschreiben, was in dir vorgeht.',
        'Es hilft eine feste Gewohnheit, zum Beispiel jeden Tag zur selben Zeit.',
        'Es hilft, etwas Neues auszuprobieren, statt es zu erzwingen.',
        'Es hilft, dich um jemanden zu kümmern, auch um dich selbst.',
        'Es hilft Ruhe. Schlaf darüber, bevor du handelst.',
        'Es hilft ein klares Ziel mit einem Termin.',
      ][bridge];

  // ════════════════════════════════════════════════════════════════════
  // 🗺️ INCLUSION CHART (Verbesserung 4)
  // ════════════════════════════════════════════════════════════════════

  /// Zaehlt wie oft jede Zahl 1-9 im Namen vorkommt (Pythagoraeisch).
  /// Fehlende Zahlen = Karmische Lektionen.
  /// Zahlen mit 3+ Vorkommen = Staerken/Dominanz.
  static Map<String, dynamic> calculateInclusionChart(
    String firstName,
    String lastName,
  ) {
    final fullName = _normName('$firstName $lastName');
    final counts = <int, int>{for (var n = 1; n <= 9; n++) n: 0};

    for (int i = 0; i < fullName.length; i++) {
      final v = _pythagoreanValues[fullName[i]];
      if (v != null) counts[v] = (counts[v] ?? 0) + 1;
    }

    final missing = <int>[];
    final dominant = <int>[];
    counts.forEach((n, c) {
      if (c == 0) missing.add(n);
      if (c >= 3) dominant.add(n);
    });

    const missingInterpretations = <int, String>{
      1: 'Thema Eigenständigkeit. Übung: Triff heute eine Entscheidung, ohne '
          'jemanden zu fragen.',
      2: 'Thema Geduld. Übung: Lass heute jemanden ganz ausreden.',
      3: 'Thema Ausdruck. Übung: Erzähl heute von etwas, das dich freut.',
      4: 'Thema Ordnung. Übung: Räum heute eine Schublade auf.',
      5: 'Thema Veränderung. Übung: Geh heute einen anderen Weg als sonst.',
      6: 'Thema Fürsorge. Übung: Frag heute jemanden, wie es ihm wirklich geht.',
      7: 'Thema Stille. Übung: Setz dich zehn Minuten ohne Handy hin.',
      8: 'Thema Geld und Ziele. Übung: Schreib ein Ziel mit einem Datum auf.',
      9: 'Thema Großzügigkeit. Übung: Gib heute etwas weg, das du nicht mehr '
          'brauchst.',
    };

    return {
      'numberCounts': counts,
      'missingNumbers': missing,
      'dominantNumbers': dominant,
      'missingInterpretations': {
        for (final n in missing) n: missingInterpretations[n]!,
      },
    };
  }

  // ════════════════════════════════════════════════════════════════════
  // 💞 ZAHLENPAARE: Deutung ohne Prozentzahl
  // ════════════════════════════════════════════════════════════════════

  /// Schlüssel der Tabelle. Meisterzahlen zählen mit ihrer Grundzahl.
  static String _pairKey(int a, int b) {
    final x = reduceMaster(a);
    final y = reduceMaster(b);
    return x <= y ? '$x-$y' : '$y-$x';
  }

  /// Textuelle Beschreibung pro Paar.
  static String getCompatibilityDescription(int a, int b) {
    return _compatibilityDescriptions[_pairKey(a, b)] ??
        'Schaut, was der eine gut kann und der andere braucht.';
  }

  static const Map<String, String> _compatibilityDescriptions = {
    '1-1':
        'Ihr wollt beide vorangehen. Klärt, wer bei was das letzte Wort hat.',
    '1-2':
        'Einer geht los, der andere achtet auf die Stimmung. Fragt euch gegenseitig, bevor ihr entscheidet.',
    '1-3':
        'Mut trifft Ideen. Das macht Spaß, solange ihr euch auch gegenseitig zuhört.',
    '1-4':
        'Tempo trifft Sorgfalt. Vereinbart, wann es schnell gehen darf und wann nicht.',
    '1-5': 'Ihr mögt beide Bewegung. Plant auch ruhige Zeiten zusammen.',
    '1-6':
        'Einer will los, der andere will alle dabeihaben. Feste Zeiten zu zweit helfen.',
    '1-7':
        'Einer handelt, der andere denkt erst nach. Zusammen trefft ihr gute Entscheidungen, wenn ihr euch Zeit gebt.',
    '1-8': 'Ihr habt beide einen starken Willen. Teilt die Aufgaben klar auf.',
    '1-9':
        'Einer denkt an das Ziel, der andere an die Menschen. Das ergänzt sich.',
    '2-2':
        'Ihr geht behutsam miteinander um. Sagt trotzdem offen, was ihr wollt.',
    '2-3':
        'Leichtigkeit trifft Feingefühl. Nehmt euch auch Zeit für ernste Gespräche.',
    '2-4': 'Ihr gebt euch Halt. Baut ab und zu etwas Unerwartetes ein.',
    '2-5':
        'Nähe trifft Freiheitsdrang. Sagt euch, wann ihr zusammen und wann ihr allein sein wollt.',
    '2-6':
        'Ihr kümmert euch beide gern. Achtet darauf, dass keiner zu kurz kommt.',
    '2-7': 'Einer sucht Nähe, der andere Ruhe. Kündigt eure Auszeiten an.',
    '2-8':
        'Einer treibt an, der andere gleicht aus. Bedankt euch öfter beieinander.',
    '2-9':
        'Ihr habt beide ein offenes Ohr. Haltet euch Zeit frei, die nur euch gehört.',
    '3-3': 'Mit euch wird es lustig und laut. Einer muss ab und zu aufräumen.',
    '3-4':
        'Einfälle treffen Pläne. Sammelt Ideen und legt dann eine davon fest.',
    '3-5':
        'Ihr steckt euch gegenseitig an. Bringt auch etwas zusammen zu Ende.',
    '3-6': 'Freude trifft Wärme. Ladet Menschen ein, das könnt ihr gut.',
    '3-7': 'Einer redet gern, der andere braucht Stille. Beides darf sein.',
    '3-8': 'Spaß trifft Ehrgeiz. Plant beides fest ein.',
    '3-9':
        'Ihr begeistert euch beide schnell. Sucht euch ein gemeinsames Vorhaben.',
    '4-4':
        'Ihr könnt euch aufeinander verlassen. Probiert einmal im Monat etwas Neues.',
    '4-5':
        'Feste Abläufe treffen Abwechslung. Legt fest, was bleibt und was offen ist.',
    '4-6': 'Ihr übernehmt beide Verantwortung. Gönnt euch auch freie Tage.',
    '4-7': 'Ihr mögt es beide ruhig und gründlich. Redet auch über Gefühle.',
    '4-8': 'Ihr bekommt viel geschafft. Macht rechtzeitig Feierabend.',
    '4-9':
        'Einer sieht die Einzelheiten, der andere das Ganze. Fragt nach, statt euch zu ärgern.',
    '5-5':
        'Mit euch ist immer etwas los. Ein festes Ritual hält euch zusammen.',
    '5-6':
        'Einer will hinaus, der andere will ein Zuhause. Kleine Ausflüge verbinden beides.',
    '5-7': 'Ihr lasst euch Raum. Verabredet euch trotzdem fest.',
    '5-8':
        'Freiheit trifft klare Ziele. Einigt euch auf das Ziel und lasst den Weg offen.',
    '5-9':
        'Ihr seid beide neugierig auf die Welt. Plant etwas, das ihr noch nie gemacht habt.',
    '6-6': 'Ihr sorgt gern füreinander. Lasst euch auch einmal umsorgen.',
    '6-7': 'Einer sucht Gemeinschaft, der andere Ruhe. Wechselt euch ab.',
    '6-8': 'Zuhause und Arbeit wollen beide Zeit. Legt gemeinsame Abende fest.',
    '6-9': 'Helfen liegt euch beiden. Vergesst dabei euch zwei nicht.',
    '7-7':
        'Ihr versteht euch auch ohne Worte. Sagt trotzdem ab und zu, was euch wichtig ist.',
    '7-8':
        'Einer schaut nach innen, der andere nach vorn. Erzählt euch abends vom Tag.',
    '7-9': 'Ihr sprecht gern über große Fragen. Lacht auch zusammen.',
    '8-8':
        'Ihr wollt beide viel erreichen. Arbeitet am selben Ziel, nicht gegeneinander.',
    '8-9':
        'Einer denkt an das Ergebnis, der andere an die Menschen. Zusammen wird es gut.',
    '9-9':
        'Ihr wollt beide die Welt besser machen. Fangt bei euch zu Hause an.',
  };

  /// Wie nah sich zwei Zahlen nach der verbreiteten Dreier-Einteilung der
  /// Numerologie stehen. Das ist eine Deutungsregel, keine Messung: Es gibt
  /// dafür keine Prozentzahl. Meisterzahlen zählen mit ihrer Grundzahl.
  static ZahlenNaehe compatibilityKind(int a, int b) {
    final x = reduceMaster(a);
    final y = reduceMaster(b);
    if (x == y) return ZahlenNaehe.gleich;
    final gx = _gruppe(x);
    if (gx != null && gx == _gruppe(y)) return ZahlenNaehe.verwandt;
    return ZahlenNaehe.verschieden;
  }

  /// 1, 5, 7: Denken und Freiheit. 2, 4, 8: Aufbauen und Sicherheit.
  /// 3, 6, 9: Gefühl und Ausdruck.
  static int? _gruppe(int n) => switch (n) {
        1 || 5 || 7 => 0,
        2 || 4 || 8 => 1,
        3 || 6 || 9 => 2,
        _ => null,
      };

  static const _gruppenNamen = [
    'Denken und Freiheit',
    'Aufbauen und Sicherheit',
    'Gefühl und Ausdruck',
  ];

  /// Kurzer Titel und ehrliche Begründung für ein Zahlenpaar.
  static (String, String) compatibilityReason(int a, int b) {
    final x = reduceMaster(a);
    final y = reduceMaster(b);
    final gx = _gruppe(x);
    final gy = _gruppe(y);
    return switch (compatibilityKind(a, b)) {
      ZahlenNaehe.gleich => (
          'Gleiche Zahl',
          'Beide haben die $x. Ihr kennt dieselben Stärken und dieselben '
              'blinden Flecken.',
        ),
      ZahlenNaehe.verwandt => (
          'Ähnliche Zahl',
          '$x und $y gehören in der Numerologie zur selben Gruppe: '
              '${_gruppenNamen[gx!]}. Ihr tickt ähnlich, nur auf '
              'verschiedene Art.',
        ),
      ZahlenNaehe.verschieden => (
          'Ergänzend, manchmal herausfordernd',
          gx == null || gy == null
              ? 'Eine der Zahlen fehlt noch.'
              : 'Die $x gehört zur Gruppe ${_gruppenNamen[gx]}, die $y zu '
                  '${_gruppenNamen[gy]}. Was dem einen leicht fällt, bringt '
                  'der andere mit. Das ergänzt sich, braucht aber Absprachen.',
        ),
    };
  }

  // ════════════════════════════════════════════════════════════════════
  // 🏠 ADRESS- / TELEFON- / KENNZEICHEN-NUMEROLOGIE (Verbesserung 9)
  // ════════════════════════════════════════════════════════════════════

  /// Extrahiert nur Ziffern aus Adresse und reduziert.
  static int calculateAddressNumber(String address) {
    int sum = 0;
    for (final ch in address.split('')) {
      final n = int.tryParse(ch);
      if (n != null) sum += n;
    }
    if (sum == 0) return 0;
    return _reduceToSingleDigit(sum, keepMaster: false);
  }

  /// Alle Ziffern der Telefonnummer summiert und reduziert.
  static int calculatePhoneNumber(String phone) {
    int sum = 0;
    for (final ch in phone.split('')) {
      final n = int.tryParse(ch);
      if (n != null) sum += n;
    }
    if (sum == 0) return 0;
    return _reduceToSingleDigit(sum, keepMaster: false);
  }

  /// Kennzeichen: Buchstaben (Pythagoraeisch) + Ziffern.
  static int calculateLicensePlate(String plate) {
    final upper = _normName(plate);
    int sum = 0;
    for (int i = 0; i < upper.length; i++) {
      final ch = upper[i];
      final asDigit = int.tryParse(ch);
      if (asDigit != null) {
        sum += asDigit;
      } else {
        final letter = _pythagoreanValues[ch];
        if (letter != null) sum += letter;
      }
    }
    if (sum == 0) return 0;
    return _reduceToSingleDigit(sum, keepMaster: false);
  }

  static const Map<int, String> _numberTraits = {
    1: 'Eigenständigkeit und neue Anfänge',
    2: 'Ausgleich und Rücksicht',
    3: 'Austausch, Humor und Ideen',
    4: 'Ordnung und Verlässlichkeit',
    5: 'Bewegung und Abwechslung',
    6: 'Familie und Fürsorge',
    7: 'Ruhe und Nachdenken',
    8: 'Tatkraft und Erfolg',
    9: 'Hilfsbereitschaft und Weitblick',
  };

  /// Symbolische Deutung einer Telefonnummer.
  static String getPhoneNumberMeaning(int number) {
    final trait = _numberTraits[number];
    if (trait == null) return 'Keine Ziffern erkannt. Bitte Nummer prüfen.';
    return 'Gespräche über diese Nummer stehen symbolisch für $trait.';
  }

  /// Symbolische Deutung eines Kennzeichens.
  static String getLicensePlateMeaning(int number) {
    final trait = _numberTraits[number];
    if (trait == null) {
      return 'Keine Buchstaben oder Ziffern erkannt. Bitte Kennzeichen prüfen.';
    }
    return 'Fahrten mit diesem Kennzeichen stehen symbolisch für $trait.';
  }

  /// Symbolische Deutung einer Hausnummer.
  static String getAddressNumberMeaning(int number) {
    final trait = _numberTraits[number];
    if (trait == null) return 'Keine Ziffern erkannt. Bitte Adresse prüfen.';
    return 'Dieses Zuhause steht symbolisch für $trait.';
  }

  // ════════════════════════════════════════════════════════════════════
  // 🔍 BERECHNUNGSWEG-ERKLAERUNG (Transparenz: "So wird gerechnet")
  // Liefert nachvollziehbare Schritt-Strings fuer die UI.
  // ════════════════════════════════════════════════════════════════════

  /// Reduziert [number] und liefert die einzelnen Quersummen-Schritte als
  /// lesbaren String, z.B. "2+3 = 5". Meisterzahlen stoppen frueh.
  static String _explainReduce(int number, {bool keepMaster = true}) {
    if (number <= 9) return '$number';
    if (keepMaster && _masterNumbers.contains(number)) {
      return '$number (Meisterzahl, bleibt stehen)';
    }
    final steps = <String>[];
    while (number > 9) {
      final digits = number.toString().split('').map(int.parse).toList();
      final sum = digits.reduce((a, b) => a + b);
      steps.add('${digits.join('+')} = $sum');
      number = sum;
      if (keepMaster && _masterNumbers.contains(number)) {
        return '${steps.join(', dann ')} (Meisterzahl)';
      }
    }
    return steps.join(', dann ');
  }

  /// Erklaert die Lebenszahl-Berechnung Schritt fuer Schritt.
  static String explainLifePath(DateTime birthDate) {
    final d = _reduceToSingleDigit(birthDate.day, keepMaster: true);
    final m = _reduceToSingleDigit(birthDate.month, keepMaster: true);
    final y = _reduceToSingleDigit(birthDate.year, keepMaster: true);
    final sum = d + m + y;
    final result = _reduceToSingleDigit(sum, keepMaster: true);
    final buf = StringBuffer();
    buf.writeln(
      'Geburtsdatum: '
      '${birthDate.day}.${birthDate.month}.${birthDate.year}',
    );
    buf.writeln('Tag ${birthDate.day}: ${_explainReduce(birthDate.day)}');
    buf.writeln(
      'Monat ${birthDate.month}: ${_explainReduce(birthDate.month)}',
    );
    buf.writeln('Jahr ${birthDate.year}: ${_explainReduce(birthDate.year)}');
    buf.writeln('Summe: $d + $m + $y = $sum');
    if (sum != result) buf.writeln('Quersumme: ${_explainReduce(sum)}');
    buf.write('Lebenszahl = $result');
    return buf.toString();
  }

  /// Erklaert eine namensbasierte Zahl (Ausdruck/Seele/Persoenlichkeit).
  /// [filter]: null = alle Buchstaben, true = nur Vokale, false = nur Konsonanten.
  static String explainNameNumber(
    String firstName,
    String lastName, {
    bool? vowelsOnly,
    required String label,
    bool chaldean = false,
  }) {
    final values = chaldean ? _chaldeanValues : _pythagoreanValues;
    final fullName = _normName('$firstName $lastName');
    final parts = <String>[];
    int sum = 0;
    for (int i = 0; i < fullName.length; i++) {
      final char = fullName[i];
      if (!values.containsKey(char)) continue;
      final isVowel = _vowels.contains(char);
      if (vowelsOnly == true && !isVowel) continue;
      if (vowelsOnly == false && isVowel) continue;
      final v = values[char]!;
      parts.add('$char=$v');
      sum += v;
    }
    final result = _reduceToSingleDigit(sum, keepMaster: true);
    final buf = StringBuffer();
    final scope = vowelsOnly == true
        ? 'Vokale'
        : vowelsOnly == false
            ? 'Konsonanten'
            : 'alle Buchstaben';
    buf.writeln('$label ($scope von "$firstName $lastName")');
    buf.writeln(parts.join(' + '));
    buf.writeln('Summe = $sum');
    if (sum != result) buf.writeln('Quersumme: ${_explainReduce(sum)}');
    buf.write('$label = $result');
    return buf.toString();
  }

  /// Grundzahl einer Meisterzahl: 11 wird 2, 22 wird 4, 33 wird 6.
  static int reduceMaster(int number) => _reduceToSingleDigit(number);

  /// Hilfsfunktion: Reduziere auf einzelne Ziffer
  static int _reduceToSingleDigit(int number, {bool keepMaster = false}) {
    // Meisterzahlen beibehalten wenn gewünscht
    if (keepMaster && _masterNumbers.contains(number)) {
      return number;
    }

    while (number > 9) {
      int sum = 0;
      while (number > 0) {
        sum += number % 10;
        number ~/= 10;
      }
      number = sum;

      // Check wieder auf Meisterzahl
      if (keepMaster && _masterNumbers.contains(number)) {
        return number;
      }
    }

    return number;
  }
}
