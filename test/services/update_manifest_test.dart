import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/update_manifest.dart';

// Made with .github/scripts/update_manifest.mjs and a test secret, so this
// test also proves that the workflow script and the app agree.
const pub =
    'BGXOKDRFIspjvCabU904j7eM4afZOn/EbM26jKe0vu0WFNgmL6zHvlKtkG0svyFMPXKZ0kado5pMUVv+5RK+FHg=';
const otherPub =
    'BFymM4FyKcOskg9SZLzNvCKf753kquBDK8Qcve3+90raVLaSbZUcp2W8th9VYvJ6bysJqVVpLAFM9WjCCFjrdU4=';
const text =
    '{"package":"com.myapp.mobile","version":"9.9.9","versionCode":99,"sha256":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa","size":5000,"url":"https://github.com/x.apk","releasedAt":"2026-12-18T20:00:00Z"}';
const sig =
    'rJ/U32EIhxbY3ODjT+7VyBHbPgZJe2x7znYiy4CTOWyhE5CRxTfskeKXadFjCjz2DToBgGLOGFYggp1824goPw==';
const sig2 =
    'rbqmxmzV5kjEDubxUtw17jS3oKG00Y2sR2BxduBTEp7SDDoX8yx40F2NryTxF4KvMeQBBpGX8hhUOb8aZawG5A==';

void main() {
  test('signature from the workflow script is accepted', () {
    final m = UpdateManifest.verify(text, sig, publicKeyB64: pub);
    expect(m, isNotNull);
    expect(m!.package, 'com.myapp.mobile');
    expect(m.version, '9.9.9');
    expect(m.versionCode, 99);
    expect(m.size, 5000);
    expect(m.releasedAt, DateTime.utc(2026, 12, 18, 20));
    // ECDSA signatures differ each time, both must be valid.
    expect(UpdateManifest.verify(text, sig2, publicKeyB64: pub), isNotNull);
  });

  test('changed text, other key or broken signature are refused', () {
    expect(
        UpdateManifest.verify(text.replaceFirst('5000', '5001'), sig,
            publicKeyB64: pub),
        isNull);
    expect(UpdateManifest.verify(text, sig, publicKeyB64: otherPub), isNull);
    expect(UpdateManifest.verify(text, 'AAAA', publicKeyB64: pub), isNull);
    expect(UpdateManifest.verify(text, null, publicKeyB64: pub), isNull);
    expect(UpdateManifest.verify(text, sig, publicKeyB64: ''), isNull);
  });

  test('rollout stages 5, 25, 50, 100 percent', () {
    final t0 = DateTime.utc(2026, 12, 18);
    expect(UpdateRollout.stagePercent(t0, t0.add(const Duration(hours: 1))), 5);
    expect(
        UpdateRollout.stagePercent(t0, t0.add(const Duration(hours: 7))), 25);
    expect(
        UpdateRollout.stagePercent(t0, t0.add(const Duration(hours: 30))), 50);
    expect(
        UpdateRollout.stagePercent(t0, t0.add(const Duration(days: 3))), 100);
  });

  test('rollout respects bucket, cap, pause and forced updates', () {
    final t0 = DateTime.utc(2026, 12, 18);
    final early = t0.add(const Duration(hours: 1));
    bool ok(int bucket,
            {int max = 100, bool paused = false, bool forced = false}) =>
        UpdateRollout.allowed(
            bucket: bucket,
            releasedAt: t0,
            now: early,
            maxPercent: max,
            paused: paused,
            forced: forced);
    expect(ok(3), isTrue);
    expect(ok(7), isFalse);
    expect(ok(3, max: 0), isFalse);
    expect(ok(3, paused: true), isFalse);
    expect(ok(99, paused: true, forced: true), isTrue);
    // Without release time (older builds): cap only.
    expect(
        UpdateRollout.allowed(
            bucket: 80,
            releasedAt: null,
            now: early,
            maxPercent: 100,
            paused: false,
            forced: false),
        isTrue);
  });

  test('immediate rollout offers the release to every bucket at once', () {
    final t0 = DateTime.utc(2026, 12, 20, 20);
    final early = t0.add(const Duration(hours: 1));
    bool ok(int bucket, {bool immediate = true, int max = 100}) =>
        UpdateRollout.allowed(
            bucket: bucket,
            releasedAt: t0,
            now: early,
            maxPercent: max,
            paused: false,
            forced: false,
            immediate: immediate);
    expect(ok(99), isTrue);
    expect(ok(99, immediate: false), isFalse);
    // The cap still applies.
    expect(ok(60, max: 50), isFalse);
    expect(
        UpdateRollout.allowed(
            bucket: 1,
            releasedAt: t0,
            now: early,
            maxPercent: 100,
            paused: true,
            forced: false,
            immediate: true),
        isFalse);
  });
}
