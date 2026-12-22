import 'package:flutter/material.dart';

import '../../data/archetype_texts.dart';

/// 🎭 ARCHETYPEN-ENGINE
///
/// Die zwölf Typen gehen auf das Modell von Carol S. Pearson und Margaret
/// Mark zurück, das auf C. G. Jungs Archetypen aufbaut. Jung und Pearson
/// verbinden Archetypen nicht mit Zahlen. Die Zuordnung Zahl → Archetyp
/// unten ist eine Regel dieser App: die Zahl zählt im Kreis der zwölf Typen
/// (13 wäre wieder 1). Siehe [zuordnungHinweis].
///
/// 12 HAUPT-ARCHETYPEN:
/// - Der Unschuldige, Der Weise, Der Entdecker, Der Rebell
/// - Der Magier, Der Held, Der Liebende, Der Narr
/// - Der Jedermann, Der Fürsorger, Der Herrscher, Der Schöpfer
///
/// BERECHNUNG:
/// - Primär-Archetyp: Basiert auf Lebenszahl
/// - Sekundär-Archetyp: Basiert auf Ausdruckszahl
/// - Schatten-Archetyp: Basiert auf Herausforderungszahl
/// - Aktivierungs-Archetyp: Basiert auf Persönlichem Jahr
class ArchetypeEngine {
  /// 12 Jung'sche Archetypen mit vollständigen Beschreibungen
  static final Map<int, Map<String, dynamic>> _archetypes = {
    1: {
      'name': 'Der Unschuldige',
      'englishName': 'The Innocent',
      'description': 'Glaubt an das Gute und hofft',
      'motivation': 'Paradies finden und Glück erleben',
      'fear': 'Bestrafung für Fehler, Schuld',
      'strength': 'Vertrauen, Optimismus, Treue',
      'weakness': 'Naivität, Realitätsflucht',
      'element': 'Luft',
      'color': Color(0xFFE3F2FD),
      'keywords': ['Optimismus', 'Vertrauen', 'Reinheit', 'Hoffnung'],
    },
    2: {
      'name': 'Der Weise',
      'englishName': 'The Sage',
      'description': 'Will verstehen und die Wahrheit finden',
      'motivation': 'Die Wahrheit verstehen und teilen',
      'fear': 'Unwissenheit, Täuschung',
      'strength': 'Weisheit, Intelligenz, Analyse',
      'weakness': 'Überanalyse, Isolation',
      'element': 'Luft',
      'color': Color(0xFF9575CD),
      'keywords': ['Wissen', 'Weisheit', 'Klarheit', 'Wahrheit'],
    },
    3: {
      'name': 'Der Entdecker',
      'englishName': 'The Explorer',
      'description': 'Will frei sein und Neues sehen',
      'motivation': 'Die Welt erkunden, Authentizität finden',
      'fear': 'Gefangen sein, Konformität',
      'strength': 'Mut, Autonomie, Pioniergeist',
      'weakness': 'Rastlosigkeit, Verantwortungsscheu',
      'element': 'Feuer',
      'color': Color(0xFFFFCC80),
      'keywords': ['Freiheit', 'Abenteuer', 'Unabhängigkeit', 'Erkundung'],
    },
    4: {
      'name': 'Der Rebell',
      'englishName': 'The Outlaw',
      'description': 'Will ändern, was nicht gerecht ist',
      'motivation': 'Revolution, Zerstörung des Dysfunktionalen',
      'fear': 'Machtlosigkeit, Bedeutungslosigkeit',
      'strength': 'Mut, Radikalität, Befreiung',
      'weakness': 'Destruktivität, Selbstzerstörung',
      'element': 'Feuer',
      'color': Color(0xFFEF5350),
      'keywords': ['Revolution', 'Mut', 'Rebellion', 'Transformation'],
    },
    5: {
      'name': 'Der Magier',
      'englishName': 'The Magician',
      'description': 'Macht aus Ideen etwas Echtes',
      'motivation': 'Träume in Realität verwandeln',
      'fear': 'Unbeabsichtigte negative Konsequenzen',
      'strength': 'Transformation, Vision, Macht',
      'weakness': 'Manipulation, Größenwahn',
      'element': 'Äther',
      'color': Color(0xFFAD22C5),
      'keywords': ['Transformation', 'Macht', 'Vision', 'Alchemie'],
    },
    6: {
      'name': 'Der Held',
      'englishName': 'The Hero',
      'description': 'Meistert Aufgaben und gibt nicht auf',
      'motivation': 'Mut beweisen, die Welt verbessern',
      'fear': 'Schwäche, Verletzlichkeit',
      'strength': 'Mut, Disziplin, Durchhaltevermögen',
      'weakness': 'Arroganz, Kampfsucht',
      'element': 'Feuer',
      'color': Color(0xFFFF9800),
      'keywords': ['Mut', 'Stärke', 'Disziplin', 'Sieg'],
    },
    7: {
      'name': 'Der Liebende',
      'englishName': 'The Lover',
      'description': 'Sucht Nähe und Verbindung',
      'motivation': 'Liebe geben und empfangen, Leidenschaft',
      'fear': 'Einsamkeit, Ungeliebt-sein',
      'strength': 'Leidenschaft, Hingabe, Empathie',
      'weakness': 'Abhängigkeit, Selbstverlust',
      'element': 'Wasser',
      'color': Color(0xFFE91E63),
      'keywords': ['Liebe', 'Leidenschaft', 'Intimität', 'Hingabe'],
    },
    8: {
      'name': 'Der Narr',
      'englishName': 'The Jester',
      'description': 'Bringt Freude und lebt im Moment',
      'motivation': 'Freude erleben und teilen, im Jetzt leben',
      'fear': 'Langeweile, Bedeutungslosigkeit',
      'strength': 'Humor, Spontaneität, Lebensfreude',
      'weakness': 'Oberflächlichkeit, Verantwortungslosigkeit',
      'element': 'Luft',
      'color': Color(0xFFFFEB3B),
      'keywords': ['Freude', 'Humor', 'Spontaneität', 'Leichtigkeit'],
    },
    9: {
      'name': 'Der Jedermann',
      'englishName': 'The Everyman',
      'description': 'Will dazugehören, auf Augenhöhe',
      'motivation': 'Dazugehören, sich verbinden',
      'fear': 'Ausgeschlossen sein, auffallen',
      'strength': 'Empathie, Realismus, Bodenständigkeit',
      'weakness': 'Konformität, Selbstaufgabe',
      'element': 'Erde',
      'color': Color(0xFF8D6E63),
      'keywords': ['Gemeinschaft', 'Empathie', 'Zugehörigkeit', 'Realismus'],
    },
    10: {
      'name': 'Der Fürsorger',
      'englishName': 'The Caregiver',
      'description': 'Hilft und passt auf andere auf',
      'motivation': 'Anderen helfen und dienen',
      'fear': 'Egoismus, Undankbarkeit',
      'strength': 'Mitgefühl, Großzügigkeit, Fürsorge',
      'weakness': 'Selbstaufopferung, Märtyrertum',
      'element': 'Wasser',
      'color': Color(0xFF81C784),
      'keywords': ['Fürsorge', 'Mitgefühl', 'Schutz', 'Dienst'],
    },
    11: {
      'name': 'Der Herrscher',
      'englishName': 'The Ruler',
      'description': 'Schafft Ordnung und übernimmt Verantwortung',
      'motivation': 'Macht und Kontrolle ausüben, Wohlstand schaffen',
      'fear': 'Chaos, Machtverlust',
      'strength': 'Führung, Verantwortung, Autorität',
      'weakness': 'Kontrollzwang, Dominanz',
      'element': 'Feuer',
      'color': Color(0xFFFFD700),
      'keywords': ['Führung', 'Macht', 'Ordnung', 'Autorität'],
    },
    12: {
      'name': 'Der Schöpfer',
      'englishName': 'The Creator',
      'description': 'Schafft etwas Eigenes, das bleibt',
      'motivation': 'Etwas Bedeutungsvolles erschaffen',
      'fear': 'Mittelmäßigkeit, Unkreativität',
      'strength': 'Kreativität, Imagination, Innovation',
      'weakness': 'Perfektionismus, Realitätsferne',
      'element': 'Äther',
      'color': Color(0xFF895AD9),
      'keywords': ['Kreativität', 'Innovation', 'Vision', 'Schöpfung'],
    },
  };

  /// Plain words for the screen: where the number-to-archetype rule comes from.
  static const zuordnungHinweis =
      'Die zwölf Archetypen stammen aus der Psychologie nach C. G. Jung. '
      'Jung hat sie nicht mit Zahlen verbunden. Diese App zählt deine Zahl '
      'im Kreis der zwölf Typen ab: Zahl 1 ist Typ 1, Zahl 13 wäre wieder '
      'Typ 1. Das ist eine Spielregel zum Nachdenken, keine Messung.';

  /// Position 1 to 12 in the circle for [zahl].
  static int archetypNummer(int zahl) => ((zahl - 1) % 12) + 1;

  /// Archetype at position [nummer] (1 to 12).
  static Map<String, dynamic> archetyp(int nummer) =>
      _archetypes[nummer] ?? _archetypes[1]!;

  /// Calculation in words, e.g. "Zahl 22 → Platz 10 im Kreis: Der Fürsorger".
  static String zuordnungWeg(int zahl) {
    final n = archetypNummer(zahl);
    final runden = (zahl - 1) ~/ 12;
    final umlauf = runden > 0 ? ' ($zahl minus ${runden * 12} = $n)' : '';
    return 'Zahl $zahl → Platz $n im Kreis der zwölf$umlauf: '
        '${archetyp(n)['name']}.';
  }

  /// Shadow position: six places further, the opposite side of the circle.
  static int schattenNummer(int lifePathNumber) =>
      ((archetypNummer(lifePathNumber) + 5) % 12) + 1;

  /// How two elements relate, in words: "gleich", "verwandt" or
  /// "verschieden". Same rule as the old harmony score: Feuer and Luft,
  /// Wasser and Erde are related, Äther goes with all.
  static String elementNaehe(Object? a, Object? b) =>
      switch (_elementHarmony(a, b)) {
        100 => 'gleich',
        70 => 'verwandt',
        _ => 'verschieden',
      };

  /// Berechne Primär-Archetyp basierend auf Lebenszahl
  static Map<String, dynamic> calculatePrimaryArchetype(int lifePathNumber) {
    // Reduziere Lebenszahl auf 1-12 für Archetypen-Zuordnung
    final int archetypeNumber = ((lifePathNumber - 1) % 12) + 1;
    return _archetypes[archetypeNumber] ?? _archetypes[1]!;
  }

  /// Berechne Sekundär-Archetyp basierend auf Ausdruckszahl
  static Map<String, dynamic> calculateSecondaryArchetype(
      int expressionNumber) {
    final int archetypeNumber = ((expressionNumber - 1) % 12) + 1;
    return _archetypes[archetypeNumber] ?? _archetypes[1]!;
  }

  /// Berechne Schatten-Archetyp (Gegenteil des Primär-Archetyps)
  static Map<String, dynamic> calculateShadowArchetype(int lifePathNumber) {
    // Schatten ist gegenüberliegend (6 Schritte weiter im Kreis)
    final int primaryArchetype = ((lifePathNumber - 1) % 12) + 1;
    final int shadowArchetype = ((primaryArchetype + 5) % 12) + 1;
    return _archetypes[shadowArchetype] ?? _archetypes[1]!;
  }

  /// Berechne Aktivierungs-Archetyp basierend auf Persönlichem Jahr
  static Map<String, dynamic> calculateActivationArchetype(int personalYear) {
    final int archetypeNumber = ((personalYear - 1) % 12) + 1;
    return _archetypes[archetypeNumber] ?? _archetypes[1]!;
  }

  /// Wie nah sich zwei Elemente stehen: gleich 100, verwandt 70 (Feuer und
  /// Luft, Wasser und Erde, Äther mit allen), sonst 40.
  static int _elementHarmony(Object? a, Object? b) {
    if (a == b) return 100;
    final pair = {a, b};
    if (pair.contains('Äther') ||
        pair.containsAll(const ['Feuer', 'Luft']) ||
        pair.containsAll(const ['Wasser', 'Erde'])) {
      return 70;
    }
    return 40;
  }

  /// Element-Harmonie (40-100): Mittel der drei Paare aus Haupt-, Neben- und
  /// Schattenarchetyp. Die Zahlen 100/70/40 sind gesetzt, nicht gemessen.
  /// Der Bildschirm zeigt deshalb nur Worte ([elementNaehe]), keine Punkte.
  static int calculateIntegrationScore(
    Map<String, dynamic> primary,
    Map<String, dynamic> secondary,
    Map<String, dynamic> shadow,
  ) {
    final p = primary['element'];
    final s = secondary['element'];
    final d = shadow['element'];
    return ((_elementHarmony(p, s) +
                _elementHarmony(p, d) +
                _elementHarmony(s, d)) /
            3)
        .round();
  }

  /// Berechne Element-Verteilung
  static Map<String, int> calculateElementDistribution(
    Map<String, dynamic> primary,
    Map<String, dynamic> secondary,
    Map<String, dynamic> shadow,
    Map<String, dynamic> activation,
  ) {
    final elements = <String, int>{
      'Feuer': 0,
      'Wasser': 0,
      'Luft': 0,
      'Erde': 0,
      'Äther': 0,
    };

    final primaryElement = primary['element'] as String?;
    final secondaryElement = secondary['element'] as String?;
    final shadowElement = shadow['element'] as String?;
    final activationElement = activation['element'] as String?;

    if (primaryElement != null) {
      elements[primaryElement] = (elements[primaryElement] ?? 0) + 2;
    }
    if (secondaryElement != null) {
      elements[secondaryElement] = (elements[secondaryElement] ?? 0) + 2;
    }
    if (shadowElement != null) {
      elements[shadowElement] = (elements[shadowElement] ?? 0) + 1;
    }
    if (activationElement != null) {
      elements[activationElement] = (elements[activationElement] ?? 0) + 1;
    }

    return elements;
  }

  /// Generiere Archetypen-Entwicklungs-Empfehlungen
  static List<String> generateDevelopmentRecommendations(
    Map<String, dynamic> primary,
    Map<String, dynamic> shadow,
  ) {
    return [
      archetypeTexts[primary['name']]!.step,
      'Deine stille Seite ist ${shadow['name']}. Probier aus: '
          '${archetypeTexts[shadow['name']]!.step}',
    ];
  }

  static const _affirmations = [
    'Ich vertraue dem Prozess des Lebens',
    'Ich vertraue meiner inneren Weisheit',
    'Ich bin frei, mein authentisches Leben zu leben',
    'Ich stehe für meine Wahrheit ein',
    'Ich transformiere meine Realität bewusst',
    'Ich begegne Herausforderungen mit Mut',
    'Ich liebe authentisch und bedingungslos',
    'Ich lebe voller Freude und Leichtigkeit',
    'Ich gehöre genau hierher',
    'Ich gebe aus einem vollen Herzen',
    'Ich führe mit Weisheit und Integrität',
    'Ich bringe Neues in die Welt',
  ];

  /// Sentence to say to yourself for archetype [number] (1 to 12).
  static String affirmation(int number) => _affirmations[number - 1];

  /// Alle Archetypen abrufen
  static Map<int, Map<String, dynamic>> getAllArchetypes() {
    return Map.from(_archetypes);
  }
}
