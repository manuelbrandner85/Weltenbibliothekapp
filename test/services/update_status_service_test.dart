import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/update_service.dart';
import 'package:weltenbibliothek/services/update_status_service.dart';

void main() {
  test('a waiting patch is only named while it waits', () {
    final waits = UpdateStatusService.bodyOf(const PatchCheckResult(
        patchReady: true, currentPatchNumber: 3, nextPatchNumber: 4));
    expect(waits['patch'], 3);
    expect(waits['pending'], 4);
    final active = UpdateStatusService.bodyOf(
        const PatchCheckResult(currentPatchNumber: 4, nextPatchNumber: 4));
    expect(active['patch'], 4);
    expect(active['pending'], isNull);
  });

  test('sent again only after a change or half a day', () {
    final now = DateTime(2026, 12, 20, 12);
    String at(Duration ago) => '${now.subtract(ago).toIso8601String()}|a|b';
    expect(UpdateStatusService.isDue(null, 'a|b', now), isTrue);
    expect(UpdateStatusService.isDue(at(const Duration(hours: 1)), 'a|b', now),
        isFalse);
    expect(UpdateStatusService.isDue(at(const Duration(hours: 1)), 'a|c', now),
        isTrue);
    expect(UpdateStatusService.isDue(at(const Duration(hours: 13)), 'a|b', now),
        isTrue);
    expect(UpdateStatusService.isDue('kaputt', 'a|b', now), isTrue);
  });

  test('a build without a version sends nothing', () async {
    await UpdateStatusService.instance.send(PatchCheckResult.empty);
  });
}
