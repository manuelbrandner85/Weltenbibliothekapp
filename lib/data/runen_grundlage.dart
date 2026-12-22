// The 24 runes of the elder Futhark with their short power: one list for
// the rune oracle and the bind rune, so both speak of the same runes.

class RunenGrund {
  const RunenGrund(this.glyph, this.name, this.kraft);
  final String glyph;
  final String name;

  /// One word, e.g. "Schutz".
  final String kraft;
}

const List<RunenGrund> runenGrundlage = [
  RunenGrund('ᚠ', 'Fehu', 'Reichtum'),
  RunenGrund('ᚢ', 'Uruz', 'Urkraft'),
  RunenGrund('ᚦ', 'Thurisaz', 'Schutz'),
  RunenGrund('ᚨ', 'Ansuz', 'Inspiration'),
  RunenGrund('ᚱ', 'Raidho', 'Reise'),
  RunenGrund('ᚲ', 'Kenaz', 'Erkenntnis'),
  RunenGrund('ᚷ', 'Gebo', 'Gabe'),
  RunenGrund('ᚹ', 'Wunjo', 'Freude'),
  RunenGrund('ᚺ', 'Hagalaz', 'Wandlung'),
  RunenGrund('ᚾ', 'Nauthiz', 'Geduld'),
  RunenGrund('ᛁ', 'Isa', 'Stillstand'),
  RunenGrund('ᛃ', 'Jera', 'Ernte'),
  RunenGrund('ᛇ', 'Eihwaz', 'Transformation'),
  RunenGrund('ᛈ', 'Perthro', 'Schicksal'),
  RunenGrund('ᛉ', 'Algiz', 'Schutz'),
  RunenGrund('ᛊ', 'Sowilo', 'Sieg'),
  RunenGrund('ᛏ', 'Tiwaz', 'Mut'),
  RunenGrund('ᛒ', 'Berkano', 'Wachstum'),
  RunenGrund('ᛖ', 'Ehwaz', 'Bewegung'),
  RunenGrund('ᛗ', 'Mannaz', 'Selbst'),
  RunenGrund('ᛚ', 'Laguz', 'Intuition'),
  RunenGrund('ᛜ', 'Ingwaz', 'Reife'),
  RunenGrund('ᛞ', 'Dagaz', 'Erwachen'),
  RunenGrund('ᛟ', 'Othala', 'Heimat'),
];

/// The short power of a rune by its name, empty if unknown.
String runenKraft(String name) {
  for (final r in runenGrundlage) {
    if (r.name == name) return r.kraft;
  }
  return '';
}

/// Short explanations for words around the runes, for [Fachwort].
const runenFachwoerter = {
  'Futhark': 'So heißt das Runen-Alphabet, nach seinen ersten sechs Zeichen '
      'F, U, Th, A, R und K. Das ältere Futhark hat 24 Runen.',
  'Merkstave': 'Eine Rune, die umgekehrt liegt. Sie zeigt die schwierige '
      'Seite ihrer Bedeutung. Manche Runen sehen umgedreht gleich aus, sie '
      'haben keine Merkstave.',
  'Wyrd': 'Altes Wort für das Schicksal, das wie ein Gewebe aus allem '
      'entsteht, was schon geschehen ist.',
  'Nornen': 'Die drei Schicksalsfrauen der nordischen Sage: Urd (was war), '
      'Verdandi (was wird) und Skuld (was sein soll).',
  'Aett': 'Eine Familie aus acht Runen. Das ältere Futhark hat drei davon.',
  'Stab': 'Der senkrechte Strich, an dem bei einer Binderune alle Runen '
      'hängen.',
};
