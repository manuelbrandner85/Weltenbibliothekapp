// Shared by the preview tests: Inter served from Roboto, without the net.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// The app bar asks google_fonts for Inter. Offer Roboto under the Inter file
// names as bundled assets, so nothing is fetched from the net.
Future<void> interAlsAsset() async {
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
    for (final f in ['Inter', 'EBGaramond', 'Marcellus', 'JosefinSans']) ...[
      for (final n in namen) ...[
        'google_fonts/$f-$n.ttf',
        'google_fonts/$f-${n}Italic.ttf'
      ],
      'google_fonts/$f-Italic.ttf',
    ],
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
