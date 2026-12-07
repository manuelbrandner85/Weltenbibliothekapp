// What the user has found out about himself: chakra scan, archetype, signs.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/archetypes_12.dart';
import '../data/chakra_program_7.dart';
import '../models/energie_profile.dart';
import 'natal_astrology_service.dart';
import 'spirit_calculations/archetype_engine.dart';
import 'spirit_calculations/chakra_engine.dart';
import 'timezone_helper.dart';

String _plain(String text) => text.replaceAll(' — ', ', ');

// ── Chakras ────────────────────────────────────────────────────────────────

const _chakraThemes = [
  'Sicherheit und Halt',
  'Freude, Gefühle und Kreativität',
  'Willen und Selbstwert',
  'Nähe und Mitgefühl',
  'Ausdruck und Ehrlichkeit',
  'Klarheit und Intuition',
  'Ruhe und Verbundenheit',
];

const _chakraSteps = [
  'Stell dich zwei Minuten hin und spür beide Füße fest auf dem Boden.',
  'Beweg deine Hüften zu einem Lied, das du magst.',
  'Triff heute eine kleine Entscheidung, ohne jemanden zu fragen.',
  'Leg eine Hand auf die Brust und atme zehnmal ruhig ein und aus.',
  'Sag heute einen Satz, den du sonst herunterschluckst. Ruhig und freundlich.',
  'Schließ drei Minuten die Augen und schreib danach deinen ersten Gedanken auf.',
  'Setz dich drei Minuten still hin, ohne Handy und ohne Musik.',
];

const _chakraTools = [
  'Erdung',
  'Yoga Asanas',
  'Affirmationen',
  'Meditation',
  'Mantras',
  'Meditation',
  'Meditation',
];

/// What helps with chakra [number] (1 root to 7 crown).
class ChakraHelp {
  ChakraHelp(this.number);

  final int number;

  Map<String, dynamic> get _chakra => ChakraEngine.getAllChakras()[number]!;

  String get name => _chakra['name'] as String;
  String get affirmation => _chakra['affirmation'] as String;
  String get theme => _chakraThemes[number - 1];
  String get step => _chakraSteps[number - 1];
  String get tool => _chakraTools[number - 1];
  String get question => _plain(chakraProgram7[number - 1].reflection);

  /// Null for the crown: silence instead of a mantra.
  String? get mantra => RegExp(r'Mantra ([A-Z]+)')
      .firstMatch(chakraProgram7[number - 1].subtitle)
      ?.group(1);

  /// Step with mantra and affirmation.
  String get today {
    final sound = mantra == null ? 'Sag' : 'Sprich dazu „$mantra“ und sag';
    return '$step $sound dir den Satz: „$affirmation.“';
  }
}

class ChakraScan {
  const ChakraScan(this.scores, this.at);

  /// Chakra 1 to 7 and its points, 0 to 100.
  final Map<int, int> scores;
  final DateTime? at;

  int get weakest =>
      scores.keys.reduce((a, b) => scores[b]! < scores[a]! ? b : a);
  int get strongest =>
      scores.keys.reduce((a, b) => scores[b]! > scores[a]! ? b : a);
  ChakraHelp get help => ChakraHelp(weakest);

  String get meaning {
    final low = scores[weakest]!;
    if (low == scores[strongest]) {
      return 'Nach deinen Antworten sind alle sieben Chakren gleich stark. '
          'Du kannst bei der Wurzel anfangen, dort geht es um ${help.theme}.';
    }
    final value = '${help.name} ($low von 100 Punkten)';
    return low >= 75
        ? 'Nach deinen Antworten sind alle sieben Chakren stark. Am ehesten '
            'freut sich dein $value über Pflege. Dort geht es um ${help.theme}.'
        : 'Nach deinen Antworten braucht dein $value gerade am meisten '
            'Aufmerksamkeit. Dort geht es um ${help.theme}.';
  }
}

const _scanKey = 'chakra_scans_v1';

ChakraScan? parseChakraScan(String raw) {
  try {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final values = (map['scores'] as Map).values.toList();
    if (values.length != 7) return null;
    return ChakraScan(
      {
        for (var i = 0; i < 7; i++)
          i + 1: ((values[i] as num) * 100).round().clamp(0, 100),
      },
      DateTime.tryParse('${map['ts']}'),
    );
  } catch (_) {
    return null;
  }
}

/// Newest real scan, or null.
Future<ChakraScan?> loadLatestChakraScan() async {
  final prefs = await SharedPreferences.getInstance();
  for (final raw in prefs.getStringList(_scanKey) ?? const <String>[]) {
    final scan = parseChakraScan(raw);
    if (scan != null) return scan;
  }
  return null;
}

// ── Archetype ──────────────────────────────────────────────────────────────

const _archetypeKey = 'archetype_quiz_result_v1';

/// Order of `archetypes12` to the numbers of [ArchetypeEngine].
const _archetypeNumbers = [1, 9, 6, 10, 3, 7, 4, 12, 11, 5, 2, 8];

const _archetypeSteps = [
  'Schreib drei Dinge auf, die heute gut sind, und eine Sache, die du klären willst.',
  'Sag heute einmal offen deine Meinung, auch wenn andere es anders sehen.',
  'Mach heute eine Pause, bevor du müde wirst. Auch das braucht Mut.',
  'Tu heute zuerst etwas für dich und erst dann etwas für andere.',
  'Geh heute einen Weg, den du noch nie gegangen bist.',
  'Sag einem Menschen, was du an ihm schön findest. Und dir selbst auch.',
  'Such dir eine Regel aus, die dich stört, und überleg dir eine bessere.',
  'Arbeite zehn Minuten an einer Idee. Sie darf unfertig bleiben.',
  'Gib heute eine Aufgabe ab und lass sie jemanden auf seine Art machen.',
  'Schreib auf, was du ändern willst, und mach heute den ersten kleinen Schritt.',
  'Nimm etwas, das du längst weißt, und setz es heute einmal um.',
  'Mach heute fünf Minuten lang etwas nur aus Spaß.',
];

class ArchetypeResult {
  const ArchetypeResult(this.tied, this.at);

  /// Strongest types, more than one if they are level. Order of `archetypes12`.
  final List<int> tied;
  final DateTime? at;

  int get index => tied.first;
  static String nameOf(int index) => archetypes12[index].title.split(' — ').last;

  String get name => tied.map(nameOf).join(' und ');

  /// Number in [ArchetypeEngine].
  int get number => _archetypeNumbers[index];
  String get about => archetypes12[index].meaning;
  String get question => _plain(archetypes12[index].reflection);
  String get affirmation => ArchetypeEngine.affirmation(number);
  String get step => _archetypeSteps[index];
  String get today => '$step Dein Satz dazu: „$affirmation.“';
}

ArchetypeResult? parseArchetypeResult(String? raw) {
  if (raw == null) return null;
  try {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final tied = [for (final i in map['tied'] as List) (i as num).toInt()];
    if (tied.isEmpty || tied.any((i) => i < 0 || i > 11)) return null;
    return ArchetypeResult(tied, DateTime.tryParse('${map['at']}'));
  } catch (_) {
    return null;
  }
}

Future<ArchetypeResult?> loadArchetypeResult() async =>
    parseArchetypeResult((await SharedPreferences.getInstance())
        .getString(_archetypeKey));

Future<void> saveArchetypeResult(ArchetypeResult result) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
    _archetypeKey,
    jsonEncode({'tied': result.tied, 'at': result.at?.toIso8601String()}),
  );
}

// ── Sun and moon sign ──────────────────────────────────────────────────────

/// Sign of 'sun' or 'moon' at birth. Two names if the birth time is missing
/// and the sign changed on that day.
List<String> birthSigns(EnergieProfile p, String planet) {
  final time = p.birthTimeUnknown
      ? null
      : RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(p.birthTime ?? '');
  final minute = time == null
      ? null
      : int.parse(time.group(1)!) * 60 + int.parse(time.group(2)!);
  final d = p.birthDate;
  String at(int minute, int shift) => kZodiacSigns[NatalAstrology.compute(
        birthDateUtc: TimezoneHelper.birthMomentUtc(
          local: DateTime.utc(d.year, d.month, d.day, 0, minute),
          latitude: p.birthLatitude,
          longitude: p.birthLongitude,
          storedOffsetHours: p.timezoneOffsetHours,
        ).add(Duration(minutes: shift)),
      ).planets[planet]!.sign];
  final known = minute != null;
  // A few minutes either way: birth times are rarely exact.
  return {
    at(minute ?? 0, known ? -10 : 0),
    at(minute ?? 1439, known ? 10 : 0),
  }.toList();
}

// ── Personal year ──────────────────────────────────────────────────────────

const _years = [
  'ein Jahr für Anfänge',
  'ein Jahr für Geduld und Beziehungen',
  'ein Jahr für Freude und Ausdruck',
  'ein Jahr für Ordnung und Aufbau',
  'ein Jahr für Veränderung',
  'ein Jahr für Familie und Zuhause',
  'ein Jahr für Ruhe und Nachdenken',
  'ein Jahr für Arbeit und Geld',
  'ein Jahr zum Abschließen',
];

const _weekSteps = [
  'Nimm dir diese Woche eine Sache vor, die du schon lange beginnen willst. Leg heute den Tag dafür fest.',
  'Verabrede dich diese Woche mit einem Menschen, der dir guttut. Schreib ihm heute.',
  'Mach diese Woche etwas Kreatives nur für dich. Leg heute bereit, was du dafür brauchst.',
  'Bring diese Woche eine Ecke deines Lebens in Ordnung. Fang heute mit zehn Minuten an.',
  'Probier diese Woche etwas aus, das du noch nie gemacht hast. Such es dir heute aus.',
  'Plan diese Woche einen gemütlichen Abend zu Hause. Such heute den Tag aus.',
  'Halte dir diese Woche eine Stunde ganz für dich frei. Trag sie heute ein.',
  'Klär diese Woche eine Geld- oder Arbeitsfrage. Schreib sie heute in einem Satz auf.',
  'Bring diese Woche eine alte Sache zu Ende. Such sie dir heute aus.',
];

int _oneDigit(int n) =>
    n < 10 ? n : _oneDigit(n ~/ 10 + n % 10);

String personalYearText(int year) => _years[_oneDigit(year) - 1];
String personalYearStep(int year) => _weekSteps[_oneDigit(year) - 1];
