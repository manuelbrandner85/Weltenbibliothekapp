// Cross-System-Engine: verbindet Numerologie mit Kabbala, Hebraeisch,
// Tarot, Planeten und Solfeggio-Frequenzen.
// Jeder Mapper liefert eine Map<String, dynamic> mit name, symbol,
// description und ggf. Verknuepfung zu anderen Screens.

library;

class CrossSystemEngine {
  // ── Kabbala-Sephiroth ────────────────────────────────────────────────
  static Map<String, dynamic> getKabbalisticCorrespondence(int lifePathNumber) {
    final map = <int, Map<String, dynamic>>{
      1: {
        'sephira': 'Kether',
        'sephiraName': 'Krone',
        'symbol': 'כתר',
        'description':
            'Kether heißt Krone und steht ganz oben im Lebensbaum, für den Anfang von allem. Das Bild dazu: Du darfst den ersten Schritt machen.',
      },
      2: {
        'sephira': 'Chokmah',
        'sephiraName': 'Weisheit',
        'symbol': 'חכמה',
        'description':
            'Chokmah heißt Weisheit und steht für den ersten Einfall. Das Bild dazu: Nimm deine spontanen Gedanken ernst.',
      },
      3: {
        'sephira': 'Binah',
        'sephiraName': 'Verständnis',
        'symbol': 'בינה',
        'description':
            'Binah heißt Verständnis und gibt dem Einfall eine Form. Das Bild dazu: Mach aus einer Idee etwas Fertiges.',
      },
      4: {
        'sephira': 'Chesed',
        'sephiraName': 'Gnade',
        'symbol': 'חסד',
        'description':
            'Chesed heißt Güte. Das Bild dazu: Was du aufbaust, darf auch anderen guttun.',
      },
      5: {
        'sephira': 'Geburah',
        'sephiraName': 'Stärke',
        'symbol': 'גבורה',
        'description':
            'Geburah heißt Stärke und steht für klare Grenzen. Das Bild dazu: Ein ehrliches Nein gehört dazu.',
      },
      6: {
        'sephira': 'Tiphareth',
        'sephiraName': 'Schönheit',
        'symbol': 'תפארת',
        'description':
            'Tiphareth heißt Schönheit und liegt in der Mitte des Lebensbaums. Das Bild dazu: Du bringst Gegensätze zusammen.',
      },
      7: {
        'sephira': 'Netzach',
        'sephiraName': 'Sieg',
        'symbol': 'נצח',
        'description':
            'Netzach heißt Sieg oder Ausdauer. Das Bild dazu: Bleib bei dem, was dir am Herzen liegt.',
      },
      8: {
        'sephira': 'Hod',
        'sephiraName': 'Glanz',
        'symbol': 'הוד',
        'description':
            'Hod heißt Glanz und steht für Verstand und Sprache. Das Bild dazu: Sag klar, was du meinst.',
      },
      9: {
        'sephira': 'Yesod',
        'sephiraName': 'Fundament',
        'symbol': 'יסוד',
        'description':
            'Yesod heißt Fundament und steht für Träume und Erinnerungen. Das Bild dazu: Achte auf das, was dir nachts durch den Kopf geht.',
      },
      11: {
        'sephira': 'Kether/Chokmah',
        'sephiraName': 'Brücke Krone-Weisheit',
        'symbol': 'כתר-חכמה',
        'description':
            'Die 11 wird hier zwischen Krone und Weisheit gesehen. Das Bild dazu: Schreib Einfälle sofort auf.',
      },
      22: {
        'sephira': 'Alle Sephiroth',
        'sephiraName': 'Gesamter Lebensbaum',
        'symbol': 'עץ החיים',
        'description':
            'Der Lebensbaum hat 22 Wege, so viele wie das hebräische Alphabet Buchstaben. Das Bild dazu: Du siehst, wie alles zusammenhängt.',
      },
      33: {
        'sephira': 'Tiphareth+',
        'sephiraName': 'Erleuchtetes Herz',
        'symbol': 'תפארת',
        'description':
            'Die 33 wird hier der Mitte des Lebensbaums zugeordnet. Das Bild dazu: Hilf mit dem Herzen und vergiss dich selbst nicht.',
      },
    };
    return map[lifePathNumber] ??
        map[lifePathNumber % 9 == 0 ? 9 : lifePathNumber % 9]!;
  }

  // ── Hebraeische Buchstaben ───────────────────────────────────────────
  static Map<String, dynamic> getHebrewLetterCorrespondence(int number) {
    final map = <int, Map<String, dynamic>>{
      1: {
        'letter': 'Aleph',
        'symbol': 'א',
        'element': 'Luft',
        'tarot': '0 - Der Narr',
        'description':
            'Der Name heißt Ochse. Der Buchstabe selbst ist fast stumm, wie ein Atemzug vor dem Sprechen.',
      },
      2: {
        'letter': 'Beth',
        'symbol': 'ב',
        'element': 'Merkur',
        'tarot': 'I - Der Magier',
        'description':
            'Der Name heißt Haus. Er steht für alles, was Schutz gibt.',
      },
      3: {
        'letter': 'Gimel',
        'symbol': 'ג',
        'element': 'Mond',
        'tarot': 'II - Die Hohepriesterin',
        'description':
            'Der Name wird meist als Kamel gelesen. Er steht für den langen Weg, den man schafft.',
      },
      4: {
        'letter': 'Daleth',
        'symbol': 'ד',
        'element': 'Venus',
        'tarot': 'III - Die Herrscherin',
        'description': 'Der Name heißt Tür. Er steht für einen neuen Eingang.',
      },
      5: {
        'letter': 'Heh',
        'symbol': 'ה',
        'element': 'Widder',
        'tarot': 'IV - Der Herrscher',
        'description':
            'Der Buchstabe klingt wie ein Ausatmen. Oft wird er als Fenster gedeutet, das Licht hereinlässt.',
      },
      6: {
        'letter': 'Vav',
        'symbol': 'ו',
        'element': 'Stier',
        'tarot': 'V - Der Hierophant',
        'description':
            'Der Name heißt Haken oder Nagel. Im Hebräischen bedeutet der Buchstabe auch „und“: Er verbindet.',
      },
      7: {
        'letter': 'Zayin',
        'symbol': 'ז',
        'element': 'Zwillinge',
        'tarot': 'VI - Die Liebenden',
        'description':
            'Der Name heißt Waffe. Er steht für eine klare Entscheidung.',
      },
      8: {
        'letter': 'Cheth',
        'symbol': 'ח',
        'element': 'Krebs',
        'tarot': 'VII - Der Wagen',
        'description':
            'Der Name wird meist als Zaun gelesen. Er steht für einen geschützten Platz.',
      },
      9: {
        'letter': 'Teth',
        'symbol': 'ט',
        'element': 'Löwe',
        'tarot': 'VIII - Die Kraft',
        'description':
            'Woher der Name kommt, ist nicht sicher. Oft wird er als Schlange gedeutet, also als Kraft, die man lenken lernt.',
      },
      11: {
        'letter': 'Kaph',
        'symbol': 'כ',
        'element': 'Jupiter',
        'tarot': 'X - Das Rad des Schicksals',
        'description':
            'Der Name heißt Handfläche. Er steht für das, was man in die Hand nimmt.',
      },
      22: {
        'letter': 'Tav',
        'symbol': 'ת',
        'element': 'Saturn',
        'tarot': 'XXI - Die Welt',
        'description':
            'Der Name heißt Zeichen. Es ist der letzte Buchstabe und steht für das Fertige.',
      },
    };
    return map[number] ?? map[number % 9 == 0 ? 9 : number % 9]!;
  }

  // ── Tarot Grosse Arkana ──────────────────────────────────────────────
  static Map<String, dynamic> getTarotCorrespondence(int number) {
    final map = <int, Map<String, dynamic>>{
      1: {
        'card': 'Der Magier',
        'roman': 'I',
        'description':
            'Alles, was du brauchst, liegt schon auf dem Tisch. Fang an.',
      },
      2: {
        'card': 'Die Hohepriesterin',
        'roman': 'II',
        'description': 'Hör auf dein Gefühl, bevor du antwortest.',
      },
      3: {
        'card': 'Die Herrscherin',
        'roman': 'III',
        'description': 'Etwas darf wachsen. Gib ihm Zeit und Pflege.',
      },
      4: {
        'card': 'Der Herrscher',
        'roman': 'IV',
        'description': 'Ordnung hilft. Leg fest, was gilt.',
      },
      5: {
        'card': 'Der Hierophant',
        'roman': 'V',
        'description':
            'Du musst nicht alles selbst herausfinden. Frag jemanden mit Erfahrung.',
      },
      6: {
        'card': 'Die Liebenden',
        'roman': 'VI',
        'description': 'Eine Entscheidung, bei der dein Herz mitreden darf.',
      },
      7: {
        'card': 'Der Wagen',
        'roman': 'VII',
        'description': 'Du hältst die Zügel. Wähl eine Richtung.',
      },
      8: {
        'card': 'Die Kraft',
        'roman': 'VIII',
        'description': 'Mit Ruhe erreichst du mehr als mit Druck.',
      },
      9: {
        'card': 'Der Eremit',
        'roman': 'IX',
        'description': 'Zeit für dich allein bringt Klarheit.',
      },
      11: {
        'card': 'Gerechtigkeit',
        'roman': 'XI',
        'description': 'Schau dir beide Seiten an, bevor du urteilst.',
      },
      22: {
        'card': 'Die Welt',
        'roman': 'XXI',
        'description': 'Etwas ist rund geworden. Feier das.',
      },
    };
    return map[number] ?? map[number % 9 == 0 ? 9 : number % 9]!;
  }

  // ── Planetarische Zuordnungen ────────────────────────────────────────
  static Map<String, dynamic> getPlanetaryCorrespondence(int number) {
    final map = <int, Map<String, dynamic>>{
      1: {
        'planet': 'Sonne',
        'symbol': '☉',
        'description': 'Steht für Lebenskraft und den eigenen Willen.',
      },
      2: {
        'planet': 'Mond',
        'symbol': '☽',
        'description': 'Steht für Gefühle und für das, was dich beruhigt.',
      },
      3: {
        'planet': 'Jupiter',
        'symbol': '♃',
        'description': 'Steht für Zuversicht und Wachsen.',
      },
      4: {
        'planet': 'Uranus / Rahu',
        'symbol': '♅',
        'description': 'Steht für neue Ideen und plötzliche Änderungen.',
      },
      5: {
        'planet': 'Merkur',
        'symbol': '☿',
        'description': 'Steht für Reden, Lernen und Unterwegssein.',
      },
      6: {
        'planet': 'Venus',
        'symbol': '♀',
        'description': 'Steht für Liebe und für schöne Dinge.',
      },
      7: {
        'planet': 'Neptun / Ketu',
        'symbol': '♆',
        'description': 'Steht für Träume und Fantasie.',
      },
      8: {
        'planet': 'Saturn',
        'symbol': '♄',
        'description': 'Steht für Geduld und Verantwortung.',
      },
      9: {
        'planet': 'Mars',
        'symbol': '♂',
        'description': 'Steht für Mut und Tatkraft.',
      },
    };
    return map[number] ?? map[number % 9 == 0 ? 9 : number % 9]!;
  }

  // ── Solfeggio-Frequenzen ─────────────────────────────────────────────
  static double getResonanceFrequency(int number) {
    const freqs = <int, double>{
      1: 174,
      2: 285,
      3: 396,
      4: 417,
      5: 528,
      6: 639,
      7: 741,
      8: 852,
      9: 963,
    };
    return freqs[number] ?? freqs[number % 9 == 0 ? 9 : number % 9]!;
  }

  static String getFrequencyEffect(int number) {
    const map = {
      1: 'Ruhe und ein festes Fundament',
      2: 'Neue Kraft nach schweren Zeiten',
      3: 'Befreiung von Schuld und Angst',
      4: 'Erleichterung von Veränderung',
      5: 'Wandel und Liebe',
      6: 'Verbindung in Beziehungen, Liebe',
      7: 'Intuition, spirituelles Erwachen',
      8: 'Rückkehr zur spirituellen Ordnung',
      9: 'Einheit mit dem Höheren Selbst',
    };
    return map[number] ?? map[number % 9 == 0 ? 9 : number % 9]!;
  }
}
