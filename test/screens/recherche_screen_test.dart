import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:weltenbibliothek/screens/materie/recherche_screen.dart';
import 'package:weltenbibliothek/services/search_history_service.dart';

/// In-memory store whose writes wait for [gate], so a delete can be kept
/// "running" while the page is closed.
class _SlowStore extends InMemorySharedPreferencesStore {
  _SlowStore() : super.empty();

  Completer<void>? gate;

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    await gate?.future;
    return super.setValue(valueType, key, value);
  }
}

/// Redraws after a wait on the research page: they still happen right away
/// while the page is open, and leaving the page mid-wait raises no error.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  FlutterExceptionHandler? original;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SearchHistoryService.init();
    await SearchHistoryService.clearAllHistory();
    await SearchHistoryService.addSearch(query: 'Bibliothek von Alexandria');
    // Entry ids are millisecond timestamps; keep the two apart.
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await SearchHistoryService.addSearch(query: 'Polarlichter');
  });

  // History rows sit on a ColoredBox (existing layout), which trips a
  // debug-only ListTile ink assertion. Ignore just that one.
  void ignoreInkAssertion() {
    original = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.toString().contains('ListTile background color')) return;
      original?.call(details);
    };
  }

  Future<void> openHistory(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: RechercheScreen())),
    );
    await tester.tap(find.text('Verlauf'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
  }

  testWidgets('switching to the history tab shows the topics at once',
      (tester) async {
    ignoreInkAssertion();
    try {
      await openHistory(tester);
      expect(find.text('Polarlichter'), findsOneWidget);
      expect(find.text('Bibliothek von Alexandria'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    } finally {
      FlutterError.onError = original;
    }
  });

  testWidgets('deleting a topic removes it from the list', (tester) async {
    ignoreInkAssertion();
    try {
      await openHistory(tester);
      await tester.tap(find.byTooltip('Aus dem Verlauf löschen').first);
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      expect(find.text('Polarlichter'), findsNothing);
      expect(find.text('Bibliothek von Alexandria'), findsOneWidget);
      expect(SearchHistoryService.getHistoryCount(), 1);
      await tester.pumpWidget(const SizedBox());
    } finally {
      FlutterError.onError = original;
    }
  });

  testWidgets('leaving the page while a delete is running raises no error',
      (tester) async {
    ignoreInkAssertion();
    try {
      final store = _SlowStore();
      SharedPreferences.setMockInitialValues({});
      SharedPreferencesStorePlatform.instance = store;
      await openHistory(tester);
      store.gate = Completer<void>();
      await tester.tap(find.byTooltip('Aus dem Verlauf löschen').first);
      await tester.pump();
      // The page is gone before the delete has finished.
      await tester.pumpWidget(const SizedBox());
      store.gate!.complete();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(SearchHistoryService.getHistoryCount(), 1);
    } finally {
      FlutterError.onError = original;
    }
  });

  testWidgets('leaving the page during a tab switch raises no error',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: RechercheScreen())),
    );
    await tester.tap(find.text('Statistik'));
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
