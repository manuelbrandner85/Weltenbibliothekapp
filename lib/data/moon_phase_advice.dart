// The eight moon phases in everyday words, with one step for the day.

class MoonAdvice {
  const MoonAdvice(this.meaning, this.today, this.question);
  final String meaning;
  final String today;
  final String question;
}

const moonPhaseAdvice = {
  'new_moon': MoonAdvice(
    'Es ist Neumond. Er steht für Stille und einen neuen Anfang.',
    'Schreib einen einzigen Wunsch für die nächsten vier Wochen auf.',
    'Was möchtest du in diesem Monat neu beginnen?',
  ),
  'waxing_crescent': MoonAdvice(
    'Die schmale Sichel wächst. Sie steht für die ersten kleinen Schritte.',
    'Mach zehn Minuten lang den ersten Schritt für etwas, das du dir vorgenommen hast.',
    'Was wäre ein Schritt, der so klein ist, dass er sicher klappt?',
  ),
  'first_quarter': MoonAdvice(
    'Der Mond ist halb voll und nimmt zu. Das steht für eine Entscheidung.',
    'Entscheide heute eine Sache, die du vor dir herschiebst. Eine kleine reicht.',
    'Was hält dich gerade auf?',
  ),
  'waxing_gibbous': MoonAdvice(
    'Der Mond ist fast voll. Das steht für Dranbleiben und Verbessern.',
    'Schau dir etwas Angefangenes an und verbessere eine Kleinigkeit daran.',
    'Was ist schon besser als vor zwei Wochen?',
  ),
  'full_moon': MoonAdvice(
    'Es ist Vollmond. Er steht für das, was jetzt sichtbar wird.',
    'Schreib drei Dinge auf, die dir in den letzten Wochen gelungen sind.',
    'Wofür bist du gerade dankbar?',
  ),
  'waning_gibbous': MoonAdvice(
    'Der Mond nimmt wieder ab. Das steht für Teilen und Weitergeben.',
    'Erzähl jemandem etwas, das du in letzter Zeit gelernt hast, oder sag Danke.',
    'Was möchtest du weitergeben?',
  ),
  'last_quarter': MoonAdvice(
    'Der Mond ist halb und nimmt ab. Das steht für Aufräumen und Loslassen.',
    'Wirf fünf Dinge weg, die du nicht mehr brauchst, oder streich einen Termin.',
    'Was darf gehen?',
  ),
  'waning_crescent': MoonAdvice(
    'Nur noch eine schmale Sichel ist da. Sie steht für Ausruhen.',
    'Geh heute eine halbe Stunde früher ins Bett, ohne Handy.',
    'Wovon brauchst du eine Pause?',
  ),
};
