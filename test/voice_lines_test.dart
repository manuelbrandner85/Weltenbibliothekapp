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
      // Short mantras taken over from the former library have no recording
      // yet; the device voice reads them.
      ...mantraLibrary
          .where((m) => !_ohneAufnahme.contains(m.id))
          .map(mantraStimme),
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

const _ohneAufnahme = {
  'om-dum',
  'om-aim-sarasvatyei-namaha',
  'om-krim-kalikayei-namaha',
  'om-namo-narayanaya',
  'om-namo-bhagavate-vasudevaya',
  'hare-krishna-hare-krishna',
  'om-sri-ramaya-namaha',
  'om-sri-hanumate-namaha',
  'om-suryaya-namaha',
  'om-chandraya-namaha',
  'om-tryambakam-yajamahe-sugandhim',
  'asato-ma-sad-gamaya',
  'aham-brahmasmi',
  'tat-tvam-asi',
  'om-ah-hum-vajra',
  'om-a-ra-pa',
  'tayata-om-bekandze-bekandze',
  'gate-gate-paragate-parasamgate',
  'namu-amida-butsu',
  'namu-myoho-renge-kyo',
};
