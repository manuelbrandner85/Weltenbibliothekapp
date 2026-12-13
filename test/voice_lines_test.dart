import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/deity_questions.dart';
import 'package:weltenbibliothek/data/guided_sessions.dart';
import 'package:weltenbibliothek/data/mantras_extended.dart';
import 'package:weltenbibliothek/data/spirit_practice.dart';
import 'package:weltenbibliothek/data/voice_lines.dart';
import 'package:weltenbibliothek/widgets/mantra_stimme.dart';

void main() {
  test('every deity and every guided step has a recording', () {
    expect({...deityLines.keys, ...deityLinesNeu.keys},
        deityQuestions.keys.toSet());
    for (final text in [
      ...deityLines.values.expand((l) => l),
      ...deityLinesNeu.values.expand((l) => l),
      ...mantraLibrary.map(mantraStimme),
      ...guidedMeditations.expand((s) => s.steps).map((s) => s.text),
      ...galdrSpoken.values,
    ]) {
      expect(hasVoice(text), isTrue, reason: text);
      expect(File(voiceFile(text)).existsSync(), isTrue, reason: text);
    }
  });

  test('a text without a recording is left to the device', () {
    expect(hasVoice('Das hat niemand gesprochen.'), isFalse);
  });
}
