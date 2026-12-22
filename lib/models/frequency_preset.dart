import '../utils/suche.dart';

/// Frequency Preset Model for Healing Frequencies
class FrequencyPreset {
  final String id;
  final String name;
  final String description;
  final double frequency; // in Hz
  final String category; // 'solfeggio', 'chakra', 'planetary', 'binaural'
  final String benefit;
  final String icon;
  final List<String> keywords;

  /// The chakra this tone is given to, with what it stands for. The chakra
  /// tones are the same as the Solfeggio tones, so each one is listed once.
  final String? chakra;

  FrequencyPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.frequency,
    required this.category,
    required this.benefit,
    required this.icon,
    required this.keywords,
    this.chakra,
  });

  /// Old ids of the chakra tones, which were the same Solfeggio tones twice.
  static const chakraIds = {
    'chakra_root': 'solfeggio_396',
    'chakra_sacral': 'solfeggio_417',
    'chakra_solar': 'solfeggio_528',
    'chakra_heart': 'solfeggio_639',
    'chakra_throat': 'solfeggio_741',
    'chakra_third_eye': 'solfeggio_852',
    'chakra_crown': 'solfeggio_963',
  };

  static List<FrequencyPreset> getAllPresets() {
    return [
      // SOLFEGGIO FREQUENCIES
      FrequencyPreset(
        id: 'solfeggio_174',
        name: '174 Hz',
        description: 'Fundament & Sicherheit',
        frequency: 174.0,
        category: 'solfeggio',
        benefit: 'Steht in der Tradition für Ruhe und Erdung',
        icon: '🔵',
        keywords: ['schmerz', 'sicherheit', 'erdung', 'fundament'],
      ),
      FrequencyPreset(
        id: 'solfeggio_285',
        name: '285 Hz',
        description: 'Kraft schöpfen',
        frequency: 285.0,
        category: 'solfeggio',
        benefit: 'Steht in der Tradition für neue Kraft',
        icon: '🟢',
        keywords: ['heilung', 'regeneration', 'energie'],
      ),
      FrequencyPreset(
        id: 'solfeggio_396',
        name: '396 Hz',
        description: 'Befreiung von Angst',
        frequency: 396.0,
        category: 'solfeggio',
        benefit: 'Steht in der Tradition für Mut und Loslassen',
        icon: '🔴',
        keywords: [
          'angst',
          'schuld',
          'blockaden',
          'befreiung',
          'wurzel',
          'erdung',
          'sicherheit',
          'rot',
          'wurzelchakra',
          'chakra'
        ],
        chakra: 'Wurzelchakra (Muladhara): Erdung, Überleben, Sicherheit',
      ),
      FrequencyPreset(
        id: 'solfeggio_417',
        name: '417 Hz',
        description: 'Veränderung & Transformation',
        frequency: 417.0,
        category: 'solfeggio',
        benefit: 'Steht in der Tradition für einen Neuanfang',
        icon: '🟠',
        keywords: [
          'veränderung',
          'transformation',
          'neuanfang',
          'sakral',
          'kreativität',
          'sexualität',
          'orange',
          'sakralchakra',
          'chakra'
        ],
        chakra:
            'Sakralchakra (Svadhisthana): Kreativität, Sexualität, Emotionen',
      ),
      FrequencyPreset(
        id: 'solfeggio_528',
        name: '528 Hz - Ton der Liebe',
        description: 'Liebe & Herz',
        frequency: 528.0,
        category: 'solfeggio',
        benefit: 'Gilt in der Tradition als Ton der Liebe',
        icon: '💚',
        keywords: [
          'liebe',
          'dna',
          'heilung',
          'herz',
          'wunder',
          'solar',
          'kraft',
          'selbstbewusstsein',
          'gelb',
          'solarplexus',
          'chakra'
        ],
        chakra: 'Solarplexus (Manipura): Persönliche Kraft, Selbstbewusstsein',
      ),
      FrequencyPreset(
        id: 'solfeggio_639',
        name: '639 Hz',
        description: 'Beziehungen & Kommunikation',
        frequency: 639.0,
        category: 'solfeggio',
        benefit: 'Harmonische Beziehungen, Verständnis',
        icon: '💙',
        keywords: [
          'beziehung',
          'kommunikation',
          'harmonie',
          'herz',
          'liebe',
          'mitgefühl',
          'grün',
          'herzchakra',
          'chakra'
        ],
        chakra: 'Herzchakra (Anahata): Liebe, Mitgefühl, Heilung',
      ),
      FrequencyPreset(
        id: 'solfeggio_741',
        name: '741 Hz',
        description: 'Ausdruck & Lösungen',
        frequency: 741.0,
        category: 'solfeggio',
        benefit: 'Steht in der Tradition für klare Worte',
        icon: '💜',
        keywords: [
          'intuition',
          'lösungen',
          'entgiftung',
          'hals',
          'ausdruck',
          'kommunikation',
          'blau',
          'halschakra',
          'chakra'
        ],
        chakra: 'Halschakra (Vishuddha): Ausdruck, Kommunikation, Wahrheit',
      ),
      FrequencyPreset(
        id: 'solfeggio_852',
        name: '852 Hz',
        description: 'Spirituelle Ordnung',
        frequency: 852.0,
        category: 'solfeggio',
        benefit: 'Steht in der Tradition für das dritte Auge',
        icon: '🔮',
        keywords: [
          'spirituell',
          'drittes auge',
          'erwachen',
          'stirn',
          'intuition',
          'indigo',
          'stirnchakra',
          'chakra'
        ],
        chakra: 'Stirnchakra (Ajna): Intuition, Weisheit, Hellsichtigkeit',
      ),
      FrequencyPreset(
        id: 'solfeggio_963',
        name: '963 Hz - Kronenchakra',
        description: 'Göttliche Verbindung',
        frequency: 963.0,
        category: 'solfeggio',
        benefit: 'Kronenchakra, Einheitsbewusstsein',
        icon: '👑',
        keywords: [
          'krone',
          'göttlich',
          'einheit',
          'erleuchtung',
          'spiritualität',
          'violett',
          'kronenchakra',
          'chakra'
        ],
        chakra: 'Kronenchakra (Sahasrara): Spiritualität, Erleuchtung, Einheit',
      ),

      // PLANETARY FREQUENCIES (nach Hans Cousto)
      FrequencyPreset(
        id: 'planet_sun',
        name: 'Sonne',
        description: '126.22 Hz - OM-Frequenz',
        frequency: 126.22,
        category: 'planetary',
        benefit: 'Lebenskraft, Vitalität, Selbstausdruck',
        icon: '☀️',
        keywords: ['sonne', 'om', 'lebenskraft', 'vitalität'],
      ),
      FrequencyPreset(
        id: 'planet_moon',
        name: 'Mond',
        description: '210.42 Hz',
        frequency: 210.42,
        category: 'planetary',
        benefit: 'Emotionen, Intuition, Weiblichkeit',
        icon: '🌙',
        keywords: ['mond', 'emotionen', 'intuition', 'weiblich'],
      ),
      FrequencyPreset(
        id: 'planet_earth',
        name: 'Erde (Jahr)',
        description: '136.10 Hz - OM der Erde',
        frequency: 136.10,
        category: 'planetary',
        benefit: 'Erdung, Stabilität, Herzchakra',
        icon: '🌍',
        keywords: ['erde', 'erdung', 'stabilität', 'jahr'],
      ),
      FrequencyPreset(
        id: 'planet_mercury',
        name: 'Merkur',
        description: '141.27 Hz',
        frequency: 141.27,
        category: 'planetary',
        benefit: 'Kommunikation, Intellekt, Beweglichkeit',
        icon: '☿️',
        keywords: ['merkur', 'kommunikation', 'intellekt'],
      ),
      FrequencyPreset(
        id: 'planet_venus',
        name: 'Venus',
        description: '221.23 Hz',
        frequency: 221.23,
        category: 'planetary',
        benefit: 'Liebe, Schönheit, Harmonie',
        icon: '♀️',
        keywords: ['venus', 'liebe', 'schönheit', 'harmonie'],
      ),
      FrequencyPreset(
        id: 'planet_mars',
        name: 'Mars',
        description: '144.72 Hz',
        frequency: 144.72,
        category: 'planetary',
        benefit: 'Energie, Willenskraft, Durchsetzung',
        icon: '♂️',
        keywords: ['mars', 'energie', 'willenskraft', 'kraft'],
      ),
      FrequencyPreset(
        id: 'planet_jupiter',
        name: 'Jupiter',
        description: '183.58 Hz',
        frequency: 183.58,
        category: 'planetary',
        benefit: 'Wachstum, Expansion, Fülle',
        icon: '♃',
        keywords: ['jupiter', 'wachstum', 'fülle', 'expansion'],
      ),
      FrequencyPreset(
        id: 'planet_saturn',
        name: 'Saturn',
        description: '147.85 Hz',
        frequency: 147.85,
        category: 'planetary',
        benefit: 'Struktur, Disziplin, Grenzen',
        icon: '♄',
        keywords: ['saturn', 'struktur', 'disziplin', 'grenzen'],
      ),

      // BINAURAL BEATS (Brainwave States)
      FrequencyPreset(
        id: 'binaural_schumann',
        name: 'Schumann-Resonanz',
        description: '7.83 Hz – Herzschlag der Erde',
        frequency: 7.83,
        category: 'binaural',
        benefit: 'Synchronisation mit dem Erdmagnetfeld, Erdung, Beruhigung',
        icon: '🌍',
        keywords: [
          'schumann',
          'erde',
          'resonanz',
          '7.83',
          'erdung',
          'magnetfeld'
        ],
      ),
      FrequencyPreset(
        id: 'binaural_delta',
        name: 'Delta Wellen',
        description: '0.5-4 Hz - Tiefschlaf',
        frequency: 2.0,
        category: 'binaural',
        benefit: 'Tiefschlaf, Regeneration, Heilung',
        icon: '😴',
        keywords: ['schlaf', 'tiefschlaf', 'regeneration', 'delta'],
      ),
      FrequencyPreset(
        id: 'binaural_theta',
        name: 'Theta Wellen',
        description: '4-8 Hz - Meditation',
        frequency: 6.0,
        category: 'binaural',
        benefit: 'Tiefe Meditation, Kreativität, Unterbewusstsein',
        icon: '🧘',
        keywords: ['meditation', 'kreativität', 'unterbewusstsein', 'theta'],
      ),
      FrequencyPreset(
        id: 'binaural_alpha',
        name: 'Alpha Wellen',
        description: '8-14 Hz - Entspannung',
        frequency: 10.0,
        category: 'binaural',
        benefit: 'Entspannte Wachheit, Lernen, Stressabbau',
        icon: '😌',
        keywords: ['entspannung', 'lernen', 'stress', 'alpha'],
      ),
      FrequencyPreset(
        id: 'binaural_beta',
        name: 'Beta Wellen',
        description: '14-30 Hz - Fokus',
        frequency: 20.0,
        category: 'binaural',
        benefit: 'Konzentration, Wachheit, Produktivität',
        icon: '🎯',
        keywords: ['fokus', 'konzentration', 'produktivität', 'beta'],
      ),
      FrequencyPreset(
        id: 'binaural_gamma',
        name: 'Gamma Wellen',
        description: '30-100 Hz - Höheres Bewusstsein',
        frequency: 40.0,
        category: 'binaural',
        benefit: 'Spitzenbewusstsein, Erleuchtung, Klarheit',
        icon: '⚡',
        keywords: ['bewusstsein', 'erleuchtung', 'klarheit', 'gamma'],
      ),
    ];
  }

  /// The chakra tab shows the Solfeggio tones that belong to a chakra,
  /// from the root to the crown.
  static List<FrequencyPreset> getByCategory(String category) {
    if (category == 'chakra') {
      return getAllPresets().where((p) => p.chakra != null).toList();
    }
    return getAllPresets().where((p) => p.category == category).toList();
  }

  static List<FrequencyPreset> searchByKeyword(String query) {
    final lowerQuery = query.toLowerCase();
    return getAllPresets().where((p) {
      return sucheTrifft(lowerQuery, [p.name, p.description, p.chakra ?? '']) ||
          p.keywords.any((k) => k.contains(lowerQuery));
    }).toList();
  }

  static FrequencyPreset? getById(String id) {
    final echt = chakraIds[id] ?? id;
    try {
      return getAllPresets().firstWhere((p) => p.id == echt);
    } catch (e) {
      return null;
    }
  }
}
