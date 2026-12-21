import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/energie/zeichen_lexikon.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/zeichen_eintrag_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/zeichen_lexikon_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/zeichen_screen.dart';
import 'package:weltenbibliothek/services/energie/zeichen_muster.dart';

import 'energie_shot.dart';

ZeichenEintrag _z(int i) => ZeichenEintrag(
      id: '$i',
      am: DateTime(2026, 11, 2 + 7 * (i ~/ 2), i.isEven ? 11 : 18, 11),
      art: i.isEven ? ZeichenArt.zahl : ZeichenArt.tier,
      was: i.isEven ? '11:11' : 'Rabe',
      stimmung: 'ruhig',
    );

void main() {
  setUpAll(() => energieSetUp('zeichen', prefs: {
        'zeichen_alltag_v1':
            jsonEncode([for (var i = 0; i < 16; i++) _z(i).toJson()]),
      }));

  testWidgets(
      'start',
      (t) => energieShot(t, 'energie_zeichen_start', const ZeichenScreen(),
          height: 6000));
  testWidgets(
      'entry',
      (t) => energieShot(
          t, 'energie_zeichen_eintrag', ZeichenEintragScreen(eintrag: _z(1)),
          height: 3200));
  testWidgets(
      'lexicon',
      (t) => energieShot(
          t, 'energie_zeichen_lexikon', const ZeichenLexikonScreen(),
          height: 3200));
}
