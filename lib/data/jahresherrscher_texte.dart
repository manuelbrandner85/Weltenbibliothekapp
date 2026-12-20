// What the seven classical planets stand for as lord of the year. Same order
// as jahresherrscherNamen.

class HerrscherText {
  const HerrscherText(this.thema, this.text, this.schritt);

  /// After "Er steht für".
  final String thema;
  final String text;

  /// One small thing to do.
  final String schritt;
}

const herrscherTexte = [
  HerrscherText(
    'Ausstrahlung und Mut',
    'Die Sonne macht sichtbar. In so einem Jahr darfst du dich zeigen und '
        'sagen, was du willst. Andere schauen eher zu dir hin. Achte darauf, '
        'dass auch sie ihren Platz bekommen.',
    'Zeig heute jemandem etwas, auf das du stolz bist.',
  ),
  HerrscherText(
    'Gefühl und Geborgenheit',
    'Der Mond wechselt schnell, und so ein Jahr kann es auch. Deine Stimmung '
        'ist ein guter Ratgeber, wenn du ihr zuhörst. Wichtig sind Schlaf, '
        'Essen und Menschen, bei denen du dich sicher fühlst.',
    'Frag dich heute dreimal, wie es dir gerade geht, und sei ehrlich.',
  ),
  HerrscherText(
    'Denken, Reden und Lernen',
    'Merkur liebt Worte und Wege. In so einem Jahr klärst du viel im '
        'Gespräch. Verträge, Nachrichten und Lernen brauchen deine '
        'Aufmerksamkeit. Lies lieber einmal öfter nach.',
    'Beantworte heute eine Nachricht, die schon zu lange wartet.',
  ),
  HerrscherText(
    'Liebe, Freude und Schönes',
    'Venus bringt Menschen zusammen. In so einem Jahr zählen Nähe, Genuss '
        'und ein freundlicher Ton. Es ist leichter, sich zu versöhnen. Pass '
        'auf, dass du nicht nur aus Höflichkeit Ja sagst.',
    'Sag heute einem Menschen, was du an ihm magst.',
  ),
  HerrscherText(
    'Kraft, Mut und Streit',
    'Mars gibt Schwung. In so einem Jahr kannst du viel anpacken und klare '
        'Grenzen ziehen. Die Kraft braucht ein Ziel, sonst wird sie zu Ärger. '
        'Bewegung hilft dabei sehr.',
    'Erledige heute als Erstes das, was du am liebsten schieben würdest.',
  ),
  HerrscherText(
    'Wachsen, Glück und Sinn',
    'Jupiter macht weit. So ein Jahr lädt dich ein, größer zu denken, zu '
        'reisen oder etwas Neues zu lernen. Hilfe kommt leichter, wenn du '
        'danach fragst. Versprich nur, was du auch halten kannst.',
    'Schreib heute auf, was du lernen würdest, wenn es nur Freude machen soll.',
  ),
  HerrscherText(
    'Geduld, Ordnung und Verantwortung',
    'Saturn mag es langsam und gründlich. So ein Jahr fühlt sich manchmal '
        'nach Arbeit an. Was du jetzt sauber aufbaust, hält lange. Teil dir '
        'deine Kraft gut ein und streich, was nicht sein muss.',
    'Streich heute eine Sache von deiner Liste, die nicht wichtig ist.',
  ),
];
