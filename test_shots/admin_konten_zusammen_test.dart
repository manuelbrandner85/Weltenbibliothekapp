// Preview pictures: choosing the second account and comparing the two.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/shared/world_admin_dashboard.dart'
    show adminMergePreview;

import 'werkstatt/shot.dart';

Widget _sheet() => adminMergePreview((
        {required oldId, required newId, required commit}) async =>
    {
      'old': {'points': 1840},
      'new': {'points': 120},
      'points_total': 1930,
      'groups': [
        {'label': 'Chat-Nachrichten', 'count': 64},
        {'label': 'Lektionen und Fortschritt', 'count': 21},
        {'label': 'Freunde und Kontakte', 'count': 5},
        {'label': 'Weitere Einträge', 'count': 9},
      ],
    });

void main() {
  setUpAll(werkstattSetUp);

  testWidgets('merge accounts: choose', (tester) async {
    await werkstattShot(tester, 'admin_konten_waehlen', _sheet(),
        height: 1300, folder: 'admin');
  });

  testWidgets('merge accounts: compare', (tester) async {
    await werkstattShot(tester, 'admin_konten_vergleichen', _sheet(),
        folder: 'admin', open: () async {
      await tester.tap(find.text('Lena'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
    });
  });
}
