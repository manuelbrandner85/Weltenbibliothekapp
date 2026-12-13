// The stones of the crystal tools: one list for collection, finder,
// combiner, birthstone and ritual.

import 'package:flutter/material.dart';

class CrystalEntry {
  final String name;
  final String nameEn;
  final String formula;
  final String hardness;
  final List<String> colors;
  final String crystalSystem;
  final List<String> origins;
  final String spiritualEffect;
  final String? chakra; // Wurzel/Sakral/Solarplexus/Herz/Hals/Stirn/Krone
  final String? element; // Erde/Wasser/Feuer/Luft/Aether
  final List<String> tags; // 'Schutz','Liebe','Erdung','Klarheit',...
  final List<String> intentions; // K2-Wizard: 'Beruhigung','Mut','Erfolg',...
  final String emoji;
  final Color displayColor;
  final String cleansing; // Wie reinigen
  final String charging; // Wie aufladen
  final String careNote; // Warnung (UV, Wasser, Sonne)

  /// How copies and treated stones give themselves away.
  final String fakes;

  /// Page in the German Wikipedia.
  final String wiki;
  final String howToUse; // Anwendung praktisch
  final List<int> birthMonths; // 1-12 (Jan = 1)
  final List<String> zodiac; // 'Widder','Stier',...
  final int? lifePathNumber; // Best fitting Numerologie-Zahl 1-9

  /// Slugs with a Blender render (tools/blender/crystals.py, first frame).
  static const Set<String> _rendered = {
    'amazonit',
    'amethyst',
    'aventurin',
    'azurit',
    'bergkristall',
    'citrin',
    'fluorit',
    'haematit',
    'karneol',
    'labradorit',
    'lapis_lazuli',
    'malachit',
    'moldavit',
    'mondstein',
    'obsidian',
    'rhodonit',
    'rosenquarz',
    'selenit',
    'tigerauge',
    'tuerkis',
  };

  /// Icon slug for WBEmojiIcon.art, or null when only [emoji] exists.
  String? get art {
    final slug = name
        .toLowerCase()
        .replaceAll(' ', '_')
        .replaceAll('ä', 'ae')
        .replaceAll('ü', 'ue');
    return _rendered.contains(slug) ? 'stone_$slug' : null;
  }

  const CrystalEntry({
    required this.name,
    required this.nameEn,
    required this.formula,
    required this.hardness,
    required this.colors,
    required this.crystalSystem,
    required this.origins,
    required this.spiritualEffect,
    this.chakra,
    this.element,
    required this.tags,
    this.intentions = const [],
    required this.emoji,
    required this.displayColor,
    this.cleansing =
        'Kurz unter lauwarmem, klarem Wasser abspülen und mit einem weichen '
            'Tuch trocknen.',
    this.charging =
        'Im Mondlicht (besonders Vollmond) oder auf einem Bergkristall-Cluster.',
    this.careNote = '',
    required this.fakes,
    required this.wiki,
    this.howToUse = '',
    this.birthMonths = const [],
    this.zodiac = const [],
    this.lifePathNumber,
  });
}

/// For soft stones and those that water, salt or sweat damage.
const _trocken = 'Nur trocken: mit einem weichen Tuch oder Pinsel abwischen. '
    'Wer mag, hält ihn dabei kurz in Räucherwerk oder lässt eine Klangschale '
    'daneben klingen.';

const List<CrystalEntry> crystalLibrary = [
  // ── QUARZ-FAMILIE ──────────────────────────────────────────────────────
  CrystalEntry(
      name: 'Amethyst',
      nameEn: 'Amethyst',
      formula: 'SiO₂',
      hardness: '7',
      colors: ['Violett', 'Lila', 'Hellviolett'],
      crystalSystem: 'Trigonal',
      origins: ['Brasilien', 'Uruguay', 'Sambia', 'Madagaskar'],
      spiritualEffect:
          'Spirituelle Klarheit, Schutz, öffnet das dritte Auge. Beruhigt einen überhitzten Geist.',
      chakra: 'Stirn',
      element: 'Luft',
      tags: ['Schutz', 'Klarheit', 'Meditation', 'Spiritualität'],
      intentions: [
        'Spiritualität',
        'Beruhigung',
        'Klarheit',
        'Meditation',
        'Schlaf',
      ],
      emoji: '💜',
      displayColor: Color(0xFFAD22C5),
      fakes:
          'Sehr günstige, gleichmäßig tiefviolette Stücke sind oft gezüchtet. '
          'Natürliche Steine zeigen meist Farbzonen.',
      wiki: 'Amethyst',
      careNote:
          'Bleicht in der Sonne langsam aus. Such ihm einen Platz, an dem '
          'kein direktes Licht steht.',
      howToUse:
          'Auf die Stirn legen, unter das Kissen schieben oder beim '
          'Meditieren in die Hand nehmen.',
      birthMonths: [2],
      zodiac: ['Fische', 'Wassermann', 'Steinbock'],
      lifePathNumber: 7),

  CrystalEntry(
      name: 'Rosenquarz',
      nameEn: 'Rose Quartz',
      formula: 'SiO₂',
      hardness: '7',
      colors: ['Rosa', 'Hellrosa'],
      crystalSystem: 'Trigonal',
      origins: ['Brasilien', 'Madagaskar', 'Südafrika'],
      spiritualEffect:
          'Stein der bedingungslosen Liebe und Selbstliebe. Öffnet das Herzchakra sanft.',
      chakra: 'Herz',
      element: 'Wasser',
      tags: ['Liebe', 'Heilung', 'Selbstwert', 'Mitgefühl'],
      intentions: [
        'Selbstliebe',
        'Trauerverarbeitung',
        'Beziehungsheilung',
        'Sanftheit',
        'Versöhnung',
      ],
      emoji: '🌸',
      displayColor: Color(0xFFE91E63),
      fakes:
          'Klare, kräftig rosafarbene Kugeln sind oft gefärbtes Glas. Echter '
          'Rosenquarz ist fast immer etwas trüb.',
      wiki: 'Rosenquarz',
      careNote: 'Verblasst bei langer Sonne. Nicht auf die Fensterbank legen.',
      howToUse:
          'Auf die Brust legen, ins Schlafzimmer stellen oder in der '
          'Hosentasche tragen.',
      birthMonths: [1],
      zodiac: ['Stier', 'Waage', 'Krebs'],
      lifePathNumber: 6),

  CrystalEntry(
      name: 'Bergkristall',
      nameEn: 'Clear Quartz',
      formula: 'SiO₂',
      hardness: '7',
      colors: ['Klar', 'Durchsichtig'],
      crystalSystem: 'Trigonal',
      origins: ['Brasilien', 'Madagaskar', 'Arkansas (USA)', 'Alpen'],
      spiritualEffect:
          'Gilt in der Steinkunde als Stein der Klarheit, der andere Steine '
          'verstärkt.',
      chakra: 'Krone',
      element: 'Äther',
      tags: ['Verstärker', 'Klarheit', 'Universell', 'Heilung'],
      intentions: [
        'Klarheit',
        'Manifestation',
        'Energiekanal',
        'Reinigung',
        'Verstärkung',
      ],
      emoji: '🤍',
      displayColor: Color(0xFFE0E0E0),
      charging:
          'Ins Mondlicht oder kurz ins frühe Morgenlicht legen, nie '
          'unbeaufsichtigt in die pralle Sonne.',
      fakes:
          'Eine klare Kugel ohne jeden Schleier ist oft Glas. Glas enthält '
          'häufig runde Luftbläschen und fühlt sich schneller warm an.',
      wiki: 'Bergkristall',
      careNote:
          'Verträgt Wasser gut. Klare Kugeln bündeln das Sonnenlicht und '
          'können etwas in Brand setzen, also weg vom Fenster.',
      howToUse:
          'Halte ihn in der Hand, sag dir dreimal in Ruhe, was du dir '
          'vornimmst, und trag ihn dann bei dir.',
      birthMonths: [4],
      zodiac: ['Löwe', 'Steinbock', 'alle'],
      lifePathNumber: 1),

  CrystalEntry(
      name: 'Citrin',
      nameEn: 'Citrine',
      formula: 'SiO₂',
      hardness: '7',
      colors: ['Gelb', 'Goldgelb', 'Honig'],
      crystalSystem: 'Trigonal',
      origins: ['Brasilien', 'Bolivien', 'Russland', 'Madagaskar'],
      spiritualEffect:
          'Sonne in Stein-Form. Fördert Lebensfreude, Selbstvertrauen, Wohlstand.',
      chakra: 'Solarplexus',
      element: 'Feuer',
      tags: ['Wohlstand', 'Freude', 'Selbstvertrauen', 'Erfolg'],
      intentions: [
        'Kreativität',
        'Wohlstand',
        'Selbstvertrauen',
        'Freude',
        'Erfolg',
        'Motivation',
      ],
      emoji: '💛',
      displayColor: Color(0xFFFFC107),
      fakes:
          'Die meisten Citrine im Handel sind gebrannte Amethyste. Sie sind '
          'kräftig orange und an der Wurzel weiß. Natürlicher Citrin ist '
          'selten und blassgelb.',
      wiki: 'Citrin',
      careNote: 'Kann in starker Sonne heller werden. Wasser schadet ihm nicht.',
      howToUse:
          'Auf den Solarplexus legen, in der Geldbörse tragen, am Schreibtisch für Motivation.',
      birthMonths: [11],
      zodiac: ['Löwe', 'Schütze', 'Zwillinge'],
      lifePathNumber: 3),

  CrystalEntry(
      name: 'Rauchquarz',
      nameEn: 'Smoky Quartz',
      formula: 'SiO₂',
      hardness: '7',
      colors: ['Braun', 'Grau', 'Schwarz-grau'],
      crystalSystem: 'Trigonal',
      origins: ['Brasilien', 'Schottland', 'Schweizer Alpen'],
      spiritualEffect:
          'Gilt als erdender Schutzstein, der beim Entspannen und Loslassen '
          'begleitet.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Erdung', 'Schutz', 'Loslassen', 'Stressabbau'],
      intentions: [
        'Erdung',
        'Stressabbau',
        'Loslassen',
        'Schutz',
        'Konzentration',
      ],
      emoji: '🟤',
      displayColor: Color(0xFF5D4037),
      fakes:
          'Fast schwarze Stücke sind häufig nachträglich bestrahlter '
          'Bergkristall. Natürliche Steine sind meist braun und '
          'durchscheinend.',
      wiki: 'Rauchquarz',
      careNote: 'Wird in langer, starker Sonne blasser. Sonst ist er robust.',
      howToUse: 'In der Hosentasche tragen oder beim Sitzen zu den Füßen legen.',
      birthMonths: [10],
      zodiac: ['Steinbock', 'Skorpion', 'Schütze'],
      lifePathNumber: 8),

  CrystalEntry(
      name: 'Aventurin',
      nameEn: 'Aventurine',
      formula: 'SiO₂',
      hardness: '7',
      colors: ['Grün', 'Hellgrün'],
      crystalSystem: 'Trigonal',
      origins: ['Indien', 'Brasilien', 'Russland'],
      spiritualEffect:
          'Stein der Chancen und des Glücks. Beruhigt das Herz, fördert Optimismus.',
      chakra: 'Herz',
      element: 'Erde',
      tags: ['Glück', 'Chancen', 'Beruhigung', 'Wachstum'],
      intentions: [
        'Glück',
        'Neuanfang',
        'Optimismus',
        'Herzheilung',
        'Geld-Manifestation',
      ],
      emoji: '🍀',
      displayColor: Color(0xFF66BB6A),
      fakes:
          'Der glitzernde braune oder blaue „Goldfluss“ ist kein Aventurin, '
          'sondern Glas mit Metallflittern.',
      wiki: 'Aventurin-Quarz',
      careNote:
          'Unempfindlich. Nur Stöße mag er nicht, weil die Kanten abplatzen.',
      howToUse:
          'In der linken Hosentasche für Empfangen. Bei Vorstellungs-Gesprächen oder Prüfungen mitnehmen.',
      birthMonths: [5, 8],
      zodiac: ['Stier', 'Krebs', 'Jungfrau'],
      lifePathNumber: 5),

  CrystalEntry(
      name: 'Tigerauge',
      nameEn: 'Tiger Eye',
      formula: 'SiO₂ + Krokydolith',
      hardness: '7',
      colors: ['Goldbraun', 'Braun mit Schimmer'],
      crystalSystem: 'Trigonal',
      origins: ['Südafrika', 'Australien', 'Indien'],
      spiritualEffect:
          'Mut, Klarheit, Erdung in Entscheidungen. Schärft den Blick für das Wesentliche.',
      chakra: 'Solarplexus',
      element: 'Feuer',
      tags: ['Mut', 'Klarheit', 'Schutz', 'Entscheidung'],
      intentions: [
        'Mut',
        'Entscheidung',
        'Konzentration',
        'Schutz',
        'Selbststärke',
      ],
      emoji: '🐯',
      displayColor: Color(0xFFB8860B),
      fakes:
          'Rotes Tigerauge ist meist durch Erhitzen gefärbt. Grelles Grün '
          'oder Pink ist Farbstoff.',
      wiki: 'Tigerauge',
      careNote:
          'Verträgt Wasser und Licht. Rohe, faserige Stücke nicht schleifen '
          'oder bohren, der Staub gehört nicht in die Lunge.',
      howToUse:
          'Bei einer wichtigen Entscheidung in der Hand halten oder als '
          'Anhänger tragen.',
      birthMonths: [11],
      zodiac: ['Löwe', 'Steinbock', 'Stier'],
      lifePathNumber: 8),

  CrystalEntry(
      name: 'Onyx',
      nameEn: 'Black Onyx',
      formula: 'SiO₂',
      hardness: '7',
      colors: ['Schwarz', 'Schwarz-weiß gestreift'],
      crystalSystem: 'Trigonal',
      origins: ['Indien', 'Brasilien', 'Madagaskar'],
      spiritualEffect:
          'Gilt als Schutzstein, der Selbstdisziplin und Standhaftigkeit '
          'stärkt.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Schutz', 'Disziplin', 'Erdung', 'Standhaftigkeit'],
      intentions: [
        'Schutz',
        'Disziplin',
        'Standhaftigkeit',
        'Trauer-Loslassen',
      ],
      emoji: '⬛',
      displayColor: Color(0xFF212121),
      fakes:
          'Tiefschwarzer Onyx ist fast immer gefärbter Achat, und das schon '
          'seit der Antike. „Onyxmarmor“ ist ein anderer, viel weicherer '
          'Stein aus Kalk.',
      wiki: 'Onyx',
      careNote:
          'Nicht in Säure oder scharfe Reiniger legen, damit die Farbe bleibt.',
      howToUse:
          'Als Schmuck tragen oder auf den Schreibtisch legen, wenn du bei '
          'einer Sache bleiben willst.',
      birthMonths: [12],
      zodiac: ['Steinbock', 'Löwe'],
      lifePathNumber: 4),

  CrystalEntry(
      name: 'Achat',
      nameEn: 'Agate',
      formula: 'SiO₂',
      hardness: '7',
      colors: ['Vielfältig', 'Gestreift', 'Verlauf'],
      crystalSystem: 'Trigonal',
      origins: ['Brasilien', 'Uruguay', 'Botswana', 'Indien'],
      spiritualEffect:
          'Balance, Harmonie, Erdung. Beruhigt aufgewühlte Emotionen.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Balance', 'Harmonie', 'Erdung', 'Beruhigung'],
      intentions: ['Balance', 'Beruhigung', 'Stabilität', 'Erdung'],
      emoji: '🪨',
      displayColor: Color(0xFF8D6E63),
      fakes:
          'Leuchtendes Blau, Pink oder Grün bei Achatscheiben ist Farbe. '
          'Natürlicher Achat ist grau, braun, rötlich oder weiß gebändert.',
      wiki: 'Achat',
      careNote:
          'Unempfindlich. Gefärbte Scheiben aus der Sonne halten, sonst '
          'bleichen sie aus.',
      howToUse:
          'Beim Spazierengehen in der Hand halten oder neben das Bett legen.',
      birthMonths: [6],
      zodiac: ['Stier', 'Zwillinge', 'Jungfrau'],
      lifePathNumber: 4),

  // ── HEILSTEINE / SCHMUCKSTEINE ─────────────────────────────────────────
  CrystalEntry(
      name: 'Labradorit',
      nameEn: 'Labradorite',
      formula: 'CaAl₂Si₂O₈–NaAlSi₃O₈',
      hardness: '6-6.5',
      colors: ['Grau-blau mit Schimmer', 'Regenbogen'],
      crystalSystem: 'Triklin',
      origins: ['Labrador (Kanada)', 'Madagaskar', 'Finnland'],
      spiritualEffect:
          'Magier-Stein. Schützt die Aura, fördert Intuition und Magie.',
      chakra: 'Stirn',
      element: 'Wasser',
      tags: ['Intuition', 'Schutz', 'Magie', 'Transformation'],
      intentions: ['Intuition', 'Aura-Schutz', 'Traumarbeit', 'Synchronizität'],
      emoji: '🌈',
      displayColor: Color(0xFF455A64),
      fakes:
          'Das Farbenspiel erscheint nur in einem bestimmten Winkel. Glitzert '
          'ein Stein von allen Seiten gleich, ist es meist Kunststoff oder '
          'Glas.',
      wiki: 'Labradorit',
      careNote:
          'Hat feine Spaltflächen. Vor Stößen und Ultraschallreinigern '
          'schützen, Wasser nur kurz.',
      howToUse:
          'Als Anhänger über dem Herzchakra. Bei Traumarbeit unter das Kissen. Bei energetischer Erschöpfung tragen.',
      birthMonths: [2, 3],
      zodiac: ['Wassermann', 'Skorpion', 'Löwe'],
      lifePathNumber: 7),

  CrystalEntry(
      name: 'Mondstein',
      nameEn: 'Moonstone',
      formula: 'KAlSi₃O₈',
      hardness: '6-6.5',
      colors: ['Weiss-schimmernd', 'Pfirsich', 'Regenbogen'],
      crystalSystem: 'Monoklin',
      origins: ['Sri Lanka', 'Indien', 'Madagaskar'],
      spiritualEffect:
          'Gilt als Stein der Weiblichkeit. Er steht für Intuition und für '
          'die Zyklen des Mondes.',
      chakra: 'Sakral',
      element: 'Wasser',
      tags: ['Weiblichkeit', 'Intuition', 'Zyklus', 'Empfänglichkeit'],
      intentions: ['Intuition', 'Sanftheit', 'Traumarbeit'],
      emoji: '🌙',
      displayColor: Color(0xFFF5F5F5),
      fakes:
          '„Regenbogenmondstein“ ist meist ein heller Labradorit. Milchiges '
          'Opalglas zeigt einen gleichmäßigen Schimmer ohne Schichten.',
      wiki: 'Mondstein (Mineral)',
      careNote:
          'Empfindlich gegen Stöße und große Hitze. Einzeln in ein Tuch '
          'wickeln.',
      howToUse: 'Als Anhänger tragen oder bei Vollmond auf die Fensterbank legen.',
      birthMonths: [6],
      zodiac: ['Krebs', 'Fische', 'Skorpion'],
      lifePathNumber: 2),

  CrystalEntry(
      name: 'Sonnenstein',
      nameEn: 'Sunstone',
      formula: 'NaAlSi₃O₈–CaAl₂Si₂O₈',
      hardness: '6-6.5',
      colors: ['Orange-rot', 'Goldorange'],
      crystalSystem: 'Triklin',
      origins: ['Norwegen', 'USA', 'Indien'],
      spiritualEffect:
          'Stein der Lebensfreude und männlichen Kraft. Steht für gute Laune.',
      chakra: 'Sakral',
      element: 'Feuer',
      tags: ['Lebensfreude', 'Energie', 'Männlich', 'Lichtstimmung'],
      intentions: ['Kreativität', 'Freude', 'Antrieb', 'Selbstvertrauen'],
      emoji: '☀️',
      displayColor: Color(0xFFFF9800),
      fakes:
          'Goldfluss aus Glas wird oft als Sonnenstein verkauft. Seine '
          'Flitter sind sehr dicht und völlig gleichmäßig.',
      wiki: 'Sonnenstein',
      careNote:
          'Vor Stößen schützen, denn er spaltet leicht. Warme Seifenlauge '
          'verträgt er.',
      howToUse: 'Morgens in die Hand nehmen und dabei kurz ans Tageslicht gehen.',
      birthMonths: [8],
      zodiac: ['Löwe', 'Widder', 'Schütze'],
      lifePathNumber: 1),

  CrystalEntry(
      name: 'Obsidian',
      nameEn: 'Obsidian',
      formula: 'SiO₂ (vulkanisches Glas)',
      hardness: '5-5.5',
      colors: ['Schwarz', 'Schwarz-glänzend', 'Rauchschwarz'],
      crystalSystem: 'Amorph',
      origins: ['Mexiko', 'Island', 'USA', 'Italien'],
      spiritualEffect:
          'Spiegel-Stein. Zeigt schonungslos die Schattenseiten und befreit von Illusionen.',
      chakra: 'Wurzel',
      element: 'Feuer',
      tags: ['Schatten', 'Schutz', 'Wahrheit', 'Erdung'],
      intentions: ['Schatten-Arbeit', 'Wahrheit', 'Schutz', 'Loslassen'],
      emoji: '⚫',
      displayColor: Color(0xFF000000),
      fakes:
          'Durchsichtiges grünes oder blaues „Obsidian“ ist meist '
          'Flaschenglas oder Schlacke. Echter Obsidian ist dunkel.',
      wiki: 'Obsidian',
      careNote:
          'Bricht wie Glas mit sehr scharfen Kanten. Bruchstücke nicht ohne '
          'Handschuhe anfassen.',
      howToUse:
          'Vor dich hinlegen, wenn du über eine Seite von dir nachdenkst, die '
          'du ungern ansiehst.',
      birthMonths: [10, 11],
      zodiac: ['Skorpion', 'Steinbock', 'Schütze'],
      lifePathNumber: 8),

  CrystalEntry(
      name: 'Malachit',
      nameEn: 'Malachite',
      formula: 'Cu₂(CO₃)(OH)₂',
      hardness: '3.5-4',
      colors: ['Grün mit dunklen Bändern'],
      crystalSystem: 'Monoklin',
      origins: ['Kongo', 'Russland', 'Australien'],
      spiritualEffect:
          'Gilt als Wandlungsstein, der verdrängte Gefühle ans Licht bringt.',
      chakra: 'Herz',
      element: 'Erde',
      tags: ['Wandlung', 'Heilung', 'Schutz', 'Emotion'],
      intentions: [
        'Trauerverarbeitung',
        'Transformation',
        'Emotionale Heilung',
        'Schutz',
      ],
      emoji: '💚',
      displayColor: Color(0xFF388E3C),
      cleansing: _trocken,
      fakes:
          'Nachahmungen aus Kunststoff sind leicht, warm und haben gleich '
          'breite, schwarze Streifen. Echte Bänder sind verschieden breit und '
          'nur grün.',
      wiki: 'Malachit',
      careNote:
          'Enthält Kupfer und wird von Säure und Schweiß angegriffen. Nie ins '
          'Trinkwasser legen, nicht in den Mund nehmen, Schleifstaub meiden.',
      howToUse: 'Als gefassten Anhänger tragen oder auf den Tisch stellen.',
      birthMonths: [5],
      zodiac: ['Skorpion', 'Steinbock'],
      lifePathNumber: 9),

  CrystalEntry(
      name: 'Lapis Lazuli',
      nameEn: 'Lapis Lazuli',
      formula: 'Lazurit + Calcit + Pyrit',
      hardness: '5-5.5',
      colors: ['Tiefblau mit Goldsprenkeln'],
      crystalSystem: 'Kubisch',
      origins: ['Afghanistan', 'Chile', 'Russland'],
      spiritualEffect:
          'Wahrheit, Weisheit, Selbstausdruck. Öffnet Hals-Chakra und drittes Auge.',
      chakra: 'Hals',
      element: 'Luft',
      tags: ['Wahrheit', 'Weisheit', 'Ausdruck', 'Spirituell'],
      intentions: [
        'Wahrheit-sprechen',
        'Weisheit',
        'Selbstausdruck',
        'Kommunikation',
      ],
      emoji: '💙',
      displayColor: Color(0xFF1A237E),
      cleansing: _trocken,
      fakes:
          'Gefärbter Howlith, Magnesit oder Jaspis färbt auf ein Tuch mit '
          'etwas Nagellackentferner ab. Goldene Pyritpunkte in echtem Stein '
          'sind unregelmäßig.',
      wiki: 'Lapislazuli',
      careNote:
          'Säure, Parfüm und Schweiß machen ihn matt. Nicht einweichen, der '
          'enthaltene Pyrit kann rosten.',
      howToUse:
          'Vor wichtigen Gesprächen am Hals tragen oder beim Schreiben auf '
          'den Tisch legen.',
      birthMonths: [9, 12],
      zodiac: ['Schütze', 'Wassermann', 'Jungfrau'],
      lifePathNumber: 7),

  CrystalEntry(
      name: 'Türkis',
      nameEn: 'Turquoise',
      formula: 'CuAl₆(PO₄)₄(OH)₈·4H₂O',
      hardness: '5-6',
      colors: ['Türkisblau', 'Blaugrün'],
      crystalSystem: 'Triklin',
      origins: ['Iran', 'USA (Arizona)', 'Tibet'],
      spiritualEffect:
          'Gilt bei vielen Völkern als Schutzstein. Er steht für offene Worte '
          'und für Echtheit.',
      chakra: 'Hals',
      element: 'Luft',
      tags: ['Heilung', 'Schutz', 'Kommunikation', 'Reisen'],
      intentions: ['Reiseschutz', 'Authentizität', 'Heilung'],
      emoji: '🩵',
      displayColor: Color(0xFF1EDCF4),
      cleansing: _trocken,
      fakes:
          'Sehr viel „Türkis“ ist blau gefärbter Howlith oder Magnesit. Dann '
          'sitzt die Farbe in den Adern und das Innere ist weiß.',
      wiki: 'Türkis (Mineral)',
      careNote:
          'Porös. Cremes, Öl, Parfüm und Schweiß verfärben ihn grünlich. Vor '
          'dem Händewaschen ablegen und trocken halten.',
      howToUse: 'Als Anhänger tragen oder auf Reisen mitnehmen.',
      birthMonths: [12],
      zodiac: ['Schütze', 'Skorpion', 'Fische'],
      lifePathNumber: 5),

  CrystalEntry(
      name: 'Hämatit',
      nameEn: 'Hematite',
      formula: 'Fe₂O₃',
      hardness: '5.5-6.5',
      colors: ['Silber-metallisch', 'Rot bei Bruch'],
      crystalSystem: 'Trigonal',
      origins: ['Brasilien', 'China', 'Schweden'],
      spiritualEffect: 'Gilt als schwerer Erdungsstein für unruhige Tage.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Erdung', 'Schutz', 'Stabilisierung', 'Eisen'],
      intentions: ['Erdung', 'Stressabbau', 'Stabilität'],
      emoji: '🪙',
      displayColor: Color(0xFF455A64),
      cleansing: _trocken,
      fakes:
          'Stark magnetische schwarze Perlen sind kein Hämatit, sondern '
          'gepresste Magnetkeramik. Echter Hämatit hinterlässt auf '
          'unglasiertem Porzellan einen rotbraunen Strich.',
      wiki: 'Hämatit',
      careNote:
          'Nicht rostend, aber die polierte Fläche wird durch Wasser und Salz '
          'fleckig. Nach dem Tragen abwischen.',
      howToUse:
          'Als Handschmeichler nehmen, wenn du dich sammeln willst. Er ist '
          'auffallend schwer.',
      birthMonths: [3],
      zodiac: ['Widder', 'Wassermann', 'Steinbock'],
      lifePathNumber: 4),

  CrystalEntry(
      name: 'Granat',
      nameEn: 'Garnet',
      formula: '(Mg,Fe,Mn,Ca)₃(Al,Cr,Fe)₂(SiO₄)₃',
      hardness: '6.5-7.5',
      colors: ['Tiefrot', 'Granatrot'],
      crystalSystem: 'Kubisch',
      origins: ['Indien', 'Sri Lanka', 'Madagaskar'],
      spiritualEffect:
          'Leidenschaft, Lebenskraft, Wille. Aktiviert die Wurzel-Energie.',
      chakra: 'Wurzel',
      element: 'Feuer',
      tags: ['Leidenschaft', 'Vitalität', 'Wille', 'Wurzel'],
      intentions: [
        'Leidenschaft',
        'Energie',
        'Mut',
        'Sexualität',
        'Manifestation',
      ],
      emoji: '🍎',
      displayColor: Color(0xFFB71C1C),
      fakes:
          'Rotes Glas zeigt Luftbläschen und abgerundete Kanten. Granat wird '
          'deutlich von einem starken Magneten angezogen, Glas nicht.',
      wiki: 'Granatgruppe',
      careNote:
          'Robust, verträgt aber keinen plötzlichen Wechsel von heiß zu kalt.',
      howToUse: 'Am Körper tragen, wenn ein anstrengender Tag vor dir liegt.',
      birthMonths: [1],
      zodiac: ['Steinbock', 'Wassermann', 'Löwe'],
      lifePathNumber: 8),

  CrystalEntry(
      name: 'Aquamarin',
      nameEn: 'Aquamarine',
      formula: 'Be₃Al₂Si₆O₁₈',
      hardness: '7.5-8',
      colors: ['Hellblau', 'Meerwasserblau'],
      crystalSystem: 'Hexagonal',
      origins: ['Brasilien', 'Madagaskar', 'Russland'],
      spiritualEffect:
          'Stein des Mutes und der Klarheit. Wirkt wie ein klarer Bergsee für den Geist.',
      chakra: 'Hals',
      element: 'Wasser',
      tags: ['Mut', 'Klarheit', 'Kommunikation', 'Beruhigung'],
      intentions: ['Mut', 'Klarheit-sprechen', 'Beruhigung', 'Stressabbau'],
      emoji: '🌊',
      displayColor: Color(0xFF4FC3F7),
      fakes:
          'Kräftig blauer „Aquamarin“ ist oft blauer Topas oder gefärbtes '
          'Glas. Natürliche Steine sind meist zart blaugrün.',
      wiki: 'Aquamarin',
      careNote:
          'Hart und unempfindlich. Sehr lange Sonne kann die Farbe schwächen.',
      howToUse:
          'Vor einem Vortrag am Hals tragen oder beim Schreiben auf den Tisch '
          'legen.',
      birthMonths: [3],
      zodiac: ['Fische', 'Wassermann', 'Waage'],
      lifePathNumber: 2),

  CrystalEntry(
      name: 'Smaragd',
      nameEn: 'Emerald',
      formula: 'Be₃Al₂Si₆O₁₈',
      hardness: '7.5-8',
      colors: ['Tiefgrün'],
      crystalSystem: 'Hexagonal',
      origins: ['Kolumbien', 'Sambia', 'Brasilien'],
      spiritualEffect:
          'Stein der Wahrheit und treuen Liebe. Öffnet das Herzchakra weit.',
      chakra: 'Herz',
      element: 'Erde',
      tags: ['Liebe', 'Wahrheit', 'Treue', 'Heilung'],
      intentions: ['Bindung', 'Treue', 'Herzheilung', 'Wahrheit'],
      emoji: '💚',
      displayColor: Color(0xFF1B5E20),
      cleansing: _trocken,
      fakes:
          'Ein großer, völlig reiner Smaragd für wenig Geld ist Glas oder '
          'gezüchtet. Feine Einschlüsse gehören dazu.',
      wiki: 'Smaragd',
      careNote:
          'Viele Smaragde sind mit Öl gefüllt, damit Risse weniger auffallen. '
          'Kein Ultraschall, kein heißes Wasser, keine Seife.',
      howToUse:
          'Als Schmuck tragen oder in der Hand halten, wenn du über eine '
          'Beziehung nachdenkst.',
      birthMonths: [5],
      zodiac: ['Stier', 'Krebs', 'Waage'],
      lifePathNumber: 4),

  CrystalEntry(
      name: 'Saphir',
      nameEn: 'Sapphire',
      formula: 'Al₂O₃',
      hardness: '9',
      colors: ['Tiefblau', 'auch Rosa/Gelb/Grün'],
      crystalSystem: 'Trigonal',
      origins: ['Sri Lanka', 'Burma', 'Thailand', 'Madagaskar'],
      spiritualEffect:
          'Stein der Weisheit und himmlischen Wahrheit. Beruhigt geistige Verwirrung.',
      chakra: 'Stirn',
      element: 'Luft',
      tags: ['Weisheit', 'Wahrheit', 'Loyalität', 'Klarheit'],
      intentions: ['Weisheit', 'Konzentration', 'Loyalität', 'Klarheit'],
      emoji: '🔵',
      displayColor: Color(0xFF0549B4),
      fakes:
          'Die meisten Saphire im Handel sind zur Farbverbesserung erhitzt. '
          'Gezüchtete Steine erkennt sicher nur ein Labor.',
      wiki: 'Saphir',
      careNote:
          'Nach dem Diamanten der härteste Edelstein. Getrennt lagern, er '
          'zerkratzt andere Steine.',
      howToUse: 'Vor einer Prüfung am Hals tragen oder vor dich legen.',
      birthMonths: [9],
      zodiac: ['Jungfrau', 'Waage', 'Schütze'],
      lifePathNumber: 9),

  CrystalEntry(
      name: 'Rubin',
      nameEn: 'Ruby',
      formula: 'Al₂O₃ + Cr',
      hardness: '9',
      colors: ['Tiefrot', 'Blutrot'],
      crystalSystem: 'Trigonal',
      origins: ['Burma', 'Thailand', 'Madagaskar'],
      spiritualEffect:
          'Stein der Leidenschaft und Lebenskraft. Aktiviert Herz und Wurzel zugleich.',
      chakra: 'Wurzel',
      element: 'Feuer',
      tags: ['Leidenschaft', 'Mut', 'Liebe', 'Lebenskraft'],
      intentions: ['Leidenschaft', 'Mut', 'Liebe', 'Vitalität'],
      emoji: '❤️',
      displayColor: Color(0xFFC62828),
      fakes:
          'Günstige große Rubine sind oft mit Bleiglas gefüllt oder '
          'gezüchtet. Bei teuren Stücken gehört ein Prüfbericht dazu.',
      wiki: 'Rubin',
      careNote:
          'Sehr hart. Rubine mit glasgefüllten Rissen vertragen weder Säure '
          'noch Hitze.',
      howToUse:
          'Als Schmuck bei matter Stimmung. Vor wichtigen Auftritten tragen.',
      birthMonths: [7],
      zodiac: ['Löwe', 'Krebs', 'Schütze'],
      lifePathNumber: 3),

  CrystalEntry(
      name: 'Topas',
      nameEn: 'Topaz',
      formula: 'Al₂SiO₄(F,OH)₂',
      hardness: '8',
      colors: ['Gold', 'Blau', 'Klar', 'Pink'],
      crystalSystem: 'Orthorhombisch',
      origins: ['Brasilien', 'Russland', 'Pakistan'],
      spiritualEffect:
          'Stein der Klarheit und des Überflusses. Schärft Manifestations-Kraft.',
      chakra: 'Solarplexus',
      element: 'Feuer',
      tags: ['Klarheit', 'Manifestation', 'Selbstvertrauen', 'Wohlstand'],
      intentions: ['Manifestation', 'Klarheit', 'Wohlstand', 'Selbstvertrauen'],
      emoji: '💎',
      displayColor: Color(0xFFFFB300),
      fakes:
          'Blauer Topas ist fast immer bestrahlter und erhitzter farbloser '
          'Topas. „Rauchtopas“ ist Rauchquarz.',
      wiki: 'Topas',
      careNote:
          'Hart, aber in eine Richtung leicht spaltbar. Vor Stößen und '
          'Temperatursprüngen schützen.',
      howToUse: 'Beim Planen in die Hand nehmen oder auf den Schreibtisch legen.',
      birthMonths: [11],
      zodiac: ['Schütze', 'Löwe', 'Skorpion'],
      lifePathNumber: 3),

  CrystalEntry(
      name: 'Schwarzer Turmalin',
      nameEn: 'Black Tourmaline',
      formula: 'NaFe₃Al₆(BO₃)₃Si₆O₁₈(OH)₄',
      hardness: '7-7.5',
      colors: ['Schwarz'],
      crystalSystem: 'Trigonal',
      origins: ['Brasilien', 'Sri Lanka', 'USA'],
      spiritualEffect: 'Gilt als der klassische Schutzstein. Er steht für klare Grenzen.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Schutz', 'Erdung', 'Elektrosmog', 'Reinigung'],
      intentions: ['Schutz', 'Energiereinigung', 'Erdung'],
      emoji: '🛡️',
      displayColor: Color(0xFF1B1B1B),
      fakes:
          'Echte Kristalle haben Längsrillen und einen dreieckig gerundeten '
          'Querschnitt. Glatte, schwarze Stäbe sind oft Glas oder Obsidian.',
      wiki: 'Schörl (Mineral)',
      careNote:
          'Spröde, die Längsrillen brechen leicht aus. Nur kurz abspülen, '
          'nicht einweichen.',
      howToUse: 'Am Eingang der Wohnung aufstellen oder bei dir tragen.',
      birthMonths: [10],
      zodiac: ['Steinbock', 'Skorpion', 'Stier'],
      lifePathNumber: 4),

  CrystalEntry(
      name: 'Pyrit',
      nameEn: 'Pyrite',
      formula: 'FeS₂',
      hardness: '6-6.5',
      colors: ['Messinggelb', 'Goldglänzend'],
      crystalSystem: 'Kubisch',
      origins: ['Peru', 'Spanien', 'Russland'],
      spiritualEffect:
          'Stein der Manifestation und des Wohlstands. Aktiviert die Solarplexus-Power.',
      chakra: 'Solarplexus',
      element: 'Feuer',
      tags: ['Wohlstand', 'Manifestation', 'Selbstvertrauen', 'Aktion'],
      intentions: [
        'Wohlstand',
        'Geld-Manifestation',
        'Selbstvertrauen',
        'Action-Modus',
      ],
      emoji: '🪙',
      displayColor: Color(0xFFFFB300),
      cleansing: _trocken,
      fakes:
          'Pyrit heißt auch Katzengold. Gold ist weich und lässt sich '
          'drücken, Pyrit ist hart und spröde.',
      wiki: 'Pyrit',
      careNote:
          'Feuchtigkeit lässt ihn zerfallen, dabei entsteht Säure. Trocken '
          'lagern und nicht neben andere Steine auf Papier legen.',
      howToUse:
          'Auf den Schreibtisch legen. In der Geldbörse nur in einem Tuch, er '
          'zerkratzt sonst alles.',
      birthMonths: [5],
      zodiac: ['Löwe', 'Widder', 'Steinbock'],
      lifePathNumber: 8),

  CrystalEntry(
      name: 'Selenit',
      nameEn: 'Selenite',
      formula: 'CaSO₄·2H₂O',
      hardness: '2',
      colors: ['Weiss', 'Klar-weiß schimmernd'],
      crystalSystem: 'Monoklin',
      origins: ['Marokko', 'Mexiko', 'USA'],
      spiritualEffect:
          'Gilt in der Steinkunde als reinigender Stein, auf dem andere '
          'Steine ruhen dürfen.',
      chakra: 'Krone',
      element: 'Äther',
      tags: ['Reinigung', 'Selbstreinigend', 'Aura', 'Hohe Schwingung'],
      intentions: [
        'Spiritualität',
        'Reinigung',
        'Aura-Klärung',
        'Meditation',
        'Engel-Verbindung',
      ],
      emoji: '✨',
      displayColor: Color(0xFFF5F5F5),
      cleansing: _trocken,
      fakes:
          'Die weißen, seidig glänzenden Stäbe aus Marokko sind Fasergips. '
          'Echter Selenit im engeren Sinn ist durchsichtig und in Tafeln '
          'gewachsen.',
      wiki: 'Gips',
      careNote:
          'Eine Form von Gips und so weich, dass ihn der Fingernagel ritzt. '
          'Wasser löst ihn langsam auf.',
      howToUse: 'Andere Steine darauflegen oder im Raum aufstellen.',
      birthMonths: [6],
      zodiac: ['Krebs', 'Stier', 'Steinbock'],
      lifePathNumber: 7),

  CrystalEntry(
      name: 'Apatit',
      nameEn: 'Apatite',
      formula: 'Ca₅(PO₄)₃(F,Cl,OH)',
      hardness: '5',
      colors: ['Blau', 'Grün', 'Gelb'],
      crystalSystem: 'Hexagonal',
      origins: ['Brasilien', 'Madagaskar', 'Mexiko'],
      spiritualEffect:
          'Gilt als Stein der Motivation. Er steht für eigene Ideen und '
          'klaren Ausdruck.',
      chakra: 'Hals',
      element: 'Luft',
      tags: ['Motivation', 'Inspiration', 'Disziplin', 'Selbstausdruck'],
      intentions: [
        'Kreativität',
        'Motivation',
        'Selbstausdruck',
        'Inspiration',
      ],
      emoji: '🟦',
      displayColor: Color(0xFF1EDCF4),
      cleansing: _trocken,
      fakes:
          'Neonblauer Apatit wird mit dem viel teureren Paraíba-Turmalin '
          'verwechselt. Apatit lässt sich mit einem Messer ritzen.',
      wiki: 'Apatit',
      careNote:
          'Weicher als Glas und empfindlich gegen Säure. Einzeln aufbewahren.',
      howToUse: 'Bei einer kreativen Blockade in die Hand nehmen.',
      birthMonths: [],
      zodiac: ['Zwillinge', 'Wassermann'],
      lifePathNumber: 5),

  CrystalEntry(
      name: 'Sodalith',
      nameEn: 'Sodalite',
      formula: 'Na₈(Al₆Si₆O₂₄)Cl₂',
      hardness: '5.5-6',
      colors: ['Tiefblau mit weiß'],
      crystalSystem: 'Kubisch',
      origins: ['Brasilien', 'Kanada', 'Russland'],
      spiritualEffect:
          'Stein der Logik und Wahrheit. Beruhigt aufgeregten Geist, schärft Analyse.',
      chakra: 'Hals',
      element: 'Luft',
      tags: ['Logik', 'Wahrheit', 'Beruhigung', 'Konzentration'],
      intentions: [
        'Konzentration',
        'Logisches Denken',
        'Wahrheit',
        'Beruhigung',
      ],
      emoji: '🔷',
      displayColor: Color(0xFF1565C0),
      cleansing: _trocken,
      fakes:
          'Wird oft als Lapislazuli verkauft. Sodalith hat weiße Adern und '
          'keine goldenen Pyritpunkte.',
      wiki: 'Sodalith',
      careNote: 'Nicht in Säure oder Salzwasser legen. Sonst pflegeleicht.',
      howToUse:
          'Beim Lernen auf den Schreibtisch. Bei Argumenten am Hals tragen.',
      birthMonths: [],
      zodiac: ['Schütze', 'Jungfrau'],
      lifePathNumber: 9),

  CrystalEntry(
      name: 'Fluorit',
      nameEn: 'Fluorite',
      formula: 'CaF₂',
      hardness: '4',
      colors: ['Lila', 'Grün', 'Blau', 'Klar', 'Regenbogen'],
      crystalSystem: 'Kubisch',
      origins: ['China', 'Mexiko', 'England', 'Deutschland'],
      spiritualEffect:
          'Mental-Klärer. Fördert Konzentration, Lernen, mentale Ordnung.',
      chakra: 'Stirn',
      element: 'Luft',
      tags: ['Konzentration', 'Lernen', 'Klarheit', 'Mental'],
      intentions: ['Konzentration', 'Lernen', 'Prüfungen', 'Mental-Klarheit'],
      emoji: '💠',
      displayColor: Color(0xFF9575CD),
      cleansing: _trocken,
      fakes:
          'Gefärbtes Glas ist härter und leichter. Fluorit lässt sich mit '
          'einem Messer ritzen und leuchtet oft unter UV-Licht.',
      wiki: 'Fluorit',
      careNote:
          'Weich und in vier Richtungen spaltbar. Nicht fallen lassen, nicht '
          'mit härteren Steinen zusammen lagern, kein Salzwasser.',
      howToUse: 'Auf den Lerntisch legen oder zur Prüfung mitnehmen.',
      birthMonths: [],
      zodiac: ['Fische', 'Steinbock', 'Wassermann'],
      lifePathNumber: 7),

  CrystalEntry(
      name: 'Chrysokoll',
      nameEn: 'Chrysocolla',
      formula: '(Cu,Al)₂H₂Si₂O₅(OH)₄·nH₂O',
      hardness: '2-4',
      colors: ['Türkisblau', 'Blaugrün'],
      crystalSystem: 'Amorph',
      origins: ['Israel', 'Peru', 'Kongo'],
      spiritualEffect:
          'Stein des weiblichen Ausdrucks und der Friedensstifterin. Vermittelt zwischen Herz und Hals.',
      chakra: 'Hals',
      element: 'Wasser',
      tags: ['Weiblich', 'Ausdruck', 'Friede', 'Kommunikation'],
      intentions: [
        'Friedensstiftung',
        'Weiblicher Ausdruck',
        'Diplomatie',
        'Sanftheit',
      ],
      emoji: '🩵',
      displayColor: Color(0xFF4CE8FC),
      cleansing: _trocken,
      fakes:
          'Fester, schleifbarer Chrysokoll ist meist mit Quarz durchwachsen. '
          'Sehr billige Ketten sind oft gefärbter Achat.',
      wiki: 'Chrysokoll',
      careNote:
          'Sehr weich und saugfähig. Kein Wasser, kein Öl. Enthält Kupfer, '
          'also nicht für Trinkwasser.',
      howToUse: 'Zu einem schwierigen Gespräch mitnehmen.',
      birthMonths: [],
      zodiac: ['Stier', 'Zwillinge', 'Jungfrau']),

  CrystalEntry(
      name: 'Schungit',
      nameEn: 'Shungite',
      formula: 'überwiegend C (Kohlenstoff)',
      hardness: '3.5-4',
      colors: ['Tiefschwarz'],
      crystalSystem: 'Amorph',
      origins: ['Russland (Karelien)'],
      spiritualEffect:
          'Ein Gestein, das überwiegend aus Kohlenstoff besteht. Nur Spuren '
          'davon sind Fullerene wie C60. Viele legen ihn neben Geräte, weil '
          'er vor Strahlung schützen soll. Dafür gibt es keinen Nachweis.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Elektrosmog', 'Schutz', 'Reinigung', 'Aura'],
      intentions: ['Aura-Reinigung', 'Erdung', 'Schutz'],
      emoji: '🪨',
      displayColor: Color(0xFF1B1B1B),
      cleansing: _trocken,
      fakes:
          'Edel-Schungit ist sehr leicht, glänzt fast metallisch und leitet '
          'Strom. Polierte schwarze Würfel aus anderem Gestein tun das nicht.',
      wiki: 'Schungit',
      careNote:
          'Roher Stein färbt schwarz ab. Auf einen Untersetzer legen und '
          'trocken abwischen.',
      howToUse: 'Auf den Schreibtisch oder an einen ruhigen Platz legen.',
      birthMonths: [],
      zodiac: ['Steinbock', 'Skorpion']),

  CrystalEntry(
      name: 'Amazonit',
      nameEn: 'Amazonite',
      formula: 'KAlSi₃O₈',
      hardness: '6-6.5',
      colors: ['Türkisgrün', 'Grünblau'],
      crystalSystem: 'Triklin',
      origins: ['Brasilien', 'Russland', 'USA'],
      spiritualEffect:
          'Stein der Hoffnung und der eigenen Wahrheit. Glättet Stress.',
      chakra: 'Hals',
      element: 'Wasser',
      tags: ['Hoffnung', 'Wahrheit', 'Stress', 'Mut'],
      intentions: ['Stressabbau', 'Hoffnung', 'Mut-zur-Wahrheit', 'Sanftheit'],
      emoji: '🟢',
      displayColor: Color(0xFF66BB6A),
      fakes:
          'Gefärbter Quarzit ist gleichmäßig grün. Amazonit hat fast immer '
          'feine weiße Streifen.',
      wiki: 'Amazonit',
      careNote:
          'Vor Stößen schützen, er spaltet leicht. Nicht in heißes Wasser '
          'legen.',
      howToUse:
          'Vor einem schwierigen Gespräch in die Hand nehmen oder am Hals '
          'tragen.',
      birthMonths: [],
      zodiac: ['Jungfrau']),

  CrystalEntry(
      name: 'Howlith',
      nameEn: 'Howlite',
      formula: 'Ca₂B₅SiO₉(OH)₅',
      hardness: '3.5',
      colors: ['Weiß mit grauen Adern'],
      crystalSystem: 'Monoklin',
      origins: ['Kanada', 'USA'],
      spiritualEffect: 'Geduldsstein. Beruhigt Wut und impulsive Reaktionen.',
      chakra: 'Krone',
      element: 'Luft',
      tags: ['Geduld', 'Beruhigung', 'Wut-Mildernd', 'Schlaf'],
      intentions: ['Geduld', 'Wut-Beruhigung', 'Schlaf', 'Beruhigung'],
      emoji: '⚪',
      displayColor: Color(0xFFEEEEEE),
      cleansing: _trocken,
      fakes:
          'Was als Howlith verkauft wird, ist oft Magnesit. Blau gefärbt '
          'dient beides als Nachahmung von Türkis.',
      wiki: 'Howlith',
      careNote: 'Porös und weich. Kein Öl, kein Parfüm, nicht einweichen.',
      howToUse: 'In die Hand nehmen, wenn du merkst, dass du gleich laut wirst.',
      birthMonths: [],
      zodiac: ['Zwillinge', 'Krebs']),

  // ── WEITERE HEILSTEINE (Vol. 2) ────────────────────────────────────────
  CrystalEntry(
      name: 'Prehnit',
      nameEn: 'Prehnite',
      formula: 'Ca₂Al₂Si₃O₁₀(OH)₂',
      hardness: '6-6.5',
      colors: ['Hellgrün', 'Gelbgrün'],
      crystalSystem: 'Orthorhombisch',
      origins: ['Südafrika', 'Australien'],
      spiritualEffect: 'Gilt als Stein des Loslassens.',
      chakra: 'Herz',
      element: 'Erde',
      tags: ['Loslassen', 'Heilung', 'Heiler-Stein'],
      intentions: ['Loslassen', 'Heilung', 'Selbst-Heilung'],
      emoji: '🌿',
      displayColor: Color(0xFFC5E1A5),
      cleansing: _trocken,
      fakes:
          'Wird mit Jade oder Chrysopras verwechselt. Prehnit ist '
          'durchscheinend, meist gelbgrün und wirkt innen wie leicht neblig.',
      wiki: 'Prehnit',
      careNote:
          'Verträgt keine Säure und keine Hitze. Kurz feucht abwischen genügt.',
      howToUse: 'In der Hand halten, wenn du etwas abgeben möchtest.',
      birthMonths: [],
      zodiac: ['Waage'],
      lifePathNumber: 6),

  CrystalEntry(
      name: 'Larimar',
      nameEn: 'Larimar',
      formula: 'NaCa₂Si₃O₈(OH)',
      hardness: '4.5-5',
      colors: ['Himmelblau', 'Türkis mit weißen Linien'],
      crystalSystem: 'Triklin',
      origins: ['Dominikanische Republik'],
      spiritualEffect: 'Gilt als Stein der Gelassenheit.',
      chakra: 'Hals',
      element: 'Wasser',
      tags: ['Sanftheit', 'Beruhigung', 'Atlantisch', 'Heilung'],
      intentions: ['Beruhigung', 'Sanftheit', 'Männlich-Weiblich-Balance'],
      emoji: '🪸',
      displayColor: Color(0xFF80DEEA),
      cleansing: _trocken,
      fakes:
          'Es gibt Nachahmungen aus Glas und Porzellan. Echter Larimar kommt '
          'nur aus der Dominikanischen Republik und hat ein unregelmäßiges, '
          'wolkiges Muster.',
      wiki: 'Larimar',
      careNote:
          'Bleicht in starker Sonne aus und ist empfindlich gegen Stöße und '
          'Chlor. Vor dem Schwimmen ablegen.',
      howToUse:
          'Am Hals tragen oder in der Hand halten, wenn ein Streit hitzig '
          'wird.',
      birthMonths: [],
      zodiac: ['Wassermann', 'Fische']),

  CrystalEntry(
      name: 'Kunzit',
      nameEn: 'Kunzite',
      formula: 'LiAlSi₂O₆',
      hardness: '6.5-7',
      colors: ['Hellrosa', 'Lila-rosa'],
      crystalSystem: 'Monoklin',
      origins: ['Afghanistan', 'Madagaskar', 'Brasilien'],
      spiritualEffect:
          'Stein der göttlichen Liebe und Hingabe. Sehr sanft, öffnet das Herz weit.',
      chakra: 'Herz',
      element: 'Wasser',
      tags: ['Liebe', 'Hingabe', 'Sanftheit', 'Spirituell'],
      intentions: ['Selbstliebe', 'Göttliche-Liebe', 'Hingabe', 'Sanftheit'],
      emoji: '🌺',
      displayColor: Color(0xFFF8BBD0),
      fakes:
          'Rosa Glas ist wärmer in der Hand. Kunzit zeigt beim Drehen zwei '
          'verschieden starke Farbtöne.',
      wiki: 'Kunzit',
      careNote:
          'Verliert in der Sonne seine Farbe und spaltet leicht. Am besten '
          'abends tragen und dunkel lagern.',
      howToUse: 'Als Anhänger tragen oder auf die Brust legen.',
      birthMonths: [],
      zodiac: ['Stier', 'Löwe', 'Skorpion']),

  CrystalEntry(
      name: 'Charoit',
      nameEn: 'Charoite',
      formula: '(K,Na)₅Ca₈Si₁₈O₄₆(OH,F)·H₂O',
      hardness: '5-6',
      colors: ['Lila-violett mit Maserung'],
      crystalSystem: 'Monoklin',
      origins: ['Russland (Sibirien)'],
      spiritualEffect:
          'Stein der Transformation. Hilft bei tiefer Lebenswende.',
      chakra: 'Krone',
      element: 'Äther',
      tags: ['Transformation', 'Wandel', 'Wende', 'Mut'],
      intentions: [
        'Spiritualität',
        'Transformation',
        'Lebenswende',
        'Mut-zur-Veränderung',
      ],
      emoji: '🟣',
      displayColor: Color(0xFF871AB5),
      cleansing: _trocken,
      fakes:
          'Echter Charoit hat wirbelnde, faserige Muster. Er kommt nur aus '
          'einem Gebiet in Sibirien, billige Massenware ist meist gefärbt.',
      wiki: 'Charoit',
      careNote: 'Feucht abwischen genügt. Nicht in Säure oder Ultraschall geben.',
      howToUse: 'In einer Zeit des Umbruchs bei dir tragen.',
      birthMonths: [],
      zodiac: ['Skorpion', 'Schütze']),

  CrystalEntry(
      name: 'Lepidolith',
      nameEn: 'Lepidolite',
      formula: 'K(Li,Al)₃(Si,Al)₄O₁₀(F,OH)₂',
      hardness: '2.5-3',
      colors: ['Lila', 'Hellrosa'],
      crystalSystem: 'Monoklin',
      origins: ['Brasilien', 'Madagaskar', 'USA'],
      spiritualEffect:
          'Gilt in der Tradition als beruhigender Stein. Er ersetzt keine '
          'Behandlung.',
      chakra: 'Stirn',
      element: 'Luft',
      tags: ['Beruhigung', 'Angst', 'Ruhe', 'Schlaf'],
      intentions: ['Schlaf', 'Beruhigung'],
      emoji: '💜',
      displayColor: Color(0xFFE091EE),
      cleansing: _trocken,
      fakes:
          'Glitzernde rosa Stücke ohne blättrigen Bruch sind meist gefärbter '
          'Quarz.',
      wiki: 'Lepidolith',
      careNote:
          'Ein Glimmer, der in feinen Blättchen abblättert. Trocken halten '
          'und nicht reiben.',
      howToUse: 'Beim Meditieren vor dich legen oder neben das Bett stellen.',
      birthMonths: [],
      zodiac: ['Waage', 'Fische']),

  CrystalEntry(
      name: 'Apophyllit',
      nameEn: 'Apophyllite',
      formula: 'KCa₄Si₈O₂₀(F,OH)·8H₂O',
      hardness: '4.5-5',
      colors: ['Klar', 'Weiss', 'Grün'],
      crystalSystem: 'Tetragonal',
      origins: ['Indien'],
      spiritualEffect:
          'Engelsstein. Bringt das Krongebiet zum Strahlen, fördert Engelskontakt.',
      chakra: 'Krone',
      element: 'Äther',
      tags: ['Engel', 'Krongebiet', 'Hohe Schwingung', 'Reinheit'],
      intentions: [
        'Spiritualität',
        'Engelskontakt',
        'Höhere Schwingung',
        'Meditation',
        'Reinheit',
      ],
      emoji: '👼',
      displayColor: Color(0xFFE1F5FE),
      cleansing: _trocken,
      fakes:
          'Die Pyramiden werden mit Bergkristall verwechselt. Apophyllit hat '
          'eine perlmuttartig glänzende Fläche und ist viel weicher.',
      wiki: 'Apophyllitgruppe',
      careNote:
          'Enthält Wasser im Kristall und wird durch Hitze trüb. Spitzen '
          'brechen leicht ab.',
      howToUse: 'Auf den Platz stellen, an dem du meditierst oder betest.',
      birthMonths: [],
      zodiac: ['Waage', 'Zwillinge']),

  CrystalEntry(
      name: 'Karneol',
      nameEn: 'Carnelian',
      formula: 'SiO₂',
      hardness: '7',
      colors: ['Orange-rot', 'Orange', 'Rotorange', 'Rotbraun'],
      crystalSystem: 'Trigonal',
      origins: ['Brasilien', 'Indien', 'Madagaskar'],
      spiritualEffect:
          'Gilt als Stein der Lebenskraft. Er steht für Leidenschaft, '
          'Kreativität, Mut und Selbstvertrauen.',
      chakra: 'Sakral',
      element: 'Feuer',
      tags: ['Lebenskraft', 'Kreativität', 'Selbstvertrauen'],
      intentions: [
        'Kreativität',
        'Selbstvertrauen',
        'Sexualität',
        'Mut',
        'Energie',
        'Leidenschaft',
        'Vitalität',
      ],
      emoji: '🟠',
      displayColor: Color(0xFFFF6F00),
      fakes:
          'Viele kräftig rote Steine sind gefärbter oder gebrannter Achat. '
          'Gegen das Licht zeigt Achat Streifen, Karneol eher Wolken.',
      wiki: 'Karneol',
      careNote: 'Robust. Gefärbte Stücke nicht in Seifenlauge legen.',
      howToUse:
          'Zu Beginn einer kreativen Arbeit auf den Schreibtisch legen oder '
          'vor einem Auftritt bei dir tragen.',
      birthMonths: [7],
      zodiac: ['Stier', 'Krebs', 'Jungfrau', 'Löwe'],
      lifePathNumber: 5),

  CrystalEntry(
      name: 'Pietersit',
      nameEn: 'Pietersite',
      formula: 'SiO₂',
      hardness: '7',
      colors: ['Blaugrau-gold mit Schimmer'],
      crystalSystem: 'Trigonal',
      origins: ['Namibia', 'China'],
      spiritualEffect:
          'Tempest-Stone -- bringt Sturm der Veränderung in stehende Wasser.',
      chakra: 'Stirn',
      element: 'Luft',
      tags: ['Veränderung', 'Visionär', 'Mut'],
      intentions: ['Visionssuche', 'Mut-zur-Veränderung', 'Klarheit'],
      emoji: '🌪️',
      displayColor: Color(0xFF3F54CB),
      fakes:
          'Sieht aus wie zerbrochenes und neu verwachsenes Tigerauge. '
          'Parallele, ruhige Streifen sprechen für gewöhnliches Tigerauge.',
      wiki: 'Pietersit',
      careNote:
          'Unempfindlich. Vor dem Schleifen gilt wie beim Tigerauge: Staub '
          'meiden.',
      howToUse:
          'Vor einer großen Entscheidung in die Hand nehmen und in Ruhe '
          'nachdenken.',
      birthMonths: [],
      zodiac: ['Löwe', 'Schütze']),

  CrystalEntry(
      name: 'Moldavit',
      nameEn: 'Moldavite',
      formula: 'SiO₂-reiches Naturglas',
      hardness: '5.5-7',
      colors: ['Tiefgrün', 'Moosgrün'],
      crystalSystem: 'Amorph',
      origins: ['Tschechien (Böhmen, Mähren)', 'Lausitz'],
      spiritualEffect:
          'Grünes Naturglas. Es entstand vor rund 15 Millionen Jahren aus '
          'irdischem Gestein, als ein Meteorit das Nördlinger Ries schlug, '
          'und flog bis nach Böhmen. In der Steinkunde steht es für schnelle '
          'Wandlung.',
      chakra: 'Herz',
      element: 'Äther',
      tags: ['Beschleuniger', 'Transformation', 'Ausserirdisch', 'Intensiv'],
      intentions: [
        'Spirituelle Beschleunigung',
        'Tiefe Wandlung',
        'Sternen-Verbindung',
      ],
      emoji: '☄️',
      displayColor: Color(0xFF2E7D32),
      fakes:
          'Wird sehr oft aus Flaschenglas nachgegossen. Echte Stücke haben '
          'längliche Blasen und feine Schlieren, nie eine feucht glänzende, '
          'weiche Oberfläche. Kaufe nur mit Fundort.',
      wiki: 'Moldavit',
      careNote:
          'Ein Naturglas und spröde. Die feinen Rillen nicht bürsten, nur '
          'abspülen.',
      howToUse: 'In der Hand halten und an die lange Reise dieses Glases denken.',
      birthMonths: [],
      zodiac: ['Skorpion']),

  CrystalEntry(
      name: 'Azurit',
      nameEn: 'Azurite',
      formula: 'Cu₃(CO₃)₂(OH)₂',
      hardness: '3.5-4',
      colors: ['Tiefblau'],
      crystalSystem: 'Monoklin',
      origins: ['Marokko', 'Australien', 'Namibia'],
      spiritualEffect:
          'Stein der inneren Stimme. Schärft Intuition und drittes Auge.',
      chakra: 'Stirn',
      element: 'Luft',
      tags: ['Intuition', 'Drittes-Auge', 'Visionen'],
      intentions: ['Intuition', 'Visionen', 'Hellsicht', 'Klarheit'],
      emoji: '🔵',
      displayColor: Color(0xFF1A237E),
      cleansing: _trocken,
      fakes:
          'Kräftig blaue Ketten für wenig Geld sind meist gefärbt oder aus '
          'gepresstem Pulver. Azurit ist weich und wird leicht stumpf.',
      wiki: 'Azurit',
      careNote:
          'Enthält Kupfer und wird in Licht, Wärme und Feuchtigkeit mit der '
          'Zeit grün. Nicht in den Mund, nicht ins Trinkwasser, Staub meiden.',
      howToUse: 'Zur Meditation vor dich legen.',
      birthMonths: [],
      zodiac: ['Schütze', 'Wassermann']),

  CrystalEntry(
      name: 'Sugilith',
      nameEn: 'Sugilite',
      formula: 'KNa₂(Fe,Mn,Al)₂Li₃Si₁₂O₃₀',
      hardness: '6-6.5',
      colors: ['Tieflila', 'Violett'],
      crystalSystem: 'Hexagonal',
      origins: ['Südafrika', 'Japan'],
      spiritualEffect: 'Gilt als Schutzstein für feinfühlige Menschen.',
      chakra: 'Krone',
      element: 'Äther',
      tags: ['Schutz', 'Spirituell', 'Empath-Stein', 'Wahrheit'],
      intentions: ['Empath-Schutz', 'Spirituelle Wahrheit', 'Hohe Schwingung'],
      emoji: '💜',
      displayColor: Color(0xFF7316AC),
      cleansing: _trocken,
      fakes:
          'Selten und teuer. Billige violette Ketten sind meist gefärbter '
          'Jaspis oder Chalcedon.',
      wiki: 'Sugilith',
      careNote:
          'Feucht abwischen und trocknen. Hitze und scharfe Reiniger meiden.',
      howToUse: 'Als Anhänger tragen, wenn du viel unter Menschen bist.',
      birthMonths: [],
      zodiac: ['Jungfrau', 'Schütze']),

  CrystalEntry(
      name: 'Rhodonit',
      nameEn: 'Rhodonite',
      formula: '(Mn,Fe,Mg,Ca)SiO₃',
      hardness: '5.5-6.5',
      colors: ['Pink mit schwarzen Adern'],
      crystalSystem: 'Triklin',
      origins: ['Russland', 'Schweden', 'Australien'],
      spiritualEffect: 'Verzeihensstein. Hilft alte Wunden und Groll zu lösen.',
      chakra: 'Herz',
      element: 'Erde',
      tags: ['Verzeihen', 'Heilung', 'Trauma', 'Liebe'],
      intentions: ['Verzeihen', 'Herzheilung', 'Versöhnung'],
      emoji: '💗',
      displayColor: Color(0xFFE91E63),
      cleansing: _trocken,
      fakes:
          'Wird mit Rhodochrosit verwechselt. Rhodonit hat schwarze Adern, '
          'Rhodochrosit helle Bänder.',
      wiki: 'Rhodonit',
      careNote:
          'Nicht in Säure legen. An der Luft kann er mit den Jahren dunkler '
          'werden.',
      howToUse: 'Vor einem versöhnenden Gespräch in die Hand nehmen.',
      birthMonths: [],
      zodiac: ['Stier', 'Krebs']),

  CrystalEntry(
      name: 'Rhodochrosit',
      nameEn: 'Rhodochrosite',
      formula: 'MnCO₃',
      hardness: '3.5-4',
      colors: ['Pink-rosa mit weißen Bändern'],
      crystalSystem: 'Trigonal',
      origins: ['Argentinien', 'Peru', 'USA'],
      spiritualEffect:
          'Gilt als Stein des inneren Kindes. Er steht für Freundlichkeit mit '
          'sich selbst.',
      chakra: 'Herz',
      element: 'Wasser',
      tags: ['Inneres-Kind', 'Heilung', 'Liebe', 'Selbstwert'],
      intentions: ['Inneres-Kind-Arbeit', 'Selbstwert', 'Emotionale Heilung'],
      emoji: '🌷',
      displayColor: Color(0xFFEC407A),
      cleansing: _trocken,
      fakes:
          'Rosa Glas hat keine Bänder. Echte Scheiben zeigen rosa und weiße '
          'Ringe wie ein Baumstamm.',
      wiki: 'Rhodochrosit',
      careNote:
          'Ein weicher Karbonatstein. Säure, Schweiß und heißes Wasser '
          'greifen ihn an.',
      howToUse: 'Bei einer Übung zum inneren Kind auf die Brust legen.',
      birthMonths: [],
      zodiac: ['Löwe', 'Skorpion']),

  CrystalEntry(
      name: 'Heliotrop',
      nameEn: 'Bloodstone',
      formula: 'SiO₂ + Eisenoxid',
      hardness: '6.5-7',
      colors: ['Dunkelgrün mit roten Punkten'],
      crystalSystem: 'Trigonal',
      origins: ['Indien', 'Australien'],
      spiritualEffect: 'Stein der Krieger. Mut, Vitalität, Schutz im Kampf.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Mut', 'Krieger', 'Vitalität', 'Schutz'],
      intentions: ['Mut', 'Schutz', 'Vitalität', 'Selbstbehauptung'],
      emoji: '🩸',
      displayColor: Color(0xFF2E7D32),
      fakes:
          'Echter Heliotrop ist dunkelgrün mit unregelmäßigen roten Punkten. '
          'Sind alle Punkte gleich groß und rund, ist Farbe im Spiel.',
      wiki: 'Heliotrop (Mineral)',
      careNote:
          'Unempfindlich. Nur bei gefärbten Stücken scharfe Reiniger meiden.',
      howToUse: 'Bei dir tragen, wenn du für dich einstehen willst.',
      birthMonths: [3],
      zodiac: ['Widder', 'Steinbock', 'Fische']),

  CrystalEntry(
      name: 'Jaspis (Roter)',
      nameEn: 'Red Jasper',
      formula: 'SiO₂',
      hardness: '7',
      colors: ['Rot', 'Rotbraun'],
      crystalSystem: 'Trigonal',
      origins: ['Brasilien', 'Indien', 'Madagaskar'],
      spiritualEffect: 'Gilt als Stein der Erdung und Beständigkeit.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Erdung', 'Stabilität', 'Wurzel', 'Vitalität'],
      intentions: ['Erdung', 'Stabilität', 'Stresstoleranz'],
      emoji: '🟥',
      displayColor: Color(0xFFC62828),
      fakes:
          'Sehr gleichmäßig knallrote Steine sind oft gefärbter Magnesit. Der '
          'ist weicher und saugt Wasser auf.',
      wiki: 'Jaspis',
      careNote: 'Robust und für den Alltag gemacht.',
      howToUse: 'In die Hosentasche stecken oder beim Gehen in der Hand halten.',
      birthMonths: [],
      zodiac: ['Widder', 'Stier']),

  CrystalEntry(
      name: 'Jaspis (Ozean)',
      nameEn: 'Ocean Jasper',
      formula: 'SiO₂',
      hardness: '7',
      colors: ['Grün-blau-weiß-rosa Punkte'],
      crystalSystem: 'Trigonal',
      origins: ['Madagaskar'],
      spiritualEffect:
          'Gilt als Stein der Freude. Seine runden Muster erinnern an einen '
          'Strand.',
      chakra: 'Herz',
      element: 'Wasser',
      tags: ['Freude', 'Heilung', 'Sanft', 'Strand'],
      intentions: ['Freude', 'Stressabbau', 'Sanftheit', 'Heilung'],
      emoji: '🏖️',
      displayColor: Color(0xFFB2DFDB),
      fakes:
          'Kommt aus Madagaskar. Typisch sind kleine runde Augen. '
          'Aufgedruckte Muster wiederholen sich.',
      wiki: 'Jaspis',
      careNote:
          'Robust. In Hohlräumen mit kleinen Kristallen sammelt sich Staub, '
          'den ein weicher Pinsel löst.',
      howToUse: 'Beim Lesen oder Ausruhen in der Hand halten.',
      birthMonths: [],
      zodiac: ['Krebs', 'Fische']),

  CrystalEntry(
      name: 'Unakit',
      nameEn: 'Unakite',
      formula: 'Gestein aus Feldspat, Epidot und Quarz',
      hardness: '6-7',
      colors: ['Grün mit rosa Flecken'],
      crystalSystem: 'Verschieden',
      origins: ['USA', 'Südafrika'],
      spiritualEffect: 'Beziehungs-Stein. Bringt Herzqualität ins Tun.',
      chakra: 'Herz',
      element: 'Erde',
      tags: ['Beziehung', 'Herz', 'Wachstum'],
      intentions: ['Beziehungs-Harmonie', 'Herz-Wachstum', 'Geduld'],
      emoji: '🌷',
      displayColor: Color(0xFF9CCC65),
      fakes:
          'Ein Gestein aus rosa Feldspat, grünem Epidot und Quarz. Fehlt eine '
          'der drei Farben, ist es etwas anderes.',
      wiki: 'Unakit',
      careNote: 'Robust. Poliert genügt ein feuchtes Tuch.',
      howToUse: 'Als Paar zwei Steine nehmen, für jeden einen.',
      birthMonths: [],
      zodiac: ['Skorpion']),

  CrystalEntry(
      name: 'Diamant',
      nameEn: 'Diamond',
      formula: 'C',
      hardness: '10',
      colors: ['Klar', 'Champagner', 'Pink', 'Blau (selten)'],
      crystalSystem: 'Kubisch',
      origins: ['Südafrika', 'Russland', 'Australien', 'Kanada'],
      spiritualEffect:
          'Gilt als Stein der Klarheit und der Unbesiegbarkeit.',
      chakra: 'Krone',
      element: 'Äther',
      tags: ['Klarheit', 'Unbesiegbarkeit', 'Verstärker', 'Reinheit'],
      intentions: [
        'Maximale Klarheit',
        'Unbesiegbarkeit',
        'Hohe Schwingung',
        'Manifestation',
      ],
      emoji: '💎',
      displayColor: Color(0xFFE0E0E0),
      fakes:
          'Zirkonia ist viel schwerer, Moissanit zeigt mehr buntes Feuer. Im '
          'Labor gezüchtete Diamanten sind echte Diamanten und müssen so '
          'benannt werden.',
      wiki: 'Diamant',
      careNote:
          'Zieht Fett an und wird dadurch matt. Mit warmem Wasser, Seife und '
          'weicher Bürste reinigen. Trotz seiner Härte kann er bei einem '
          'Schlag spalten.',
      howToUse: 'Als Schmuck tragen.',
      birthMonths: [4],
      zodiac: ['Widder', 'Stier', 'Löwe']),

  CrystalEntry(
      name: 'Bernstein',
      nameEn: 'Amber',
      formula: 'Fossiles Baumharz',
      hardness: '2-2.5',
      colors: ['Gold', 'Honigfarben', 'Kirsche'],
      crystalSystem: 'Amorph',
      origins: ['Baltikum', 'Dominikanische Republik', 'Russland'],
      spiritualEffect:
          'Gilt als Stein der Sonne. Er ist versteinertes Baumharz und viele '
          'Millionen Jahre alt.',
      chakra: 'Solarplexus',
      element: 'Feuer',
      tags: ['Lebensfreude', 'Sonne', 'Schutz', 'Wachstum'],
      intentions: ['Lebensfreude', 'Lichtstimmung', 'Energie'],
      emoji: '🍯',
      displayColor: Color(0xFFFFAB00),
      cleansing: _trocken,
      fakes:
          'Bernstein schwimmt in stark gesalzenem Wasser, Glas und die '
          'meisten Kunststoffe gehen unter. Junges Harz, Kopal genannt, wird '
          'bei etwas Alkohol klebrig.',
      wiki: 'Bernstein',
      careNote:
          'Weich und brennbar. Alkohol, Parfüm, Haarspray und Hitze machen '
          'ihn trüb.',
      howToUse:
          'Als Schmuck für Erwachsene tragen. Babys und kleine Kinder sollen '
          'keine Bernsteinkette tragen, sie können sich daran strangulieren '
          'oder verschlucken.',
      birthMonths: [],
      zodiac: ['Löwe', 'Wassermann', 'Jungfrau']),

  CrystalEntry(
      name: 'Aragonit',
      nameEn: 'Aragonite',
      formula: 'CaCO₃',
      hardness: '3.5-4',
      colors: ['Braun', 'Hellbraun', 'Sand', 'Braun-orange Sterne-Form'],
      crystalSystem: 'Orthorhombisch',
      origins: ['Spanien', 'Marokko'],
      spiritualEffect:
          'Gilt als Stein der Geduld. Als Stern gewachsen steht er auch für '
          'Bewusstheit über das eigene Tun.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Geduld', 'Erdung', 'Ruhe'],
      intentions: [
        'Geduld',
        'Stresstoleranz',
        'Erdung',
        'Bewusstheit',
        'Reife',
      ],
      emoji: '🟫',
      displayColor: Color(0xFF8D6E63),
      cleansing: _trocken,
      fakes:
          'Wird mit Calcit verwechselt, der denselben Stoff in anderer Form '
          'enthält. Bunt leuchtende Aragonitstufen sind gefärbt.',
      wiki: 'Aragonit',
      careNote:
          'Aus Kalk und damit empfindlich gegen Säure und Wasser. '
          'Sternförmige Stufen sind zerbrechlich, nur mit dem Pinsel '
          'entstauben.',
      howToUse:
          'Bei Hetze in die Hand nehmen. Einen Aragonit-Stern stellst du auf '
          'den Schreibtisch.',
      birthMonths: [],
      zodiac: ['Steinbock']),

  CrystalEntry(
      name: 'Calcit (Honig)',
      nameEn: 'Honey Calcite',
      formula: 'CaCO₃',
      hardness: '3',
      colors: ['Honiggelb', 'Goldorange'],
      crystalSystem: 'Trigonal',
      origins: ['Mexiko', 'Brasilien'],
      spiritualEffect:
          'Stein der süßen Lebenskraft. Aktiviert Solarplexus auf sanfte Art.',
      chakra: 'Solarplexus',
      element: 'Feuer',
      tags: ['Lebenskraft', 'Sanftheit', 'Solarplexus', 'Selbstvertrauen'],
      intentions: ['Selbstvertrauen', 'Sanfte Aktivierung', 'Lebenskraft'],
      emoji: '🍯',
      displayColor: Color(0xFFFFA000),
      cleansing: _trocken,
      fakes:
          'Honiggelber Calcit wird auch als „Honigonyx“ verkauft. Durch klare '
          'Stücke siehst du Schrift doppelt.',
      wiki: 'Calcit',
      careNote:
          'Sehr weich. Schon Zitronensaft löst ihn auf, Wasser macht die '
          'Politur stumpf.',
      howToUse: 'In der Hand halten oder auf den Bauch legen.',
      birthMonths: [],
      zodiac: ['Löwe', 'Krebs']),

  CrystalEntry(
      name: 'Kyanit (Blauer)',
      nameEn: 'Blue Kyanite',
      formula: 'Al₂SiO₅',
      hardness: '4.5-7',
      colors: ['Tiefblau', 'Hellblau'],
      crystalSystem: 'Triklin',
      origins: ['Brasilien', 'Nepal', 'USA'],
      spiritualEffect: 'Gilt als Stein, der Ordnung in die Gedanken bringt.',
      chakra: 'Hals',
      element: 'Luft',
      tags: ['Aura', 'Selbstreinigend', 'Alignment', 'Wahrheit'],
      intentions: ['Aura-Alignment', 'Selbstreinigung', 'Wahrheit', 'Klarheit'],
      emoji: '🔵',
      displayColor: Color(0xFF107EEB),
      cleansing: _trocken,
      fakes:
          'Gefärbte Glasstäbe haben keine feinen Längsfasern. Echter Kyanit '
          'ist meist ungleichmäßig blau.',
      wiki: 'Disthen',
      careNote:
          'Längs weich, quer hart und sehr splittrig. Nicht reiben, nicht ins '
          'Ultraschallbad.',
      howToUse: 'Vor der Meditation in die Hand nehmen.',
      birthMonths: [],
      zodiac: ['Stier', 'Waage', 'Fische']),

  CrystalEntry(
      name: 'Smithsonit',
      nameEn: 'Smithsonite',
      formula: 'ZnCO₃',
      hardness: '4-4.5',
      colors: ['Hellblau-grün', 'Rosa'],
      crystalSystem: 'Trigonal',
      origins: ['Mexiko', 'Namibia'],
      spiritualEffect: 'Gilt als sanfter Trostspender.',
      chakra: 'Herz',
      element: 'Wasser',
      tags: ['Sanft', 'Heilung', 'Beruhigung'],
      intentions: ['Sanfte Heilung', 'Trauer', 'Selbstmitgefühl'],
      emoji: '🌸',
      displayColor: Color(0xFFB2DFDB),
      cleansing: _trocken,
      fakes:
          'Wird mit Hemimorphit und Chrysopras verwechselt. Smithsonit ist '
          'für seine Größe erstaunlich schwer.',
      wiki: 'Smithsonit',
      careNote:
          'Ein weicher Karbonatstein. Keine Säure, kein Wasserbad, einzeln '
          'lagern.',
      howToUse: 'Neben dich legen, wenn du Trost brauchst.',
      birthMonths: [],
      zodiac: ['Jungfrau']),

  CrystalEntry(
      name: 'Petalit',
      nameEn: 'Petalite',
      formula: 'LiAlSi₄O₁₀',
      hardness: '6-6.5',
      colors: ['Klar', 'Hellrosa', 'Weiss'],
      crystalSystem: 'Monoklin',
      origins: ['Brasilien', 'Schweden', 'Australien'],
      spiritualEffect:
          'Gilt als sanfter Stein für empfindsame Menschen. In Petalit wurde '
          '1817 das Element Lithium entdeckt.',
      chakra: 'Krone',
      element: 'Äther',
      tags: ['Engel', 'Sanftheit', 'Empath'],
      intentions: ['Empath-Schutz', 'Sanftheit', 'Hohe Schwingung'],
      emoji: '✨',
      displayColor: Color(0xFFE1F5FE),
      fakes:
          'Klarer Petalit sieht aus wie Glas oder Quarz. Sicher unterscheidet '
          'ihn nur eine Untersuchung.',
      wiki: 'Petalit',
      careNote: 'Spröde und gut spaltbar. Nur kurz abspülen.',
      howToUse: 'Als Anhänger tragen, wenn du viel Ruhe brauchst.',
      birthMonths: [],
      zodiac: ['Löwe', 'Fische']),

  CrystalEntry(
      name: 'Dumortierit',
      nameEn: 'Dumortierite',
      formula: 'Al₇BO₃(SiO₄)₃O₃',
      hardness: '7-8.5',
      colors: ['Tiefblau', 'Violett-blau'],
      crystalSystem: 'Orthorhombisch',
      origins: ['Frankreich', 'Brasilien', 'Namibia'],
      spiritualEffect: 'Lernstein. Fördert Lernerfolg und logisches Denken.',
      chakra: 'Stirn',
      element: 'Luft',
      tags: ['Lernen', 'Konzentration', 'Logik'],
      intentions: ['Lernerfolg', 'Konzentration', 'Prüfungen'],
      emoji: '📚',
      displayColor: Color(0xFF283593),
      fakes:
          'Meist ist es Quarz mit feinen Dumortieritfasern. Gefärbter Quarz '
          'ist innen gleichmäßig blau, ohne dunkle Fasern.',
      wiki: 'Dumortierit',
      careNote: 'Hart und pflegeleicht.',
      howToUse:
          'Auf dem Lerntisch bei Prüfungen. Beim Erlernen einer neuen Sprache als Begleiter.',
      birthMonths: [],
      zodiac: ['Löwe', 'Schütze']),

  CrystalEntry(
      name: 'Chrysopras',
      nameEn: 'Chrysoprase',
      formula: 'SiO₂',
      hardness: '7',
      colors: ['Apfelgrün'],
      crystalSystem: 'Trigonal',
      origins: ['Australien', 'Polen', 'Brasilien'],
      spiritualEffect:
          'Stein der jugendlichen Frische. Fördert Hoffnung und Neuanfang.',
      chakra: 'Herz',
      element: 'Erde',
      tags: ['Hoffnung', 'Neuanfang', 'Heilung', 'Frische'],
      intentions: ['Hoffnung', 'Neuanfang', 'Frische', 'Liebe'],
      emoji: '🍏',
      displayColor: Color(0xFF7CB342),
      fakes:
          'Grün gefärbter Achat ist häufig. Unter dem Licht zeigt Achat '
          'Streifen, Chrysopras nicht.',
      wiki: 'Chrysopras',
      careNote:
          'Kann in Sonne und Wärme blasser werden. Dunkel und nicht zu '
          'trocken lagern.',
      howToUse: 'In die Hand nehmen, wenn du dich nach etwas Neuem sehnst.',
      birthMonths: [5],
      zodiac: ['Stier', 'Waage', 'Krebs']),

  CrystalEntry(
      name: 'Peridot',
      nameEn: 'Peridot',
      formula: '(Mg,Fe)₂SiO₄',
      hardness: '6.5-7',
      colors: ['Hellgrün', 'Olivgrün'],
      crystalSystem: 'Orthorhombisch',
      origins: ['Pakistan', 'USA', 'China'],
      spiritualEffect: 'Gilt als Stein, der beim Loslassen von Schuldgefühlen begleitet.',
      chakra: 'Herz',
      element: 'Erde',
      tags: ['Heilung', 'Schuld-Lösung', 'Wohlstand'],
      intentions: ['Schuldgefühl-Lösung', 'Selbstvergebung', 'Wohlstand'],
      emoji: '🌱',
      displayColor: Color(0xFF9CCC65),
      fakes:
          'Flaschenglas wird gern dafür ausgegeben. In einem echten Peridot '
          'siehst du die hinteren Kanten durch die Lupe doppelt.',
      wiki: 'Olivin',
      careNote:
          'Säure, auch die im Schweiß, greift ihn an. Nach dem Tragen '
          'abwischen.',
      howToUse: 'In die Hand nehmen, wenn du zu streng mit dir bist.',
      birthMonths: [8],
      zodiac: ['Löwe', 'Jungfrau', 'Skorpion']),

  CrystalEntry(
      name: 'Spinell',
      nameEn: 'Spinel',
      formula: 'MgAl₂O₄',
      hardness: '8',
      colors: ['Rot', 'Pink', 'Blau', 'Schwarz'],
      crystalSystem: 'Kubisch',
      origins: ['Burma', 'Sri Lanka', 'Tadschikistan'],
      spiritualEffect:
          'Erneuerungsstein. Hilft beim Aufstehen nach Niederlagen.',
      chakra: 'Wurzel',
      element: 'Feuer',
      tags: ['Erneuerung', 'Mut', 'Wiederaufstehen', 'Kraft'],
      intentions: ['Erneuerung', 'Comeback', 'Mut', 'Kraft'],
      emoji: '🔺',
      displayColor: Color(0xFFAD1457),
      fakes:
          'Gezüchteter Spinell wird seit über hundert Jahren als Ersatz für '
          'andere Edelsteine verkauft. Frag bei blauen Steinen nach einem '
          'Prüfbericht.',
      wiki: 'Spinell',
      careNote: 'Hart und unempfindlich, einer der pflegeleichtesten Edelsteine.',
      howToUse:
          'Nach einer Niederlage als Erinnerung tragen, dass du wieder '
          'aufstehst.',
      birthMonths: [8],
      zodiac: ['Schütze', 'Löwe']),

  CrystalEntry(
      name: 'Tansanit',
      nameEn: 'Tanzanite',
      formula: 'Ca₂Al₃(SiO₄)(Si₂O₇)O(OH)',
      hardness: '6.5-7',
      colors: ['Tiefblau-violett'],
      crystalSystem: 'Orthorhombisch',
      origins: ['Tansania (einzige Quelle weltweit)'],
      spiritualEffect:
          'Stein des höheren Wissens. Verbindet Hals (Wahrheit) mit Stirn (Visionen).',
      chakra: 'Stirn',
      element: 'Äther',
      tags: ['Höheres-Wissen', 'Wahrheit', 'Visionen'],
      intentions: ['Höheres-Wissen', 'Visionen', 'Wahrheit'],
      emoji: '💎',
      displayColor: Color(0xFF512DA8),
      cleansing: _trocken,
      fakes:
          'Fast jeder blaue Tansanit wurde aus braunem Zoisit erhitzt. Dreht '
          'man ihn, wechselt er zwischen Blau und Violett, Glas tut das nicht.',
      wiki: 'Tansanit',
      careNote:
          'Weicher als er aussieht und empfindlich gegen Stöße und '
          'Temperatursprünge. Eher als Anhänger als im Ring tragen.',
      howToUse: 'Beim Nachdenken über eine große Frage in die Hand nehmen.',
      birthMonths: [12],
      zodiac: ['Wassermann', 'Zwillinge']),

  CrystalEntry(
      name: 'Lepidocrocit',
      nameEn: 'Lepidocrocite',
      formula: 'FeO(OH)',
      hardness: '5',
      colors: ['Rostrot-orange'],
      crystalSystem: 'Orthorhombisch',
      origins: ['Madagaskar', 'Brasilien'],
      spiritualEffect:
          'Gilt als Stein der Verbundenheit mit der Erde und mit der Heimat.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Erdung', 'Mutter-Erde', 'Verbindung'],
      intentions: ['Erdung', 'Verbindung-mit-Erde', 'Heimat'],
      emoji: '🍂',
      displayColor: Color(0xFFBF360C),
      cleansing: _trocken,
      fakes:
          'Im Handel bekommst du meist Quarz mit roten Eiseneinschlüssen, der '
          'oft auch Erdbeerquarz heißt.',
      wiki: 'Lepidokrokit',
      careNote:
          'Ein Eisenmineral, das weich ist und rostrot abfärben kann. Trocken '
          'halten.',
      howToUse: 'Beim Wandern in die Hand nehmen.',
      birthMonths: [],
      zodiac: ['Stier']),

  CrystalEntry(
      name: 'Phenakit',
      nameEn: 'Phenakite',
      formula: 'Be₂SiO₄',
      hardness: '7.5-8',
      colors: ['Klar', 'Weiss'],
      crystalSystem: 'Trigonal',
      origins: ['Brasilien', 'Russland'],
      spiritualEffect:
          'Gilt in der Steinkunde als besonders feiner, heller Stein. Er ist '
          'selten.',
      chakra: 'Krone',
      element: 'Äther',
      tags: ['Hochschwingend', 'Krongebiet', 'Visionär'],
      intentions: ['Höchste Schwingung', 'Channeling', 'Visionen'],
      emoji: '⭐',
      displayColor: Color(0xFFE0E0E0),
      fakes:
          'Der Name kommt vom griechischen Wort für Betrüger, weil er so '
          'leicht mit Bergkristall verwechselt wird. Kauf ihn nur mit Fundort.',
      wiki: 'Phenakit',
      careNote:
          'Hart und gut zu tragen. Geschliffen wird er nur von Fachleuten, '
          'weil sein Staub Beryllium enthält.',
      howToUse: 'Zur Meditation vor dich legen.',
      birthMonths: [],
      zodiac: ['Schütze']),

  CrystalEntry(
      name: 'Achroit (Weißer Turmalin)',
      nameEn: 'Achroite',
      formula: 'NaLi₃Al₆(BO₃)₃Si₆O₁₈(OH)₄',
      hardness: '7-7.5',
      colors: ['Klar', 'Weiss'],
      crystalSystem: 'Trigonal',
      origins: ['Brasilien', 'Madagaskar'],
      spiritualEffect: 'Gilt als Stein der Reinheit und der Ruhe.',
      chakra: 'Krone',
      element: 'Äther',
      tags: ['Reinheit', 'Aura', 'Sanftheit'],
      intentions: ['Aura-Reinigung', 'Reinheit', 'Friede'],
      emoji: '🤍',
      displayColor: Color(0xFFF5F5F5),
      fakes:
          'Farbloser Turmalin ist selten. Meist bekommst du Quarz oder Glas. '
          'Echte Kristalle haben Längsrillen.',
      wiki: 'Turmalingruppe',
      careNote: 'Hart, aber spröde. Temperatursprünge vermeiden.',
      howToUse: 'Beim Stillwerden in die Hand nehmen.',
      birthMonths: [],
      zodiac: ['Waage']),

  CrystalEntry(
      name: 'Watermelon-Turmalin',
      nameEn: 'Watermelon Tourmaline',
      formula: 'NaLi₃Al₆(BO₃)₃Si₆O₁₈(OH)₄',
      hardness: '7-7.5',
      colors: ['Pink innen, Grün außen'],
      crystalSystem: 'Trigonal',
      origins: ['Brasilien', 'Madagaskar'],
      spiritualEffect:
          'Gilt als Stein der Zuneigung, innen rosa und außen grün wie eine '
          'Wassermelone.',
      chakra: 'Herz',
      element: 'Erde',
      tags: ['Liebe', 'Heilung', 'Großzügigkeit'],
      intentions: ['Herz-Heilung', 'Selbstliebe', 'Großzügigkeit'],
      emoji: '🍉',
      displayColor: Color(0xFFE91E63),
      fakes:
          'Zusammengeklebte oder gefärbte Scheiben haben eine ganz scharfe '
          'Farbgrenze. Von Natur aus geht Rosa weich in Grün über.',
      wiki: 'Turmalingruppe',
      careNote:
          'Die Scheiben sind dünn und brechen an der Farbgrenze. Einzeln und '
          'weich lagern.',
      howToUse: 'Als Schmuck tragen oder auf die Brust legen.',
      birthMonths: [],
      zodiac: ['Stier', 'Waage']),

  CrystalEntry(
      name: 'Picasso-Marmor',
      nameEn: 'Picasso Marble',
      formula: 'CaCO₃ mit Einschlüssen',
      hardness: '3-4',
      colors: ['Cream mit Adern'],
      crystalSystem: 'Trigonal',
      origins: ['Utah (USA)'],
      spiritualEffect:
          'Gilt als Stein der inneren Geschichte. Seine dunklen Linien '
          'erinnern an eine Zeichnung.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Geschichte', 'Integration', 'Erdung'],
      intentions: ['Vergangenheits-Integration', 'Erdung'],
      emoji: '🎨',
      displayColor: Color(0xFF8D6E63),
      cleansing: _trocken,
      fakes:
          'Jedes Muster ist einmalig. Gleiche Linien auf mehreren Steinen '
          'sind aufgedruckt.',
      wiki: 'Marmor',
      careNote:
          'Ein Kalkstein. Essig, Zitrone und Wasser machen ihn stumpf, darum '
          'nur trocken abwischen.',
      howToUse:
          'Beim Tagebuchschreiben oder beim Rückblick auf dein Leben in die '
          'Hand nehmen.',
      birthMonths: [],
      zodiac: ['Steinbock']),

  CrystalEntry(
      name: 'Septarie',
      nameEn: 'Septarian',
      formula: 'CaCO₃ + Calcit + Aragonit',
      hardness: '3-4',
      colors: ['Gelb-braun mit weißen Linien', 'Gelb-braun-grau'],
      crystalSystem: 'Verschieden',
      origins: ['Madagaskar', 'USA'],
      spiritualEffect:
          'Gilt als Stein der Erdung. Wegen der Risse, die wie Schuppen '
          'aussehen, heißt er auch Drachenstein und steht für Mut.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Erdung', 'Ganzheit', 'Elemente'],
      intentions: [
        'Ganzheits-Gefühl',
        'Erdung',
        'Integration',
        'Mut',
        'Uralte Weisheit',
        'Schutz',
      ],
      emoji: '🥚',
      displayColor: Color(0xFFFFB74D),
      cleansing: _trocken,
      fakes:
          'Echte Knollen haben innen gelbe Kristalle und braune Wände. Das '
          'Muster läuft durch den ganzen Stein und sitzt nicht nur außen.',
      wiki: 'Septarie',
      careNote:
          'Aus Kalk mit Adern aus Calcit und Aragonit. Kein Wasser, keine '
          'Säure, nicht fallen lassen, weil er an den Adern bricht.',
      howToUse:
          'In beide Hände nehmen, wenn dir alles zu viel wird. Große Stücke '
          'stehen gut auf dem Schreibtisch.',
      birthMonths: [],
      zodiac: ['Stier', 'Steinbock', 'Schütze', 'Löwe']),

  // ── JADE UND OPAL ──────────────────────────────────────────────────────
  CrystalEntry(
      name: 'Jade',
      nameEn: 'Jade',
      formula: 'Jadeit NaAlSi₂O₆ oder Nephrit Ca₂(Mg,Fe)₅Si₈O₂₂(OH)₂',
      hardness: '6-7',
      colors: ['Grün', 'Weiß', 'Lavendel', 'Schwarz'],
      crystalSystem: 'Monoklin',
      origins: ['Myanmar', 'Guatemala', 'China', 'Kanada', 'Neuseeland'],
      spiritualEffect:
          'Gilt in China seit Jahrtausenden als edelster Stein. Er steht für '
          'Maß, Güte und ein langes Leben. Auch die Maya und die Maori '
          'schnitzten ihre wertvollsten Stücke daraus.',
      chakra: 'Herz',
      element: 'Erde',
      tags: ['Glück', 'Harmonie', 'Schutz'],
      intentions: ['Harmonie', 'Glück', 'Weisheit', 'Geduld', 'Wohlstand'],
      emoji: '💚',
      displayColor: Color(0xFF4FA36C),
      fakes:
          'Unter dem Namen Jade werden auch Serpentin, Aventurin und gefärbter '
          'Quarz verkauft. Viele Jadeite sind gebleicht und mit Kunstharz '
          'gefüllt. Ein Prüfbericht nennt das „B-Jade“.',
      wiki: 'Jade',
      careNote:
          'Sehr zäh und gut zu tragen. Gefüllte Steine vertragen keine Hitze '
          'und kein Ultraschallbad.',
      howToUse:
          'Als Anhänger oder Armreif tragen. In China wird Jade gern in der '
          'Hand gerieben, bis sie warm ist.',
      birthMonths: [3],
      zodiac: ['Stier', 'Waage', 'Fische'],
      lifePathNumber: 6),

  CrystalEntry(
      name: 'Opal',
      nameEn: 'Opal',
      formula: 'SiO₂·nH₂O',
      hardness: '5.5-6.5',
      colors: ['Weiß', 'Schwarz', 'Feuerrot', 'Bunt schillernd'],
      crystalSystem: 'Amorph',
      origins: ['Australien', 'Äthiopien', 'Mexiko', 'Slowakei'],
      spiritualEffect:
          'Gilt als Stein der Fantasie, weil er alle Farben in sich trägt. Er '
          'steht für Gefühl, Inspiration und für Seiten, die man selten '
          'zeigt.',
      chakra: 'Krone',
      element: 'Wasser',
      tags: ['Kreativität', 'Intuition', 'Freude'],
      intentions: ['Kreativität', 'Inspiration', 'Intuition', 'Freude'],
      emoji: '🌈',
      displayColor: Color(0xFF9FD3E6),
      cleansing: _trocken,
      fakes:
          'Dubletten und Tripletten bestehen aus einer dünnen Opalschicht, die '
          'auf dunklen Stein geklebt ist. Von der Seite siehst du die gerade '
          'Klebefuge. Gezüchteter Opal zeigt ein Muster wie Schuppen.',
      wiki: 'Opal',
      careNote:
          'Enthält Wasser. Hitze, trockene Luft und plötzlicher Wechsel lassen '
          'ihn reißen. Geklebte Steine nie in Wasser legen.',
      howToUse:
          'Als Anhänger tragen oder beim Malen und Schreiben vor dich legen.',
      birthMonths: [10],
      zodiac: ['Waage', 'Skorpion', 'Krebs'],
      lifePathNumber: 2),
];

/// Hilfs-Lookup: liefert Kristalle die fuer eine bestimmte Intention passen.
List<CrystalEntry> crystalsForIntention(String intention) {
  final q = intention.toLowerCase();
  return crystalLibrary.where((c) {
    if (c.intentions.any((i) => i.toLowerCase().contains(q))) return true;
    if (c.tags.any((t) => t.toLowerCase().contains(q))) return true;
    return false;
  }).toList();
}

/// Birthstone-Lookup: Kristalle fuer einen Geburtsmonat 1-12.
List<CrystalEntry> crystalsForMonth(int month) =>
    crystalLibrary.where((c) => c.birthMonths.contains(month)).toList();

/// Sternzeichen-Lookup.
List<CrystalEntry> crystalsForZodiac(String zodiac) =>
    crystalLibrary.where((c) => c.zodiac.contains(zodiac)).toList();

/// Lebenszahl-Lookup.
List<CrystalEntry> crystalsForLifePath(int n) =>
    crystalLibrary.where((c) => c.lifePathNumber == n).toList();

/// Chakra-Lookup.
List<CrystalEntry> crystalsForChakra(String chakra) =>
    crystalLibrary.where((c) => c.chakra == chakra).toList();
