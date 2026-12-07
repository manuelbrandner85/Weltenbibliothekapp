/// What the traditions recommend for a part of the moon cycle.
class MoonDayAdvice {
  const MoonDayAdvice(this.theme, this.hint, this.tools);

  final String theme;
  final String hint;
  final String tools;
}

/// [angle] is the phase angle of the moon: 0 new moon, 180 full moon.
MoonDayAdvice moonDayAdvice(double angle) {
  final a = angle % 360;
  if (a < 22.5 || a >= 337.5) {
    return const MoonDayAdvice(
      'Neubeginn',
      'Eine gute Zeit, um dir etwas Neues vorzunehmen.',
      'Numerologie und Tarot',
    );
  }
  if (a < 157.5) {
    return const MoonDayAdvice(
      'Wachsen und aufbauen',
      'Eine gute Zeit, um Kraft zu sammeln und dranzubleiben.',
      'Chakren und Affirmationen',
    );
  }
  if (a < 202.5) {
    return const MoonDayAdvice(
      'Klarheit',
      'Eine gute Zeit, um hinzusehen und zu feiern, was gewachsen ist.',
      'Meditation und Frequenzen',
    );
  }
  return const MoonDayAdvice(
    'Loslassen',
    'Eine gute Zeit, um abzugeben, was dir nicht mehr dient.',
    'Schattenarbeit und Atem',
  );
}
