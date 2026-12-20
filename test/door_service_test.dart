import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/door_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final host = '${'a' * 56}.onion';
  final other = '${'b' * 56}.onion';

  tearDown(() => messenger.setMockMethodCallHandler(DoorService.channel, null));

  test('without the native window nothing opens', () async {
    expect(await DoorService.available(), isFalse);
    expect(await DoorService.open('https://$host/', 'Test'), isFalse);
  });

  test('only onion addresses reach the native window', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(DoorService.channel, (call) async {
      calls.add(call);
      return true;
    });
    expect(await DoorService.open('https://example.com/', 'Test'), isFalse);
    expect(await DoorService.open('https://kurz.onion/', 'Test'), isFalse);
    expect(await DoorService.open('https://$host.example.com/', 'x'), isFalse);
    expect(calls, isEmpty);

    expect(
      await DoorService.open('https://www.$host/de', 'Test',
          moreHosts: [other, 'example.com']),
      isTrue,
    );
    expect((calls.single.arguments as Map)['hosts'], [host, other]);
  });
}
