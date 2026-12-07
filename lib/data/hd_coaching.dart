// Exercises per Human Design type.

class HdCoaching {
  /// Key as in `HumanDesignResult.type`.
  final String key;
  final String typ;
  final String emoji;
  final String strategie;
  final String autoritaet;
  final List<String> uebungen;
  const HdCoaching({
    required this.key,
    required this.typ,
    required this.emoji,
    required this.strategie,
    required this.autoritaet,
    required this.uebungen,
  });
}

const List<HdCoaching> hdCoaching = [
  HdCoaching(
    key: 'generator',
    typ: 'Generator',
    emoji: '⚡',
    strategie: 'Reagieren auf das, was auftaucht',
    autoritaet: 'Sakrale Autorität (Bauchgefühl, "uh-huh" / "uh-uh")',
    uebungen: [
      'Heute 3x: vor einer Entscheidung warten, bis Bauch ein "Ja" oder "Nein" signalisiert',
      'Spüre den Sakralen Klang in Konversationen — antworte mit "mhh" statt schnellem Wort',
      'Abends: 3 Dinge notieren, die heute Frustration vs. Befriedigung gebracht haben',
      'Tu eine Sache nur, weil du Lust hast — ohne Begründung',
    ],
  ),
  HdCoaching(
    key: 'manifesting_generator',
    typ: 'Manifesting Generator',
    emoji: '🔥',
    strategie: 'Reagieren UND Informieren',
    autoritaet: 'Sakral + Schnelligkeit zwischen Schritten',
    uebungen: [
      'Vor einem Sprung in neue Tätigkeit: Bezugspersonen kurz informieren',
      'Erlaube dir Multi-Tasking ohne schlechtes Gewissen',
      'Frage dich: "Bin ich noch dran an dem ursprünglichen Thema oder bin ich abgesprungen?"',
      'Lass eine Sache mitten drin liegen — das ist okay',
    ],
  ),
  HdCoaching(
    key: 'manifestor',
    typ: 'Manifestor',
    emoji: '🚀',
    strategie: 'Informieren BEVOR du handelst',
    autoritaet: 'Emotional ODER Splenisch',
    uebungen: [
      'Heute 1x klar informieren, was du als nächstes tust (auch wenn niemand fragt)',
      'Spüre nach: wo erlaubt der Körper, wo zieht er sich zusammen',
      'Praktiziere "Ich initiiere" — ohne Schuldgefühl wenn andere zucken',
      'Schaffe heute 30 Min reine Ruhepausen (Manifestoren brauchen mehr Pause als sie denken)',
    ],
  ),
  HdCoaching(
    key: 'projector',
    typ: 'Projector',
    emoji: '🎯',
    strategie: 'Auf Einladung warten',
    autoritaet: 'Splenisch / Emotional / Ego / Self-Projected',
    uebungen: [
      'Heute mindestens 1x: NICHT von dir aus initiieren, sondern eingeladen werden',
      'Beobachte Energien anderer — du siehst Muster, die sie selbst nicht sehen',
      '2 Stunden Energie-Sparen pro Tag aktiv einplanen (Projektoren erschöpfen schnell)',
      'Frage: "Wem wurde ich heute eingeladen, einen Spiegel zu sein?"',
    ],
  ),
  HdCoaching(
    key: 'reflector',
    typ: 'Reflector',
    emoji: '🌙',
    strategie: 'Mondzyklus abwarten (28 Tage) bei großen Entscheidungen',
    autoritaet: 'Lunar (Mondzyklus-Reflexion)',
    uebungen: [
      'Notiere heute: welche Umgebung lädt dich auf, welche entzieht?',
      'Bei wichtiger Entscheidung: warte einen kompletten Mondzyklus, beobachte das Bild',
      'Lass dich heute von einem unerwarteten Ort/Mensch überraschen',
      'Du spiegelst die Umgebung — was siehst du gerade in dir, was nicht "deins" ist?',
    ],
  ),
];
