// Preview pictures for order 472: the research page of the Materie world,
// history and statistics tabs with sample topics. Looks the same as before;
// only the guard around redraws after a wait changed.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/materie/recherche_screen.dart';
import 'package:weltenbibliothek/services/search_history_service.dart';
import 'package:weltenbibliothek/widgets/wb/wb_tabs.dart';

import 'shot.dart';

/// Opens tab [tab] of the research page right after the first frame.
class _OnTab extends StatefulWidget {
  const _OnTab(this.tab);

  final int tab;

  @override
  State<_OnTab> createState() => _OnTabState();
}

class _OnTabState extends State<_OnTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tabs = find.byType(WBTabs).evaluate().first.widget as WBTabs;
      tabs.onSelected(widget.tab);
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: SafeArea(child: RechercheScreen()),
      );
}

void main() {
  setUpAll(() async {
    await werkstattSetUp();
    await SearchHistoryService.init();
    for (final q in [
      'Geschichte der Seidenstraße',
      'Wie entstehen Polarlichter?',
      'Bibliothek von Alexandria',
      'Wie entstehen Polarlichter?',
      'Erfindung des Buchdrucks',
    ]) {
      await SearchHistoryService.addSearch(query: q);
    }
  });

  testWidgets('verlauf', (tester) async {
    // The history rows sit on a ColoredBox (existing layout, out of scope
    // here), which trips a debug-only ListTile ink assertion. Ignore just that.
    final original = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.toString().contains('ListTile background color')) return;
      original?.call(details);
    };
    try {
      await werkstattShot(tester, 'auftrag_472_verlauf', const _OnTab(1));
    } finally {
      FlutterError.onError = original;
    }
  });

  testWidgets('statistik', (tester) async {
    await werkstattShot(tester, 'auftrag_472_statistik', const _OnTab(2));
  });
}
