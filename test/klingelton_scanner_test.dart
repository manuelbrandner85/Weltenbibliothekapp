// The ringtone choice and the friend code scanner of version 5.83.0.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/screens/freunde/freunde_scanner.dart';
import 'package:weltenbibliothek/services/calls/call_ringer.dart';
import 'package:weltenbibliothek/services/calls/call_tones.dart';

void main() {
  const id = '3f2a9c10-7b4d-4e21-9a55-0c1d2e3f4a5b';

  group('friend code', () {
    test('the invitation link gives the person', () {
      expect(
          friendIdFromCode(
              'https://weltenbibliothek-api.brandy13062.workers.dev/freund/$id'),
          id);
    });
    test('the app link and the bare id work too', () {
      expect(friendIdFromCode('weltenbibliothek://open?freund=$id'), id);
      expect(friendIdFromCode('  ${id.toUpperCase()} '), id);
    });
    test('other codes open nothing', () {
      expect(friendIdFromCode(null), isNull);
      expect(friendIdFromCode(''), isNull);
      expect(friendIdFromCode('https://shop.example/produkt/123'), isNull);
      expect(friendIdFromCode('https://x.dev/freund/kein-code'), isNull);
      expect(friendIdFromCode('https://x.dev/freund/'), isNull);
      expect(friendIdFromCode('------------------------------------'), isNull);
    });
  });

  group('ringtone', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('without a choice the tone of the Weltenbibliothek rings', () async {
      final t = await CallTones.chosen();
      expect(t.id, 'weltenbibliothek');
      expect(CallTones.rawFor(t, ownTones: true), 'weltenbibliothek_anruf');
    });

    test('the choice is kept', () async {
      await CallTones.choose(CallTones.byId('harfe'));
      final t = await CallTones.chosen();
      expect(t.name, 'Harfe');
      expect(CallTones.rawFor(t, ownTones: true), 'wb_ton_harfe');
    });

    test('the phone tone and old app versions ring the phone tone', () {
      expect(CallTones.rawFor(CallTones.byId('handy'), ownTones: true),
          CallTones.systemRaw);
      expect(CallTones.rawFor(CallTones.byId('glocke'), ownTones: false),
          CallTones.systemRaw);
      expect(CallTones.byId('gibt-es-nicht').id, 'weltenbibliothek');
    });

    test('every own tone can be listened to and rings from res/raw', () {
      for (final t in CallTones.all.where((t) => !t.phone)) {
        expect(t.asset, startsWith('sounds/klingel_'));
        expect(t.raw, isNotEmpty);
      }
      expect(
          CallTones.all.map((t) => t.id).toSet().length, CallTones.all.length);
    });

    test('the ringing screen plays the chosen tone', () {
      expect(
          CallRinger.paramsFor({}, ownTone: true, tone: 'wb_ton_sanft')
              .android
              ?.ringtonePath,
          'wb_ton_sanft');
      expect(CallRinger.paramsFor({}, ownTone: true).android?.ringtonePath,
          'weltenbibliothek_anruf');
    });
  });
}
