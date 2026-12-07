import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/models/energie_profile.dart';
import 'package:weltenbibliothek/services/spirit_numbers.dart';
import 'package:weltenbibliothek/services/spirit_pair.dart';
import 'package:weltenbibliothek/services/spirit_people.dart';

void main() {
  test('every pair of numbers has a sentence and a question', () {
    for (var a = 1; a <= 9; a++) {
      for (var b = 1; b <= 9; b++) {
        final t = pairNumberTexts(a, b);
        expect(t, isNotNull, reason: '$a-$b');
        expect(t!.$2, endsWith('?'), reason: '$a-$b');
        expect(t, pairNumberTexts(b, a));
      }
    }
    expect(pairNumberTexts(11, 22), pairNumberTexts(2, 4));
    expect(pairNumberTexts(0, 4), isNull);
  });

  test('biorhythm wave follows its period', () {
    final birth = DateTime(1990, 3, 10);
    expect(biorhythmWave(birth, 23, birth), 0);
    expect(biorhythmWave(birth, 28, DateTime(1990, 3, 17)), closeTo(1, 1e-9));
    expect(biorhythmWave(birth, 28, DateTime(1990, 3, 31)), closeTo(-1, 1e-9));
    expect(biorhythmWord(0.1), 'im Wechsel');
    expect(biorhythmWord(0.9), 'stark');
    expect(biorhythmWord(-0.9), 'ruhig');
  });

  test('two lows mean rest, two highs never do', () {
    final birth = DateTime(1990, 3, 10);
    final seen = <PairDay>{};
    for (var i = 0; i < 700; i++) {
      final day = DateTime(2026, 1, 1 + i);
      final body = biorhythmWave(birth, 23, day);
      final heart = biorhythmWave(birth, 28, day);
      final mind = biorhythmWave(birth, 33, day);
      final result = pairDay(birth, birth, day);
      seen.add(result);
      if (body < -0.2 && heart < -0.2 && mind < 0) {
        expect(result, PairDay.rest, reason: '$day');
      }
      if (body > 0 && heart > 0) expect(result, isNot(PairDay.rest));
    }
    expect(seen, containsAll([PairDay.rest, PairDay.act, PairDay.talk]));
    expect(pairDayTexts.keys, containsAll(PairDay.values));
  });

  test('the Moon only counts with a birth time', () {
    final a = SpiritPerson(
        id: 'a', firstName: 'Anna', birthDate: DateTime(1990, 3, 10));
    final b = SpiritPerson(
        id: 'b',
        firstName: 'Ben',
        birthDate: DateTime(1988, 11, 2),
        hour: 14,
        minute: 30);
    final chartA = pairChart(a);
    final chartB = pairChart(b);
    expect(chartA.planets.containsKey('moon'), isFalse);
    expect(chartB.planets.containsKey('moon'), isTrue);
    final closest = closestPairAspects(chartA, chartB);
    expect(closest.length, lessThanOrEqualTo(3));
    for (final x in closest) {
      expect(x.personal, isTrue);
      expect(x.planetA, isNot('moon'));
      expect(x.text, isNotEmpty);
    }
  });

  test('without a birth date there is no own side', () {
    EnergieProfile profile({required bool known}) => EnergieProfile(
          username: 'test',
          firstName: 'Anna',
          lastName: 'Beispiel',
          birthDate: DateTime(1985, 5, 20),
          birthPlace: 'Wien',
          birthDateKnown: known,
        );
    expect(spiritMe(null), isNull);
    expect(spiritMe(profile(known: false)), isNull);
    expect(spiritMe(profile(known: true))?.firstName, 'Anna');
  });

  test('everyday numbers are compared with the life path', () {
    for (final thing in EverydayThing.values) {
      for (var n = 1; n <= 9; n++) {
        final same = everydayTexts(thing, n, n)!;
        final other = everydayTexts(thing, n, n % 9 + 1)!;
        expect(same.$1, isNot(other.$1));
        expect(same.$2, isNot(other.$2));
        expect(everydayTexts(thing, n, null)!.$1, contains('Geburtsdatum'));
      }
      expect(everydayTexts(thing, 0, 5), isNull);
    }
    expect(lifePathTexts(33), lifePathTexts(6));
    expect(lifePathTexts(0), isNull);
  });
}
