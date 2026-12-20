// Opening a tool gives points in passing. When the storage of the phone is
// not ready, the page goes on and the points still count.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('points do not fail without storage and are not lost', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    final before = storage.getSpiritProgress().totalPoints;
    await storage.addPoints(5, 'tool_test');
    await storage.addPoints(3, 'article_read');
    final after = storage.getSpiritProgress();
    expect(after.totalPoints, before + 8);
    expect(after.activityCounts['tool_test'], 1);
  });
}
