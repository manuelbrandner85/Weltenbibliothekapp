// Real photos and photographed materials instead of flat drawings: the
// pictures the code asks for are in pages_extra, and the widgets show them.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/tresor/tresor_look.dart';
import 'package:weltenbibliothek/screens/shared/versiegelt/wachssiegel.dart';
import 'package:weltenbibliothek/widgets/live/live_stage_panels.dart';
import 'package:weltenbibliothek/widgets/wb/wb_remote_picture.dart';

/// File below pages_extra/ of an address that starts with `pages:`.
File _datei(String pages) {
  expect(pages, startsWith('pages:'));
  return File('pages_extra/${pages.substring('pages:'.length)}');
}

/// Width and height of a WebP file (VP8, VP8L or VP8X).
(int, int) _groesse(File f) {
  final b = f.readAsBytesSync();
  final art = String.fromCharCodes(b.sublist(12, 16));
  switch (art) {
    case 'VP8X':
      return (
        1 + (b[24] | b[25] << 8 | b[26] << 16),
        1 + (b[27] | b[28] << 8 | b[29] << 16),
      );
    case 'VP8L':
      final v = b[21] | b[22] << 8 | b[23] << 16 | b[24] << 24;
      return (1 + (v & 0x3FFF), 1 + (v >> 14 & 0x3FFF));
    default:
      return ((b[26] | b[27] << 8) & 0x3FFF, (b[28] | b[29] << 8) & 0x3FFF);
  }
}

void main() {
  test('the photos of the seal are there, whole and broken', () {
    expect(siegelBild(false), isNot(siegelBild(true)));
    for (final b in [siegelBild(false), siegelBild(true)]) {
      expect(_datei(b).existsSync(), isTrue, reason: b);
    }
  });

  test('every room of the Tresor has a wide panorama', () {
    for (final raum in [...tresorRaeume, '']) {
      final name = raum.isEmpty ? 'raum' : 'raum_$raum';
      final f = File('pages_extra/tresor/panorama/$name.webp');
      expect(f.existsSync(), isTrue, reason: name);
      final (w, h) = _groesse(f);
      expect(w, greaterThanOrEqualTo(3072), reason: name);
      expect(w / h, greaterThanOrEqualTo(2.9), reason: name);
    }
  });

  test('materials of the drawings are in the repository', () {
    for (final b in [
      worldNightPhoto,
      'pages:vorhang/ton_tafel.webp',
      'pages:vergessen/urhimmel_land.webp',
      'pages:energie/sigillen/papier.webp',
    ]) {
      expect(_datei(b).existsSync(), isTrue, reason: b);
    }
  });

  testWidgets('the seal stands in drawn until its photo is here',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Center(child: WachsSiegel(gebrochen: false)),
    ));
    final bild = tester.widget<WBRemotePicture>(find.byType(WBRemotePicture));
    expect(bild.asset, siegelBild(false));
    expect(find.bySemanticsLabel('Versiegelt'), findsOneWidget);
    expect(tester.getSize(find.byType(WBRemotePicture)), const Size(68, 68));
  });

  testWidgets('the place lies on the photo of the earth', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Center(
        child: SizedBox(
            width: 200,
            height: 100,
            child: WorldDotMap(48.2, 16.4, Colors.red)),
      ),
    ));
    final bild = tester.widget<WBRemotePicture>(find.byType(WBRemotePicture));
    expect(bild.asset, worldNightPhoto);
    expect(bild.fit, BoxFit.fill);
    expect(
        find.descendant(
            of: find.byType(WorldDotMap), matching: find.byType(CustomPaint)),
        findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
