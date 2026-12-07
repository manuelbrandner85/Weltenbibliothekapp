import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/cinematic_splash_screen.dart';

void main() {
  // No video plugin in tests: same situation as a device that cannot play the
  // film. The app must still start.
  testWidgets('app start goes on without the film', (tester) async {
    var done = 0;
    await tester.pumpWidget(
      MaterialApp(home: CinematicSplashScreen(onComplete: () => done++)),
    );
    for (var i = 0; i < 16; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(done, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a tap skips the intro once', (tester) async {
    var done = 0;
    await tester.pumpWidget(
      MaterialApp(home: CinematicSplashScreen(onComplete: () => done++)),
    );
    await tester.tapAt(const Offset(200, 300));
    await tester.tapAt(const Offset(200, 300));
    expect(done, 1);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
