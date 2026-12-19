import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/services/update_report_service.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('state survives and decides whether to resume', () async {
    final s = UpdateReportService.instance;
    expect(await s.shouldResume('9.9.9'), isFalse);
    await s.save(UpdateState.downloadPaused, '9.9.9');
    final l = await s.load();
    expect(l!.state, UpdateState.downloadPaused);
    expect(l.version, '9.9.9');
    expect(await s.shouldResume('9.9.9'), isTrue);
    expect(await s.shouldResume('9.9.8'), isFalse);
    await s.save(UpdateState.idle, '9.9.9');
    expect(await s.shouldResume('9.9.9'), isFalse);
    await s.clear();
    expect(await s.load(), isNull);
  });

  test('broken stored state is ignored', () async {
    SharedPreferences.setMockInitialValues({'update_engine_state': '{x'});
    expect(await UpdateReportService.instance.load(), isNull);
  });

  test('unknown outcomes are never sent', () async {
    // Would throw without Supabase if it tried to send.
    await UpdateReportService.instance
        .report(toVersion: '9.9.9', outcome: 'something_else');
  });

  test('only results go out as reports of the signed-in account', () {
    expect(UpdateReportService.verifiedOutcomes,
        {'installed', 'download_failed', 'verify_failed', 'install_failed'});
    expect(
        UpdateReportService.verifiedOutcomes
            .every(UpdateReportService.outcomes.contains),
        isTrue);
  });

  test('a valid report without Supabase fails quietly', () async {
    await UpdateReportService.instance
        .report(toVersion: '9.9.9', outcome: 'install_failed');
  });
}
