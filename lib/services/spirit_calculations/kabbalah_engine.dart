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

  /// Quersumme bis eine Ziffer bleibt. 11, 22 und 33 bleiben mit
  /// [meister] stehen, wie in der Numerologie.
  static int _quer(int n, {bool meister = true}) {
    var v = n.abs();
    while (v > 9 && !(meister && (v == 11 || v == 22 || v == 33))) {
      v = '$v'.split('').fold<int>(0, (a, d) => a + int.parse(d));
    }
    return v;
  }

  /// Number of the personal Sephira, 1 to 10.
  ///
  /// Tag, Monat und Jahr werden wie bei der Lebenszahl einzeln gekürzt und
  /// zusammengezählt. Ergibt diese Summe genau 10, bleibt sie stehen: Der
  /// Lebensbaum hat zehn Sephiroth, und die 10 ist Malkuth. Sonst gilt die
  /// Lebenszahl, Meisterzahlen mit ihrer Grundzahl (11 → 2, 22 → 4, 33 → 6).
  static int sephiraNummer(DateTime geburt) {
    final summe = _quer(geburt.day) + _quer(geburt.month) + _quer(geburt.year);
    if (summe == 10) return 10;
    final lebenszahl = _quer(summe);
    return _quer(lebenszahl, meister: false);
  }

  /// The way to [sephiraNummer], in words.
  static String sephiraWeg(DateTime geburt) {
    final t = _quer(geburt.day);
    final m = _quer(geburt.month);
    final j = _quer(geburt.year);
    final summe = t + m + j;
    final nr = sephiraNummer(geburt);
    final anfang = 'Tag ${geburt.day} → $t, Monat ${geburt.month} → $m, '
        'Jahr ${geburt.year} → $j. Zusammen $t + $m + $j = $summe.';
    if (summe == 10) {
      return '$anfang Die 10 bleibt stehen, denn der Lebensbaum hat zehn '
          'Sephiroth. Das ist Malkuth.';
    }
    final lz = _quer(summe);
    final grund = lz > 9 ? ' Die Meisterzahl $lz zählt hier als $nr.' : '';
    return '$anfang Gekürzt ergibt das die Lebenszahl $lz.$grund Sie zeigt '
        'auf die $nr. Sephira, von Kether oben an gezählt.';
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
}
