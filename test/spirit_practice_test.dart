import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/guided_sessions.dart';
import 'package:weltenbibliothek/data/spirit_practice.dart';
import 'package:weltenbibliothek/models/frequency_preset.dart';
import 'package:weltenbibliothek/services/practice_audio.dart';
import 'package:weltenbibliothek/services/tone_wav.dart';

void main() {
  test('clock runs by end time and survives a pause', () {
    final t = DateTime(2026, 12, 7, 12);
    final clock = PracticeClock(const Duration(minutes: 2))..start(t);
    expect(clock.secondsLeft(t.add(const Duration(seconds: 30))), 90);
    clock.pause(t.add(const Duration(seconds: 30)));
    expect(clock.running, isFalse);
    expect(clock.secondsLeft(t.add(const Duration(hours: 1))), 90);
    clock.start(t.add(const Duration(hours: 1)));
    expect(clock.secondsLeft(t.add(const Duration(hours: 2))), 0);
    expect(clock.progress(t.add(const Duration(hours: 2))), 1);
    expect(clockText(65), '1:05');
  });

  test('volume fades only at the end', () {
    expect(fadedVolume(0.6, 60), 0.6);
    expect(fadedVolume(0.6, 0), 0);
    expect(fadedVolume(0.6, 5), closeTo(0.2, 0.001));
  });

  test('streak counts real days, today may still be open', () {
    final now = DateTime(2026, 3, 30, 8);
    // Summer time starts on 29 March 2026.
    expect(practiceStreak(['2026-03-28', '2026-03-29'], now), 2);
    expect(
        practiceStreak(['2026-03-28', '2026-03-29', '2026-03-30'], now), 3);
    expect(practiceStreak(['2026-03-28'], now), 0);
    expect(practiceStreak([], now), 0);
    expect(daysBetween(DateTime(2026, 3, 28, 23), now), 2);
    expect(dayKey(DateTime(2026, 1, 5)), '2026-01-05');
  });

  test('affirmations fit the typed words', () {
    expect(affirmationsFor('Ich habe Angst vor morgen').first.label,
        'Angst oder Sorge');
    expect(affirmationsFor('xyz'), isEmpty);
    expect(affirmationsFor(''), isEmpty);
    expect(needsHelpNow('Ich will nicht mehr leben'), isTrue);
    expect(needsHelpNow('Ich bin müde'), isFalse);
  });

  test('every wish leads to known runes and back', () {
    for (final w in runeWishes) {
      expect(w.runes, everyElement(isIn(galdrSpoken.keys)));
      expect(wishOfRunes(w.runes), isNotNull);
    }
    expect(galdrSpoken, hasLength(24));
    expect(runesForWish('xyz'), isEmpty);
    expect(wishOfRunes(const []), isNull);
  });

  test('themes, goals and sessions are complete', () {
    for (final t in mantraThemes) {
      expect(mantraOf(t).pronunciation, isNotEmpty, reason: t.label);
    }
    for (final g in frequencyGoals) {
      expect(FrequencyPreset.getById(g.presetId), isNotNull, reason: g.label);
    }
    for (final s in guidedMeditations) {
      expect(guidedWords.containsKey(s.key), isTrue, reason: s.key);
    }
    expect(journeyBpm.keys.toSet(), builtInJourneys.keys.toSet());
    expect(builtInJourneys.values, everyElement(hasLength(5)));
    expect(shapeWords, hasLength(16));
  });

  test('yoga sequences only use known poses', () {
    final poses = {for (final g in yogaGoals) ...g.poses};
    for (final g in yogaGoals) {
      expect(g.flow, everyElement(isIn(poses)), reason: g.label);
    }
  });

  test('check-in names the lowest area', () {
    const now = {
      'body': 8,
      'mind': 5,
      'soul': 5,
      'relations': 3,
      'purpose': 6,
    };
    final note = checkInNote(now, {...now, 'relations': 2});
    expect(note.meaning, contains('3 von 10'));
    expect(note.meaning, contains('besser als beim letzten Mal'));
    expect(checkInNote({for (final k in now.keys) k: 5}).meaning,
        contains('Alle fünf Bereiche'));
  });

  test('binaural tone is a stereo WAV that loops without a jump', () {
    final wav = binauralWav(7.83);
    final b = ByteData.sublistView(wav);
    expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
    expect(b.getUint16(22, Endian.little), 2);
    expect(wav.length, 44 + 100 * 8000 * 4);
    // The frame after the last one would be zero again on both sides.
    final last = wav.length - 4;
    expect(b.getInt16(last, Endian.little).abs(), lessThan(2500));
    expect(b.getInt16(last + 2, Endian.little),
        closeTo(-b.getInt16(44 + 6, Endian.little), 2));
  });
}
