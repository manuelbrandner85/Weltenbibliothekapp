import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/native_apk_installer.dart';

ApkInspection insp({
  bool readable = true,
  String pkg = 'com.myapp.mobile',
  String version = '5.81.0',
  int code = 20261220,
  int ownCode = 20261219,
  bool signerKnown = true,
  bool sameSigner = true,
}) =>
    ApkInspection(
      readable: readable,
      packageName: pkg,
      versionName: version,
      versionCode: code,
      ownPackage: 'com.myapp.mobile',
      ownVersionCode: ownCode,
      signerKnown: signerKnown,
      sameSigner: sameSigner,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = NativeApkInstaller.channel;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  group('check of the APK before installing', () {
    test('a fitting APK may be installed', () {
      expect(
          NativeApkInstaller.check(insp(), expectedVersion: '5.81.0'), isNull);
      // Build number in the expected version is ignored.
      expect(
          NativeApkInstaller.check(insp(), expectedVersion: '5.81.0+20261220'),
          isNull);
    });

    test('other package, version, older build or signer is refused', () {
      expect(
          NativeApkInstaller.check(insp(pkg: 'com.evil.app'),
                  expectedVersion: '5.81.0')!
              .reason,
          'package_mismatch');
      expect(
          NativeApkInstaller.check(insp(version: '5.70.0'),
                  expectedVersion: '5.81.0')!
              .reason,
          'version_mismatch');
      expect(
          NativeApkInstaller.check(insp(code: 1), expectedVersion: '5.81.0')!
              .reason,
          'version_older');
      final s = NativeApkInstaller.check(insp(sameSigner: false),
          expectedVersion: '5.81.0')!;
      expect(s.reason, 'signer_mismatch');
      expect(s.needsUninstall, isTrue);
      expect(
          NativeApkInstaller.check(insp(readable: false),
                  expectedVersion: '5.81.0')!
              .reason,
          'apk_unreadable');
    });

    test('unknown signer (old Android) does not block', () {
      expect(
          NativeApkInstaller.check(insp(signerKnown: false, sameSigner: false),
              expectedVersion: '5.81.0'),
          isNull);
    });
  });

  test('every installer status has a German text', () {
    for (var s = -1; s <= 9; s++) {
      expect(NativeApkInstaller.messageFor(s), isNotEmpty);
    }
    expect(NativeApkInstaller.messageFor(InstallStatus.conflict),
        contains('deinstallieren'));
    expect(NativeApkInstaller.messageFor(InstallStatus.storage),
        contains('Speicher'));
    const st = NativeInstallStatus(InstallStatus.conflict, null);
    expect(st.isSignatureConflict, isTrue);
    expect(st.isFailure, isTrue);
    expect(st.reason, 'status 5');
  });

  test('old APK without the channel: everything says "not available"',
      () async {
    final n = NativeApkInstaller.instance;
    expect(await n.available(), isFalse);
    expect(await n.deviceInfo(), isNull);
    expect(await n.inspect('/x.apk'), isNull);
    expect(await n.install('/x.apk'), InstallStart.unavailable);
    expect(await n.confirmPending(), isFalse);
  });

  test('native channel: install, device info and status stream', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'available':
          return true;
        case 'deviceInfo':
          return {
            'manufacturer': 'samsung',
            'sdk': 34,
            'freeBytes': 1024,
            'canInstall': false,
          };
        case 'inspect':
          return {
            'readable': true,
            'packageName': 'com.myapp.mobile',
            'versionName': '5.81.0',
            'versionCode': 2,
            'ownPackage': 'com.myapp.mobile',
            'ownVersionCode': 1,
            'signerKnown': true,
            'sameSigner': true,
          };
        case 'install':
          return (call.arguments as Map)['path'] == '/ok.apk'
              ? {'started': true, 'sessionId': 7}
              : {'started': false, 'error': 'no_space'};
      }
      return null;
    });
    final n = NativeApkInstaller.instance;
    expect(await n.available(), isTrue);
    final d = (await n.deviceInfo())!;
    expect(d.manufacturer, 'samsung');
    expect(d.freeBytes, 1024);
    expect(d.canInstall, isFalse);
    final i = (await n.inspect('/ok.apk'))!;
    expect(NativeApkInstaller.check(i, expectedVersion: '5.81.0'), isNull);
    expect(await n.install('/ok.apk'), InstallStart.nativeStarted);
    expect(await n.install('/full.apk'), InstallStart.failed);
    expect(n.lastError, 'no_space');

    final got = n.statuses.first;
    await messenger.handlePlatformMessage(
        channel.name,
        const StandardMethodCodec().encodeMethodCall(
            const MethodCall('onStatus', {'status': 3, 'message': 'aborted'})),
        (_) {});
    final s = await got;
    expect(s.isCancelled, isTrue);
    expect(s.message, 'aborted');
  });
}
