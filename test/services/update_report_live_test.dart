import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/services/update_report_service.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('progress steps: started first, then each new step once', () {
    expect(UpdateReportService.nextStep(0, -1), 0);
    expect(UpdateReportService.nextStep(55, -1), 0);
    expect(UpdateReportService.nextStep(10, 0), isNull);
    expect(UpdateReportService.nextStep(21, 0), 20);
    expect(UpdateReportService.nextStep(39, 20), isNull);
    // A jump sends only the highest new step.
    expect(UpdateReportService.nextStep(85, 20), 80);
    expect(UpdateReportService.nextStep(100, 80), isNull);
  });

  test('run id is a random version-4 UUID', () {
    final a = UpdateReportService.newRunId(Random(1));
    final b = UpdateReportService.newRunId(Random(2));
    final uuid = RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');
    expect(uuid.hasMatch(a), isTrue);
    expect(uuid.hasMatch(UpdateReportService.newRunId()), isTrue);
    expect(a, isNot(b));
  });

  test('run id stays the same while one update is resumed', () async {
    final s = UpdateReportService.instance;
    expect(await s.runId('9.9.9', create: false), isNull);
    final first = await s.runId('9.9.9');
    expect(await s.runId('9.9.9'), first);
    // A different target version gets a new id.
    final other = await s.runId('9.9.10');
    expect(other, isNot(first));
    expect(await s.runId('9.9.9', create: false), isNull);
  });

  test('progress in a debug build sends nothing and does not throw', () async {
    // APP_VERSION is 0.0.0 in tests: nothing may reach Supabase.
    await UpdateReportService.instance.progress('9.9.9', 50);
  });
}
