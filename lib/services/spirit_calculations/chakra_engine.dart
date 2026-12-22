import 'package:flutter/material.dart';

/// 🌈 CHAKRA-ENGINE
///
/// 7 HAUPT-CHAKREN System (Hinduistische Tradition)
///
/// Die Punkte (0-100) kommen nur aus dem Chakra-Scan.
///
/// CHAKREN (1-7):
/// 1. Wurzel (Muladhara) - Rot - Sicherheit, Überleben
/// 2. Sakral (Svadhisthana) - Orange - Kreativität, Sexualität
/// 3. Solar Plexus (Manipura) - Gelb - Macht, Willenskraft
/// 4. Herz (Anahata) - Grün - Liebe, Mitgefühl
/// 5. Hals (Vishuddha) - Blau - Kommunikation, Ausdruck
/// 6. Stirn (Ajna) - Indigo - Intuition, Weisheit
/// 7. Krone (Sahasrara) - Violett - Spiritualität, Einheit
class ChakraEngine {
  /// 7 Haupt-Chakren mit vollständigen Beschreibungen
  static final Map<int, Map<String, dynamic>> _chakras = {
    1: {
      'name': 'Wurzel-Chakra',
      'sanskritName': 'Muladhara',
      'location': 'Basis der Wirbelsäule',
      'color': Color(0xFFE53935),
      'element': 'Erde',
      'mantra': 'LAM',
      'frequency': 396.0, // Hz
      'theme': 'Sicherheit, Überleben, Erdung',
      'qualities': ['Stabilität', 'Sicherheit', 'Vertrauen', 'Erdung'],
      'balanced':
          'Du fühlst dich sicher und stehst mit beiden Füßen im Leben. Veränderungen werfen dich nicht so schnell um.',
      'blocked':
          'Quälende Existenzängste, tiefes Misstrauen gegenüber dem Leben und anderen Menschen, chronische finanzielle Sorgen, konstante Überlebensangst! Wenn dein Wurzel-Chakra blockiert oder unteraktiv ist, fühlst du dich unsicher, ungestützt, entwurzelt und im Leben nicht wirklich angekommen. Du kämpfst mit Geldsorgen, Existenzängsten und dem Gefühl, nicht genug zu haben oder nicht genug zu sein. Vertrauen fällt dir schwer - sowohl in andere Menschen als auch ins Leben selbst. Du könntest unter Fluchttendenz oder dem Wunsch nach totaler Kontrolle leiden. Körperlich zeigt sich das oft durch Probleme mit den Beinen, Füßen, Knochen oder dem Dickdarm sowie chronische Müdigkeit.',
      'affirmation': 'Ich bin sicher und geerdet',
      'bodyParts': ['Beine', 'Füße', 'Knochen', 'Dickdarm'],
    },
    2: {
      'name': 'Sakral-Chakra',
      'sanskritName': 'Svadhisthana',
      'location': 'Unterhalb des Nabels',
      'color': Color(0xFFFF6F00),
      'element': 'Wasser',
      'mantra': 'VAM',
      'frequency': 417.0,
      'theme': 'Kreativität, Sexualität, Emotionen',
      'qualities': ['Kreativität', 'Freude', 'Sinnlichkeit', 'Lebensfreude'],
      'balanced':
          'Du spürst Freude, hast Einfälle und lässt Gefühle zu. Genießen fällt dir leicht.',
      'blocked':
          'Emotionale Blockaden, die deine Lebendigkeit ersticken, Kreativitätsmangel oder vollständige kreative Sterilisation, sexuelle Probleme oder völlige sexuelle Repression! Wenn dein Sakral-Chakra blockiert ist, fühlst du dich emotional taub, kreativ leer und sexuell abgeschnitten oder unterdrückt. Freude und Vergnügen fühlen sich schuldbehaftet oder unerreichbar an. Du könntest unter emotionaler Instabilität, Suchtverhalten oder Schwierigkeiten leiden, dich in Beziehungen zu öffnen. Oft zeigt sich das auch durch Probleme mit den Fortpflanzungsorganen, Nieren oder Blase sowie hormonelle Ungleichgewichte.',
      'affirmation': 'Ich fließe mit dem Leben',
      'bodyParts': ['Fortpflanzungsorgane', 'Nieren', 'Blase'],
    },
    3: {
      'name': 'Solarplexus-Chakra',
      'sanskritName': 'Manipura',
      'location': 'Oberhalb des Nabels',
      'color': Color(0xFFFFD600),
      'element': 'Feuer',
      'mantra': 'RAM',
      'frequency': 528.0,
      'theme': 'Macht, Willenskraft, Selbstwert',
      'qualities': [
        'Willenskraft',
        'Selbstwert',
        'Durchsetzung',
        'Transformation'
      ],
      'balanced':
          'Du kennst deinen Wert, setzt Grenzen und bringst zu Ende, was du dir vornimmst.',
      'blocked':
          'Zwanghafter Kontrollzwang oder völlige Machtlosigkeit und Hilflosigkeit, extrem geringes Selbstwertgefühl oder pathologischer Narzissmus! Wenn dein Solarplexus-Chakra blockiert ist, kämpfst du entweder mit dem Bedürfnis nach totaler Kontrolle oder fühlst dich völlig machtlos und handlungsunfähig. Dein Selbstwertgefühl ist niedrig, du zweifelst ständig an dir und kannst dich nicht durchsetzen. Oder das Gegenteil: Du bist dominant, aggressiv und kompensierst innere Schwäche durch äußere Macht. Körperlich zeigt sich das oft durch Magenprobleme, Verdauungsstörungen oder Leberbeschwerden.',
      'affirmation': 'Ich bin kraftvoll und selbstbewusst',
      'bodyParts': ['Magen', 'Leber', 'Gallenblase', 'Bauchspeicheldrüse'],
    },
    4: {
      'name': 'Herz-Chakra',
      'sanskritName': 'Anahata',
      'location': 'Herz-Zentrum',
      'color': Color(0xFF4CAF50),
      'element': 'Luft',
      'mantra': 'YAM',
      'frequency': 639.0,
      'theme': 'Liebe, Mitgefühl, Heilung',
      'qualities': ['Liebe', 'Mitgefühl', 'Vergebung', 'Heilung'],
      'balanced':
          'Du kannst Liebe geben und annehmen. Verzeihen fällt dir leichter, auch dir selbst.',
      'blocked':
          'Intensiver Herzschmerz und emotionale Wunden, völlige Unfähigkeit zu lieben oder Liebe anzunehmen, tiefe Verbitterung und emotionale Panzerung! Wenn dein Herz-Chakra blockiert ist, fühlst du dich emotional verschlossen, lieblos oder liebensunwürdig. Du kämpfst mit Einsamkeit, ködigung oder der Unfähigkeit, Vertrauen aufzubauen. Alte Herzwunden sind ungeheilt und du schützt dein Herz durch emotionale Mauern. Vergebung fällt dir extrem schwer. Körperlich zeigt sich das oft durch Herzprobleme, Lungenerkrankungen, Asthma oder Schulter- und Armschmerzen.',
      'affirmation': 'Ich liebe bedingungslos',
      'bodyParts': ['Herz', 'Lunge', 'Thymusdrüse', 'Arme'],
    },
    5: {
      'name': 'Hals-Chakra',
      'sanskritName': 'Vishuddha',
      'location': 'Kehle',
      'color': Color(0xFF2196F3),
      'element': 'Äther',
      'mantra': 'HAM',
      'frequency': 741.0,
      'theme': 'Kommunikation, Ausdruck, Wahrheit',
      'qualities': ['Kommunikation', 'Wahrheit', 'Ausdruck', 'Authentizität'],
      'balanced':
          'Du sagst, was du meinst, und hörst gut zu. Andere verstehen dich.',
      'blocked':
          'Schwere Kommunikationsprobleme oder völliges Schweigen, zwanghaftes Lügen oder Wahrheitsunterdrückung, lähmende Angst vor authentischem Ausdruck! Wenn dein Hals-Chakra blockiert ist, fällt es dir schwer, dich auszudrücken, deine Wahrheit zu sagen oder für dich einzustehen. Du könntest stottern, deine Stimme ist schwach oder du schweigst komplett. Oder das Gegenteil: Du redest ununterbrochen ohne wirklich zu kommunizieren. Wahrheit fällt dir schwer, du verstellst dich oder lügst. Körperlich zeigt sich das oft durch Halsschmerzen, Schilddrüsenprobleme, Nackenverspannungen oder Zähneknirschen.',
      'affirmation': 'Ich spreche meine Wahrheit',
      'bodyParts': ['Kehle', 'Schilddrüse', 'Nacken', 'Mund'],
    },
    6: {
      'name': 'Stirn-Chakra',
      'sanskritName': 'Ajna',
      'location': 'Zwischen den Augenbrauen (Drittes Auge)',
      'color': Color(0xFF3F54CB),
      'element': 'Licht',
      'mantra': 'OM',
      'frequency': 852.0,
      'theme': 'Intuition, Weisheit, Vorstellungskraft',
      'qualities': ['Intuition', 'Weisheit', 'Vision', 'Klarheit'],
      'balanced':
          'Du vertraust deinem Gefühl und denkst trotzdem klar. Du erkennst, was wichtig ist.',
      'blocked':
          'Geistige Verwirrung und mentales Chaos, hartnäckige Illusionen und Selbsttäuschung, völliger Mangel an Vorstellungskraft oder Vision! Wenn dein Stirn-Chakra blockiert ist, bist du von deiner Intuition abgeschnitten, vertraust nur dem rationalen Verstand und hast keinen Zugang zu deiner inneren Führung. Du fühlst dich verwirrt, orientierungslos und unfai zu unterscheiden, was wahr ist. Illusionen und Selbsttäuschung dominieren. Deine Träume sind chaotisch oder du erinnerst dich nicht. Körperlich zeigt sich das oft durch Kopfschmerzen, Migräne, Augenpro bleme, Seh störungen oder Schlafstörungen.',
      'affirmation': 'Ich vertraue meiner Intuition',
      'bodyParts': ['Gehirn', 'Augen', 'Ohren', 'Nase'],
    },
    7: {
      'name': 'Kronen-Chakra',
      'sanskritName': 'Sahasrara',
      'location': 'Scheitel des Kopfes',
      'color': Color(0xFFAD22C5),
      'element': 'Gedanke/Bewusstsein',
      'mantra': 'AUM',
      'frequency': 963.0,
      'theme': 'Spiritualität, Einheit, Erleuchtung',
      'qualities': ['Spiritualität', 'Einheit', 'Erleuchtung', 'Bewusstsein'],
      'balanced':
          'Du fühlst dich verbunden mit etwas, das größer ist als du. Das gibt dir Ruhe und Sinn.',
      'blocked':
          'Spirituelle Disconnection und völlige Abgetrenntheit vom Größeren, rein materialistisches Weltbild ohne Transzendenz, tiefe existenzielle Sinnlosigkeit und innere Leere! Wenn dein Kronen-Chakra blockiert ist, fühlst du dich spirituell leer, von etwas Größerem abgetrennt und existenziell verloren. Das Leben erscheint sinnlos, materialistisch und oberflächlich. Du glaubst nur, was du sehen und anfassen kannst und hast keinen Zugang zu spirituellen Erfahrungen. Oder das Gegenteil: Du bist so abgehoben und erd-entrückt, dass du dich nicht mehr in der physischen Realität verankern kannst. Körperlich zeigt sich das oft durch Kopfschmerzen, Depressionen, Desorientiertheit oder neurologische Störungen.',
      'affirmation': 'Ich bin eins mit dem Universum',
      'bodyParts': ['Zirbeldrüse', 'Großhirn', 'Nervensystem'],
    },
  };

  /// How evenly the own points of the seven chakras are spread, in words.
  /// Null without points. Shown instead of the old balance number, which was
  /// a made-up formula (average minus a variance penalty).
  static ChakraGleichmass? gleichmass(Map<int, int> scores) {
    if (scores.isEmpty) return null;
    final staerkstes =
        scores.keys.reduce((a, b) => scores[b]! > scores[a]! ? b : a);
    final schwaechstes =
        scores.keys.reduce((a, b) => scores[b]! < scores[a]! ? b : a);
    return ChakraGleichmass(
      staerkstes: staerkstes,
      schwaechstes: schwaechstes,
      hoch: scores[staerkstes]!,
      tief: scores[schwaechstes]!,
      anzahl: scores.length,
    );
  }

  /// The same for stored maps such as {"1": 60, "2": 80}.
  static ChakraGleichmass? gleichmassAus(Object? raw) {
    if (raw is! Map) return null;
    final scores = <int, int>{};
    raw.forEach((k, v) {
      final n = int.tryParse('$k');
      if (n != null && n >= 1 && n <= 7 && v is num) {
        scores[n] = v.round().clamp(0, 100);
      }
    });
    return gleichmass(scores);
  }

  /// Berechne Gesamt-Chakra-Balance (0-100). Only kept so that saved
  /// entries keep their old format; it is no longer shown.
  static int calculateOverallBalance(Map<int, int> chakraScores) {
    // Berechne Durchschnitt
    int sum = 0;
    chakraScores.forEach((_, score) {
      sum += score;
    });
    final int average = (sum / chakraScores.length).round();

    // Berechne Varianz (niedrige Varianz = gute Balance)
    int variance = 0;
    chakraScores.forEach((_, score) {
      variance += ((score - average) * (score - average)).abs();
    });
    final int variancePenalty = (variance / 100).round();

    // Balance-Score: Durchschnitt minus Varianz-Strafe
    final int balanceScore = average - variancePenalty;
    return balanceScore.clamp(0, 100);
  }

  /// Alle Chakren abrufen
  static Map<int, Map<String, dynamic>> getAllChakras() {
    return Map.from(_chakras);
  }
}

/// Spread between the strongest and the weakest chakra, from the user's own
/// points (0 to 100 each). The words follow fixed steps of that gap.
class ChakraGleichmass {
  const ChakraGleichmass({
    required this.staerkstes,
    required this.schwaechstes,
    required this.hoch,
    required this.tief,
    required this.anzahl,
  });

  /// Chakra numbers 1 to 7.
  final int staerkstes;
  final int schwaechstes;

  /// Their points.
  final int hoch;
  final int tief;

  /// How many chakras had points.
  final int anzahl;

  int get abstand => hoch - tief;

  /// 0 very even, 1 rather even, 2 uneven, 3 very uneven.
  int get stufe => abstand <= 15
      ? 0
      : abstand <= 35
          ? 1
          : abstand <= 60
              ? 2
              : 3;

  String get wort => const [
        'sehr gleichmäßig',
        'eher gleichmäßig',
        'ungleich verteilt',
        'sehr ungleich verteilt',
      ][stufe];

  /// How the words come about, for the user.
  static const regel = 'So entsteht das Wort: Wir nehmen deine Punkte für '
      'jedes Chakra, 0 bis 100, aus deinen eigenen Antworten. Dann schauen '
      'wir, wie weit das stärkste und das schwächste auseinanderliegen. Bis 15 '
      'Punkte heißt das sehr gleichmäßig, bis 35 eher gleichmäßig, bis 60 '
      'ungleich verteilt, darüber sehr ungleich verteilt. Das ist eine '
      'Beschreibung deiner Antworten, keine Messung.';
}
