// Preview picture: one row per name, with the "Konten" pill.
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/shared/world_admin_dashboard.dart'
    show adminSameNamePreview;

import 'werkstatt/shot.dart';

void main() {
  setUpAll(werkstattSetUp);

  testWidgets('admin users with the same name', (tester) async {
    await werkstattShot(tester, 'admin_gleiche_namen', adminSameNamePreview(),
        height: 900, folder: 'admin');
  });
}
