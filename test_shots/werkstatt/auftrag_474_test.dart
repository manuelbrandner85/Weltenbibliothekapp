// Preview pictures for order 474: the slimmer live controls (36 px body,
// 1 px rim, 44 px touch target) in the live head, the message bar, the
// recordings list and the subtitles page.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/config/wb_design.dart';
import 'package:weltenbibliothek/screens/live/live_replay_library_screen.dart';
import 'package:weltenbibliothek/screens/live/live_transcript_screen.dart';
import 'package:weltenbibliothek/services/live_schedule_service.dart';
import 'package:weltenbibliothek/services/live_transcript.dart';
import 'package:weltenbibliothek/widgets/live/live_stream_header.dart';
import 'package:weltenbibliothek/widgets/live/message_bar_v2.dart';

import 'shot.dart';

const _worlds = ['materie', 'energie', 'vorhang', 'ursprung'];

Widget _head(String world, bool live) {
  final now = DateTime.now();
  return LiveStreamHeader(
    world: world,
    accent: WbDesign.accent(world),
    present: live ? const ['Anna', 'Ben'] : const [],
    next: LiveSchedule(
      id: '1',
      when: now.add(const Duration(minutes: 40)),
      topic: 'Gespräch am Abend',
      by: 'Anna',
      mine: false,
    ),
    now: now,
    onJoin: () {},
    onDates: () {},
    onReplays: () {},
  );
}

Widget _bar(String world, String text) => MessageBarV2(
      world: world,
      controller: TextEditingController(text: text),
      onSendText: () {},
      onAttachVoice: () {},
      smartReplySuggestions:
          text.isEmpty ? const ['Danke!', 'Klingt gut', 'Erzähl mehr'] : null,
      onSmartReplyTap: (_) {},
      onDismissSmartReplies: () {},
    );

LiveRecording _rec(String id, String title, String host, int daysAgo,
        {bool video = true, bool text = true}) =>
    LiveRecording(
      id: id,
      title: title,
      world: 'materie',
      hostName: host,
      hostAvatarUrl: null,
      startedAt: DateTime.now().subtract(Duration(days: daysAgo)),
      durationSec: 2400 + daysAgo * 300,
      participantCount: 5 + daysAgo,
      recordingUrl: video ? 'https://example.org/v.mp4' : null,
      transcriptUrl: text ? 'https://example.org/t.txt' : null,
      thumbnailUrl: null,
      highlights: const [],
    );

/// The recordings list uses Google Fonts (Inter), which a test cannot
/// download. Serve Roboto under the Inter file names as a bundled asset so
/// google_fonts finds it locally; every other asset is read as usual.
void _serveInterFromRoboto() {
  final roboto = File('${Platform.environment['FLUTTER_ROOT']}'
      '/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf');
  if (!roboto.existsSync()) return;
  final robotoBytes = ByteData.sublistView(roboto.readAsBytesSync());
  const weights = [
    'Thin', 'ExtraLight', 'Light', 'Regular', 'Medium', 'SemiBold', 'Bold',
    'ExtraBold', 'Black', //
  ];
  final fonts = [for (final w in weights) 'google_fonts/Inter-$w.ttf'];
  const codec = StandardMessageCodec();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler('flutter/assets', (message) async {
    final key = Uri.decodeFull(utf8.decode(message!.buffer.asUint8List()));
    if (fonts.contains(key)) return robotoBytes;
    final file = File('build/unit_test_assets/$key');
    if (!file.existsSync()) return null;
    final bytes = ByteData.sublistView(file.readAsBytesSync());
    if (key != 'AssetManifest.bin') return bytes;
    final manifest = Map<Object?, Object?>.from(
        codec.decodeMessage(bytes)! as Map<Object?, Object?>);
    for (final f in fonts) {
      manifest[f] = <Object?>[];
    }
    return codec.encodeMessage(manifest);
  });
  addTearDown(() => TestDefaultBinaryMessengerBinding
      .instance.defaultBinaryMessenger
      .setMockMessageHandler('flutter/assets', null));
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
  });

  testWidgets('live head and message bar in all four worlds', (tester) async {
    await werkstattShot(
      tester,
      'auftrag_474_live_knoepfe',
      Scaffold(
        backgroundColor: const Color(0xFF0B0908),
        body: SafeArea(
          child: ListView(
            children: [
              for (final w in _worlds) ...[
                _head(w, w == 'energie' || w == 'ursprung'),
                _bar(w, w == 'vorhang' ? 'Bis gleich im Live!' : ''),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ),
      height: 2800,
    );
  });

  testWidgets('recordings list with compact tile actions', (tester) async {
    _serveInterFromRoboto();
    await werkstattShot(
      tester,
      'auftrag_474_aufzeichnungen',
      LiveReplayLibraryScreen(
        world: 'materie',
        preview: [
          _rec('1', 'Alte Karten und neue Funde', 'Anna Berg', 1),
          _rec('2', 'Was die Quellen sagen', 'Ben Kaiser', 3, text: false),
          _rec('3', 'Fragen aus der Runde', 'Clara Wolf', 6, video: false),
        ],
      ),
    );
  });

  testWidgets('subtitles page with compact delete control', (tester) async {
    await werkstattShot(
      tester,
      'auftrag_474_untertitel',
      LiveTranscriptScreen(
        transcript: SharedTranscript(
          id: 't1',
          world: 'ursprung',
          title: 'Gespräch über alte Karten',
          body: 'Anna: Guten Abend, schön dass ihr da seid.\n'
              'Ben: Heute reden wir über alte Karten.\n'
              'Anna: Wer hat eine Quelle dazu mitgebracht?',
          by: 'Anna',
          when: DateTime.now().subtract(const Duration(days: 1)),
          mine: true,
        ),
      ),
    );
  });
}
