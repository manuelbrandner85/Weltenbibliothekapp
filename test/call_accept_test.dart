// Answering a call: the sign-in is renewed for it, and the ringing page is
// gone for good once the call page is open.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/core/app_navigator_key.dart';
import 'package:weltenbibliothek/screens/calls/incoming_call_screen.dart';
import 'package:weltenbibliothek/services/calls/call_api.dart';
import 'package:weltenbibliothek/services/calls/call_controller.dart';
import 'package:weltenbibliothek/services/calls/in_app_ringing.dart';

Map<String, dynamic> push(String id) => {
      'type': 'call_incoming',
      'call_id': id,
      'caller_id': '22222222-2222-4222-8222-222222222222',
      'caller_name': 'Ben',
      'sent_at': '${DateTime.now().millisecondsSinceEpoch}',
      'ring_seconds': '45',
    };

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  test('every request asks for the sign-in again', () async {
    var asked = 0;
    final sent = <String?>[];
    final api = CallApi(
      auth: () async => {'X-Supabase-Token': 'token${++asked}'},
      client: MockClient((req) async {
        sent.add(req.headers['X-Supabase-Token']);
        return http.Response(
            json.encode({
              'call': {'id': 'a', 'room_name': 'r', 'members': []}
            }),
            200);
      }),
    );
    await api.answer('a', 'accept');
    await api.state('a');
    expect(sent, ['token1', 'token2']);
  });

  Future<void> ring(WidgetTester tester, String id) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('flutter_callkit_incoming'),
        (m) async => m.method == 'activeCalls' ? <Object>[] : true);
    InAppRinging.instance.builder = (c) => IncomingCallScreen(call: c);
    CallController.instance.screenBuilder =
        (_) => const Scaffold(body: Text('Gespräch'));
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        navigatorKey: appNavigatorKey,
        home: const Scaffold(body: Text('Startseite')),
      ),
    ));
    await InAppRinging.instance.offer(push(id));
    await settle(tester);
    expect(find.text('Annehmen'), findsOneWidget);
  }

  Future<void> hangUpLandsAtHome(WidgetTester tester) async {
    expect(find.text('Gespräch'), findsOneWidget);
    appNavigatorKey.currentState!.pop();
    await settle(tester);
    expect(find.text('Startseite'), findsOneWidget);
    expect(find.text('Annehmen'), findsNothing);
    expect(appNavigatorKey.currentState!.canPop(), isFalse);
  }

  testWidgets('answered here: no ringing page is left under the call',
      (tester) async {
    await ring(tester, 'here');
    await tester.tap(find.byWidgetPredicate(
        (w) => w is Icon && w.icon == Icons.phone_rounded));
    await settle(tester);
    await hangUpLandsAtHome(tester);
  });

  testWidgets('answered on the phone: the same', (tester) async {
    await ring(tester, 'phone');
    InAppRinging.instance.dismiss('phone');
    CallController.instance.acceptHere('phone', video: false).ignore();
    await settle(tester);
    await hangUpLandsAtHome(tester);
  });
}
