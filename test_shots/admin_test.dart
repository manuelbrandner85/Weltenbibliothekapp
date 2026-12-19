// Preview pictures of the rebuilt admin area (W2): start page and every
// task group, with sample numbers and no backend.
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/shared/world_admin_dashboard.dart'
    show adminStartPreview, adminGroupPreview, adminGroupKeys;

import 'werkstatt/shot.dart';

void main() {
  setUpAll(werkstattSetUp);

  testWidgets('admin start page with open tasks', (tester) async {
    await werkstattShot(tester, 'admin_start', adminStartPreview(),
        height: 4200, folder: 'admin');
  });

  testWidgets('admin start page, all done', (tester) async {
    await werkstattShot(
        tester, 'admin_start_erledigt', adminStartPreview(allDone: true),
        height: 4000, folder: 'admin');
  });

  testWidgets('admin start page as moderator', (tester) async {
    await werkstattShot(tester, 'admin_start_moderator',
        adminStartPreview(role: 'moderator'),
        height: 3400, folder: 'admin');
  });

  for (final g in adminGroupKeys()) {
    testWidgets('admin group $g', (tester) async {
      await werkstattShot(tester, 'admin_gruppe_$g', adminGroupPreview(g),
          height: 2600, folder: 'admin');
    });
  }

  testWidgets('admin group inhalte as moderator', (tester) async {
    await werkstattShot(tester, 'admin_gruppe_inhalte_moderator',
        adminGroupPreview('inhalte', role: 'moderator'),
        height: 2000, folder: 'admin');
  });
}
