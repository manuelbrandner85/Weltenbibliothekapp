// Preview of the reveal when the hidden portal opens by itself.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/easter_egg/easter_egg_unlock.dart';

import 'werkstatt/shot.dart';

void main() {
  setUpAll(werkstattSetUp);

  testWidgets('easter egg reveal', (tester) async {
    await werkstattShot(tester, 'easteregg_enthuellung',
        const EasterEggReveal(points: 1520),
        folder: 'easteregg');
  });
}
