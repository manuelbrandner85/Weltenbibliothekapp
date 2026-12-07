// Erweiterte Kristall-Datenbank mit 60+ Mineralien.
// Bereich K1 -- ersetzt die ehemals interne _MineralEntry-Liste und macht
// die Daten oeffentlich, sodass Crystal-Library, Crystal-Finder,
// Crystal-Combiner und Birthstone-Matcher alle dieselbe Quelle nutzen.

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
    final slug =
        name == 'Carneol' ? 'karneol' : name.toLowerCase().replaceAll(' ', '_');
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
        'Unter fließendem Wasser oder mit Räucherwerk (Salbei, Palo Santo).',
    this.charging =
        'Im Mondlicht (besonders Vollmond) oder auf einem Bergkristall-Cluster.',
    this.careNote = '',
    this.howToUse = '',
    this.birthMonths = const [],
    this.zodiac = const [],
    this.lifePathNumber,
  });
}

/// Saved names, with the spelling of earlier versions brought up to date.
List<String> savedCrystalNames(List<dynamic> saved) => [
      for (final n in saved.cast<String>())
        switch (n) { 'Tuerkis' => 'Türkis', 'Haematit' => 'Hämatit', _ => n },
    ];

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
        'Suchtbefreiung'
      ],
      emoji: '💜',
      displayColor: Color(0xFF9C27B0),
      careNote:
          'Verblasst bei direkter Sonne -- nicht stundenlang ans Fenster.',
      howToUse:
          'Auf das Stirnchakra legen, unter das Kissen für ruhigen Schlaf, oder beim Meditieren in die Hand nehmen.',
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
        'Versöhnung'
      ],
      emoji: '🌸',
      displayColor: Color(0xFFE91E63),
      careNote: 'Verblasst bei Sonne. Nicht länger als 1h direkt ans Licht.',
      howToUse:
          'Auf das Herzchakra legen. Im Schlafzimmer für Beziehungs-Harmonie. In der Hosentasche tragen für mehr Selbstmitgefühl.',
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
          'Master-Heiler. Verstärkt jede Energie und Intention. Universal-Kristall.',
      chakra: 'Krone',
      element: 'Äther',
      tags: ['Verstärker', 'Klarheit', 'Universell', 'Heilung'],
      intentions: [
        'Klarheit',
        'Manifestation',
        'Energiekanal',
        'Reinigung',
        'Verstärkung'
      ],
      emoji: '🤍',
      displayColor: Color(0xFFE0E0E0),
      cleansing:
          'Unter fließendem Wasser, im Salzwasser-Bad oder via Klangschale.',
      charging: 'Sonne (1-2 Std) ODER Mond. Bergkristall ist robust.',
      howToUse:
          'Programmierbar: Halte ihn, formuliere deine Intention dreimal klar im Kopf, trägst ihn dann mit dir.',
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
        'Motivation'
      ],
      emoji: '💛',
      displayColor: Color(0xFFFFC107),
      careNote:
          'Verblasst bei direkter Sonne -- echter Citrin (selten) eher als geheizter Amethyst.',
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
          'Erdender Schutzstein. Löst Spannung, transformiert negative Energien.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Erdung', 'Schutz', 'Loslassen', 'Stressabbau'],
      intentions: [
        'Erdung',
        'Stressabbau',
        'Loslassen',
        'Schutz',
        'Konzentration'
      ],
      emoji: '🟤',
      displayColor: Color(0xFF5D4037),
      howToUse:
          'In der Hosentasche bei Stress. Auf das Wurzelchakra legen. Im Büro gegen Elektrosmog.',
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
        'Geld-Manifestation'
      ],
      emoji: '🍀',
      displayColor: Color(0xFF66BB6A),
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
        'Selbststärke'
      ],
      emoji: '🐯',
      displayColor: Color(0xFFB8860B),
      howToUse:
          'Bei wichtigen Entscheidungen in der Hand halten. Im Auto für Wachsamkeit. Als Amulett gegen Manipulation.',
      birthMonths: [11],
      zodiac: ['Löwe', 'Steinbock', 'Stier'],
      lifePathNumber: 8),

  CrystalEntry(
      name: 'Carneol',
      nameEn: 'Carnelian',
      formula: 'SiO₂',
      hardness: '7',
      colors: ['Orange', 'Rotorange', 'Rotbraun'],
      crystalSystem: 'Trigonal',
      origins: ['Brasilien', 'Indien', 'Madagaskar'],
      spiritualEffect:
          'Stein der Lebenskraft und Sexualität. Fördert Leidenschaft, Kreativität, Mut.',
      chakra: 'Sakral',
      element: 'Feuer',
      tags: ['Lebenskraft', 'Kreativität', 'Mut', 'Sexualität'],
      intentions: [
        'Energie',
        'Kreativität',
        'Leidenschaft',
        'Mut',
        'Vitalität'
      ],
      emoji: '🔥',
      displayColor: Color(0xFFFF5722),
      howToUse:
          'Auf das Sakralchakra. Bei Schöpfungs-Blockade auf den Schreibtisch. Vor wichtigen Auftritten am Körper tragen.',
      birthMonths: [7],
      zodiac: ['Löwe', 'Jungfrau', 'Stier'],
      lifePathNumber: 5),

  CrystalEntry(
      name: 'Onyx',
      nameEn: 'Black Onyx',
      formula: 'SiO₂',
      hardness: '7',
      colors: ['Schwarz', 'Schwarz-weiß gestreift'],
      crystalSystem: 'Trigonal',
      origins: ['Indien', 'Brasilien', 'Madagaskar'],
      spiritualEffect:
          'Schutzschild. Absorbiert negative Energien, fördert Selbstdisziplin.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Schutz', 'Disziplin', 'Erdung', 'Standhaftigkeit'],
      intentions: [
        'Schutz',
        'Disziplin',
        'Standhaftigkeit',
        'Trauer-Loslassen'
      ],
      emoji: '⬛',
      displayColor: Color(0xFF212121),
      howToUse:
          'Als Schmuck bei Konflikten. Auf dem Schreibtisch für Fokus. Beim Auflegen aufs Wurzelchakra für Erdung.',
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
      howToUse:
          'Beim Spazierengehen in der Hand. Im Schlafzimmer für ruhige Nächte. Auf den Bauch bei Verdauungsstress.',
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
      intentions: [
        'Intuition',
        'Aura-Schutz',
        'Traumarbeit',
        'Synchronizität'
      ],
      emoji: '🌈',
      displayColor: Color(0xFF455A64),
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
          'Stein der göttlichen Weiblichkeit. Fördert Intuition, sanfte Zyklen, Empfänglichkeit.',
      chakra: 'Sakral',
      element: 'Wasser',
      tags: ['Weiblichkeit', 'Intuition', 'Zyklus', 'Empfänglichkeit'],
      intentions: [
        'Zyklus-Harmonie',
        'Intuition',
        'Fruchtbarkeit',
        'Sanftheit',
        'Traumarbeit'
      ],
      emoji: '🌙',
      displayColor: Color(0xFFF5F5F5),
      howToUse:
          'Als Anhänger während des Menstruationszyklus. Auf das Sakralchakra. Bei Vollmond auf Fensterbank für Aufladung.',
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
      intentions: [
        'Kreativität',
        'Freude',
        'Antrieb',
        'Selbstvertrauen',
        'Depression-Linderung'
      ],
      emoji: '☀️',
      displayColor: Color(0xFFFF9800),
      howToUse:
          'Morgens in die Hand nehmen, bewusst Sonne empfangen. Bei Antriebslosigkeit tragen.',
      birthMonths: [8],
      zodiac: ['Löwe', 'Widder', 'Schütze'],
      lifePathNumber: 1),

  CrystalEntry(
      name: 'Obsidian',
      nameEn: 'Obsidian',
      formula: 'SiO₂ (vulkanisches Glas)',
      hardness: '5-5.5',
      colors: ['Schwarz', 'Schwarz-glaenzend', 'Rauchschwarz'],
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
      careNote:
          'Kann emotional intensiv sein -- bei akuten Krisen unter Begleitung nutzen.',
      howToUse:
          'Bei Schatten-Arbeit kurz halten (nicht stundenlang). Als Schutz-Anhänger bei Energie-Vampiren.',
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
          'Wandlungsstein. Bringt verdrängte Emotionen ans Licht zur Heilung.',
      chakra: 'Herz',
      element: 'Erde',
      tags: ['Wandlung', 'Heilung', 'Schutz', 'Emotion'],
      intentions: [
        'Trauerverarbeitung',
        'Transformation',
        'Emotionale Heilung',
        'Schutz'
      ],
      emoji: '💚',
      displayColor: Color(0xFF388E3C),
      careNote:
          'GIFTIG! Niemals in Wasser tauchen oder lutschen -- enthält Kupfer. Nur trocken reinigen mit Tuch.',
      howToUse:
          'Als gefasster Anhänger tragen. Auf das Herzchakra bei alter Trauer. Niemals roh ins Mund-Bereich.',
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
        'Kommunikation'
      ],
      emoji: '💙',
      displayColor: Color(0xFF1A237E),
      careNote: 'Nicht länger in Wasser -- Pyrit-Einschlüsse können rosten.',
      howToUse:
          'Vor wichtigen Gesprächen am Hals tragen. Beim Schreiben auf den Tisch.',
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
          'Heiler und Schutzstein. Fördert Kommunikation und Authentizität.',
      chakra: 'Hals',
      element: 'Luft',
      tags: ['Heilung', 'Schutz', 'Kommunikation', 'Reisen'],
      intentions: [
        'Reiseschutz',
        'Authentizität',
        'Halsbeschwerden',
        'Heilung'
      ],
      emoji: '🩵',
      displayColor: Color(0xFF26C6DA),
      careNote:
          'Empfindlich gegen Schweiss, Parfüm, Sonne. Mit Olivenöl sanft pflegen.',
      howToUse:
          'Als Reise-Amulett. Bei Halsthemen am Hals tragen. Auf Reisen am Bauch für Verdauung.',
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
      spiritualEffect:
          'Schwerer Erdungsstein. Bei Stress, Ängsten, geistiger Erschöpfung.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Erdung', 'Schutz', 'Stabilisierung', 'Eisen'],
      intentions: ['Erdung', 'Stressabbau', 'Eisenmangel', 'Stabilität'],
      emoji: '🪙',
      displayColor: Color(0xFF455A64),
      careNote: 'Verliert Magnetismus mit der Zeit. Nicht ins Wasser (rostet).',
      howToUse:
          'In den Schuhen bei Hitze oder Erschöpfung. Auf das Wurzelchakra. Als Armband bei Panik.',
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
        'Manifestation'
      ],
      emoji: '🍎',
      displayColor: Color(0xFFB71C1C),
      howToUse:
          'Bei Energielosigkeit am Körper tragen. Vor Sport oder anstrengender Arbeit aktivieren.',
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
      howToUse:
          'Vor wichtigen Vorträgen am Hals. Beim Schreiben auf den Tisch. Beim Schwimmen mitnehmen (sehr wasserfest).',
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
      howToUse:
          'Als Hochzeitsstein. Beim Klären wichtiger Beziehungs-Themen auf das Herzchakra legen.',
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
      displayColor: Color(0xFF0D47A1),
      howToUse:
          'Vor wichtigen Prüfungen am Hals tragen. Bei Entscheidungs-Schwierigkeiten auf die Stirn.',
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
      howToUse:
          'Beim Vision-Boarding in der Hand. Auf dem Schreibtisch für Karriere-Themen.',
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
      spiritualEffect:
          'Top-Schutzstein. Blockiert Elektrosmog, negative Energien, Energie-Vampire.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Schutz', 'Erdung', 'Elektrosmog', 'Reinigung'],
      intentions: [
        'Schutz',
        'Energiereinigung',
        'Erdung',
        'Elektrosmog-Abschirmung'
      ],
      emoji: '🛡️',
      displayColor: Color(0xFF1B1B1B),
      howToUse:
          'Neben Computer/Router platzieren. Am Eingang der Wohnung. Im Schuh bei Energie-Erschöpfung.',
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
        'Action-Modus'
      ],
      emoji: '🪙',
      displayColor: Color(0xFFFFB300),
      careNote: 'Reagiert mit Feuchtigkeit (rostet). Trocken halten.',
      howToUse:
          'Auf dem Schreibtisch für Karriere-Erfolg. In der Geldbörse für Wohlstand. Niemals nass.',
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
          'Selbstreinigend! Höchste Schwingung. Reinigt Aura und andere Kristalle.',
      chakra: 'Krone',
      element: 'Äther',
      tags: ['Reinigung', 'Selbstreinigend', 'Aura', 'Hohe Schwingung'],
      intentions: [
        'Spiritualität',
        'Reinigung',
        'Aura-Klaerung',
        'Meditation',
        'Engel-Verbindung'
      ],
      emoji: '✨',
      displayColor: Color(0xFFF5F5F5),
      cleansing:
          'KEINE Reinigung nötig -- Selenit reinigt sich selbst und andere Steine.',
      careNote: 'NIEMALS in Wasser! Löst sich auf. Sehr empfindlich.',
      howToUse:
          'Andere Kristalle darauflegen zum Reinigen. Selenit-Stab für Aura-Streichen. Im Raum für Atmosphäre.',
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
          'Motivationsstein. Fördert Selbstausdruck, Diät-Disziplin, Inspiration.',
      chakra: 'Hals',
      element: 'Luft',
      tags: ['Motivation', 'Inspiration', 'Disziplin', 'Selbstausdruck'],
      intentions: [
        'Kreativität',
        'Motivation',
        'Diät',
        'Selbstausdruck',
        'Inspiration'
      ],
      emoji: '🟦',
      displayColor: Color(0xFF26C6DA),
      howToUse:
          'Bei Diät-Plänen am Hals tragen. Bei kreativen Blockaden in die Hand. Vor Präsentationen.',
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
        'Beruhigung'
      ],
      emoji: '🔷',
      displayColor: Color(0xFF1565C0),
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
      careNote: 'Weich -- nicht zusammen mit härteren Steinen aufbewahren.',
      howToUse:
          'Auf dem Lerntisch. Bei Prüfungen in der Hosentasche. Auf das dritte Auge bei Verwirrung.',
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
        'Sanftheit'
      ],
      emoji: '🩵',
      displayColor: Color(0xFF4DD0E1),
      careNote: 'Sehr weich -- nicht in Wasser, nicht mit härteren Steinen.',
      howToUse:
          'Bei Konfliktgesprächen mitnehmen. Als Anhänger am Hals für authentischen Ausdruck.',
      birthMonths: [],
      zodiac: ['Stier', 'Zwillinge', 'Jungfrau']),

  CrystalEntry(
      name: 'Schungit',
      nameEn: 'Shungite',
      formula: 'C₆₀ (Fulleren-Kohlenstoff)',
      hardness: '3.5-4',
      colors: ['Tiefschwarz'],
      crystalSystem: 'Amorph',
      origins: ['Russland (Karelien)'],
      spiritualEffect:
          'Elektrosmog-Schild. Soll EMF-Strahlung neutralisieren, Aura schützen.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Elektrosmog', 'Schutz', 'Reinigung', 'Aura'],
      intentions: [
        'EMF-Schutz',
        'Aura-Reinigung',
        'Wasser-Energetisierung',
        'Erdung'
      ],
      emoji: '🪨',
      displayColor: Color(0xFF1B1B1B),
      careNote: 'Färbt manchmal ab -- nicht auf hellen Oberflächen lagern.',
      howToUse:
          'Neben WLAN-Router, Handy, Mikrowelle platzieren. Als Anhänger bei viel Bildschirmarbeit.',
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
      howToUse:
          'Bei chronischem Stress am Hals tragen. Beim Schreiben oder Sprechen schwieriger Themen.',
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
      howToUse:
          'Bei impulsiven Wut-Momenten in die Hand. Unter dem Kissen für ruhigen Schlaf.',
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
      spiritualEffect:
          'Stein des bedingungslosen Loslassens. Heiler-Heiler-Stein.',
      chakra: 'Herz',
      element: 'Erde',
      tags: ['Loslassen', 'Heilung', 'Heiler-Stein'],
      intentions: ['Loslassen', 'Heilung', 'Selbst-Heilung'],
      emoji: '🌿',
      displayColor: Color(0xFFC5E1A5),
      howToUse:
          'Für Therapeut:innen als Schutz beim Halten anderer. Bei Trauerprozessen am Herzen.',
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
      spiritualEffect:
          'Atlantis-Stein. Bringt das Männliche ins Sanfte, beruhigt erhitzte Gemüter.',
      chakra: 'Hals',
      element: 'Wasser',
      tags: ['Sanftheit', 'Beruhigung', 'Atlantisch', 'Heilung'],
      intentions: ['Beruhigung', 'Sanftheit', 'Männlich-Weiblich-Balance'],
      emoji: '🪸',
      displayColor: Color(0xFF80DEEA),
      careNote: 'Lichtempfindlich -- nicht länger in direkter Sonne.',
      howToUse:
          'Bei hitzigen Konflikten am Hals tragen. Auf das Herz bei Verlust-Themen.',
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
      intentions: ['Selbstliebe', 'Goettliche-Liebe', 'Hingabe', 'Sanftheit'],
      emoji: '🌺',
      displayColor: Color(0xFFF8BBD0),
      careNote: 'Lichtempfindlich -- verblasst bei Sonne.',
      howToUse:
          'Bei Herzschmerz auf das Herzchakra. Als Anhänger bei Liebes-Themen.',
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
        'Mut-zur-Veraenderung'
      ],
      emoji: '🟣',
      displayColor: Color(0xFF7B1FA2),
      howToUse: 'In Lebens-Übergangs-Phasen kontinuierlich am Körper tragen.',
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
          'Gilt in der Tradition als beruhigender Stein. Ersetzt keine Behandlung.',
      chakra: 'Stirn',
      element: 'Luft',
      tags: ['Beruhigung', 'Angst', 'Ruhe', 'Schlaf'],
      intentions: [
        'Angstlösung',
        'Schlaf',
        'Beruhigung',
        'Depression-Linderung'
      ],
      emoji: '💜',
      displayColor: Color(0xFFCE93D8),
      careNote: 'Sehr weich -- bricht leicht. Trocken halten.',
      howToUse:
          'Bei Angstattacken in die Hand. Unter dem Kissen bei Albträumen. Beim Meditieren auf das dritte Auge.',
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
        'Reinheit'
      ],
      emoji: '👼',
      displayColor: Color(0xFFE1F5FE),
      careNote: 'Sehr empfindlich -- nicht ins Wasser, vor Stoss schützen.',
      howToUse:
          'Auf dem Meditations-Altar. Beim Beten oder Engel-Anrufung in der Hand.',
      birthMonths: [],
      zodiac: ['Waage', 'Zwillinge']),

  CrystalEntry(
      name: 'Karneol',
      nameEn: 'Carnelian',
      formula: 'SiO₂',
      hardness: '7',
      colors: ['Orange-rot'],
      crystalSystem: 'Trigonal',
      origins: ['Brasilien', 'Indien', 'Madagaskar'],
      spiritualEffect:
          'Lebenskraft, Selbstvertrauen, Kreativität. Aktiviert Sakralchakra.',
      chakra: 'Sakral',
      element: 'Feuer',
      tags: ['Lebenskraft', 'Kreativität', 'Selbstvertrauen'],
      intentions: ['Kreativität', 'Selbstvertrauen', 'Sexualität', 'Mut'],
      emoji: '🟠',
      displayColor: Color(0xFFFF6F00),
      howToUse:
          'Bei Schreibblockade auf den Schreibtisch. Vor Auftritten am Körper.',
      birthMonths: [7],
      zodiac: ['Stier', 'Krebs', 'Jungfrau'],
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
      intentions: ['Visionssuche', 'Mut-zur-Veraenderung', 'Klarheit'],
      emoji: '🌪️',
      displayColor: Color(0xFF3F51B5),
      howToUse: 'Vor wichtigen Lebens-Entscheidungen meditativ in die Hand.',
      birthMonths: [],
      zodiac: ['Löwe', 'Schütze']),

  CrystalEntry(
      name: 'Moldavit',
      nameEn: 'Moldavite',
      formula: 'SiO₂ Glas',
      hardness: '5.5-7',
      colors: ['Tiefgrün', 'Moosgrün'],
      crystalSystem: 'Amorph',
      origins: ['Tschechien (Meteoriten-Einschlag-Glas)'],
      spiritualEffect:
          'Außerirdischer Beschleuniger. Verstärkt jeden spirituellen Prozess radikal.',
      chakra: 'Herz',
      element: 'Äther',
      tags: ['Beschleuniger', 'Transformation', 'Ausserirdisch', 'Intensiv'],
      intentions: [
        'Spirituelle Beschleunigung',
        'Tiefe Wandlung',
        'Sternen-Verbindung'
      ],
      emoji: '☄️',
      displayColor: Color(0xFF2E7D32),
      careNote:
          'Intensiv -- kann zu starker innerer Bewegung führen. Mit Vorsicht und in Begleitung.',
      howToUse:
          'Nur kurz in der Hand halten am Anfang. Auf das Herzchakra bei reifer Praxis.',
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
      careNote: 'GIFTIG (Kupfer). Nicht in Wasser, nicht ans Mund-Bereich.',
      howToUse:
          'Auf das dritte Auge bei Meditation. Beim Traumarbeiten ans Bett.',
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
      spiritualEffect:
          'Goldenes-Licht-Stein. Schützt sensible Menschen, fördert spirituelle Wahrheit.',
      chakra: 'Krone',
      element: 'Äther',
      tags: ['Schutz', 'Spirituell', 'Empath-Stein', 'Wahrheit'],
      intentions: ['Empath-Schutz', 'Spirituelle Wahrheit', 'Hohe Schwingung'],
      emoji: '💜',
      displayColor: Color(0xFF6A1B9A),
      howToUse:
          'Für hochsensible Menschen als Schutzschmuck. Beim Channeling auf der Krone.',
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
      intentions: ['Verzeihen', 'Trauma-Heilung', 'Herzheilung', 'Versöhnung'],
      emoji: '💗',
      displayColor: Color(0xFFE91E63),
      howToUse:
          'Auf das Herzchakra bei alten Wunden. Vor Versöhnungs-Gesprächen mitnehmen.',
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
          'Stein des Inneren Kindes. Heilt frühe emotionale Wunden.',
      chakra: 'Herz',
      element: 'Wasser',
      tags: ['Inneres-Kind', 'Heilung', 'Liebe', 'Selbstwert'],
      intentions: ['Inneres-Kind-Arbeit', 'Selbstwert', 'Emotionale Heilung'],
      emoji: '🌷',
      displayColor: Color(0xFFEC407A),
      careNote: 'Empfindlich gegen Säure und Hitze. Nicht länger ins Wasser.',
      howToUse:
          'Bei inneres-Kind-Meditation auf das Herzchakra. Als sanfter Tagesbegleiter.',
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
      howToUse:
          'Bei Konflikten zur Selbstbehauptung tragen. Bei Erschöpfung auf den Solarplexus.',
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
      spiritualEffect:
          'Stein der Erdung und Stabilität. Klassischer Wurzel-Aktivator.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Erdung', 'Stabilität', 'Wurzel', 'Vitalität'],
      intentions: ['Erdung', 'Stabilität', 'Stresstoleranz'],
      emoji: '🟥',
      displayColor: Color(0xFFC62828),
      howToUse:
          'Bei Bodenständigkeit gefragt: Hosentasche. Bei Hitzewellen oder Panik: in die Hand.',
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
          'Stein der Freude und sanften Heilung. Wie ein Strand in der Hand.',
      chakra: 'Herz',
      element: 'Wasser',
      tags: ['Freude', 'Heilung', 'Sanft', 'Strand'],
      intentions: ['Freude', 'Stressabbau', 'Sanftheit', 'Heilung'],
      emoji: '🏖️',
      displayColor: Color(0xFFB2DFDB),
      howToUse:
          'Bei chronischer Niedergeschlagenheit am Körper tragen. Beim Lesen oder Faulenzen in der Hand.',
      birthMonths: [],
      zodiac: ['Krebs', 'Fische']),

  CrystalEntry(
      name: 'Unakit',
      nameEn: 'Unakite',
      formula: 'Granit-Komposit',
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
      howToUse:
          'Im Schlafzimmer als Paar-Stein. Bei eigenem Herz-Wachstum am Körper tragen.',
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
          'Stein der Klarheit und Unbesiegbarkeit. Verstärkt jede Schwingung um ein Vielfaches.',
      chakra: 'Krone',
      element: 'Äther',
      tags: ['Klarheit', 'Unbesiegbarkeit', 'Verstärker', 'Reinheit'],
      intentions: [
        'Maximale Klarheit',
        'Unbesiegbarkeit',
        'Hohe Schwingung',
        'Manifestation'
      ],
      emoji: '💎',
      displayColor: Color(0xFFE0E0E0),
      howToUse:
          'Als Schmuck ständig. Bei wichtigen Lebens-Entscheidungen kurz halten.',
      birthMonths: [4],
      zodiac: ['Widder', 'Stier', 'Löwe']),

  CrystalEntry(
      name: 'Bernstein',
      nameEn: 'Amber',
      formula: 'Versteinerter Baumharz',
      hardness: '2-2.5',
      colors: ['Gold', 'Honigfarben', 'Kirsche'],
      crystalSystem: 'Amorph',
      origins: ['Baltikum', 'Dominikanische Republik', 'Russland'],
      spiritualEffect:
          'Stein der Sonne und Lebensfreude. Versteinerte Energie aus Millionen Jahren.',
      chakra: 'Solarplexus',
      element: 'Feuer',
      tags: ['Lebensfreude', 'Sonne', 'Schutz', 'Wachstum'],
      intentions: [
        'Lebensfreude',
        'Zahnen (Babys)',
        'Lichtstimmung',
        'Energie'
      ],
      emoji: '🍯',
      displayColor: Color(0xFFFFAB00),
      careNote: 'Sehr weich -- kratzt leicht. Vor Alkohol/Parfum schützen.',
      howToUse:
          'Klassisch als Bernstein-Kette für zahnende Babys. Allgemein als Sonnen-Schmuck.',
      birthMonths: [],
      zodiac: ['Löwe', 'Wassermann', 'Jungfrau']),

  CrystalEntry(
      name: 'Aragonit',
      nameEn: 'Aragonite',
      formula: 'CaCO₃',
      hardness: '3.5-4',
      colors: ['Braun', 'Hellbraun', 'Sand'],
      crystalSystem: 'Orthorhombisch',
      origins: ['Spanien', 'Marokko'],
      spiritualEffect:
          'Stein der Erdung in Geduld. Bringt Ruhe ins überhastete Tun.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Geduld', 'Erdung', 'Ruhe'],
      intentions: ['Geduld', 'Stresstoleranz', 'Erdung'],
      emoji: '🟫',
      displayColor: Color(0xFF8D6E63),
      howToUse:
          'Bei Hetze in die Hand. Vor stressigen Phasen unter dem Kopfkissen.',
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
      careNote: 'Weich -- nicht ins Wasser, nicht mit härteren Steinen.',
      howToUse:
          'Bei sanftem Aufbau von Selbstvertrauen am Körper. Auf den Solarplexus.',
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
      spiritualEffect:
          'Selbstreinigender Aura-Aligner. Bringt alle Chakren ins Lot.',
      chakra: 'Hals',
      element: 'Luft',
      tags: ['Aura', 'Selbstreinigend', 'Alignment', 'Wahrheit'],
      intentions: ['Aura-Alignment', 'Selbstreinigung', 'Wahrheit', 'Klarheit'],
      emoji: '🔵',
      displayColor: Color(0xFF1976D2),
      cleansing: 'Selbstreinigend -- keine Pflege nötig.',
      howToUse:
          'Vor Meditation entlang der Wirbelsäule führen. Im Büro für mentale Klarheit.',
      birthMonths: [],
      zodiac: ['Stier', 'Waage', 'Fische']),

  CrystalEntry(
      name: 'Smithsonit',
      nameEn: 'Smithsonite',
      formula: 'ZnCO₃',
      hardness: '4-4.5',
      colors: ['Hellblau-gruen', 'Rosa'],
      crystalSystem: 'Trigonal',
      origins: ['Mexiko', 'Namibia'],
      spiritualEffect: 'Stein der sanften Heilung. Beruhigt seelische Wunden.',
      chakra: 'Herz',
      element: 'Wasser',
      tags: ['Sanft', 'Heilung', 'Beruhigung'],
      intentions: ['Sanfte Heilung', 'Trauer', 'Selbstmitgefühl'],
      emoji: '🌸',
      displayColor: Color(0xFFB2DFDB),
      careNote: 'Weich -- nicht ins Wasser.',
      howToUse: 'Bei tiefer Trauer am Herzchakra. Sanfter Tagesbegleiter.',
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
      spiritualEffect: 'Engelstein. Sanftes Lithium für hochsensible Menschen.',
      chakra: 'Krone',
      element: 'Äther',
      tags: ['Engel', 'Sanftheit', 'Empath'],
      intentions: ['Empath-Schutz', 'Sanftheit', 'Hohe Schwingung'],
      emoji: '✨',
      displayColor: Color(0xFFE1F5FE),
      howToUse:
          'Beim Channeling über der Krone. Für hochsensible Menschen täglich am Körper.',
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
      howToUse:
          'In trüben Zeiten am Herzen. Bei Sehnsucht nach Neuem in die Hand.',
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
      spiritualEffect: 'Stein der heilsamen Lösung von Schuldgefühlen.',
      chakra: 'Herz',
      element: 'Erde',
      tags: ['Heilung', 'Schuld-Loesung', 'Wohlstand'],
      intentions: ['Schuldgefuehl-Loesung', 'Selbstvergebung', 'Wohlstand'],
      emoji: '🌱',
      displayColor: Color(0xFF9CCC65),
      howToUse: 'Bei Selbstvorwurf-Spiralen am Herzen. Als Wohlstands-Schmuck.',
      birthMonths: [8],
      zodiac: ['Löwe', 'Jungfrau', 'Skorpion']),

  CrystalEntry(
      name: 'Aragonit-Stern',
      nameEn: 'Star Aragonite',
      formula: 'CaCO₃',
      hardness: '3.5-4',
      colors: ['Braun-orange Sterne-Form'],
      crystalSystem: 'Orthorhombisch',
      origins: ['Marokko', 'Spanien'],
      spiritualEffect:
          'Stein der Bewusstwerdung. Bringt Klarheit über das eigene Tun.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Bewusstheit', 'Erdung', 'Klarheit'],
      intentions: ['Bewusstheit', 'Erdung', 'Reife'],
      emoji: '✴️',
      displayColor: Color(0xFFBF360C),
      careNote: 'Sehr empfindlich gegen Stoss und Säure.',
      howToUse:
          'Auf den Schreibtisch für bewusstes Arbeiten. Beim Tagebuchschreiben in die Hand.',
      birthMonths: [],
      zodiac: ['Steinbock']),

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
      howToUse: 'Nach Lebens-Niederlagen kontinuierlich am Körper tragen.',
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
      tags: ['Hoeheres-Wissen', 'Wahrheit', 'Visionen'],
      intentions: ['Hoeheres-Wissen', 'Visionen', 'Wahrheit'],
      emoji: '💎',
      displayColor: Color(0xFF512DA8),
      howToUse:
          'Auf der Stirn während Meditation. Als Schmuck bei wichtigen Lebens-Entscheidungen.',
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
          'Geliebte-Erde-Stein. Verbindet stark mit der Erd-Mutter.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Erdung', 'Mutter-Erde', 'Verbindung'],
      intentions: ['Erdung', 'Verbindung-mit-Erde', 'Heimat'],
      emoji: '🍂',
      displayColor: Color(0xFFBF360C),
      howToUse:
          'Beim Wandern in der Natur in die Hand. Bei Heimweh am Wurzelchakra.',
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
      spiritualEffect: 'Hochschwingender Krongebiet-Aktivator. Sehr selten.',
      chakra: 'Krone',
      element: 'Äther',
      tags: ['Hochschwingend', 'Krongebiet', 'Visionär'],
      intentions: ['Höchste Schwingung', 'Channeling', 'Visionen'],
      emoji: '⭐',
      displayColor: Color(0xFFE0E0E0),
      careNote: 'Sehr empfindlich -- nur für erfahrene Praktizierende.',
      howToUse:
          'Nur in fortgeschrittener spiritueller Praxis verwenden. Auf der Krone bei Meditation.',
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
      spiritualEffect: 'Reinheits-Turmalin. Sanfte Reinigung der Aura.',
      chakra: 'Krone',
      element: 'Äther',
      tags: ['Reinheit', 'Aura', 'Sanftheit'],
      intentions: ['Aura-Reinigung', 'Reinheit', 'Friede'],
      emoji: '🤍',
      displayColor: Color(0xFFF5F5F5),
      howToUse:
          'Sanft entlang der Aura streichen. Auf der Krone bei Meditation.',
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
          'Doppel-Liebes-Stein. Heilt Herz und schenkt großzügige Energie.',
      chakra: 'Herz',
      element: 'Erde',
      tags: ['Liebe', 'Heilung', 'Großzügigkeit'],
      intentions: ['Herz-Heilung', 'Selbstliebe', 'Großzügigkeit'],
      emoji: '🍉',
      displayColor: Color(0xFFE91E63),
      howToUse: 'Auf das Herzchakra. Als Schmuck bei Beziehungs-Themen.',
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
          'Stein der inneren Geschichte. Hilft eigene Vergangenheit zu integrieren.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Geschichte', 'Integration', 'Erdung'],
      intentions: ['Vergangenheits-Integration', 'Erdung'],
      emoji: '🎨',
      displayColor: Color(0xFF8D6E63),
      howToUse: 'Beim Tagebuch- oder Lebensruckblick in die Hand.',
      birthMonths: [],
      zodiac: ['Steinbock']),

  CrystalEntry(
      name: 'Septarie',
      nameEn: 'Septarian',
      formula: 'CaCO₃ + Calcit + Aragonit',
      hardness: '3-4',
      colors: ['Gelb-braun mit weißen Linien'],
      crystalSystem: 'Verschieden',
      origins: ['Madagaskar', 'USA'],
      spiritualEffect:
          'Stein der ganzheitlichen Erdung. Vereint Element-Energien.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Erdung', 'Ganzheit', 'Elemente'],
      intentions: ['Ganzheits-Gefuehl', 'Erdung', 'Integration'],
      emoji: '🥚',
      displayColor: Color(0xFFFFB74D),
      howToUse:
          'Bei Überforderung in beide Hände. Auf den Bauch bei Verdauungs-Themen.',
      birthMonths: [],
      zodiac: ['Stier', 'Steinbock']),

  CrystalEntry(
      name: 'Septarie-Drache',
      nameEn: 'Septarian Dragon',
      formula: 'CaCO₃ + Aragonit + Calcit',
      hardness: '3-4',
      colors: ['Gelb-braun-grau'],
      crystalSystem: 'Verschieden',
      origins: ['Madagaskar'],
      spiritualEffect: 'Drachen-Energie. Mut und uralte Weisheit zugleich.',
      chakra: 'Wurzel',
      element: 'Erde',
      tags: ['Mut', 'Weisheit', 'Drachenenergie'],
      intentions: ['Mut', 'Uralte Weisheit', 'Schutz'],
      emoji: '🐲',
      displayColor: Color(0xFFD7CCC8),
      howToUse:
          'Bei wichtigen Lebens-Schritten als Kraftstein. Auf dem Altar für Schutz.',
      birthMonths: [],
      zodiac: ['Schütze', 'Löwe']),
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
