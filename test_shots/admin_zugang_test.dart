// Preview pictures of the admin entry points: crown on the start page and in
// the world title bar, the profile row, the "Angemeldet als" header and the
// "Inhaber" pill in the user list.
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/shared/world_admin_dashboard.dart'
    show adminHeaderPreview, adminOwnerTilePreview, adminStartPreview;
import 'package:weltenbibliothek/widgets/admin_dashboard_button.dart'
    show
        adminCrownPortalPreview,
        adminCrownWorldBarPreview,
        adminProfileEntryPreview;

import 'werkstatt/shot.dart';

void main() {
  setUpAll(werkstattSetUp);

  testWidgets('start page crown with badge', (tester) async {
    await werkstattShot(tester, 'zugang_start_krone', adminCrownPortalPreview(),
        height: 500, folder: 'admin');
  });

  testWidgets('world title bar crown per role', (tester) async {
    await werkstattShot(
        tester, 'zugang_welt_krone', adminCrownWorldBarPreview(),
        height: 900, folder: 'admin');
  });

  testWidgets('profile entry', (tester) async {
    await werkstattShot(tester, 'zugang_profil', adminProfileEntryPreview(),
        height: 700, folder: 'admin');
  });

  testWidgets('admin header line per role', (tester) async {
    await werkstattShot(tester, 'zugang_kopfzeile', adminHeaderPreview(),
        height: 1200, folder: 'admin');
  });

  testWidgets('admin start page header', (tester) async {
    await werkstattShot(tester, 'zugang_start_kopf', adminStartPreview(),
        height: 1100, folder: 'admin');
  });

  testWidgets('user list with owner pill', (tester) async {
    await werkstattShot(tester, 'zugang_inhaber', adminOwnerTilePreview(),
        height: 1000, folder: 'admin');
  });
}
