import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';
import 'package:weltenbibliothek/widgets/wb/wb_world_home.dart';

void main() {
  for (final width in [400.0, 1400.0]) {
    testWidgets('five ways fit at width $width', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 2400);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: WBWorldHome(
            world: WBWorld.vorhang,
            searchHint: 'Suchen',
            todayTitle: 'Heute',
            todayText: 'Text',
            links: const [],
            ways: [
              for (var i = 1; i < 6; i++)
                WBWay(
                  photo: 'assets/ghosts/oben.webp',
                  icon: Icons.map,
                  label: 'Weg $i',
                  sub: '',
                  onTap: () {},
                ),
            ],
            onRefresh: () async {},
          ),
        ),
      );
      expect(find.text('Weg 5'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 30));
    });
  }
}
