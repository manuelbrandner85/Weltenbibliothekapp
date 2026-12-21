// Shared set-up for the shots of the Energie pages: letters without network,
// pictures of one page from pages_extra.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_remote_asset.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

Future<void> energieSetUp(String key,
    {Map<String, Object> prefs = const {}}) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  await werkstattSetUp(prefs: prefs);
  await interAlsAsset();
  // Pictures are cached on disk; tests have no real folders.
  final tmp = Directory.systemTemp.createTempSync('energie_shots');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => tmp.path);
  final ordner = Directory('pages_extra/energie/$key');
  if (!ordner.existsSync()) return;
  for (final f in ordner.listSync()) {
    if (f is! File) continue;
    WBRemoteAsset.legeHin('pages:energie/$key/${f.uri.pathSegments.last}',
        f.readAsBytesSync());
  }
}

Future<void> energieShot(WidgetTester t, String name, Widget w,
    {double height = 2340, Future<void> Function()? open}) async {
  debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
  try {
    await werkstattShot(t, name, w, folder: '', height: height, open: open);
  } finally {
    debugNetworkImageHttpClientProvider = null;
  }
}
