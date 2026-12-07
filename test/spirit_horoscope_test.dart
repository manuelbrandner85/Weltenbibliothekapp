import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/hd_coaching.dart';
import 'package:weltenbibliothek/data/spirit_tables.dart';
import 'package:weltenbibliothek/models/energie_profile.dart';
import 'package:weltenbibliothek/services/birth_chart_texts.dart';
import 'package:weltenbibliothek/services/human_design_service.dart';
import 'package:weltenbibliothek/services/natal_astrology_service.dart';
import 'package:weltenbibliothek/services/personal_transits.dart';

/// How far two longitudes are from standing at [angle] to each other.
double _miss(double a, double b, int angle) {
  final d = (a - b).abs() % 360;
  return ((d > 180 ? 360 - d : d) - angle).abs();
}

double _longitude(String planet, DateTime at) => NatalAstrology.longitudesAtJd(
    NatalAstrology.julianDayFromUtc(at.toUtc()))[planet]!;

void main() {
  test('there are always three different influences with text and dates', () {
    for (var i = 0; i < 30; i++) {
      final birth = DateTime.utc(1945 + i * 2, 1 + i % 12, 1 + i % 28, i % 24);
      final now = DateTime(2026, 12, 7 + i * 13, 9);
      final noon = DateTime(now.year, now.month, now.day, 12);
      for (final timeKnown in [true, false]) {
        final list = personalTransits(
          birthUtc: birth,
          timeKnown: timeKnown,
          latitude: 48.1,
          longitude: 11.6,
          now: now,
        );
        final natal = NatalAstrology.compute(
            birthDateUtc: birth, latitude: 48.1, longitude: 11.6);
        expect(list, hasLength(3));
        expect(list.map((t) => t.planet).toSet(), hasLength(3));
        expect(list.map((t) => t.point).toSet(), hasLength(3));
        for (final t in list) {
          if (!timeKnown) expect(t.point, isNot(anyOf('moon', 'ascendant')));
          expect(t.until.isBefore(noon.subtract(const Duration(minutes: 1))),
              isFalse);
          final at = t.point == 'ascendant'
              ? natal.ascendant!.longitude
              : natal.planets[t.point]!.longitude;
          expect(
            _miss(_longitude(t.planet, t.strongest), at, t.angle),
            lessThanOrEqualTo(
                _miss(_longitude(t.planet, noon), at, t.angle) + 0.05),
          );
          expect(t.when(now), contains('spürbar'));
        }
        expect(transitMeaning(list), contains(list.first.title));
        expect(transitStep(list), isNotEmpty);
      }
    }
  });

  test('every possible influence has a title, a text and a step', () {
    final day = DateTime(2026);
    for (final planet in kPlanetNames) {
      for (final point in [...kPlanetNames, 'ascendant']) {
        for (final angle in [0, 60, 90, 120, 180]) {
          final t = PersonalTransit(
            planet: planet,
            point: point,
            angle: angle,
            strongest: day,
            until: day,
          );
          for (final s in [t.title, t.text, t.step, t.aspectName]) {
            expect(s, isNotEmpty);
            expect(s, isNot(contains('null')));
          }
        }
      }
    }
  });

  test('the dates are told from today', () {
    PersonalTransit t(DateTime strongest, DateTime until) => PersonalTransit(
          planet: 'saturn',
          point: 'sun',
          angle: 120,
          strongest: strongest,
          until: until,
        );
    final now = DateTime(2026, 12, 7, 20);
    expect(t(DateTime(2026, 12, 12), DateTime(2027, 1, 3)).when(now),
        'Am stärksten am 12. Dezember, spürbar bis 3. Januar 2027.');
    expect(t(DateTime(2026, 12, 7), DateTime(2026, 12, 7, 13)).when(now),
        'Heute am stärksten, spürbar nur noch heute.');
    expect(t(DateTime(2026, 12, 5), DateTime(2026, 12, 9)).when(now),
        'War am 5. Dezember am stärksten, spürbar bis 9. Dezember.');
  });

  test('without a birth date there is no personal horoscope', () {
    EnergieProfile profile({required bool known, String? time}) =>
        EnergieProfile(
          username: 'test',
          firstName: 'Anna',
          lastName: 'Muster',
          birthDate: DateTime(1988, 4, 12),
          birthPlace: '',
          birthTime: time,
          birthDateKnown: known,
        );
    final now = DateTime(2026, 12, 7);
    expect(transitsForProfile(null, now), isNull);
    expect(transitsForProfile(profile(known: false), now), isNull);
    expect(transitsForProfile(profile(known: true), now), hasLength(3));
    expect(birthLocal(profile(known: true)), DateTime(1988, 4, 12, 12));
    expect(birthLocal(profile(known: true, time: '07:35')),
        DateTime(1988, 4, 12, 7, 35));
  });

  test('without a birth time a planet can have two signs', () {
    var two = 0;
    for (var d = 1; d <= 28; d++) {
      final noon = DateTime.utc(1990, 2, d, 12);
      expect(possibleSigns('moon', noon, timeKnown: true), hasLength(1));
      final signs = possibleSigns('moon', noon, timeKnown: false);
      if (signs.length == 2) two++;
      expect(signs.length, lessThan(3));
    }
    // The moon changes its sign about every two and a half days.
    expect(two, inInclusiveRange(9, 14));
  });

  test('birth chart and Human Design texts are complete', () {
    for (var s = 0; s < 12; s++) {
      expect(natalMeaning(s, moon: s, ascendant: s), contains(kZodiacSigns[s]));
      expect(natalMeaning(s), isNot(contains('Mond')));
      expect(natalStep(s), isNotEmpty);
    }
    List<Object?> keys(String category) => [
          for (final r
              in spiritTableFallback('hd_meanings', category: category))
            r['key'],
        ];
    for (final type in kHdTypeLabels.keys) {
      for (final authority in kHdAuthorityLabels.keys) {
        expect(hdMeaning(type, authority), isNot(contains('null')));
        expect(keys('authority'), contains(authority));
      }
      expect(hdStep(type), isNotEmpty);
      expect(keys('type'), contains(type));
      expect(hdCoaching.where((c) => c.key == type), hasLength(1));
    }
    expect(hdProfileText('6/2'), allOf(contains('Vorbild'), contains('Natur')));
  });
}
