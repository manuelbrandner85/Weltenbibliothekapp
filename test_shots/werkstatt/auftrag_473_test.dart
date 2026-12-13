// Preview pictures for order 473: the negotiation simulator in the Vorhang
// world (list, a round in play, the result page). No server.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/vorhang/verhandlungen.dart';
import 'package:weltenbibliothek/screens/vorhang/verhandlung_screen.dart';
import 'package:weltenbibliothek/services/verhandlung_engine.dart';

import 'shot.dart';

// The app bar asks google_fonts for Inter. Offer Roboto under the Inter file
// names as bundled assets, so nothing is fetched from the net.
Future<void> _interAlsAsset() async {
  final roboto = File('${Platform.environment['FLUTTER_ROOT']}'
          '/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf')
      .readAsBytesSync();
  final dir = Platform.environment['UNIT_TEST_ASSETS']!;
  const codec = StandardMessageCodec();
  const namen = [
    'Thin',
    'ExtraLight',
    'Light',
    'Regular',
    'Medium',
    'SemiBold',
    'Bold',
    'ExtraBold',
    'Black',
  ];
  final fonts = [
    for (final n in namen) ...[
      'google_fonts/Inter-$n.ttf',
      'google_fonts/Inter-${n}Italic.ttf'
    ],
    'google_fonts/Inter-Italic.ttf',
  ];
  ByteData bytes(List<int> b) => Uint8List.fromList(b).buffer.asByteData();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler('flutter/assets', (message) async {
    final key = utf8.decode(message!.buffer.asUint8List());
    if (fonts.contains(key)) return bytes(roboto);
    final file = File('$dir/$key');
    if (key == 'AssetManifest.bin') {
      final manifest = file.existsSync()
          ? Map<Object?, Object?>.of(
              codec.decodeMessage(ByteData.sublistView(file.readAsBytesSync()))
                  as Map)
          : <Object?, Object?>{};
      for (final f in fonts) {
        manifest[f] = [
          {'asset': f}
        ];
      }
      return codec.encodeMessage(manifest);
    }
    return file.existsSync() ? bytes(file.readAsBytesSync()) : null;
  });
  rootBundle.clear();
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await _interAlsAsset();
  });

  final auto = verhandlungen.firstWhere((v) => v.id == 'auto');

  testWidgets('verhandlung_liste', (t) async {
    await werkstattShot(t, 'auftrag_473_liste', const VerhandlungenScreen());
  });

  testWidgets('verhandlung_runde', (t) async {
    final e = VerhandlungEngine(auto)
      ..zug(ZugArt.fragen)
      ..zug(ZugArt.kriterium);
    await werkstattShot(
      t,
      'auftrag_473_runde',
      VerhandlungScreen(auto, engine: e),
      height: 3600,
    );
  });

  testWidgets('verhandlung_auswertung', (t) async {
    final e = VerhandlungEngine(auto)
      ..zug(ZugArt.fragen)
      ..zug(ZugArt.kriterium)
      ..zug(ZugArt.eigenesAngebot)
      ..zug(ZugArt.schweigen)
      ..zug(ZugArt.annehmen);
    await werkstattShot(
      t,
      'auftrag_473_auswertung',
      VerhandlungScreen(auto, engine: e),
      height: 3600,
    );
  });
}
