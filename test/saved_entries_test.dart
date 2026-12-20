import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/utils/saved_entries.dart';
import 'package:weltenbibliothek/widgets/wb_skeleton.dart';

void main() {
  String name(Map<String, dynamic> m) => m['name'] as String;

  test('a damaged entry is left out but kept aside', () async {
    SharedPreferences.setMockInitialValues({
      'a': ['{"name":"eins"}', 'kaputt', '{"name":"zwei"}'],
      'b': '[{"name":"eins"},{"name":5}]',
      'c': 'kaputt',
      'd': '[{"name":"eins"}]',
    });
    final prefs = await SharedPreferences.getInstance();
    expect(savedEntries(prefs, 'a', name), ['eins', 'zwei']);
    expect(savedEntries(prefs, 'b', name), ['eins']);
    expect(savedEntries(prefs, 'c', name), isEmpty);
    expect(savedEntries(prefs, 'd', name), ['eins']);
    expect(savedEntries(prefs, 'fehlt', name), isEmpty);
    expect(prefs.getString('a_sicherung'), contains('kaputt'));
    expect(prefs.getString('c_sicherung'), 'kaputt');
    expect(prefs.getString('d_sicherung'), isNull);
  });

  testWidgets('the list placeholder fits into small, tall and free boxes',
      (tester) async {
    for (final child in const [
      SizedBox(height: 60, child: WBListLoading()),
      SingleChildScrollView(child: Column(children: [WBListLoading()])),
      IntrinsicHeight(child: WBListLoading()),
    ]) {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const MaterialApp(
        home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(body: WBListLoading()))));
    await tester.pumpAndSettle();
    expect(find.byType(WBSkeletonListTile), findsNWidgets(7));
  });
}
