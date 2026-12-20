import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/widgets/chat/chat_room_space.dart';

void main() {
  for (final size in const [Size(320, 480), Size(360, 640), Size(412, 915)]) {
    testWidgets('messages keep their room on $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: ChatRoomSpace(
          builder: (context, space) => Column(children: [
            ChatTopArea(maxHeight: space.topMax, children: [
              for (var i = 0; i < 8; i++)
                SizedBox(height: 120, child: Text('Feld $i')),
            ]),
            const Expanded(child: SizedBox(key: Key('messages'))),
            SizedBox(height: space.polls),
          ]),
        ),
      ));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byKey(const Key('messages'))).height,
          greaterThan(size.height * 0.4));
    });
  }
}
