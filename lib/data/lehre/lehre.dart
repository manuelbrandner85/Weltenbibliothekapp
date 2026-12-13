// Teachings of the secret library: a work or a topic, split into lessons
// that explain one idea in everyday words and turn it into practice.

/// One teaching, for example a classic work or a set of skills.
class Lehre {
  const Lehre({
    required this.id,
    required this.world,
    required this.title,
    required this.author,
    required this.intro,
    required this.lessons,
    this.year,
    this.textAsset,
    this.source,
    this.sourceUrl,
  });

  /// Stable key, also used to remember progress.
  final String id;

  /// materie, energie, vorhang or ursprung.
  final String world;
  final String title;
  final String author;
  final String? year;

  /// What the teaching is about and why it matters, a few sentences.
  final String intro;

  /// Full text of a public domain work, bundled or loaded from Pages.
  final String? textAsset;

  /// Where the full text comes from, shown under the reader.
  final String? source;
  final String? sourceUrl;

  final List<Lektion> lessons;
}

/// One lesson: an idea, what it means, how to use it, a small exercise.
class Lektion {
  const Lektion({
    required this.title,
    required this.kern,
    required this.erklaerung,
    required this.schritte,
    required this.beispiel,
    required this.uebung,
    this.schutz,
  });

  final String title;

  /// The core sentence. A short quote from a public domain work, or the
  /// idea in one sentence of our own.
  final String kern;

  /// What it means, in everyday words.
  final String erklaerung;

  /// How to apply it, as concrete steps.
  final List<String> schritte;

  /// One example from work or everyday life.
  final String beispiel;

  /// A small task to do today.
  final String uebung;

  /// How to notice when someone uses this on you, and protect yourself.
  final String? schutz;
}
