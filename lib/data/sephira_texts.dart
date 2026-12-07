// The personal Sephira in everyday words, and a path that belongs to it.

import '../widgets/lesson_series_screen.dart';
import 'kabbalah_paths_22.dart';

class SephiraText {
  const SephiraText(this.name, this.meaning, this.step);

  /// As spelled in [kabbalahPaths22].
  final String name;
  final String meaning;
  final String step;
}

/// Sephira 1 to 9. The life path never leads to the tenth.
const sephiraTexts = [
  SephiraText(
    'Kether',
    'Du suchst gern den Sinn hinter den Dingen und siehst das Ganze.',
    'Setz dich fünf Minuten still hin und frag dich: Worum geht es mir eigentlich?',
  ),
  SephiraText(
    'Chokmah',
    'Dir kommen Ideen oft plötzlich. Du bringst gern etwas in Gang.',
    'Schreib die nächste Idee sofort auf und mach noch heute den ersten Schritt.',
  ),
  SephiraText(
    'Binah',
    'Du willst verstehen und gibst den Dingen eine Form.',
    'Nimm eine unklare Sache und schreib sie in drei Schritten auf.',
  ),
  SephiraText(
    'Chesed',
    'Du gibst gern und hast ein großes Herz. Achte darauf, dass genug für dich bleibt.',
    'Tu jemandem einen kleinen Gefallen, ohne etwas dafür zu erwarten.',
  ),
  SephiraText(
    'Geburah',
    'Du hast Kraft und kannst klare Grenzen ziehen.',
    'Sag heute zu einer Sache freundlich und klar Nein.',
  ),
  SephiraText(
    'Tipheret',
    'Du suchst die Mitte und kannst zwischen Gegensätzen vermitteln.',
    'Mach heute eine Sache schön: den Tisch, dein Zimmer oder eine Nachricht.',
  ),
  SephiraText(
    'Netzach',
    'Du lebst aus dem Gefühl und bleibst an dem dran, was du liebst.',
    'Nimm dir 15 Minuten für etwas, das du nur aus Freude tust.',
  ),
  SephiraText(
    'Hod',
    'Du denkst genau und findest gute Worte.',
    'Erklär jemandem in drei Sätzen, was dich gerade beschäftigt.',
  ),
  SephiraText(
    'Yesod',
    'Du spürst viel zwischen den Zeilen. Träume und Bilder sind dir wichtig.',
    'Schreib morgen früh den ersten Gedanken oder Traum auf. Leg heute Abend Stift und Papier bereit.',
  ),
];

/// A path that starts or ends at [sephira], another one every day.
LessonSeriesEntry kabbalahPathOfTheDay(String sephira, DateTime day) {
  final paths =
      kabbalahPaths22.where((p) => p.subtitle.contains(sephira)).toList();
  return paths[DateTime.utc(day.year, day.month, day.day)
          .difference(DateTime.utc(2024))
          .inDays %
      paths.length];
}
