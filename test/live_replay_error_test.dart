import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/live/live_replay_library_screen.dart';

void main() {
  test('missing table is explained, not swallowed', () {
    final text = replayLoadErrorText(Exception(
        'PostgrestException(message: relation "public.live_recordings" '
        'does not exist, code: 42P01)'));
    expect(text, contains('noch nicht'));
  });

  test('network errors ask to check the connection', () {
    expect(
        replayLoadErrorText(Exception('SocketException: Failed host lookup')),
        contains('Internet'));
  });

  test('other errors give a plain message without raw exception text', () {
    final text = replayLoadErrorText(Exception('boom 500 internal'));
    expect(text, isNot(contains('boom')));
    expect(text, contains('nicht geladen'));
  });
}
