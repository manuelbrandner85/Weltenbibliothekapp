import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/voice_message_sender.dart';

void main() {
  const rec = VoiceRecording('/tmp/a.aac', Duration(seconds: 7));

  test('uploads, posts and ends idle; the file is deleted', () async {
    final deleted = <String>[];
    final posted = <String>[];
    final phases = <VoiceSendPhase>[];
    final sender = VoiceMessageSender(
      upload: (path, onProgress) async {
        onProgress(0.5);
        onProgress(1);
        return 'https://x/voice.aac';
      },
      post: (url, d) async => posted.add('$url ${d.inSeconds}'),
      cleanup: (p) async => deleted.add(p),
    );
    sender.addListener(() => phases.add(sender.phase));

    expect(await sender.send(rec), isTrue);
    expect(posted, ['https://x/voice.aac 7']);
    expect(sender.phase, VoiceSendPhase.idle);
    expect(sender.pending, isNull);
    expect(deleted, ['/tmp/a.aac']);
    expect(phases, contains(VoiceSendPhase.uploading));
    expect(phases, contains(VoiceSendPhase.sending));
  });

  test('a hanging upload ends in failed with a message, not a spinner',
      () async {
    final sender = VoiceMessageSender(
      upload: (path, onProgress) => Completer<String>().future,
      post: (url, d) async {},
      uploadTimeout: const Duration(milliseconds: 20),
    );
    expect(await sender.send(rec), isFalse);
    expect(sender.phase, VoiceSendPhase.failed);
    expect(sender.busy, isFalse);
    expect(sender.error, contains('dauert zu lange'));
    expect(sender.pending, same(rec));
  });

  test('retry after a failed post does not upload again', () async {
    var uploads = 0;
    var posts = 0;
    final sender = VoiceMessageSender(
      upload: (path, onProgress) async {
        uploads++;
        return 'https://x/v.aac';
      },
      post: (url, d) async {
        posts++;
        if (posts == 1) throw Exception('server down');
      },
    );
    expect(await sender.send(rec), isFalse);
    expect(sender.phase, VoiceSendPhase.failed);
    expect(await sender.retry(), isTrue);
    expect(uploads, 1);
    expect(posts, 2);
    expect(sender.phase, VoiceSendPhase.idle);
  });

  test('worker errors become clear German messages', () {
    expect(
        VoiceMessageSender.describeError(const VoiceUploadException(401, '')),
        contains('nicht angemeldet'));
    expect(
        VoiceMessageSender.describeError(const VoiceUploadException(413, '')),
        contains('zu groß'));
    expect(
        VoiceMessageSender.describeError(const VoiceUploadException(0, '')),
        contains('Keine Verbindung'));
  });

  test('discard drops the failed recording and deletes the file', () async {
    final deleted = <String>[];
    final sender = VoiceMessageSender(
      upload: (path, onProgress) async =>
          throw const VoiceUploadException(500, ''),
      post: (url, d) async {},
      cleanup: (p) async => deleted.add(p),
    );
    await sender.send(rec);
    sender.discard();
    expect(sender.phase, VoiceSendPhase.idle);
    expect(sender.pending, isNull);
    expect(deleted, ['/tmp/a.aac']);
  });
}
