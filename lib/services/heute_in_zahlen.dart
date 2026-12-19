// "Heute in Zahlen": the arithmetic behind the numerology screen.
//
// Pure functions so the numbers and their written-out derivation can be
// tested. Convention (classic Pythagorean numerology):
//   * a number is reduced by repeated digit sums until one digit is left,
//   * 11, 22 and 33 ("master numbers") are kept and not reduced further,
//   * the day number sums ALL digits of DD.MM.YYYY,
//   * hour 0 counts as 24 and minute 0 as 60, because 0 carries no meaning
//     in numerology,
//   * the "now" number reduces day + hour + minute.

/// True for the master numbers 11, 22 and 33.
bool isMasterNumber(int n) => n == 11 || n == 22 || n == 33;

int _digitTotal(int n) =>
    n.abs().toString().split('').map(int.parse).fold(0, (a, b) => a + b);

/// Repeated digit sum down to 1..9, keeping 11, 22 and 33.
int reduceNumber(int n) {
  var s = n.abs();
  while (s > 9 && !isMasterNumber(s)) {
    s = _digitTotal(s);
  }
  return s;
}

/// Written-out reduction steps of [n], e.g. 23 -> "2+3 = 5".
/// Empty when [n] is already final.
String _reductionTail(int n) {
  final steps = <String>[];
  var s = n;
  while (s > 9 && !isMasterNumber(s)) {
    final next = _digitTotal(s);
    steps.add('${s.toString().split('').join('+')} = $next');
    s = next;
  }
  return steps.join(' → ');
}

String _finalNote(int n) =>
    isMasterNumber(n) ? ' (Meisterzahl, bleibt stehen)' : '';

/// Hour as counted here: 1..24 (midnight = 24).
int countedHour(DateTime t) => t.hour == 0 ? 24 : t.hour;

/// Minute as counted here: 1..60 (full hour = 60).
int countedMinute(DateTime t) => t.minute == 0 ? 60 : t.minute;

String _dateDigits(DateTime t) =>
    '${t.day.toString().padLeft(2, '0')}${t.month.toString().padLeft(2, '0')}'
    '${t.year.toString().padLeft(4, '0')}';

/// Day number: all digits of the date added up, then reduced.
int dayNumber(DateTime t) =>
    reduceNumber(_digitTotal(int.parse(_dateDigits(t))));

int hourNumber(DateTime t) => reduceNumber(countedHour(t));

int minuteNumber(DateTime t) => reduceNumber(countedMinute(t));

/// The big "JETZT" number: day + hour + minute, reduced.
int nowNumber(DateTime t) =>
    reduceNumber(dayNumber(t) + hourNumber(t) + minuteNumber(t));

/// "1+9+1+2+2+0+2+6 = 23 → 2+3 = 5" for 19.12.2026.
String dayPath(DateTime t) {
  final digits = _dateDigits(t).split('');
  final total = digits.map(int.parse).fold(0, (a, b) => a + b);
  final tail = _reductionTail(total);
  final head = '${digits.join('+')} = $total';
  return (tail.isEmpty ? head : '$head → $tail') +
      _finalNote(reduceNumber(total));
}

String _singlePath(int n) {
  if (n <= 9) return '$n ist schon einstellig';
  if (isMasterNumber(n)) return '$n ist eine Meisterzahl und bleibt stehen';
  return _reductionTail(n) + _finalNote(reduceNumber(n));
}

String hourPath(DateTime t) {
  final note = t.hour == 0 ? 'Mitternacht zählt als 24: ' : '';
  return note + _singlePath(countedHour(t));
}

String minutePath(DateTime t) {
  final note = t.minute == 0 ? 'Volle Stunde zählt als 60: ' : '';
  return note + _singlePath(countedMinute(t));
}

String nowPath(DateTime t) {
  final d = dayNumber(t), h = hourNumber(t), m = minuteNumber(t);
  final total = d + h + m;
  final tail = _reductionTail(total);
  final head = 'Tag $d + Stunde $h + Minute $m = $total';
  return (tail.isEmpty ? head : '$head → $tail') +
      _finalNote(reduceNumber(total));
}

/// What each number is, in plain words.
const String dayExplanation =
    'Alle Ziffern des heutigen Datums werden zusammengezählt. Ist das '
    'Ergebnis mehrstellig, zählt man dessen Ziffern wieder zusammen, bis eine '
    'Ziffer von 1 bis 9 übrig bleibt. 11, 22 und 33 bleiben als '
    '"Meisterzahlen" stehen. Die Tageszahl gilt den ganzen Tag.';

const String hourExplanation =
    'Die aktuelle Stunde (1 bis 24), genauso auf eine Ziffer gebracht. '
    'Mitternacht zählt als 24, weil die 0 in der Zahlenlehre keine Bedeutung '
    'hat. Die Zahl wechselt zu jeder vollen Stunde.';

const String minuteExplanation =
    'Die aktuelle Minute (1 bis 60), genauso auf eine Ziffer gebracht. Zur '
    'vollen Stunde zählt die Minute als 60. Die Zahl wechselt jede Minute.';

const String nowExplanation =
    'Tageszahl, Stundenzahl und Minutenzahl werden addiert und wieder auf '
    'eine Ziffer gebracht. Darum ändert sie sich mit der Uhrzeit.';

const String numerologyNote =
    'Zahlenlehre (Numerologie) ist eine alte Deutungstradition. Die Rechnung '
    'ist einfache Mathematik. Die Bedeutungen der Zahlen sind überliefert und '
    'nicht wissenschaftlich belegt.';

/// Traditional meanings, kept short.
const Map<int, String> numberMeanings = {
  1: 'Aufbruch · Neubeginn · Wille',
  2: 'Zweiheit · Wahl · Spiegel',
  3: 'Ausdruck · Schöpfung · Dreiheit',
  4: 'Ordnung · Fundament · Erde',
  5: 'Wandel · Freiheit · Bewegung',
  6: 'Harmonie · Fürsorge · Liebe',
  7: 'Innenschau · Nachdenken · Geheimnis',
  8: 'Kraft · Umsetzung · Ausgleich',
  9: 'Vollendung · Loslassen · Weite',
  11: 'Meisterzahl: Eingebung · Feingefühl',
  22: 'Meisterzahl: große Pläne umsetzen',
  33: 'Meisterzahl: Lehren · Mitgefühl',
};

String meaningOf(int n) => numberMeanings[n] ?? '–';
