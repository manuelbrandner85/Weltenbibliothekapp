import 'package:flutter/material.dart';

/// 🌳 KABBALA-ENGINE
///
/// Basiert auf dem Baum des Lebens (Etz Chaim)
///
/// 10 SEPHIROTH (Emanationen):
/// 1. Kether (Krone) - Göttliche Einheit
/// 2. Chokmah (Weisheit) - Dynamische Kraft
/// 3. Binah (Verständnis) - Formende Kraft
/// 4. Chesed (Gnade) - Liebe & Großzügigkeit
/// 5. Geburah (Stärke) - Macht & Gerechtigkeit
/// 6. Tiphereth (Schönheit) - Harmonie & Herz
/// 7. Netzach (Sieg) - Ausdauer & Emotion
/// 8. Hod (Glorie) - Intellekt & Form
/// 9. Yesod (Fundament) - Unterbewusstsein
/// 10. Malkuth (Königreich) - Physische Welt
///
/// 22 PFADE: Verbinden die Sephiroth (entsprechen den 22 hebräischen Buchstaben)
class KabbalahEngine {
  /// 10 Sephiroth mit vollständigen Beschreibungen
  static final Map<int, Map<String, dynamic>> _sephiroth = {
    1: {
      'name': 'Kether',
      'germanName': 'Krone',
      'meaning': 'Einheit und Anfang',
      'attribute': 'Einheit, Transzendenz',
      'color': Color(0xFFFFFFFF),
      'planet': 'Primum Mobile',
      'virtue': 'Das Ganze sehen',
      'vice': 'Keine (höchste Ebene)',
      'bodyPart': 'Scheitel des Kopfes',
      'keywords': ['Einheit', 'Ursprung', 'Krone', 'Transzendenz'],
      'pillar': 'Mittlere Säule',
      'level': 'Göttliche Welt (Atziluth)',
    },
    2: {
      'name': 'Chokmah',
      'germanName': 'Weisheit',
      'meaning': 'Einfall und Antrieb',
      'attribute': 'Weisheit, Dynamik',
      'color': Color(0xFF808080),
      'planet': 'Zodiak',
      'virtue': 'Hingabe',
      'vice': 'Keine',
      'bodyPart': 'Linke Gehirnhälfte',
      'keywords': ['Weisheit', 'Dynamik', 'Anfang', 'Yang'],
      'pillar': 'Rechte Säule (Gnade)',
      'level': 'Göttliche Welt (Atziluth)',
    },
    3: {
      'name': 'Binah',
      'germanName': 'Verständnis',
      'meaning': 'Verstehen und Form geben',
      'attribute': 'Verständnis, Form',
      'color': Color(0xFF000000),
      'planet': 'Saturn',
      'virtue': 'Stille',
      'vice': 'Habsucht',
      'bodyPart': 'Rechte Gehirnhälfte',
      'keywords': ['Verständnis', 'Form', 'Yin', 'Mutter'],
      'pillar': 'Linke Säule (Strenge)',
      'level': 'Göttliche Welt (Atziluth)',
    },
    4: {
      'name': 'Chesed',
      'germanName': 'Gnade',
      'meaning': 'Güte und Großzügigkeit',
      'attribute': 'Gnade, Liebe',
      'color': Color(0xFF0000FF),
      'planet': 'Jupiter',
      'virtue': 'Geben können',
      'vice': 'Bigotterie, Völlerei',
      'bodyPart': 'Linker Arm',
      'keywords': ['Liebe', 'Gnade', 'Fülle', 'Expansion'],
      'pillar': 'Rechte Säule (Gnade)',
      'level': 'Schöpfungswelt (Briah)',
    },
    5: {
      'name': 'Geburah',
      'germanName': 'Stärke',
      'meaning': 'Kraft und klare Grenzen',
      'attribute': 'Stärke, Gerechtigkeit',
      'color': Color(0xFFFF0000),
      'planet': 'Mars',
      'virtue': 'Mut',
      'vice': 'Grausamkeit, Zerstörung',
      'bodyPart': 'Rechter Arm',
      'keywords': ['Stärke', 'Gerechtigkeit', 'Macht', 'Grenzen'],
      'pillar': 'Linke Säule (Strenge)',
      'level': 'Schöpfungswelt (Briah)',
    },
    6: {
      'name': 'Tiphereth',
      'germanName': 'Schönheit',
      'meaning': 'Mitte, Herz und Ausgleich',
      'attribute': 'Schönheit, Harmonie',
      'color': Color(0xFFFFD700),
      'planet': 'Sonne',
      'virtue': 'Vermitteln',
      'vice': 'Stolz',
      'bodyPart': 'Herz',
      'keywords': ['Schönheit', 'Harmonie', 'Herz', 'Balance'],
      'pillar': 'Mittlere Säule',
      'level': 'Schöpfungswelt (Briah)',
    },
    7: {
      'name': 'Netzach',
      'germanName': 'Sieg',
      'meaning': 'Gefühl und Ausdauer',
      'attribute': 'Sieg, Emotionen',
      'color': Color(0xFF00FF00),
      'planet': 'Venus',
      'virtue': 'Selbstlosigkeit',
      'vice': 'Wollust, Unkeuschheit',
      'bodyPart': 'Rechte Hüfte',
      'keywords': ['Sieg', 'Emotionen', 'Natur', 'Ausdauer'],
      'pillar': 'Rechte Säule (Gnade)',
      'level': 'Formungswelt (Yetzirah)',
    },
    8: {
      'name': 'Hod',
      'germanName': 'Glorie',
      'meaning': 'Verstand und Sprache',
      'attribute': 'Glorie, Intellekt',
      'color': Color(0xFFFF8C00),
      'planet': 'Merkur',
      'virtue': 'Wahrhaftigkeit',
      'vice': 'Falschheit, Unehrlichkeit',
      'bodyPart': 'Linke Hüfte',
      'keywords': ['Intellekt', 'Kommunikation', 'Form', 'Magie'],
      'pillar': 'Linke Säule (Strenge)',
      'level': 'Formungswelt (Yetzirah)',
    },
    9: {
      'name': 'Yesod',
      'germanName': 'Fundament',
      'meaning': 'Träume und Erinnerung',
      'attribute': 'Fundament, Astral',
      'color': Color(0xFF9370DB),
      'planet': 'Mond',
      'virtue': 'Unabhängigkeit',
      'vice': 'Müßiggang',
      'bodyPart': 'Genitalien',
      'keywords': ['Fundament', 'Träume', 'Astral', 'Unterbewusstsein'],
      'pillar': 'Mittlere Säule',
      'level': 'Formungswelt (Yetzirah)',
    },
    10: {
      'name': 'Malkuth',
      'germanName': 'Königreich',
      'meaning': 'Körper, Erde und Alltag',
      'attribute': 'Königreich, Materie',
      'color': Color(0xFF8B4513),
      'planet': 'Erde',
      'virtue': 'Unterscheiden können',
      'vice': 'Habsucht, Trägheit',
      'bodyPart': 'Füße',
      'keywords': ['Königreich', 'Materie', 'Erde', 'Manifestation'],
      'pillar': 'Mittlere Säule',
      'level': 'Materielle Welt (Assiah)',
    },
  };

  /// Berechne persönliche Sephira basierend auf Lebenszahl
  static Map<String, dynamic> calculatePersonalSephira(int lifePathNumber) {
    // Reduziere auf 1-10
    final int sephiraNumber = ((lifePathNumber - 1) % 10) + 1;
    return _sephiroth[sephiraNumber] ?? _sephiroth[1]!;
  }

  /// Berechne Entwicklungs-Sephira (wohin du wächst)
  static Map<String, dynamic> calculateDevelopmentSephira(
      int expressionNumber) {
    final int sephiraNumber = ((expressionNumber - 1) % 10) + 1;
    return _sephiroth[sephiraNumber] ?? _sephiroth[1]!;
  }

  /// Berechne blockierte Sephira (Herausforderung)
  static Map<String, dynamic> calculateBlockedSephira(int challengeNumber) {
    final int sephiraNumber = ((challengeNumber - 1) % 10) + 1;
    return _sephiroth[sephiraNumber] ?? _sephiroth[1]!;
  }

  /// Berechne Sephiroth-Aktivierungs-Scores für alle 10 Sephiroth
  static Map<int, int> calculateSephirothScores(
    String firstName,
    String lastName,
    DateTime birthDate,
    int lifePathNumber,
  ) {
    final scores = <int, int>{};

    // Basis-Score: 40
    for (int i = 1; i <= 10; i++) {
      scores[i] = 40;
    }

    // Persönliche Sephira erhält Bonus
    final int personalSephira = ((lifePathNumber - 1) % 10) + 1;
    scores[personalSephira] = (scores[personalSephira] ?? 40) + 30;

    // Namen-Einfluss
    final int nameSum = _calculateNameSum(firstName + lastName);
    for (int i = 1; i <= 10; i++) {
      final int influence = (nameSum + i * 7) % 25 - 12;
      scores[i] = (scores[i] ?? 40) + influence;
    }

    // Geburtsdatum-Einfluss
    final int birthInfluence = ((birthDate.day + birthDate.month) % 10) + 1;
    scores[birthInfluence] = (scores[birthInfluence] ?? 40) + 20;

    // Normalisiere auf 0-100
    scores.forEach((key, value) {
      scores[key] = value.clamp(0, 100);
    });

    return scores;
  }

  static int _calculateNameSum(String name) {
    int sum = 0;
    for (int i = 0; i < name.length; i++) {
      sum += name.codeUnitAt(i);
    }
    return sum;
  }

  /// Berechne Säulen-Balance (3 Säulen)
  static Map<String, int> calculatePillarBalance(
      Map<int, int> sephirothScores) {
    // Rechte Säule (Gnade): Chokmah (2), Chesed (4), Netzach (7)
    final int rightPillar = ((sephirothScores[2] ?? 0) +
            (sephirothScores[4] ?? 0) +
            (sephirothScores[7] ?? 0)) ~/
        3;

    // Linke Säule (Strenge): Binah (3), Geburah (5), Hod (8)
    final int leftPillar = ((sephirothScores[3] ?? 0) +
            (sephirothScores[5] ?? 0) +
            (sephirothScores[8] ?? 0)) ~/
        3;

    // Mittlere Säule (Balance): Kether (1), Tiphereth (6), Yesod (9), Malkuth (10)
    final int middlePillar = ((sephirothScores[1] ?? 0) +
            (sephirothScores[6] ?? 0) +
            (sephirothScores[9] ?? 0) +
            (sephirothScores[10] ?? 0)) ~/
        4;

    return {
      'Gnade (Rechts)': rightPillar,
      'Strenge (Links)': leftPillar,
      'Balance (Mitte)': middlePillar,
    };
  }

  /// Berechne Welten-Verteilung (4 Welten der Kabbala)
  static Map<String, int> calculateWorldsDistribution(
      Map<int, int> sephirothScores) {
    // Atziluth (Göttliche Welt): Kether (1), Chokmah (2), Binah (3)
    final int atziluth = ((sephirothScores[1] ?? 0) +
            (sephirothScores[2] ?? 0) +
            (sephirothScores[3] ?? 0)) ~/
        3;

    // Briah (Schöpfungswelt): Chesed (4), Geburah (5), Tiphereth (6)
    final int briah = ((sephirothScores[4] ?? 0) +
            (sephirothScores[5] ?? 0) +
            (sephirothScores[6] ?? 0)) ~/
        3;

    // Yetzirah (Formungswelt): Netzach (7), Hod (8), Yesod (9)
    final int yetzirah = ((sephirothScores[7] ?? 0) +
            (sephirothScores[8] ?? 0) +
            (sephirothScores[9] ?? 0)) ~/
        3;

    // Assiah (Materielle Welt): Malkuth (10)
    final int assiah = sephirothScores[10] ?? 0;

    return {
      'Atziluth (Göttlich)': atziluth,
      'Briah (Schöpfung)': briah,
      'Yetzirah (Formung)': yetzirah,
      'Assiah (Materiell)': assiah,
    };
  }

  /// Generiere Entwicklungs-Empfehlungen
  static List<String> generatePathworkRecommendations(
    Map<String, dynamic> personal,
    Map<String, dynamic> blocked,
    Map<int, int> sephirothScores,
  ) {
    final recommendations = <String>[];

    recommendations.add(
        '🌳 Deine persönliche Sephira: ${personal['name']} - ${personal['meaning']}');
    recommendations.add('🎯 Entwickle: ${personal['virtue']}');
    recommendations.add(
        '⚠️ Blockierte Sephira: ${blocked['name']} - Überwinde ${blocked['vice']}');

    // Finde schwächste Sephira
    int weakestSephira = 1;
    int lowestScore = 100;
    sephirothScores.forEach((sephira, score) {
      if (score < lowestScore) {
        lowestScore = score;
        weakestSephira = sephira;
      }
    });

    final weakest = _sephiroth[weakestSephira];
    if (weakest != null) {
      recommendations.add(
          '💪 Stärke ${weakest['name']}: Arbeite an ${weakest['attribute']}');
    }

    recommendations.add(
        '🧘 Meditation: Fokussiere auf ${personal['bodyPart']} für ${personal['name']}');

    return recommendations;
  }

  /// Alle Sephiroth abrufen
  static Map<int, Map<String, dynamic>> getAllSephiroth() {
    return Map.from(_sephiroth);
  }

  /// Sephira-Farbe für Visualisierung
  static Color getSephiraColor(int sephiraNumber) {
    final sephira = _sephiroth[sephiraNumber];
    return (sephira?['color'] as Color?) ?? Colors.grey;
  }

  /// Sephira-Name
  static String getSephiraName(int sephiraNumber) {
    final sephira = _sephiroth[sephiraNumber];
    return sephira?['name'] as String? ?? 'Unbekannt';
  }

  /// 22 Pfade-Information (vereinfacht)
  static String getPathDescription(int sephiraFrom, int sephiraTo) {
    return 'Pfad von ${getSephiraName(sephiraFrom)} zu ${getSephiraName(sephiraTo)}';
  }
}
